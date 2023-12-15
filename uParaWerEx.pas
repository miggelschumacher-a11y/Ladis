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
    destructor Destroy; override;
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
    property LadisWerPara: ParaWerType read fParaWer write fParaWer;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
  end;

  TWerParaListe = class(TParaListe)
  public
    function FindTextD(const aSuchTextD: string; aSorted: Boolean = false): IParameter;
  end;


implementation

uses
  Sonstig;

{
**************************************************************************************************************************************************************************************************************************************************** TWerParaEx ****************************************************************************************************************************************************************************************************************************************************
}
destructor TWerParaEx.Destroy;
var
  i : integer;
begin
  i := 0;
  inherited Destroy;
end;

function TWerParaEx.GetDeaktiviert: Byte;
begin
  result := fParaWer.deaktiviert;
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

{
************************************************************************************************************************************************************************************************************************************************** TWerParaListe ***************************************************************************************************************************************************************************************************************************************************
}
function TWerParaListe.FindTextD(const aSuchTextD: string; aSorted: Boolean = false): IParameter;
var
  mWerParaEx : TWerParaEx;
  mWerParaListe: TWerParaListe;
begin
  mWerParaListe := TWerParaListe.Create();
  mWerParaEx := TWerParaEx.Create();
  try
    mWerParaEx.TextD := aSuchTextD;
    result := inherited FindTextD(mWerParaEx,mWerParaListe,aSorted);
  finally
    mWerParaEx := nil;
    mWerParaListe.Free;
  end;
end;



end.
