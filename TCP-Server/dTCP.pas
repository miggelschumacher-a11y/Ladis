unit dTCP;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext,
  IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, uTcpMessage,
  IdGlobal, uLkJson, Data.DB, Datasnap.DBClient, SyncObjs, uClientList, Vcl.ExtCtrls, IdScheduler, IdSchedulerOfThread, IdSchedulerOfThreadPool;

const
  cTcpConnectionTimeOut = 10000;
  cJSON_MessageKategorie = 'MessageKategorie';
  cJSON_MitarbeiterNr = 'MitarbeiterNr';
  cJSON_Vorname = 'Vorname';
  cJSON_Nachname = 'Nachname';
  cJSON_PC_Nr = 'PC_Nr';
  cJSON_ClientIP = 'ClientIP';
  cJSON_ClientPort = 'ClientPort';
  cJSON_HostIP = 'HostIP';
  cJSON_HostPort = 'HostPort';

type
  TonReplyToServerPing = procedure (aJSONbase: TlkJSONbase) of object;
  TonSendServerPingToClient = procedure (aClient: TClient) of object;
  TNoConnectToClientPrc = reference to procedure;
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
    procedure DoAnmelden(aClient: TClient);
  public
    procedure DoAbmelden(aClient: TClient; const aMessageTxt: string);
    function PingClient(const aClientIP: string; aClientPort: Integer; aNoConnectToClientPrc: TNoConnectToClientPrc = nil): Boolean;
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

procedure TTCPdata.DoAbmelden(aClient: TClient; const aMessageTxt: string);
var
  mTcpMessage: TTcpMessage;
begin
  mTcpMessage:= TTcpMessage.Create;
  mTcpMessage.MessageKategorie := TMessageKategorie.mkgAbmelden;
  mTcpMessage.Vorname := TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value;
  mTcpMessage.Nachname := TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value;
  mTcpMessage.IP := aClient.IP;
  mTcpMessage.PcNr := aClient.PcNr;
  PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
end;

//  TThread.Synchronize(nil,
//                      procedure
//                      var
//                        mTcpMessage: TTcpMessage;
//                      begin
//                        mTcpMessage:= TTcpMessage.Create;
//                        mTcpMessage.MessageKategorie := TMessageKategorie.mkgAbmelden;
//                        mTcpMessage.Vorname := TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value;
//                        mTcpMessage.Nachname := TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value;
//                        mTcpMessage.IP := aClient.IP;
//                        mTcpMessage.PcNr := aClient.PcNr;
//                        PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
//                      end);
//end;

procedure TTCPdata.DoAnmelden(aClient: TClient);
begin
//    if not PingClient(aClient.IP,
//                    aClient.Port)
//    then exit;
  TThread.Synchronize(nil,
                      procedure
                      var
                        mTcpMessage: TTcpMessage;
                      begin
                        mTcpMessage:= TTcpMessage.Create;
                        mTcpMessage.MessageKategorie := TMessageKategorie.mkgAnmelden;
                        mTcpMessage.Vorname := TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value;
                        mTcpMessage.Nachname := TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value;
                        mTcpMessage.IP := aClient.IP;
                        mTcpMessage.PcNr := aClient.PcNr;
                        PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
                      end);
end;

procedure TTCPdata.DoClientLifeSign(aClient: TClient);
begin
  TThread.Queue(nil,
                procedure
                begin
                  if not aClient.Neu
                  or not PingClient(aClient.IP,aClient.Port)
                  then exit;

                  DoAnmelden(aClient);
//                  TThread.Synchronize(nil,
//                                      procedure
//                                      begin
//                                        DoAnmelden(aClient)
//                                      end);
                end);
end;

procedure TTCPdata.DoReplyFromClient(aClient: TClient);
begin
  Lock.Acquire;
  try
    TThread.Synchronize(nil,
                        procedure
                        var
                          mTcpMessage: TTcpMessage;
                        begin
                          mTcpMessage:= TTcpMessage.Create;
                          mTcpMessage.Info := Format('PING gesendet an: %s %s PC-Nr %d --- Client ist aktiv!',
                                                    [ TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value
                                                     ,TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value
                                                     ,aClient.PcNr]);
                          PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
                       end);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoTicker;
