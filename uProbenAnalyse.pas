//  Fachliches Datenmodell für eine einzelne "Probenanalyse" (ein Analyse-/Prüfergebnis
//  zu einer Probe) sowie die Listenklasse zur Verwaltung mehrerer Probenanalysen.
//
//  Zentrale Schlüsselfelder, die in fast allen Methoden wiederkehren:
//    PI    - Kennung des Probeneingangs/Prüfauftrags (zusammengesetzt aus Datum und
//            laufender Nummer, siehe GetPiKey in Probe4.pas). Mehrere Probenanalysen
//            (unterschiedliche ULfd) können zum selben PI gehören.
//    ULfd  - laufende Nummer der einzelnen Analysezeile innerhalb eines PI.
//    PA    - Kennung/Nummer des Prüfauftrags dieser Analysezeile (kann sich im Laufe
//            der Bearbeitung ändern, der vorherige Wert wird in AltPA gesichert).
//    PB    - Nummer des Prüfberichts (inkl. Version über PbVersion/PbMitVersion),
//            zu dem diese Probenanalyse gehört; PB_PDF ist das erzeugte Berichts-PDF.
//    KundeNr / AltKundeNr - aktuelle bzw. vorherige Kundennummer (siehe SyncAltKundeNrZuKundeNr).
//
//  IBasisProbenAnalyse/IProbenAnalyse deklarieren die Properties (Get/Set-Paare) einer
//  einzelnen Probenanalyse; TProbenAnalyse implementiert sie. TProbenAnalysenListe
//  verwaltet eine Liste solcher Probenanalysen inkl. Such- (Find*), Sortier- (Sort*)
//  und gezielter Änderungs-Methoden (Setze*), die jeweils über PI+ULfd adressieren.

unit uProbenAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, VCL.Graphics, VCL.Controls, VCL.Forms, VCL.Dialogs, uHoneytrace,
  System.Generics.Collections, System.Generics.Defaults, uBasisList, Typen, uPruefsatz;

