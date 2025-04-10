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
    fInfo: string;
    function GetDefaultClientPort: Integer;
    function GetDefaultHostPort: Integer;
    procedure DoAnmelden(aJSON: TlkJSONbase);
  public
    constructor Create(aWinHandle: THandle);
    procedure ServerExecute(AContext: TIdContext); virtual;
    function GetIP_of_PC(const HostName: string): string;
    procedure MessageHeader(aJSON: TlkJSONobject); virtual;
    function ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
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
  WinSock,JclSysInfo,IniFiles, IdGlobal, uTcpMessage, uMessages;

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

function TTcpManager.ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
var
  tmpIndex: integer;
  tmpStr: {$IF CompilerVersion>=26}WideString{$ELSE}AnsiString{$IFEND};
begin
  Result:= aDefaultValue;

  if not Assigned(aChild)
  then exit;

  tmpStr:= (aChild as TlkJSONobject).getString(aName);//{$IF CompilerVersion>=26}getWideString{$ELSE}getString{$IFEND}(Name);

  if tmpStr = '' then
  begin
    tmpIndex := (AChild as TlkJSONobject).IndexOfName(aName);
    if tmpIndex <> -1
    then Result := (AChild as TlkJSONobject).getString(tmpIndex);
  end
  else Result:= tmpStr;
end;

procedure TTcpManager.DoAnmelden(aJSON: TlkJSONbase);
begin
  fInfo := Format('%s -> %s %s (%s) hat Ladis gestartet',
                  [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                   ,TlkJSONstring(aJSON.Field['Vorname']).Value
                   ,TlkJSONstring(aJSON.Field['Nachname']).Value
                   ,TlkJSONstring(aJSON.Field['MitarbeitNr']).Value]);

  PostMessage(fWinHandle,cOnInfo,Integer(PChar(fInfo)),0);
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
  i, mZahl, mBufferSize: integer;
  mTextBuffer: TStringlist;
  mItem,mJSONbase: TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mJSONtype: TlkJSONtypes;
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

     mJSONbase := TlkJSON.ParseText(AContext.Connection.IOHandler.ReadString(mBufferSize));

     if not Assigned(mJSONbase)
     then exit;

     mItem := mJSONbase.Field['MessageKategorie'];
     if not Assigned(mItem)
     then exit;

     mZahl := (mItem as TlkJSONnumber).Value;
     case TMessageKategorie(mZahl) of
       TMessageKategorie.mkgAnmelden: DoAnmelden(mJSONbase);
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


       //tmpStr:= (aChild as TlkJSONobject).getString(aName);//{$IF CompilerVersion>=26}getWideString{$ELSE}getString{$IFEND}(Name);

       //s := ChildValueStr(mItem,'MessageKategorie');
//     end;//for

     mTextBuffer.Text := s;
     AContext.Connection.Socket.Close;
   except
     on E: Exception
     do begin
       AContext.Connection.Socket.Close;
       raise Exception.Create(E.Message);
     end;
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

