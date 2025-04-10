unit uTcpManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,dTcp,IdContext;

type
  TTcpManager = class(TInterfacedObject)
  private
    fDefaultClientPort: Integer;
    fDefaultHostPort: Integer;
    fClientPort: Integer;
    fHostPort: Integer;
    fWinHandle: Integer;
    fPC_Nr: Integer;
    fHostIP: string;
    function GetDefaultClientPort: Integer;
    function GetDefaultHostPort: Integer;
  public
    constructor Create(aWinHandle: THandle);
    procedure ServerExecute(AContext: TIdContext); virtual;
    function GetIP_of_PC(const HostName: string): string;
    procedure MessageHeader(aJSON: TlkJSONobject); virtual;
    property DefaultClientPort: Integer read GetDefaultClientPort write fDefaultClientPort;
    property DefaultHostPort: Integer read GetDefaultHostPort write fDefaultHostPort;
    property ClientPort: Integer read fClientPort write fClientPort;
    property HostPort: Integer read fHostPort write fHostPort;
    property WinHandle: Integer read fWinHandle;
    property PC_Nr: Integer read fPC_Nr write fPC_Nr;
    property HostIP: string read fHostIP write fHostIP;
  end;


implementation

uses
  WinSock,JclSysInfo,IniFiles, IdGlobal;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpManager **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpManager.Create(aWinHandle: THandle);
var
  mIniFile : TIniFile;
begin
  inherited Create;
  fWinHandle := aWinHandle;
  mIniFile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    HostPort := mIniFile.ReadInteger('TCP','HostPort', DefaultHostPort);
    HostIP := mIniFile.ReadString('TCP','Server-IP', '');
    ClientPort := mIniFile.ReadInteger('TCP','ClientPort', DefaultClientPort);
  finally
    mIniFile.Free;
  end;
//  Server-IP=172.16.80.1
end;

function TTcpManager.GetDefaultClientPort: Integer;
begin
  result := 55022;
end;

function TTcpManager.GetDefaultHostPort: Integer;
begin
  result := 55021;
end;

function TTcpManager.GetIP_of_PC(const HostName: string): string;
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

procedure TTcpManager.MessageHeader(aJSON: TlkJSONobject);
begin
  aJSON.Add('PC_Nr',IntToStr(PC_Nr));
end;

procedure TTcpManager.ServerExecute(AContext: TIdContext);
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

end.

