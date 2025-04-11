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
    procedure ServerExecute(AContext: TIdContext);
    procedure ServerStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
  private
    fIP: string;
    fPort: Word;
  public
    function GetIP_of_PC(const HostName: string): string;
    procedure Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
    property IP: string read fIP;
    property Port: Word read fPort;
  end;

var
  TCPdata: TTCPdata;

implementation

uses Winsock, JclSysInfo, uMessages, Windows, Forms, IdSocketHandle, IniFiles;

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
//  Server.BoundIP := GetIP(GetLocalComputerName);
//  fIP := GetIP(GetLocalComputerName);


//  mSocket := Server.Bindings.Add;
//  mSocket.IP := IP;
//  mSocket.Port := fPort;

//  fServerMessage:= TTcpMessage.Create;

//  mSendList:= TStringList.Create;
//  mJSONbase:=  TlkJSONbase.Create;
//  mJSONlist:= TlkJSONlist.Create;
//  try
//    try


//      SendMessage(Application.MainForm.Handle,
//                  cOnIPaddress,
//                  Integer(Pointer(IP)),
//                  0);

//      Server.DefaultPort := cPort;
//      Server.Active := true;
//      Server.StartListening;
//  //    Client.BoundIP := GetIP(GetLocalComputerName);
//      Client.Host := GetIP(GetLocalComputerName);
//      Client.Port := cPort;
//      Client.Connect;


      //mJSONnumber := TlkJSONnumber. .Generate(4711);
//      mJSONnumber := TlkJSONobject.Create;
//      mJSONnumber.Add('KundeNr',4711);
//      mJSONnumber.Add('Name','Test-Kunde');
//      mJSONnumber.Add('Strasse','Strasse-Kunde');
//      mJSONlist.Add(mJSONnumber);
//
//      i :=0;
//      s := GenerateReadableText(mJSONnumber, i);
//      mSendList.Text := s;

     // SetLength(mSendBuffer,Length(s));
     // Move(s, mSendBuffer[0],Length(s));
//      IdGlobal.RawToBytesF(mSendBuffer,s,length(mSendBuffer));
      //Client.IOHandler.WriteRFCStrings(mSendBuffer,length(mSendBuffer));
//      Client.IOHandler.WriteRFCStrings(mSendList);
//    except
//      on E: Exception
//      do raise Exception.Create(E.Message);
//    end;
//  finally
//    mSendList.Free;
//    mJSONlist.Free;
//    mJSONbase.Free;
//  end;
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

procedure TTCPdata.Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
var
  mSendList: TStringlist;
  i: integer;
  s: string;
  mSendBuffer: TIdBytes;
begin
  mSendList:= TStringlist.Create();
  try
//    Client.BoundIP := aHostIP;
//    Client.BoundPort := aHostPort;
//    Client.BoundIP := aClientIP;
//    Client.BoundPort := aClientPort;
    try
      Client.ConnectTimeout := 10000;
      Client.Host := aHostIP;
      Client.Port := aHostPort;
  //    Client.Socket.BoundIP := aHostIP;
  //    Client.Socket.BoundPort := aHostPort;
      Client.Connect;
  //    mSendList.Add(aJSON );
      i := 0;
      s := GenerateReadableText(aJSON , i);
      mSendList.Text := s;
//      SetLength(mSendBuffer,Length(s));
//      Move(s, mSendBuffer[0],Length(s));
//      IdGlobal.RawToBytesF(mSendBuffer,s,length(mSendBuffer));
      Client.IOHandler.WriteRFCStrings(mSendList);
//      if(Client.Connected)
//      then Client.Socket.WriteRFCStrings(mSendList);
    //IOHandler.WriteRFCStrings(mSendList)
    except
      on E:Exception
      do raise Exception.Create(E.Message);
    end;
  finally
    if(Client.Connected)
    then Client.Disconnect;

    mSendList.Free;
  end;
end;

procedure TTCPdata.ServerExecute(AContext: TIdContext);
var
  s: string;
  mBuffer: TIdBytes;// TArray<Byte>;
  mBufferChar: array of char;
  mMemStream: TMemoryStream;
  i, mBufferSize: integer;
  mTextBuffer: TStringlist;

  mJSONbase:  TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
begin
 i := SizeOf(AContext.Connection.Socket.InputBuffer);
 mMemStream:= TMemoryStream.Create;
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
//   AContext.Connection.Socket.Close;
   except
     on E: Exception
     do raise Exception.Create(E.Message);
   end;
 finally
   mTextBuffer.Free;
   mMemStream.Free;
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

















