unit dTCP;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext,
  IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, uTcpMessage,
  IdGlobal, uLkJson, Data.DB, Datasnap.DBClient, SyncObjs, uClientList, Vcl.ExtCtrls, IdScheduler, IdSchedulerOfThread, IdSchedulerOfThreadPool;

const
  cJSON_MessageKategorie = 'MessageKategorie';
  cJSON_MitarbeiterNr = 'MitarbeiterNr';
  cJSON_Vorname = 'Vorname';
  cJSON_Nachname = 'Vorname';
  cJSON_PC_Nr = 'PC_Nr';
  cJSON_ClientIP = 'ClientIP';
  cJSON_ClientPort = 'ClientPort';
  cJSON_HostIP = 'HostIP';
  cJSON_HostPort = 'HostPort';

type
  TonReplyToServerPing = procedure (aJSONbase: TlkJSONbase) of object;
  TonSendServerPingToClient = procedure (aClient: TClient) of object;
  TTCPdata = class(TDataModule)
    Client: TIdTCPClient;
    IdIOHandlerStack1: TIdIOHandlerStack;
    Server: TIdTCPServer;
    cdsClient: TClientDataSet;
    cdsClientID: TAutoIncField;
    cdsClientIP: TStringField;
    cdsClientVorname: TStringField;
    cdsClientNachname: TStringField;
    cdsClientEingetragenAm: TDateTimeField;
    cdsClientPC_Nr: TSmallintField;
    IdSchedulerOfThreadPool1: TIdSchedulerOfThreadPool;
    procedure DataModuleCreate(Sender: TObject);
    procedure ClientExecute(AContext: TIdContext);
    procedure ServerExecute(AContext: TIdContext);
    function GetIP_of_PC(const HostName: string): string;
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWinHandle: Integer;
    fLock: TCriticalSection;
    fClientList: TClientList;
    fTickEvent: THandle;
    fonReplyToServerPing: TonReplyToServerPing;
    fonSendServerPingToClient: TonSendServerPingToClient;
    procedure PrepSendData(aJSON: TlkJSONbase; aData: TStrings);
    procedure DoAbmelden(aClient: TClient);
    procedure DoAnmelden(aClient: TClient);
  public
    procedure DeleteClient(const aIP: string; aPC_Nr: Integer);
    procedure NeuerClient(const aIP, aVorname, aNachname: string; aEingetragenAm: TDateTime; aPC_Nr: Integer);
    function GetIP_of_PC1(const HostName: string): string;
    procedure Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
    procedure DoTicker;
    procedure DoClientLifeSign(aClient: TClient);
    procedure DoReplyFromClient(aClient: TClient);
    procedure CheckPcNr(aClient: TClient);
    property WinHandle: Integer read fWinHandle write fWinHandle;
    property Lock: TCriticalSection read fLock;
    property ClientList: TClientList read fClientList write fClientList;
  published
    property onReplyToServerPing: TonReplyToServerPing read fonReplyToServerPing write fonReplyToServerPing;
    property onSendServerPingToClient: TonSendServerPingToClient read fonSendServerPingToClient write fonSendServerPingToClient;
  end;

implementation

uses JclStrings, Winsock, JclSysInfo, uMessages, Windows, Forms, IdSocketHandle, IniFiles,
     DateUtils, Variants;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTCPdata ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTCPdata.CheckPcNr(aClient: TClient);
var
  mFindList: TClientList;
begin
  mFindList:= TClientList.Create;
  try
    ClientList.FindPcNr(aClient.PcNr,
                        mFindList,
                        false // Liste ist nicht nach PcNr sortiert
                        );
    if(mFindList.Count > 1)
    then begin
      // Die PcNr ist mehr als einmal in der Liste

    end;//if
  finally
    mFindList.Free;
  end;
end;

