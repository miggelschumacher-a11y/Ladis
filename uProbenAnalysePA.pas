unit uProbenAnalysePA;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse;

type
  IProbenAnalysePA = interface(IBasisProbenAnalyse)
    function GetCmpKunde: Integer; stdcall;
    function GetCmpPA: Integer; stdcall;
    procedure SetCmpKunde(Value: Integer); stdcall;
    procedure SetCmpPA(Value: Integer); stdcall;
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
    property CmpKunde: Integer read GetCmpKunde write SetCmpKunde;
    property CmpPA: Integer read GetCmpPA write SetCmpPA;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
  end;

  TProbenAnalysePA = class(TProbenAnalyse, IProbenAnalysePA)
  private
    fCmpPA: Integer;
    fCmpKunde: Integer;
    fSafePAPIAnalyse_ID: Integer;
    fSafePA_ID: Integer;
    fPIPABemerkung: string;
    fRechnungNr: Integer;
    function GetCmpPA: Integer; stdcall;
    procedure SetCmpPA(Value: Integer); stdcall;
    function GetCmpKunde: Integer; stdcall;
    procedure SetCmpKunde(Value: Integer); stdcall;
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
  public
    property CmpPA: Integer read GetCmpPA write SetCmpPA;
    property CmpKunde: Integer read GetCmpKunde write SetCmpKunde;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
  end;

  TProbenAnalysePA_Liste = class(TProbenAnalysenListe)
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************* TProbenAnalysePA *************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysePA.GetCmpKunde: Integer;
begin
  result := fCmpKunde;
end;

function TProbenAnalysePA.GetCmpPA: Integer;
begin
  result := fCmpPA;
end;

function TProbenAnalysePA.GetPIPABemerkung: string;
begin
  result := fPIPABemerkung;
end;

function TProbenAnalysePA.GetRechnungNr: Integer;
begin
  result := fRechnungNr;
end;

function TProbenAnalysePA.GetSafePAPIAnalyse_ID: Integer;
begin
  result := fSafePAPIAnalyse_ID;
end;

function TProbenAnalysePA.GetSafePA_ID: Integer;
begin
  result := fSafePA_ID;
end;

procedure TProbenAnalysePA.SetCmpKunde(Value: Integer);
begin
  fCmpKunde := Value;
end;

procedure TProbenAnalysePA.SetCmpPA(Value: Integer);
begin
  fCmpPA := Value;
end;

procedure TProbenAnalysePA.SetPIPABemerkung(const Value: string);
begin
  fPIPABemerkung := Value;
end;

procedure TProbenAnalysePA.SetRechnungNr(Value: Integer);
begin
  fRechnungNr := Value;
end;

procedure TProbenAnalysePA.SetSafePAPIAnalyse_ID(Value: Integer);
begin
  fSafePAPIAnalyse_ID := Value;
end;

procedure TProbenAnalysePA.SetSafePA_ID(Value: Integer);
begin
  fSafePA_ID := Value;
end;



end.
