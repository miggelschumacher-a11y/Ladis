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
    fJSONbase: TlkJSONbase;
    fTCPdata: TTCPdata;
    function GetDefaultClientPort: Integer;
    function GetDefaultHostPort: Integer;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    procedure MessageHeader(aJSON: TlkJSONobject); virtual;
    function ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
    property DefaultClientPort: Integer read GetDefaultClientPort write fDefaultClientPort;
    property DefaultHostPort: Integer read GetDefaultHostPort write fDefaultHostPort;
    property ClientPort: Integer read fClientPort write fClientPort;
    property HostPort: Integer read fHostPort write fHostPort;
    property WinHandle: Integer read fWinHandle;
    property PC_Nr: Integer read fPC_Nr write fPC_Nr;
    property HostIP: string read fHostIP write fHostIP;
    property TCPdata: TTCPdata read fTCPdata write fTCPdata;
  end;


implementation

uses
  JclStrings,WinSock,JclSysInfo,IniFiles, IdGlobal, uTcpMessage, uMessages;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpManager **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpManager.Create(aWinHandle: THandle);
var
  mIniFile : TIniFile;
begin
  inherited Create;
  fWinHandle := aWinHandle;
  TCPdata := TTCPdata.Create(nil);
  TCPdata.WinHandle := aWinHandle;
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

destructor TTcpManager.Destroy;
begin
  FreeAndNil(fTCPdata);
  inherited Destroy;
end;

function TTcpManager.ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
var
  tmpIndex: integer;
  tmpStr: {$IF CompilerVersion>=26}WideString{$ELSE}AnsiString{$IFEND};
begin
//  Result:= aDefaultValue;
//
//  if not Assigned(aChild)
//  then exit;
//
//  tmpStr:= (aChild as TlkJSONobject).getString(aName);//{$IF CompilerVersion>=26}getWideString{$ELSE}getString{$IFEND}(Name);
//
//  if tmpStr = '' then
//  begin
//    tmpIndex := (AChild as TlkJSONobject).IndexOfName(aName);
//    if tmpIndex <> -1
//    then Result := (AChild as TlkJSONobject).getString(tmpIndex);
//  end
//  else Result:= tmpStr;
end;

function TTcpManager.GetDefaultClientPort: Integer;
begin
  result := 55022;
end;

function TTcpManager.GetDefaultHostPort: Integer;
begin
  result := 55021;
end;

procedure TTcpManager.MessageHeader(aJSON: TlkJSONobject);
begin
  aJSON.Add('PC_Nr',IntToStr(PC_Nr));
end;

end.