type
  IProbenAnalyse = interface;
  /// <summary>
  /// Signatur für die "Setze-Wert"-Closures, mit denen TProbenAnalysenListe.SetzeProbenAnalyseWert
  /// generisch genau ein Feld einer gefundenen Probenanalyse setzt (siehe SetzeAltPA, SetzePA, ... unten).
  /// </summary>
  TSetzeWertProbenAnalyse = reference to procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant);
  TProbenAnalyseFields = (pafPB_PDF, pafJson);

  /// <summary>
  /// Properties einer einzelnen Probenanalyse ohne die abgeleiteten/berechneten Felder
  /// (die kommen erst in IProbenAnalyse dazu). stdcall, da diese Interfaces auch aus
  /// anderen (COM-artig gebundenen) Modulen heraus verwendet werden.
  /// </summary>
  IBasisProbenAnalyse = interface(IInterface)
    function GetAnalyse: string; stdcall;
    function GetAnalyseName: string; stdcall;
    function GetKundeName: string; stdcall;
    function GetKundeNr: Integer; stdcall;
    function GetPB: Int64; stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetPI: Int64; stdcall;
    procedure SetAnalyse(const Value: string); stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetAnalyseName(Value: string); stdcall;
    function GetAltPA: Integer; stdcall;
    procedure SetKundeName(Value: string); stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    procedure SetKundeNr(Value: Integer); stdcall;
    procedure SetPB(Value: Int64); stdcall;
    procedure SetPI(Value: Int64); stdcall;
    function GetULfd: Integer; stdcall;
    procedure SetULfd(Value: Integer); stdcall;
    function GetID: Integer; stdcall;
    procedure SetID(Value: Integer); stdcall;
    function GetPA: Integer; stdcall;
    procedure SetPA(Value: Integer); stdcall;
    function GetPA_Bemerkung: string; stdcall;
    procedure SetPA_Bemerkung(Value: string); stdcall;
    function GetPA_Version: Integer; stdcall;
    procedure SetPA_Version(Value: Integer); stdcall;
    function GetHoneytraceModus: THoneytraceModus; stdcall;
    procedure SetHoneytraceModus(Value: THoneytraceModus); stdcall;
    function GetAngelegtVon: string; stdcall;
    function GetHoneytraceID: string; stdcall;
    function GetHoneytraceJsonName: string; stdcall;
    function GetPB_PDF: TStream; stdcall;
    function GetPB_PDF_Name: string; stdcall;
    procedure SetAngelegtVon(const Value: string); stdcall;
    procedure SetHoneytraceID(const Value: string); stdcall;
    procedure SetHoneytraceJsonName(const Value: string); stdcall;
    procedure SetPB_PDF(Value: TStream); stdcall;
    procedure SetPB_PDF_Name(const Value: string); stdcall;
    function GetHontraceJsonData: string; stdcall;
    function GetJsonPfad: string; stdcall;
    procedure SetHontraceJsonData(const Value: string); stdcall;
    procedure SetJsonPfad(const Value: string); stdcall;
    function GetHoneytraceBatch: string; stdcall;
    function GetPDF_DB_ID: Integer; stdcall;
    procedure SetHoneytraceBatch(const Value: string); stdcall;
    procedure SetPDF_DB_ID(Value: Integer); stdcall;
    function GetAltKundeNr: Integer; stdcall;
    procedure SetAltKundeNr(Value: Integer); stdcall;
    function GetAbgesendet: Integer; stdcall;
    function GetABSent: Integer; stdcall;
    function GetFibuAusgegeben: Integer; stdcall;
    function GetFuerKunde: Integer; stdcall;
    function GetFuerKundeZ1: Integer; stdcall;
    function GetFuerKundeZ2: Integer; stdcall;
    function GetGenehmigt: Integer; stdcall;
    function GetGesamtergebnis: Integer; stdcall;
    function GetisActive: Integer; stdcall;
    function GetNachuntersuchNr: Integer; stdcall;
    function GetProdukt: string; stdcall;
    function GetStatus: Integer; stdcall;
    function GetStatusLabor: Integer; stdcall;
    function GetTempSnr: Integer; stdcall;
    function GetTerminDatum: TDateTime; stdcall;
    function GetTerminZeit: string; stdcall;
    function GetWennDannTabNr: Integer; stdcall;
    procedure SetAbgesendet(Value: Integer); stdcall;
    procedure SetABSent(Value: Integer); stdcall;
    procedure SetFibuAusgegeben(Value: Integer); stdcall;
    procedure SetFuerKunde(Value: Integer); stdcall;
    procedure SetFuerKundeZ1(Value: Integer); stdcall;
    procedure SetFuerKundeZ2(Value: Integer); stdcall;
    procedure SetGenehmigt(Value: Integer); stdcall;
    procedure SetGesamtergebnis(Value: Integer); stdcall;
    procedure SetisActive(Value: Integer); stdcall;
    procedure SetNachuntersuchNr(Value: Integer); stdcall;
    procedure SetProdukt(const Value: string); stdcall;
    procedure SetStatus(Value: Integer); stdcall;
    procedure SetStatusLabor(Value: Integer); stdcall;
    procedure SetTempSnr(Value: Integer); stdcall;
    procedure SetTerminDatum(Value: TDateTime); stdcall;
    procedure SetTerminZeit(const Value: string); stdcall;
    procedure SetWennDannTabNr(Value: Integer); stdcall;
    function GetPruefErgebnis: Integer; stdcall;
    procedure SetPruefErgebnis(Value: Integer); stdcall;
    function GetZusatzPB4KundNr: Integer; stdcall;
    procedure SetZusatzPB4KundNr(Value: Integer); stdcall;
    function GetAbschlussDatum: TDateTime; stdcall;
    function GetAkkreditiert: Integer; stdcall;
    function GetBeginnDatum: TDateTime; stdcall;
    function GetBeginnWer: Integer; stdcall;
    function GetBeurteilung: string; stdcall;
    function GetEndeDatum: TDateTime; stdcall;
    function GetEndeWer: Integer; stdcall;
    function GetEnde_Zeit: string; stdcall;
    function GetErfassKz: Integer; stdcall;
    function GetErgebnisTextNr(Index: Integer): Integer; stdcall;
    function GetHistorie: string; stdcall;
    function GetKundenAuftrag: string; stdcall;
    function GetPBGenehmigung_Datum: TDateTime; stdcall;
    function GetPBGenehmigung_Genehmigt: Integer; stdcall;
    function GetPBGenehmigung_Wer: Integer; stdcall;
    function GetPBGenehmigung_Zeit: string; stdcall;
    function GetPiInLabor_DatumAus: TDateTime; stdcall;
    function GetPiInLabor_DatumIn: TDateTime; stdcall;
    function GetPiInLabor_Status: Integer; stdcall;
    function GetPiInLabor_WerAus: Integer; stdcall;
    function GetPiInLabor_WerIn: Integer; stdcall;
    function GetPiInLabor_ZeitAus: string; stdcall;
    function GetPiInLabor_ZeitIn: string; stdcall;
    function GetPI_Lfd: Integer; stdcall;
    function GetPOA: Int64; stdcall;
    function GetPruefauftragKategorie: Integer; stdcall;
    function GetStandardTextVerwenden: Integer; stdcall;
    function GetUnterauftrag: Integer; stdcall;
    function GetUnterauftragWer: Integer; stdcall;
    function GetUnterschriftNr: Integer; stdcall;
    function GetVersandDatum: TDateTime; stdcall;
    procedure SetAbschlussDatum(Value: TDateTime); stdcall;
    procedure SetAkkreditiert(Value: Integer); stdcall;
    procedure SetBeginnDatum(Value: TDateTime); stdcall;
    procedure SetBeginnWer(Value: Integer); stdcall;
    procedure SetBeurteilung(const Value: string); stdcall;
    procedure SetEndeDatum(Value: TDateTime); stdcall;
    procedure SetEndeWer(Value: Integer); stdcall;
    procedure SetEnde_Zeit(const Value: string); stdcall;
    procedure SetErfassKz(Value: Integer); stdcall;
    procedure SetErgebnisTextNr(Index: Integer; Value: Integer); stdcall;
    procedure SetHistorie(const Value: string); stdcall;
    procedure SetKundenAuftrag(const Value: string); stdcall;
    procedure SetPBGenehmigung_Datum(Value: TDateTime); stdcall;
    procedure SetPBGenehmigung_Genehmigt(Value: Integer); stdcall;
    procedure SetPBGenehmigung_Wer(Value: Integer); stdcall;
    procedure SetPBGenehmigung_Zeit(const Value: string); stdcall;
    procedure SetPiInLabor_DatumAus(Value: TDateTime); stdcall;
    procedure SetPiInLabor_DatumIn(Value: TDateTime); stdcall;
    procedure SetPiInLabor_Status(Value: Integer); stdcall;
    procedure SetPiInLabor_WerAus(Value: Integer); stdcall;
    procedure SetPiInLabor_WerIn(Value: Integer); stdcall;
    procedure SetPiInLabor_ZeitAus(const Value: string); stdcall;
    procedure SetPiInLabor_ZeitIn(const Value: string); stdcall;
    procedure SetPI_Lfd(Value: Integer); stdcall;
    procedure SetPOA(Value: Int64); stdcall;
    procedure SetPruefauftragKategorie(Value: Integer); stdcall;
    procedure SetStandardTextVerwenden(Value: Integer); stdcall;
    procedure SetUnterauftrag(Value: Integer); stdcall;
    procedure SetUnterauftragWer(Value: Integer); stdcall;
    procedure SetUnterschriftNr(Value: Integer); stdcall;
    procedure SetVersandDatum(Value: TDateTime); stdcall;
    function GetBeginnZeit: string; stdcall;
    procedure SetBeginnZeit(const Value: string); stdcall;
    function GetPbVersionAsInt: Integer;
    procedure SetPbVersionAsInt(Value: Integer);
    function GetPbVersion: string; stdcall;
    procedure SetPbVersion(const Value: string); stdcall;
    function GetFixListe: TStringlist; stdcall;
    procedure SetFixListe(Value: TStringlist); stdcall;
    function GetLadisPruef: PruefType; stdcall;
    procedure SetLadisPruef(Value: PruefType); stdcall;
    function GetRefVersionText: Integer; stdcall;
    procedure SetRefVersionText(Value: Integer); stdcall;
    /// <summary>
    /// Freitext-Bemerkung zur PI/PA-Zuordnung dieser Analysezeile.
    /// </summary>
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    /// <summary>
    /// vorherige PA-Nummer, bevor sie zuletzt geändert wurde (siehe SyncAltPAzuPA).
    /// </summary>
    property AltPA: Integer read GetAltPA write SetAltPA;
    /// <summary>
    /// Kennung/Nummer der durchgeführten Analyse bzw. Prüfmethode (siehe GetAnalyseAsInt).
    /// </summary>
    property Analyse: string read GetAnalyse write SetAnalyse;
    /// <summary>
    /// Nummer des Prüfberichts (Prüfberichts-Nr., "PB"), zu dem diese Analysezeile gehört.
    /// </summary>
    property PB: Int64 read GetPB write SetPB;
    /// <summary>
    /// Kennung des Probeneingangs/Prüfauftrags ("PI"), zu dem diese Analysezeile gehört.
    /// </summary>
    property PI: Int64 read GetPI write SetPI;
    /// <summary>
    /// Klartextbezeichnung der Analyse/Prüfmethode.
    /// </summary>
    property AnalyseName: string read GetAnalyseName write SetAnalyseName;
    /// <summary>
    /// Name des Kunden.
    /// </summary>
    property KundeName: string read GetKundeName write SetKundeName;
    /// <summary>
    /// aktuelle Kundennummer.
    /// </summary>
    property KundeNr: Integer read GetKundeNr write SetKundeNr;
    /// <summary>
    /// laufende Nummer dieser Analysezeile innerhalb des PI.
    /// </summary>
    property ULfd: Integer read GetULfd write SetULfd;
    /// <summary>
    /// technischer Primärschlüssel des Datensatzes.
    /// </summary>
    property ID: Integer read GetID write SetID;
    /// <summary>
    /// aktuelle Prüfauftrags-Nummer.
    /// </summary>
    property PA: Integer read GetPA write SetPA;
    /// <summary>
    /// Bemerkung zum Prüfauftrag.
    /// </summary>
    property PA_Bemerkung: string read GetPA_Bemerkung write SetPA_Bemerkung;
    /// <summary>
    /// Versionsnummer des Prüfauftrags.
    /// </summary>
    property PA_Version: Integer read GetPA_Version write SetPA_Version;
    /// <summary>
    /// Status der Anbindung an die externe "Honeytrace"-Schnittstelle.
    /// </summary>
    property HoneytraceModus: THoneytraceModus read GetHoneytraceModus write SetHoneytraceModus;
    /// <summary>
    /// Kürzel/Name der Person, die den Datensatz angelegt hat.
    /// </summary>
    property AngelegtVon: string read GetAngelegtVon write SetAngelegtVon;
    /// <summary>
    /// externe Kennung im Honeytrace-System.
    /// </summary>
    property HoneytraceID: string read GetHoneytraceID write SetHoneytraceID;
    /// <summary>
    /// Dateiname der zugehörigen Honeytrace-JSON-Datei.
    /// </summary>
    property HoneytraceJsonName: string read GetHoneytraceJsonName write SetHoneytraceJsonName;
    /// <summary>
    /// erzeugtes Prüfbericht-PDF als Datenstrom.
    /// </summary>
    property PB_PDF: TStream read GetPB_PDF write SetPB_PDF;
    /// <summary>
    /// Dateiname des Prüfbericht-PDFs.
    /// </summary>
    property PB_PDF_Name: string read GetPB_PDF_Name write SetPB_PDF_Name;
    /// <summary>
    /// Rohinhalt der Honeytrace-JSON-Daten.
    /// </summary>
    property HontraceJsonData: string read GetHontraceJsonData write SetHontraceJsonData;
    /// <summary>
    /// Dateisystempfad zur JSON-Datei.
    /// </summary>
    property JsonPfad: string read GetJsonPfad write SetJsonPfad;
    /// <summary>
    /// Batch-/Stapelkennung für die Honeytrace-Übertragung.
    /// </summary>
    property HoneytraceBatch: string read GetHoneytraceBatch write SetHoneytraceBatch;
    /// <summary>
    /// Datenbank-ID des gespeicherten PDF-Dokuments.
    /// </summary>
    property PDF_DB_ID: Integer read GetPDF_DB_ID write SetPDF_DB_ID;
    /// <summary>
    /// vorherige Kundennummer, bevor sie zuletzt geändert wurde (siehe SyncAltKundeNrZuKundeNr).
    /// </summary>
    property AltKundeNr: Integer read GetAltKundeNr write SetAltKundeNr;
    /// <summary>
    /// Flag: Prüfbericht wurde versendet.
    /// </summary>
    property Abgesendet: Integer read GetAbgesendet write SetAbgesendet;
    /// <summary>
    /// Flag: per Autobericht/E-Mail versendet.
    /// </summary>
    property ABSent: Integer read GetABSent write SetABSent;
    /// <summary>
    /// Flag: an die Finanzbuchhaltung ausgegeben/abgerechnet.
    /// </summary>
    property FibuAusgegeben: Integer read GetFibuAusgegeben write SetFibuAusgegeben;
    /// <summary>
    /// legt fest, für welchen der (bis zu drei) Kunden dieser Datensatz bestimmt ist (0/1/2, vgl. FuerKundeZ1/Z2).
    /// </summary>
    property FuerKunde: Integer read GetFuerKunde write SetFuerKunde;
    /// <summary>
    /// wie FuerKunde, für Zusatzkunde 1.
    /// </summary>
    property FuerKundeZ1: Integer read GetFuerKundeZ1 write SetFuerKundeZ1;
    /// <summary>
    /// wie FuerKunde, für Zusatzkunde 2.
    /// </summary>
    property FuerKundeZ2: Integer read GetFuerKundeZ2 write SetFuerKundeZ2;
    /// <summary>
    /// Flag: Ergebnis wurde genehmigt (0/1).
    /// </summary>
    property Genehmigt: Integer read GetGenehmigt write SetGenehmigt;
    /// <summary>
    /// Gesamtbewertung/-ergebnis der Analyse.
    /// </summary>
    property Gesamtergebnis: Integer read GetGesamtergebnis write SetGesamtergebnis;
    /// <summary>
    /// Flag: Datensatz ist aktiv (nicht storniert/archiviert).
    /// </summary>
    property isActive: Integer read GetisActive write SetisActive;
    /// <summary>
    /// Nummer der Nachuntersuchung, falls diese Analyse eine Nachuntersuchung ist.
    /// </summary>
    property NachuntersuchNr: Integer read GetNachuntersuchNr write SetNachuntersuchNr;
    /// <summary>
    /// Produktbezeichnung der Probe.
    /// </summary>
    property Produkt: string read GetProdukt write SetProdukt;
    /// <summary>
    /// Bearbeitungsstatus der Analyse.
    /// </summary>
    property Status: Integer read GetStatus write SetStatus;
    /// <summary>
    /// Status im Labor-Workflow (z. B. in Bearbeitung, abgeschlossen).
    /// </summary>
    property StatusLabor: Integer read GetStatusLabor write SetStatusLabor;
    /// <summary>
    /// interne/temporäre Sortiernummer.
    /// </summary>
    property TempSnr: Integer read GetTempSnr write SetTempSnr;
    /// <summary>
    /// geplantes Bearbeitungs-/Fertigstellungsdatum.
    /// </summary>
    property TerminDatum: TDateTime read GetTerminDatum write SetTerminDatum;
    /// <summary>
    /// Uhrzeit zu TerminDatum.
    /// </summary>
    property TerminZeit: string read GetTerminZeit write SetTerminZeit;
    /// <summary>
    /// Verweis auf eine "Wenn-Dann"-Regeltabelle (bedingte Prüfregeln).
    /// </summary>
    property WennDannTabNr: Integer read GetWennDannTabNr write SetWennDannTabNr;
    /// <summary>
    /// codiertes Prüfergebnis.
    /// </summary>
    property PruefErgebnis: Integer read GetPruefErgebnis write SetPruefErgebnis;
    /// <summary>
    /// Kundennummer für einen zusätzlichen Prüfbericht.
    /// </summary>
    property ZusatzPB4KundNr: Integer read GetZusatzPB4KundNr write SetZusatzPB4KundNr;
    /// <summary>
    /// Datum, an dem die Analyse abgeschlossen wurde.
    /// </summary>
    property AbschlussDatum: TDateTime read GetAbschlussDatum write SetAbschlussDatum;
    /// <summary>
    /// Flag: akkreditierte (zertifizierte) Prüfung.
    /// </summary>
    property Akkreditiert: Integer read GetAkkreditiert write SetAkkreditiert;
    /// <summary>
    /// Datum, an dem die Analyse begonnen wurde.
    /// </summary>
    property BeginnDatum: TDateTime read GetBeginnDatum write SetBeginnDatum;
    /// <summary>
    /// Kürzel/ID der Person, die die Analyse begonnen hat.
    /// </summary>
    property BeginnWer: Integer read GetBeginnWer write SetBeginnWer;
    /// <summary>
    /// textliche Beurteilung des Ergebnisses.
    /// </summary>
    property Beurteilung: string read GetBeurteilung write SetBeurteilung;
    /// <summary>
    /// Datum, an dem die Analyse beendet wurde.
    /// </summary>
    property EndeDatum: TDateTime read GetEndeDatum write SetEndeDatum;
    /// <summary>
    /// Kürzel/ID der Person, die die Analyse beendet hat.
    /// </summary>
    property EndeWer: Integer read GetEndeWer write SetEndeWer;
    /// <summary>
    /// Uhrzeit zu EndeDatum.
    /// </summary>
    property Ende_Zeit: string read GetEnde_Zeit write SetEnde_Zeit;
    /// <summary>
    /// Erfassungskennzeichen (wie/von wem die Werte erfasst wurden).
    /// </summary>
    property ErfassKz: Integer read GetErfassKz write SetErfassKz;
    /// <summary>
    /// bis zu 5 Verweise auf hinterlegte Ergebnistexte, indiziert 1..5 (siehe fErgebnisTextNummern).
    /// </summary>
    property ErgebnisTextNr[Index: Integer]: Integer read GetErgebnisTextNr write SetErgebnisTextNr;
    /// <summary>
    /// Änderungshistorie/Protokoll dieser Analysezeile.
    /// </summary>
    property Historie: string read GetHistorie write SetHistorie;
    /// <summary>
    /// Auftragsnummer/-referenz des Kunden.
    /// </summary>
    property KundenAuftrag: string read GetKundenAuftrag write SetKundenAuftrag;
    /// <summary>
    /// Datum der Prüfbericht-Genehmigung.
    /// </summary>
    property PBGenehmigung_Datum: TDateTime read GetPBGenehmigung_Datum write SetPBGenehmigung_Datum;
    /// <summary>
    /// Flag: Prüfbericht wurde genehmigt.
    /// </summary>
    property PBGenehmigung_Genehmigt: Integer read GetPBGenehmigung_Genehmigt write SetPBGenehmigung_Genehmigt;
    /// <summary>
    /// Kürzel/ID des Genehmigenden.
    /// </summary>
    property PBGenehmigung_Wer: Integer read GetPBGenehmigung_Wer write SetPBGenehmigung_Wer;
    /// <summary>
    /// Uhrzeit der Prüfbericht-Genehmigung.
    /// </summary>
    property PBGenehmigung_Zeit: string read GetPBGenehmigung_Zeit write SetPBGenehmigung_Zeit;
    /// <summary>
    /// Datum, an dem die Probe (PI) im Labor ausgebucht wurde.
    /// </summary>
    property PiInLabor_DatumAus: TDateTime read GetPiInLabor_DatumAus write SetPiInLabor_DatumAus;
    /// <summary>
    /// Datum, an dem die Probe (PI) im Labor eingebucht wurde.
    /// </summary>
    property PiInLabor_DatumIn: TDateTime read GetPiInLabor_DatumIn write SetPiInLabor_DatumIn;
    /// <summary>
    /// Status der Probe bezüglich Ein-/Ausbuchung im Labor.
    /// </summary>
    property PiInLabor_Status: Integer read GetPiInLabor_Status write SetPiInLabor_Status;
    /// <summary>
    /// Kürzel/ID, wer die Probe im Labor ausgebucht hat.
    /// </summary>
    property PiInLabor_WerAus: Integer read GetPiInLabor_WerAus write SetPiInLabor_WerAus;
    /// <summary>
    /// Kürzel/ID, wer die Probe im Labor eingebucht hat.
    /// </summary>
    property PiInLabor_WerIn: Integer read GetPiInLabor_WerIn write SetPiInLabor_WerIn;
    /// <summary>
    /// Uhrzeit zu PiInLabor_DatumAus.
    /// </summary>
    property PiInLabor_ZeitAus: string read GetPiInLabor_ZeitAus write SetPiInLabor_ZeitAus;
    /// <summary>
    /// Uhrzeit zu PiInLabor_DatumIn.
    /// </summary>
    property PiInLabor_ZeitIn: string read GetPiInLabor_ZeitIn write SetPiInLabor_ZeitIn;
    /// <summary>
    /// laufende Nummer auf PI-Ebene (analog zu ULfd auf Analyseebene).
    /// </summary>
    property PI_Lfd: Integer read GetPI_Lfd write SetPI_Lfd;
    /// <summary>
    /// Kennung eines übergeordneten Auftrags/Vorgangs (siehe Verwendung an den Aufrufstellen).
    /// </summary>
    property POA: Int64 read GetPOA write SetPOA;
    /// <summary>
    /// Kategorie/Klassifizierung des Prüfauftrags.
    /// </summary>
    property PruefauftragKategorie: Integer read GetPruefauftragKategorie write SetPruefauftragKategorie;
    /// <summary>
    /// Flag: Standardtext statt individuellem Text auf dem Prüfbericht verwenden.
    /// </summary>
    property StandardTextVerwenden: Integer read GetStandardTextVerwenden write SetStandardTextVerwenden;
    /// <summary>
    /// Flag: es handelt sich um einen Unterauftrag.
    /// </summary>
    property Unterauftrag: Integer read GetUnterauftrag write SetUnterauftrag;
    /// <summary>
    /// Kürzel/ID, wer den Unterauftrag vergeben hat.
    /// </summary>
    property UnterauftragWer: Integer read GetUnterauftragWer write SetUnterauftragWer;
    /// <summary>
    /// Verweis auf die auf dem Prüfbericht zu verwendende Unterschrift.
    /// </summary>
    property UnterschriftNr: Integer read GetUnterschriftNr write SetUnterschriftNr;
    /// <summary>
    /// Datum des Versands.
    /// </summary>
    property VersandDatum: TDateTime read GetVersandDatum write SetVersandDatum;
    /// <summary>
    /// Uhrzeit zu BeginnDatum.
    /// </summary>
    property BeginnZeit: string read GetBeginnZeit write SetBeginnZeit;
    /// <summary>
    /// PbVersion als Zahl interpretiert (siehe TVersion.PbVersionInt).
    /// </summary>
    property PbVersionAsInt: Integer read GetPbVersionAsInt write SetPbVersionAsInt;
    /// <summary>
    /// Versionskennzeichen des Prüfberichts (z. B. Buchstaben-/Zahlensuffix zu PB).
    /// </summary>
    property PbVersion: string read GetPbVersion write SetPbVersion;
    /// <summary>
    /// Liste fester Zusatzwerte je Probenanalyse.
    /// </summary>
    property FixListe: TStringlist read GetFixListe write SetFixListe;
    /// <summary>
    /// der zugrunde liegende (Legacy-)Prüfsatz-Record.
    /// </summary>
    property LadisPruef: PruefType read GetLadisPruef write SetLadisPruef;
    /// <summary>
    /// Verweis auf einen Referenz-/Versionstext.
    /// </summary>
    property RefVersionText: Integer read GetRefVersionText write SetRefVersionText;
  end;

  /// <summary>
  /// Erweitert IBasisProbenAnalyse um abgeleitete/berechnete Properties sowie Copy
  /// (liefert eine vollständig unabhängige Kopie dieser Probenanalyse, siehe TProbenAnalyse.Copy).
  /// </summary>
  IProbenAnalyse = interface(IBasisProbenAnalyse)
    function GetPbMitVersion: string;
    function Copy: IProbenAnalyse;
    function GetDataRowID: Integer; stdcall;
    procedure SetDataRowID(Value: Integer); stdcall;
    function GetFehlerInfo: string; stdcall;
    procedure SetFehlerInfo(const Value: string); stdcall;
    /// <summary>
    /// Die ID eines Clientdatasets
    /// </summary>
    property DataRowID: Integer read GetDataRowID write SetDataRowID;
    /// <summary>
    /// PB (Prüfberichtsnummer) und PbVersion zu einem Anzeigestring zusammengefasst, z. B. "12345A".
    /// </summary>
    property PbMitVersion: string read GetPbMitVersion;
    /// <summary>
    /// Freitext einer zuletzt aufgetretenen Fehlermeldung zu dieser Probenanalyse.
    /// </summary>
    property FehlerInfo: string read GetFehlerInfo write SetFehlerInfo;
  end;

  TProbenAnalyse = class(TInterfacedObject, IProbenAnalyse)
  private
      fAnalyse: string;
      fPB: Int64;
      fPI: Int64;
      fAnalyseName: string;
      fAltPA: Integer;
      fDataRowID: Integer;
      fKundeName: string;
      fAltKundeNr: Integer;
      fKundeNr: Integer;
      fID: Integer;
      fULfd: Integer;
      fFehlerInfo: string;
      fGenehmigt: Integer;
      fPA: Integer;
      fPortalNotizen: string;
      fPA_Bemerkung: string;
      fPA_Version: Integer;
      fHoneytraceModus: THoneytraceModus;
      fPIPABemerkung: string;
      fAngelegtVon: string;
      fHoneytraceID: string;
      fHoneytraceJsonName: string;
      fPB_PDF: TStream;
      fPB_PDF_Name: string;
      fHontraceJsonData: string;
      fJsonPfad: string;
      fHoneytraceBatch: string;
      fPDF_DB_ID: Integer;
      fPA_Datum: TDateTime;
      fAbgesendet: Integer;
      fABSent: Integer;
      fFibuAusgegeben: Integer;
      fFuerKunde: Integer;
      fFuerKundeZ1: Integer;
      fFuerKundeZ2: Integer;
      fGenehmigt1: Integer;
      fGesamtergebnis: Integer;
      fisActive: Integer;
      fNachuntersuchNr: Integer;
      fProdukt: string;
      fStatusLabor: Integer;
      fTempSnr: Integer;
      fTerminDatum: TDateTime;
      fTerminZeit: string;
      fWennDannTabNr: Integer;
      fZusatzPB4KundNr: Integer;
      fPruefErgebnis: Integer;
      fStatus: Integer;
      fAbschlussDatum: TDateTime;
      fAkkreditiert: Integer;
      fBeginnDatum: TDateTime;
      fBeginnWer: Integer;
      fBeurteilung: string;
      fEndeDatum: TDateTime;
      fEndeWer: Integer;
      fEnde_Zeit: string;
      fErfassKz: Integer;
      fErgebnisTextNummern: array[1..5] of integer;
      fHistorie: string;
      fKundenAuftrag: string;
      fPBGenehmigung_Datum: TDateTime;
      fPBGenehmigung_Genehmigt: Integer;
      fPBGenehmigung_Wer: Integer;
      fPBGenehmigung_Zeit: string;
      fPbMitVersion: string;
      fPiInLabor_DatumAus: TDateTime;
      fPiInLabor_DatumIn: TDateTime;
      fPiInLabor_Status: Integer;
      fPiInLabor_WerAus: Integer;
      fPiInLabor_WerIn: Integer;
      fPiInLabor_ZeitAus: string;
      fPiInLabor_ZeitIn: string;
      fPI_Lfd: Integer;
      fPOA: Int64;
      fPruefauftragKategorie: Integer;
      fStandardTextVerwenden: Integer;
      fUnterauftrag: Integer;
      fUnterauftragWer: Integer;
      fUnterschriftNr: Integer;
      fVersandDatum: TDateTime;
      fBeginnZeit: string;
      fPbVersionObject: TVersion;
      fFixListe: TStringlist;
      fLadisPruef: PruefType;
      fRefVersionText: Integer;
    function GetAltPA: Integer; stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    function GetPbMitVersion: string;
    function GetAnalyse: string; stdcall;
    function GetAnalyseName: string; stdcall;
    function GetKundeName: string; stdcall;
    function GetAltKundeNr: Integer; stdcall;
    function GetKundeNr: Integer; stdcall;
    function GetPB: Int64; stdcall;
    function GetPbVersion: string; stdcall;
    function GetPI: Int64; stdcall;
    procedure SetAnalyse(const Value: string); stdcall;
    procedure SetAnalyseName(Value: string); stdcall;
    procedure SetKundeName(Value: string); stdcall;
    procedure SetAltKundeNr(Value: Integer); stdcall;
    procedure SetKundeNr(Value: Integer); stdcall;
    procedure SetPB(Value: Int64); stdcall;
    procedure SetPI(Value: Int64); stdcall;
    function GetDataRowID: Integer; stdcall;
    procedure SetDataRowID(Value: Integer); stdcall;
    procedure SetPbVersion(const Value: string); stdcall;
    function GetULfd: Integer; stdcall;
    function GetFehlerInfo: string; stdcall;
    procedure SetFehlerInfo(const Value: string); stdcall;
    function GetID: Integer; stdcall;
    procedure SetID(Value: Integer); stdcall;
    function GetAnalyseAsInt: Integer;
    function GetPA: Integer; stdcall;
    procedure SetPA(Value: Integer); stdcall;
    function GetPA_Bemerkung: string; stdcall;
    procedure SetPA_Bemerkung(Value: string); stdcall;
    procedure SetULfd(Value: Integer); stdcall;
    function GetPA_Version: Integer; stdcall;
    procedure SetPA_Version(Value: Integer); stdcall;
    function GetHoneytraceModus: THoneytraceModus; stdcall;
    procedure SetHoneytraceModus(Value: THoneytraceModus); stdcall;
    function GetPIPABemerkung: string; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    function GetAngelegtVon: string; stdcall;
    function GetHoneytraceID: string; stdcall;
    function GetHoneytraceJsonName: string; stdcall;
    function GetPB_PDF: TStream; stdcall;
    function GetPB_PDF_Name: string; stdcall;
    procedure SetAngelegtVon(const Value: string); stdcall;
    procedure SetHoneytraceID(const Value: string); stdcall;
    procedure SetHoneytraceJsonName(const Value: string); stdcall;
    procedure SetPB_PDF(Value: TStream); stdcall;
    procedure SetPB_PDF_Name(const Value: string); stdcall;
    function GetHontraceJsonData: string; stdcall;
    function GetJsonPfad: string; stdcall;
    procedure SetHontraceJsonData(const Value: string); stdcall;
    procedure SetJsonPfad(const Value: string); stdcall;
    function GetHoneytraceBatch: string; stdcall;
    function GetPDF_DB_ID: Integer; stdcall;
    procedure SetHoneytraceBatch(const Value: string); stdcall;
    procedure SetPDF_DB_ID(Value: Integer); stdcall;
    function GetAbgesendet: Integer; stdcall;
    function GetABSent: Integer; stdcall;
    function GetFibuAusgegeben: Integer; stdcall;
    function GetFuerKunde: Integer; stdcall;
    function GetFuerKundeZ1: Integer; stdcall;
    function GetFuerKundeZ2: Integer; stdcall;
    function GetGenehmigt: Integer; stdcall;
    function GetGesamtergebnis: Integer; stdcall;
    function GetisActive: Integer; stdcall;
    function GetNachuntersuchNr: Integer; stdcall;
    function GetProdukt: string; stdcall;
    function GetPruefErgebnis: Integer; stdcall;
    function GetStatus: Integer; stdcall;
    function GetStatusLabor: Integer; stdcall;
    function GetTempSnr: Integer; stdcall;
    function GetTerminDatum: TDateTime; stdcall;
    function GetTerminZeit: string; stdcall;
    function GetWennDannTabNr: Integer; stdcall;
    procedure SetAbgesendet(Value: Integer); stdcall;
    procedure SetABSent(Value: Integer); stdcall;
    procedure SetFibuAusgegeben(Value: Integer); stdcall;
    procedure SetFuerKunde(Value: Integer); stdcall;
    procedure SetFuerKundeZ1(Value: Integer); stdcall;
    procedure SetFuerKundeZ2(Value: Integer); stdcall;
    procedure SetGenehmigt(Value: Integer); stdcall;
    procedure SetGesamtergebnis(Value: Integer); stdcall;
    procedure SetisActive(Value: Integer); stdcall;
    procedure SetNachuntersuchNr(Value: Integer); stdcall;
    procedure SetProdukt(const Value: string); stdcall;
    procedure SetPruefErgebnis(Value: Integer); stdcall;
    procedure SetStatus(Value: Integer); stdcall;
    procedure SetStatusLabor(Value: Integer); stdcall;
    procedure SetTempSnr(Value: Integer); stdcall;
    procedure SetTerminDatum(Value: TDateTime); stdcall;
    procedure SetTerminZeit(const Value: string); stdcall;
    procedure SetWennDannTabNr(Value: Integer); stdcall;
    function GetZusatzPB4KundNr: Integer; stdcall;
    procedure SetZusatzPB4KundNr(Value: Integer); stdcall;
    function GetAbschlussDatum: TDateTime; stdcall;
    function GetAkkreditiert: Integer; stdcall;
    function GetBeginnDatum: TDateTime; stdcall;
    function GetBeginnWer: Integer; stdcall;
    function GetBeurteilung: string; stdcall;
    function GetEndeDatum: TDateTime; stdcall;
    function GetEndeWer: Integer; stdcall;
    function GetEnde_Zeit: string; stdcall;
    function GetErfassKz: Integer; stdcall;
    function GetErgebnisTextNr(Index: Integer): Integer; stdcall;
    function GetHistorie: string; stdcall;
    function GetKundenAuftrag: string; stdcall;
    function GetPBGenehmigung_Datum: TDateTime; stdcall;
    function GetPBGenehmigung_Genehmigt: Integer; stdcall;
    function GetPBGenehmigung_Wer: Integer; stdcall;
    function GetPBGenehmigung_Zeit: string; stdcall;
    function GetPiInLabor_DatumAus: TDateTime; stdcall;
    function GetPiInLabor_DatumIn: TDateTime; stdcall;
    function GetPiInLabor_Status: Integer; stdcall;
    function GetPiInLabor_WerAus: Integer; stdcall;
    function GetPiInLabor_WerIn: Integer; stdcall;
    function GetPiInLabor_ZeitAus: string; stdcall;
    function GetPiInLabor_ZeitIn: string; stdcall;
    function GetPI_Lfd: Integer; stdcall;
    function GetPOA: Int64; stdcall;
    function GetPruefauftragKategorie: Integer; stdcall;
    function GetStandardTextVerwenden: Integer; stdcall;
    function GetUnterauftrag: Integer; stdcall;
    function GetUnterauftragWer: Integer; stdcall;
    function GetUnterschriftNr: Integer; stdcall;
    function GetVersandDatum: TDateTime; stdcall;
    procedure SetAbschlussDatum(Value: TDateTime); stdcall;
    procedure SetAkkreditiert(Value: Integer); stdcall;
    procedure SetBeginnDatum(Value: TDateTime); stdcall;
    procedure SetBeginnWer(Value: Integer); stdcall;
    procedure SetBeurteilung(const Value: string); stdcall;
    procedure SetEndeDatum(Value: TDateTime); stdcall;
    procedure SetEndeWer(Value: Integer); stdcall;
    procedure SetEnde_Zeit(const Value: string); stdcall;
    procedure SetErfassKz(Value: Integer); stdcall;
    procedure SetErgebnisTextNr(Index: Integer; Value: Integer); stdcall;
    procedure SetHistorie(const Value: string); stdcall;
    procedure SetKundenAuftrag(const Value: string); stdcall;
    procedure SetPBGenehmigung_Datum(Value: TDateTime); stdcall;
    procedure SetPBGenehmigung_Genehmigt(Value: Integer); stdcall;
    procedure SetPBGenehmigung_Wer(Value: Integer); stdcall;
    procedure SetPBGenehmigung_Zeit(const Value: string); stdcall;
    procedure SetPiInLabor_DatumAus(Value: TDateTime); stdcall;
    procedure SetPiInLabor_DatumIn(Value: TDateTime); stdcall;
    procedure SetPiInLabor_Status(Value: Integer); stdcall;
    procedure SetPiInLabor_WerAus(Value: Integer); stdcall;
    procedure SetPiInLabor_WerIn(Value: Integer); stdcall;
    procedure SetPiInLabor_ZeitAus(const Value: string); stdcall;
    procedure SetPiInLabor_ZeitIn(const Value: string); stdcall;
    procedure SetPI_Lfd(Value: Integer); stdcall;
    procedure SetPOA(Value: Int64); stdcall;
    procedure SetPruefauftragKategorie(Value: Integer); stdcall;
    procedure SetStandardTextVerwenden(Value: Integer); stdcall;
    procedure SetUnterauftrag(Value: Integer); stdcall;
    procedure SetUnterauftragWer(Value: Integer); stdcall;
    procedure SetUnterschriftNr(Value: Integer); stdcall;
    procedure SetVersandDatum(Value: TDateTime); stdcall;
    function GetBeginnZeit: string; stdcall;
    procedure SetBeginnZeit(const Value: string); stdcall;
    function GetPbVersionAsInt: Integer;
    procedure SetPbVersionAsInt(Value: Integer);
    function GetLadisPruef: PruefType; stdcall;
    procedure SetLadisPruef(Value: PruefType); stdcall;
  public
    constructor Create(const aPB: int64; const aPbVersion: string; aPI: int64; const aAnalyse, aAnalyseName: string; aKundeNr: Integer; const aKundeName: string; ADataRowID, aULfd, aPA: Integer; aGenehmigt: Boolean; aPortalNotizen: string; aTerminDatum: TDateTime); reintroduce; overload;
    constructor Create; reintroduce; overload;
    destructor Destroy; override;
    function Copy: IProbenAnalyse;
    class function StaticGetPB(const aPB: string): Int64; static;
    class function StaticGetVersion(const aPB: string): string; static;
    class function StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; aExtension: string): string; overload; static;
    class function StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; const aPB_Nr: string; aExtension: string): string; overload; static;
    function GetFixListe: TStringlist; stdcall;
    procedure SetFixListe(Value: TStringlist); stdcall;
    function GetRefVersionText: Integer; stdcall;
    procedure SetRefVersionText(Value: Integer); stdcall;
    /// <summary>
    /// Implementierung der in IBasisProbenAnalyse/IProbenAnalyse dokumentierten Properties;
    /// Beschreibung der einzelnen Properties siehe dort.
    /// </summary>
    property AltPA: Integer read GetAltPA write SetAltPA;
    /// <summary>
    /// Die ID eines Clientdatasets
    /// </summary>
    property DataRowID: Integer read GetDataRowID write SetDataRowID;
    property Analyse: string read GetAnalyse write SetAnalyse;
    property PB: Int64 read GetPB write SetPB;
    property PI: Int64 read GetPI write SetPI;
    property AnalyseName: string read GetAnalyseName write SetAnalyseName;
    property Genehmigt: Integer read GetGenehmigt write SetGenehmigt;
    property KundeName: string read GetKundeName write SetKundeName;
    property AltKundeNr: Integer read GetAltKundeNr write SetAltKundeNr;
    property KundeNr: Integer read GetKundeNr write SetKundeNr;
    property PbMitVersion: string read GetPbMitVersion;
    property PbVersion: string read GetPbVersion write SetPbVersion;
    property ULfd: Integer read GetULfd write SetULfd;
    property FehlerInfo: string read GetFehlerInfo write SetFehlerInfo;
    property ID: Integer read GetID write SetID;
    property AnalyseAsInt: Integer read GetAnalyseAsInt;
    property PA: Integer read GetPA write SetPA;
    property PortalNotizen: string read fPortalNotizen write fPortalNotizen;
    property PA_Bemerkung: string read GetPA_Bemerkung write SetPA_Bemerkung;
    property PA_Version: Integer read GetPA_Version write SetPA_Version;
    property HoneytraceModus: THoneytraceModus read GetHoneytraceModus write SetHoneytraceModus;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property AngelegtVon: string read GetAngelegtVon write SetAngelegtVon;
    property HoneytraceID: string read GetHoneytraceID write SetHoneytraceID;
    property HoneytraceJsonName: string read GetHoneytraceJsonName write SetHoneytraceJsonName;
    property PB_PDF: TStream read GetPB_PDF write SetPB_PDF;
    property PB_PDF_Name: string read GetPB_PDF_Name write SetPB_PDF_Name;
    property HontraceJsonData: string read GetHontraceJsonData write SetHontraceJsonData;
    property JsonPfad: string read GetJsonPfad write SetJsonPfad;
    property HoneytraceBatch: string read GetHoneytraceBatch write SetHoneytraceBatch;
    property PDF_DB_ID: Integer read GetPDF_DB_ID write SetPDF_DB_ID;
    property PA_Datum: TDateTime read fPA_Datum write fPA_Datum;
    property Abgesendet: Integer read GetAbgesendet write SetAbgesendet;
    property ABSent: Integer read GetABSent write SetABSent;
    property FibuAusgegeben: Integer read GetFibuAusgegeben write SetFibuAusgegeben;
    property FuerKunde: Integer read GetFuerKunde write SetFuerKunde;
    property FuerKundeZ1: Integer read GetFuerKundeZ1 write SetFuerKundeZ1;
    property FuerKundeZ2: Integer read GetFuerKundeZ2 write SetFuerKundeZ2;
    property Gesamtergebnis: Integer read GetGesamtergebnis write SetGesamtergebnis;
    property isActive: Integer read GetisActive write SetisActive;
    property NachuntersuchNr: Integer read GetNachuntersuchNr write SetNachuntersuchNr;
    property Produkt: string read GetProdukt write SetProdukt;
    property Status: Integer read GetStatus write SetStatus;
    property StatusLabor: Integer read GetStatusLabor write SetStatusLabor;
    property TempSnr: Integer read GetTempSnr write SetTempSnr;
    property TerminDatum: TDateTime read GetTerminDatum write SetTerminDatum;
    property TerminZeit: string read GetTerminZeit write SetTerminZeit;
    property WennDannTabNr: Integer read GetWennDannTabNr write SetWennDannTabNr;
    property PruefErgebnis: Integer read GetPruefErgebnis write SetPruefErgebnis;
    property ZusatzPB4KundNr: Integer read GetZusatzPB4KundNr write SetZusatzPB4KundNr;
    property AbschlussDatum: TDateTime read GetAbschlussDatum write SetAbschlussDatum;
    property Akkreditiert: Integer read GetAkkreditiert write SetAkkreditiert;
    property BeginnDatum: TDateTime read GetBeginnDatum write SetBeginnDatum;
    property BeginnWer: Integer read GetBeginnWer write SetBeginnWer;
    property Beurteilung: string read GetBeurteilung write SetBeurteilung;
    property EndeDatum: TDateTime read GetEndeDatum write SetEndeDatum;
    property EndeWer: Integer read GetEndeWer write SetEndeWer;
    property Ende_Zeit: string read GetEnde_Zeit write SetEnde_Zeit;
    property ErfassKz: Integer read GetErfassKz write SetErfassKz;
    property ErgebnisTextNr[Index: Integer]: Integer read GetErgebnisTextNr write SetErgebnisTextNr;
    property Historie: string read GetHistorie write SetHistorie;
    property KundenAuftrag: string read GetKundenAuftrag write SetKundenAuftrag;
    property PBGenehmigung_Datum: TDateTime read GetPBGenehmigung_Datum write SetPBGenehmigung_Datum;
    property PBGenehmigung_Genehmigt: Integer read GetPBGenehmigung_Genehmigt write SetPBGenehmigung_Genehmigt;
    property PBGenehmigung_Wer: Integer read GetPBGenehmigung_Wer write SetPBGenehmigung_Wer;
    property PBGenehmigung_Zeit: string read GetPBGenehmigung_Zeit write SetPBGenehmigung_Zeit;
    property PiInLabor_DatumAus: TDateTime read GetPiInLabor_DatumAus write SetPiInLabor_DatumAus;
    property PiInLabor_DatumIn: TDateTime read GetPiInLabor_DatumIn write SetPiInLabor_DatumIn;
    property PiInLabor_Status: Integer read GetPiInLabor_Status write SetPiInLabor_Status;
    property PiInLabor_WerAus: Integer read GetPiInLabor_WerAus write SetPiInLabor_WerAus;
    property PiInLabor_WerIn: Integer read GetPiInLabor_WerIn write SetPiInLabor_WerIn;
    property PiInLabor_ZeitAus: string read GetPiInLabor_ZeitAus write SetPiInLabor_ZeitAus;
    property PiInLabor_ZeitIn: string read GetPiInLabor_ZeitIn write SetPiInLabor_ZeitIn;
    property PI_Lfd: Integer read GetPI_Lfd write SetPI_Lfd;
    property POA: Int64 read GetPOA write SetPOA;
    property PruefauftragKategorie: Integer read GetPruefauftragKategorie write SetPruefauftragKategorie;
    property StandardTextVerwenden: Integer read GetStandardTextVerwenden write SetStandardTextVerwenden;
    property Unterauftrag: Integer read GetUnterauftrag write SetUnterauftrag;
    property UnterauftragWer: Integer read GetUnterauftragWer write SetUnterauftragWer;
    property UnterschriftNr: Integer read GetUnterschriftNr write SetUnterschriftNr;
    property VersandDatum: TDateTime read GetVersandDatum write SetVersandDatum;
    property BeginnZeit: string read GetBeginnZeit write SetBeginnZeit;
    property PbVersionAsInt: Integer read GetPbVersionAsInt write SetPbVersionAsInt;
    property FixListe: TStringlist read GetFixListe write SetFixListe;
    property LadisPruef: PruefType read GetLadisPruef write SetLadisPruef;
    property RefVersionText: Integer read GetRefVersionText write SetRefVersionText;
  end;

  /// <summary>
  /// Liste von Probenanalysen (IProbenAnalyse) mit Such- (Find*), Sortier- (Sort*) und
  /// gezielten Änderungs-Methoden (Setze*), die eine Zeile über PI (+ ggf. weitere
  /// Schlüssel wie ULfd/PA/KundeNr) finden und genau ein Feld darauf setzen.
  /// Die meisten Find*/Setze*-Methoden nehmen einen aSorted/aIsSorted-Parameter entgegen:
  /// ist die Liste bereits passend sortiert, wird intern binär statt linear gesucht.
  /// </summary>
  TProbenAnalysenListe = class(TBasisList<IProbenAnalyse>)
  private
    /// <summary>
    /// Generischer Baustein für alle Setze*-Methoden: sucht die Zeile zu (aPI, aUlfd)
    /// und wendet die Closure aSetzeWertPrim darauf an, um genau ein Feld zu setzen.
    /// </summary>
    procedure SetzeProbenAnalyseWert(aPI: int64; aUlfd: Integer; aWert: Variant; aSetzeWertPrim: TSetzeWertProbenAnalyse; aIsSorted: Boolean); overload;
  public
    type
      /// <summary>
      /// Comparer-Klassen für TList<T>.Sort; jede definiert die Sortierreihenfolge (den
      /// Schlüssel bzw. die Schlüsselkombination), nach der die jeweilige Sort*-Methode sortiert.
      /// </summary>

      /// <summary>
      /// sortiert nach PB (Prüfbericht-Nr.) inkl. Version (PbVersion).
      /// </summary>
      TSortPB_MitVersion = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PB (Prüfbericht-Nr.) ohne Berücksichtigung der Version.
      /// </summary>
      TSortPB_OhneVersion = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach KundeNr.
      /// </summary>
      TSortKundeNr = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PI.
      /// </summary>
      TSortPI = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PA.
      /// </summary>
      TSortPA = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach AltPA.
      /// </summary>
      TSortAltPA = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PA, dann KundeNr.
      /// </summary>
      TSort_PA_KundeNr = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PA, dann PI, dann KundeNr, dann ULfd, dann Analyse-Nr. (Tiebreak).
      /// </summary>
      TSort_PA_PI_KundeNr_AnalyseNr_Ulfd = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PI, dann PA.
      /// </summary>
      TSort_PI_PA = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PI, dann PA, dann KundeNr.
      /// </summary>
      TSort_PI_PA_Kunde = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PI, dann Analyse.
      /// </summary>
      TSortPiAnalyse = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PI, dann ULfd.
      /// </summary>
      TSortPIundULfd = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      /// <summary>
      /// sortiert nach PI, dann PA, dann TerminDatum.
      /// </summary>
      TSortPI_Termin = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

    /// <summary>
    /// gleicht AltKundeNr an KundeNr an für alle Zeilen der Liste (siehe Property AltKundeNr).
    /// </summary>
    procedure SyncAltKundeNrZuKundeNr;
    /// <summary>
    /// gleicht AltPA an PA an für alle Zeilen der Liste (siehe Property AltPA).
    /// </summary>
    procedure SyncAltPAzuPA;
    /// <summary>
    /// sucht Zeilen mit gegebenem PI und Analyse-Nr., Treffer in aFindList.
    /// </summary>
    function FindAnalyseInPI(aPI: LongWord; aAnalyse: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebenem PI und ULfd (über die Analyse-sortierte Reihenfolge), Treffer in aFindList.
    /// </summary>
    function FindAnalysePI_Ulfd(aPI: LongWord; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebenem PB (Prüfbericht-Nr. inkl. Version), Treffer in aFindList.
    /// </summary>
    function FindPB(const aPB: string; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebener KundeNr, Treffer in aFindList.
    /// </summary>
    function FindKundeNr(aKundeNr: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebenem PI und PA, Treffer in aFindList.
    /// </summary>
    function FindPI_PA(aPI: int64; aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebenem PI, PA und KundeNr, Treffer in aFindList.
    /// </summary>
    function FindPI_PA_Kunde(aPI: int64; aPA: LongWord; aKundeNr: integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebener AltPA, Treffer in aFindList.
    /// </summary>
    function FindAltPA(aAltPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebener PA, Treffer in aFindList.
    /// </summary>
    function FindPA(aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebener PA und KundeNr, Treffer in aFindList.
    /// </summary>
    function FindPA_Kunde(aPA: LongWord; aKundeNr: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht Zeilen mit gegebenem PI, PA, KundeNr, Analyseart und ULfd (kombinierter Schlüssel), Treffer in aFindList.
    /// </summary>
    function Find_PPKAU(const aPI: int64; aPA: LongWord; aKundeNr, aAnalyseart, aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// sucht alle Zeilen mit gegebenem PI, Treffer in aFindList.
    /// </summary>
    function FindPI(aPI: int64; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    /// <summary>
    /// liefert das früheste TerminDatum unter allen Zeilen mit gegebenem PI (0, falls PI nicht gefunden).
    /// </summary>
    function FindMinTerminPI(aPI: int64; aSorted: Boolean = false; aStartIndex: Integer = 0): TDatetime;
    /// <summary>
    /// sucht die Zeile mit gegebenem PI+ULfd und liefert sie direkt als TProbenAnalyse (nil, falls nicht gefunden).
    /// </summary>
    function ExistPI_Ulfd(aPI: int64; aUlfd: Integer; aSorted: Boolean = false): TProbenAnalyse;
    /// <summary>
    /// sucht die Zeile mit gegebenem PI+ULfd, Treffer in aFindList. Basis für die meisten Setze*-Methoden.
    /// </summary>
    function FindPI_Ulfd(aPI: int64; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortPB_MitVersion;
    procedure SortPI_Ulfd;
    procedure Sort_PA_KundeNr;
    procedure Sort_PA;
    procedure Sort_AltPA;
    procedure Sort_PI_PA;
    procedure Sort_PI_PA_Kunde;
    procedure Sort_PA_PI_KundeNr_AnalyseNr_Ulfd;
    procedure SortPB_OhneVersion;
    procedure SortPI;
    procedure SortPI_Termin;
    /// <summary>
    /// entfernt die Zeile mit gegebenem PI+ULfd aus der Liste.
    /// </summary>
    procedure Loesche(aPI: int64; aUlfd: Integer);
    /// <summary>
    /// setzt AltKundeNr der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeAltKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt AltPA der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeAltPA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt LadisPruef (den Legacy-Prüfsatz-Record) der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzePruefSatz(aPI: int64; aUlfd: Integer; aLadisPruefSatz: PruefType; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt HoneytraceModus der Zeile mit gegebenem PI+ULfd; aForce erzwingt das Setzen auch bei bereits gesetztem Modus.
    /// </summary>
    procedure SetzeHoneytrace(aPI: int64; aUlfd: Integer; aHoneytraceModus: THoneytraceModus; aForce: Boolean; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt FuerKunde der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeKunde0(aPI: int64; aUlfd, aNummer: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt FuerKundeZ1 der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeKunde1(aPI: int64; aUlfd, aNummer: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt FuerKundeZ2 der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeKunde2(aPI: int64; aUlfd, aNummer: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt KundeNr der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt PA der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzePA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt PB der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzePB(aPI: int64; aUlfd: Integer; aPB: int64; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt PbVersionAsInt der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzeVersion(aPI: int64; aUlfd, aVersion: Integer; aIsSorted: Boolean = false);
    /// <summary>
    /// setzt PIPABemerkung der Zeile mit gegebenem PI+ULfd.
    /// </summary>
    procedure SetzePIPA_Bemerkung(aPI: int64; aUlfd: Integer; const aBemerkung: string; aIsSorted: Boolean = false);
    /// <summary>
    /// legt eine neue Probenanalyse-Zeile für den gegebenen Prüfauftrag an und fügt sie der Liste hinzu; liefert den neuen ID/Index.
    /// </summary>
    function AddProbenAnalyse(const aPI: string; aULfd, aKundeNr: integer; aProbePruefauftrag: TPruefAuftrag): Integer;
    /// <summary>
    /// prüft, ob irgendeine Zeile mit gegebenem PI den Honeytrace-Status aStatus hat.
    /// </summary>
    function CheckAllHoneytrace(aPI: int64; aStatus: THoneytraceModus): Boolean;
    /// <summary>
    /// Prüft, ob in den List-Items der gesamten Liste
    /// mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    /// </summary>
    function CheckHoneytraceErzeugen: Boolean; overload;
    /// <summary>
    /// Prüft, ob in den List-Items der gesamten Liste
    /// oder den List-Items, die der "ULfd" im Parameter "aUlfdList" enthalten sind,
    /// mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    /// </summary>
    function CheckHoneytraceErzeugen(aPI: int64; aUlfd: Integer): Boolean; overload;
    /// <summary>
    /// Prüft, ob in den List-Items, die der Parameter "aPI" und "ULfd" im Parameter "aUlfdList" enthalten sind,
    /// mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    /// </summary>
    function CheckHoneytraceErzeugen(aPI: int64; aUlfdList: TStrings): Boolean; overload;
    /// <summary>
    /// Liste muss vor Aufruf nach PI und Ulfd sortiert sein!
    /// </summary>
    procedure AddPruefSaetze(aLadisProbe: ProbenType);
  end;


implementation

uses
  JclStrings, uAnalyse, uProbe, Calls, Sonstig, uException, uConvertDatum;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbenAnalyse ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalyse.Create;
begin
  Create(0,  //aPB
         '', //aPbVersion,
         0, //aPI,
         '', //aAnalyse,
         '',//, //aAnalyseName,
         0, //aKundeNr,
         '', //aKundeName,
         0, //ADataRowID,
         0, //aULfd,
         0, //aPA,
         false, //aGenehmigt,
         '', //aPortalNotizen
         0 // Termindatum
         );
end;

constructor TProbenAnalyse.Create(const aPB: int64; const aPbVersion: string; aPI: int64; const aAnalyse, aAnalyseName: string; aKundeNr: Integer; const aKundeName: string; ADataRowID, aULfd, aPA: Integer; aGenehmigt: Boolean; aPortalNotizen: string; aTerminDatum: TDateTime);
begin
  inherited Create;
  fPbVersionObject := TVersion.Create;
  fPB := aPB;
  fPI := aPI;
  fPA := aPA;
  fAltPA := PA;
  fAnalyse := aAnalyse;
  fAnalyseName := aAnalyseName;
  fKundeNr := aKundeNr;
  fAltKundeNr := aKundeNr;
  fKundeName := aKundeName;
  PbVersion := aPbVersion;
  fDataRowID := ADataRowID;
  fULfd := aULfd;
  fGenehmigt := Integer(aGenehmigt);
  fPB_PDF := TMemoryStream.Create;
  TerminDatum := aTerminDatum;
  fFixListe := TStringlist.Create();
end;

destructor TProbenAnalyse.Destroy;
begin
  FreeAndNil(fFixListe);
  FreeAndNil(fPbVersionObject);
  FreeAndNil(fPB_PDF);
  inherited Destroy;
end;

function TProbenAnalyse.Copy: IProbenAnalyse;
var
  mCopy: TProbenAnalyse;
  i: Integer;
begin
  mCopy := TProbenAnalyse.Create(PB,
                                  PbVersion,
                                  PI,
                                  Analyse,
                                  AnalyseName,
                                  KundeNr,
                                  KundeName,
                                  DataRowID,
                                  ULfd,
                                  PA,
                                  Boolean(Genehmigt),
                                  PortalNotizen,
                                  Termindatum);

  mCopy.AltPA                   := AltPA;
  mCopy.AltKundeNr               := AltKundeNr;
  mCopy.FehlerInfo               := FehlerInfo;
  mCopy.PA_Bemerkung             := PA_Bemerkung;
  mCopy.PA_Version                := PA_Version;
  mCopy.HoneytraceModus            := HoneytraceModus;
  mCopy.PIPABemerkung             := PIPABemerkung;
  mCopy.AngelegtVon               := AngelegtVon;
  mCopy.HoneytraceID              := HoneytraceID;
  mCopy.HoneytraceJsonName        := HoneytraceJsonName;
  mCopy.PB_PDF_Name                := PB_PDF_Name;
  mCopy.HontraceJsonData           := HontraceJsonData;
  mCopy.JsonPfad                   := JsonPfad;
  mCopy.HoneytraceBatch            := HoneytraceBatch;
  mCopy.PDF_DB_ID                  := PDF_DB_ID;
  mCopy.PA_Datum                   := PA_Datum;
  mCopy.Abgesendet                 := Abgesendet;
  mCopy.ABSent                     := ABSent;
  mCopy.FibuAusgegeben             := FibuAusgegeben;
  mCopy.FuerKunde                  := FuerKunde;
  mCopy.FuerKundeZ1                := FuerKundeZ1;
  mCopy.FuerKundeZ2                := FuerKundeZ2;
  mCopy.Gesamtergebnis             := Gesamtergebnis;
  mCopy.isActive                   := isActive;
  mCopy.NachuntersuchNr            := NachuntersuchNr;
  mCopy.Produkt                    := Produkt;
  mCopy.Status                     := Status;
  mCopy.StatusLabor                := StatusLabor;
  mCopy.TempSnr                    := TempSnr;
  mCopy.TerminZeit                 := TerminZeit;
  mCopy.WennDannTabNr              := WennDannTabNr;
  mCopy.PruefErgebnis              := PruefErgebnis;
  mCopy.ZusatzPB4KundNr            := ZusatzPB4KundNr;
  mCopy.AbschlussDatum             := AbschlussDatum;
  mCopy.Akkreditiert               := Akkreditiert;
  mCopy.BeginnDatum                := BeginnDatum;
  mCopy.BeginnWer                  := BeginnWer;
  mCopy.Beurteilung                := Beurteilung;
  mCopy.EndeDatum                  := EndeDatum;
  mCopy.EndeWer                    := EndeWer;
  mCopy.Ende_Zeit                  := Ende_Zeit;
  mCopy.ErfassKz                   := ErfassKz;
  mCopy.Historie                   := Historie;
  mCopy.KundenAuftrag              := KundenAuftrag;
  mCopy.PBGenehmigung_Datum        := PBGenehmigung_Datum;
  mCopy.PBGenehmigung_Genehmigt    := PBGenehmigung_Genehmigt;
  mCopy.PBGenehmigung_Wer          := PBGenehmigung_Wer;
  mCopy.PBGenehmigung_Zeit         := PBGenehmigung_Zeit;
  mCopy.PiInLabor_DatumAus         := PiInLabor_DatumAus;
  mCopy.PiInLabor_DatumIn          := PiInLabor_DatumIn;
  mCopy.PiInLabor_Status           := PiInLabor_Status;
  mCopy.PiInLabor_WerAus           := PiInLabor_WerAus;
  mCopy.PiInLabor_WerIn            := PiInLabor_WerIn;
  mCopy.PiInLabor_ZeitAus          := PiInLabor_ZeitAus;
  mCopy.PiInLabor_ZeitIn           := PiInLabor_ZeitIn;
  mCopy.PI_Lfd                     := PI_Lfd;
  mCopy.POA                        := POA;
  mCopy.PruefauftragKategorie      := PruefauftragKategorie;
  mCopy.StandardTextVerwenden      := StandardTextVerwenden;
  mCopy.Unterauftrag               := Unterauftrag;
  mCopy.UnterauftragWer            := UnterauftragWer;
  mCopy.UnterschriftNr             := UnterschriftNr;
  mCopy.VersandDatum               := VersandDatum;
  mCopy.BeginnZeit                 := BeginnZeit;
  mCopy.LadisPruef                 := LadisPruef;
  mCopy.RefVersionText             := RefVersionText;

  for i := 1 to 5 do
    mCopy.ErgebnisTextNr[i] := ErgebnisTextNr[i];

  /// <summary>
  /// TStringlist ist ein eigenständiges Objekt je Instanz -> Inhalt kopieren, nicht referenzieren
  /// </summary>
  mCopy.FixListe.Assign(FixListe);

  /// <summary>
  /// eigener Stream je Instanz -> Bytes in den vom Konstruktor angelegten Stream kopieren, nicht referenzieren
  /// </summary>
  if Assigned(PB_PDF) and (PB_PDF.Size > 0) then begin
    PB_PDF.Position := 0;
    mCopy.fPB_PDF.CopyFrom(PB_PDF, PB_PDF.Size);
    mCopy.fPB_PDF.Position := 0;
    PB_PDF.Position := 0;
  end;

  result := mCopy;
end;

function TProbenAnalyse.GetAbgesendet: Integer;
begin
  result := fAbgesendet;
end;

function TProbenAnalyse.GetAbschlussDatum: TDateTime;
begin
  result := fAbschlussdatum;
end;

function TProbenAnalyse.GetABSent: Integer;
begin
  result := fAbSent;
end;

function TProbenAnalyse.GetAkkreditiert: Integer;
begin
  result := fAkkreditiert;
end;

function TProbenAnalyse.GetAltKundeNr: Integer;
begin
  result := fAltKundeNr;
end;

function TProbenAnalyse.GetAltPA: Integer;
begin
  result := fAltPA;
end;

function TProbenAnalyse.GetAnalyse: string;
begin
  result := fAnalyse;
end;

function TProbenAnalyse.GetAnalyseAsInt: Integer;
var
  mAnalyseNr: Integer;
begin
  mAnalyseNr := 0;
  TryStrToInt(Analyse,mAnalyseNr);
  result := mAnalyseNr;
end;

function TProbenAnalyse.GetAnalyseName: string;
begin
  result := fAnalyseName;
end;

function TProbenAnalyse.GetAngelegtVon: string;
begin
  result := fAngelegtVon;
end;

function TProbenAnalyse.GetBeginnDatum: TDateTime;
begin
  result := fBeginnDatum;
end;

function TProbenAnalyse.GetBeginnWer: Integer;
begin
  result := fBeginnWer;
end;

function TProbenAnalyse.GetBeginnZeit: string;
begin
  result := fBeginnZeit;
end;

function TProbenAnalyse.GetBeurteilung: string;
begin
  result := fBeurteilung;
end;

function TProbenAnalyse.GetDataRowID: Integer;
begin
  result := fDataRowID;
end;

function TProbenAnalyse.GetEndeDatum: TDateTime;
begin
  result := fEndeDatum;
end;

function TProbenAnalyse.GetEndeWer: Integer;
begin
  result := fEndeWer;
end;

function TProbenAnalyse.GetEnde_Zeit: string;
begin
  result := fEnde_Zeit;
end;

function TProbenAnalyse.GetErfassKz: Integer;
begin
  result := fErfassKz;
end;

function TProbenAnalyse.GetErgebnisTextNr(Index: Integer): Integer;
begin
  if (Index < Low(fErgebnisTextNummern)) or (Index > High(fErgebnisTextNummern))
  then raise Exception.CreateFmt('ErgebnisTextNr: Index %d außerhalb des gültigen Bereichs [%d..%d]', [Index, Low(fErgebnisTextNummern), High(fErgebnisTextNummern)]);
  result := fErgebnisTextNummern[Index];
end;

function TProbenAnalyse.GetFehlerInfo: string;
begin
  result := fFehlerInfo;
end;

function TProbenAnalyse.GetFibuAusgegeben: Integer;
begin
  result := fFibuAusgegeben;
end;

function TProbenAnalyse.GetFixListe: TStringlist;
begin
  result := fFixListe;
end;

function TProbenAnalyse.GetFuerKunde: Integer;
begin
  result := fFuerKunde;
end;

function TProbenAnalyse.GetFuerKundeZ1: Integer;
begin
  result := fFuerKundeZ1;
end;

function TProbenAnalyse.GetFuerKundeZ2: Integer;
begin
  result := fFuerKundeZ2;
end;

function TProbenAnalyse.GetGenehmigt: Integer;
begin
  result := fGenehmigt;
end;

function TProbenAnalyse.GetGesamtergebnis: Integer;
begin
     result := fGesamtergebnis;
end;

function TProbenAnalyse.GetHistorie: string;
begin
  result := fHistorie;
end;

function TProbenAnalyse.GetHoneytraceBatch: string;
begin
  result := fHoneytraceBatch;
end;

function TProbenAnalyse.GetHoneytraceID: string;
begin
  result := fHoneytraceID;
end;

function TProbenAnalyse.GetHoneytraceJsonName: string;
begin
  result := fHoneytraceJsonName;
end;

function TProbenAnalyse.GetHoneytraceModus: THoneytraceModus;
begin
  result := fHoneytraceModus;
end;

function TProbenAnalyse.GetHontraceJsonData: string;
begin
  result := fHontraceJsonData;
end;

function TProbenAnalyse.GetID: Integer;
begin
  result := fID;
end;

function TProbenAnalyse.GetisActive: Integer;
begin
  result := fisActive;
end;

function TProbenAnalyse.GetJsonPfad: string;
begin
  result := fJsonPfad;
end;

function TProbenAnalyse.GetKundeName: string;
begin
  result := fKundeName;
end;

function TProbenAnalyse.GetKundenAuftrag: string;
begin
  result := fKundenAuftrag;
end;

function TProbenAnalyse.GetKundeNr: Integer;
begin
  result := fKundeNr;
end;

function TProbenAnalyse.GetLadisPruef: PruefType;
begin
  result := fLadisPruef;
end;

function TProbenAnalyse.GetNachuntersuchNr: Integer;
begin
  result := fNachuntersuchNr;
end;

function TProbenAnalyse.GetPA: Integer;
begin
  result := fPA
end;

function TProbenAnalyse.GetPA_Bemerkung: string;
begin
  result := fPA_Bemerkung;
end;

function TProbenAnalyse.GetPA_Version: Integer;
begin
  result := fPA_Version;
end;

function TProbenAnalyse.GetPB: Int64;
begin
  result := fPB;
end;

function TProbenAnalyse.GetPBGenehmigung_Datum: TDateTime;
begin
  result := fPBGenehmigung_Datum;
end;

function TProbenAnalyse.GetPBGenehmigung_Genehmigt: Integer;
begin
  result := fPBGenehmigung_Genehmigt;
end;

function TProbenAnalyse.GetPBGenehmigung_Wer: Integer;
begin
  result := fPBGenehmigung_Wer;
end;

function TProbenAnalyse.GetPBGenehmigung_Zeit: string;
begin
  result := fPBGenehmigung_Zeit;
end;

function TProbenAnalyse.GetPbMitVersion: string;
begin
  result := IntToStr(PB) + Trim(PbVersion);
end;

function TProbenAnalyse.GetPbVersion: string;
begin
  result := fPbVersionObject.PbVersion;
end;

function TProbenAnalyse.GetPbVersionAsInt: Integer;
begin
  result := fPbVersionObject.PbVersionInt;
end;

function TProbenAnalyse.GetPB_PDF: TStream;
begin
  result := fPB_PDF;
end;

function TProbenAnalyse.GetPB_PDF_Name: string;
begin
  result := fPB_PDF_Name;
end;

function TProbenAnalyse.GetPDF_DB_ID: Integer;
begin
  result := fPDF_DB_ID;
end;

function TProbenAnalyse.GetPI: Int64;
begin
  result := fPI;
end;

function TProbenAnalyse.GetPiInLabor_DatumAus: TDateTime;
begin
  result := fPiInLabor_DatumAus;
end;

function TProbenAnalyse.GetPiInLabor_DatumIn: TDateTime;
begin
  result := fPiInLabor_DatumIn;
end;

function TProbenAnalyse.GetPiInLabor_Status: Integer;
begin
  result := fPiInLabor_Status;
end;

function TProbenAnalyse.GetPiInLabor_WerAus: Integer;
begin
  result := fPiInLabor_WerAus;
end;

function TProbenAnalyse.GetPiInLabor_WerIn: Integer;
begin
  result := fPiInLabor_WerIn;
end;

function TProbenAnalyse.GetPiInLabor_ZeitAus: string;
begin
  result := fPiInLabor_ZeitAus
end;

function TProbenAnalyse.GetPiInLabor_ZeitIn: string;
begin
  result := fPiInLabor_ZeitIn;
end;

function TProbenAnalyse.GetPIPABemerkung: string;
begin
  result := fPIPABemerkung;
end;

function TProbenAnalyse.GetPI_Lfd: Integer;
begin
  result := fPI_Lfd;
end;

function TProbenAnalyse.GetPOA: Int64;
begin
  result := fPOA;
end;

function TProbenAnalyse.GetProdukt: string;
begin
  result := fProdukt;
end;

function TProbenAnalyse.GetPruefauftragKategorie: Integer;
begin
  result := fPruefauftragKategorie;
end;

function TProbenAnalyse.GetPruefErgebnis: Integer;
begin
  result := fPruefErgebnis;
end;

function TProbenAnalyse.GetRefVersionText: Integer;
begin
  result := fRefVersionText;
end;

function TProbenAnalyse.GetStandardTextVerwenden: Integer;
begin
  result := fStandardTextVerwenden;
end;

function TProbenAnalyse.GetStatus: Integer;
begin
  result := fStatus;
end;

function TProbenAnalyse.GetStatusLabor: Integer;
begin
  result := fStatusLabor;
end;

function TProbenAnalyse.GetTempSnr: Integer;
begin
  result := fTempSnr;
end;

function TProbenAnalyse.GetTerminDatum: TDateTime;
begin
  result := fTerminDatum;
end;

function TProbenAnalyse.GetTerminZeit: string;
begin
  result := fTerminZeit;
end;

function TProbenAnalyse.GetULfd: Integer;
begin
  result := fUlfd;
end;

function TProbenAnalyse.GetUnterauftrag: Integer;
begin
  result := fUnterauftrag;
end;

function TProbenAnalyse.GetUnterauftragWer: Integer;
begin
  result := fUnterauftragWer;
end;

function TProbenAnalyse.GetUnterschriftNr: Integer;
begin
  result := fUnterschriftNr;
end;

function TProbenAnalyse.GetVersandDatum: TDateTime;
begin
  result := fVersandDatum;
end;

function TProbenAnalyse.GetWennDannTabNr: Integer;
begin
  result := fWennDannTabNr;
end;

function TProbenAnalyse.GetZusatzPB4KundNr: Integer;
begin
  result := fZusatzPB4KundNr;
end;

procedure TProbenAnalyse.SetAbgesendet(Value: Integer);
begin
  fAbgesendet := Value;
end;

procedure TProbenAnalyse.SetAbschlussDatum(Value: TDateTime);
begin
  fAbschlussDatum := value;
end;

procedure TProbenAnalyse.SetABSent(Value: Integer);
begin
  fAbSent := Value;
end;

procedure TProbenAnalyse.SetAkkreditiert(Value: Integer);
begin
  fAkkreditiert := Value;
end;

procedure TProbenAnalyse.SetAltKundeNr(Value: Integer);
begin
  fAltKundeNr := Value;
end;

procedure TProbenAnalyse.SetAltPA(Value: Integer);
begin
  fAltPA := Value;
end;

procedure TProbenAnalyse.SetAnalyse(const Value: string);
begin
  fAnalyse := Value;
end;

procedure TProbenAnalyse.SetAnalyseName(Value: string);
begin
  fAnalyseName := Value;
end;

procedure TProbenAnalyse.SetAngelegtVon(const Value: string);
begin
  fAngelegtVon := Value;
end;

procedure TProbenAnalyse.SetBeginnDatum(Value: TDateTime);
begin
  fBeginnDatum := value;
end;

procedure TProbenAnalyse.SetBeginnWer(Value: Integer);
begin
  fBeginnWer := value;
end;

procedure TProbenAnalyse.SetBeginnZeit(const Value: string);
begin
  fBeginnZeit := Value;
end;

procedure TProbenAnalyse.SetBeurteilung(const Value: string);
begin
  fBeurteilung := value;
end;

procedure TProbenAnalyse.SetDataRowID(Value: Integer);
begin
  fDataRowID := Value;
end;

procedure TProbenAnalyse.SetEndeDatum(Value: TDateTime);
begin
  fEndeDatum := value;
end;

procedure TProbenAnalyse.SetEndeWer(Value: Integer);
begin
  fEndeWer := value;
end;

procedure TProbenAnalyse.SetEnde_Zeit(const Value: string);
begin
  fEnde_Zeit := value;
end;

procedure TProbenAnalyse.SetErfassKz(Value: Integer);
begin
  fErfassKz := value;
end;

procedure TProbenAnalyse.SetErgebnisTextNr(Index: Integer; Value: Integer);
begin
  if (Index < Low(fErgebnisTextNummern)) or (Index > High(fErgebnisTextNummern))
  then raise Exception.CreateFmt('ErgebnisTextNr: Index %d außerhalb des gültigen Bereichs [%d..%d]', [Index, Low(fErgebnisTextNummern), High(fErgebnisTextNummern)]);
  fErgebnisTextNummern[index] := value;
end;

procedure TProbenAnalyse.SetFehlerInfo(const Value: string);
begin
  fFehlerInfo := Value;
end;

procedure TProbenAnalyse.SetFibuAusgegeben(Value: Integer);
begin
     fFibuAusgegeben := Value;
end;

procedure TProbenAnalyse.SetFixListe(Value: TStringlist);
begin
  fFixListe := Value;
end;

procedure TProbenAnalyse.SetFuerKunde(Value: Integer);
begin
     fFuerKunde := value;
end;

procedure TProbenAnalyse.SetFuerKundeZ1(Value: Integer);
begin
     fFuerKundeZ1 := value;
end;

procedure TProbenAnalyse.SetFuerKundeZ2(Value: Integer);
begin
     fFuerKundeZ2 := value;
end;

procedure TProbenAnalyse.SetGenehmigt(Value: Integer);
begin
 fGenehmigt := value;
end;

procedure TProbenAnalyse.SetGesamtergebnis(Value: Integer);
begin
  fGesamtergebnis := value;
end;

procedure TProbenAnalyse.SetHistorie(const Value: string);
begin
  fHistorie := value;
end;

procedure TProbenAnalyse.SetHoneytraceBatch(const Value: string);
begin
  fHoneytraceBatch := Value;
end;

procedure TProbenAnalyse.SetHoneytraceID(const Value: string);
begin
  fHoneytraceID := Value;
end;

procedure TProbenAnalyse.SetHoneytraceJsonName(const Value: string);
begin
  fHoneytraceJsonName := Value;
end;

procedure TProbenAnalyse.SetHoneytraceModus(Value: THoneytraceModus);
begin
  fHoneytraceModus := Value;
end;

procedure TProbenAnalyse.SetHontraceJsonData(const Value: string);
begin
  fHontraceJsonData:= Value;
end;

procedure TProbenAnalyse.SetID(Value: Integer);
begin
  fID := Value;
end;

procedure TProbenAnalyse.SetisActive(Value: Integer);
begin
  fisActive := value;
end;

procedure TProbenAnalyse.SetJsonPfad(const Value: string);
begin
  fJsonPfad := Value;
end;

procedure TProbenAnalyse.SetKundeName(Value: string);
begin
  fKundeName := Value;
end;

procedure TProbenAnalyse.SetKundenAuftrag(const Value: string);
begin
  fKundenAuftrag := value;
end;

procedure TProbenAnalyse.SetKundeNr(Value: Integer);
begin
  fKundeNr := Value;
end;

procedure TProbenAnalyse.SetLadisPruef(Value: PruefType);
begin
  fLadisPruef := Value;
end;

procedure TProbenAnalyse.SetNachuntersuchNr(Value: Integer);
begin
  fNachuntersuchNr := value;
end;

procedure TProbenAnalyse.SetPA(Value: Integer);
begin
  fPA := Value;
end;

procedure TProbenAnalyse.SetPA_Bemerkung(Value: string);
begin
  fPA_Bemerkung := Value;
end;

procedure TProbenAnalyse.SetPA_Version(Value: Integer);
begin
  fPA_Version := Value;
end;

procedure TProbenAnalyse.SetPB(Value: Int64);
begin
  fPB := Value;
end;

procedure TProbenAnalyse.SetPBGenehmigung_Datum(Value: TDateTime);
begin
  fPBGenehmigung_Datum := value;
end;

procedure TProbenAnalyse.SetPBGenehmigung_Genehmigt(Value: Integer);
begin
  fPBGenehmigung_Genehmigt := value;
end;

procedure TProbenAnalyse.SetPBGenehmigung_Wer(Value: Integer);
begin
  fPBGenehmigung_Wer := value;
end;

procedure TProbenAnalyse.SetPBGenehmigung_Zeit(const Value: string);
begin
  fPBGenehmigung_Zeit := value;
end;

procedure TProbenAnalyse.SetPbVersion(const Value: string);
begin
  fPbVersionObject.PbVersion := Value;
end;

procedure TProbenAnalyse.SetPbVersionAsInt(Value: Integer);
begin
  fPbVersionObject.PbVersionInt := Value;
end;

procedure TProbenAnalyse.SetPB_PDF(Value: TStream);
begin
  fPB_PDF := Value;
end;

procedure TProbenAnalyse.SetPB_PDF_Name(const Value: string);
begin
  fPB_PDF_Name := Value;
end;

procedure TProbenAnalyse.SetPDF_DB_ID(Value: Integer);
begin
  fPDF_DB_ID := Value;
end;

procedure TProbenAnalyse.SetPI(Value: Int64);
begin
  fPI := Value;
end;

procedure TProbenAnalyse.SetPiInLabor_DatumAus(Value: TDateTime);
begin
  fPiInLabor_DatumAus := value;
end;

procedure TProbenAnalyse.SetPiInLabor_DatumIn(Value: TDateTime);
begin
  fPiInLabor_DatumIn := value;
end;

procedure TProbenAnalyse.SetPiInLabor_Status(Value: Integer);
begin
  fPiInLabor_Status := value;
end;

procedure TProbenAnalyse.SetPiInLabor_WerAus(Value: Integer);
begin
  fPiInLabor_WerAus := value;
end;

procedure TProbenAnalyse.SetPiInLabor_WerIn(Value: Integer);
begin
  fPiInLabor_WerIn := value;
end;

procedure TProbenAnalyse.SetPiInLabor_ZeitAus(const Value: string);
begin
  fPiInLabor_ZeitAus := value;
end;

procedure TProbenAnalyse.SetPiInLabor_ZeitIn(const Value: string);
begin
  fPiInLabor_ZeitIn := value;
end;

procedure TProbenAnalyse.SetPIPABemerkung(const Value: string);
begin
  fPIPABemerkung := Value;
end;

procedure TProbenAnalyse.SetPI_Lfd(Value: Integer);
begin
  fPI_Lfd := value;
end;

procedure TProbenAnalyse.SetPOA(Value: Int64);
begin
  fPOA := value;
end;

procedure TProbenAnalyse.SetProdukt(const Value: string);
begin
  fProdukt := value;
end;

procedure TProbenAnalyse.SetPruefauftragKategorie(Value: Integer);
begin
  fPruefauftragKategorie := value;
end;

procedure TProbenAnalyse.SetPruefErgebnis(Value: Integer);
begin
  fPruefErgebnis := value;
end;

procedure TProbenAnalyse.SetRefVersionText(Value: Integer);
begin
  fRefVersionText := Value;
end;

procedure TProbenAnalyse.SetStandardTextVerwenden(Value: Integer);
begin
  fStandardTextVerwenden := value;
end;

procedure TProbenAnalyse.SetStatus(Value: Integer);
begin
  fStatus := value;
end;

procedure TProbenAnalyse.SetStatusLabor(Value: Integer);
begin
  fStatusLabor := value;
end;

procedure TProbenAnalyse.SetTempSnr(Value: Integer);
begin
  fTempSnr := value;
end;

procedure TProbenAnalyse.SetTerminDatum(Value: TDateTime);
begin
     fTerminDatum := value;
end;

procedure TProbenAnalyse.SetTerminZeit(const Value: string);
begin
  fTerminZeit := value;
end;

procedure TProbenAnalyse.SetULfd(Value: Integer);
begin
  fUlfd := Value;
end;

procedure TProbenAnalyse.SetUnterauftrag(Value: Integer);
begin
  fUnterauftrag := value;
end;

procedure TProbenAnalyse.SetUnterauftragWer(Value: Integer);
begin
  fUnterauftragWer := value;
end;

procedure TProbenAnalyse.SetUnterschriftNr(Value: Integer);
begin
  fUnterschriftNr := value;
end;

procedure TProbenAnalyse.SetVersandDatum(Value: TDateTime);
begin
  fVersandDatum := Value;
end;

procedure TProbenAnalyse.SetWennDannTabNr(Value: Integer);
begin
  fWennDannTabNr := value;
end;

procedure TProbenAnalyse.SetZusatzPB4KundNr(Value: Integer);
begin
  fZusatzPB4KundNr := Value;
end;

class function TProbenAnalyse.StaticGetPB(const aPB: string): Int64;
var
  mPB : int64;
  s, mPbVersion : string;
begin
  s := StrLeft(aPB,10);
  TryStrToInt64(s,mPB);
  result := mPB;
end;

class function TProbenAnalyse.StaticGetVersion(const aPB: string): string;
begin
  result := StrAfter(StrLeft(aPB,10),aPB);
end;

class function TProbenAnalyse.StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; aExtension: string): string;
var
  s: string;
begin
  result := Format('K%d_PI%s', [aKundeNr,IntToStr(aPI)]);

  s := Trim(aExtension);
  if(s <> '')
  then result := result + s;
end;

class function TProbenAnalyse.StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; const aPB_Nr: string; aExtension: string): string;
var
  s: string;
begin
  result := Format('K%d_PI%s_PB%s', [aKundeNr,IntToStr(aPI),Trim(aPB_Nr)]);

  s := Trim(aExtension);
  if(s <> '')
  then result := result + '.' + s;
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.AddProbenAnalyse(const aPI: string; aULfd, aKundeNr: integer; aProbePruefauftrag: TPruefAuftrag): Integer;
var
  mPB64: Int64;
  mPI64: Int64;
  mAnalyse: AnalyseType;
  mProbenAnalyse: TProbenAnalyse;
begin
  TryStrToInt64(aPI, mPI64);
  TryStrToInt64(TPruefsatz.StaticGetPB(aProbePruefauftrag.PBDat,
                                       aProbePruefauftrag.PBLfd),
                                       mPB64);
  GetAnalyseart(aProbePruefauftrag.Art,mAnalyse);

  mProbenAnalyse := TProbenAnalyse.create( mPB64,
                                           '', // aPbVersion
                                           mPI64,
                                           IntToStr(aProbePruefauftrag.Art),
                                           Strip(mAnalyse.Oberbegriff),
                                           aKundeNr,
                                           '', // aKundeName
                                           0, // ADataRowID,
                                           aULfd,
                                           aProbePruefauftrag.PaNr,
                                           boolean(aProbePruefauftrag.Genehmigt),
                                           '',  // Portal-Notizen
                                           TConvertDatum.StaticIntDateToDateTime(aProbePruefAuftrag.TerminDat)
                                         );

  result := Add(mProbenAnalyse);
end;

/// <summary>
/// Liste muss vor Aufruf nach PI und Ulfd sortiert sein!
/// </summary>
procedure TProbenAnalysenListe.AddPruefSaetze(aLadisProbe: ProbenType);
var
  i: integer;
  mPruefSatz: TPruefSatz;
  mPI64: int64;
begin
  mPruefSatz:= TPruefSatz.CreateSimple;
  try
    TryStrToInt64(TProbe.Static_GetPI(aLadisProbe), mPI64);

    for i := 1 to Length(aLadisProbe.PruefAuftrag)
    do begin
      if (aLadisProbe.PruefAuftrag[i].Art <= 0)
      then continue;

      if mPruefSatz.LoadPruefsatz(TPruefSatz.StaticGetPruefKey(aLadisProbe.PIDat, aLadisProbe.PILfd, i))
      then begin
        SetzePruefSatz(mPI64,
                      i,
                      mPruefSatz.LadisPruefsatz)
      end;//if
    end;//for
  finally
    mPruefSatz.Free;
  end;
end;

function TProbenAnalysenListe.CheckAllHoneytrace(aPI: int64; aStatus: THoneytraceModus): Boolean;
var
  mFindList: TProbenAnalysenListe;
  mIndex: integer;
  I: Integer;
begin
  result := true;
  mFindList:= TProbenAnalysenListe.Create;
  try
    SortPI_Ulfd;
    if FindPI(aPI,
              mFindList,
              true (* Sorted *)
              )
   then begin
     for I := 0 to mFindList.Count - 1
     do begin
       if (mFindList[i].HoneytraceModus <> aStatus)
       then begin
         result := false;
         break;
       end;//if
     end;//for
   end;//if
  finally
    mFindList.Free;
  end;
end;

/// <summary>
/// Prüft, ob in den List-Items der gesamten Liste
/// mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
/// </summary>
function TProbenAnalysenListe.CheckHoneytraceErzeugen: Boolean;
var
  I: Integer;
begin
  result := false;
  SortPI_Ulfd;
  for I := 0 to Count - 1
  do begin
    if (Items[i].HoneytraceModus in [htmCreateProduction, htmCreateTest])
    then begin
      result := true;
      break;
    end;//if
  end;//for
end;

/// <summary>
/// Prüft, ob in den List-Items der gesamten Liste
/// oder den List-Items, die der "ULfd" im Parameter "aUlfdList" enthalten sind,
/// mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
/// </summary>
function TProbenAnalysenListe.CheckHoneytraceErzeugen(aPI: int64; aUlfd: Integer): Boolean;
var
  mSuchListe: TProbenAnalysenListe;
begin
  result := false;
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    SortPI_Ulfd;
    if (FindPI_Ulfd(aPI,aUlfd,mSuchListe)
    and (mSuchListe.First.HoneytraceModus in [htmCreateProduction, htmCreateTest]))
    then begin
      result := true;
      exit;
    end;//if
  finally
    mSuchListe.Free;
  end;
end;

/// <summary>
/// Prüft, ob in den List-Items, die der Parameter "aPI" und "ULfd" im Parameter "aUlfdList" enthalten sind,
/// mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
/// </summary>
function TProbenAnalysenListe.CheckHoneytraceErzeugen(aPI: int64; aUlfdList: TStrings): Boolean;
var
  I: Integer;
  mUlfd: integer;
  mSuchListe: TProbenAnalysenListe;
begin
  result := false;
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    SortPI_Ulfd;
    for I := 0 to aUlfdList.Count - 1
    do begin
      mSuchListe.Clear;
      TryStrToInt(aUlfdList[i],mUlfd);
      if CheckHoneytraceErzeugen(aPI,mUlfd)
      then begin
        result := true;
        break;
      end;//if
    end;//for
  finally
    mSuchListe.Free;
  end;
end;

function TProbenAnalysenListe.ExistPI_Ulfd(aPI: int64; aUlfd: Integer; aSorted: Boolean = false): TProbenAnalyse;
var
  mFindList: TProbenAnalysenListe;
  mSortPIundULfd: TSortPIundULfd;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPIundULfd:= TSortPIundULfd.Create;
  mFindList:= TProbenAnalysenListe.Create();
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse := TProbenAnalyse.Create( 0, // aPB
                                           '', // aPbVersion
                                           aPI, // aPI,
                                           '',// aAnalyseArt,
                                           '', // aAnalyseName
                                           0, // aKundeNr,
                                           '', // aKundeName
                                           0, //ADataRowID
                                           aUlfd, // aUlfd
                                           0, // aPA,
                                           false,// Genehmigt
                                           '', // aPortalNotizen
                                           0 // Termindatum
                                           );
  try
    if Find(mProbenAnalyse,
            mFindList,
            mSortPIundULfd,
            aSorted,
            0)
    then result := TProbenAnalyse(Items[IndexOf(mFindList.First)])
    else result := nil;
  finally
    mSortPIundULfd.Free;
    mFindList.Free;
  end;
end;

function TProbenAnalysenListe.FindAltPA(aAltPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mProbenAnalyse: TProbenAnalyse;
  mSortAltPA: TSortAltPA;
begin
  mSortAltPA:= TSortAltPA.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse := TProbenAnalyse.Create( 0, // aPB
                                           '', // aPbVersion
                                           0, // aPI,
                                           '',// aAnalyseArt,
                                           '', // aAnalyseName
                                           0, // aKundeNr,
                                           '', // aKundeName
                                           0, //ADataRowID
                                           0, // aUlfd,
                                           0, //  aPA,
                                           false,// Genehmigt
                                           '', // aPortalNotizen
                                           0 // Termindatum
                                           );
  try
    mProbenAnalyse.AltPA := aAltPA;
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortAltPA,
                   aSorted,
                   aStartIndex);
  finally
    mSortAltPA.Free;
  end;
end;

function TProbenAnalysenListe.FindAnalyseInPI(aPI: LongWord; aAnalyse: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPiAnalyse: TSortPiAnalyse;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPiAnalyse:= TSortPiAnalyse.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse := TProbenAnalyse.Create(0,'',aPI,IntToStr(aAnalyse),'', 0, '', 0, 0, 0, false,'', 0);
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortPiAnalyse,
                   aSorted,
                   aStartIndex);
  finally
    mSortPiAnalyse.Free;
  end;
end;

function TProbenAnalysenListe.FindAnalysePI_Ulfd(aPI: LongWord; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPIundULfd: TSortPIundULfd;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPIundULfd:= TSortPIundULfd.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse := TProbenAnalyse.Create( 0, // aPB
                                           '', // aPbVersion
                                           aPI, // aPI,
                                           '',// aAnalyseArt,
                                           '', // aAnalyseName
                                           0, // aKundeNr,
                                           '', // aKundeName
                                           0, //ADataRowID
                                           aUlfd,
                                           0, //  aPA,
                                           false,// Genehmigt
                                           '', // aPortalNotizen
                                           0 // Termindatum
                                         );
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortPIundULfd,
                   aSorted,
                   aStartIndex);
  finally
    mSortPIundULfd.Free;
  end;
end;

function TProbenAnalysenListe.FindKundeNr(aKundeNr: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortKundeNr: TSortKundeNr;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortKundeNr:= TSortKundeNr.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse := TProbenAnalyse.Create(0,'',0,'','',aKundeNr,'', 0, 0, 0, false,'',0);
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortKundeNr,
                   aSorted,
                   aStartIndex);
  finally
    mSortKundeNr.Free;
  end;
end;

function TProbenAnalysenListe.FindMinTerminPI(aPI: int64; aSorted: Boolean = false; aStartIndex: Integer = 0): TDatetime;
var
  mFindList: TProbenAnalysenListe;
  i: Integer;
begin
  result := 0;
  mFindList:= TProbenAnalysenListe.Create;
  try
    if FindPI(aPI,mFindlist,aSorted,aStartIndex)
    then begin
      result := mFindlist.First.TerminDatum;
      for i := 1 to mFindlist.Count - 1 do
        if mFindlist[i].TerminDatum < result
        then result := mFindlist[i].TerminDatum;
    end;
  finally
    mFindList.Free;
  end;
end;

function TProbenAnalysenListe.FindPA(aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPA: TSortPA;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPA:= TSortPA.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0,'',0,'','',0,'',0, 0, aPA, false,'',0);
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortPA,
                   aSorted,
                   aStartIndex);
  finally
    mSortPA.Free;
  end;
end;

function TProbenAnalysenListe.FindPA_Kunde(aPA: LongWord; aKundeNr: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mProbenAnalyse: TProbenAnalyse;
  mSort_PA_KundeNr: TSort_PA_KundeNr;
begin
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0, // aPB
                                         '', // aPbVersion
                                         0, // aPI,
                                         '',// aAnalyseArt,
                                         '', // aAnalyseName
                                         aKundeNr,
                                         '', // aKundeName
                                         0, //ADataRowID
                                         0, // aUlfd
                                         aPA,
                                         false,// Genehmigt
                                         '', // aPortalNotizen
                                         0 // Termindatum
                                         );
  mSort_PA_KundeNr:= TSort_PA_KundeNr.Create;
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSort_PA_KundeNr,
                   aSorted,
                   aStartIndex);
  finally
    mSort_PA_KundeNr.Free;
  end;
end;

function TProbenAnalysenListe.FindPB(const aPB: string; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPB_MitVersion: TSortPB_MitVersion;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPB_MitVersion:= TSortPB_MitVersion.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(TProbenAnalyse.StaticGetPB(aPB),
                                         TProbenAnalyse.StaticGetVersion(aPB),
                                         0,'','',0,'',0,0, 0, false,'',0);
 try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortPB_MitVersion,
                   aSorted,
                   aStartIndex);
  finally
    mSortPB_MitVersion.Free;
  end;
end;

function TProbenAnalysenListe.FindPI(aPI: int64; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPI: TSortPI;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPI := TSortPI.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0,'',aPI,'','',0,'',0, 0, 0, false,'',0);
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortPI,
                   aSorted,
                   aStartIndex);
  finally
    mSortPI.Free;
  end;
end;

function TProbenAnalysenListe.FindPI_PA(aPI: int64; aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSort_PI_PA: TSort_PI_PA;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSort_PI_PA:= TSort_PI_PA.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0, // aPB
                                         '', // aPbVersion
                                         aPI, // aPI,
                                         '',// aAnalyseArt,
                                         '', // aAnalyseName
                                         0, // aKundeNr,
                                         '', // aKundeName
                                         0, //ADataRowID
                                         0, // aUlfd
                                         aPA, // aPA,
                                         false,// Genehmigt
                                         '', // aPortalNotizen
                                         0 // Termindatum
                                         );
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSort_PI_PA,
                   aSorted,
                   aStartIndex);
  finally
    mSort_PI_PA.Free;
  end;
end;

function TProbenAnalysenListe.FindPI_PA_Kunde(aPI: int64; aPA: LongWord; aKundeNr: integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSort_PI_PA_Kunde: TSort_PI_PA_Kunde;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSort_PI_PA_Kunde := TSort_PI_PA_Kunde.Create();
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0, // aPB
                                         '', // aPbVersion
                                         aPI, // aPI,
                                         '',// aAnalyseArt,
                                         '', // aAnalyseName
                                         aKundeNr, // aKundeNr,
                                         '', // aKundeName
                                         0, //ADataRowID
                                         0, // aUlfd
                                         aPA, // aPA,
                                         false,// Genehmigt
                                         '', // aPortalNotizen
                                         0 // Termindatum
                                         );
    try
      result := Find(mProbenAnalyse,
                     aFindList,
                     mSort_PI_PA_Kunde,
                     aSorted,
                     aStartIndex);
  finally
    mSort_PI_PA_Kunde.Free;
  end;
end;

function TProbenAnalysenListe.FindPI_Ulfd(aPI: int64; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPIundULfd: TSortPIundULfd;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSortPIundULfd := TSortPIundULfd.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0, // aPB
                                         '', // aPbVersion
                                         aPI, // aPI,
                                         '',// aAnalyseArt,
                                         '', // aAnalyseName
                                         0, // aKundeNr,
                                         '', // aKundeName
                                         0, //ADataRowID
                                         aUlfd, // aUlfd
                                         0, // aPA,
                                         false,// Genehmigt
                                         '', // aPortalNotizen
                                         0 // Termindatum
                                         );
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSortPIundULfd,
                   aSorted,
                   aStartIndex);
  finally
    mSortPIundULfd.Free;
  end;
end;

function TProbenAnalysenListe.Find_PPKAU(const aPI: int64; aPA: LongWord; aKundeNr, aAnalyseart, aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSort_PA_PI_KundeNr_AnalyseNr_Ulfd: TSort_PA_PI_KundeNr_AnalyseNr_Ulfd;
  mProbenAnalyse: TProbenAnalyse;
begin
  mSort_PA_PI_KundeNr_AnalyseNr_Ulfd:= TSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Create;
  /// <summary>
  /// Speicher wir automatisch freigegeben
  /// </summary>
  mProbenAnalyse:= TProbenAnalyse.Create(0, // aPB
                                         '', // aPbVersion
                                         aPI,
                                         IntToStr(aAnalyseArt),
                                         '', // aAnalyseName
                                         aKundeNr,
                                         '', // aKundeName
                                         0, //ADataRowID
                                         aUlfd,
                                         aPA,
                                         false,// Genehmigt
                                         '', // aPortalNotizen
                                         0 // Termindatum
                                         );
  try
    result := Find(mProbenAnalyse,
                   aFindList,
                   mSort_PA_PI_KundeNr_AnalyseNr_Ulfd,
                   aSorted,
                   aStartIndex);
  finally
    mSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Free;
  end;
end;

procedure TProbenAnalysenListe.Loesche(aPI: int64; aUlfd: Integer);
var
  mSuchListe: TProbenAnalysenListe;
  I: Integer;
begin
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    if FindAnalysePI_Ulfd(aPI,aUlfd,mSuchliste)
    then begin
      for I := 0 to mSuchliste.Count - 1
      do Remove(mSuchliste[i]);
    end;//if
  finally
    mSuchListe.Free;
  end;
end;

procedure TProbenAnalysenListe.SetzeAltKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aKundeNr,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.AltKundeNr := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeAltPA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aPA,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.AltPA := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeHoneytrace(aPI: int64; aUlfd: Integer; aHoneytraceModus: THoneytraceModus; aForce: Boolean; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aHoneytraceModus,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           if  (((aHoneytraceModus in [htmCreateProduction, htmCreateTest])and aForce )
                           or (aHoneytraceModus = htmNoCreate))
                           then aProbenAnalyse.HoneytraceModus:= aWert
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeKunde0(aPI: int64; aUlfd, aNummer: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aNummer,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.FuerKunde := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeKunde1(aPI: int64; aUlfd, aNummer: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aNummer,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.FuerKundeZ1 := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeKunde2(aPI: int64; aUlfd, aNummer: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aNummer,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.FuerKundeZ2 := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aKundeNr,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.KundeNr := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzePA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aPA,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.PA := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzePB(aPI: int64; aUlfd: Integer; aPB: int64; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aPB,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.PB := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzePIPA_Bemerkung(aPI: int64; aUlfd: Integer; const aBemerkung: string; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aBemerkung,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.PIPABemerkung := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeProbenAnalyseWert(aPI: int64; aUlfd: Integer; aWert: Variant; aSetzeWertPrim: TSetzeWertProbenAnalyse; aIsSorted: Boolean);
var
  mFindList: TProbenAnalysenListe;
  mIndex: integer;
begin
  mFindList:= TProbenAnalysenListe.Create;
  try
    if FindPI_Ulfd(aPI,
                   aUlfd,
                   mFindList,
                   aIsSorted)
   then begin
     mIndex := IndexOf(mFindList[0]);

     if (mIndex > -1)
     then aSetzeWertPrim(Items[mIndex], aWert);
   end;//if
  finally
    mFindList.Free;
  end;
end;

procedure TProbenAnalysenListe.SetzePruefSatz(aPI: int64; aUlfd: Integer; aLadisPruefSatz: PruefType; aIsSorted: Boolean = false);
var
  mFindList: TProbenAnalysenListe;
  mIndex: integer;
begin
  mFindList:= TProbenAnalysenListe.Create;
  try
    if FindPI_Ulfd(aPI,
                   aUlfd,
                   mFindList,
                   aIsSorted)
   then begin
     mIndex := IndexOf(mFindList[0]);

     if (mIndex > -1)
     then Items[mIndex].LadisPruef := aLadisPruefSatz;
   end;//if
  finally
    mFindList.Free;
  end;
end;

procedure TProbenAnalysenListe.SetzeVersion(aPI: int64; aUlfd, aVersion: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aVersion,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.PbVersionAsInt := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SortPB_MitVersion;
var
  mSortPB_MitVersion: TSortPB_MitVersion;
begin
  mSortPB_MitVersion:= TSortPB_MitVersion.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSortPB_MitVersion)));
  finally
    mSortPB_MitVersion.Free;
  end;
end;

procedure TProbenAnalysenListe.SortPB_OhneVersion;
var
  mSortPB_OhneVersion: TSortPB_OhneVersion;
begin
  mSortPB_OhneVersion:= TSortPB_OhneVersion.Create;
  try
  Sort((TComparer<IProbenAnalyse>(mSortPB_OhneVersion)));
  finally
    mSortPB_OhneVersion.Free;
  end;
end;

procedure TProbenAnalysenListe.SortPI;
var
  mSortPI: TSortPI;
begin
  mSortPI:= TSortPI.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSortPI)));
  finally
    mSortPI.Free;
  end;
end;

procedure TProbenAnalysenListe.SortPI_Termin;
var
  mSortPI_Termin: TSortPI_Termin;
begin
  mSortPI_Termin:= TSortPI_Termin.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSortPI_Termin)));
  finally
    mSortPI_Termin.Free;
  end;
end;

procedure TProbenAnalysenListe.SortPI_Ulfd;
var
  mTSortPIundULfd: TSortPIundULfd;
begin
  mTSortPIundULfd := TSortPIundULfd.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mTSortPIundULfd)));
  finally
    mTSortPIundULfd.Free;
  end;
end;

procedure TProbenAnalysenListe.Sort_AltPA;
var
  mSortAltPA: TSortAltPA;
begin
  mSortAltPA:= TSortAltPA.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSortAltPA)));
  finally
    mSortAltPA.Free;
  end;
end;

procedure TProbenAnalysenListe.Sort_PA;
var
  mSortPA: TSortPA;
begin
  mSortPA:= TSortPA.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSortPA)));
  finally
    mSortPA.Free;
  end;
