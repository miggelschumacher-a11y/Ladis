unit dDB;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext, IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack;

type
  TKunde= class
  private
    fKundeNr: integer;
  public
    property KundeNr: integer read fKundeNr write fKundeNr;
  end;

  TDBdata = class(TDataModule)
    Client: TIdTCPClient;
    IdIOHandlerStack1: TIdIOHandlerStack;
    Server: TIdTCPServer;
    procedure DataModuleCreate(Sender: TObject);
    procedure ServerExecute(AContext: TIdContext);
    procedure ServerStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
  private
    function GetIP(const HostName: string): string;
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  DBdata: TDBdata;

implementation

uses Winsock, JclSysInfo, uMessages, Windows, Forms, IdSocketHandle, IdGlobal;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

procedure TDBdata.DataModuleCreate(Sender: TObject);
const
  cPort = 50000;
var
  s : string;
  mSocket: TIdSocketHandle;
  mSendBuffer: TIdBytes;
  mKunde: TKunde;
begin
//  Server.BoundIP := GetIP(GetLocalComputerName);
  try
    s := GetIP(GetLocalComputerName);
    mSocket := Server.Bindings.Add;
    mSocket.IP := s;
    mSocket.Port := cPort;
    PostMessage(Application.MainForm.Handle,
                cOnIPaddress,
                Integer(Pointer(s)),
                0);
    Server.DefaultPort := cPort;
    Server.Active := true;
    Server.StartListening;
//    Client.BoundIP := GetIP(GetLocalComputerName);
    Client.Host := GetIP(GetLocalComputerName);
    Client.Port := cPort;
    Client.Connect;
    mKunde:= TKunde.Create();
    mKunde.KundeNr := 4711;
    SetLength(mSendBuffer,SizeOf(mKunde));
    Move(mKunde, mSendBuffer,SizeOf(mKunde));
    mSendBuffer.
    IdGlobal.RawToBytes(mSendBuffer);

    Client.Socket.Write(mSendBuffer);


    //Client.Socket.WriteLn('Hallo');
  except
    on E: Exception
    do raise Exception.Create(E.Message);
  end;

end;

function TDBdata.GetIP(const HostName: string): string;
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

procedure TDBdata.ServerExecute(AContext: TIdContext);
var
  s: string;
  mBuffer: TIdBytes;// TArray<Byte>;
  mMemStream: TMemoryStream;
  i: integer;
begin
 i := AContext.Connection.Socket.RecvBufferSize;
// SetLength(mBuffer,AContext.Connection.Socket.RecvBufferSize);
 mMemStream:= TMemoryStream.Create;
 try
   AContext.Connection.Socket.ReadStream(mMemStream,1,false);
 finally
   mMemStream.Free;
 end;
 if not AContext.Connection.Socket.InputBufferIsEmpty
 then ; //Move(mBuffer,Length(AContext.Connection.Socket.InputBuffer));
 //.ReadBytes(mBuffer,1,false);

//  s := AContext.Connection.Socket.ReadLn();// .Binding.Receive(mBuffer);
//  if (AContext.Data <> nil)
//  then s := '';
end;

procedure TDBdata.ServerStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;

end.
