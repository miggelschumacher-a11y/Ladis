unit dTCP;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext,
  IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, uTcpMessage,
  IdGlobal, uLkJson, Data.DB, Datasnap.DBClient, SyncObjs, uClientList;

const
  cJSON_MitarbeiterNr = 'MitarbeiterNr';
  cJSON_Vorname = 'Vorname';
  cJSON_Nachname = 'Vorname';
  cJSON_PC_Nr = 'PC_Nr';
  cJSON_ClientIP = 'ClientIP';
  cJSON_ClientPort = 'ClientPort';

type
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
    procedure DataModuleCreate(Sender: TObject);
    procedure ServerStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure ServerExecute(AContext: TIdContext);
    function GetIP_of_PC(const HostName: string): string;
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWinHandle: Integer;
    fLock: TCriticalSection;
    fClientList: TClientList;
    fJSONbase: TlkJSONbase;
    procedure PrepSendData(aJSON: TlkJSONbase; aData: TStrings);
    procedure DoAbmelden(const aIP: string);
    procedure DoAnmelden(const aIP: string);
  public
    procedure DeleteClient(const aIP: string; aPC_Nr: Integer);
    procedure NeuerClient(const aIP, aVorname, aNachname: string; aEingetragenAm: TDateTime; aPC_Nr: Integer);
    function GetIP_of_PC1(const HostName: string): string;
    procedure Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
    property WinHandle: Integer read fWinHandle write fWinHandle;
    property Lock: TCriticalSection read fLock;
    property ClientList: TClientList read fClientList write fClientList;
  end;

implementation

uses JclStrings, Winsock, JclSysInfo, uMessages, Windows, Forms, IdSocketHandle, IniFiles, Variants;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTCPdata ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTCPdata.DataModuleCreate(Sender: TObject);
begin
  cdsClient.Close;
  cdsClient.CreateDataSet;
  fLock := TCriticalSection.Create;
  ClientList := TClientList.Create;
  fJSONbase := TlkJSONbase.Create;
end;

procedure TTCPdata.DataModuleDestroy(Sender: TObject);
var
  i: integer;
begin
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
  fJSONbase.Free;
  fLock.Free;
  fClientList.Free;
end;

procedure TTCPdata.DeleteClient(const aIP: string; aPC_Nr: Integer);
begin
  ClientList.DeleteAll_IP_PcNr(aIP,aPc_Nr);

  if cdsClient.Locate('IP;PC_NR',VarArrayOf([aIP,aPC_Nr]), [])
  then cdsClient.Delete;
end;

procedure TTCPdata.DoAbmelden(const aIP: string);
var
  mTcpMessage: TTcpMessage;
begin
  Lock.Acquire;
  try
    mTcpMessage:= TTcpMessage.Create;
    mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr %s beendet.',
                              [ FormatDatetime('dd.mm.yyyy hh:nn',now)
                               ,TlkJSONstring(fJSONbase.Field[cJSON_Vorname]).Value
                               ,TlkJSONstring(fJSONbase.Field[cJSON_Nachname]).Value
                               ,TlkJSONstring(fJSONbase.Field[cJSON_PC_Nr]).Value]);
    PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
    DeleteClient(aIP,TlkJSONstring(fJSONbase.Field[cJSON_PC_Nr]).Value);
  finally
    Lock.Release;
  end;
end;

procedure TTCPdata.DoAnmelden(const aIP: string);
var
  mTcpMessage: TTcpMessage;
  mEingetragenAm: TDateTime;
begin
  Lock.Acquire;
  try
    mEingetragenAm := now;
    mTcpMessage:= TTcpMessage.Create;
    mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr %s gestartet.',
                              [ FormatDatetime('dd.mm.yyyy hh:nn',mEingetragenAm)
                               ,TlkJSONstring(fJSONbase.Field[cJSON_Vorname]).Value
                               ,TlkJSONstring(fJSONbase.Field[cJSON_Nachname]).Value
                               ,TlkJSONstring(fJSONbase.Field[cJSON_PC_Nr]).Value]);
    PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
    NeuerClient(aIP,
                TlkJSONstring(fJSONbase.Field[cJSON_Vorname]).Value,
                TlkJSONstring(fJSONbase.Field[cJSON_Nachname]).Value,
                mEingetragenAm,
                TlkJSONstring(fJSONbase.Field[cJSON_PC_Nr]).Value);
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
    mSendList.Free;
  end;
