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
  public
    constructor Create;
    destructor Destroy; override;
    function GetIP: string; stdcall;
    procedure Init; virtual; stdcall; abstract;
    function GetPort: Word; stdcall;
    property TCPdata: TTCPdata read fTCPdata write fTCPdata;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpManager **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpManager.Create;
begin
  inherited Create;
  fTCPdata := TTCPdata.Create(nil);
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
  result := TCPdata.Port;
end;



end.
