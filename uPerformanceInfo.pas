unit uPerformanceInfo;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbeConst, uBasisList;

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
    fPI: Int64;
    fRabattPreis: Double;
    fRabattPrz: Double;
    fULfdnr: Integer;
    fKundeNr: Integer;
    fAbschlussZeitpunkt: TDateTime;
    fAbschlussZeitpunktWer: string;
    fDruckZeitpunktPBS: TDateTime;
    fErstellZeitpunktPB: TDateTime;
    fFertigFuerVersandZeitpunkt: TDateTime;
    fGeloescht: Boolean;
    fGLIMS_ImportiertWann: TDateTime;
    fGLIMS_MitarbeiterNr: Integer;
    fGLIMS_SampleNumber: Integer;
    fGLIMS_Schema: string;
    fGLIMS_SiteID: Integer;
    fMitarbeiterNr: Integer;
    fPA: Integer;
    fRabattProzentNeu: Double;
    fVersandZeitpunkt: TDateTime;
    fVersandZeitpunktWer: string;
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
    property PI: Int64 read fPI write fPI;
    property RabattPreis: Double read fRabattPreis write fRabattPreis;
    property RabattPrz: Double read fRabattPrz write fRabattPrz;
    property ULfdnr: Integer read fULfdnr write fULfdnr;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property AbschlussZeitpunkt: TDateTime read fAbschlussZeitpunkt write fAbschlussZeitpunkt;
    property AbschlussZeitpunktWer: string read fAbschlussZeitpunktWer write fAbschlussZeitpunktWer;
    property DruckZeitpunktPBS: TDateTime read fDruckZeitpunktPBS write fDruckZeitpunktPBS;
    property ErstellZeitpunktPB: TDateTime read fErstellZeitpunktPB write fErstellZeitpunktPB;
    property FertigFuerVersandZeitpunkt: TDateTime read fFertigFuerVersandZeitpunkt write fFertigFuerVersandZeitpunkt;
    property Geloescht: Boolean read fGeloescht write fGeloescht;
    property GLIMS_ImportiertWann: TDateTime read fGLIMS_ImportiertWann write fGLIMS_ImportiertWann;
    property GLIMS_MitarbeiterNr: Integer read fGLIMS_MitarbeiterNr write fGLIMS_MitarbeiterNr;
    property GLIMS_SampleNumber: Integer read fGLIMS_SampleNumber write fGLIMS_SampleNumber;
    property GLIMS_Schema: string read fGLIMS_Schema write fGLIMS_Schema;
    property GLIMS_SiteID: Integer read fGLIMS_SiteID write fGLIMS_SiteID;
    property MitarbeiterNr: Integer read fMitarbeiterNr write fMitarbeiterNr;
    property PA: Integer read fPA write fPA;
    property RabattProzentNeu: Double read fRabattProzentNeu write fRabattProzentNeu;
    property VersandZeitpunkt: TDateTime read fVersandZeitpunkt write fVersandZeitpunkt;
    property VersandZeitpunktWer: string read fVersandZeitpunktWer write fVersandZeitpunktWer;
  end;

  TPerformanceInfoList = class(TBasisList<TPerformanceInfo>)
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
  result.AbschlussZeitpunkt := self.AbschlussZeitpunkt;
  result.AbschlussZeitpunktWer := self.AbschlussZeitpunktWer;
  result.ErstellZeitpunktPB := self.ErstellZeitpunktPB;
  result.DruckZeitpunktPBS := self.DruckZeitpunktPBS;
  result.VersandZeitpunkt := self.VersandZeitpunkt;
  result.VersandZeitpunktWer := self.VersandZeitpunktWer;
  result.FertigFuerVersandZeitpunkt := self.FertigFuerVersandZeitpunkt;
  result.PA := self.PA;
  result.GLIMS_SiteID := self.GLIMS_SiteID;
  result.GLIMS_Schema := self.GLIMS_Schema;
  result.GLIMS_SampleNumber := self.GLIMS_SampleNumber;
  result.GLIMS_ImportiertWann := self.GLIMS_ImportiertWann;
  result.MitarbeiterNr := self.MitarbeiterNr;
  result.GLIMS_MitarbeiterNr := self.GLIMS_MitarbeiterNr;
end;


end.