end;

procedure TProbenAnalysenListe.Sort_PA_KundeNr;
var
  mSort_PA_KundeNr: TSort_PA_KundeNr;
begin
  mSort_PA_KundeNr:= TSort_PA_KundeNr.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSort_PA_KundeNr)));
  finally
    mSort_PA_KundeNr.Free;

  end;
end;

procedure TProbenAnalysenListe.Sort_PA_PI_KundeNr_AnalyseNr_Ulfd;
var
  mSort_PA_PI_KundeNr_AnalyseNr_Ulfd: TSort_PA_PI_KundeNr_AnalyseNr_Ulfd;
begin
  mSort_PA_PI_KundeNr_AnalyseNr_Ulfd:= TSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSort_PA_PI_KundeNr_AnalyseNr_Ulfd)));
  finally
    mSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Free;
  end;
end;

procedure TProbenAnalysenListe.Sort_PI_PA;
var
  mSort_PI_PA: TSort_PI_PA;
begin
  mSort_PI_PA:= TSort_PI_PA.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSort_PI_PA)));
  finally
    mSort_PI_PA.Free;
  end;
end;

procedure TProbenAnalysenListe.Sort_PI_PA_Kunde;
var
  mSort_PI_PA_Kunde: TSort_PI_PA_Kunde;
