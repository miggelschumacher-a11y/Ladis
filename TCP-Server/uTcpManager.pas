unit uTcpManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,dTcp;

type
  ITcpManager = interface(IInterface)
    procedure Init; stdcall;
  end;

  TTcpManager = class(TInterfacedObject)
  private
    fTCPdata: TTCPdata;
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
    destructor Destroy; override;
    procedure MessageHeader(aJSON: TlkJSONobject); virtual;
    property TCPdata: TTCPdata read fTCPdata write fTCPdata;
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
  IniFiles, IdGlobal;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpManager **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpManager.Create(aWinHandle: THandle);
var
  mIniFile : TIniFile;
begin
  inherited Create;
  fTCPdata := TTCPdata.Create(nil);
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

destructor TTcpManager.Destroy;
begin
  FreeAndNil(fTCPdata);
  inherited Destroy;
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

