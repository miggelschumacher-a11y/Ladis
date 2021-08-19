unit uPerformanceInfo;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbeConst;

type
  TPerformanceInfo = class(TInterfacedObject)
  private
    fAnalyseNr: Integer;
    fBezeichnung: string;
    fEinzelpreis: Double;
    fGesamtBrutto: Double;
    fGesamtNetto: Double;
    fMenge: Double;
    fMwstKz: Double;
    fPaketNr: Integer;
    fPaketSubNr: Integer;
    fPI: Integer;
    fRabattPreis: Double;
    fRabattPrz: Double;
    fULfdnr: Integer;
    fKundeNr: Integer;
  public
    function Copy: TPerformanceInfo;
    property AnalyseNr: Integer read fAnalyseNr write fAnalyseNr;
    property Bezeichnung: string read fBezeichnung write fBezeichnung;
    property Einzelpreis: Double read fEinzelpreis write fEinzelpreis;
    property GesamtBrutto: Double read fGesamtBrutto write fGesamtBrutto;
    property GesamtNetto: Double read fGesamtNetto write fGesamtNetto;
    property Menge: Double read fMenge write fMenge;
    property MwstKz: Double read fMwstKz write fMwstKz;
    property PaketNr: Integer read fPaketNr write fPaketNr;
    property PaketSubNr: Integer read fPaketSubNr write fPaketSubNr;
    property PI: Integer read fPI write fPI;
    property RabattPreis: Double read fRabattPreis write fRabattPreis;
    property RabattPrz: Double read fRabattPrz write fRabattPrz;
    property ULfdnr: Integer read fULfdnr write fULfdnr;
    property KundeNr: Integer read fKundeNr write fKundeNr;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TPerformanceInfo *************************************************************************************************************************************************************************************************************************************************
}
function TPerformanceInfo.Copy: TPerformanceInfo;
begin
  result := TPerformanceInfo.Create;
  result.PI := PI;
  result.AnalyseNr := AnalyseNr;
  result.Bezeichnung := Bezeichnung;
  result.Einzelpreis := Einzelpreis;
  result.GesamtBrutto := GesamtBrutto;
  result.GesamtNetto := GesamtNetto;
  result.Menge := Menge;
  result.MwstKz := MwstKz;
  result.PaketNr := PaketNr;
  result.PaketSubNr := PaketSubNr;
  result.RabattPrz := RabattPrz;
  result.RabattPreis := RabattPreis;
  result.ULfdnr := ULfdnr;
  result.KundeNr := KundeNr;
end;



end.
