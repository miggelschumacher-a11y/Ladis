unit uParaWerEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, uParameterEx;

type
  TParaWerEx = class(TInterfacedObject, IParameter)
  private
    fParaWer: ParaWerType;
    fSatzNr: Integer;
  public
    function GetDeaktiviert: Byte; stdcall;
    function GetNummer: Integer; stdcall;
    function GetrwFlag: Byte; stdcall;
    function GetTextD: string; stdcall;
    function GetTextE: string; stdcall;
    procedure SetDeaktiviert(Value: Byte); stdcall;
    procedure SetNummer(Value: Integer); stdcall;
    procedure SetrwFlag(Value: Byte); stdcall;
    procedure SetTextD(const Value: string); stdcall;
    procedure SetTextE(const Value: string); stdcall;
    function GetSatzNr: Integer; stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
    property ParaWer: ParaWerType read fParaWer write fParaWer;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
  end;


implementation

uses
  Sonstig;

{
**************************************************************************************************************************************************************************************************************************************************** TParaWerEx ****************************************************************************************************************************************************************************************************************************************************
}
function TParaWerEx.GetDeaktiviert: Byte;
begin
  result := ParaWer.deaktiviert;
end;

function TParaWerEx.GetNummer: Integer;
begin
  result := ParaWer.Nummer;
end;

function TParaWerEx.GetrwFlag: Byte;
begin
  result := ParaWer.rwFlag;
end;

function TParaWerEx.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TParaWerEx.GetTextD: string;
begin
  result := ParaWer.TextD;
end;

function TParaWerEx.GetTextE: string;
begin
  result := ParaWer.TextE;
end;

procedure TParaWerEx.SetDeaktiviert(Value: Byte);
begin
  fParaWer.deaktiviert := Value;
end;

procedure TParaWerEx.SetNummer(Value: Integer);
begin
  fParaWer.Nummer := Value;
end;

procedure TParaWerEx.SetrwFlag(Value: Byte);
begin
  fParaWer.rwFlag := Value;
end;

procedure TParaWerEx.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;

procedure TParaWerEx.SetTextD(const Value: string);
begin
  SetStr(Value,fParaWer.TextD,Sizeof(fParaWer.TextD));
end;

procedure TParaWerEx.SetTextE(const Value: string);
begin
  SetStr(Value,fParaWer.TextE,Sizeof(fParaWer.TextE));
end;



end.