procedure TTCPdata.ClientExecute(AContext: TIdContext);
var
  s: string;
  i,mBufferSize: integer;
  mItem: TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mJSONtype: TlkJSONtypes;
  mData: TStringlist;
  mMustClose: Boolean;
  mClientPcNr: integer;
  mJSONbase: TlkJSONbase;
  mClient: TClient;
begin
  mData:= TStringlist.Create;
  try
    try
      mMustClose := false;

      mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
      if (mBufferSize <= 0)
      then exit;

      s := AContext.Connection.IOHandler.ReadString(mBufferSize);
      try
        // Nur zum Prüfen. Speicher gleich wieder freigegeben.
        mJSONbase := TlkJSON.ParseText(s);
        try
          if not Assigned(mJSONbase)
          then exit;

          mItem := mJSONbase.Field[cJSON_MessageKategorie];
          if not Assigned(mItem)
          then exit;
        finally
          FreeAndNil(mJSONbase);
        end;
        mJSONtype := mItem.SelfType;

        if(mJSONtype <> TlkJSONtypes.jsNumber)
        then exit;

        case TMessageKategorie((mItem as TlkJSONnumber).Value) of
          TMessageKategorie.mkgServerPingToClient:
          begin
            mJSONbase := TlkJSON.ParseText(s);
            TThread.Queue(nil,
                          procedure
                          begin
                            try
                              if Assigned(onReplyToServerPing)
                              then onReplyToServerPing(mJSONbase);
                            finally
                              mJSONbase.Free;
                            end;
                          end);
          end;// TMessageKategorie.mkgServerPingToClient
        end;//case
      finally
        AContext.Connection.Socket.Close;
      end;
    except
      on E: Exception
      do begin
        AContext.Connection.Socket.Close;
        raise Exception.Create(E.Message);
      end;
    end;
  finally
    mData.Free;
  end;
end;

procedure TTCPdata.DataModuleCreate(Sender: TObject);
begin
  cdsClient.Close;
  cdsClient.CreateDataSet;
  fLock := TCriticalSection.Create;
  ClientList := TClientList.Create;
  fTickEvent := CreateEvent(nil, true, false, nil);
end;

procedure TTCPdata.DataModuleDestroy(Sender: TObject);
var
  i: integer;
begin
  CloseHandle(fTickEvent);
  if Assigned(Server)
  then begin
    if Server.Contexts.LockList.Count > 0
    then begin
      for i := Server.Contexts.LockList.Count - 1 downto 0 do
      begin
        TIdContext(Server.Contexts.LockList[i]).Connection.Disconnect;
        TIdContext(Server.Contexts.LockList[i]).Connection.IOHandler.DiscardAll;
      end;
    end;
    Server.Contexts.UnlockList;
    Server.Active := false;
  end;
  fLock.Free;
  fClientList.Free;
end;

procedure TTCPdata.DeleteClient(const aIP: string; aPC_Nr: Integer);
begin
  ClientList.DeleteAll_IP_PcNr(aIP,aPc_Nr);

  if cdsClient.Locate('IP;PC_NR',VarArrayOf([aIP,aPC_Nr]), [])
  then cdsClient.Delete;
end;

procedure TTCPdata.DoAbmelden(aClient: TClient);
var
  mTcpMessage: TTcpMessage;
begin
  Lock.Acquire;
  try
    mTcpMessage:= TTcpMessage.Create;
    mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr %d beendet.',
                              [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value
                               ,aClient.PcNr]);
    PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
    DeleteClient(aClient.IP,aClient.PcNr);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoAnmelden(aClient: TClient);
var
  mTcpMessage: TTcpMessage;
  mEingetragenAm: TDateTime;
begin
  Lock.Acquire;
  try
    mEingetragenAm := now;
    mTcpMessage:= TTcpMessage.Create;
    mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr %d gestartet.',
                              [ FormatDatetime('dd.mm.yyyy hh:nn:ss',mEingetragenAm)
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value
                               ,aClient.PcNr]);
    PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
    NeuerClient(aClient.IP,
                TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value,
                TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value,
                mEingetragenAm,
                aClient.PcNr);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoClientLifeSign(aClient: TClient);