var
  I: Integer;
  mClient: TClient;
begin
  if not Assigned(onSendServerPingToClient)
  then exit;

  Lock.Acquire;
  try
    for I := 0 to ClientList.Count - 1
    do begin
      mClient := ClientList[i];
      onSendServerPingToClient(mClient);
    end;//for
  finally
    Lock.Release;
  end;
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
  cdsClient.DisableControls;
  cdsClient.Append();
  cdsClient['IP'] := aIP;
  cdsClient['Vorname'] := aVorname;
  cdsClient['Nachname'] := aNachname;
  cdsClient['EingetragenAm'] := aEingetragenAm;
  cdsClient['PC_Nr'] := aPC_Nr;
  cdsClient.Post;
  cdsClient.EnableControls;
end;

function TTCPdata.PingClient(const aClientIP: string; aClientPort: Integer; aNoConnectToClientPrc: TNoConnectToClientPrc = nil): Boolean;
begin
  result := false;
  try
    try
      Client.ConnectTimeout := cTcpConnectionTimeOut;
      Client.Host := aClientIP;
      Client.Port := aClientPort;
      Client.Connect;
      result := Client.Connected;
    except
      if not Client.Connected
      and Assigned(aNoConnectToClientPrc)
      then aNoConnectToClientPrc();
    end;
  finally
    Client.Disconnect;
  end;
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
      Client.ConnectTimeout := cTcpConnectionTimeOut;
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
  mClient: TClient;
  mClientPcNr: integer;
  mJSONbase: TlkJSONbase;
begin
  mData:= TStringlist.Create;
  try
    try
      mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
      if (mBufferSize <= 0)
      then exit;

      s := AContext.Connection.IOHandler.ReadString(mBufferSize);
      // Nur zum Prüfen. Speicher wird am Schluss der Routine freigegeben.
      mJSONbase := TlkJSON.ParseText(s);
      TThread.Queue(nil,
      procedure
      begin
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

  //        if mClient.Neu
  //        then CheckPcNr(mClient);

          case TMessageKategorie((mItem as TlkJSONnumber).Value) of
            TMessageKategorie.mkgAnmelden:
            begin
              DoAnmelden(mClient);
//              TThread.Queue(nil,
//                            procedure
//                            begin
//                              DoAnmelden(mClient);
//                            end);
            end;//TMessageKategorie.mkgAnmelden
            TMessageKategorie.mkgAbmelden:
            begin
              DoAbmelden(mClient,
                         Format('%s %s hat Ladis mit PC-Nr %d beendet.',
                                [ TlkJSONstring(mClient.Message.Field[cJSON_Vorname]).Value
                                 ,TlkJSONstring(mClient.Message.Field[cJSON_Nachname]).Value
                                 ,mClient.PcNr]));
//              TThread.Queue(nil,
//                            procedure
//                            begin
//                              DoAbmelden(mClient,
//                                         Format('%s %s hat Ladis mit PC-Nr %d beendet.',
//                                                [ TlkJSONstring(mClient.Message.Field[cJSON_Vorname]).Value
//                                                 ,TlkJSONstring(mClient.Message.Field[cJSON_Nachname]).Value
//                                                 ,mClient.PcNr]));
//                            end);
            end;// TMessageKategorie.mkgAbmelden
            TMessageKategorie.mkgClientLifeSign:
            begin
              DoClientLifeSign(mClient);
//              TThread.Queue(nil,
//                            procedure
//                            begin
//                              DoClientLifeSign(mClient);
//                            end);
            end;//TMessageKategorie.mkgClientLifeSign
            TMessageKategorie.mkgClientReplyToServerPing:
            begin
              DoReplyFromClient(mClient);
//              TThread.Queue(nil,
//                            procedure
//                            begin
//                              DoReplyFromClient(mClient);
//                            end);
            end;//TMessageKategorie.mkgServerReplyToClientPing
          end;//case
        finally
          FreeAndNil(mJSONbase);
        end;
      end);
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







































