begin
  mSort_PI_PA_Kunde:= TSort_PI_PA_Kunde.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSort_PI_PA_Kunde)));
  finally
    mSort_PI_PA_Kunde.Free;
  end;
end;

procedure TProbenAnalysenListe.SyncAltKundeNrZuKundeNr;
var
  I: Integer;
begin
  for I := 0 to Count - 1
  do Items[i].AltKundeNr := Items[i].KundeNr;
end;

procedure TProbenAnalysenListe.SyncAltPAzuPA;
var
  I: Integer;
begin
  for I := 0 to Count - 1
  do Items[i].AltPA := Items[i].PA;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortAltPA ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortAltPA.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.AltPA - aProbenAnalyse2.AltPA;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortKundeNr ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortKundeNr.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPA *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPA.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPB_MitVersion ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPB_MitVersion.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := CompareStr(aProbenAnalyse1.PbMitVersion,aProbenAnalyse2.PbMitVersion);
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPB_OhneVersion ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPB_OhneVersion.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PB - aProbenAnalyse2.PB;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPI *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPI.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe.TSortPiAnalyse **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPiAnalyse.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mAnalyse1, mAnalyse2: Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;
  if(result = 0)
  then begin
    result := CompareStr(aProbenAnalyse1.Analyse,aProbenAnalyse2.Analyse);
    if(result <> 0)
    then begin
      TryStrToInt(aProbenAnalyse1.Analyse,mAnalyse1);
      TryStrToInt(aProbenAnalyse2.Analyse,mAnalyse2);
      result := TAnalyse.StaticNurAnalyseNr(mAnalyse1) - TAnalyse.StaticNurAnalyseNr(mAnalyse2);
    end;
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe.TSortPIundULfd **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPIundULfd.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if(result <> 0)
  then exit;

  result := aProbenAnalyse1.Ulfd - aProbenAnalyse2.Ulfd;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe.TSortPI_Termin **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPI_Termin.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  if (aProbenAnalyse1.TerminDatum > aProbenAnalyse2.TerminDatum)
  then result := 1
  else if (aProbenAnalyse1.TerminDatum < aProbenAnalyse2.TerminDatum)
  then result := -1
  else result := 0
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbenAnalysenListe.TSort_PA_KundeNr *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PA_KundeNr.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSort_PA_PI_KundeNr_AnalyseNr_Ulfd ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mAnalyse1, mAnalyse2: Integer;
begin
  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.Ulfd - aProbenAnalyse2.Ulfd;

  if (result <> 0)
  then exit;


  TryStrToInt(aProbenAnalyse1.Analyse,mAnalyse1);
  TryStrToInt(aProbenAnalyse2.Analyse,mAnalyse2);
  result := TAnalyse.StaticNurAnalyseNr(mAnalyse1) - TAnalyse.StaticNurAnalyseNr(mAnalyse2);
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSort_PI_PA ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PI_PA.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbenAnalysenListe.TSort_PI_PA_Kunde ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PI_PA_Kunde.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;
end;

end.