var
  mTcpMessage: TTcpMessage;
  mEingetragenAm: TDateTime;
begin
  if not aClient.Neu
  then exit;

  Lock.Acquire;
  try
    mEingetragenAm := now;
    mTcpMessage:= TTcpMessage.Create;
    mTcpMessage.Info := Format('%s -> %s %s mit PC-Nr %d in die Liste aufgenommen.',
                              [ FormatDatetime('dd.mm.yyyy hh:nn:ss',mEingetragenAm)
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value
                               ,aClient.PcNr]);
    PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
    NeuerClient(aClient.IP,
                TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value,
                TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value,
                mEingetragenAm,
                aClient.PcNr);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoReplyFromClient(aClient: TClient);
var
  mTcpMessage: TTcpMessage;
begin
  Lock.Acquire;
  try
    mTcpMessage:= TTcpMessage.Create;
    mTcpMessage.Info := Format('%s -> PING gesendet an: %s %s PC-Nr %d --- Client ist aktiv!',
                              [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value
                               ,TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value
                               ,aClient.PcNr]);
    PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoTicker;
var
  I: Integer;
  mClient: TClient;
begin
//if not Assigned(onSendServerPingToClient)
//then exit;
//
//Lock.Acquire;
//try
//  for I := 0 to ClientList.Count - 1
//  do begin
//    mClient := ClientList[i];
//
////      if (DateUtils.SecondsBetween(now,mClient.LastClientReply) > 5)
////      then
//    onSendServerPingToClient(mClient);
//  end;//for
//finally
//  Lock.Release;
//end;
end;

function TTCPdata.GetIP_of_PC(const HostName: string): string;
var
  WSAData: TWSAData;
  R: PHostEnt;
  A: TInAddr;
begin
  Result := '0.0.0.0';
  WSAStartup($101, WSAData);
  R := Winsock.GetHostByName(PAnsiChar(AnsiString(HostName)));
  if Assigned(R) then
  begin
    A := PInAddr(r^.h_Addr_List^)^;
    Result := WinSock.inet_ntoa(A);
  end;
end;

function TTCPdata.GetIP_of_PC1(const HostName: string): string;
var
  WSAData: TWSAData;
  R: PHostEnt;
  A: TInAddr;
begin
  Result := '0.0.0.0';
  WSAStartup($101, WSAData);
  R := Winsock.GetHostByName(PAnsiChar(AnsiString(HostName)));
  if Assigned(R) then
  begin
    A := PInAddr(r^.h_Addr_List^)^;
    Result := WinSock.inet_ntoa(A);
  end;
end;

procedure TTCPdata.NeuerClient(const aIP, aVorname, aNachname: string; aEingetragenAm: TDateTime; aPC_Nr: Integer);
begin
  cdsClient.Append();
  cdsClient['IP'] := aIP;
  cdsClient['Vorname'] := aVorname;
  cdsClient['Nachname'] := aNachname;
  cdsClient['EingetragenAm'] := aEingetragenAm;
  cdsClient['PC_Nr'] := aPC_Nr;
  cdsClient.Post;
end;

procedure TTCPdata.PrepSendData(aJSON: TlkJSONbase; aData: TStrings);
var
  s: string;
  i: integer;
