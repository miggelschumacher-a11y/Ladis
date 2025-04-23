unit uTcpManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,dTcp,IdContext,uBasisThreads;

type
  TTcpManager = class(TInterfacedObject)
  private
    fDefaultHostPort: Integer;
    fClientPort: Integer;
    fServerPort: Integer;
    fWinHandle: Integer;
    fHostIP: string;
    fInfo: string;
    fJSONbase: TlkJSONbase;
    fTCPdata: TTCPdata;
    fDefaultClientPort: Integer;
    function GetDefaultHostPort: Integer;
    function GetDefaultClientPort: Integer;
  protected
    type
      TonExecute = procedure of object;
      TTcpThread = class(TBasisThread)
      private
        fonExecute: TonExecute;
      protected
        procedure ExecutePrim; override;
      public
        property onExecute: TonExecute read fonExecute write fonExecute;
      end;

  protected
    fThread: TTcpManager.TTcpThread;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    function ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
    property DefaultHostPort: Integer read GetDefaultHostPort write fDefaultHostPort;
    property ClientPort: Integer read fClientPort write fClientPort;
    property DefaultClientPort: Integer read GetDefaultClientPort write fDefaultClientPort;
    property ServerPort: Integer read fServerPort write fServerPort;
    property WinHandle: Integer read fWinHandle;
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
    ServerPort := mIniFile.ReadInteger('TCP','HostPort', DefaultHostPort);
    HostIP := mIniFile.ReadString('TCP','Server-IP', '');
    ClientPort := mIniFile.ReadInteger('TCP','ClientPort', DefaultClientPort);
  finally
    mIniFile.Free;
  end;
//  Server-IP=172.16.80.1
end;

destructor TTcpManager.Destroy;
begin
  if Assigned(fThread)
  then begin
    fThread.Terminate;
    fThread.WaitFor;
    FreeAndNil(fThread);
  end;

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

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpManager.TTcpThread ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTcpManager.TTcpThread.ExecutePrim;
begin
  if Assigned(onExecute)
  then begin
    Sleep(500);
    onExecute();
  end;//if
end;


end.
