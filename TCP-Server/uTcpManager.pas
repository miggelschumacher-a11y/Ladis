unit uTcpManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dTcp;

type
  ITcpManager = interface(IInterface)
    procedure Init; stdcall;
    function GetIP: string; stdcall;
    function GetPort: Word; stdcall;
  end;

  TTcpManager = class(TInterfacedObject)
  private
    fTCPdata: TTCPdata;
    fDefaultPort: Integer;
    fPort: Integer;
    fWinHandle: Integer;
  protected
    function GetDefaultPort: Integer; virtual; abstract;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    function GetIP: string; stdcall;
    procedure Init; virtual; stdcall;
    function GetPort: Word; stdcall;
    property TCPdata: TTCPdata read fTCPdata write fTCPdata;
    property DefaultPort: Integer read GetDefaultPort write fDefaultPort;
    property Port: Integer read fPort;
    property WinHandle: Integer read fWinHandle;
  end;


implementation

uses
  IniFiles, uMessages;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpManager **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpManager.Create(aWinHandle: THandle);
begin
  inherited Create;
  fTCPdata := TTCPdata.Create(nil);
  fWinHandle := aWinHandle;
end;

destructor TTcpManager.Destroy;
begin
  FreeAndNil(fTCPdata);
  inherited Destroy;
end;

function TTcpManager.GetIP: string;
begin
  result := TCPdata.IP;
end;

function TTcpManager.GetPort: Word;
begin
  result := TCPData.Server.DefaultPort;
end;

procedure TTcpManager.Init;
var
  mIniFile : TIniFile;
begin
  mIniFile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    fPort := mIniFile.ReadInteger('TCP','Port', DefaultPort);
  finally
    mIniFile.Free;
  end;

  TCPData.Server.DefaultPort := fPort;
  TCPData.Server.StartListening;

  SendMessage(WinHandle,
              cOnIPaddress,
              Integer(Pointer(GetIP)),
              0);
  SendMessage(WinHandle,
              cOnPort,
              Integer(Pointer(TCPData.Server.DefaultPort)),
              0);
end;



end.