begin
  i :=  0;
  s := GenerateReadableText(aJSON, i);
  StrReplace(s,#13,'',[rfReplaceAll]);
  StrReplace(s,#10,'',[rfReplaceAll]);
  aData.Text := s;
end;

procedure TTCPdata.Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
var
  mSendList: TStringlist;
begin
  mSendList:= TStringlist.Create();
  try
    try
      Client.ConnectTimeout := 10000;
      Client.Host := aHostIP;
      Client.Port := aHostPort;
      Client.Connect;
      PrepSendData(aJSON, mSendList);
      Client.IOHandler.WriteRFCStrings(mSendList);
    except
      exit;
    end;
  finally
    Client.Disconnect;
    mSendList.Free;
  end;
end;

procedure TTCPdata.ServerExecute(AContext: TIdContext);
var
  s: string;
  //i,
  i,mBufferSize: integer;
  mItem: TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mJSONtype: TlkJSONtypes;
  mData: TStringlist;
  mMustClose: Boolean;
  mClient: TClient;
  mClientPcNr: integer;
  mJSONbase: TlkJSONbase;
begin
  mData:= TStringlist.Create;
  try
    try
      mMustClose := false;
    //  i := SizeOf(AContext.Connection.Socket.InputBuffer);
      mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
      if (mBufferSize <= 0)
      then exit;

      s := AContext.Connection.IOHandler.ReadString(mBufferSize);
      // Nur zum Prüfen. Speicher wird am Schluss der Routine freigegeben.
      mJSONbase := TlkJSON.ParseText(s);
      try
        if not Assigned(mJSONbase)
        then exit;

        mItem := mJSONbase.Field[cJSON_MessageKategorie];
        if not Assigned(mItem)
        then exit;

        mJSONtype := mItem.SelfType;
        if(mJSONtype <> TlkJSONtypes.jsNumber)
        then exit;

        mClientPcNr := StrToInt(TlkJSONstring(mJSONbase.Field[cJSON_PC_Nr]).Value);
        ClientList.SortIP_PcNr();

        mClient:= ClientList.FindIP_PcNr(TlkJSONstring(mJSONbase.Field[cJSON_ClientIP]).Value, mClientPcNr);
        if not Assigned(mClient)
        then begin
          mClient:= TClient.Create;
          mClient.Neu := true;
          mClient.IP := TlkJSONstring(mJSONbase.Field[cJSON_ClientIP]).Value;
          mClient.Port := StrToInt(TlkJSONstring(mJSONbase.Field[cJSON_ClientPort]).Value);
          mClient.PcNr := mClientPcNr;
          // Neues TlkJSON-Object erzeugen
          mClient.Message := TlkJSON.ParseText(s);
          Lock.Acquire;
          try
            ClientList.Add(mClient);
          finally
            Lock.Release;
          end;
        end
        else mClient.Neu := false;

        if mClient.Neu
        then CheckPcNr(mClient);

        case TMessageKategorie((mItem as TlkJSONnumber).Value) of
          TMessageKategorie.mkgAnmelden:
          begin
            TThread.Queue(nil,
                          procedure
                          begin
                            DoAnmelden(mClient);
                          end);
          end;//TMessageKategorie.mkgAnmelden
          TMessageKategorie.mkgAbmelden:
          begin
            mMustClose := true;
            TThread.Queue(nil,
                          procedure
                          begin
                            DoAbmelden(mClient);
                          end);
          end;// TMessageKategorie.mkgAbmelden
          TMessageKategorie.mkgClientLifeSign:
          begin
            TThread.Queue(nil,
                          procedure
                          begin
                            DoClientLifeSign(mClient);
                          end);
          end;//TMessageKategorie.mkgClientLifeSign
          TMessageKategorie.mkgClientReplyToServerPing:
          begin
            TThread.Queue(nil,
                          procedure
                          begin
                            DoReplyFromClient(mClient);
                          end);
          end;//TMessageKategorie.mkgServerReplyToClientPing
        end;//case
      finally
        FreeAndNil(mJSONbase);
        AContext.Connection.Socket.Close;
      end;
    except
      on E: Exception
      do begin
        AContext.Connection.Socket.Close;
        raise Exception.Create(E.Message);
      end;
    end;
  finally
    mData.Free;
  end;
end;


//  if (WaitForSingleObject(FTickEvent, 1000) = WAIT_TIMEOUT)
//  then begin
//    for I := 0 to ClientList.Count - 1
//    do begin
//
//    end;//for
//  end;//if


end.

































































