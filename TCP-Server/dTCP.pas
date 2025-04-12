unit dTCP;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext,
  IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, uTcpMessage,
  IdGlobal, uLkJson ;

type
  TTCPdata = class(TDataModule)
    Client: TIdTCPClient;
    IdIOHandlerStack1: TIdIOHandlerStack;
    Server: TIdTCPServer;
    procedure DataModuleCreate(Sender: TObject);
    procedure ServerStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure ServerExecute(AContext: TIdContext);
    function GetIP_of_PC(const HostName: string): string;
  private
    const
      cVorname = 'Vorname';
      cNachname = 'Nachname';
      cPC_Nr = 'PC_Nr';
    var
    fWinHandle: Integer;
    fJSONbase: TlkJSONbase;
    procedure PrepSendData(aJSON: TlkJSONbase; aData: TStrings);
    procedure DoAbmelden;
    procedure DoAnmelden;
  public
    function GetIP_of_PC1(const HostName: string): string;
    procedure Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
    property WinHandle: Integer read fWinHandle write fWinHandle;
  end;

implementation

uses JclStrings, Winsock, JclSysInfo, uMessages, Windows, Forms, IdSocketHandle, IniFiles;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTCPdata ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTCPdata.DataModuleCreate(Sender: TObject);
var
  s : string;
  mSocket: TIdSocketHandle;
  mSendBuffer: TIdBytes;
  i: integer;
  mJSONbase:  TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mSendList: TStringList;
  mIniFile : TIniFile;
begin
end;

procedure TTCPdata.DoAbmelden;
var
  mTcpMessage: TTcpMessage;
begin
  mTcpMessage:= TTcpMessage.Create;
  mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr %s beendet.',
                            [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                             ,TlkJSONstring(fJSONbase.Field[cVorname]).Value
                             ,TlkJSONstring(fJSONbase.Field[cNachname]).Value
                             ,TlkJSONstring(fJSONbase.Field[cPC_Nr]).Value]);
  PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
end;

procedure TTCPdata.DoAnmelden;
var
  mTcpMessage: TTcpMessage;
begin
  mTcpMessage:= TTcpMessage.Create;
  mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr %s gestartet.',
                            [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                             ,TlkJSONstring(fJSONbase.Field[cVorname]).Value
                             ,TlkJSONstring(fJSONbase.Field[cNachname]).Value
                             ,TlkJSONstring(fJSONbase.Field[cPC_Nr]).Value]);
  PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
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
begin
  mData:= TStringlist.Create;
  try
    try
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

        mZahl := (mItem as TlkJSONnumber).Value;
        case TMessageKategorie(mZahl) of
          TMessageKategorie.mkgAnmelden: TThread.Queue(nil,
                                                       procedure
                                                       begin
                                                         DoAnmelden();
                                                       end);
          TMessageKategorie.mkgAbmelden: TThread.Queue(nil,
                                                       procedure
                                                       begin
                                                         DoAbmelden();
                                                       end);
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

