end;

procedure TTCPdata.ServerExecute(AContext: TIdContext);
var
  s: string;
  //i,
  i,mBufferSize,mZahl: integer;
  mItem: TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mJSONtype: TlkJSONtypes;
  mData: TStringlist;
  mVariant: Variant;
  mMustClose: Boolean;
  mClient: TClient;
  mClientPcNr: integer;
begin
  mData:= TStringlist.Create;
  try
    try
      mMustClose := false;
    //  i := SizeOf(AContext.Connection.Socket.InputBuffer);
      mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
      if (mBufferSize <= 0)
      then exit;

//      AContext.Connection.IOHandler.ReadStrings(mData);
//      fJSONbase := TlkJSON.ParseText(mData.Text);
      s := AContext.Connection.IOHandler.ReadString(mBufferSize);
      fJSONbase := TlkJSON.ParseText(s);

      if not Assigned(fJSONbase)
      then exit;

      try
        mItem := fJSONbase.Field['MessageKategorie'];
        if not Assigned(mItem)
        then exit;

        mVariant := mItem.Value;
        mJSONtype := mItem.SelfType;

        if(mJSONtype <> TlkJSONtypes.jsNumber)
        then exit;

        mClientPcNr := StrToInt(TlkJSONstring(fJSONbase.Field[cJSON_PC_Nr]).Value);
        ClientList.SortIP_PcNr();
        if not ClientList.IP_PcNrExists(TlkJSONstring(fJSONbase.Field[cJSON_ClientIP]).Value, mClientPcNr)
        then begin
          mClient:= TClient.Create;
          mClient.IP := TlkJSONstring(fJSONbase.Field[cJSON_ClientIP]).Value;
          //mClient.Port := StrToInt(TlkJSONstring(fJSONbase.Field[cJSON_ClientPort]).Value);
          mClient.PcNr := mClientPcNr;
          mClient.Message := TlkJSON.ParseText(s);
          Lock.Acquire;
          try
            ClientList.Add(mClient);
          finally
            Lock.Release;
          end;
        end;//if

        mZahl := (mItem as TlkJSONnumber).Value;
        case TMessageKategorie(mZahl) of
          TMessageKategorie.mkgAnmelden:
          begin
            TThread.Queue(nil,
                          procedure
                          begin
                            DoAnmelden(TlkJSONstring(fJSONbase.Field[cJSON_ClientIP]).Value);
                          end);
          end;//TMessageKategorie.mkgAnmelden
          TMessageKategorie.mkgAbmelden:
          begin
            mMustClose := true;
            TThread.Queue(nil,
                          procedure
                          begin
                            DoAbmelden(TlkJSONstring(fJSONbase.Field[cJSON_ClientIP]).Value);
                          end);
          end;// TMessageKategorie.mkgAbmelden
        end;//case
    //     for I := 0 to mJSONbase.Count - 1
    //     do begin
    //       mItem := mJSONbase.Field['MessageKategorie'] ;
    //       if not Assigned(mItem)
    //       then exit;
    //
    //       mJSONtype := mItem.SelfType;
    //       if mJSONtype = TlkJSONtypes.jsNumber
    //       then mZahl := (mItem as TlkJSONnumber).Value;
    //
    //       s := '';
    //       case TMessageKategorie(mZahl) of
    //         TMessageKategorie.mkgAnmelden: s := DoAnmelden(mJSONbase);
    //       end;//case
    //
    //
    //     tmpStr:= (aChild as TlkJSONobject).getString(aName);//{$IF CompilerVersion>=26}getWideString{$ELSE}getString{$IFEND}(Name);
    //
    //     s := ChildValueStr(mItem,'MessageKategorie');
    //     end;//for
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
// if not AContext.Connection.Socket.InputBufferIsEmpty
// then ; //Move(mBuffer,Length(AContext.Connection.Socket.InputBuffer));
 //.ReadBytes(mBuffer,1,false);

//  s := AContext.Connection.Socket.ReadLn();// .Binding.Receive(mBuffer);
//  if (AContext.Data <> nil)
//  then s := '';
end;

procedure TTCPdata.ServerStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;



end.








































