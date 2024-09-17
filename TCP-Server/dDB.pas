unit dDB;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent, IdTCPConnection, IdSimpleServer, IdTCPClient, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdContext, IdCustomTCPServer, IdTCPServer, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack;

type
  TTcpMessage<T1:record; T2: class> = class
  private
    fKategorie01: T1;
    fKategorie02: T2;
  public
    property Kategorie01: T1 read fKategorie01 write fKategorie01;
    property Kategorie02: T2 read fKategorie02 write fKategorie02;
  end;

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

uses Winsock, JclSysInfo, uMessages, Windows, Forms, IdSocketHandle, IdGlobal, uLkJson;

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
  i: integer;
  mKundeMessage: TTcpMessage<integer, TKunde>;
  mJSONbase:  TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mSendList: TStringList;
begin
//  Server.BoundIP := GetIP(GetLocalComputerName);
  mSendList:= TStringList.Create;
  mJSONbase:=  TlkJSONbase.Create;
  mJSONlist:= TlkJSONlist.Create;
  try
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


      //mJSONnumber := TlkJSONnumber. .Generate(4711);
      mJSONnumber := TlkJSONobject.Create;
      mJSONnumber.Add('KundeNr',4711);
      mJSONnumber.Add('Name','Test-Kunde');
      mJSONnumber.Add('Strasse','Strasse-Kunde');
      mJSONlist.Add(mJSONnumber);

      i :=0;
      s := GenerateReadableText(mJSONnumber, i);
      mSendList.Text := s;

     // SetLength(mSendBuffer,Length(s));
     // Move(s, mSendBuffer[0],Length(s));
     // IdGlobal.RawToBytesF(mSendBuffer,s,length(mSendBuffer));
      //Client.IOHandler.WriteRFCStrings(mSendBuffer,length(mSendBuffer));
      Client.IOHandler.WriteRFCStrings(mSendList);
    except
      on E: Exception
      do raise Exception.Create(E.Message);
    end;
  finally
    mSendList.Free;
    mJSONlist.Free;
    mJSONbase.Free;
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
  mBufferChar: array of char;
  mMemStream: TMemoryStream;
  i, mBufferSize: integer;
  mKunde: TKunde;
  mTextBuffer: TStringlist;

begin
 i := SizeOf(AContext.Connection.Socket.InputBuffer);
 mMemStream:= TMemoryStream.Create;
 mKunde:= TKunde.Create;
 mTextBuffer:= TStringlist.Create;
 try
   try
 //  AContext.Connection.Socket.ReadStream(mMemStream);
//   s := AContext.Connection.Socket.ReadString(1);

//   AContext.Connection.IOHandler.WaitFor('{', false);
   mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
   if (mBufferSize <= 0)
   then exit;

   s := AContext.Connection.IOHandler.ReadString(mBufferSize);
   mTextBuffer.Text := s;
   AContext.Connection.Socket.Close;
   except
     on E: Exception
     do raise Exception.Create(E.Message);
   end;
 finally
   mTextBuffer.Free;
   mMemStream.Free;
   mKunde.Free;
 end;
// if not AContext.Connection.Socket.InputBufferIsEmpty
// then ; //Move(mBuffer,Length(AContext.Connection.Socket.InputBuffer));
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
