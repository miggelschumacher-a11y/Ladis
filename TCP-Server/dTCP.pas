unit dTCP;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext,
  IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, uTcpMessage,
  IdGlobal, uLkJson, Data.DB, Datasnap.DBClient, SyncObjs, uClientList, Vcl.ExtCtrls, IdScheduler, IdSchedulerOfThread, IdSchedulerOfThreadPool;

const
  cDisconnect = true;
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
  TonPostMessage = reference to function(aTcpMessage: TTcpMessage):Boolean;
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
    procedure ServerOnConnect(AContext: TIdContext);
    procedure ServerOnDisConnect(AContext: TIdContext);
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
    function PrepMessage(aClient: TClient; aMessageKategorie: TMessageKategorie): TTcpMessage;
  public
    procedure DoAbmelden(aClient: TClient);
    function PingClient(aClient: TClient; aNoConnectToClientPrc: TNoConnectToClientPrc = nil): Boolean;
    function DeleteClient(const aIP: string; aPC_Nr: Integer): Boolean;
    procedure NeuerClient(const aIP, aVorname, aNachname: string; aEingetragenAm: TDateTime; aPC_Nr: Integer);
    procedure Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer; aDisConnect: Boolean);
    procedure DoTicker;
    procedure DoClientLifeSign(aClient: TClient);
    procedure DoReplyFromClient(aClient: TClient);
    procedure CheckPcNr(aClient: TClient);
    procedure DoPostMessage(aClient: TClient; aMessageKategorie: TMessageKategorie; aPostMessagePrc: TonPostMessage);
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
  Lock.Acquire;
  try
    fClientList.Free;
  finally
    Lock.Release;
  end;
  fLock.Free;

//  if Assigned(Server)
//  then begin
//    if Server.Contexts.LockList.Count > 0
//    then begin
//      for i := Server.Contexts.LockList.Count - 1 downto 0 do
//      begin
//        TIdContext(Server.Contexts.LockList[i]).Connection.Disconnect;
////        TIdContext(Server.Contexts.LockList[i]).Connection.IOHandler.DiscardAll;
//      end;
//    end;
//    Server.Contexts.UnlockList;
//    Server.Active := false;
//  end;
end;

function TTCPdata.DeleteClient(const aIP: string; aPC_Nr: Integer): Boolean;
begin

  Lock.Acquire;
  try
    result := ClientList.DeleteAll_IP_PcNr(aIP,aPc_Nr);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoAbmelden(aClient: TClient);
begin
  DoPostMessage(aClient,
                TMessageKategorie.mkgAbmelden,
                // TonPostMessage
                function(aTcpMessage: TTcpMessage):Boolean
                begin
                  result := DeleteClient(aTcpMessage.IP,
                                         aTcpMessage.PcNr);
                end);
end;

procedure TTCPdata.DoAnmelden(aClient: TClient);
begin
  DoPostMessage(aClient,
                TMessageKategorie.mkgAnmelden,
                // TonPostMessage
                function(aTcpMessage: TTcpMessage):Boolean
                begin
                  result := (aTcpMessage.PcNr > 0);
                end);
end;

procedure TTCPdata.DoClientLifeSign(aClient: TClient);
begin
  if not aClient.Neu
  or not PingClient(aClient)
  then exit;

  DoAnmelden(aClient);
end;

procedure TTCPdata.DoPostMessage(aClient: TClient; aMessageKategorie: TMessageKategorie; aPostMessagePrc: TonPostMessage);
var
  mTcpMessage: TTcpMessage;
begin
  // mTcpMessage wird vom Message-Handler freigegeben, wenn Postmessage ausgeführt wird.
  // Wenn nicht, erfolgt die Freigabe im Else-Teil der If-Bedingung.
  mTcpMessage := PrepMessage(aClient, aMessageKategorie);

  if aPostMessagePrc(mTcpMessage)
  then PostMessage(fWinHandle,
                   cOnInfo,
                   Integer(mTcpMessage),
                   0)
  else mTcpMessage.Free;
end;

