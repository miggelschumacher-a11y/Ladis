unit uProbenAnalysePA;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse;

type
  IProbenAnalysePA = interface(IBasisProbenAnalyse)
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
    function GetAltPA: Integer; stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
    property AltPA: Integer read GetAltPA write SetAltPA;
  end;

  TProbenAnalysePA = class(TProbenAnalyse, IProbenAnalysePA)
  private
    fSafePAPIAnalyse_ID: Integer;
    fSafePA_ID: Integer;
    fPIPABemerkung: string;
    fRechnungNr: Integer;
    fAltPA: Integer;
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
    function GetAltPA: Integer; stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
  public
    constructor Create(aPaNr: Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer);
    function Copy: TProbenAnalysePA;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
    property AltPA: Integer read GetAltPA write SetAltPA;
  end;

  TProbenAnalysePA_Liste = class(TProbenAnalysenListe)
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************* TProbenAnalysePA *************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalysePA.Create(aPaNr: Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer);
begin
  inherited Create( 0, // PB,
                    '', // aPbVersion
                    aPI,
                    IntToStr(aAnalyseNr),
                    '', // aAnalyseName
                    aKundeNr,
                    '', // aKundeName
                    0, //  ADataRowID,
                    aULfd,
                    aPaNr,
                    false, //Genehmigt,
                    '' // Portal-Notizen
                    );
  AltPA := aPaNr;
end;

function TProbenAnalysePA.Copy: TProbenAnalysePA;
begin
  result := TProbenAnalysePA(inherited Copy);
  result.SafePAPIAnalyse_ID := SafePAPIAnalyse_ID;
  result.SafePA_ID := SafePA_ID;
  result.PIPABemerkung := PIPABemerkung;
  result.RechnungNr := RechnungNr;
  result.AltPA := AltPA;
end;

function TProbenAnalysePA.GetAltPA: Integer;
begin
  result := fAltPA;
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

procedure TProbenAnalysePA.SetAltPA(Value: Integer);
begin
  fAltPA := Value;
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
