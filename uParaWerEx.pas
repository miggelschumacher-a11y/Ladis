unit uParaWerEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, uParameterEx;

type
  TWerParaEx = class(TInterfacedObject, IParameter)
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
    function GetListNr: Integer; stdcall;
    procedure SetListNr(Value: Integer); stdcall;
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
    property LadisWerPara: ParaWerType read fParaWer write fParaWer;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property ListNr: Integer read GetListNr write SetListNr;
  end;

  TWerParaListe = class(TParaListe)
  end;


implementation

uses
  Sonstig;

{
**************************************************************************************************************************************************************************************************************************************************** TWerParaEx ****************************************************************************************************************************************************************************************************************************************************
}
function TWerParaEx.GetDeaktiviert: Byte;
begin
  result := fParaWer.deaktiviert;
end;

function TWerParaEx.GetListNr: Integer;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

function TWerParaEx.GetNummer: Integer;
begin
  result := fParaWer.Nummer;
end;

function TWerParaEx.GetrwFlag: Byte;
begin
  result := fParaWer.rwFlag;
end;

function TWerParaEx.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TWerParaEx.GetTextD: string;
begin
  result := Trim(Strip(fParaWer.TextD));
end;

function TWerParaEx.GetTextE: string;
begin
  result := Trim(Strip(fParaWer.TextE));
end;

procedure TWerParaEx.SetDeaktiviert(Value: Byte);
begin
  fParaWer.deaktiviert := Value;
end;

procedure TWerParaEx.SetListNr(Value: Integer);
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

procedure TWerParaEx.SetNummer(Value: Integer);
begin
  fParaWer.Nummer := Value;
end;

procedure TWerParaEx.SetrwFlag(Value: Byte);
begin
  fParaWer.rwFlag := Value;
end;

procedure TWerParaEx.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;

procedure TWerParaEx.SetTextD(const Value: string);
begin
  SetStr(Value,fParaWer.TextD,Sizeof(fParaWer.TextD));
end;

procedure TWerParaEx.SetTextE(const Value: string);
begin
  SetStr(Value,fParaWer.TextE,Sizeof(fParaWer.TextE));
end;



end.