procedure TTCPdata.DoReplyFromClient(aClient: TClient);
begin
exit;
  TThread.Queue(nil,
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
end;

procedure TTCPdata.DoTicker;
var
  I: Integer;
  mClient: TClient;
begin
exit;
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

function TTCPdata.PingClient(aClient: TClient; aNoConnectToClientPrc: TNoConnectToClientPrc = nil): Boolean;
var
  mContextList: TList;
  mContext: TIdContext;
  i: integer;
begin
  result := true;
exit;
  mContextList := Server.Contexts.LockList;
  try
    for I := 0 to  mContextList.Count - 1
    do begin
      mContext := mContextList[i];

      if((mContext.Binding.PeerIP = aClient.IP)
      and(mContext.Binding.PeerPort = aClient.Port))
      then begin
        result := true;
        exit;
      end;//if
    end;//for

    if not Client.Connected
    and Assigned(aNoConnectToClientPrc)
    then aNoConnectToClientPrc();
  finally
    Server.Contexts.UnlockList;
  end;
end;

function TTCPdata.PrepMessage(aClient: TClient; aMessageKategorie: TMessageKategorie): TTcpMessage;
begin
  result := TTcpMessage.Create;
  result.MessageKategorie := aMessageKategorie;
  try
    result.Vorname := TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value;
    result.Nachname := TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value;
  except
  end;
  result.IP := aClient.IP;
  result.PcNr := aClient.PcNr;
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

procedure TTCPdata.Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer; aDisConnect: Boolean);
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
    if aDisConnect
    then Client.Disconnect;

    mSendList.Free;
  end;
end;

procedure TTCPdata.ServerExecute(AContext: TIdContext);
var
  s: string;
  i,mBufferSize: integer;
  mItem: TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mJSONtype: TlkJSONtypes;
  mClient: TClient;
  mClientPcNr: integer;
  mJSONbase: TlkJSONbase;
begin
  try
    mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
    if (mBufferSize <= 0)
    then exit;

    s := AContext.Connection.IOHandler.ReadString(mBufferSize);
    // Nur zum Prüfen. Speicher wird am Schluss der Thread-Queue-Routine freigegeben.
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

      Lock.Acquire;
      try
        ClientList.SortIP_PcNr();
        mClient:= ClientList.FindIP_PcNr(aContext.Connection.Socket.Binding.PeerIP, 0);

        if not Assigned(mClient)
        then exit;

        mClientPcNr := StrToInt(TlkJSONstring(mJSONbase.Field[cJSON_PC_Nr]).Value);
        mClient.PcNr := mClientPcNr;
        // Neues TlkJSON-Object erzeugen
        mClient.Message := TlkJSON.ParseText(s);

        if mClient.Neu
        then DoAnmelden(mClient);
        mClient.Neu := false;
      finally
        Lock.Release;
      end;
    finally
      FreeAndNil(mJSONbase);
    end;
  except
    on E: Exception
    do begin
      AContext.Connection.Socket.Close;
      raise Exception.Create(E.Message);
    end;
  end;
end;

procedure TTCPdata.ServerOnConnect(AContext: TIdContext);
var
  mClient: TClient;
begin
  ClientList.SortIP();
  mClient:= ClientList.FindIP(aContext.Connection.Socket.Binding.PeerIP);

  if Assigned(mClient)
  then exit;

  mClient:= TClient.Create;
  mClient.Neu := true;
  mClient.IP := AContext.Connection.Socket.Binding.PeerIP;
  mClient.Port := AContext.Connection.Socket.Binding.PeerPort;
  ClientList.Add(mClient);
end;

procedure TTCPdata.ServerOnDisConnect(AContext: TIdContext);
var
  mClient: TClient;
begin
  Lock.Acquire;
  try
    ClientList.SortIP();
    mClient:= ClientList.FindIP(aContext.Connection.Socket.Binding.PeerIP);

    if not Assigned(mClient)
    then exit;

    DoAbmelden(mClient);
  finally
    Lock.Release;
  end;
end;


end.




















































































