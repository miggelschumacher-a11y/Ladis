unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource, uPruefsatz, uKunde, uAnalyse, Classes,dProbe, dSyncDB,Typen, uProtokoll,uAnalyseDB, uHoneytrace,
     uFehlerForm, uFehler, JvDBUltimGrid, Vcl.DBGrids, uException, uLadisProgressForm, uProbenAnalysePA, uProbenAnalyse, uKundeEx,
     System.Generics.Collections, Generics.Defaults,
     dKonfig, Messages, dCheck, uProtokollSharedTypes, Data.DB, uFixParaManager, uFixPara;

type
  TLadisActionContext = (lacOhne,
                         lacDuplikat,
                         lacNullPI);

  TLadisProbeDuplikateFn = reference to procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
  TLadisProbeNullPiFn = reference to procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
  TLadisPruefsatzDuplikateFn = reference to procedure(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
  TLadisPruefsatzNullPiFn = reference to procedure(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
  TCheckPiFn = reference to procedure(aLoadFailList: TStringList);
  TPI_Check = (chkPruefVorhanden,  chkPruefauftragGedruckt, chkPAgegenKundeNr, chkPruefgegenProbePruefauftrag);

  TProbeManagerInfo = class(TFehler)
  public
    procedure Init(aGrid: TJvDBUltimGrid); override; stdcall;
  end;

  TProbeManager = class(TInterfacedObject)
  private
    type
      TPaPruefStatusPrim = ( ExistiertNicht,
                             Existiert
                             );
      TLoadProbeFn = reference to procedure(aSatzNr: integer; var aLadisProbe: ProbenType);
      TCheckDoppelte = class(TObject)
      public
        /// <summary>
        /// Sucht doppelte Proben-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
        /// </summary>
        procedure DoppelteProben;
        /// <summary>
        /// Sucht doppelte Pruef-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
        /// </summary>
        procedure DoppeltePruefsaetze;
        procedure CalcMonatJahr(var aMonat: Integer; aJahr: Integer);
      end;

  private
    const
      cProtokollDatei = 'Repair-Protokoll';
      cProtokollDateiExt = 'txt';
      cNichtAktiv = 0;
      cAktiv = 1;
      cProtokollBasisVz = 'Protokolle\';
      cMitPruefsaetze = true;
      cRepairProtokolle = cProtokollBasisVz + 'Repair-Protokolle';
      cPIinLadisSuchen = cProtokollBasisVz + 'PIs-aus-DB-in-LadisProben-suchen';
      cProbenAnalyseninLadisSuchen = cProtokollBasisVz + 'Proben-Analysen-aus-DB-in-LadisProben-suchen';
    var
      fLadisDB: TLadisDB;
      fLaufendeProbenListe: TProbenListe;
      fProbenListe: TProbenListe;
      fPruefsatzListe: TPruefsatzListe;
      fMsgWin: THandle;
      fAbbruch: Boolean;
      fInfoForm: TFehlerForm;
      fProbeManagerInfo: IFehler;
      fProbeData: TProbeData;
      fCmpProtokoll: TStringlist;
      fProtokoll: TStringlist;
      /// <summary>
      /// Wird aus Datei gefüllt, in der sich die PI-Nummern befinden,
      /// die in Ladis gelöscht wurden.
      /// </summary>
      fGeloeschteProben: TStringlist;
      /// <summary>
      /// Wird aus Datei gefüllt, in der sich die PI-Nummern und die Lfd-Nr des Prüfsatzes  befinden,
      /// der in Ladis gelöscht wurden.
      /// </summary>
      fGeloeschtePruefsaetze: TStringlist;
      fSyncData: TSyncData;
      fICheckProtokoll: IProtokoll;
      fKundeEx: TKundeEx;
      fAnalyseDB: TAnalyseDB;
      fKonfigData: TKonfigData;
      fCheckData: TCheckData;
      fFehlerInfo: TStringlist;
    procedure SetAbbruch(Value: Boolean);
    /// <summary>
    /// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
    /// Die Listen müssen vor Aufruf der Routine sortiert werden!
    /// </summary>
    procedure PruefsatzToMemTable(aPruefSatz: TPruefsatz; aRefToProbe: Integer = 0);
    procedure LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
    procedure DupProbeInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    procedure DupPruefsatzInfo(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
    function GetProtokollOrdner: string;
    procedure AddProtokoll(const aText: string; aAllowDups: Boolean = false);
    procedure DoLadisPruefsatzDuplikatePrim(aPruefsatzListe: TPruefsatzListe; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aTraceAction: Boolean; aSuchListeMin: Integer);
    procedure FuelleProbenAnalysePrim(aProbenAnalyse: TProbenAnalyse; aPI: int64; aUlfd, aPA: Integer; aHoneytrace: THoneytraceModus; const aPI_PA_Bemerkung, aTerminZeit, aAngelegtVon: string; aPB_Nr: int64; aPDF_DB_Ref: Integer; const aPB_PDF_Name: string; aIsActive, aGesamtergebnis, aAnalyseNr, aStatus, aPruefErgebnis, aAbgesendet: Integer; const aProdukt: string; aFibuAusgegeben, aFuerKunde, aNachuntersuchNr, aWennDannTabNr, aTempSnr, aABSent, aStatusLabor, aFuerKundeZ1, aFuerKundeZ2, aZusatzPB4KundNr, aGenehmigt: Integer; aTerminDatum: TDateTime; aUnterschriftNr, aAkkreditiert, aUnterauftrag, aUnterauftragWer, aBeginn_Wer, aEnde_Wer: Integer; aEnde_Datum: TDateTime; const aBeurteilung: string; aErfassKz: Integer; aBeginn_Datum, aAbschluss_Datum: TDateTime; const aBeginn_Zeit, aEnde_Zeit, aKundenAuftrag: string; aVersandDatum: TDateTime; const aHistorie: string; aPBGenehmigung_Genehmigt, aPBGenehmigung_Wer: Integer; aPBGenehmigung_Datum: TDateTime; const aPBGenehmigung_Zeit: string;
        aPiInLabor_Status, aPiInLabor_WerIn: Integer; aPiInLabor_DatumIn: TDateTime; const aPiInLabor_ZeitIn: string; aPiInLabor_WerAus: Integer; aPiInLabor_DatumAus: TDateTime; const aPiInLabor_ZeitAus: string; aStandardTextVerwenden: Integer; aPOA: int64; aPruefauftragKategorie, aErgebnisTextNr1, aErgebnisTextNr2, aErgebnisTextNr3, aErgebnisTextNr4, aErgebnisTextNr5, aPI_Lfd, aPbVersionNr: Integer; const aHoneytraceID, aHoneytraceBatch, aAnalyseName: string; aKundeNr: Integer; const aKundeName: string; aPB_PDF: TStream; aID: Integer);
    procedure CheckSafePA_ReceiverPrc(var aMsg: TMessage);
    /// <summary>
    /// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
    /// Wenn nicht, werden sie angelegt.
    /// </summary>
    procedure CheckProbenAnalysenIn_Probe_pruefauftrag(aProbe: TProbe);
    procedure CheckLadisProbenPrim(aLoadProbeFn: TLoadProbeFn; aFileSize: Integer);
    function CreateFaktuCheckProtokoll: TProtokoll;
    /// <summary>
    /// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
    /// </summary>
    function GetProbenCheckMonateAusIni: Integer;
    /// <summary>
    /// Erstellt fehlende Proben aus DB-Daten
    /// </summary>
    procedure ErstelleProbenAusDB_NotQuiet(aDataset: TDataset); overload;
    /// <summary>
    /// Erstellt fehlende Proben aus DB-Daten
    /// </summary>
    procedure ErstelleProbenAusDB_Prim(aDataset: TDataset; aLadisProgressForm: TLadisProgressForm = nil);
    function GetFixParaListe: TFixParaList;
  public
    type
      TPaPruefStatus = TPaPruefStatusPrim;
    constructor Create;
    destructor Destroy; override;
    /// <summary>
    /// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
    /// </summary>
    class function StaticGet_VonPI_LadisProbenCheck: string;
    class function StaticGetAbDatumProbExCheck: TDateTime; static;
    procedure LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
    function SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aSafePAPIAnalyse_ID: Integer = 0): Integer;
    procedure LoeschePA_ID(aID: Integer);
    procedure LoeschePA_Nr(aPA_Nr: Integer);
    function SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
    procedure DoRepair(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
    class procedure StaticDoRepair(aAbDatum: TDateTime = 0); static;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    procedure FuelleProbenAnalyseByDB(aPI: int64; aULfd: integer; aProbenAnalyse: TProbenAnalyse; aProbenAnalyseFields: array of TProbenAnalyseFields);
    function HoleProbenAnalysePA_BemerkungDB(aPI: int64; aULfd: integer): string;
    procedure LadeProbenAnalysen(aPI: int64; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive);
    /// <summary>
    /// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
    /// Eventuell müssen diese Listen aufgefrischt werden!
    /// </summary>
    procedure LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
    procedure SortPruefDataset(const aIndexFieldName: string);
    procedure DoAbbruch(aObject: TObject);
    procedure PBtoPortal;
    /// <summary>
    /// Löscht die selektierten Daten aus mtPruef.
    /// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
    /// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
    /// </summary>
    procedure AuswahlLoeschen;
    procedure LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
    procedure LadeEineProbe(const aPI: string);
    procedure ShowInfo(aOwner: TComponent; const aCaption: string = 'Info');
    procedure onDestroyFehlerForm(aSender: TObject);
    class procedure StaticEvalProbenAbschluss; static;
    procedure StaticPruefeMehrfachPI;
    procedure DoLadisProbenDuplikate(aAbDatum: TDateTime; aDoLadisProbenDuplikateFn: TLadisProbeDuplikateFn; aDoLadisProbenNullPiFn: TLadisProbeNullPiFn; aTraceAction, aNurInfo: Boolean);
    procedure DoLadisPruefsatzDuplikate(aAbDatum: TDateTime; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aDoLadisPruefsatzNullPiFn: TLadisPruefsatzNullPiFn; aTraceAction, aNurInfo: Boolean);
    procedure DelProbe(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    procedure DelPruefsatz(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
    procedure SaveProtokollx;
    class procedure StaticErstelleProbenAusDB_Daten; static;
    procedure RepairProben(aNurPruefen: Boolean);
    procedure DelProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
    /// <summary>
    /// Speichert PA-Daten in die SafePA-DB-Tabellen
    /// </summary>
    procedure DoProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer; const aPruefAuftragDruckPI: string; aMessageWin: THandle);
    procedure CopyPA_DB_ID(aQuellPA_ProbenanalysenListe, aZielPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
    procedure SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste); overload;
    procedure SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPI: int64; aSorted: Boolean = true); overload;
    function IstGenehmigt(aPI: int64; aUlfd: Integer; const aPB: string): Boolean;
    procedure DoPA_Nachtragen;
    class procedure StaticDoPA_Nachtragen; static;
    /// <summary>
    /// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
    /// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
    /// Ein PA wird immer in einer Rechnung abgerechnet. 
    /// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein. 
    /// Ansonsten liegt ein Fehler vor.
    /// </summary>
    procedure SetPA_RechnungsNr(aPA_Nr: Integer); overload;
    procedure LadeEinePIausLadis(aPI: int64; aVonPA, aBisPA: integer; aUpdateMode, aMitProtokoll: Boolean);
    /// <summary>
    /// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
    /// </summary>
    procedure LadePIausLadis(aVonPI, aBisPI: int64; aVonPA, aBisPA: integer; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean);
    procedure PaInfo(aVonPA, aBisPA: integer; aEmptyDataset: Boolean = true);
    /// <summary>
    /// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
    /// </summary>
    class procedure StaticLadePIausLadis(aVonPI, aBisPI: int64; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean); static;
    function PAaendern(aNeuPA: Integer; aInfo: TStringList; aPI: int64; aULfd: TStringList): Boolean;
    procedure InitProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64); overload;
    procedure InitFromDB(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
    procedure InitFromListe(aProbenAnalyseListe, aQuellProbenAnalyseListe: TProbenAnalysenListe; aPI: int64);
    function HoneytraceModus(aPI: int64; aUlfd, aKundeNr, aPA: Integer; const aPA_Bemerkung, aPI_PA_Bemerkung, aTerminZeit, aAngelegtVon, aPB_PDF_Name, aPB_Nr: string; aPDF_DB_Ref: Integer; aHoneytraceModus: THoneytraceModus; aIsActive, aGesamtergebnis, aAnalyseNr, aStatus, aPruefErgebnis, aAbgesendet: Integer; const aProdukt: string; aFibuAusgegeben, aFuerKunde, aNachuntersuchNr, aWennDannTabNr, aTempSnr, aABSent, aStatusLabor, aFuerKundeZ1, aFuerKundeZ2, aZusatzPB4KundNr, aGenehmigt: Integer; aTerminDatum: TDateTime; aUnterschriftNr, aAkkreditiert, aUnterauftrag, aUnterauftragWer, aBeginn_Wer, aEnde_Wer: Integer; aEnde_Datum: TDateTime; const aBeurteilung: string; aErfassKz: Integer; aBeginn_Datum, aAbschluss_Datum: TDateTime; const aBeginn_Zeit, aEnde_Zeit, aKundenAuftrag: string; aVersandDatum: TDateTime; const aHistorie: string; aPBGenehmigung_Genehmigt, aPBGenehmigung_Wer: Integer; aPBGenehmigung_Datum: TDateTime; const aPBGenehmigung_Zeit: string; aPiInLabor_Status,
        aPiInLabor_WerIn: Integer; aPiInLabor_DatumIn: TDateTime; const aPiInLabor_ZeitIn: string; aPiInLabor_WerAus: Integer; aPiInLabor_DatumAus: TDateTime; const aPiInLabor_ZeitAus: string; aStandardTextVerwenden: Integer; aPOA: int64; aPruefauftragKategorie, aErgebnisTextNr1, aErgebnisTextNr2, aErgebnisTextNr3, aErgebnisTextNr4, aErgebnisTextNr5, aPI_Lfd: Integer; out aNeuerSatz: Boolean): THoneytraceModus;
    procedure SpeicherProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe);
    /// <summary>
    /// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
    /// </summary>
    function GetPIPA_Bemerkung(const aPI: string; aPA: Integer): string;
    /// <summary>
    /// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
    /// </summary>
    class function StaticGetPIPA_Bemerkung(const aPI: string; aPA: Integer): string; static;
    /// <summary>
    /// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
    /// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
    /// und setzt diesen in die Tabelle „ProbenAnalyse”.
    /// </summary>
    procedure DoProbenAnalysePA_Nachtragen;
    class procedure StaticDoProbenAnalysePA_Nachtragen; static;
    procedure CheckSafeDetailPA;
    procedure CheckSafePA;
    class procedure StaticCheckSafePA; static;
    procedure CheckPI(const aVonPI: string; aLoadFailFn: TCheckPiFn);
    class procedure StaticCheckPI(const aVonPI: string; aLoadFailFn: TCheckPiFn); static;
    procedure CheckLadisProben;
    class procedure StaticCheckLadisProben; static;
    function SpeicherProbeEx(const aPI: string; aAngelegtAm: TDateTime; const aAngelegtVon, aProduktbezeichnung3, aHoneytraceBatch: string; aPruefauftragGedrucktAm, aPIDat: TDateTime; aPI_Lfd, aKundenNummer0, aKundenNummer1, aKundenNummer2, aKopieNr: Integer; const aStrukturKey: string; aAbgeschlossen, aGesamtergebnis, aVorlaeufigKz: Integer; aPVDatum, aTerminDatum: TDateTime; const aTerminZeit: string; aPVLfd, aErfassKz: Integer; aProbenEingangDatum, aVerfallDatum: TDateTime; aEingangPer, aVerpackung: Integer; const aAnzahlStr, aTemperaturStr, aSichtpruefung, aInfos, aProdukt, aCharge1, aCharge2, aCharge3, aProbenentnahme, aIntFirma, aIntLandKz: string; aLagerraumKz: Integer; const aHerkunftslandKz, aIntKopierGrund, aPaBemerkung, aHistorie, aVersenderLand: string; aSicherung: Integer; const aSiegelnummer: string; aProbenlagerzeit: Integer; aID: Integer = 0): Integer;
    procedure ErstelleProbenAusDB_Main(aQuiet: Boolean);
    function SetzeProbenAnalyse_PbNr(const aPI: string; aULfd: Integer; const aPB_Nr: string; aKorrekturNr: Integer): Boolean;
    procedure SpeicherProbeDB(aLadisProbe: ProbenType);
    class procedure StaticSpeicherProbeDB(aLadisProbe: ProbenType); static;
    /// <summary>
    /// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
    /// Wenn, nicht wird der Ladis-Datensatz geladen.
    /// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
    /// </summary>
    procedure Add_ProbePruefauftrag_Exc_ProbeEx(aAbPI_Datum: TDateTime);
    /// <summary>
    /// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
    /// Wenn, nicht wird der Ladis-Datensatz geladen.
    /// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
    /// </summary>
    class procedure StaticAdd_ProbePruefauftrag_Exc_ProbeEx(aAbPI_Datum: TDateTime); static;
    /// <summary>
    /// Prüft, ob der PA gedruckt wurde.
    /// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
    /// </summary>
    class procedure StaticCheckPA_Gedruckt; static;
    procedure CheckProbeEx;
    class procedure StaticCheckProbeEx; static;
    function CheckProbe(aLadisProbe: ProbenType; aPruefauftragGedruckt: Boolean; aMsgWin: THandle; aPI_CheckArray: array of TPI_Check; aInfoNurbeiFehler: Boolean): Boolean;
    /// <summary>
    /// Prüft, ob der PA gedruckt wurde.
    /// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
    /// </summary>
    procedure CheckPA_Gedruckt;
    function FindCheck(aCheckType: TPI_Check; aPI_CheckArray: array of TPI_Check): Boolean;
    /// <summary>
    /// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
    /// </summary>
    function PIexistsLadis: Boolean;
    function ProbenAnalyseExistsLadis: Boolean;
    /// <summary>
    /// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
    /// </summary>
    class function StaticPIexistsLadis: Boolean; static;
    /// <summary>
    /// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
    /// </summary>
    class function StaticProbenAnalyseExistsLadis: Boolean; static;
    procedure DoProbenAnalyseAbschluss(const aPI: string; aUlfd: Integer; aStatus: TPruefStatus; aAbschlussDatum: TDateTime);
    class procedure StaticDoProbenAnalyseAbschluss(const aPI: string; aUlfd: Integer; aStatus: TPruefStatus; aAbschlussDatum: TDateTime); static;
    /// <summary>
    /// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
    /// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
    /// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
    /// </summary>
    procedure EineProbeNeuAnlegen(aProbe: TProbe);
    /// <summary>
    /// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
    /// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
    /// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
    /// </summary>
    procedure ProbenNeuAnlegen(aProbenListe: TProbenListe);
    class procedure StaticDoppelteProben; static;
    class procedure StaticDoppeltePruefsaetze; static;
    property LadisDB: TLadisDB read fLadisDB;
    property ProbenListe: TProbenListe read fProbenListe;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property Abbruch: Boolean read fAbbruch write SetAbbruch;
    property FehlerForm: TFehlerForm read fInfoForm;
    property ProbeManagerFehler: IFehler read fProbeManagerInfo;
    property ProtokollOrdner: string read GetProtokollOrdner;
    property SyncData: TSyncData read fSyncData write fSyncData;
    property ProbeData: TProbeData read fProbeData;
    property KundeEx: TKundeEx read fKundeEx write fKundeEx;
    property AnalyseDB: TAnalyseDB read fAnalyseDB write fAnalyseDB;
    property KonfigData: TKonfigData read fKonfigData;
    property CheckData: TCheckData read fCheckData;
    property FixParaListe: TFixParaList read GetFixParaListe;
  end;

implementation

uses Forms, Windows, SysUtils, JclStrings, uNummernliste, Sonstig, Calls,Inifiles,uEmail,
  uConvertDatum, DateUtils, uInfoTextManager, Math, Menus, System.IOUtils, NetzIO ,uEvalDB,
  Variants, uFehlerMemData, Dialogs, Data.Win.ADODB, uDatei, uPA_Nachtragen, uLafaktuTyp,
  Funktion, uMessageReceiver, System.Types, uStringlistEx, uPrognose, Mvz;


{
  ************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbeManagerInfo ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeManagerInfo.Init(aGrid: TJvDBUltimGrid);
var
  I: Integer;
begin
  aGrid.Options := aGrid.Options + [dgRowSelect] - [dgEditing];
  for I := 0 to aGrid.Columns.Count - 1
  do begin
    if((SameText(aGrid.Columns[i].FieldName,'ID'))
    or (SameText(aGrid.Columns[i].FieldName,'DB_ID'))
    or (SameText(aGrid.Columns[i].FieldName,'DateinameLangePB_PDF')))
    then begin
      aGrid.Columns[i].Visible := false;
      Continue;
    end;

    if(SameText(aGrid.Columns[i].FieldName,'NurDateinamePB_PDF'))
    then begin
      aGrid.Columns[i].Title.Caption := 'Datei';
      Continue;
    end;

    if(SameText(aGrid.Columns[i].FieldName,'Ok'))
    then aGrid.Columns[i].Title.Caption := 'Status';
  end;//for
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbeManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeManager.Create;
begin
  inherited Create;
  fFehlerInfo := TStringlist.Create();
  fFehlerInfo.Sorted := true;
  fFehlerInfo.Duplicates := TDuplicates.dupIgnore;

  fLadisDB := TLadisDB.Create(nil);
  fSyncData := TSyncData.Create(nil);

  fProbenListe := TProbenListe.Create();
  fPruefsatzListe := TPruefsatzListe.Create();
  fProbeManagerInfo := TProbeManagerInfo.Create();
  fLaufendeProbenListe := TProbenListe.Create();
  fProbeData := TProbeData.Create(nil);
  fProtokoll := TStringList.Create();
  fCmpProtokoll := TStringList.Create();

  fGeloeschteProben := TStringList.Create();
  fGeloeschteProben.Sorted := true;
  fGeloeschteProben.Duplicates := TDuplicates.dupIgnore;

  fGeloeschtePruefsaetze := TStringList.Create();
  fGeloeschtePruefsaetze.Sorted := true;
  fGeloeschtePruefsaetze.Duplicates := TDuplicates.dupIgnore;

  fKundeEx := TKundeEx.Create(Main.CurrentConString);
  fAnalyseDB := TAnalyseDB.Create();
  fKonfigData := TKonfigData.Create(nil);
  fKonfigData.LadeKonfig();
  fCheckData := TCheckData.Create(nil);
end;

destructor TProbeManager.Destroy;
begin
  FreeAndNil(fFehlerInfo);
  FreeAndNil(fCheckData);
  FreeAndNil(fKonfigData);
  FreeAndNil(fAnalyseDB);
  FreeAndNil(fKundeEx);
  FreeAndNil(fProtokoll);
  FreeAndNil(fSyncData);
  FreeAndNil(fGeloeschtePruefsaetze);
  FreeAndNil(fGeloeschteProben);
  FreeAndNil(fCmpProtokoll);
  FreeAndNil(fProtokoll);
  FreeAndNil(fProbeData);
  FreeAndNil(fLaufendeProbenListe);
  fProbeManagerInfo := nil;
  if Assigned(fInfoForm)
  then fInfoForm.Free;
  FreeAndNil(fPruefsatzListe);
  FreeAndNil(fProbenListe);
  FreeAndNil(fLadisDB);
  fICheckProtokoll := nil;
  inherited Destroy;
end;

procedure TProbeManager.AddProtokoll(const aText: string; aAllowDups: Boolean = false);
begin
  if(Trim(aText) <> '')
  and(aAllowDups or(fCmpProtokoll.IndexOf(aText) = -1))
  then begin
    fProtokoll.Add(aText);
    fCmpProtokoll.Add(aText);
  end;
end;

/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
procedure TProbeManager.Add_ProbePruefauftrag_Exc_ProbeEx(aAbPI_Datum: TDateTime);
var
  mProbe: TProbe;
  mLadisProbe: ProbenType;
begin
  if ProbeData.LadeProbePruefauftragNotExistInProbeEx(aAbPI_Datum)
  then begin
    mProbe:= TProbe.Create;
    try
      ProbeData.qrProbePruefauftrag_Exc_ProbeEx.First;
      while not ProbeData.qrProbePruefauftrag_Exc_ProbeEx.Eof
      do begin
        try
          if mProbe.LoadProbe(ProbeData.qrProbePruefauftrag_Exc_ProbeEx.FieldByName('PiNr').AsString)
          then begin
            mLadisProbe := mProbe.LadisProbe;

            if (ProbeData.qrProbePruefauftrag_Exc_ProbeEx.FieldByName('PiNr').AsString <> mProbe.GetPI)
            then begin
              fFehlerInfo.Add(Format('Probe mit PI%s aus Ladis geladen, aber die Ladis-Probe hat eine andere PI -> PI%s!',[ProbeData.qrProbePruefauftrag_Exc_ProbeEx.FieldByName('PiNr').AsString,mProbe.GetPI]));
              Continue;
            end;//if

            fICheckProtokoll.AddProtokollEintrag(Format('Probe mit PI%s aus Ladis geladen.',[mProbe.GetPI]));
            SpeicherProbeEx(  mProbe.GetPI
                             ,now // Ist bei bestehendem Datensatz irrelevant
                             ,ZugriffKomplettName
                             ,Strip(mLadisProbe.Charge3) //aProduktbezeichnung3
                             ,'' // HoneytraceBatch
                             ,TConvertDatum.Static_GetLadisMinDateTime //PruefauftragGedrucktAm
                             ,TConvertDatum.StaticIntDateToDateTime(mLadisProbe.PIDat)
                             ,mLadisProbe.PILfd
                             ,mLadisProbe.KundenNummer0
                             ,mLadisProbe.KundenNummer1
                             ,mLadisProbe.KundenNummer2
                             ,mLadisProbe.KopieNr
                             ,Strip(mLadisProbe.StrukturKey)
                             ,mLadisProbe.Abgeschlossen
                             ,mLadisProbe.Gesamtergebnis
                             ,mLadisProbe.VorlaeufigKz
                             ,TConvertDatum.StaticIntDateToDateTime(mLadisProbe.PVDat)
                             ,TConvertDatum.StaticIntDateToDateTime(mLadisProbe.TerminDat)
                             ,ZeitStri(mLadisProbe.TerminZeit)
                             ,mLadisProbe.PVLfd
                             ,mLadisProbe.ErfassKz
                             ,TConvertDatum.StaticIntDateToDateTime(mLadisProbe.ProbenEingang)
                             ,TConvertDatum.StaticIntDateToDateTime(mLadisProbe.VerfallDat)
                             ,mLadisProbe.EingangPer
                             ,mLadisProbe.Verpackung
                             ,Strip(mLadisProbe.Anzahl)
                             ,Strip(mLadisProbe.Temperatur)
                             ,Strip(mLadisProbe.Sichtpruefung)
                             ,mProbe.GetInfo
                             ,Strip(mLadisProbe.Produkt)
                             ,Strip(mLadisProbe.Charge1)
                             ,Strip(mLadisProbe.Charge2)
                             ,Strip(mLadisProbe.Charge3)
                             ,Strip(mLadisProbe.Probenentnahme)
                             ,Strip(mLadisProbe.IntFirma)
                             ,Strip(mLadisProbe.IntLandKz)
                             ,mLadisProbe.LagerraumKz
                             ,Strip(mLadisProbe.HerkunftslandKz)
                             ,Strip(mLadisProbe.IntKopierGrund)
                             ,mProbe.GetPA_Bemerkung
                             ,mProbe.GetHistorie
                             ,Strip(mLadisProbe.VersenderLandKz)
                             ,mLadisProbe.Sicherung
                             ,Strip(mLadisProbe.Siegelnummer)
                             ,mLadisProbe.ProbLagerZeit);

            fICheckProtokoll.AddProtokollEintrag(Format('PI%s in DB-Tabelle "ProbeEx angelegt.',[mProbe.GetPI]));
          end
          else fFehlerInfo.Add (Format('Konnte Probe mit PI%s nicht in Ladis finden!',[ProbeData.qrProbePruefauftrag_Exc_ProbeEx.FieldByName('PiNr').AsString]));
        finally
          ProbeData.qrProbePruefauftrag_Exc_ProbeEx.Next;
        end;
      end;//while
    finally
      mProbe.Free;
    end;
  end;//if
end;

/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
procedure TProbeManager.AuswahlLoeschen;
var
  mProcLevelID,
  mLoopLevelID : integer;
  mPrtSuchSatz: TPruefSatz;
  mPiListe: TStringList;
  mPbListe: TStringList;
  mKundeNrListe: TStringList;
  mKundeNameListe: TStringList;
  mPaNrListe: TStringList;
  mPBDatumListe: TStringList;
  mAnalyseNrListe: TStringList;
  mAnalyseNameListe: TStringList;
  mLoeschListe: TStringList;
  mPiText: string;
  mPI: Int64;
  mPB: Int64;
  mPA: integer;
  mKundeNr: Integer;
  mKundeName: string;
  mPB_Datum: TDateTime;
  mPB_DatumText: string;
  mAnalyseNr: integer;
  mAnalyseName: string;
  mUlfd: integer;
  mIndex: Integer;
begin
  if LadisDB.mtPruef.IsEmpty
  then exit;

  mLoeschListe:= TStringList.Create;

  mPiListe:= TStringList.Create;
  mPiListe.Duplicates := TDuplicates.dupIgnore;
  mPiListe.Sorted := true;
  mLoeschListe.AddObject('PI', mPiListe);

  mPbListe:= TStringList.Create;
  mPbListe.Duplicates := TDuplicates.dupIgnore;
  mPbListe.Sorted := true;
  mLoeschListe.AddObject('PB', mPbListe);

  mPBDatumListe:= TStringList.Create;
  mPBDatumListe.Duplicates := TDuplicates.dupIgnore;
  mPBDatumListe.Sorted := true;
  mLoeschListe.AddObject('PB-Datum', mPBDatumListe);

  mKundeNrListe:= TStringList.Create;
  mKundeNrListe.Duplicates := TDuplicates.dupIgnore;
  mKundeNrListe.Sorted := true;
  mLoeschListe.AddObject('Kunde-Nr', mKundeNrListe);

  mKundeNameListe:= TStringList.Create;
  mKundeNameListe.Duplicates := TDuplicates.dupIgnore;
  mKundeNameListe.Sorted := true;
  mLoeschListe.AddObject('Kunde-Name', mKundeNameListe);

  mPaNrListe:= TStringList.Create;
  mPaNrListe.Duplicates := TDuplicates.dupIgnore;
  mPaNrListe.Sorted := true;
  mLoeschListe.AddObject('PA', mPaNrListe);

  mAnalyseNrListe:= TStringList.Create;
  mAnalyseNrListe.Duplicates := TDuplicates.dupIgnore;
  mAnalyseNrListe.Sorted := true;
  mLoeschListe.AddObject('Analyse-Nr', mAnalyseNrListe);

  mAnalyseNameListe:= TStringList.Create;
  mAnalyseNameListe.Duplicates := TDuplicates.dupIgnore;
  mAnalyseNameListe.Sorted := true;
  mLoeschListe.AddObject('Analyse-Name', mAnalyseNameListe);

  PruefsatzListe.SortPI_ULfd;
  mProcLevelID := LadisDB.mtPruef.FieldByName('ID').AsInteger;
  LadisDB.mtPruef.DisableControls;
  try
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      if (LadisDB.mtPruef.FieldByName('Ok').AsInteger = 1)
      then begin
        mPrtSuchSatz := PruefsatzListe.FindPI_Ulfd( LadisDB.mtPruefPI.AsString,
                                                    LadisDB.mtPruefUlfd.AsInteger,
                                                    true // Ist sortiert
                                                    );
        mPI:= LadisDB.mtPruefPI.AsLargeInt;
        mPiText:= IntToStr(LadisDB.mtPruefPI.AsLargeInt);
        mUlfd:=LadisDB.mtPruefUlfd.AsInteger;
        mPB:= LadisDB.mtPruefPbNr.AsLargeInt;
        mPA:= LadisDB.mtPruefPaNr.AsInteger;
        mKundeNr:= LadisDB.mtPruefKundeNummer.AsInteger;
        mKundeName:= LadisDB.mtPruefKundeName1.AsString;
        mPB_Datum:= LadisDB.mtPruefPB_Datum.AsDateTime;
        mPB_DatumText:= LadisDB.mtPruefPB_Datum.AsString;
        mAnalyseNr:= LadisDB.mtPruefAnalyseart.AsInteger;
        mAnalyseName:= LadisDB.mtPruefAnalyseName.AsString;

        LadisDB.mtPruef.Delete;
        // Der Datensatz mit "PI;Ulfd" ist aus mtPruef gelöscht worden
        // Dataset-Cursor merken
        mLoopLevelID := LadisDB.mtPruef.FieldByName('ID').AsInteger;

//        // Prüfen, ob es noch weitere Datensätze mit der PI gibt.
//        if not LadisDB.mtPruef.Locate('PI',mPI,[])
//        then mPiListe.Add(IntToStr(mPI));
//
//        // Prüfen, ob es noch weitere Datensätze mit dem PB gibt.
//        if not LadisDB.mtPruef.Locate('PBNr',mPB,[])
//        then mPbListe.Add(IntToStr(mPB));
//
//        // Prüfen, ob es noch weitere Datensätze mit der PA gibt.
//        if not LadisDB.mtPruef.Locate('PaNr',mPA,[])
//        then mPaNrListe.Add(IntToStr(mPA));
//
//        // Prüfen, ob es noch weitere Datensätze mit der Kunden-Nr gibt.
//        if not LadisDB.mtPruef.Locate('KundeNummer',mKundeNr,[])
//        then begin
//          mKundeNrListe.Add(IntToStr(mKundeNr));
//          mKundeNameListe.Add(mKundeName);
//        end;
//
//        // Prüfen, ob es noch weitere Datensätze mit der Analysen-Nr gibt.
//        if not LadisDB.mtPruef.Locate('Analyseart',mAnalyseNr,[])
//        then begin
//          mAnalyseNrListe.Add(IntToStr(mAnalyseNr));
//          mAnalyseNameListe.Add(mAnalyseName);
//        end;
//
//        // Prüfen, ob es noch weitere Datensätze mit dem PB-Datum gibt.
//        if not LadisDB.mtPruef.Locate('PB_Datum',mPB_Datum,[])
//        then mPBDatumListe.Add(mPB_DatumText);

        LadisDB.mtPruef.Locate('ID',mLoopLevelID,[]);
      end
      else LadisDB.mtPruef.Next;
    end;//while
    LadisDB.mtPruef.Locate('ID',mProcLevelID,[]);
    PostMessage(MsgWin, cOnPruefauftragGeloescht, Integer(mLoeschListe),0);
    Application.ProcessMessages;
  finally
    mPiListe.Free;
    mPbListe.Free;
    mKundeNrListe.Free;
    mKundeNameListe.Free;
    mPaNrListe.Free;
    mPBDatumListe.Free;
    mAnalyseNrListe.Free;
    mAnalyseNameListe.Free;
    mLoeschListe.Free;
    LadisDB.mtPruef.EnableControls;
  end;
end;

procedure TProbeManager.CheckLadisProben;
const
  cLaufend = 0;
  cArchiv = 1;
var
  mPI: string;
  mMonate,
  mMonatJahr: Integer;
  mStrDatum: string;
  mDatum,
  mKontrollDatum: TDateTime;
begin
  mMonate := GetProbenCheckMonateAusIni();
  fFehlerInfo.Clear;
  fICheckProtokoll := TProtokoll.Create( cRepairProtokolle // Ordner
                                        ,'Proben-Check' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                        ,150000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' --- Start-Proben-Check' // HeaderSuffix,
                                        ,' --- End-Proben-Check' // FooterSuffix
                                        ,TEmail.TEmailTyp.ProbenCheck
                                        ,'Fehler bei Proben-Check');
  fICheckProtokoll.ShowSMTP_Error := false;
  fICheckProtokoll.ProtokollStart;
  // Laufende prüfen
  CheckLadisProbenPrim(procedure(aSatzNr: integer; var aLadisProbe: ProbenType)
                       begin
                         LoadProbe(aSatzNr, aLadisProbe);
                         if(aLadisProbe.PIDat <= 0)
                         then fFehlerInfo.Add(Format('Konnte Probe mit Satz-Nr. %d nicht aus Laufende laden!',[aSatzNr]));
                       end,
                       fFileSize(fProben));
  // Ab hier Archive prüfen
  mDatum := System.DateUtils.IncWeek(now, -mMonate * 4);
  mPI := TProbe.StaticDateToPI(mDatum, 1);
  mMonatJahr := TProbe.StaticGetMonatJahr(mPI);

  repeat
    OpenArchiv(mMonatJahr);
    CheckLadisProbenPrim(procedure(aSatzNr: integer; var aLadisProbe: ProbenType)
                         begin
                           LoadArProbe(aSatzNr, aLadisProbe);

                           if(aLadisProbe.PIDat <= 0)
                           then fFehlerInfo.Add(Format('Konnte Probe mit Satz-Nr. %d nicht aus Archiv "%s" laden!',[aSatzNr,ExtractFileName(ArProbenVz.FileName)]));
                         end,
                         fFileSize(fArProben)
                         );
    Inc(mMonatJahr);
    mStrDatum := TConvertDatum.StaticIntDateToDateTimeStr(DatumGetMJ(1,mMonatJahr));
    StrReplace(mStrDatum,'-','.',[rfReplaceAll]);

    if not TryStrToDateTime(mStrDatum,mKontrollDatum)
    then break;
  until (CompareDateTime(mKontrollDatum,now) = GreaterThanValue);

  if fFehlerInfo.Count > 0
  then fICheckProtokoll.AddFehlerEintraege(fFehlerInfo);

  fICheckProtokoll.ProtokollEnde;
end;

procedure TProbeManager.CheckLadisProbenPrim(aLoadProbeFn: TLoadProbeFn; aFileSize: Integer);
var
  mProbe: TProbe;
  mProbensatz: ProbenType;
  mSatzNr: Integer;
begin
  mProbe := TProbe.Create();
  try
    for mSatzNr := 1 to aFileSize-1
    do begin
      FillChar(mProbensatz,SizeOf(mProbensatz),0);
      // Die zu prüfende Probe laden
      aLoadProbeFn(mSatzNr, mProbenSatz);

      if (mProbensatz.PIDat <= 0)
      // Probe konnte nicht geladen werden
      then continue;

      mProbe.LadisProbe := mProbensatz;
      CheckProbenAnalysenIn_Probe_pruefauftrag(mProbe);
    end;//for
  finally
    mProbe.Free;
  end;
end;

/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
procedure TProbeManager.CheckPA_Gedruckt;
var
  // Zur Aufnahme aller PA
  mVersandPA_Liste: TStringListEx;
  // Zur Aufnamhme aller PI.
  // Wird an mVersandPA_Liste gehängt.
  mVersandPI_Liste: TStringList;
  mVersandPI_Line: TStringList;
  mRecipients: TStringList;
  mEmailText: TStringList;
  mPA_Liste: TStringList;
  mVonPI: string;
  mInifile: TIniFile;
  I,j: Integer;
  mProbe: TProbe;
  mIndexPA: Integer;
begin
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    mVonPI:= mInifile.ReadString('PruefauftragGedrucktAmIsNull','VonPI','2508010000');
  finally
    mInifile.Free;
  end;

  mProbe:= TProbe.Create;
  mVersandPA_Liste := TStringListEx.Create();
  mVersandPI_Liste := TStringList.Create();
  // Speicherfreigabe erfolgt bei mVersandPA_Liste.Free
  mVersandPI_Line := TStringList.Create();
  mPA_Liste := TStringList.Create();
  mRecipients:= TStringList.Create;
  mEmailText:= TStringList.Create;
  try
    mVersandPI_Liste.Delimiter := ';';
    mPA_Liste.Sorted := true;
    mPA_Liste.Duplicates := TDuplicates.dupIgnore;

    if ProbeData.LadePA_NichtGedruckt(mVonPI)
    then begin
      // Alle PA in Liste merken
      ProbeData.qrPAnichtGedruckt.First;
      while not ProbeData.qrPAnichtGedruckt.Eof
      do begin
        mPA_Liste.Add(ProbeData.qrPAnichtGedruckt.FieldByName('PA').AsString);
        ProbeData.qrPAnichtGedruckt.Next;
      end;//while

      for I := 0 to mPA_Liste.Count - 1
      do begin
        // Query-Daten auf aktuellen PA filtern
        ProbeData.qrPAnichtGedruckt.Filtered := false;
        ProbeData.qrPAnichtGedruckt.Filter := 'PA = ' + mPA_Liste[i];
        ProbeData.qrPAnichtGedruckt.Filtered := true;

        ProbeData.qrPAnichtGedruckt.First;
        while not ProbeData.qrPAnichtGedruckt.Eof
        do begin
          try
            // Probe laden und sperren
            if not (mProbe.LoadProbe(ProbeData.qrPAnichtGedruckt.FieldByName('PI').AsString,
                                     false) // Prüfdaten nicht laden
            and mProbe.LockRecord())
            // Probe konnte nicht geladen oder nicht gesperrt werden
            // Wenn sie nicht gesperrt werden konnte, ist sie momentan in Bearbeitung.
            then Continue;

            // Gibt es den PA schon in der Liste?
            mIndexPA := mVersandPA_Liste.IndexOf(mPA_Liste[i]);
            if (mIndexPA < 0)
            // Es gibt den PA noch nicht in der Liste
            // Füge ihn und ein TStringlist-Object für die PI hinzu
            then mIndexPA := mVersandPA_Liste.AddObject(mPA_Liste[i], TStringList.Create);

            // Hole das TStringlist-Object für die PI
            mVersandPI_Line := TStringList(mVersandPA_Liste.Objects[mIndexPA]);
            // Füge die PI hinzu
            if mVersandPI_Line.Count = 0
            then mVersandPI_Line.Add(ProbeData.qrPAnichtGedruckt.FieldByName('PI').AsString)
            else mVersandPI_Line[0] := mVersandPI_Line[0] + ';' + ProbeData.qrPAnichtGedruckt.FieldByName('PI').AsString;
          finally
            if mProbe.Locked
            then mProbe.UnLockRecord;

            ProbeData.qrPAnichtGedruckt.Next;
          end;
        end;//while
      end;//for

      // Gibt es Daten zum Versenden?
      if (mVersandPA_Liste.Count > 0)
      then begin
        mEmailText.Add('Folgende Prüfaufträge sind noch nicht gedruckt!');

        for I := 0 to mVersandPA_Liste.Count - 1
        do begin
          mEmailText.Add('<br>');
          mEmailText.Add('PA: ' + mVersandPA_Liste[i]+ ' zu finden in ');

          mVersandPI_Line := TStringList(mVersandPA_Liste.Objects[i]);
          mVersandPI_Liste.DelimitedText := mVersandPI_Line[0];
          // Alle PIs in den Mail-Text eintragen
          for j := 0 to mVersandPI_Liste.Count - 1
          do mEmailText.Add(' --- PI' + mVersandPI_Liste[j]);
        end;//for

        TEmail.StaticSendeEmailSMTP(mEmailText.Text,//aMessage
                                    'PA nicht gedruckt', //aSubject
                                    TEmail.TEmailTyp.CheckPA_Gedruckt);
      end;//if
    end;//if
  finally
    mProbe.Free;
    mPA_Liste.Free;
    mVersandPA_Liste.Free;
    mVersandPI_Liste.Free;
    mEmailText.Free;
    mRecipients.Free;
  end;
end;

procedure TProbeManager.CheckPI(const aVonPI: string; aLoadFailFn: TCheckPiFn);
var
  mPI_Liste: TStringList;
  I: Integer;
  mProbe: TProbe;
  mLoadFailListe: TStringlist;
begin
  mProbe:= TProbe.Create;
  mPI_Liste := TStringList.Create();
  mLoadFailListe := TStringList.Create();
  try
    mPI_Liste.Sorted := true;
    mPI_Liste.Duplicates := TDuplicates.dupIgnore;

    CheckData.Lade_PI_PerformanceInfo_V(aVonPI);
    while not CheckData.qrPI_PerformanceInfo_V.Eof
    do begin
      mPI_Liste.Add(CheckData.qrPI_PerformanceInfo_V.FieldByName('PI').AsString);
      CheckData.qrPI_PerformanceInfo_V.Next;
    end;//while

    CheckData.Lade_PI_ProbenAnalyse_V(aVonPI);
    while not CheckData.qrPI_ProbenAnalyse_V.Eof
    do begin
      mPI_Liste.Add(CheckData.qrPI_ProbenAnalyse_V.FieldByName('PI').AsString);
      CheckData.qrPI_ProbenAnalyse_V.Next;
    end;//while

    CheckData.Lade_PI_Probe_pruefauftrag(aVonPI);
    while not CheckData.qrPI_Probe_pruefauftrag.Eof
    do begin
      mPI_Liste.Add(CheckData.qrPI_Probe_pruefauftrag.FieldByName('PiNr').AsString);
      CheckData.qrPI_Probe_pruefauftrag.Next;
    end;//while

    CheckData.Lade_PI_SafePA_MasterDetail_V(aVonPI);
    while not CheckData.qrPI_SafePA_MasterDetail_V.Eof
    do begin
      mPI_Liste.Add(CheckData.qrPI_SafePA_MasterDetail_V.FieldByName('PiNr').AsString);
      CheckData.qrPI_SafePA_MasterDetail_V.Next;
    end;//while

//    for I := 0 to mPI_Liste.Count - 1
//    do begin
//      if not mProbe.LoadProbe(mPI_Liste[i],
//                              false // ohne Prüfsätze laden
//                              )
//      then mLoadFailListe.Add(mPI_Liste[i]);
//    end;//for

    if (mPI_Liste.Count > 0)
    then aLoadFailFn(mPI_Liste);
  finally
    mLoadFailListe.Free;
    mPI_Liste.Free;
    mProbe.Free;
  end;
end;

function TProbeManager.CheckProbe(aLadisProbe: ProbenType; aPruefauftragGedruckt: Boolean; aMsgWin: THandle; aPI_CheckArray: array of TPI_Check; aInfoNurbeiFehler: Boolean): Boolean;
var
  mFaktuTyp: TFaktuTyp;
  i,j: integer;
  mInfo,mPA_Liste: TStringList;
  mKundeNr, mPA: integer;
  mAnsatz: AnalyseType;
  mPruef: TPruefsatz;
  mPruefKey: string;
  mOk: Boolean;
  mFehlerGefunden: Boolean;
  s: string;
  //-------------
  function BlackHTML(aText: string):string;
  begin
    result := '<span style="color:black">'+aText+'</span>';
  end;
  function StrongRedHTML(aText: string):string;
  begin
    result := '<strong style="color:red">'+aText+'</strong>';
  end;
  function GreenHTML(aText: string):string;
  begin
    result := '<span style="color:green">'+aText+'</span>';
  end;
  //-------------
begin
  result := true;
  mFehlerGefunden := false;
  s := '';
  mPruef:= TPruefsatz.CreateSimple;
  mPA_Liste:= TStringList.Create;
  mPA_Liste.Duplicates := dupIgnore;
  mPA_Liste.Sorted := true;
  mFaktuTyp := TFaktuTyp.Create();
  try
    for I := 1 to Length(aLadisProbe.PruefAuftrag)
    do begin
      // Jede PA-Nr der Probe einmal in mPA_Liste eintragen
      if(aLadisProbe.PruefAuftrag[i].Art > 0)
      and(aLadisProbe.PruefAuftrag[i].PaNr > 0)
      then mPA_Liste.Add(IntToStr(aLadisProbe.PruefAuftrag[i].PaNr));
    end;//for

    mOk:= true;
    s := s + Format('<strong>PI%s</strong><br><br>',[GetPiKey(aLadisProbe.PIDat,aLadisProbe.PILfd)]);

    if FindCheck(TPI_Check.chkPAgegenKundeNr, aPI_CheckArray)
    then begin
      s := s + BlackHTML('Kunden-Nummern in PA-Daten und Proben-Prüftrags-Daten vergleichen.');
      // Prüfen, ob bei allen in mPA_Liste PA die Kundennummern mit denen in den Proben-Pruef-Auftraegen übereinstimmen.
      for j := 0 to mPA_Liste.Count - 1
      do begin
        mPA := StrToInt(mPA_Liste[j]);

        if not mFaktuTyp.LadeFaktuSatzPA(mPA)
        then Continue;

        // Faktursatz ist geladen.
        // Jetzt prüfen, ob alle Proben-Pruef-Auftraege mit der gleichen PA-Nr. wie im Faktusatz auch die gleiche Kundenummer haben.
        for I := 1 to Length(aLadisProbe.PruefAuftrag)
        do begin
          // Pruefen, ob Analysen-Nr < 0 oder PaNr <> der des Faktusatzes ist.
          if(aLadisProbe.PruefAuftrag[i].Art < 0)
          or (aLadisProbe.PruefAuftrag[i].PaNr <> mFaktuTyp.LadisLafaktuSatz.PaNr)
          then Continue;

          GetAnalyseart(aLadisProbe.PruefAuftrag[i].Art, mAnsatz);
          // Kunden-Nr aus PruefAuftrag[i] ermitteln
          mKundeNr := GetKuNrFuerAuftrag(i,aLadisProbe);
          // Jetzt die Kunden-Nummern vergleichen
          if(mKundeNr <> mFaktuTyp.LadisLafaktuSatz.KuNr)
          then begin
            mOk:= false;
            s := s + '<br>';
            s := s + StrongRedHTML(Format('PA-Fehler in Zeile %d: %s --- Die PA-Nr: %d ist Kunde-Nr. %d zugeordnet!',
                                       [i,//Zeile
                                        Strip(mAnsatz.Oberbegriff),
                                        aLadisProbe.PruefAuftrag[i].PaNr,
                                        mFaktuTyp.LadisLafaktuSatz.KuNr]));
          end;//if
        end;//for
      end;//for

      if mOk
      then s := s + '<br>' + GreenHTML('Keine Fehler gefunden beim Vergleich von Kunden-Nummern in PA-Daten und Proben-Prüftrags-Daten.');

      mFehlerGefunden := not mOk;
    end;//if

    if FindCheck(TPI_Check.chkPruefauftragGedruckt, aPI_CheckArray)
    then begin
      s := s + '<br><br>';
      mOk := aPruefauftragGedruckt;
      s := s +  BlackHTML('Kontrolle, ob Prüfauftrag gedruckt ist.');
      if not aPruefauftragGedruckt
      then begin
        for I := 1 to Length(aLadisProbe.PruefAuftrag)
        do begin
          if(aLadisProbe.PruefAuftrag[i].Art > 0)
          and(aLadisProbe.PruefAuftrag[i].PaNr = 0)
          then begin
            mOk := false;
            break;
          end;//if
        end;//for
      end;//if

      s := s + '<br>';
      if mOk
      then s := s + GreenHTML('Prüfauftrag ist gedruckt.')
      else s := s + StrongRedHTML('Prüfauftrag ist noch nicht gedruckt!');

      mFehlerGefunden := mFehlerGefunden or not mOk;
    end;//if

    if FindCheck(TPI_Check.chkPruefgegenProbePruefauftrag, aPI_CheckArray)
    then begin
      s := s + '<br><br>';
      mOk := true;
      s := s + BlackHTML('Kontrolliere Prüf-Datensätze gegen ProbePruefauftrag-Datensätze.');

      for I := 1 to Length(aLadisProbe.PruefAuftrag)
      do begin
        if(aLadisProbe.PruefAuftrag[i].Art > 0)
        then begin
          mPruefKey := GetPruefKey(aLadisProbe.PIDat,
                                   aLadisProbe.PILfd,
                                   i);

          if not mPruef.LoadPruefsatz(mPruefKey)
          then begin
            mOk := false;
            s := s + '<br>';
            s := s + StrongRedHTML(Format('Prüf-Satz-Fehler in Zeile %d -> Konnte Prüf-Satz nicht finden!',[i]));
            continue;
          end;//if

          // Kontrolliere Analyse in Pruef und ProbePruefauftrag
          if (mPruef.LadisPruefsatz.Analyseart <> aLadisProbe.PruefAuftrag[i].Art)
          then begin
            mOk := false;
            s := s + '<br>';
            s := s + StrongRedHTML(Format('Fehler in Zeile %d -> Prüf-Analysen-Nr. ist %d - ProbePruefauftrag ist %d!',[i,mPruef.LadisPruefsatz.Analyseart,aLadisProbe.PruefAuftrag[i].Art]));
          end;//if

          // Kontrolliere PB-Nummer in Pruef und ProbePruefauftrag
          if (   TPruefSatz.StaticGetPB(mPruef.LadisPruefsatz.PbDat,
                                        mPruef.LadisPruefsatz.PbLfd)
              <> TPruefSatz.StaticGetPB(aLadisProbe.PruefAuftrag[i].PbDat,
                                        aLadisProbe.PruefAuftrag[i].PbLfd))
          then begin
            mOk := false;
            s := s + '<br>';
            s := s + StrongRedHTML(Format('Fehler in Zeile %d -> Prüf-PB-Nr. ist %s - ProbePruefauftrag ist %s!',
                                         [i,
                                          TPruefSatz.StaticGetPB(mPruef.LadisPruefsatz.PbDat,
                                                                 mPruef.LadisPruefsatz.PbLfd),
                                          TPruefSatz.StaticGetPB(aLadisProbe.PruefAuftrag[i].PbDat,
                                                                 aLadisProbe.PruefAuftrag[i].PbLfd)
                                         ]));
          end;//if

          // Kontrolliere Status in Pruef und ProbePruefauftrag
          if (mPruef.LadisPruefsatz.Status <> aLadisProbe.PruefAuftrag[i].Status)
          then begin
            mOk := false;
            s := s + '<br>';
            s := s + StrongRedHTML(Format('Fehler in Zeile %d -> Prüf-Status ist %d - ProbePruefauftrag ist %d!',[i,mPruef.LadisPruefsatz.Status,aLadisProbe.PruefAuftrag[i].Status]));
          end;//if

          // Kontrolliere Ergebnis in Pruef und ProbePruefauftrag
          if (mPruef.LadisPruefsatz.GesamtErgebnis <> aLadisProbe.PruefAuftrag[i].PruefErgebnis)
          then begin
            mOk := false;
            s := s + '<br>';
            s := s + StrongRedHTML(Format('Feher in Zeile %d -> Prüf-Errgebnis ist %d - ProbePruefauftrag ist %d!',[i,mPruef.LadisPruefsatz.GesamtErgebnis,aLadisProbe.PruefAuftrag[i].PruefErgebnis]));
          end;//if
        end;//if
      end;//for

      if mOk
      then s := s + '<br>' + GreenHTML('Keine Fehler bei der Kontrolle Prüf-Datensätze gegen ProbePruefauftrag-Datensätze gefunden.');
    end;//if

    s := '<HTML <head> <style> body { font-family: Arial, sans-serif; font-size:14px } </style> </head><BODY>'+s+'</BODY></HTML>';

    if not aInfoNurbeiFehler
    or mFehlerGefunden
    then PostMessage(aMsgWin,
                     cCheckProbe,
                     Integer(PChar(s)),
                     0);
  finally
    mFaktuTyp.Free;
    mPA_Liste.Free;
    mPruef.Free;
  end;

  result := not mFehlerGefunden;
end;

procedure TProbeManager.CheckProbeEx;
begin
  fFehlerInfo.Clear;
  fICheckProtokoll := TProtokoll.Create( cRepairProtokolle // Ordner
                                        ,'ProbeEx-Check' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                        ,150000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' --- Start-ProbeEx-Check' // HeaderSuffix,
                                        ,' --- End-ProbeEx-Check' // FooterSuffix
                                        ,TEmail.TEmailTyp.ProbenCheck
                                        ,'Fehler bei ProbeEx-Check');
  fICheckProtokoll.ShowSMTP_Error := false;
  fICheckProtokoll.ProtokollStart;
  Add_ProbePruefauftrag_Exc_ProbeEx(StaticGetAbDatumProbExCheck);

  if fFehlerInfo.Count > 0
  then fICheckProtokoll.AddFehlerEintraege(fFehlerInfo);

  fICheckProtokoll.ProtokollEnde;
end;

/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
procedure TProbeManager.CheckProbenAnalysenIn_Probe_pruefauftrag(aProbe: TProbe);
var
  i: integer;
begin
  ProbeData.LadeProbenPruefauftragPI(aProbe.GetPI);

  for I := 1 to Length(aProbe.LadisProbe.PruefAuftrag)
  do begin
    if (aProbe.LadisProbe.PruefAuftrag[i].Art <= 0)
    then Continue;

    if not ProbeData.qrProbePruefauftrag.Locate('PINr;P_Ulfd',VarArrayOf([aProbe.GetPI,i]),[])
    then begin
      ProbeData.SpeicherProbePruefauftrag(aProbe.LadisProbe);
      fICheckProtokoll.AddProtokollEintrag(Format('PI%s - Ulfd %d - Analyse-Nr: %d in DB-Tabelle "probe_pruefauftrag" angelegt.',[aProbe.GetPI,i,aProbe.LadisProbe.PruefAuftrag[i].Art]));
    end
    else fICheckProtokoll.AddProtokollEintrag(Format('PI%s - Ulfd %d - Analyse-Nr: %d ist schon in DB-Tabelle "probe_pruefauftrag".',[aProbe.GetPI,i,ProbeData.qrProbePruefauftrag.FieldByName('Art').AsInteger]));
  end;//for
end;

procedure TProbeManager.CheckSafeDetailPA;
var
  mVonPI: string;
  mCmpPA: integer;
  mProbe: TProbe;
  mDummyReceiver: TMessageReceiver;
  mInifile: TInifile;
begin
  fICheckProtokoll := TProtokoll.Create( cRepairProtokolle // Ordner
                                        ,'Check-Safe-Detail-PA' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind werden gelöscht
                                        ,500000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' ---Start---Check-Safe-Detail-PA' // HeaderSuffix,
                                        ,' ---End---Check-Safe-Detail-PA' // FooterSuffix
                                        ,TEmail.TEmailTyp.PA_Check
                                        ,'Fehler bei Check-Safe-Detail-PA');
  mDummyReceiver:= TMessageReceiver.CreateMessageReceiver(CheckSafePA_ReceiverPrc);
  mProbe:= TProbe.Create;
  try
    fICheckProtokoll.ShowSMTP_Error := false;
    mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
    try
      mVonPI := mInifile.ReadString('SafePA','VonPI','2501010001');
    finally
      mInifile.Free;
    end;

    mCmpPA := -1;
    try
      // Fehlende Daten eintragen
      if ProbeData.LadeFehlendeSafeDetailPA(mVonPI)
      then begin
        fICheckProtokoll.ProtokollStart;
        while not ProbeData.qrFehlendeInSafePAPIAnalyse.Eof
        do begin
          try
            fICheckProtokoll.AddProtokollEintrag(Format('PA %d mit PI%s Ulfd %d Analyse-Nr %d fehlt in "SafePAPIAnalyse"',
                                                      [ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger,
                                                       ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString,
                                                       ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('Ulfd').AsInteger,
                                                       ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('Art').AsInteger
                                                       ]));

            if (ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger > 0)
            then begin
              if not TProbe.StaticPIisValid(ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString)
              then begin
                fICheckProtokoll.AddFehlerEintrag(Format('Probe mit PI%s ist ungültig!',[ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString]));
                Continue;
              end;//if

              if not mProbe.LoadProbe(ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString)
              then begin
                fICheckProtokoll.AddFehlerEintrag(Format('Probe mit PI%s kann nicht Ladis gefunden!',[ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString]));
                Continue;
              end;//if

              if not mProbe.LockRecord(mDummyReceiver.MsgReceiver)
              then begin
                fICheckProtokoll.AddFehlerEintrag(Format('Probe mit PI%s kann nicht gesperrt werden! Wird später nochmal versucht!',[ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString]));
                Continue;
              end;//if

              if(mCmpPA <> ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger)
              then begin
                // Master-SafePA-Daten laden
                if not (ProbeData.LadePA_PaNr_isActive(ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger, cAktiv) or
                        ProbeData.LadePA_PaNr_isActive(ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger, cNichtAktiv))
                then begin
                  fICheckProtokoll.AddFehlerEintrag(Format('PA %d nicht in SafePA_V gefunden!',[ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger]));
                  Continue;
                end
                else mCmpPA := ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger;
              end;//if

              ProbeData.SpeicherPA_PI_Analyse(// Master-SafePA-ID
                                              ProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger,
                                              ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString,
                                              '', // mPA_Bemerkung,
                                              ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('ULfd').AsInteger,
                                              ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('Art').AsInteger);

              fICheckProtokoll.AddProtokollEintrag(Format('PA %d mit PI%s Ulfd %d Analyse-Nr %d in "SafePAPIAnalyse" angelegt!',
                                                        [ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PA').AsInteger,
                                                         ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('PI').AsString,
                                                         ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('Ulfd').AsInteger,
                                                         ProbeData.qrFehlendeInSafePAPIAnalyse.FieldByName('Art').AsInteger
                                                         ]));
            end;//if
          finally
            if mProbe.Locked
            then mProbe.UnLockRecord;

            ProbeData.qrFehlendeInSafePAPIAnalyse.Next;
          end;//try
        end;//while
      end;//if
    except
      on E:Exception
      do fICheckProtokoll.AddFehlerEintrag('TProbeManager.CheckSafeDetailPA -> '+ E.Message);
    end;
    fICheckProtokoll.ProtokollEnde;
  finally
    fICheckProtokoll := nil;
    mDummyReceiver.Free;
    mProbe.Free;
  end;
end;

procedure TProbeManager.CheckSafePA;
var
  mFehlendePA: TStringlist;
  mVonPI,mCmpPI: string;
  mMasterID,I: Integer;
  mCmpPA: integer;
  mProbe: TProbe;
  mDummyReceiver: TMessageReceiver;
  mInifile: TInifile;
begin
  fFehlerInfo.Clear;
  fICheckProtokoll := TProtokoll.Create( NormDirVZ + cRepairProtokolle // Ordner
                                        ,'Check-Safe-Master-PA' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                        ,500000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' ---Start---Check-Safe-Master-PA' // HeaderSuffix,
                                        ,' ---End---Check-Safe-Detail-PA' // FooterSuffix
                                        ,TEmail.TEmailTyp.ProbenCheck
                                        ,'Fehler bei Check-Safe-Master-PA');

  mDummyReceiver:= TMessageReceiver.CreateMessageReceiver(CheckSafePA_ReceiverPrc);
  mFehlendePA := TStringList.Create();
  mProbe:= TProbe.Create;
  // Lade Kontroll-Daten
  try
    fICheckProtokoll.ShowSMTP_Error := false;
    fICheckProtokoll.ProtokollStart;
    try
      mFehlendePA.Sorted := true;
      mFehlendePA.Duplicates := TDuplicates.dupIgnore;
      mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
      try
        mVonPI := mInifile.ReadString('SafePA','VonPI','2501010001');
      finally
        mInifile.Free;
      end;

      // Fehlende Daten in mFehlendePA eintragen
      if ProbeData.LadeFehlendeSafePA(mVonPI)
      then begin
        while not ProbeData.qrFehlendeInSafePA.Eof
        do begin
          if (ProbeData.qrFehlendeInSafePA.FieldByName('PaNr').AsInteger > 0)
          then mFehlendePA.Add(ProbeData.qrFehlendeInSafePA.FieldByName('PaNr').AsString);

          ProbeData.qrFehlendeInSafePA.Next;
        end;//while
      end;//if

      mCmpPI := '';
      mCmpPA := -1;
      // SafPA-Daten anlegen für jeden fehlenden PA.
      for I := 0 to mFehlendePA.Count - 1
      do begin
        // Proben-Analysen mit der PA-Nummer laden.
        if ProbeData.LadeProbenAnalysePA( StrToInt(mFehlendePA[i])
                                         ,[] // Keine PDF- oder Json-Daten laden
                                         ,[] // Keine Honeytrace-Daten laden
                                         )
        then begin
          ProbeData.qrProbenAnalyse.First;
          while not ProbeData.qrProbenAnalyse.Eof
          do begin
            try
              fICheckProtokoll.AddProtokollEintrag(Format('Prüfe PA %d',[ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger]));

              if ((mCmpPI = '')
              or  (mCmpPI <> ProbeData.qrProbenAnalyse.FieldByName('PI').AsString))
              then begin
                if not ProbeData.LadeProbePI(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString)
                // Die Daten aus der Tabelle "Proben" konnten nicht geladen werden.
                // Daher kann kein Kunde ermittelt werden.
                // Keine SafePA-Daten anlegen.
                then begin
                  fFehlerInfo.Add(Format('Probe mit PI%s nicht in DB-Tabelle "Proben" gefunden!',[ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                  //fICheckProtokoll.AddFehlerEintrag(Format('Probe mit PI%s nicht in DB-Tabelle "Proben" gefunden!',[ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                  Continue;
                end;//if

                if not ProbeData.LadeProbeExPI(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString)
                // Die Daten aus der Tabelle "ProbeEx" konnten nicht geladen werden.
                // Daher kann nicht ermittelt werden, ob der Pruefauftrag gedruckt wurde.
                // Keine SafePA-Daten anlegen.
                then begin
                  fFehlerInfo.Add(Format('Probe mit PI%s nicht in DB-Tabelle "ProbeEx" gefunden!',[ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                  //fICheckProtokoll.AddFehlerEintrag(Format('Probe mit PI%s nicht in DB-Tabelle "ProbeEx" gefunden!',[ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                  Continue;
                end;//if

                if ProbeData.qrProbeEx.FieldByName('PruefauftragGedrucktAm').IsNull
                // Pruefauftrag wurde noch nicht gedruckt
                // Keine SafePA-Daten anlegen.
                then begin
                  fFehlerInfo.Add(Format('PI%s -> Pruefauftrag wurde noch nicht gedruckt!',[ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                  //fICheckProtokoll.AddFehlerEintrag(Format('PI%s -> Pruefauftrag wurde noch nicht gedruckt!',[ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                  Continue;
                end;//if
              end;//if

              mCmpPI := Trim(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString);

              if not TProbe.StaticPIisValid(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString)
              then begin
                fFehlerInfo.Add(Format('Pruefauftrag mit DB-ID %d -> PI%s ist ungültig!',[ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                continue;
              end;//if

              if not mProbe.LoadProbe(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString, not cMitPruefsaetze)
              then begin
                fFehlerInfo.Add(Format('Pruefauftrag mit DB-ID %d und PI%s -> Probe nicht in Ladis gefunden!',[ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,ProbeData.qrProbenAnalyse.FieldByName('PI').AsString]));
                continue;
              end;//if

              if not mProbe.LockRecord(mDummyReceiver.MsgReceiver)
              then continue;

              if (mCmpPA <> ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger)
              then begin
                mCmpPA := ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger;
                mMasterID := fProbeData.SpeicherPA(ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
                                                   1, // PA_Version,
                                                   ProbeData.qrProbenAnalyse.FieldByName('KundeNr').AsInteger,
                                                   Now, // aCreatedOn
                                                   1, // aIsActive
                                                   0, // RechnungNr,
                                                   0, // aCreatedByID
                                                   '' // PA_Bemerkung
                                                   );
                fICheckProtokoll.AddProtokollEintrag(Format('Eintrag in DB-Tabelle "SafePA" für PA %d angelegt.',[ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger]));
              end;//if
              // Die PA-Master-Daten sind erstellt.
              // Jetzt die PA-Detail-Daten erstellen
              fProbeData.SpeicherPA_PI_Analyse(mMasterID,
                                               ProbeData.qrProbenAnalyse.FieldByName('PI').AsString,
                                               '', // mPA_Bemerkung,
                                               ProbeData.qrProbenAnalyse.FieldByName('ULfd').AsInteger,
                                               ProbeData.qrProbenAnalyse.FieldByName('Art').AsInteger);
              fICheckProtokoll.AddProtokollEintrag(Format('Eintrag in DB-Tabelle "SafePAPIAnalyse" für PA %d -- PI%s -- Ulfd %d -- Analyse-Nr. %d angelegt.',
                                                         [ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
                                                          ProbeData.qrProbenAnalyse.FieldByName('PI').AsString,
                                                          ProbeData.qrProbenAnalyse.FieldByName('ULfd').AsInteger,
                                                          ProbeData.qrProbenAnalyse.FieldByName('Art').AsInteger]));
            finally
              ProbeData.qrProbenAnalyse.Next;

              if mProbe.Locked
              then mProbe.UnLockRecord;
            end;
          end;//while
        end;//if
      end;//for

      if (fFehlerInfo.Count > 0)
      then fICheckProtokoll.AddFehlerEintraege(fFehlerInfo);
    except
      on E:Exception
      do fICheckProtokoll.AddFehlerEintrag('TProbeManager.CheckSafe-> '+ E.Message);
    end;
    fICheckProtokoll.ProtokollEnde;
  finally
    fICheckProtokoll := nil;
    mProbe.Free;
    mFehlendePA.Free;
  end;
end;

procedure TProbeManager.CheckSafePA_ReceiverPrc(var aMsg: TMessage);
begin
  // Nur Dummy - Nichts tun
end;

procedure TProbeManager.CopyPA_DB_ID(aQuellPA_ProbenanalysenListe, aZielPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
var
  mPaKundeUniqueListe: TStringlist;
  i, mPaNr, mKundeNr: integer;
  mProbenAnalysePA_Ptr : IProbenAnalysePA;
  mSuchListe: TProbenAnalysePA_Liste;
  j: Integer;
  mID: integer;
  mSuchIndex: Integer;
  //----
  procedure ExtractKundeNr(const aPaKundeNrStr: string ; var aPaNr, aKundeNr: integer);
  var
    mSplit: TStringlist;
  begin
    mSplit:= TStringlist.Create;
    try
      mSplit.Delimiter := ';';
      mSplit.DelimitedText := aPaKundeNrStr;
      aPaNr := StrToInt(mSplit[0]);
      aKundeNr := StrToInt(mSplit[1]);
    finally
      mSplit.Free;
    end;
  end;
  //----
begin
  for I := 0 to aQuellPA_ProbenanalysenListe.Count - 1
  do begin
//    mProbenAnalysePA_Ptr := TProbenAnalysePA(aQuellPA_ProbenanalysenListe,[i]);

  end;//for
//  mSuchListe:= TProbenAnalysePA_Liste.Create;
//  mPaKundeUniqueListe:= TStringlist.Create;
//  try
//    mPaKundeUniqueListe.Sorted := true;
//    mPaKundeUniqueListe.Duplicates := TDuplicates.dupIgnore;
//    // Alle Kunden und PA in die Stringliste mPaKundeUniqueListe kopieren.
//    // Doppelte Einträge werden nicht zugelassen.
//    for I := 0 to aQuellPA_ProbenanalysenListe.Count - 1
//    do mPaKundeUniqueListe.Add(Format('%d;%d',[aQuellPA_ProbenanalysenListe[i].PA,
//                                               aQuellPA_ProbenanalysenListe[i].KundeNr]));
//
//    aQuellPA_ProbenanalysenListe.Sort_PA_KundeNr;
//    aZielPA_ProbenanalysenListe.Sort_PA_KundeNr;
//    for I := 0 to mPaKundeUniqueListe.Count - 1
//    do begin
//      ExtractKundeNr(mPaKundeUniqueListe[i],mPaNr, mKundeNr);
//      mSuchListe.Clear;
//      if aQuellPA_ProbenanalysenListe.FindPK(mPaNr,
//                                             mKundeNr,
//                                             mSuchListe,
//                                             true // ist sortiert
//                                            )
//      then begin
//        mID := mSuchListe.First.ID;
//        mSuchListe.Clear;
//        if aZielPA_ProbenanalysenListe.FindPK(mPaNr,
//                                              mKundeNr,
//                                              mSuchListe,
//                                              true // ist sortiert
//                                             )
//        then begin
//          for j := 0 to mSuchListe.Count - 1
//          do begin
//            mSuchIndex := aZielPA_ProbenanalysenListe.IndexOf(mSuchListe[j]);
//
//            if(mSuchIndex > -1)
//            then aZielPA_ProbenanalysenListe[mSuchIndex].ID := mID;
//          end;//for
//        end;//if
//      end;//if
//    end;//for
//  finally
//    mSuchListe.Free;
//    mPaKundeUniqueListe.Free;
//  end;
end;

function TProbeManager.CreateFaktuCheckProtokoll: TProtokoll;
var
  s: string;
begin
  s := ExtractFilePath(ParamStr(0)) + cProtokollBasisVz + 'Faktu-PA-Check';
  ForceDirectories(s);

  result := TProtokoll.Create( s
                              ,'Faktu-PA-Check'
                              ,'.prot' // Prot-Datei-Extension
                              ,360 // Dateien, die älter als 30 Tage sind, werden gelöscht
                              , 100000 // MaxProtZeilen
                              ,uqfTag
                              ,' --- Start-Faktu-PA-Check' // HeaderSuffix,
                              ,' --- End-Faktu-PA-Check' // FooterSuffix
                              ,TEmail.TEmailTyp.FaktuPaCheck
                              ,'Fehler bei Faktu-PA-Check');
end;

procedure TProbeManager.DelProbe(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
var
  mProbensatz : ProbenType;
  mPrArr: PruefArraySatznrType;
  mPi64: Int64;
  i: integer;
  s: string;
begin
  mProbensatz := aProbe.LadisProbe;
  s := aProbe.GetPI;
  Clear(mPrArr, Sizeof(mPrArr));

  for i := 1 to MaxPruefAuftrag
  do begin
    if (mProbensatz.PruefAuftrag[i].Art > 0)
    then mPrArr[i] := PruefVz.ReadStr(GetPruefKey(mProbensatz.PiDat, mProbensatz.PiLfd, i));
  end; //for

  if (aProbe.MonatJahr > 0)
  then begin
    OpenArchiv(aProbe.MonatJahr);
    try
      DelArchiv(aProbe.SatzNr, mProbensatz, mPrArr);
    finally
      CloseArchiv();
    end;
  end
  else DelOffen(aProbe.SatzNr, mProbensatz, mPrArr);

  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then AddProtokoll( Format('Datei: "%s" -> Probe gelöscht - Null-PI - Satz-Nr: %d',[aProbe.Datei,aProbe.SatzNr])
                    ,true // Doppelten Eintrag zulassen
                    )
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then AddProtokoll( Format('Datei: "%s" -> Probe gelöscht - PI %s ist mehrfach vorhanden! Satz-Nr: %d',[aProbe.Datei,aProbe.GetPI,aProbe.SatzNr])
                    ,true // Doppelten Eintrag zulassen
                    );
end;

procedure TProbeManager.DelProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
const
  cNichtAktiv = 0;
var
  i: Integer;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
begin
  if(aPA_ProbenanalysenListe.Count <= 0)
  then exit;

  for I := 0 to aPA_ProbenanalysenListe.Count - 1
  do begin
    mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_ProbenanalysenListe[i]);
    fProbeData.LoescheSafePAPIAnalyse_PI_Ulfd(IntToStr(mProbenAnalysePA_Ptr.PI),
                                              mProbenAnalysePA_Ptr.ULfd)
  end;//for

 fProbeData.qrPA_MD.Close;
end;

procedure TProbeManager.DelPruefsatz(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
var
  mProbensatz : ProbenType;
  mPrArr: PruefArraySatznrType;
  mPi64: Int64;
  i: integer;
  s : string;
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then s := Format('Datei: "%s" -> Prüfsatz war ungültig und wurde gelöscht -> PI %s und Ulfd %d - Satz-Nr: %d',
                             [aPruefsatz.Datei,
                              aPruefsatz.GetPI,
                              aPruefsatz.LadisPruefsatz.Ulfd,
                              aPruefsatz.SatzNr
                             ])
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then s := Format('Datei: "%s" -> Prüfsatz gelöscht -> Datensatz mit PI %s und Ulfd %d war mehrfach vorhanden! - Satz-Nr: %d',
                             [aPruefsatz.Datei,
                              aPruefsatz.GetPI,
                              aPruefsatz.LadisPruefsatz.Ulfd,
                              aPruefsatz.SatzNr
                             ]);

  aPruefSatz.LoeschePruefsatz();
  AddProtokoll(s,
               true // Doppelten Eintrag zulassen
               );
end;

procedure TProbeManager.DoAbbruch(aObject: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then Abbruch := true;
end;

procedure TProbeManager.DoLadisProbenDuplikate(aAbDatum: TDateTime; aDoLadisProbenDuplikateFn: TLadisProbeDuplikateFn; aDoLadisProbenNullPiFn: TLadisProbeNullPiFn; aTraceAction, aNurInfo: Boolean);
var
  i: Integer;
  mSuchListe: TProbenListe;
  mPiListe: TStringlist;
  mPi64: Int64;
  mSuchListeMin: integer;
begin
  fProbenListe.NurLaufende := false;
  fProbenListe.MitInfo := false;
  fProbenListe.Clear;
  fProbenListe.FuelleAusLadis(aAbDatum, now);

  if(fProbenListe.Count < 2)
  then exit;

  if(aNurInfo)
  // Wenn der Modus "nur Info" ist, müssen Datensätze in der Suchliste sein.
  then mSuchListeMin := 0
  // Wenn der Modus nicht „nur Info“ ist, werden die Datensätze in der Suchliste miteinander auf Duplikate geprüft.
  // Daher muss mehr als ein Datensatz vorhanden sein.
  else mSuchListeMin := 1;

  mPiListe:= TStringlist.Create;
  mSuchListe := TProbenListe.Create();
  try
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    mPiListe.Sorted := true;

    fProbenListe.Sort(TProbenListe.TSortPi.Create);
    for I := 0 to fProbenListe.Count - 1
    do begin
      TryStrToInt64(fProbenListe[i].GetPI, mPI64);
      if(mPi64 <= 0)
      then begin
        if aTraceAction
        then aDoLadisProbenNullPiFn(fProbenListe[i], TLadisActionContext.lacNullPI)
        else aDoLadisProbenNullPiFn(fProbenListe[i], TLadisActionContext.lacOhne);

        Continue;
      end;//if

      mPiListe.Add(fProbenListe[i].GetPI);
    end;//for

    for I := 0 to mPiListe.Count - 1
    do begin
      mSuchListe.Clear;
      fProbenListe.FindPI(mPiListe[i], mSuchListe, true);

      if(mSuchListe.Count < 2)
      then continue;

      while(mSuchListe.Count > mSuchListeMin)
      do begin
        if aTraceAction
        then aDoLadisProbenDuplikateFn(mSuchListe[0], TLadisActionContext.lacDuplikat)
        else aDoLadisProbenDuplikateFn(mSuchListe[0], TLadisActionContext.lacOhne);

        fProbenListe.Remove(mSuchListe[0]);
        mSuchListe.Delete(0);
      end;//if
    end;//for
  finally
    mPiListe.Free;
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.DoLadisPruefsatzDuplikate(aAbDatum: TDateTime; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aDoLadisPruefsatzNullPiFn: TLadisPruefsatzNullPiFn; aTraceAction, aNurInfo: Boolean);
var
  i: Integer;
  mSuchListe: TPruefsatzListe;
  mTmpListePtr: TPruefsatzListe;
  mPruefsatzListe: TStringlist;
  mPruefsatzLaufendListe: TPruefsatzListe;
  mPruefsatzArchivListe: TPruefsatzListe;
  mPruefsatzZeile: TStringlist;
  mPi64: Int64;
  mSuchListeMin: integer;
  mFound: Boolean;
  mPruefSatzPtr: TPruefsatz;
  mPruefKey: AnsiString;
  mSatzNr: Integer;
begin
  fPruefsatzListe.NurLaufende := false;
  fPruefsatzListe.MitInfo := false;
  fPruefsatzListe.Clear;
  fPruefsatzListe.FuelleAusLadis(aAbDatum, now);

  if(fPruefsatzListe.Count < 2)
  then exit;

  if(aNurInfo)
  // Wenn der Modus "nur Info" ist, müssen Datensätze in der Suchliste sein.
  then mSuchListeMin := 0
  // Wenn der Modus nicht „nur Info“ ist, werden die Datensätze in der Suchliste miteinander auf Duplikate geprüft.
  // Daher muss mehr als ein Datensatz vorhanden sein.
  else mSuchListeMin := 1;

  mPruefsatzListe:= TStringlist.Create;
  mPruefsatzZeile:= TStringlist.Create;
  mPruefsatzLaufendListe:= TPruefsatzListe.Create;
  mPruefsatzArchivListe:= TPruefsatzListe.Create;
  mSuchListe := TPruefsatzListe.Create();
  try
    mPruefsatzListe.Duplicates := TDuplicates.dupIgnore;
    mPruefsatzListe.Sorted := true;
    mPruefsatzZeile.Delimiter := ';';

    // Ungültige löschen
    for I := 0 to fPruefsatzListe.Count - 1
    do begin
      TryStrToInt64(fPruefsatzListe[i].GetPI, mPI64);
      if((mPi64 <= 0)
      or (fPruefsatzListe[i].LadisPruefsatz.ULfd <= 0))
      then begin
        if aTraceAction
        then aDoLadisPruefsatzNullPiFn(fPruefsatzListe[i], TLadisActionContext.lacNullPI)
        else aDoLadisPruefsatzNullPiFn(fPruefsatzListe[i], TLadisActionContext.lacOhne);

        Continue;
      end;//if

      mPruefsatzListe.Add(fPruefsatzListe[i].GetPI+';'+IntToStr(fPruefsatzListe[i].LadisPruefsatz.ULfd));
    end;//for

    fPruefsatzListe.Sort(TPruefsatzListe.TSortUlfd.Create);
    while (mPruefsatzListe.Count > 0)
    do begin
      try
        mSuchListe.Clear;
        mPruefsatzZeile.DelimitedText := mPruefsatzListe[0];
        fPruefsatzListe.FindPI_Ulfd(mPruefsatzZeile[0], // PI
                                    StrToInt(mPruefsatzZeile[1]), // Ulfd
                                    mSuchListe,
                                    true // ist sortiert
                                    );

        if(mSuchListe.Count < 2)
        then continue;

        mPruefsatzLaufendListe.Clear;
        mSuchListe.ExtractLaufend(mPruefsatzLaufendListe);

        mPruefsatzArchivListe.Clear;
        mSuchListe.ExtractArchiv(mPruefsatzArchivListe);

        if((mPruefsatzArchivListe.Count > 0)
        and(mPruefsatzLaufendListe.count > 0))
        then begin
          // Alle aus der Archiv-Liste
          DoLadisPruefsatzDuplikatePrim(mPruefsatzArchivListe,
                                        aDoLadisPruefsatzDuplikateFn,
                                        aTraceAction,
                                        0 // mSuchListeMin
                                        );
          // Alle bis mSuchListeMin aus der Laufend-Liste
          DoLadisPruefsatzDuplikatePrim(mPruefsatzLaufendListe,
                                        aDoLadisPruefsatzDuplikateFn,
                                        aTraceAction,
                                        mSuchListeMin
                                        );
        end
        else if((mPruefsatzArchivListe.Count > 0)
        and     (mPruefsatzLaufendListe.Count <= 0))
        then begin
          // Alle bis mSuchListeMin aus der Archiv-Liste
          DoLadisPruefsatzDuplikatePrim(mPruefsatzArchivListe,
                                        aDoLadisPruefsatzDuplikateFn,
                                        aTraceAction,
                                        mSuchListeMin
                                        );

        end
        // Alle bis mSuchListeMin aus der Laufend-Liste
        else DoLadisPruefsatzDuplikatePrim( mPruefsatzLaufendListe,
                                            aDoLadisPruefsatzDuplikateFn,
                                            aTraceAction,
                                            mSuchListeMin
                                            );
      finally
        mPruefsatzListe.Delete(0);
      end;

      if(mPruefsatzLaufendListe.Count > 0)
      then mTmpListePtr := mPruefsatzLaufendListe
      else mTmpListePtr := mPruefsatzArchivListe;

      for I := 0 to mTmpListePtr.Count - 1
      do begin
        mPruefSatzPtr := mTmpListePtr[i];
        mPruefKey := mPruefSatzPtr.PruefKey;
        mSatzNr := mPruefSatzPtr.SatzNr;

        if mPruefSatzPtr.Laufend
        then begin
          PruefVz.FirstStr(mPruefKey,
                           mSatzNr,
                           mFound);
          if not mFound
          then PruefVz.InsertStr(mPruefKey,
                                 mSatzNr);
        end else
        begin
          OpenArchiv(mPruefSatzPtr.MonatJahr);
          try
            ArPruefVz.FirstStr(mPruefKey,
                               mSatzNr,
                               mFound);
            if not mFound
            then ArPruefVz.InsertStr(mPruefKey,
                                      mSatzNr);
          finally
            CloseArchiv;
          end;
        end;//if
      end;//for
    end;//while

  finally
    mPruefsatzLaufendListe.Free;
    mPruefsatzArchivListe.Free;
    mPruefsatzZeile.Free;
    mPruefsatzListe.Free;
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.DoLadisPruefsatzDuplikatePrim(aPruefsatzListe: TPruefsatzListe; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aTraceAction: Boolean; aSuchListeMin: Integer);
begin
  while (aPruefsatzListe.Count > aSuchListeMin)
  do begin
    if aTraceAction
    then aDoLadisPruefsatzDuplikateFn(aPruefsatzListe[0], TLadisActionContext.lacDuplikat)
    else aDoLadisPruefsatzDuplikateFn(aPruefsatzListe[0], TLadisActionContext.lacOhne);

    aPruefsatzListe.Delete(0);
  end;//while
end;

procedure TProbeManager.DoPA_Nachtragen;
var
  mPA_NachtragenForm: TPA_NachtragenForm;
begin
  mPA_NachtragenForm := TPA_NachtragenForm.Create(Application);
  mPA_NachtragenForm.ProbeManager := self;
  mPA_NachtragenForm.ShowModal;
end;

procedure TProbeManager.DoProbenAnalyseAbschluss(const aPI: string; aUlfd: Integer; aStatus: TPruefStatus; aAbschlussDatum: TDateTime);
var
  mPI64: Int64;
begin
  if not TryStrToInt64(aPI,mPI64)
  then raise ELadisException.CreateFmt('DoProbenAnalyseAbschluss -> %s ist keine gültige Integer-Zahl!',[aPI]);

  ProbeData.U_ProbenAnalyseAbschluss(mPI64,
                                     aUlfd,
                                     aAbschlussDatum,
                                     Integer(aStatus));
end;

/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
procedure TProbeManager.DoProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer; const aPruefAuftragDruckPI: string; aMessageWin: THandle);
var
  mMasterID, mDetailID, I: Integer;
  mCmpPI: int64;
  mDruckPI: int64;
  mProbenAnalysePA: TProbenAnalysePA;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  mPaNr,mKundeNr : integer;
  mPA_Bemerkung,mPiNr: string;
  mPA_FindList: TProbenAnalysenListe;
  mExtraPA_List: TProbenAnalysenListe;
  mPA_Kunde_Liste: TStringList;
  mSchonErledigtListe: TStringList;
  mPA_Version: integer;
  j,k: Integer;
  mAnSatz: AnalyseType;
  mLadisPruefSatz: PruefType;
  //----
  procedure ExtractKundeNrUndPA(const aPaKundeNrStr: string ; var aPaNr, aKundeNr: integer);
  var
    mSplit: TStringlist;
  begin
    mSplit:= TStringlist.Create;
    try
      mSplit.Delimiter := ';';
      mSplit.DelimitedText := aPaKundeNrStr;
      aPaNr := StrToInt(mSplit[0]);
      aKundeNr := StrToInt(mSplit[1]);
    finally
      mSplit.Free;
    end;
  end;
  //----
begin
  if(aPA_ProbenanalysenListe.Count <= 0)
  then begin
    PostMessage(MsgWin,cPA_ProbenAnalysen,0,0);
    exit;
  end;

  TryStrToInt64(aPruefAuftragDruckPI, mDruckPI);
  mCmpPI := -1;
  mSchonErledigtListe:= TStringList.Create;
  mPA_Kunde_Liste:= TStringList.Create;
  mPA_FindList := TProbenAnalysenListe.Create();
  mExtraPA_List := TProbenAnalysenListe.Create();

//  if(AnalysenListe.Count <= 0)
//  then AnalysenListe.FuelleAusLadis();
//
//  AnalysenListe.SortByAnalyseNr();
  try
    // PA-und Kunden-Nummern nur einmal in die Liste aufnehmen.
    mPA_Kunde_Liste.Sorted := true;
    mPA_Kunde_Liste.Duplicates := TDuplicates.dupIgnore;
    aPA_ProbenanalysenListe.Sort_PI_PA_Kunde;
    // In der folgenden Schleife wird geprüft, ob die PA- oder die Kunden-Nummer geändert wurden.
    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do begin
      mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_ProbenanalysenListe[i]);
      // Sind die PA- oder die Kunden-Nummer geändert worden?
      if((mProbenAnalysePA_Ptr.AltPA <> mProbenAnalysePA_Ptr.PA)
      or(mProbenAnalysePA_Ptr.AltKundeNr <> mProbenAnalysePA_Ptr.KundeNr))
      then begin
        // Die PA- oder Kunden-Nummer sind geändert worden
        // Jetzt prüfen, ob die PI, aus der der Druck gestartet wurde, die alte PA-Nummer und die KundenNr
        // noch in einem anderen Listenelement als gültige PA-Nummer vorhanden sind.
        if not aPA_ProbenanalysenListe.FindPI_PA_Kunde(mDruckPI,
                                                       mProbenAnalysePA_Ptr.AltPA,
                                                       mProbenAnalysePA_Ptr.AltKundeNr,
                                                       mPA_FindList,
                                                       true // sorted
                                                       )
        then begin
          // Es gibt den alten PA mit der Druck-PI und der KundenNr NICHT nochmal in der Liste.
          // Da ein PA auch in mehr als einer PI vorkommen kann, müssen Sie in der DB gesucht und in die Liste aufgenommen werden.
          // Prüfen, ob es den alten PA in einer anderen PI gibt.
          fProbeData.LadePA_MD_PA_Status(mProbenAnalysePA_Ptr.AltPA, cAktiv);
          fProbeData.qrPA_MD.First;
          while not fProbeData.qrPA_MD.Eof
          do begin
            // Ist die PI aus der DB ungleich der PI, aus der gedruckt wurde?
            if (fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt <> mDruckPI)
            // Gibt es die PI und Ulfd aus der DB noch nicht in der Liste?
            and (not aPA_ProbenanalysenListe.FindPI_Ulfd(fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt,
                                                         fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                                         mPA_FindList))
            // Gibt es die PI und Ulfd aus der DB noch nicht in mExtraPA_List?
            and (not mExtraPA_List.FindPI_Ulfd(fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt,
                                               fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                               mPA_FindList))
            then begin
              // Es gibt den alten PA noch in einer anderen PI
              mProbenAnalysePA:= TProbenAnalysePA.Create(mProbenAnalysePA_Ptr.AltPA,
                                                         fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt,
                                                         fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                                         fProbeData.qrPA_MD.FieldByName('Analyseart').AsInteger,
                                                         fProbeData.qrPA_MD.FieldByName('Kundennummer').AsInteger
                                                        );
              mProbenAnalysePA.PIPABemerkung := fProbeData.qrPA_MD.FieldByName('PIPABemerkung').AsString;
              mExtraPA_List.Add(mProbenAnalysePA);
              // Die alte PA-Nummer und die Kundennummer in die Liste aufnehmen.
              mPA_Kunde_Liste.Add(IntToStr(mProbenAnalysePA_Ptr.AltPA)+';'+Trim(fProbeData.qrPA_MD.FieldByName('Kundennummer').AsString));
            end;//if

            fProbeData.qrPA_MD.Next;
          end;//while
          fProbeData.qrPA_MD.Close;
          // Die alte PA-Nummer und die alte Kundennummer in die Liste aufnehmen.
          mPA_Kunde_Liste.Add(IntToStr(mProbenAnalysePA_Ptr.AltPA)+';'+IntToStr(mProbenAnalysePA_Ptr.AltKundeNr));
        end;
      end;
      mPA_Kunde_Liste.Add(IntToStr(mProbenAnalysePA_Ptr.PA)+';'+IntToStr(mProbenAnalysePA_Ptr.KundeNr));
    end;//for

    aPA_ProbenanalysenListe.AddRange(mExtraPA_List);

    // Jetzt alle Datensätze in der DB mit den PA-Nummern (auch die alten) deaktivieren.
    for I := 0 to mPA_Kunde_Liste.Count - 1
    do begin
      ExtractKundeNrUndPA(mPA_Kunde_Liste[i],
                          mPaNr,
                          mKundeNr // Nur Dummy - Wird in der aktuellen Schleife nicht gebraucht
                          );
      mSchonErledigtListe.Clear;
      // Lade alle aktiven Datensätze mit der PA-Nummer.
      fProbeData.LadePA_MD_PA_Status(mPaNr, cAktiv);
      fProbeData.qrPA_MD.First;

      while not fProbeData.qrPA_MD.Eof
      do begin
        // Ist der Datensatz schon erledigt?
        if (mSchonErledigtListe.IndexOf(fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsString) < 0)
        then begin
          mSchonErledigtListe.Add(fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsString);
         // Datensatz deaktivieren.
          fProbeData.SetPA_Active(cNichtAktiv,
                                  fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsInteger);
        end;//if

        fProbeData.qrPA_MD.Next;
      end;//while
    end;//for

    aPA_ProbenanalysenListe.Sort_PA_KundeNr;
    // Liste mit den PA- und Kunden-Nummern abarbeiten
    for I := 0 to mPA_Kunde_Liste.Count - 1
    do begin
      ExtractKundeNrUndPA(mPA_Kunde_Liste[i],mPaNr,mKundeNr);
      mPA_FindList.Clear;

      // Daten mit der PA- und Kunden-Nummer aus der Liste holen.
      if aPA_ProbenanalysenListe.FindPA_Kunde(mPaNr,
                                              mKundeNr,
                                              mPA_FindList,
                                              true // aSorted
                                             )
      then begin
        // An dieser Stelle ist mindestens ein Eintrag vorhanden
        mProbenAnalysePA_Ptr:= TProbenAnalysePA(mPA_FindList.First);
        mPA_Version := ProbeData.GetMaxVersion(mPaNr) + 1;

        // Alle aktiven Datensätze des PAs laden
        if fProbeData.LadePA_PaNr_isActive(mProbenAnalysePA_Ptr.PA,cAktiv)
        then mMasterID := fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger
        else mMasterID := 0;

        // Master-Daten für den PA speichern
        if(mMasterID = 0)
        or(    (fProbeData.qrPA_Master.FieldByName('PAVersion').AsInteger > 0)
           and (mPA_Version > fProbeData.qrPA_Master.FieldByName('PAVersion').AsInteger))
        then mMasterID := fProbeData.SpeicherPA(mProbenAnalysePA_Ptr.PA,
                                                mPA_Version,
                                                mProbenAnalysePA_Ptr.KundeNr,
                                                Now, // aCreatedOn
                                                1, // aIsActive
                                                mProbenAnalysePA_Ptr.RechnungNr,
                                                aAnwenderNr, // aCreatedByID
                                                mProbenAnalysePA_Ptr.PA_Bemerkung,
                                                mMasterID);
        // Jetzt Detail-Daten prüfen
        for j := 0 to mPA_FindList.Count - 1
        do begin
          mProbenAnalysePA_Ptr := TProbenAnalysePA(mPA_FindList[j]);

          if(mCmpPI <> mProbenAnalysePA_Ptr.PI)
          then begin
            // Lade alle Daten aus der Tabelle ProbenAnalyse mit der PI -> mProbenAnalysePA_Ptr.PI
            fProbeData.LadeProbenAnalysePI(mProbenAnalysePA_Ptr.PI,
                                          [], // Keine PDF- oder Json-Daten laden
                                          [THoneytraceActive.htaAktiv]
                                          );
            fProbeData.LadePA_MD_PI(IntToStr(mProbenAnalysePA_Ptr.PI));
            mCmpPI  := mProbenAnalysePA_Ptr.PI
          end;//if

          if fProbeData.qrProbenAnalyse.Locate('PI;PA',
                                               VarArrayOf([mProbenAnalysePA_Ptr.PI,
                                                           mProbenAnalysePA_Ptr.PA
                                                          ]),[])
          then mPA_Bemerkung := fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString
          else mPA_Bemerkung := mProbenAnalysePA_Ptr.PIPABemerkung;

          // Detail anlegen
          mDetailID := fProbeData.SpeicherPA_PI_Analyse(mMasterID,
                                                        IntToStr(mProbenAnalysePA_Ptr.PI),
                                                        mPA_Bemerkung,
                                                        mProbenAnalysePA_Ptr.ULfd,
                                                        mProbenAnalysePA_Ptr.AnalyseAsInt);

          GetAnalyseArt(mProbenAnalysePA_Ptr.AnalyseAsInt, mAnSatz);
          for k := 1 to Length(mAnSatz.Teil)
          do begin
            if ((mAnSatz.Teil[k].FixListeNr <= 0)
            or  (mProbenAnalysePA_Ptr.LadisPruef.Messwert[k].FixListItem <= 0))
            then continue;

            fProbeData.IU_SafePAFixPara(mDetailID,
                                        mProbenAnalysePA_Ptr.LadisPruef.Messwert[k].FixListItem,
                                        mAnSatz.Teil[k].FixListeNr)
          end;//for
        end;//for
      end;//if
    end;//for
    fProbeData.qrProbenAnalyse.Close;
    fProbeData.qrPA_Master.Close;
    fProbeData.qrPA_MD.Close;
  finally
    mExtraPA_List.Free;
    mSchonErledigtListe.Free;
    mPA_Kunde_Liste.Free;
    mPA_FindList.Free;
  end;

  PostMessage(aMessageWin,cPA_ProbenAnalysen,0,0);
end;

/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
procedure TProbeManager.DoProbenAnalysePA_Nachtragen;
var
  mProbe: TProbe;
begin
  ProbeData.LadeProbenAnalysePA( 0  // Alle PA mit Wert 0 laden
                                ,[] // Keine PDF- oder Json-Daten laden
                                ,[] // Kein Honeytrace
                                );

  mProbe:= TProbe.Create;
  try
    while not ProbeData.qrProbenAnalyse.Eof
    do begin
      try
        if(not Math.InRange(ProbeData.qrProbenAnalyse.FieldByName('Ulfd').AsInteger, 1, MaxPruefAuftrag)
        or not TProbe.StaticPIisValid(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString)
        or not mProbe.LoadProbe(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString)
        or (mProbe.ProbePruefauftraege[ProbeData.qrProbenAnalyse.FieldByName('Ulfd').AsInteger].Art <= 0))
        then Continue;

        ProbeData.SetProbenAnalysePA(ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                     mProbe.ProbePruefauftraege[ProbeData.qrProbenAnalyse.FieldByName('Ulfd').AsInteger].PaNr);
      finally
        ProbeData.qrProbenAnalyse.Next;
      end;
    end;//while
  finally
    mProbe.Free;
  end;
end;

procedure TProbeManager.DoRepair(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
var
  i: integer;
  s : string;
begin

//  fProtokoll.pr .Clear;
//  ForceDirectories(ProtokollOrdner);
//  s := TDatei.StaticUniqueFileName(ProtokollOrdner,cProtokollDatei, cProtokollDateiExt,uqfTag);
//
//  if(FileExist(s))
//  then fCmpProtokoll.LoadFromFile(s);
//
//  fProbeData.LadeProbenDupAllRows(aAbDatum);
//  fProbeData.LadeProbenPruefauftrgaDupAllRows(aAbDatum);
//  fProbeData.LadePruefDupAllRows(aAbDatum);
//
//  if(aNurInfo)
//  then begin
//    fProbeData.qrProbeDup.First;
//    while not fProbeData.qrProbeDup.Eof
//    do begin
//      try
//        AddProtokoll(Format('Probe -> PI %s --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
//                              [fProbeData.qrProbeDup.FieldByName('PiNr').AsString,
//                               fProbeData.qrProbeDup.FieldByName('REC_ID').AsInteger]));
//      finally
//        fProbeData.qrProbeDup.Next;
//      end;
//    end;//while
//
//    fProbeData.qrProbepruefAuftragDup.First;
//    while not fProbeData.qrProbepruefAuftragDup.Eof
//    do begin
//      try
//        AddProtokoll(Format('Probe-Prüfauftrag -> PI %s P_Ulfd %d --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
//                              [fProbeData.qrProbepruefAuftragDup.FieldByName('PiNr').AsString,
//                               fProbeData.qrProbepruefAuftragDup.FieldByName('P_Ulfd').AsInteger,
//                               fProbeData.qrProbepruefAuftragDup.FieldByName('REC_ID').AsInteger]));
//
//      finally
//        fProbeData.qrProbepruefAuftragDup.Next;
//      end;
//    end;//while
//
//    fProbeData.qrPruefDup.First;
//    while not fProbeData.qrPruefDup.Eof
//    do begin
//      try
//        AddProtokoll(Format('Prüf -> PI %s Ulfd %d --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
//                              [fProbeData.qrPruefDup.FieldByName('PiNr').AsString,
//                               fProbeData.qrPruefDup.FieldByName('Ulfd').AsInteger,
//                               fProbeData.qrPruefDup.FieldByName('REC_ID').AsInteger]));
//
//      finally
//        fProbeData.qrPruefDup.Next;
//      end;
//    end;//while
//
//    DoLadisProbenDuplikate(aAbDatum,
//                           //TLadisProbenDuplikateFn
//                           DupProbeInfo,
//                           //TLadisProbenNullPiFn
//                           DupProbeInfo,
//                           aTraceAction,
//                           aNurInfo
//                           );
//
//    DoLadisPruefsatzDuplikate( aAbDatum,
//                               //TLadisPruefsatzDuplikateFn
//                               DupPruefsatzInfo,
//                               //TTLadisPruefsatzNullPiFn
//                               DupPruefsatzInfo,
//                               aTraceAction,
//                               aNurInfo
//                               );
//    RepairProben(true {Änderungen nicht speichern} );
//  end else
//  begin
//    // Loesche DB-Duplikate
//    fProbeData.LoescheProbenDuplikate(aAbDatum,
//                                      // TAfterDelDup
//                                      procedure(aDelProc: TADOStoredProc)
//                                      begin
//                                        fProbeData.qrProbeDup.First;
//                                        while not fProbeData.qrProbeDup.Eof
//                                        do begin
//                                          try
//                                            if(aDelProc.Locate('Rec_ID',fProbeData.qrProbeDup.FieldByName('Rec_ID').AsInteger,[]))
//                                            then continue;
//
//                                            AddProtokoll(Format('Probe -> DB-Datensatz wurde gelöscht! PI %s war mehrfach vorhanden. - Rec_ID %d',
//                                                               [fProbeData.qrProbeDup.FieldByName('PiNr').AsString,
//                                                                fProbeData.qrProbeDup.FieldByName('REC_ID').AsInteger]));
//                                          finally
//                                            fProbeData.qrProbeDup.Next;
//                                          end;
//                                        end;//while
//                                      end
//                                      );
//
//    fProbeData.LoescheProbePruefauftragDuplikate( aAbDatum,
//                                                  // TAfterDelDup
//                                                  procedure(aDelProc: TADOStoredProc)
//                                                  begin
//                                                    fProbeData.qrProbepruefAuftragDup.First;
//                                                    while not fProbeData.qrProbepruefAuftragDup.Eof
//                                                    do begin
//                                                      try
//                                                        if(aDelProc.Locate('Rec_ID',fProbeData.qrProbepruefAuftragDup.FieldByName('Rec_ID').AsInteger,[]))
//                                                        then continue;
//
//                                                        AddProtokoll(Format('Probe-Prüfauftrag -> DB-Datensatz wurde gelöscht! PI %s und P_Ulfd %d waren mehrfach vorhanden. - Rec_ID %d',
//                                                                            [fProbeData.qrProbepruefAuftragDup.FieldByName('PiNr').AsString,
//                                                                             fProbeData.qrProbepruefAuftragDup.FieldByName('P_Ulfd').AsInteger,
//                                                                             fProbeData.qrProbepruefAuftragDup.FieldByName('REC_ID').AsInteger]));
//                                                      finally
//                                                        fProbeData.qrProbepruefAuftragDup.Next;
//                                                      end;
//                                                    end;//while
//                                                  end
//                                                  );
//
//    fProbeData.LoeschePruefDuplikate( aAbDatum,
//                                      // TAfterDelDup
//                                      procedure(aDelProc: TADOStoredProc)
//                                      begin
//                                        fProbeData.qrPruefDup.First;
//                                        while not fProbeData.qrPruefDup.Eof
//                                        do begin
//                                          try
//                                            if(aDelProc.Locate('Rec_ID',fProbeData.qrPruefDup.FieldByName('Rec_ID').AsInteger,[]))
//                                            then continue;
//
//                                            AddProtokoll(Format('Prüf -> DB-Datensatz wurde gelöscht! PI %s und Ulfd %d waren mehrfach vorhanden. - Rec_ID %d',
//                                                               [fProbeData.qrPruefDup.FieldByName('PiNr').AsString,
//                                                                fProbeData.qrPruefDup.FieldByName('Ulfd').AsInteger,
//                                                                fProbeData.qrPruefDup.FieldByName('REC_ID').AsInteger]));
//                                          finally
//                                            fProbeData.qrPruefDup.Next;
//                                          end;
//                                        end;//while
//                                      end
//                                      );
//    // Loesche Ladis-Proben-Duplikate
//    DoLadisProbenDuplikate(aAbDatum,
//                           //TLadisProbenDuplikateFn
//                           DelProbe,
//                           //TLadisProbenNullPiFn
//                           DelProbe,
//                           aTraceAction,
//                           aNurInfo
//                           );
//
//    // Loesche Ladis-Pruefsatz-Duplikate
//    DoLadisPruefsatzDuplikate( aAbDatum,
//                               //TLadisPruefsatzDuplikateFn
//                               DelPruefsatz,
//                               //TTLadisPruefsatzNullPiFn
//                               DelPruefsatz,
//                               aTraceAction,
//                               aNurInfo
//                               );
//// TODO -cReparatur: Probeprüfauftrag  mit Prüfsatz vergleichen
////    RepairProben(false {Änderungen speichern} );
//  end;//if
//
////  for I := 0 to fInfoListe.Count - 1
////  do Trace(fInfoListe[i]);
//  SaveProtokoll;
//  TDatei.StaticCheckProtokollOrdner(ProtokollOrdner, cProtokollDateiExt);
end;

procedure TProbeManager.DupProbeInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then AddProtokoll(Format('Datei: "%s" -> Probe -> Null-PI - Satz-Nr: %d',[aProbe.Datei,aProbe.SatzNr]))
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then AddProtokoll(Format('Datei: "%s" -> Probe -> PI %s ist mehrfach vorhanden!- Satz-Nr: %d',[aProbe.Datei,aProbe.GetPI,aProbe.SatzNr]));
end;

procedure TProbeManager.DupPruefsatzInfo(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then AddProtokoll(Format('Datei: "%s" -> Prüfsatz PI oder/und Ulfd ist/sind ungültig! -> PI %s und Ulfd %d - Satz-Nr: %d',
                           [aPruefsatz.Datei,
                            aPruefsatz.GetPI,
                            aPruefsatz.LadisPruefsatz.Ulfd,
                            aPruefsatz.SatzNr
                            ]))
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then AddProtokoll(Format('Datei: "%s" -> Prüfsatz -> Datensatz mit PI %s und Ulfd %d ist mehrfach vorhanden! - Satz-Nr: %d',
                           [aPruefsatz.Datei,
                            aPruefsatz.GetPI,
                            aPruefsatz.LadisPruefsatz.Ulfd,
                            aPruefsatz.SatzNr
                           ]));
end;

/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
procedure TProbeManager.EineProbeNeuAnlegen(aProbe: TProbe);
var
  i: Integer;
  mProbenSatz: ProbenType;
  mProbenAnalyseListe: TProbenAnalysenListe;
  mKuSatz: KundenType;
begin
  mProbenAnalyseListe:= TProbenAnalysenListe.Create;
  try
    mProbenSatz := aProbe.LadisProbe;
    // Aus DB loeschen
    ProbeData.LoescheProbeExPI(aProbe.GetPI());
    // Neu in DB anlegen
    SpeicherProbeDB(mProbenSatz);
    mProbenAnalyseListe.Clear;
    for i := 1 to Length(mProbenSatz.PruefAuftrag)
    do begin
      if(mProbenSatz.PruefAuftrag[i].Art <= 0)
      then continue;

      GetKunde(GetKuNrFuerAuftrag(i, mProbenSatz), mKuSatz);
      mProbenAnalyseListe.AddProbenAnalyse( aProbe.GetPI()
                                           ,i // ulfd
                                           ,mKuSatz.Nummer
                                           ,mProbenSatz.PruefAuftrag[i]);
    end;//for
    SpeicherProbenAnalyse(mProbenAnalyseListe);
    TPrognose.StaticDoPrognose(aProbe,
                               Zugriff.Nummer,
                               false // false ->  // Ohne Prognose-Protokoll
                               );
  finally
    mProbenAnalyseListe.Free;
  end;
end;

procedure TProbeManager.ErstelleProbenAusDB_Main(aQuiet: Boolean);
var
  mAbPI: string;
  mMonate: integer;
  mDatum: TDateTime;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
begin
  // Vorher reorganisieren
  if not Reorganisieren(now,
                        aQuiet, // MitFrage
                        true, // MitCheck
                        aQuiet,
                        nil // TMessageReceiverPrc
                        )
  then exit;

  fICheckProtokoll := TProtokoll.Create( cRepairProtokolle // Ordner
                                        ,'Erstelle_Proben_aus_DB-Daten' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                        ,150000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' --- Start-Erstelle_Proben_aus_DB-Daten' // HeaderSuffix,
                                        ,' --- End-Erstelle_Proben_aus_DB-Daten' // FooterSuffix
                                        ,TEmail.TEmailTyp.ProbenCheck
                                        ,'Fehler bei Erstelle_Proben_aus_DB-Daten');
  fICheckProtokoll.ShowSMTP_Error := false;
  fICheckProtokoll.ProtokollStart;
  mMonate := GetProbenCheckMonateAusIni();
  mDatum := System.DateUtils.IncWeek(now, -mMonate * 4);
  mAbPI := TProbe.StaticDateToPI(mDatum, 1);
  // Alle Proben ab mAbPI laden
  ProbeData.LadeProbeExAbPI(mAbPI);

  if not aQuiet
  then ErstelleProbenAusDB_NotQuiet(ProbeData.qrProbeEx)
  else ErstelleProbenAusDB_Prim(ProbeData.qrProbeEx);

  fICheckProtokoll.ProtokollEnde;
end;

/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
procedure TProbeManager.ErstelleProbenAusDB_NotQuiet(aDataset: TDataset);
begin
  TLadisProgressForm.StaticShowProgressSingle('Fehlende Proben erstellen',
                                              aDataset.RecordCount,
                                              'Suche fehlende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI aus Listen-Eintrag "%s" nicht erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              nil,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              begin
                                                aLadisProgressForm.InProgress := true;
                                                aLadisProgressForm.ProgressBar1.Position := 0;
                                                aLadisProgressForm.btnAktion.Enabled := false;
                                                ErstelleProbenAusDB_Prim(aDataset,aLadisProgressForm);
                                                aLadisProgressForm.InProgress := false;
                                                //aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                aLadisProgressForm.ProgressBar1.Position := 0;
                                                aLadisProgressForm.btnAktion.Enabled := true;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe', // aListboxHint
                                              //TListboxItemRightClick
                                              nil
                                                );
end;

/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
procedure TProbeManager.ErstelleProbenAusDB_Prim(aDataset: TDataset; aLadisProgressForm: TLadisProgressForm = nil);
var
  mProbe: TProbe;
  mLadisProbe: ProbenType;
  mPruefSatz: TPruefsatz;
  mLadisPruefsatz: PruefType;
  i: integer;
begin
  mPruefSatz:= TPruefsatz.CreateSimple;
  mProbe:= TProbe.Create;
  try
    aDataset.First;
    while not aDataset.Eof
    do begin
      try
        if not mProbe.LoadProbe(aDataset.FieldByName('PI').AsString,
                                false // Keine Prüfsätze laden
                                )
        then begin
          FillChar(mLadisProbe,SizeOf(mLadisProbe),0);
          mLadisProbe.PIDat := TProbe.StaticExtractPiDat(aDataset.FieldByName('PI').AsString);
          mLadisProbe.PILfd := TProbe.StaticExtractPiLfd(aDataset.FieldByName('PI').AsString);

          Sonstig.SetStr(aDataset.FieldByName('Charge1').AsString,
                         mLadisProbe.Charge1,
                         SizeOf(mLadisProbe.Charge1));

          Sonstig.SetStr(aDataset.FieldByName('Charge2').AsString,
                         mLadisProbe.Charge2,
                         SizeOf(mLadisProbe.Charge2));

          Sonstig.SetStr(aDataset.FieldByName('Produktbezeichnung3').AsString,
                         mLadisProbe.Charge3,
                         SizeOf(mLadisProbe.Charge3));

          mLadisProbe.KundenNummer0 := aDataset.FieldByName('KundenNummer0').AsInteger;
          mLadisProbe.KundenNummer1 := aDataset.FieldByName('KundenNummer1').AsInteger;
          mLadisProbe.KundenNummer2 := aDataset.FieldByName('KundenNummer2').AsInteger;
          mLadisProbe.KopieNr := aDataset.FieldByName('KopieNr').AsInteger;

          Sonstig.SetStr(aDataset.FieldByName('StrukturKey').AsString,
                         mLadisProbe.StrukturKey,
                         SizeOf(mLadisProbe.StrukturKey));

          mLadisProbe.Abgeschlossen := aDataset.FieldByName('Abgeschlossen').AsInteger;
          mLadisProbe.Gesamtergebnis := aDataset.FieldByName('Gesamtergebnis').AsInteger;
          mLadisProbe.VorlaeufigKz := aDataset.FieldByName('VorlaeufigKz').AsInteger;
          mLadisProbe.PVDat := TConvertDatum.Static_DbDateStrToInt(aDataset.FieldByName('PVDat').AsString);
          mLadisProbe.PVLfd := aDataset.FieldByName('PVLfd').AsInteger;
          mLadisProbe.ErfassKz := aDataset.FieldByName('ErfassKz').AsInteger;
          mLadisProbe.ProbenEingang := TConvertDatum.Static_DbDateStrToInt(aDataset.FieldByName('ProbenEingang').AsString);
          mLadisProbe.VerfallDat := TConvertDatum.Static_DbDateStrToInt(aDataset.FieldByName('VerfallDat').AsString);
          mLadisProbe.EingangPer := aDataset.FieldByName('EingangPer').AsInteger;
          mLadisProbe.Verpackung := aDataset.FieldByName('Verpackung').AsInteger;

          Sonstig.SetStr(aDataset.FieldByName('Anzahl').AsString,
                         mLadisProbe.Anzahl,
                         SizeOf(mLadisProbe.Anzahl));

          Sonstig.SetStr(aDataset.FieldByName('Temperatur').AsString,
                         mLadisProbe.Temperatur,
                         SizeOf(mLadisProbe.Temperatur));

          mLadisProbe.Sicherung := aDataset.FieldByName('Sicherung').AsInteger;

          Sonstig.SetStr(aDataset.FieldByName('Sichtpruefung').AsString,
                         mLadisProbe.Sichtpruefung,
                         SizeOf(mLadisProbe.Sichtpruefung));

          Sonstig.SetStr(aDataset.FieldByName('Infos').AsString,
                         mLadisProbe.Infos,
                         SizeOf(mLadisProbe.Infos));

          Sonstig.SetStr(aDataset.FieldByName('Infos').AsString,
                         mLadisProbe.Infos,
                         SizeOf(mLadisProbe.Infos));

          Sonstig.SetStr(aDataset.FieldByName('Produkt').AsString,
                         mLadisProbe.Produkt,
                         SizeOf(mLadisProbe.Produkt));

          Sonstig.SetStr(aDataset.FieldByName('Probenentnahme').AsString,
                         mLadisProbe.Probenentnahme,
                         SizeOf(mLadisProbe.Probenentnahme));

          mLadisProbe.TerminDat:= TConvertDatum.Static_DbDateStrToInt(aDataset.FieldByName('TerminDat').AsString);
          mLadisProbe.TerminZeit := ZeitVali(aDataset.FieldByName('TerminZeit').AsString);

          Sonstig.SetStr(aDataset.FieldByName('IntFirma').AsString,
                         mLadisProbe.IntFirma,
                         SizeOf(mLadisProbe.IntFirma));

          Sonstig.SetStr(aDataset.FieldByName('IntLandKz').AsString,
                         mLadisProbe.IntLandKz,
                         SizeOf(mLadisProbe.IntLandKz));

          Sonstig.SetStr(aDataset.FieldByName('HerkunftslandKz').AsString,
                         mLadisProbe.HerkunftslandKz,
                         SizeOf(mLadisProbe.HerkunftslandKz));

          mLadisProbe.LagerraumKz := aDataset.FieldByName('LagerraumKz').AsInteger;

          Sonstig.SetStr(aDataset.FieldByName('IntKopierGrund').AsString,
                         mLadisProbe.IntKopierGrund,
                         SizeOf(mLadisProbe.IntKopierGrund));

          Sonstig.SetStr(aDataset.FieldByName('PaBemerkung').AsString,
                         mLadisProbe.PaBemerkung,
                         SizeOf(mLadisProbe.PaBemerkung));

          Sonstig.SetStr(aDataset.FieldByName('Siegelnummer').AsString,
                         mLadisProbe.Siegelnummer,
                         SizeOf(mLadisProbe.Siegelnummer));

          mLadisProbe.ProbLagerZeit := aDataset.FieldByName('Probenlagerzeit').AsInteger;

          Sonstig.SetStr(aDataset.FieldByName('Historie').AsString,
                         mLadisProbe.Historie,
                         SizeOf(mLadisProbe.Historie));

          Sonstig.SetStr(aDataset.FieldByName('VersenderLand').AsString,
                         mLadisProbe.VersenderLandKz,
                         SizeOf(mLadisProbe.VersenderLandKz));

          if ProbeData.LadeProbenPruefauftragPI(aDataset.FieldByName('PI').AsString)
          then begin
            for I := 1 to Length(mLadisProbe.PruefAuftrag)
            do begin
              if ProbeData.qrProbePruefauftrag.Locate('PiNr;P_Ulfd',VarArrayOf([ProbeData.qrProbePruefauftrag.FieldByName('PiNr').AsString,i]),[])
              then begin
                mLadisProbe.PruefAuftrag[i].Art := ProbeData.qrProbePruefauftrag.FieldByName('Art').AsInteger;
                mLadisProbe.PruefAuftrag[i].PaNr := ProbeData.qrProbePruefauftrag.FieldByName('PaNr').AsInteger;
                mLadisProbe.PruefAuftrag[i].PBDat := TConvertDatum.Static_DbDateStrToInt(ProbeData.qrProbePruefauftrag.FieldByName('PbDat').AsString);
                mLadisProbe.PruefAuftrag[i].PBLfd := ProbeData.qrProbePruefauftrag.FieldByName('PBLfd').AsInteger;
                mLadisProbe.PruefAuftrag[i].ULfd := ProbeData.qrProbePruefauftrag.FieldByName('Ulfd').AsInteger;
                mLadisProbe.PruefAuftrag[i].Status := ProbeData.qrProbePruefauftrag.FieldByName('Status').AsInteger;
                mLadisProbe.PruefAuftrag[i].PruefErgebnis := ProbeData.qrProbePruefauftrag.FieldByName('PruefErgebnis').AsInteger;
                mLadisProbe.PruefAuftrag[i].Abgesendet := ProbeData.qrProbePruefauftrag.FieldByName('Abgesendet').AsInteger;
                mLadisProbe.PruefAuftrag[i].FibuAusgegeben_ := ProbeData.qrProbePruefauftrag.FieldByName('FibuAusgegeben').AsInteger;
                mLadisProbe.PruefAuftrag[i].FuerKunde := ProbeData.qrProbePruefauftrag.FieldByName('FuerKunde').AsInteger;
                mLadisProbe.PruefAuftrag[i].NachuntersuchNr := ProbeData.qrProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger;
                mLadisProbe.PruefAuftrag[i].WennDannTabNr := ProbeData.qrProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger;
                mLadisProbe.PruefAuftrag[i].TerminDat := TConvertDatum.Static_DbDateStrToInt(ProbeData.qrProbePruefauftrag.FieldByName('TerminDat').AsString);
                mLadisProbe.PruefAuftrag[i].TerminZeit := ZeitVali(ProbeData.qrProbePruefauftrag.FieldByName('TerminZeit').AsString);
                mLadisProbe.PruefAuftrag[i].TempSnr := ProbeData.qrProbePruefauftrag.FieldByName('TempSnr').AsInteger;
                mLadisProbe.PruefAuftrag[i].ABSent := ProbeData.qrProbePruefauftrag.FieldByName('ABSent').AsInteger;
                mLadisProbe.PruefAuftrag[i].StatusLabor := ProbeData.qrProbePruefauftrag.FieldByName('StatusLabor').AsInteger;
                mLadisProbe.PruefAuftrag[i].Genehmigt := ProbeData.qrProbePruefauftrag.FieldByName('Genehmigt').AsInteger;
                mLadisProbe.PruefAuftrag[i].ZusatzPB4KundNr := ProbeData.qrProbePruefauftrag.FieldByName('ZusatzPB4KundNr').AsInteger;
                FillChar(mLadisPruefsatz,SizeOf(mLadisPruefsatz),0);
                mLadisPruefsatz.PiDat := mLadisProbe.PIDat;
                mLadisPruefsatz.PiLfd := mLadisProbe.PILfd;
                mLadisPruefsatz.ULfd := i;
                mLadisPruefsatz.PbDat := mLadisProbe.PruefAuftrag[i].PBDat;
                mLadisPruefsatz.PbLfd := mLadisProbe.PruefAuftrag[i].PBLfd;
                mLadisPruefsatz.PbKorrNr := mLadisProbe.PruefAuftrag[i].PBLfd;
              end;//if
            end;//for
          end;//if

//    mSql.Add(',HoneytraceBatch');
//    mSql.Add(',HoneytraceModus');
//    mSql.Add(',PruefauftragGedrucktAm');
//    mSql.Add(',PruefauftragGedrucktVon');
          mProbe.LadisProbe := mLadisProbe;
          mProbe.SaveNeuProbe();
          if Assigned(aLadisProgressForm)
          then begin
            i := aLadisProgressForm.Listbox.Items.Add(Format('Probe mit PI %s angelegt!',[mProbe.GetPI]));
            aLadisProgressForm.Listbox.UnselectAll;
            aLadisProgressForm.Listbox.Selected[i] := true;
          end;//If
          exit;
        end;//if
      finally
        if Assigned(aLadisProgressForm)
        then aLadisProgressForm.ProgressBar1.StepBy(1);

        aDataset.Next;
      end;
    end;//while
  finally
    mProbe.Free;
    mPruefSatz.Free;
  end;

  fICheckProtokoll.ProtokollEnde;
end;

function TProbeManager.FindCheck(aCheckType: TPI_Check; aPI_CheckArray: array of TPI_Check): Boolean;
var
  I: integer;
begin
  result := false;
  for I := 0 to Length(aPI_CheckArray) - 1 do
  begin
    if  aCheckType = aPI_CheckArray[i]
    then begin
      result := true;
      break;
    end;
  end;
end;

procedure TProbeManager.FuelleProbenAnalyseByDB(aPI: int64; aULfd: integer; aProbenAnalyse: TProbenAnalyse; aProbenAnalyseFields: array of TProbenAnalyseFields);
begin
  if (fProbeData.LadeProbenAnalysePI_Ulfd(aPI,
                                          aUlfd,
                                          aProbenAnalyseFields,
                                          [THoneytraceActive.htaAktiv]
                                          ))
  then begin
    FuelleProbenAnalysePrim( aProbenAnalyse,
                             aPI,
                             aULfd,
                             fProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
                             THoneytraceModus(fProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger),
                             fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('TerminZeit').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('AngelegtVon').AsString,
                             TProbenAnalyse.StaticGetPB(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('RefPDF').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('PB_PDF_Name').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('isActive').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Gesamtergebnis').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Art').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Status').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('PruefErgebnis').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Abgesendet').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Produkt').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('FibuAusgegeben').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('FuerKunde').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('NachuntersuchNr').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('WennDannTabNr').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('TempSnr').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ABSent').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('StatusLabor').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('FuerKundeZ1').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('FuerKundeZ2').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ZusatzPB4KundNr').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Genehmigt').AsInteger,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('TerminDatum').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('UnterschriftNr').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Akkreditiert').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Unterauftrag').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('UnterauftragWer').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Beginn_Wer').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('Ende_Wer').AsInteger,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('Ende_Datum').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('Beurteilung').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('ErfassKz').AsInteger,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('Beginn').AsString),
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('Abschluss_Datum').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('Beginn_Zeit').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('Ende_Zeit').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('KundenAuftrag').AsString,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('VersandDatum').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('Historie').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Genehmigt').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Wer').AsInteger,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Datum').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Zeit').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_Status').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_WerIn').AsInteger,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_DatumIn').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_ZeitIn').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_WerAus').AsInteger,
                             TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_DatumAus').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_ZeitAus').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('StandardTextVerwenden').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('POA').AsLargeInt,
                             fProbeData.qrProbenAnalyse.FieldByName('PruefauftragKategorie').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr1').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr2').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr3').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr4').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr5').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('PI_Lfd,').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('PbVersionNr').AsInteger,
                             fProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('HoneytraceBatch').AsString,
                             // Die Felder AnalyseName,KundeNr, KundeName und PB_PDF sind nicht im Ergebnis der Abfrage.
                             // Sie sind an dieser Stelle aber nicht unbedingt notwendig. (Stand 10.07.2025)
                             '', // AnalyseName
                             fProbeData.qrProbenAnalyse.FieldByName('KundeNr').AsInteger,
                             '', // KundeName
                             nil, // PB_PDF: TStream
                             fProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger
                             );
  end;//if
end;

procedure TProbeManager.FuelleProbenAnalysePrim(aProbenAnalyse: TProbenAnalyse; aPI: int64; aUlfd, aPA: Integer; aHoneytrace: THoneytraceModus; const aPI_PA_Bemerkung, aTerminZeit, aAngelegtVon: string; aPB_Nr: int64; aPDF_DB_Ref: Integer; const aPB_PDF_Name: string; aIsActive, aGesamtergebnis, aAnalyseNr, aStatus, aPruefErgebnis, aAbgesendet: Integer; const aProdukt: string; aFibuAusgegeben, aFuerKunde, aNachuntersuchNr, aWennDannTabNr, aTempSnr, aABSent, aStatusLabor, aFuerKundeZ1, aFuerKundeZ2, aZusatzPB4KundNr, aGenehmigt: Integer; aTerminDatum: TDateTime; aUnterschriftNr, aAkkreditiert, aUnterauftrag, aUnterauftragWer, aBeginn_Wer, aEnde_Wer: Integer; aEnde_Datum: TDateTime; const aBeurteilung: string; aErfassKz: Integer; aBeginn_Datum, aAbschluss_Datum: TDateTime; const aBeginn_Zeit, aEnde_Zeit, aKundenAuftrag: string; aVersandDatum: TDateTime; const aHistorie: string; aPBGenehmigung_Genehmigt, aPBGenehmigung_Wer: Integer; aPBGenehmigung_Datum: TDateTime; const
    aPBGenehmigung_Zeit: string; aPiInLabor_Status, aPiInLabor_WerIn: Integer; aPiInLabor_DatumIn: TDateTime; const aPiInLabor_ZeitIn: string; aPiInLabor_WerAus: Integer; aPiInLabor_DatumAus: TDateTime; const aPiInLabor_ZeitAus: string; aStandardTextVerwenden: Integer; aPOA: int64; aPruefauftragKategorie, aErgebnisTextNr1, aErgebnisTextNr2, aErgebnisTextNr3, aErgebnisTextNr4, aErgebnisTextNr5, aPI_Lfd, aPbVersionNr: Integer; const aHoneytraceID, aHoneytraceBatch, aAnalyseName: string; aKundeNr: Integer; const aKundeName: string; aPB_PDF: TStream; aID: Integer);
begin
  aProbenAnalyse.PI := aPI;
  aProbenAnalyse.ULfd := aUlfd;
  aProbenAnalyse.PA := aPA;
  aProbenAnalyse.HoneytraceModus := aHoneytrace;
  aProbenAnalyse.PIPABemerkung := aPI_PA_Bemerkung;
  aProbenAnalyse.PB := aPB_Nr;
  aProbenAnalyse.PbVersionAsInt := aPbVersionNr;
  aProbenAnalyse.AngelegtVon := aAngelegtVon;
  aProbenAnalyse.HoneytraceID := aHoneytraceID;
  aProbenAnalyse.PB_PDF := aPB_PDF;
  aProbenAnalyse.PB_PDF_Name := aPB_PDF_Name;
  aProbenAnalyse.PDF_DB_ID := aPDF_DB_Ref;
  aProbenAnalyse.Abgesendet := aAbgesendet;
  aProbenAnalyse.ABSent := aABSent;
  aProbenAnalyse.Akkreditiert := aAkkreditiert;
  aProbenAnalyse.Analyse := IntToStr(aAnalyseNr);
  aProbenAnalyse.Genehmigt := aGenehmigt;
  aProbenAnalyse.KundeNr := aKundeNr;
  aProbenAnalyse.AltKundeNr := aKundeNr;
  aProbenAnalyse.KundeName := aKundeName;
  aProbenAnalyse.ULfd := aUlfd;
  aProbenAnalyse.AngelegtVon := aAngelegtVon;
  aProbenAnalyse.AnalyseName := aAnalyseName;
  aProbenAnalyse.BeginnDatum := aBeginn_Datum;
  aProbenAnalyse.BeginnWer := aBeginn_Wer;
  aProbenAnalyse.BeginnZeit := aBeginn_Zeit;
  aProbenAnalyse.Beurteilung := aBeurteilung;
  aProbenAnalyse.EndeDatum := aEnde_Datum;
  aProbenAnalyse.EndeWer := aEnde_Wer;
  aProbenAnalyse.Ende_Zeit := aEnde_Zeit;
  aProbenAnalyse.ErfassKz := aErfassKz;
  aProbenAnalyse.ErgebnisTextNr[1] := aErgebnisTextNr1;
  aProbenAnalyse.ErgebnisTextNr[2] := aErgebnisTextNr2;
  aProbenAnalyse.ErgebnisTextNr[3] := aErgebnisTextNr3;
  aProbenAnalyse.ErgebnisTextNr[4] := aErgebnisTextNr4;
  aProbenAnalyse.ErgebnisTextNr[5] := aErgebnisTextNr5;
  aProbenAnalyse.FibuAusgegeben := aFibuAusgegeben;
  aProbenAnalyse.FuerKunde := aFuerKunde;
  aProbenAnalyse.FuerKundeZ1 := aFuerKundeZ1;
  aProbenAnalyse.FuerKundeZ2 := aFuerKundeZ2;
  aProbenAnalyse.Gesamtergebnis := aGesamtergebnis;
  aProbenAnalyse.Historie := aHistorie;
  aProbenAnalyse.HoneytraceBatch := aHoneytraceBatch;
  aProbenAnalyse.isActive := aIsActive;
  aProbenAnalyse.KundenAuftrag := aKundenAuftrag;
  aProbenAnalyse.NachuntersuchNr := aNachuntersuchNr;
  aProbenAnalyse.PBGenehmigung_Datum := aPBGenehmigung_Datum;
  aProbenAnalyse.PBGenehmigung_Zeit := aPBGenehmigung_Zeit;
  aProbenAnalyse.PBGenehmigung_Wer := aPBGenehmigung_Wer;
  aProbenAnalyse.PiInLabor_DatumIn := aPiInLabor_DatumIn;
  aProbenAnalyse.PiInLabor_ZeitIn := aPiInLabor_ZeitIn;
  aProbenAnalyse.PiInLabor_WerIn := aPiInLabor_WerIn;
  aProbenAnalyse.PiInLabor_DatumAus := aPiInLabor_DatumAus;
  aProbenAnalyse.PiInLabor_ZeitAus := aPiInLabor_ZeitAus;
  aProbenAnalyse.PiInLabor_WerAus := aPiInLabor_WerAus;
  aProbenAnalyse.PiInLabor_Status := aPiInLabor_Status;
  aProbenAnalyse.PI_Lfd := aPI_Lfd;
  aProbenAnalyse.POA := aPOA;
  aProbenAnalyse.Produkt := aProdukt;
  aProbenAnalyse.PruefauftragKategorie := aPruefauftragKategorie;
  aProbenAnalyse.PruefErgebnis := aPruefErgebnis;
  aProbenAnalyse.StandardTextVerwenden := aStandardTextVerwenden;
  aProbenAnalyse.Status := aStatus;
  aProbenAnalyse.StatusLabor := aStatusLabor;
  aProbenAnalyse.TempSnr := aTempSnr;
  aProbenAnalyse.TerminDatum := aTerminDatum;
  aProbenAnalyse.TerminZeit := aTerminZeit;
  aProbenAnalyse.Unterauftrag := aUnterauftrag;
  aProbenAnalyse.UnterauftragWer := aUnterauftragWer;
  aProbenAnalyse.UnterschriftNr := aUnterschriftNr;
  aProbenAnalyse.VersandDatum := aVersandDatum;
  aProbenAnalyse.WennDannTabNr := aWennDannTabNr;
  aProbenAnalyse.ZusatzPB4KundNr := aZusatzPB4KundNr;
end;

function TProbeManager.GetFixParaListe: TFixParaList;
begin
  result := uFixParaManager.gFixParaManager.FixParaList;
end;

/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
function TProbeManager.GetPIPA_Bemerkung(const aPI: string; aPA: Integer): string;
var
  mUniqueCheck: TStringlist;
  s: string;
  mText: TStringlist;
  mPI64: Int64;
begin
  mUniqueCheck:= TStringlist.Create;
  mText:= TStringlist.Create;
  try
    TryStrToInt64(aPI,mPI64);
    ProbeData.LadeProbenAnalysePA(aPA,
                                  [], // Keine PDF- oder Json-Daten laden
                                  [THoneytraceActive.htaAktiv]
                                  );
    ProbeData.qrProbenAnalyse.First;
    while not ProbeData.qrProbenAnalyse.Eof
    do begin
      if (ProbeData.qrProbenAnalyse.FieldByName('PI').AsLargeInt = mPI64)
      then begin
        s := ProbeData.qrProbenAnalyse.FieldByName('PI').AsString + ProbeData.qrProbenAnalyse.FieldByName('PA').AsString;
        if (mUniqueCheck.IndexOf(s) < 0)
        then begin
          mUniqueCheck.Add(s);
          mText.Add(ProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString);
        end;//if
      end;//if

      ProbeData.qrProbenAnalyse.Next;
    end;//while
    result := mText.Text;
  finally
    mUniqueCheck.Free;
    mText.Free;
  end;
end;

/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
function TProbeManager.GetProbenCheckMonateAusIni: Integer;
var
  mMonate: integer;
  mInifile: TIniFile;
begin
  mMonate := 0;
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    mMonate := mInifile.ReadInteger('CheckProben','Monate',12);
    // Bei weniger mehr als 0 Monat auf 0 setzen
    mMonate := Math.Max(mMonate,0);
    // Bei mehr als 12 Monate auf 12 setzen
    mMonate := Math.Min(mMonate,12);
  finally
    mInifile.Free;
  end;
  result := mMonate;
end;

function TProbeManager.GetProtokollOrdner: string;
begin
  result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(NormDirVz) + cRepairProtokolle);
end;

function TProbeManager.HoleProbenAnalysePA_BemerkungDB(aPI: int64; aULfd: integer): string;
begin
  if (fProbeData.LadeProbenAnalysePI_Ulfd(aPI,
                                          aUlfd,
                                          [], // Keine PDF- oder Json-Daten laden
                                          [THoneytraceActive.htaAktiv]
                                          ))
  then result := fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString
  else result := '';
end;

function TProbeManager.HoneytraceModus(aPI: int64; aUlfd, aKundeNr, aPA: Integer; const aPA_Bemerkung, aPI_PA_Bemerkung, aTerminZeit, aAngelegtVon, aPB_PDF_Name, aPB_Nr: string; aPDF_DB_Ref: Integer; aHoneytraceModus: THoneytraceModus; aIsActive, aGesamtergebnis, aAnalyseNr, aStatus, aPruefErgebnis, aAbgesendet: Integer; const aProdukt: string; aFibuAusgegeben, aFuerKunde, aNachuntersuchNr, aWennDannTabNr, aTempSnr, aABSent, aStatusLabor, aFuerKundeZ1, aFuerKundeZ2, aZusatzPB4KundNr, aGenehmigt: Integer; aTerminDatum: TDateTime; aUnterschriftNr, aAkkreditiert, aUnterauftrag, aUnterauftragWer, aBeginn_Wer, aEnde_Wer: Integer; aEnde_Datum: TDateTime; const aBeurteilung: string; aErfassKz: Integer; aBeginn_Datum, aAbschluss_Datum: TDateTime; const aBeginn_Zeit, aEnde_Zeit, aKundenAuftrag: string; aVersandDatum: TDateTime; const aHistorie: string; aPBGenehmigung_Genehmigt, aPBGenehmigung_Wer: Integer; aPBGenehmigung_Datum: TDateTime; const aPBGenehmigung_Zeit: string; aPiInLabor_Status,
    aPiInLabor_WerIn: Integer; aPiInLabor_DatumIn: TDateTime; const aPiInLabor_ZeitIn: string; aPiInLabor_WerAus: Integer; aPiInLabor_DatumAus: TDateTime; const aPiInLabor_ZeitAus: string; aStandardTextVerwenden: Integer; aPOA: int64; aPruefauftragKategorie, aErgebnisTextNr1, aErgebnisTextNr2, aErgebnisTextNr3, aErgebnisTextNr4, aErgebnisTextNr5, aPI_Lfd: Integer; out aNeuerSatz: Boolean): THoneytraceModus;
var
  mHoneytraceModus: THoneytraceModus;
begin
   aNeuerSatz := false;
  // Prüfen, ob für den Kunden „Honeytrace“ vorgesehen ist.
  mHoneytraceModus := KundeEx.isHoneytrace(aKundeNr);
  // Jetzt prüfen, ob es einen Eintrag in der Datenmenge aus der DB gibt.
  if not ProbeData.qrProbenAnalyse.Locate('Ulfd',aULfd,[])
  // Es gibt noch keinen Eintrag.
  // Daher jetzt einen erzeugen mit dem Ergebnis der zuvor gemachten Prüfung, ob „Honeytrace“ vorgesehen ist oder nicht.
  then begin
    // TODO -cHoneytrace:  Muss hier noch was gemacht werden?
//    if (result = THoneytraceActive.htaAktiv)
//    then mHoneytraceModus := THoneytraceModus(fKonfigData.qrKonfig.FieldByName('Honeytrace').AsInteger)
//    else mHoneytraceModus := THoneytraceModus.htmNoCreate;
//
    ProbeData.IU_ProbenAnalyse(aPI,
                               aULfd,
                               aPA,
                               mHoneytraceModus,
                               aPA_Bemerkung,
                               aTerminZeit,
                               Calls.ZugriffKomplettName,
                               aPB_Nr,
                               aPDF_DB_Ref,
                               aPB_PDF_Name,
                               aIsActive,
                               aGesamtergebnis,
                               aAnalyseNr,
                               aStatus,
                               aPruefErgebnis,
                               aAbgesendet, //integer
                               aProdukt, // string
                               aFibuAusgegeben,
                               aFuerKunde,
                               aNachuntersuchNr,
                               aWennDannTabNr,
                               aTempSnr,
                               aABSent,
                               aStatusLabor,
                               aFuerKundeZ1,
                               aFuerKundeZ2,
                               aZusatzPB4KundNr,
                               aGenehmigt, // integer
                               aTerminDatum, // TDateTime
                               aUnterschriftNr,
                               aAkkreditiert,
                               aUnterauftrag,
                               aUnterauftragWer,
                               aBeginn_Wer,
                               aEnde_Wer, // Integer;
                               aEnde_Datum, // TDateTime;
                               aBeurteilung, // string;
                               aErfassKz, // Integer;
                               aBeginn_Datum,
                               aAbschluss_Datum, // TDateTime;
                               aBeginn_Zeit,
                               aEnde_Zeit,
                               aKundenAuftrag, // string;
                               aVersandDatum, // TDateTime;
                               aHistorie, // string;
                               aPBGenehmigung_Genehmigt,
                               aPBGenehmigung_Wer, // Integer;
                               aPBGenehmigung_Datum, // TDateTime
                               aPBGenehmigung_Zeit, // string;
                               aPiInLabor_Status,
                               aPiInLabor_WerIn, // integer
                               aPiInLabor_DatumIn, // TDateTime
                               aPiInLabor_ZeitIn, // string
                               aPiInLabor_WerAus, // Integer
                               aPiInLabor_DatumAus, // TDateTime
                               aPiInLabor_ZeitAus, // string
                               aStandardTextVerwenden, // Integer
                               aPOA, //int64
                               aPruefauftragKategorie,
                               aErgebnisTextNr1,
                               aErgebnisTextNr2,
                               aErgebnisTextNr3,
                               aErgebnisTextNr4,
                               aErgebnisTextNr5,
                               aPI_Lfd, //
                               aKundeNr,
                               0 // ID --- 0 > Neuer Datensatz
                               );

    aNeuerSatz := true;
  end;
  // Es gibt schon einen Eintrag.
  // Jetzt wird die Entscheidung, ob die Proben-Analyse für „Honeytrace“-Daten erzeugt, aus dem gefundenen Datensatz entnommen
  result := THoneytraceModus(ProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger);
end;

procedure TProbeManager.InitFromDB(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
var
  i: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mRefresh,
  mNeuerSatz: Boolean;
  mPI64:int64;
begin
  mRefresh := false;
  LadeProbenAnalysen(aPI,
                     [], (* Keine PDF- oder Json-Daten laden *)
                     [THoneytraceActive.htaAktiv]
                    );

  //ProbeData.LadeProbenAnalysePA();
  try
    for I := 0 to aProbenAnalyseListe.Count - 1
    do begin
      mProbenAnalysPtr := TProbenAnalyse(aProbenAnalyseListe[i]);
      mProbenAnalysPtr.HoneytraceModus := HoneytraceModus(  aPI,
                                                            mProbenAnalysPtr.ULfd,
                                                            aKundeNr,
                                                            mProbenAnalysPtr.PA,
                                                            mProbenAnalysPtr.PA_Bemerkung,
                                                            mProbenAnalysPtr.PIPABemerkung,
                                                            mProbenAnalysPtr.TerminZeit,
                                                            mProbenAnalysPtr.AngelegtVon,
                                                            mProbenAnalysPtr.PB_PDF_Name,
                                                            IntToStr(mProbenAnalysPtr.PB),
                                                            mProbenAnalysPtr.PDF_DB_ID,
                                                            mProbenAnalysPtr.HoneytraceModus,
                                                            mProbenAnalysPtr.isActive,
                                                            mProbenAnalysPtr.Gesamtergebnis,
                                                            mProbenAnalysPtr.AnalyseAsInt,
                                                            mProbenAnalysPtr.Status,
                                                            mProbenAnalysPtr.PruefErgebnis,
                                                            mProbenAnalysPtr.Abgesendet,
                                                            mProbenAnalysPtr.Produkt,
                                                            mProbenAnalysPtr.FibuAusgegeben,
                                                            mProbenAnalysPtr.FuerKunde,
                                                            mProbenAnalysPtr.NachuntersuchNr,
                                                            mProbenAnalysPtr.WennDannTabNr,
                                                            mProbenAnalysPtr.TempSnr,
                                                            mProbenAnalysPtr.ABSent,
                                                            mProbenAnalysPtr.StatusLabor,
                                                            mProbenAnalysPtr.FuerKundeZ1,
                                                            mProbenAnalysPtr.FuerKundeZ2,
                                                            mProbenAnalysPtr.ZusatzPB4KundNr,
                                                            mProbenAnalysPtr.Genehmigt,
                                                            mProbenAnalysPtr.TerminDatum,
                                                            mProbenAnalysPtr.UnterschriftNr,
                                                            mProbenAnalysPtr.Akkreditiert,
                                                            mProbenAnalysPtr.Unterauftrag,
                                                            mProbenAnalysPtr.UnterauftragWer,
                                                            mProbenAnalysPtr.BeginnWer,
                                                            mProbenAnalysPtr.EndeWer,
                                                            mProbenAnalysPtr.EndeDatum,
                                                            mProbenAnalysPtr.Beurteilung,
                                                            mProbenAnalysPtr.ErfassKz,
                                                            mProbenAnalysPtr.BeginnDatum,
                                                            mProbenAnalysPtr.AbschlussDatum,
                                                            mProbenAnalysPtr.BeginnZeit,
                                                            mProbenAnalysPtr.Ende_Zeit,
                                                            mProbenAnalysPtr.KundenAuftrag,
                                                            mProbenAnalysPtr.VersandDatum,
                                                            mProbenAnalysPtr.Historie,
                                                            mProbenAnalysPtr.PBGenehmigung_Genehmigt,
                                                            mProbenAnalysPtr.PBGenehmigung_Wer,
                                                            mProbenAnalysPtr.PBGenehmigung_Datum,
                                                            mProbenAnalysPtr.PBGenehmigung_Zeit,
                                                            mProbenAnalysPtr.PiInLabor_Status,
                                                            mProbenAnalysPtr.PiInLabor_WerIn,
                                                            mProbenAnalysPtr.PiInLabor_DatumIn,
                                                            mProbenAnalysPtr.PiInLabor_ZeitIn,
                                                            mProbenAnalysPtr.PiInLabor_WerAus,
                                                            mProbenAnalysPtr.PiInLabor_DatumAus,
                                                            mProbenAnalysPtr.PiInLabor_ZeitAus,
                                                            mProbenAnalysPtr.StandardTextVerwenden,
                                                            mProbenAnalysPtr.POA,
                                                            mProbenAnalysPtr.PruefauftragKategorie,
                                                            mProbenAnalysPtr.ErgebnisTextNr[1],
                                                            mProbenAnalysPtr.ErgebnisTextNr[2],
                                                            mProbenAnalysPtr.ErgebnisTextNr[3],
                                                            mProbenAnalysPtr.ErgebnisTextNr[4],
                                                            mProbenAnalysPtr.ErgebnisTextNr[5],
                                                            mProbenAnalysPtr.PI_Lfd,
                                                            mNeuerSatz
                                                          );
      TryStrToInt64(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString, mPI64);
//      if(ProbeData.qrProbenAnalyse.Locate('PI;PA;Ulfd',
//                                          VarArrayOf([mPI64,
//                                                      ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
//                                                      ProbeData.qrProbenAnalyse.FieldByName('Ulfd').AsInteger
//                                                     ]), []))
      if(ProbeData.qrProbenAnalyse.Locate('PI;PA;Ulfd',
                                          VarArrayOf([mPI64,
                                                      mProbenAnalysPtr.PA,
                                                      mProbenAnalysPtr.ULfd]), []))

      then begin
        FuelleProbenAnalysePrim( mProbenAnalysPtr,
                                 fProbeData.qrProbenAnalyse.FieldByName('PI').AsLargeInt,
                                 fProbeData.qrProbenAnalyse.FieldByName('Ulfd').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
                                 THoneytraceModus(fProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger),
                                 fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('TerminZeit').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('AngelegtVon').AsString,
                                 TProbenAnalyse.StaticGetPB(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('RefPDF').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('PB_PDF_Name').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('isActive').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Gesamtergebnis').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Art').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Status').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('PruefErgebnis').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Abgesendet').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Produkt').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('FibuAusgegeben_').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('FuerKunde').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('NachuntersuchNr').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('WennDannTabNr').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('TempSnr').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ABSent').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('StatusLabor').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('FuerKundeZ1').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('FuerKundeZ2').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ZusatzPB4KundNr').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Genehmigt').AsInteger,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('TerminDat').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('UnterschriftNr').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Akkreditiert').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Unterauftrag').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('UnterauftragWer').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Beginn_Wer').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('Ende_Wer').AsInteger,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('Ende_Datum').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('Beurteilung').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('ErfassKz').AsInteger,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('Beginn_Datum').AsString),
                                 // Das Felder Abschluss-Datum ist nicht im Ergebnis der Abfrage.
                                 // Ist an dieser Stelle aber nicht unbedingt notwendig. (Stand 10.07.2025)
                                 MinDateTime, // fProbeData.qrProbenAnalyse.FieldByName('Abschluss_Datum').AsDatetime,
                                 fProbeData.qrProbenAnalyse.FieldByName('Beginn_Zeit').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('Ende_Zeit').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('KundenAuftrag').AsString,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('VersandDatum').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('Historie').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Genehmigt').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Wer').AsInteger,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Datum').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('PBGenehmigung_Zeit').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_Status').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_WerIn').AsInteger,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_DatumIn').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_ZeitIn').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_WerAus').AsInteger,
                                 TConvertDatum.StaticDateStringToDate(fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_DatumAus').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('PiInLabor_ZeitAus').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('StandardTextVerwenden').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('POA').AsLargeInt,
                                 fProbeData.qrProbenAnalyse.FieldByName('PruefauftragKategorie').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr1').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr2').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr3').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr4').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('ErgebnisTextNr5').AsInteger,
                                 // Das Felder PI_Lfd ist nicht im Ergebnis der Abfrage.
                                 // Ist an dieser Stelle aber nicht unbedingt notwendig. (Stand 10.07.2025)
                                 0, // fProbeData.qrProbenAnalyse.FieldByName('PI_Lfd,').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('PbKorrNr').AsInteger,
                                 fProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('HoneytraceBatch').AsString,
                                 // Die Felder AnalyseName,KundeName und PB_PDF sind nicht im Ergebnis der Abfrage.
                                 // Sie sind an dieser Stelle aber nicht unbedingt notwendig. (Stand 10.07.2025)
                                 '', // AnalyseName
                                 fProbeData.qrProbenAnalyse.FieldByName('KundeNr').AsInteger,
                                 '', // KundeName
                                 nil, // PB_PDF: TStream
                                 fProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger
                                 );
      end else
      begin
        mProbenAnalysPtr.PI := aPI;
//        FuellleProbenAnalysePrim(mProbenAnalysPtr,
//                                 aPI,
//
//                                 );

//        FuellleProbenAnalysePrim(aPI,
//                                 mProbenAnalysPtr.ULfd,
//                                 mProbenAnalysPtr.PA,
//                                 mProbenAnalysPtr.HoneytraceModus,
//                                 '', // PI_PA_Bemerkung
//                                 mProbenAnalysPtr.PB,
//                                 mProbenAnalysPtr.PbVersion,
//                                 mProbenAnalysPtr.AngelegtVon,
//                                 mProbenAnalysPtr.HoneytraceID,
//                                 mProbenAnalysPtr.PB_PDF_Name,
//                                 mProbenAnalysPtr.PDF_DB_ID,
//                                 mProbenAnalysPtr);
      end;

//      then mProbenAnalysPtr.PIPABemerkung := ProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString
//      else mProbenAnalysPtr.PIPABemerkung := '';


//    aProbenAnalyse.PbVersion := TProbenAnalyse.StaticGetVersion(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString);
//    aProbenAnalyse.AngelegtVon := fProbeData.qrProbenAnalyse.FieldByName('AngelegtVon').AsString;
//    aProbenAnalyse.HoneytraceID := fProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsString;
//    aProbenAnalyse.HoneytraceJsonName := fProbeData.qrProbenAnalyse.FieldByName('HoneytraceJsonName').AsString;
//    aProbenAnalyse.PB_PDF_Name := fProbeData.qrProbenAnalyse.FieldByName('PB_PDF_Name').AsString;

      mRefresh := mRefresh or mNeuerSatz;
    end;//for
  except
    on E: Exception
    do raise ELadisException.Create('TProbeManager.InitFromDB'+#10#13+E.Message);
  end;

  if mRefresh
  then LadeProbenAnalysen(aPI,
                          [], (* Keine PDF- oder Json-Daten laden *)
                          [THoneytraceActive.htaAktiv]
                           );
end;

procedure TProbeManager.InitFromListe(aProbenAnalyseListe, aQuellProbenAnalyseListe: TProbenAnalysenListe; aPI: int64);
var
  i,mIndex: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mSuchListe: TProbenAnalysenListe;
begin
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    for I := 0 to aQuellProbenAnalyseListe.Count - 1
    do begin
      mProbenAnalysPtr := TProbenAnalyse(aQuellProbenAnalyseListe[i]);

      mSuchListe.Clear;
      if aProbenAnalyseListe.FindAnalysePI_Ulfd(aPI,
                                                mProbenAnalysPtr.ULfd,
                                                mSuchListe)
      then begin
        mIndex := aProbenAnalyseListe.IndexOf(TProbenAnalyse(mSuchListe.First));

        if(mIndex > -1)
        then begin
          aProbenAnalyseListe[mIndex].HoneytraceModus := mProbenAnalysPtr.HoneytraceModus;
          { TODO -cmProbenAnalysPtr.PA_BemerkungAktiv : aProbenAnalyseListe[mIndex].PA_BemerkungAktiv }
          //aProbenAnalyseListe[mIndex].PA_BemerkungAktiv := mProbenAnalysPtr.PA_BemerkungAktiv;
        end;//if
      end;//if
    end;//for
  finally
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.InitProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
var
  i: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mRefresh,
  mNeuerSatz: Boolean;
begin
  mRefresh := false;
  LadeProbenAnalysen(aPI,
                     [] (* Keine PDF- oder Json-Datne laden*),
                     [THoneytraceActive.htaAktiv] );
  for I := 0 to aProbenAnalyseListe.Count - 1
  do begin
    mProbenAnalysPtr := TProbenAnalyse(aProbenAnalyseListe[i]);
    mProbenAnalysPtr.HoneytraceModus := HoneytraceModus(  aPI,
                                                          mProbenAnalysPtr.ULfd,
                                                          aKundeNr,
                                                          mProbenAnalysPtr.PA,
                                                          mProbenAnalysPtr.PA_Bemerkung,
                                                          mProbenAnalysPtr.PIPABemerkung,
                                                          mProbenAnalysPtr.TerminZeit,
                                                          mProbenAnalysPtr.AngelegtVon,
                                                          mProbenAnalysPtr.PB_PDF_Name,
                                                          IntToStr(mProbenAnalysPtr.PB),
                                                          mProbenAnalysPtr.PDF_DB_ID,
                                                          mProbenAnalysPtr.HoneytraceModus,
                                                          mProbenAnalysPtr.isActive,
                                                          mProbenAnalysPtr.Gesamtergebnis,
                                                          mProbenAnalysPtr.AnalyseAsInt,
                                                          mProbenAnalysPtr.Status,
                                                          mProbenAnalysPtr.PruefErgebnis,
                                                          mProbenAnalysPtr.Abgesendet,
                                                          mProbenAnalysPtr.Produkt,
                                                          mProbenAnalysPtr.FibuAusgegeben,
                                                          mProbenAnalysPtr.FuerKunde,
                                                          mProbenAnalysPtr.NachuntersuchNr,
                                                          mProbenAnalysPtr.WennDannTabNr,
                                                          mProbenAnalysPtr.TempSnr,
                                                          mProbenAnalysPtr.ABSent,
                                                          mProbenAnalysPtr.StatusLabor,
                                                          mProbenAnalysPtr.FuerKundeZ1,
                                                          mProbenAnalysPtr.FuerKundeZ2,
                                                          mProbenAnalysPtr.ZusatzPB4KundNr,
                                                          mProbenAnalysPtr.Genehmigt,
                                                          mProbenAnalysPtr.TerminDatum,
                                                          mProbenAnalysPtr.UnterschriftNr,
                                                          mProbenAnalysPtr.Akkreditiert,
                                                          mProbenAnalysPtr.Unterauftrag,
                                                          mProbenAnalysPtr.UnterauftragWer,
                                                          mProbenAnalysPtr.BeginnWer,
                                                          mProbenAnalysPtr.EndeWer,
                                                          mProbenAnalysPtr.EndeDatum,
                                                          mProbenAnalysPtr.Beurteilung,
                                                          mProbenAnalysPtr.ErfassKz,
                                                          mProbenAnalysPtr.BeginnDatum,
                                                          mProbenAnalysPtr.AbschlussDatum,
                                                          mProbenAnalysPtr.BeginnZeit,
                                                          mProbenAnalysPtr.Ende_Zeit,
                                                          mProbenAnalysPtr.KundenAuftrag,
                                                          mProbenAnalysPtr.VersandDatum,
                                                          mProbenAnalysPtr.Historie,
                                                          mProbenAnalysPtr.PBGenehmigung_Genehmigt,
                                                          mProbenAnalysPtr.PBGenehmigung_Wer,
                                                          mProbenAnalysPtr.PBGenehmigung_Datum,
                                                          mProbenAnalysPtr.PBGenehmigung_Zeit,
                                                          mProbenAnalysPtr.PiInLabor_Status,
                                                          mProbenAnalysPtr.PiInLabor_WerIn,
                                                          mProbenAnalysPtr.PiInLabor_DatumIn,
                                                          mProbenAnalysPtr.PiInLabor_ZeitIn,
                                                          mProbenAnalysPtr.PiInLabor_WerAus,
                                                          mProbenAnalysPtr.PiInLabor_DatumAus,
                                                          mProbenAnalysPtr.PiInLabor_ZeitAus,
                                                          mProbenAnalysPtr.StandardTextVerwenden,
                                                          mProbenAnalysPtr.POA,
                                                          mProbenAnalysPtr.PruefauftragKategorie,
                                                          mProbenAnalysPtr.ErgebnisTextNr[1],
                                                          mProbenAnalysPtr.ErgebnisTextNr[2],
                                                          mProbenAnalysPtr.ErgebnisTextNr[3],
                                                          mProbenAnalysPtr.ErgebnisTextNr[4],
                                                          mProbenAnalysPtr.ErgebnisTextNr[5],
                                                          mProbenAnalysPtr.PI_Lfd,
                                                          mNeuerSatz
                                                        );
    mRefresh := mRefresh or mNeuerSatz;
// TODO -cHoneytrace: DB-ProbenAnalyse anlegeb oder ändern
//  if fKundeEx.isHoneytrace(KuSatz.Nummer)
//  and fAnalysDB.isHoneytrace(mProbenAnalysPtr.AnalyseAsInt)
//  then begin
//    if not fProbeManager.ProbeData.qrProbenAnalyse.Locate('Ulfd',mProbenAnalysPtr.ULfd,[])
//    then begin
//      fProbeManager.ProbeData.IU_ProbenAnalyse(fPI64,
//                                               mProbenAnalysPtr.ULfd,
//                                               true //Honeytrace
//                                               );
//      mProbenAnalysPtr.Honeytrace := true;
//      mRefresh := true;
//    end
//    else mProbenAnalysPtr.Honeytrace := (fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger = 1);
//  end; //if
  end;//for

  if mRefresh
  then LadeProbenAnalysen(aPI,
                          [] (* Keine PDF- oder Json-Daten laden *),
                          [THoneytraceActive.htaAktiv]
                          );
end;

function TProbeManager.IstGenehmigt(aPI: int64; aUlfd: Integer; const aPB: string): Boolean;
var
  mVersion: TVersion;
  mCmpPB: Int64;
  mGefunden: Boolean;
  mFehler: TStringlist;
begin
  result := false;
  mGefunden := false;
  mFehler:= TStringlist.Create;
  mVersion:= TVersion.Create;
  try
    mVersion.PbVersion := TProbenAnalyse.StaticGetVersion(aPB);
    if SyncData.LadePerPruefberichtNr(TProbenAnalyse.StaticGetPB(aPB),mVersion.PbVersionInt)
    then begin
      mGefunden := true;
      if(SyncData.qrAuftraege.FieldByName('PiNr').AsLargeInt = aPI)
      and(SyncData.qrAuftraege.FieldByName('P_ULfd').AsInteger = aUlfd)
      then begin
        result := (SyncData.qrAuftraege.FieldByname('Status').AsInteger = 1);
      //  exit;
      end;//if
      mFehler.Add('');
      mFehler.Add(Format('Beim Laden mit PB-Nr "%s" wurde PI%s mit Ulfd %d in der DB gefunden.',
                         [aPB,
                          SyncData.qrAuftraege.FieldByName('PiNr').AsString,
                          SyncData.qrAuftraege.FieldByName('P_ULfd').AsInteger
                         ]));
      mFehler.Add(Format('PI%s und Ulfd %d wären korrekt.', [IntToStr(aPI), aUlfd]));
      mFehler.Add('');
    end;//if

    if SyncData.LadePerUlfd(aPI,aUlfd)
    then begin
      mGefunden := true;
      mCmpPB := TProbenAnalyse.StaticGetPB(aPB);
      if(   (mCmpPB = SyncData.qrAuftraege.FieldByname('PbNr').AsLargeInt)
         and(mVersion.PbVersionInt = SyncData.qrAuftraege.FieldByname('PbKorrNr').AsInteger))
      then begin
        result := (SyncData.qrAuftraege.FieldByname('Status').AsInteger = 1);
        exit;
      end;//if
      mFehler.Add(Format('Beim Laden mit PI "%s" und Ulfd %d wurde PB "%s" in der DB gefunden',
                        [IntToStr(aPI),
                         aUlfd,
                         SyncData.qrAuftraege.FieldByName('PbNr').AsString]));
      mFehler.Add(Format('PB "%S" wäre korrekt.', [aPB]));
      mFehler.Add('');
    end;


    if not mGefunden
    then begin
      mFehler.Add('');
      mFehler.Add('Der Datensatz zum Prüfen der Genehmigung existiert nicht in der DB-View "wpbverlauf_v"');
      mFehler.Add(Format('Weder mit den Parametern PI = %s Ulfd = %d noch mit dem Parameter PB = %s konnte ein Datensatz gefunden werden!',[IntToStr(aPI),aUlfd,aPB]));
      mFehler.Add('');
    end;//if

    mFehler.Insert(0,'Fehler beim Prüfen der Genehmigung!');
    mFehler.Add(cMeldenBeiIT);
    mFehler.Add('TProbeManager.IstGenehmigt');
    raise EGenehmigung.Create(mFehler.Text);
  finally
    mFehler.Free;
    mVersion.Free;
  end;
end;

procedure TProbeManager.LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
var
  mIndex: integer;
  mPruefSatz: TPruefsatz;
  mPtrProbe: TProbe;
  I: Integer;
begin
  if not ProbenListe.FindFirst(aPI, mPtrProbe)
  then begin
    if not ProbenListe.AddEineProbe(aPI)
    then begin
      SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
      exit;
    end;
    mPtrProbe := ProbenListe.Last;
  end;

  if(aUlfd <= 0)
  then begin
    for I := 1 to MaxPruefAuftrag
    do LadeEinenPruefauftragPrim(aPI,i);
  end
  else LadeEinenPruefauftragPrim(aPI,aULfd);
end;

procedure TProbeManager.LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
var
  mIndex: integer;
  mPruefSatz: TPruefsatz;
  I: Integer;
begin
  mPruefSatz := PruefsatzListe.FindPI_Ulfd(aPI, aULfd);
  if(not Assigned(mPruefSatz))
  then begin
    //  Speicher wird für mPrüfAufsatz in AddEinenPrüfauftrag angefordert.
    if not PruefsatzListe.AddEinenPruefauftrag(aPI, aUlfd, mPruefSatz)
    then begin
      SendMessage(MsgWin, cOnPruefauftragNichtGefunden, Integer(PChar(aPI)), 0);
      exit;
    end;
    PruefsatzToMemTable(mPruefSatz);
  end
  else PruefsatzToMemTable(mPruefSatz);
end;

procedure TProbeManager.LadeEinePIausLadis(aPI: int64; aVonPA, aBisPA: integer; aUpdateMode, aMitProtokoll: Boolean);
var
  mPb64 : int64;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
  mPiStr,mPbStr,mPruefKey: string;
  mPruefsatz: TPruefsatz;
  mLadisPruefSatz: PruefType;
  mPaSatzNr,I:Integer;
  mVersion: TVersion;
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
  mPiDat: integer;
  mPiDatum: TDateTime;
  mFaktuSatz : TFaktuTyp;
begin
  mVersion:= TVersion.Create;
  FillChar(mLadisAnalyse,SizeOf(mLadisAnalyse),0);
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  mProbe:= TProbe.Create;
  mFaktuSatz := TFaktuTyp.Create;

  if aMitProtokoll
  then fICheckProtokoll := CreateFaktuCheckProtokoll();

  try
    mPiStr := IntToStr(aPI);
    mPiDat := TProbe.StaticExtractPiDat(mPiStr);
    mPiDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);

    if not mProbe.LoadProbe(mPiStr)
    then exit;

    mLadisProbe := mProbe.LadisProbe;
    for I := 1 to Length(mLadisProbe.PruefAuftrag)
    do begin
      mPruefKey := GetPruefKey(mLadisProbe.PIDat,
                               mLadisProbe.PILfd,
                               i);

      mPruefsatz:= TPruefsatz.CreateSimple;
      try
        if not mPruefsatz.LoadPruefsatz(mPruefKey)
        then Continue;

        if(mLadisProbe.PruefAuftrag[i].Art > 0)
  //      and(mLadisProbe.PruefAuftrag[i].PaNr > 0))
        then begin
          if not mAnalyse.LoadAnalyse(mLadisProbe.PruefAuftrag[i].Art,
                                      false // Ganze Analysen-Nr zum laden verwenden
                                     )
          then Continue;

          if(        (aVonPA > 0)and(aBisPA > 0)
             and not (InRange(mPruefSatz.LadisPruefsatz.PaNr,aVonPA,aBisPA))
             )
          then Continue;

          mLadisPruefSatz := mPruefsatz.LadisPruefsatz;
          mLadisAnalyse := mAnalyse.LadisAnalyse;

          // mtProbenAnalyse
          if (not ProbeData.mtProbenAnalyse.Locate('PI;Ulfd',VarArrayOf([aPI,i]),[]))
          and not aUpdateMode
          then ProbeData.mtProbenAnalyse.Append()
          else ProbeData.mtProbenAnalyse.Edit();

          ProbeData.mtProbenAnalyse['PI'] := aPI;
          ProbeData.mtProbenAnalyse['AnalyseNr'] := mLadisProbe.PruefAuftrag[i].Art;
          ProbeData.mtProbenAnalyse['Ulfd'] := i;
          ProbeData.mtProbenAnalyse['Analysename'] := Strip(mLadisAnalyse.Oberbegriff);
          ProbeData.mtProbenAnalyse['PA'] := mLadisProbe.PruefAuftrag[i].PaNr;
          ProbeData.mtProbenAnalyse['NeuePA'] := mLadisProbe.PruefAuftrag[i].PaNr;
          ProbeData.mtProbenAnalyse['PAausPruef'] := mLadisPruefSatz.PaNr;
          ProbeData.mtProbenAnalyse['VersionNr'] := mLadisPruefSatz.PbKorrNr;
          ProbeData.mtProbenAnalyse['PruefPIdatum'] := TConvertDatum.StaticIntDateToDateTime(mLadisPruefSatz.PiDat);
          ProbeData.mtProbenAnalyse['PruefPBdatum'] := TConvertDatum.StaticIntDateToDateTime(mLadisPruefSatz.PbDat);
          ProbeData.mtProbenAnalyse['ProbePIdatum'] := TConvertDatum.StaticIntDateToDateTime(mLadisProbe.PIDat);

          if ((mLadisProbe.PruefAuftrag[i].PaNr > 0)and(mFaktuSatz.LadeFaktuSatzPA(mLadisProbe.PruefAuftrag[i].PaNr)))
          or ((mLadisPruefSatz.PaNr > 0) and mFaktuSatz.LadeFaktuSatzPA(mLadisPruefSatz.PaNr))
          then begin
            ProbeData.mtProbenAnalyse['FaktuPiDatum'] := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.LadisLafaktuSatz.PiDat);
            ProbeData.mtProbenAnalyse['FaktuPaDatum'] := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.LadisLafaktuSatz.PaDat);
            ProbeData.mtProbenAnalyse['FaktuDatum'] := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.LadisLafaktuSatz.FaktuDat);
            ProbeData.mtProbenAnalyse['PAausFaktu'] := mFaktuSatz.LadisLafaktuSatz.PaNr;
          end;//if

          if(not aUpdateMode)
          then ProbeData.mtProbenAnalyse['Select'] := 0;

          mPbStr := TPruefsatz.StaticGetPB(mLadisProbe.PruefAuftrag[i].PBDat,
                                           mLadisProbe.PruefAuftrag[i].PBLfd,
                                           0 // Versions-Nr
                                          );
          TryStrToInt64(mPbStr,mPb64);
          ProbeData.mtProbenAnalyse['PB'] := mPb64;
          ProbeData.mtProbenAnalyse['PBmitVersionsNr']:= TPruefsatz.StaticGetPB(mLadisPruefSatz);

          mPaSatzNr := FaktuVz.ReadInt(mLadisPruefSatz.PaNr);
          if (mPaSatzNr = 0)
          then begin
            ProbeData.mtProbenAnalyse['Exists'] := Integer(TPaPruefStatus.ExistiertNicht);

            if aMitProtokoll
            then fICheckProtokoll.AddFehlerEintrag(Format('PI%s Analyse-Name %s Analyse-Nr. %d Ulfd %d -> PA %d existiert nicht ',
                                                          [mPiStr,
                                                           ProbeData.mtProbenAnalyse.FieldByName('Analysename').AsString,
                                                           ProbeData.mtProbenAnalyse.FieldByName('AnalyseNr').AsInteger,
                                                           ProbeData.mtProbenAnalyse.FieldByName('Ulfd').AsInteger,
                                                           mLadisPruefSatz.PaNr]));
          end
          else ProbeData.mtProbenAnalyse['Exists'] := Integer(TPaPruefStatus.Existiert);

          ProbeData.mtProbenAnalyse.Post;
        end;//if
      finally
        mPruefsatz.Free;
      end;
    end;//for
  finally
    mFaktuSatz.Free;
    mAnalyse.Free;
    mVersion.Free;
    mProbe.Free;
  end;
end;

procedure TProbeManager.LadeEineProbe(const aPI: string);
begin
  if ProbenListe.AddEineProbe(aPI)
  then begin

  end
  else SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
end;

/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
procedure TProbeManager.LadePIausLadis(aVonPI, aBisPI: int64; aVonPA, aBisPA: integer; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean);
const
  cMaxProben = 1000;
var
  mAktuellePI,
  mPb64, mBisPI: int64;
  mAnzahlTage: Double;
  mPiDat: integer;
  mHeute,
  mPiDatum,
  mPiVonDatum,
  mPiBisDatum: TDateTime;
  mLetzteLfd,
  mBisPI_LetzteLfd,mAnzahl : integer;
  mPiStr,mVonPiStr,mBisPiStr:string;
begin
  ProbeData.mtProbenAnalyse.DisableControls;

  if (aEmptyDatasets)
  then begin
    ProbeData.mtProbenAnalyse.Close;
    ProbeData.mtProbenAnalyse.CreateDataSet;
  end; //if

  mHeute := now();
  // Von PI
  mPiStr := IntToStr(aVonPI);
  mVonPiStr := mPiStr;
  mPiDat := TProbe.StaticExtractPiDat(mPiStr);
  mPiVonDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);
  // Bis PI
  mPiStr := IntToStr(aBisPI);
  mBisPiStr := mPiStr;
  mPiDat := TProbe.StaticExtractPiDat(mPiStr);
  mPiBisDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);
  // Im Moment ist die maximale pro Mann Zahl, die täglich anfällt, weit unter 1000.
  mLetzteLfd := 1000; // TProbe.StaticExtractPiLfd(mPiStr);
  mBisPI_LetzteLfd := Min(TProbe.StaticExtractPiLfd(mPiStr),1000);
  TryStrToInt64(mPiStr,mBisPI);

  mAnzahlTage := DaySpan(mPiVonDatum,mPiBisDatum) + 1;
  mAnzahl := cMaxProben;

  if aMitProtokoll
  then begin
    if not Assigned(fICheckProtokoll)
    then fICheckProtokoll := CreateFaktuCheckProtokoll();

    fICheckProtokoll.ShowSMTP_Error := false;
    fICheckProtokoll.ProtokollStart;
    fICheckProtokoll.AddProtokollEintrag(Format('PA von PI%s bis PI%s werden geprüft',[mVonPiStr,mBisPiStr]));
  end;//if

  try
    mAktuellePI := aVonPI;
    while(mAktuellePI <= mBisPI)
    do begin
      try
        LadeEinePIausLadis(mAktuellePI,
                           aVonPA,
                           aBisPA,
                           aUpdateMode,
                           aMitProtokoll);
      finally
        mPiStr := IntToStr(mAktuellePI);
        if(TProbe.StaticExtractPiLfd(mPiStr) >= mLetzteLfd)
        then begin
          mPiDat := TProbe.StaticExtractPiDat(mPiStr);
          mPiDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);
          mPiDatum := IncDay(mPiDatum);
          mPiDat := DatumVali(FormatDateTime('dd.mm.yyyy', mPiDatum));
          mPiStr := GetPiKey(mPiDat, 1);
          TryStrToInt64(mPiStr,mAktuellePi);
        end
        else Inc(mAktuellePI);
      end;
    end;//while
  finally
    ProbeData.mtProbenAnalyse.Filtered := false;
    ProbeData.mtProbenAnalyse.EnableControls;

    if aMitProtokoll
    then begin
      if (fICheckProtokoll.FehlerListe.Count <= 1)
      then fICheckProtokoll.AddProtokollEintrag('Alle PA sind vorhanden!');

      fICheckProtokoll.ProtokollEnde;
    end;//if
  end;
end;

procedure TProbeManager.LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
var
  mPIStr: string;
  I: Integer;
  mLadisProbe: ProbenType;
  mMonatJahrListe: TNummernListe;
begin
  ProbenListe.Clear;
  mMonatJahrListe := TNummernListe.Create;
  LadisDB.mtProbe.DisableControls;
  LadisDB.mtProbe.ReadOnly := False;
  try
    for I := 1 to 12
    do begin
      mPIStr := Copy(IntToStr(aJahr), 3, 2);
      mPIStr := mPIStr + JclStrings.StrPadLeft(IntToStr(I), 2, '0');
      mPIStr := mPIStr + '010001';
      FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
      mLadisProbe.PIDat := TProbe.StaticExtractPiDat(mPIStr);
      mMonatJahrListe.Add(GetMJausDat(mLadisProbe.PIDat));
    end; // for

    if (mMonatJahrListe.Count > 0)
    then begin
      ProbenListe.FuelleAusArchiv(mMonatJahrListe);

      for I := 0 to ProbenListe.Count - 1
      do LadisDB.IU_Probe(ProbenListe[I]);
    end;

    aDatasource.Dataset := LadisDB.mtProbe;
    LadisDB.mtProbe.ReadOnly := true;
    LadisDB.mtProbe.EnableControls;
  finally
    mMonatJahrListe.Free;
  end;
end;

procedure TProbeManager.LadeProbenAnalysen(aPI: int64; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive);
begin
  fProbeData.LadeProbenAnalysePI(aPI,
                                 aProbenAnalyseFields,
                                 aHoneytraceStatus
                                 );
end;

/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
procedure TProbeManager.LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
var
  i : integer;
  mCmpJahr: Integer;
  mProgressbarData: TProgressbarHelper;
  mModuloWert : integer;
  mOrgFilterStatus : Boolean;
begin
  Abbruch := false;
  mOrgFilterStatus := LadisDB.mtPruef.Filtered;
  PruefsatzListe.Abbruch := false;
  PruefsatzListe.onAbbruch := aAbbruchFn;
  PruefsatzListe.NurLaufende := aNurLaufende;
  ProbenListe.Abbruch := false;
  ProbenListe.onAbbruch := aAbbruchFn;
  ProbenListe.NurLaufende := aNurLaufende;
  ProbenListe.Clear;
  ProbenListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(ProbenListe.Count = 0)
  then begin
    LadisMessage('Keine Proben gefunden');
    exit;
  end;

  PruefsatzListe.Clear;
  PruefsatzListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(PruefsatzListe.Count = 0)
  then begin
    LadisMessage('Keine Prüfaufträge gefunden');
    exit;
  end;

  mProgressbarData:= TProgressbarHelper.Create(Integer(self), aAbbruchFn);
  try
    mProgressbarData.Info := 'Lade Prüf-Aufträge';
    mProgressbarData.UntenText := '';
    mProgressbarData.Max := PruefsatzListe.count;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarData));

    LadisDB.mtPruef.LogChanges := false;
    LadisDB.mtPruef.DisableControls;
    LadisDB.mtPruef.Filtered := False;

    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    mModuloWert := Max(1, (PruefsatzListe.count-1) div 100);
    mProgressbarData.StepCount := mModuloWert;

    for I := 0 to PruefsatzListe.count-1
    do begin
      if Abbruch
      then exit;

      mProgressbarData.UntenText := Format('%d/%d',[i+1,PruefsatzListe.count]);
      PruefsatzToMemTable(PruefsatzListe[i]);

      if(i mod mModuloWert = 0)
      then begin
        PostMessage(MsgWin,cOnPruefsatzInMemTable,0,0);
        Application.ProcessMessages;
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));
      end; //if
    end; //for
    LadisDB.mtPruef.LogChanges := true;
    LadisDB.mtPruef.Filtered := mOrgFilterStatus;
    LadisDB.mtPruef.First;
    LadisDB.mtPruef.EnableControls;
  finally
    mProgressbarData.Info := '';
    mProgressbarData.UntenText := '';
    PostMessage(MsgWin,cOnPruefsatzInMemTable,Integer(TProgressbarAction.pbaEnd),0);
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
    Application.ProcessMessages;
    mProgressbarData.Free;
  end;
end;

procedure TProbeManager.LoeschePA_ID(aID: Integer);
begin
  fProbeData.LoeschePA_ID(aID);
end;

procedure TProbeManager.LoeschePA_Nr(aPA_Nr: Integer);
begin
  fProbeData.LoeschePA_Nr(aPA_Nr);
end;

procedure TProbeManager.LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
begin
  fProbeData.LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID);
end;

procedure TProbeManager.onDestroyFehlerForm(aSender: TObject);
begin
  fInfoForm := nil;
end;

function TProbeManager.PAaendern(aNeuPA: Integer; aInfo: TStringList; aPI: int64; aULfd: TStringList): Boolean;
var
  i,k,mKundeNr,mUlfd:integer;
  mNr, mSatzNrFaktuVz: integer;
  mFaktuSatz : FaktuType;
  mEvalData: TEvalData;
  mPruefSatz: PruefType;
  mProbe: TProbe;
  mPiStr: string;
  mLadisProbe: ProbenType;
begin
  result := false;
  if(aULfd.Count <= 0)
  then begin
    aInfo.Add('Keine Proben-Analysen zum Setzen einer PA vorhanden!');
    exit;
  end;//if

  mProbe:= TProbe.Create;
  try
    try
      mPiStr := IntToStr(aPI);
      if not mProbe.LoadProbe(mPiStr)
      then begin
        aInfo.Add(Format('Konnte PI%s nicht finden!',[mPiStr]));
        exit;
      end;//if

      mLadisProbe := mProbe.LadisProbe;
      mNr := aNeuPA;
      mKundeNr:=0;

      for I := 0 to aUlfd.Count-1
      do begin
        TryStrToInt(aUlfd[i],mUlfd);
        if not Math.InRange(mUlfd, 1, Length(mLadisProbe.PruefAuftrag))
        then Continue;

        if(mLadisProbe.PruefAuftrag[mUlfd].Art>0)
        then begin
          k := GetKuNrFuerAuftrag(mUlfd,mLadisProbe);
          if mKundeNr = 0
          then mKundeNr := k;     // 1. Kundeneintrag suchen

          if(mKundeNr <> k)
          then begin
            aInfo.Add('Fehler bei mehrfachen Kunden');
            aInfo.Add('Das Setzen einer PA-Nummer funktioniert bei gesplitteten Aufträgen');
            aInfo.Add('nur innerhalb eines Kunden. Einen Bereich für einen Kunden auswählen');
            aInfo.Add('und dann diese Funktion erneut anwählen!');
            exit;
          end;//if
        end;//if
      end;//for

      if (mNr=0)
      then mSatzNrFaktuVz:=0
      else mSatzNrFaktuVz:=FaktuVz.ReadInt(mNr);

      if (mSatzNrFaktuVz>0)
      then begin
        fSeek(fFaktu,mSatzNrFaktuVz);
        fRead(fFaktu,mFaktuSatz);

        if (mFaktuSatz.KuNr <> mKundeNr)
        then begin
          aInfo.Add(Format('Die PA-Nr. %s ist dem Kunden mit der Nr. %s zugeordnet.', [Stri(mNr),Stri(mFaktuSatz.KuNr)]));
          exit;
        end;

        if (mFaktuSatz.PiDat <> mLadisProbe.PIDat)
        then aInfo.Add(Format('Achtung! Das Datum zur PA-Nr. %s ist %s nicht %s !',[Stri(mNr),DatumStri(mFaktuSatz.PiDat),DatumStri(mLadisProbe.PiDat)]));
      end
      else if (mNr>0)
      then FaktuAnlegen(mNr,mKundeNr,mLadisProbe.PiDat);

      // Speicher wird in TMain.OnEvalDB_Call freigegeben
      mEvalData := TEvalData.Create;
      try
        for i:=0 to aULfd.Count-1
        do begin
          TryStrToInt(aUlfd[i],mUlfd);
          if not Math.InRange(mUlfd, 1, Length(mLadisProbe.PruefAuftrag))
          then Continue;

          if (mLadisProbe.PruefAuftrag[mUlfd].Art>0)
          then begin
            //sn:=PruefVZ.ReadStr(GetPruefKey(aLadisProbe.PiDat,aLadisProbe.PiLfd,i));
            if (mLadisProbe.Abgeschlossen=1)
            then mSatzNrFaktuVz:=ArPruefVZ.ReadStr(GetPruefKey(mLadisProbe.PiDat,mLadisProbe.PiLfd,mUlfd))
            else mSatzNrFaktuVz:=PruefVZ.ReadStr(GetPruefKey(mLadisProbe.PiDat,mLadisProbe.PiLfd,mUlfd));

            if mSatzNrFaktuVz>0
            then begin
              if (mLadisProbe.Abgeschlossen=1)
              then begin
                fSeek(fArPruef,mSatzNrFaktuVz);
                fRead(fArPruef,mPruefSatz);
                mPruefSatz.PaNr:=mNr;
                fSeek(fArPruef,mSatzNrFaktuVz);
                fWrite(fArPruef,mPruefSatz);
                mLadisProbe.PruefAuftrag[mUlfd].PaNr:=mNr;
    //            if Assigned(FUniLabSql) then
    //            begin
    //              mPiKey := GetPiKey(PSatz.PIDat,PSatz.PiLfd);
    //              FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey,PSatz.ULfd) ,PSatz.PaNr);
    //            end;
              end
              else begin
                fSeek(fPruef,mSatzNrFaktuVz);
                fRead(fPruef,mPruefSatz);
                mPruefSatz.PaNr:=mNr;
                fSeek(fPruef,mSatzNrFaktuVz);
                fWrite(fPruef,mPruefSatz);
                mLadisProbe.PruefAuftrag[mUlfd].PaNr:=mNr;
    //            if Assigned(FUniLabSql) then
    //            begin
    //              mPiKey := GetPiKey(PSatz.PIDat,PSatz.PiLfd);
    //              FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey,PSatz.ULfd) ,PSatz.PaNr);
    //            end;
              end;//if
              TEvalDB.AddPruefsatz(mPruefSatz, mEvalData.PruefListe, TAktion.akKeine, Trim(Strip(Zugriff.Vorname)+' '+Strip(Zugriff.Nachname)));
            end;//if
          end;//if
        end;//for

        if (mEvalData.PruefListe.Count > 0)
        then begin
          mEvalData.Probe.LadisProbe := mLadisProbe;
          // PostMessage sendet die Daten "mEvalaLadisProbe" für die Synchronisation der DB
          PostMessage(Application.MainFormHandle,
                      cOnEvalDB_Call,
                      Integer(mEvalData),
                      Integer(cEvalDataFreeMem));
        end;//if
      finally
//        mEvalData.Free;
      end;

      if (mLadisProbe.Abgeschlossen=1)
      then SaveArProbe(mProbe.SatzNr,mLadisProbe)
      else SaveProbe(mProbe.SatzNr,mLadisProbe);

      result := true;
    except
      on E:Exception
      do raise ELadisException.Create('TProbeManager.PAaendern'+#13#10+E.Message);
    end;
  finally
    mProbe.Free;
  end;
end;

procedure TProbeManager.PaInfo(aVonPA, aBisPA: integer; aEmptyDataset: Boolean = true);
var
  mFaktuSatz: TFaktuTyp;
  s: string;
  mVonPI, mBisPI: Int64;
  mPiListe: TStringList;
  I: Integer;
  mProbe: TProbe;
begin
  if(aVonPA < 1)or(aBisPA < 1)
  then exit;

  mPiListe:= TStringList.Create;
  mFaktuSatz := TFaktuTyp.Create();
  mProbe:= TProbe.Create;
  try
    mPiListe.Sorted := true;
    mPiListe.Duplicates := TDuplicates.dupIgnore;

    if(aBisPA < aVonPA)
    then raise Exception.Create('Bis PA ist größer als Von PA');

    for I := aVonPA to aBisPA
    do begin
      if not mFaktuSatz.LadeFaktuSatzPA(i)
      then Continue;

      mPiListe.Add(GetPiKey(mFaktuSatz.LadisLafaktuSatz.PiDat,1));
    end;//for

    if(mPiListe.Count < 0)
    then exit;

    // In mPiListe sind über das Feld mFaktuSatz.LadisLafaktuSatz.PiDat die in Frage kommenden PI sortiert eingetragen.
    // In mPiListe[0] ist also die kleinste und in mPiListe[mPiListe.Count-1] die größte PI.
    // VonPI
    TryStrToInt64(mPiListe[0],mVonPI);
    // BisPI
    s := GetPiKey(TProbe.StaticExtractPiDat(mPiListe[mPiListe.Count-1]),9999);
    TryStrToInt64(s,mBisPI);

    LadePIausLadis(mVonPI,
                   mBisPI,
                   aVonPA,
                   aBisPA,
                   aEmptyDataset,
                   false, // Kein UpdateMode
                   false // Mit Protokoll
                   );

  finally
    mProbe.Free;
    mPiListe.Free;
    mFaktuSatz.Free;
  end;
end;

procedure TProbeManager.PBtoPortal;
var
  mAltIndex: integer;
  mPtrProbe: TProbe;
  mInfo: TStringlist;
  mAnsatz: AnalyseType;
  mDateiname: string;
  mOk: Boolean;
  mPtrPruefSatz: TPruefsatz;
  mFehlerID: Integer;
begin
  LadisDB.mtPruef.DisableControls;
  mInfo:= TStringlist.Create;
  try
    PruefsatzListe.Sort(TPruefsatzListe.TSortUlfd.Create);
    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    mAltIndex := LadisDB.mtPruefID.AsInteger;
    fProbeManagerInfo.FehlerMemData.mtFehler.DisableControls;
    fProbeManagerInfo.FehlerMemData.mtFehler.EmptyDataSet;
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      try
        if(LadisDB.mtPruefOk.AsInteger = 1)
        then begin
          mInfo.Clear;
          mOk := true;
          mDateiname := '';
          //
          if (not ProbenListe.FindFirst(LadisDB.mtPruefPI.AsString,mPtrProbe, true))
          then mInfo.Add(Format('Probe nicht gefunden',[LadisDB.mtPruefPI.AsString]));

          if(mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art <= 0)
          then mInfo.Add(Format('Probe %s --- Analyse mit Lfd-Nr. %d --- Analyse-Nr. nicht vorhanden',
                                  [LadisDB.mtPruefPI.AsString,
                                   LadisDB.mtPruefULfd.AsInteger]));

          GetAnalyseArt(mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,mAnsatz);
          if(mAnsatz.Nummer <> mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art)
          then mInfo.Add(Format('Analyse %d nicht in Arbeitsliste vorhanden!',[mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art]));

          if(not mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].PruefErgebnis in [1..3])
          then mInfo.Add(Format('Probe %s --- Analyse %d mit Lfd-Nr. %d --- Prüf-Ergebnis für PB unzulässig!',
                                  [LadisDB.mtPruefPI.AsString,
                                   mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,
                                   LadisDB.mtPruefULfd.AsInteger]));

          if(LadisDB.mtPruefPbNr.AsLargeInt <= 0)
          then mInfo.Add(Format('Probe %s --- Analyse %d mit Lfd-Nr. %d --- Keine PB-Nummer vorhanden!',
                                  [LadisDB.mtPruefPI.AsString,
                                   mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,
                                   LadisDB.mtPruefULfd.AsInteger]));


          // Wenn nichts in mInfo steht, ist alles ok.
          if(mInfo.Count = 0)
          then begin
            mPtrPruefSatz := PruefsatzListe.FindPI_Ulfd(LadisDB.mtPruefPI.AsString,
                                                     LadisDB.mtPruefULfd.AsInteger,
                                                     true // Ist sortiert
                                                     );
            if(Assigned(mPtrPruefSatz))
            then begin
              mDateiname := LogExportPB2Web(mPtrPruefSatz.LadisPruefsatz,
                                            LadisDB.mtPruefKundeNummer.AsInteger);
              mInfo.Add(Format('Daten in Datei "..\%s" geschrieben',[mDateiname]));
            end else
            begin
              mOk := false;
              mInfo.Add('Prüfsatz nicht in Arbeitsliste vorhanden!');
            end;//if
          end else mOk := false;

          if fProbeManagerInfo.FehlerMemData.mtFehler.Locate('PB',LadisDB.mtPruefPbNr.Text,[])
          then mFehlerID := fProbeManagerInfo.FehlerMemData.mtFehler.FieldByName('ID').AsInteger
          else mFehlerID := 0;

          fProbeManagerInfo.AddFehler(LadisDB.mtPruefPI.AsLargeInt,
                                      LadisDB.mtPruefPbNr.Text,
                                      LadisDB.mtPruefAnalyseart.AsInteger,
                                      LadisDB.mtPruefAnalyseName.AsString,
                                      LadisDB.mtPruefKundeNummer.AsInteger,
                                      LadisDB.mtPruefKundeName1.AsString,
                                      mInfo.Text,
                                      TPath.GetFileName(mDateiname),
                                      mOk,
                                      0, // ProbeRef wird hier nicht gebraucht
                                      LadisDB.mtPruefULfd.AsInteger,
                                      mFehlerID,
                                      fhlProbeManager
                                      );

        end;
      finally
        LadisDB.mtPruef.Next;
      end;
    end;//while

    LadisDB.mtPruef.Locate('ID',mAltIndex,[]);
    fProbeManagerInfo.FehlerMemData.mtFehler.First;
    fProbeManagerInfo.FehlerMemData.mtFehler.EnableControls;

    ShowInfo(nil,'Info --- "PB in Portal"');
  finally
    mInfo.Free;
    LadisDB.mtPruef.EnableControls;
  end;
end;

/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
function TProbeManager.PIexistsLadis: Boolean;
var
  mCountOk: integer;
  mCountNotOk: integer;
  mVonPI: string;
begin
  mCountOk := 0;
  mCountNotOk := 0;
  fICheckProtokoll := TProtokoll.Create( NormDirVz + cPIinLadisSuchen // Ordner
                                        ,'PIs-aus-ProbeEx-in-LadisProbe-suchen' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                        ,150000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' --- Start-PIs aus DB in LadisProbe suchen' // HeaderSuffix,
                                        ,' --- End-PIs aus DB in LadisProbe suchen' // FooterSuffix
                                        ,TEmail.TEmailTyp.ProbenCheck
                                        ,'Fehler bei PIs aus DB in LadisProbe suchen');
  fICheckProtokoll.ShowSMTP_Error := false;
  fICheckProtokoll.ProtokollStart;
  // Alle PIs ab einem bestimmten Datum bis zum aktuellem Datum aus DB laden
  mVonPI := StaticGet_VonPI_LadisProbenCheck;
  if ProbeData.AllePIausDB(mVonPI)
  then begin
    try
      ProbeData.qrAllePIs.First;
      while not ProbeData.qrAllePIs.Eof do
      begin
        try
          try
            if TProbe.StaticPIisValid(ProbeData.qrAllePIs.FieldByName('PI').AsString)
            // Suche die PI in Ladis.
            and not TProbe.StaticProbeExists(ProbeData.qrAllePIs.FieldByName('PI').AsString)
            // PI nicht in Ladis gefunden
            then begin
              Inc(mCountNotOk);
              fICheckProtokoll.AddFehlerEintrag(Format('Konnte Probe mit PI%s nicht in Ladis finden!',[ProbeData.qrAllePIs.FieldByName('PI').AsString]));
            end
            else Inc(mCountOk);
          except
            on E:Exception
            do begin
              fICheckProtokoll.AddFehlerEintrag(Format('Fehler beim Prüfen von PI%s! - '+E.Message,[ProbeData.qrAllePIs.FieldByName('PI').AsString]));
              continue;
            end;
          end;
        finally
          ProbeData.qrAllePIs.Next;
        end;
      end;//while
    except
      on E:Exception
      do fICheckProtokoll.AddFehlerEintrag('TProbeManager.PIexistsLadis-> '+E.Message);
    end;
  end;//if

  fICheckProtokoll.AddProtokollEintrag(Format('Es wurden alle PI ab %s bis heute in Ladis gesucht.',[mVonPI]));

  if(mCountNotOk > 0)
  then fICheckProtokoll.AddProtokollEintrag(Format('Von %d PI konnten %d in Ladis gefunden und %d nicht gefunden werden.',[ProbeData.qrAllePIs.RecordCount,mCountOk,mCountNotOk]))
  else fICheckProtokoll.AddProtokollEintrag(Format('Von %d PI konnten alle in Ladis gefunden werden.',[ProbeData.qrAllePIs.RecordCount]));

  fICheckProtokoll.ProtokollEnde;
end;

function TProbeManager.ProbenAnalyseExistsLadis: Boolean;
var
  mCountOk: integer;
  mCountNotOk: integer;
  mVonPI: string;
  mPruefKey: string;
begin
  mCountOk := 0;
  mCountNotOk := 0;
  fICheckProtokoll := TProtokoll.Create( NormDirVz + cProbenAnalyseninLadisSuchen // Ordner
                                        ,'Proben-Analysen_aus_ProbeEx_in_LadisProbe_suchen' // Dateiname
                                        ,'.prot' // Prot-Datei-Extension
                                        ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                        ,150000 // MaxProtZeilen
                                        ,uqfTag
                                        ,' --- Start-Proben-Analysen aus DB in LadisProbe suchen' // HeaderSuffix,
                                        ,' --- End-Proben-Analysen aus DB in LadisProbe suchen' // FooterSuffix
                                        ,TEmail.TEmailTyp.ProbenCheck
                                        ,'Fehler bei Proben-Analysen aus DB in LadisProbe suchen');
  fICheckProtokoll.ShowSMTP_Error := false;
  fICheckProtokoll.ProtokollStart;
  try
    mVonPI := StaticGet_VonPI_LadisProbenCheck;
    // Alle Proben-Analysen ab einer bestimmten PI bis zum aktuellem Datum aus DB laden
    if ProbeData.AllePollenAnalysenAusDB(mVonPI)
    then begin
      ProbeData.qrAlleProbenAnalysen.First;
      while not ProbeData.qrAlleProbenAnalysen.Eof do
      begin
        try
          try
            if not TProbe.StaticPIisValid(ProbeData.qrAlleProbenAnalysen.FieldByName('PI').AsString)
            or not (Math.InRange(ProbeData.qrAlleProbenAnalysen.FieldByName('Ulfd').AsInteger,1,MaxPruefAuftrag))
            then Continue;

            mPruefKey := TPruefsatz.StaticGetPruefKey(TProbe.StaticExtractPiDat(ProbeData.qrAlleProbenAnalysen.FieldByName('PI').AsString),
                                                      TProbe.StaticExtractPiLfd(ProbeData.qrAlleProbenAnalysen.FieldByName('PI').AsString),
                                                      ProbeData.qrAlleProbenAnalysen.FieldByName('Ulfd').AsInteger);

            // Suche den Pruefsatz in Ladis.
            if not TPruefsatz.StaticPruefSatzExists(mPruefKey)
            // Pruefsatz nicht in Ladis gefunden
            then begin
              Inc(mCountNotOk);
              fICheckProtokoll.AddFehlerEintrag(Format('Konnte Pruefsatz mit PI%s und Ulfd %d nicht in Ladis finden!',
                                                        [ProbeData.qrAlleProbenAnalysen.FieldByName('PI').AsString,
                                                         ProbeData.qrAlleProbenAnalysen.FieldByName('Ulfd').AsInteger]));
            end
            else Inc(mCountOk);
          except
            on E:Exception
            do begin
              fICheckProtokoll.AddFehlerEintrag(Format('Fehler beim Prüfen von Prüfastz PI%s ulfd %d! - '+E.Message,
                                                       [ProbeData.qrAlleProbenAnalysen.FieldByName('PI').AsString,
                                                        ProbeData.qrAlleProbenAnalysen.FieldByName('Ulfd').AsInteger]));
              continue;
            end;
          end;
        finally
          ProbeData.qrAlleProbenAnalysen.Next;
        end;
      end;//while

      fICheckProtokoll.AddProtokollEintrag(Format('Es wurden alle Prüfsätze ab PI%s bis heute in Ladis gesucht.',[mVonPI]));

      if(mCountNotOk > 0)
      then fICheckProtokoll.AddProtokollEintrag(Format('Von %d Prüfsätze konnten %d in Ladis gefunden und %d nicht gefunden werden.',[ProbeData.qrAlleProbenAnalysen.RecordCount,mCountOk,mCountNotOk]))
      else fICheckProtokoll.AddProtokollEintrag(Format('Von %d Prüfsätze konnten alle in Ladis gefunden werden.',[ProbeData.qrAlleProbenAnalysen.RecordCount]));
    end;//if
  except
    on E:Exception
    do fICheckProtokoll.AddFehlerEintrag('TProbeManager.ProbenAnalyseExistsLadis -> '+E.Message);
  end;
  fICheckProtokoll.ProtokollEnde;
end;

/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
procedure TProbeManager.ProbenNeuAnlegen(aProbenListe: TProbenListe);
var
  i: Integer;
begin
  for i := 0 to aProbenListe.Count-1
  do EineProbeNeuAnlegen(aProbenListe[i]);
end;

/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
procedure TProbeManager.PruefsatzToMemTable(aPruefSatz: TPruefsatz; aRefToProbe: Integer = 0);
var
  mKundeNr: Integer;
  mFirma: string;
  mAnalysenName: string;
  mAnsatz: AnalyseType;
  mLadisProbe: ProbenType;
  mPtrProbe: TProbe;
  mLadisKunde: KundenType;
begin
  mKundeNr := 0;
  mFirma := '';
  mAnalysenName := '';
  GetAnalyseArt(aPruefsatz.LadisPruefsatz.Analyseart, mAnsatz);
  mAnalysenName := Strip(mAnsatz.Oberbegriff);

  if(ProbenListe.FindFirst(aPruefsatz.GetPI,mPtrProbe, true))
  then begin
    mLadisProbe := mPtrProbe.LadisProbe;
    GetKunde(GetKuNrFuerAuftrag(aPruefsatz.LadisPruefsatz.ULfd, mLadisProbe),mLadisKunde);
    mFirma := Strip(mLadisKunde.Firma);
    mKundeNr := mLadisKunde.Nummer;
    LadisDB.IU_Pruef(aPruefsatz,
                     aRefToProbe,
                     mKundeNr,
                     mFirma,
                     mAnalysenName);
  end;
end;

procedure TProbeManager.RepairProben(aNurPruefen: Boolean);
var
  I: Integer;
  mProbePtr : TProbe;
  mProbenPruefsatzListe: TPruefsatzListe;
  mSorter : TPruefsatzListe.TSortPI;
begin
exit;
// TODO -cReparatur: RepairProben
//
  mProbenPruefsatzListe:= TPruefsatzListe.Create;
  mSorter := TPruefsatzListe.TSortPI.Create;
  try
    fPruefsatzListe.Sort(mSorter);
    for I := 0 to fProbenListe.Count - 1
    do begin
      mProbePtr := fProbenListe[i];
      mProbenPruefsatzListe.Clear;
      fPruefsatzListe.ExtractPI(mProbePtr.GetPI,
                                mProbenPruefsatzListe,
                                true //ist sortiert
                                );
      mProbePtr.Repair(mProbenPruefsatzListe,
                       aNurPruefen,
                       fProtokoll);
    end;//for
  finally
    mSorter.Free;
    mProbenPruefsatzListe.Free;
  end;
end;

procedure TProbeManager.SaveProtokollx;
begin
  ForceDirectories(ProtokollOrdner);

  if (Trim(fProtokoll.Text) = '')

  then exit;

  fProtokoll.Insert(0,FormatDateTime('dd.mm.yyyy hh:nn:ss', now));
  fProtokoll.Add('');

  TFile.AppendAllText(TDatei.StaticUniqueFileName(ProtokollOrdner,cProtokollDatei, cProtokollDateiExt,uqfTag),fProtokoll.Text);
end;

procedure TProbeManager.SetAbbruch(Value: Boolean);
begin
  fAbbruch := Value;
  ProbenListe.Abbruch := Value;
  PruefsatzListe.Abbruch := Value;
end;

procedure TProbeManager.SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
var
  i: integer;
  mSuchListe: TProbenAnalysePA_Liste;
  j, mSuchIndex: Integer;
begin
  mSuchListe:= TProbenAnalysePA_Liste.Create;
  try
    aPA_ProbenanalysenListe.SortPI;

    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do SetPA_DB_ID(aPA_ProbenanalysenListe, aPA_ProbenanalysenListe[i].PI);

    fProbeData.qrPA_Master.Close;
  finally
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPI: int64; aSorted: Boolean = true);
var
  i,mSuchIndex : integer;
  mSuchListe: TProbenAnalysePA_Liste;
begin
  mSuchListe:= TProbenAnalysePA_Liste.Create;
  try
    if not aSorted
    then aPA_ProbenanalysenListe.SortPI;

    if (fProbeData.LadePA_Detail_PI(IntToStr(aPI)))
    then begin
      mSuchListe.Clear;
      if aPA_ProbenanalysenListe.FindPI(aPI,
                                        mSuchListe,
                                        true // ist sortiert
                                        )
      then begin
        for i := 0 to mSuchListe.Count - 1
        do begin
          mSuchIndex := aPA_ProbenanalysenListe.IndexOf(mSuchListe[i]);

          if(mSuchIndex > -1)
          and (fProbeData.qrPA_Detail.Locate('Ulfd',aPA_ProbenanalysenListe[mSuchIndex].ULfd,[]))
          then begin
            TProbenAnalysePA(aPA_ProbenanalysenListe[mSuchIndex]).SafePA_ID := fProbeData.qrPA_Detail.FieldByName('SafePA_ID').AsInteger;
            TProbenAnalysePA(aPA_ProbenanalysenListe[mSuchIndex]).SafePAPIAnalyse_ID := fProbeData.qrPA_Detail.FieldByName('SafePAPIAnalyse_ID').AsInteger;
          end;//if
        end;//for
      end;//if
    end;//if

    fProbeData.qrPA_Detail.Close;
  finally
    mSuchListe.Free;
  end;
end;

/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet. 
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein. 
/// Ansonsten liegt ein Fehler vor.
/// </summary>
procedure TProbeManager.SetPA_RechnungsNr(aPA_Nr: Integer);
begin
  fProbeData.SetPA_RechnungsNr(aPA_Nr);
end;

function TProbeManager.SetzeProbenAnalyse_PbNr(const aPI: string; aULfd: Integer; const aPB_Nr: string; aKorrekturNr: Integer): Boolean;
var
  mPI64: int64;
begin
  TryStrToInt64(aPI,mPI64);
  if ProbeData.LadeProbenAnalysePI_Ulfd(mPI64,
                                        aUlfd,
                                        [], // Keine PDF- oder Json-Daten
                                        [THoneytraceActive.htaAktiv])
  then begin
    ProbeData.U_ProbenAnalysePB_VersionNr(ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                          aPB_Nr,
                                          aKorrekturNr);
    result := true;
  end
  else result := false;
end;

procedure TProbeManager.ShowInfo(aOwner: TComponent; const aCaption: string = 'Info');
var
  mMenuItem : TMenuItem;
  I: Integer;
begin
  if not Assigned(fInfoForm)
  then begin
    fInfoForm := TFehlerForm.Create(aOwner,self.ProbeManagerFehler);
    fInfoForm.Caption := aCaption;
    fInfoForm.OnDestroy := onDestroyFehlerForm;
    fInfoForm.mnOeffnePB_PDF.Visible := false;
    fInfoForm.mnAllePbOk.Visible := False;
    fInfoForm.mnAlleNichtOk.Visible := false;
    fInfoForm.mnAlleNochmalPruefen.Visible := false;
    fInfoForm.mnExtra01.Visible := False;
  end;//if

  fInfoForm.Show;
  Application.ProcessMessages;
end;

procedure TProbeManager.SortPruefDataset(const aIndexFieldName: string);
begin
  LadisDB.mtPruef.IndexFieldNames := aIndexFieldName;
end;

function TProbeManager.SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
begin
  result := fProbeData.SpeicherPA(aPA_Nr,
                                  aPA_Version,
                                  aKundennummer,
                                  aCreatedOn,
                                  aIsActive,
                                  aRechnungsnummer,
                                  aCreatedByID,
                                  aPA_Bemerkung,
                                  aSafePA_ID);
end;

function TProbeManager.SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aSafePAPIAnalyse_ID: Integer = 0): Integer;
begin
  result := fProbeData.SpeicherPA_PI_Analyse(aSafePA_ID,
                                             aPI,
                                             aPI_PA_Bemerkung,
                                             aUlfd,
                                             aAnalyseart,
                                             aSafePAPIAnalyse_ID
                                             );
end;

procedure TProbeManager.SpeicherProbeDB(aLadisProbe: ProbenType);
var
  mProbe: TProbe;
  mID: Integer;
  mHoneytraceBatch: string;
  mPruefauftragGedrucktAm: TDatetime;
  I: Integer;
begin
  mProbe:= TProbe.Create;
  try
    mProbe.LadisProbe := aLadisProbe;
    if ProbeData.LadeProbeExPI(mProbe.GetPI)
    then begin
      mID := ProbeData.qrProbeEx.FieldByName('ID').AsInteger;
      mHoneytraceBatch := ProbeData.qrProbeEx.FieldByName('HoneytraceBatch').AsString;
      mPruefauftragGedrucktAm := ProbeData.qrProbeEx.FieldByName('PruefauftragGedrucktAm').AsDateTime;
    end else
    begin
      mID := 0;
      mHoneytraceBatch := '';
      mPruefauftragGedrucktAm :=  TConvertDatum.Static_GetLadisMinDateTime;
    end;//if

    SpeicherProbeEx(  mProbe.GetPI
                     ,now // Ist bei bestehendem Datensatz irrelevant
                     ,ZugriffKomplettName
                     ,Strip(aLadisProbe.Charge3) //aProduktbezeichnung3
                     ,mHoneytraceBatch
                     ,mPruefauftragGedrucktAm
                     ,TConvertDatum.StaticIntDateToDateTime(aLadisProbe.PIDat)
                     ,aLadisProbe.PILfd
                     ,aLadisProbe.KundenNummer0
                     ,aLadisProbe.KundenNummer1
                     ,aLadisProbe.KundenNummer2
                     ,aLadisProbe.KopieNr
                     ,Strip(aLadisProbe.StrukturKey)
                     ,aLadisProbe.Abgeschlossen
                     ,aLadisProbe.Gesamtergebnis
                     ,aLadisProbe.VorlaeufigKz
                     ,TConvertDatum.StaticIntDateToDateTime(aLadisProbe.PVDat)
                     ,TConvertDatum.StaticIntDateToDateTime(aLadisProbe.TerminDat)
                     ,ZeitStri(aLadisProbe.TerminZeit)
                     ,aLadisProbe.PVLfd
                     ,aLadisProbe.ErfassKz
                     ,TConvertDatum.StaticIntDateToDateTime(aLadisProbe.ProbenEingang)
                     ,TConvertDatum.StaticIntDateToDateTime(aLadisProbe.VerfallDat)
                     ,aLadisProbe.EingangPer
                     ,aLadisProbe.Verpackung
                     ,Strip(aLadisProbe.Anzahl)
                     ,Strip(aLadisProbe.Temperatur)
                     ,Strip(aLadisProbe.Sichtpruefung)
                     ,mProbe.GetInfo
                     ,Strip(aLadisProbe.Produkt)
                     ,Strip(aLadisProbe.Charge1)
                     ,Strip(aLadisProbe.Charge2)
                     ,Strip(aLadisProbe.Charge3)
                     ,Strip(aLadisProbe.Probenentnahme)
                     ,Strip(aLadisProbe.IntFirma)
                     ,Strip(aLadisProbe.IntLandKz)
                     ,aLadisProbe.LagerraumKz
                     ,Strip(aLadisProbe.HerkunftslandKz)
                     ,Strip(aLadisProbe.IntKopierGrund)
                     ,mProbe.GetPA_Bemerkung
                     ,mProbe.GetHistorie
                     ,Strip(aLadisProbe.VersenderLandKz)
                     ,aLadisProbe.Sicherung
                     ,Strip(aLadisProbe.Siegelnummer)
                     ,aLadisProbe.ProbLagerZeit
                     ,mID);

  //  ProbeData.IU_probe(
  finally
    mProbe.Free;
  end;
end;

function TProbeManager.SpeicherProbeEx(const aPI: string; aAngelegtAm: TDateTime; const aAngelegtVon, aProduktbezeichnung3, aHoneytraceBatch: string; aPruefauftragGedrucktAm, aPIDat: TDateTime; aPI_Lfd, aKundenNummer0, aKundenNummer1, aKundenNummer2, aKopieNr: Integer; const aStrukturKey: string; aAbgeschlossen, aGesamtergebnis, aVorlaeufigKz: Integer; aPVDatum, aTerminDatum: TDateTime; const aTerminZeit: string; aPVLfd, aErfassKz: Integer; aProbenEingangDatum, aVerfallDatum: TDateTime; aEingangPer, aVerpackung: Integer; const aAnzahlStr, aTemperaturStr, aSichtpruefung, aInfos, aProdukt, aCharge1, aCharge2, aCharge3, aProbenentnahme, aIntFirma, aIntLandKz: string; aLagerraumKz: Integer; const aHerkunftslandKz, aIntKopierGrund, aPaBemerkung, aHistorie, aVersenderLand: string; aSicherung: Integer; const aSiegelnummer: string; aProbenlagerzeit: Integer; aID: Integer = 0): Integer;
begin
  result := ProbeData.IU_ProbeEx( aID
                                 ,aPI
                                 ,aAngelegtAm
                                 ,aAngelegtVon
                                 ,aProduktbezeichnung3
                                 ,aHoneytraceBatch
                                 ,aPruefauftragGedrucktAm
                                 ,aPIDat
                                 ,aPI_Lfd
                                 ,aKundenNummer0
                                 ,aKundenNummer1
                                 ,aKundenNummer2
                                 ,aKopieNr
                                 ,aStrukturKey
                                 ,aAbgeschlossen
                                 ,aGesamtergebnis
                                 ,aVorlaeufigKz
                                 ,aPVDatum
                                 ,aTerminDatum
                                 ,aTerminZeit
                                 ,aPVLfd
                                 ,aErfassKz
                                 ,aProbenEingangDatum
                                 ,aVerfallDatum
                                 ,aEingangPer
                                 ,aVerpackung
                                 ,aAnzahlStr
                                 ,aTemperaturStr
                                 ,aSichtpruefung
                                 ,aInfos
                                 ,aProdukt
                                 ,aCharge1
                                 ,aCharge2
                                 ,aCharge3
                                 ,aProbenentnahme
                                 ,aIntFirma
                                 ,aIntLandKz
                                 ,aLagerraumKz
                                 ,aHerkunftslandKz
                                 ,aIntKopierGrund
                                 ,aPaBemerkung
                                 ,aHistorie
                                 ,aVersenderLand
                                 ,aSicherung
                                 ,aSiegelnummer
                                 ,aProbenlagerzeit);
end;

procedure TProbeManager.SpeicherProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe);
var
  I: Integer;
  mProbenAnalysePtr: TProbenAnalyse;
  mPI_Liste: TStringlist;
  mBemerkung_Liste: TProbenAnalysenListe;
  mSuchListe: TProbenAnalysenListe;
  mPI64: Int64;
  j,mIndex,mDB_ID: Integer;
begin
  if (aProbenAnalyseListe.Count <= 0)
  then exit;

  mSuchListe:= TProbenAnalysenListe.Create;
  // Jede PI aus aProbenAnalyseListe in aProbenAnalyseListe einmal merken
  mPI_Liste:= TStringlist.Create;
  // Einträge mit einer PIPABemerkung in aProbenAnalyseListe in mBemerkung_Liste merken
  mBemerkung_Liste := TProbenAnalysenListe.Create;
  try
    mPI_Liste.Sorted := true;
    mPI_Liste.Duplicates := TDuplicates.dupIgnore;

    aProbenAnalyseListe.Sort_PA();
    for I := 0 to aProbenAnalyseListe.Count - 1
    do begin
      mProbenAnalysePtr := TProbenAnalyse(aProbenAnalyseListe[i]);

      if (Trim(mProbenAnalysePtr.PIPABemerkung) <> '')
      then begin
        mBemerkung_Liste.Sort_PI_PA;
        if not mBemerkung_Liste.FindPI_PA(mProbenAnalysePtr.PI,
                                          mProbenAnalysePtr.PA,
                                          mSuchListe,
                                          true (* sorted*) )
        // Eintrag mit PIPABemerkung merken
        then mBemerkung_Liste.Add(mProbenAnalysePtr);
      end;//if

      // Jede PI merken
      mPI_Liste.Add(IntToStr(mProbenAnalysePtr.PI));
    end;//for

    aProbenAnalyseListe.Sort_PI_PA();
    for I := 0 to mBemerkung_Liste.Count - 1
    do begin
      mProbenAnalysePtr := TProbenAnalyse(mBemerkung_Liste[i]);
      mSuchListe.Clear;
      // Alle Einträge suchen in aProbenAnalyseListe mit PI und PA
      if aProbenAnalyseListe.FindPI_PA(mProbenAnalysePtr.PI,
                                       mProbenAnalysePtr.PA,
                                       mSuchListe,
                                       true (* sorted*) )
      then begin
        // In allen gefundenen Einträgen die PIPABemerkung setzen.
        for j := 0 to mSuchListe.Count - 1
        do begin
          mIndex := aProbenAnalyseListe.IndexOf(mSuchListe[j]);

          if (mIndex > -1)
          then aProbenAnalyseListe[mIndex].PIPABemerkung := mProbenAnalysePtr.PIPABemerkung;
        end;//for
      end;//if
    end;//for

    // Alle Einträge aus PI_Liste durchlaufen
    aProbenAnalyseListe.SortPI_Ulfd();
    for I := 0 to mPI_Liste.Count - 1
    do begin
      TryStrToInt64(mPI_Liste[i],mPI64);
      mSuchListe.Clear;
      // Alle Einträge in aProbenAnalyseListe mit mPI64 suchen und in mSuchListe merken
      if aProbenAnalyseListe.FindPI(mPI64,
                                    mSuchListe,
                                    true //sorted
                                    )
      then begin
        // Alle Datensätze mit mPI64 aus DB laden
        LadeProbenAnalysen(mPI64,
                           [] (* Keine PDF- oder Json-Daten laden *),
                           [THoneytraceActive.htaAktiv] );

        // Gefundene Einträge aus mSuchListe durchlaufen
        for j := 0 to mSuchListe.Count - 1
        do begin
          mProbenAnalysePtr := TProbenAnalyse(mSuchListe[j]);
          // TODO -cHoneytrace:  Muss hier noch was gemacht werden?
          // In mSuchliste und in ProbeData.qrProbenAnalyse sind nur Daten mit der PI = mPI64
          // Gibt es in ProbeData.qrProbenAnalyse einen Datensatz mit Ulfd = mProbenAnalysePtr.ULfd?
          if ProbeData.qrProbenAnalyse.Locate('Ulfd',mProbenAnalysePtr.ULfd,[])
          // Es gibt in ProbeData.qrProbenAnalyse einen Datensatz mit Ulfd = mProbenAnalysePtr.ULfd
          then mDB_ID := ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger
          // Es gibt keinen Datensatz mit Ulfd = mProbenAnalysePtr.ULfd in ProbeData.qrProbenAnalyse
          // mDB_ID wird auf 0 gesetzt -> Ein neuer Datensazu wird in der DB-Tabelle angelegt
          else mDB_ID := 0;

          ProbeData.IU_ProbenAnalyse( mProbenAnalysePtr.PI,
                                      mProbenAnalysePtr.ULfd,
                                      mProbenAnalysePtr.PA,
                                      mProbenAnalysePtr.HoneytraceModus,
                                      mProbenAnalysePtr.PIPABemerkung,
                                      mProbenAnalysePtr.TerminZeit,
                                      Calls.ZugriffKomplettName,
                                      IntToStr(mProbenAnalysePtr.PB),
                                      mProbenAnalysePtr.PDF_DB_ID,
                                      mProbenAnalysePtr.PB_PDF_Name,
                                      mProbenAnalysePtr.isActive,
                                      mProbenAnalysePtr.Gesamtergebnis,
                                      mProbenAnalysePtr.AnalyseAsInt,
                                      mProbenAnalysePtr.Status,
                                      mProbenAnalysePtr.PruefErgebnis,
                                      mProbenAnalysePtr.Abgesendet,
                                      mProbenAnalysePtr.Produkt,
                                      mProbenAnalysePtr.FibuAusgegeben,
                                      mProbenAnalysePtr.FuerKunde,
                                      mProbenAnalysePtr.NachuntersuchNr,
                                      mProbenAnalysePtr.WennDannTabNr,
                                      mProbenAnalysePtr.TempSnr,
                                      mProbenAnalysePtr.ABSent,
                                      mProbenAnalysePtr.StatusLabor,
                                      mProbenAnalysePtr.FuerKundeZ1,
                                      mProbenAnalysePtr.FuerKundeZ2,
                                      mProbenAnalysePtr.ZusatzPB4KundNr,
                                      mProbenAnalysePtr.Genehmigt,
                                      mProbenAnalysePtr.TerminDatum,
                                      mProbenAnalysePtr.UnterschriftNr,
                                      mProbenAnalysePtr.Akkreditiert,
                                      mProbenAnalysePtr.Unterauftrag,
                                      mProbenAnalysePtr.UnterauftragWer,
                                      mProbenAnalysePtr.BeginnWer,
                                      mProbenAnalysePtr.EndeWer,
                                      mProbenAnalysePtr.EndeDatum,
                                      mProbenAnalysePtr.Beurteilung,
                                      mProbenAnalysePtr.ErfassKz,
                                      mProbenAnalysePtr.BeginnDatum,
                                      mProbenAnalysePtr.AbschlussDatum,
                                      mProbenAnalysePtr.BeginnZeit,
                                      mProbenAnalysePtr.Ende_Zeit,
                                      mProbenAnalysePtr.KundenAuftrag,
                                      mProbenAnalysePtr.VersandDatum,
                                      mProbenAnalysePtr.Historie,
                                      mProbenAnalysePtr.PBGenehmigung_Genehmigt,
                                      mProbenAnalysePtr.PBGenehmigung_Wer,
                                      mProbenAnalysePtr.PBGenehmigung_Datum,
                                      mProbenAnalysePtr.PBGenehmigung_Zeit,
                                      mProbenAnalysePtr.PiInLabor_Status,
                                      mProbenAnalysePtr.PiInLabor_WerIn,
                                      mProbenAnalysePtr.PiInLabor_DatumIn,
                                      mProbenAnalysePtr.PiInLabor_ZeitIn,
                                      mProbenAnalysePtr.PiInLabor_WerAus,
                                      mProbenAnalysePtr.PiInLabor_DatumAus,
                                      mProbenAnalysePtr.PiInLabor_ZeitAus,
                                      mProbenAnalysePtr.StandardTextVerwenden,
                                      mProbenAnalysePtr.POA,
                                      mProbenAnalysePtr.PruefauftragKategorie,
                                      mProbenAnalysePtr.ErgebnisTextNr[1],
                                      mProbenAnalysePtr.ErgebnisTextNr[2],
                                      mProbenAnalysePtr.ErgebnisTextNr[3],
                                      mProbenAnalysePtr.ErgebnisTextNr[4],
                                      mProbenAnalysePtr.ErgebnisTextNr[5],
                                      mProbenAnalysePtr.PI_Lfd,
                                      mProbenAnalysePtr.KundeNr,
                                      mDB_ID
                                      );
        end;//for
      end;//if
    end;//for
  finally
    mBemerkung_Liste.Free;
    mPI_Liste.Free;
    mSuchListe.Free;
   end;
end;

/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
class procedure TProbeManager.StaticAdd_ProbePruefauftrag_Exc_ProbeEx(aAbPI_Datum: TDateTime);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.Add_ProbePruefauftrag_Exc_ProbeEx(StaticGetAbDatumProbExCheck);
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticCheckLadisProben;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.CheckLadisProben;
  finally
    mProbeManager.Free;
  end;
end;

/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
class procedure TProbeManager.StaticCheckPA_Gedruckt;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.CheckPA_Gedruckt();
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticCheckPI(const aVonPI: string; aLoadFailFn: TCheckPiFn);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.CheckPI(aVonPI, aLoadFailFn);
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticCheckProbeEx;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.CheckProbeEx;
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticCheckSafePA;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create;
  try
    // Muss in dieser Reihenfolge ausgeführt werden
    mProbeManager.CheckSafePA;
    mProbeManager.CheckSafeDetailPA;
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticDoPA_Nachtragen;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.DoPA_Nachtragen;
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticDoppelteProben;
var
  mCheckDoppelte: TCheckDoppelte;
begin
  mCheckDoppelte := TCheckDoppelte.Create();
  try
    mCheckDoppelte.DoppelteProben;
  finally
    mCheckDoppelte.Free;
  end;
end;

class procedure TProbeManager.StaticDoppeltePruefsaetze;
var
  mCheckDoppelte: TCheckDoppelte;
begin
  mCheckDoppelte := TCheckDoppelte.Create();
  try
    mCheckDoppelte.DoppeltePruefsaetze;
  finally
    mCheckDoppelte.Free;
  end;
end;

class procedure TProbeManager.StaticDoProbenAnalyseAbschluss(const aPI: string; aUlfd: Integer; aStatus: TPruefStatus; aAbschlussDatum: TDateTime);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create;
  try
    mProbeManager.DoProbenAnalyseAbschluss(aPI,
                                           aUlfd,
                                           aStatus,
                                           aAbschlussDatum);
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticDoProbenAnalysePA_Nachtragen;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create;
  try
    mProbeManager.DoProbenAnalysePA_Nachtragen;
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticDoRepair(aAbDatum: TDateTime = 0);
var
  mProbeManager: TProbeManager;
  mInifile: TInifile;
  mNurInfo,
  mTraceAction,
  mTageZurueck: integer;
  s: string;
  mAbDatum: TDateTime;
begin
  mAbDatum := aAbDatum;
  mTraceAction := 0;

  if(aAbDatum = 0)
  then begin
    mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
    try
      s := mInifile.ReadString('Duplikate','TageZurueckDuplikatKontrolle','180');

      if not TryStrToInt(s,mTageZurueck)
      then mTageZurueck := 180;

      s := mInifile.ReadString('Duplikate','TraceDuplicateAction','0');
      TryStrToInt(s,mTraceAction);

      s := mInifile.ReadString('Duplikate','NurInfo','1');
      TryStrToInt(s,mNurInfo);

      mAbDatum := IncDay(now - mTageZurueck);
    finally
      mInifile.Free;
    end;
  end;//if

  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.DoRepair(mAbDatum, Boolean(mTraceAction), Boolean(mNurInfo));
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticErstelleProbenAusDB_Daten;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.ErstelleProbenAusDB_Main(false// Zeige Progress-Form
                                           );
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticEvalProbenAbschluss;
var
  mFileSize : Integer;
  mAbbruch: Boolean;
  mVorlauf: Boolean;
begin
  mAbbruch := false;
  // mFileSize setzen (Laufende Proben)
  mFileSize := fFilesize(fProben);
  mVorlauf := true;
  // Suche nach abzuschliessenden Proben starten
  TLadisProgressForm.StaticShowProgressSingle('Proben abschliessen',
                                              mFileSize,
                                              'Suche abzuschliessende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI aus Listen-Eintrag "%s" nicht erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                i,j,mAnzahlAbgeschlossen : Integer;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                s : string;
                                                mPrArr: PruefArraySatznrType;
                                              begin
                                                aLadisProgressForm.Caption := 'Proben abschliessen';
                                                aLadisProgressForm.ProgressBar1.Max := aLadisProgressForm.Listbox.Count;
                                                aLadisProgressForm.btnAktion.Enabled := true;

                                                if not mVorlauf
                                                and(aLadisProgressForm.Listbox.Count > 0)
                                                then begin
                                                  aLadisProgressForm.SetAktionButtonCaption('Abbruch');
                                                  // Den Anwender fragen, ob er die Proben in  der Liste abschließen möchte.
                                                  if not LadisJaNein(Format('%d Proben abschliessen?',[aLadisProgressForm.Listbox.Count]))
                                                  then begin
                                                    // Der Anwender möchte die Proben NICHT abschließen
                                                    mAbbruch := true;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                    aLadisProgressForm.SetAktionButtonCaption('Fenster schliessen');
                                                    aLadisProgressForm.ListboxItemRightClick := nil;
                                                    aLadisProgressForm.Listbox.Hint := '';
                                                    aLadisProgressForm.Listbox.ShowHint := false;
                                                    exit;
                                                  end;//if
                                                  // Der Anwender möchte die Proben abschließen
                                                  mAnzahlAbgeschlossen := 0;
                                                  aLadisProgressForm.Abbruch := false;
                                                  mProbe:= TProbe.Create;
                                                  try
                                                    aLadisProgressForm.InProgress := true;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;

                                                    for i := 0 to aLadisProgressForm.Listbox.Count-1
                                                    do begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        aLadisProgressForm.InProgress := false;
                                                        aLadisProgressForm.ProgressBar1.Position := 0;
                                                        aLadisProgressForm.btnAktion.Enabled := true;
                                                        break;
                                                      end;//if

                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;

                                                      s := JclStrings.StrKeepChars(aLadisProgressForm.Listbox.Items[i], Typen.cZiffern);
                                                      // Die abzuschließende Probe laden
                                                      if not mProbe.LoadProbe(s)
                                                      // Probe konnte nicht geladen werden
                                                      then Continue;

                                                      // Die abzuschließende Probe sperren
                                                      if not mProbe.LockRecord()
                                                      // Probe konnte nicht gesperrt werden
                                                      then Continue;

                                                      try
                                                        aLadisProgressForm.ProgressBar1.StepBy(1);
                                                        Application.ProcessMessages;
                                                        mProbensatz := mProbe.LadisProbe;
                                                        // Abschluß-Daten setzen
                                                        mProbensatz.Abgeschlossen := 1;
                                                        Clear(mPrArr, Sizeof(mPrArr));
                                                        for j := 1 to MaxPruefAuftrag
                                                        do begin
                                                          if (mProbensatz.PruefAuftrag[j].Art > 0)
                                                          then mPrArr[j] := PruefVz.ReadStr(GetPruefKey(mProbensatz.PiDat, mProbensatz.PiLfd, j));
                                                        end; //for
                                                        // Proben-Archiv öffnen
                                                        try
                                                          OpenArchiv(GetMjAusDat(mProbensatz.PiDat));
                                                          // Probe in Archiv speichern
                                                          AddArchiv(mProbensatz, mPrArr);
                                                        finally
                                                          CloseArchiv();
                                                        end;
                                                        // Probe aus offenen Daten löschen
                                                        mProbe.LadisProbe := mProbensatz;
                                                        DelOffen(mProbe.SatzNr, mProbensatz, mPrArr);
                                                        aLadisProgressForm.Listbox.Items[i] := Format('PI %s abgeschlossen',[mProbe.GetPI]);
                                                        Inc(mAnzahlAbgeschlossen);
                                                      finally
                                                        mProbe.UnLockRecord;
                                                      end;
                                                    end;//for

                                                    aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben abgeschlossen - Fenster schliessen',[mAnzahlAbgeschlossen]));
                                                  finally
                                                    mProbe.Free;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                  end;
                                                end;//if
                                              end,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                pn, sn, i : Integer;
                                                found: Boolean;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                mPiStr: string;
                                                mPiDat: integer;
                                                mHeute,
                                                mCmpDat: TDateTime;
                                              begin
                                                mHeute := trunc(now);
                                                mCmpDat := StrToDate('01.01.2010');
                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                mProbe:= TProbe.Create;
                                                try
                                                  for sn := 1 to mFileSize-1
                                                  do begin
                                                    FillChar(mProbensatz,SizeOf(mProbensatz),0);
                                                    // Die zu prüfende Probe laden
                                                    LoadProbe(sn, mProbensatz);
                                                    if (mProbensatz.PIDat <= 0)
                                                    // Probe konnte nicht geladen werden
                                                    then continue;

                                                    mPiStr := TProbe.Static_GetPI(mProbensatz);
                                                    mPiDat := TProbe.StaticExtractPiDat(mPiStr);
                                                    if (TConvertDatum.StaticIntDateToDateTime(mPiDat) < mCmpDat)
                                                    // PI ist fehlerhaft, da PIDat in der Zukunft liegt.
                                                    then continue;

                                                    if (TConvertDatum.StaticIntDateToDateTime(mPiDat) = mHeute)
                                                    // PI von heute weglassen.
                                                    then continue;

                                                    mProbe.LadisProbe := mProbenSatz;
                                                    // Die abzuschließende Probe sperren
                                                    if not mProbe.LockRecord()
                                                    // Probe konnte nicht gesperrt werden
                                                    then Continue;

                                                    try
                                                      aLadisProgressForm.ProgressBar1.StepBy(1);
                                                      Application.ProcessMessages;
                                                      // Prüfe, ob die aktuelle Probe nicht abgeschlossen ist, aber jede ihre Analysen
                                                      if mProbe.EvalAbschluss(true, // aAbschlussWennKeineAnalysenVorhanden
                                                                              aLadisProgressForm)
                                                      then begin
                                                        if aLadisProgressForm.Abbruch
                                                        then begin
                                                          mAbbruch := true;
                                                          break;
                                                        end;//if

                                                        i := aLadisProgressForm.Listbox.Items.Add(Format('PI %s sollte abgeschlossen werden.',[mProbe.GetPI]));
                                                        aLadisProgressForm.Listbox.UnselectAll;
                                                        aLadisProgressForm.Listbox.Selected[i] := true;
                                                      end;//if
                                                    finally
                                                      mProbe.UnLockRecord;
                                                    end;
                                                  end;//for

                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;

                                                  if(aLadisProgressForm.Listbox.Count > 0)
                                                  then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                  else begin
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                    LadisMessage('Keine abzuschliessenden Proben gefunden');
                                                  end;
                                                finally
                                                  mProbe.Free;
                                                  mVorlauf := false;
                                                end;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe / Rechtsklick löscht Zeile', // aListboxHint
                                              //TListboxItemRightClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              begin
                                                if(aListItemIndex < 0)
                                                then exit;

                                                aLadisProgressForm.Listbox.UnselectAll;
                                                aLadisProgressForm.Listbox.Selected[aListItemIndex] := true;

                                                if LadisJaNein('Zeile löschen?')
                                                then aLadisProgressForm.Listbox.Items.Delete(aListItemIndex);

                                                if(aLadisProgressForm.Listbox.Count > 0)
                                                then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                else begin
                                                  aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                  aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                end;//if
                                              end
                                              );
end;

class function TProbeManager.StaticGetAbDatumProbExCheck: TDateTime;
var
  mInifile: TIniFile;
  mTageZurueck: Integer;
  s: string;
begin
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    s := mInifile.ReadString('CheckProben','TageZurueckProbeExKontrolle','180');

    if not TryStrToInt(s,mTageZurueck)
    then mTageZurueck := 180;

    result := IncDay(now - mTageZurueck);
  finally
    mInifile.Free;
  end;
end;

/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
class function TProbeManager.StaticGetPIPA_Bemerkung(const aPI: string; aPA: Integer): string;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create();
  try
    result := mProbeManager.GetPIPA_Bemerkung(aPI,aPA);
  finally
    mProbeManager.Free;
  end;
end;

/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
class function TProbeManager.StaticGet_VonPI_LadisProbenCheck: string;
var
  mInifile: TIniFile;
begin
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    result := mInifile.ReadString('CheckProben','LadisProbenCheck_Ab_PI','2509010001');
  finally
    mInifile.Free;
  end;
end;

/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
class procedure TProbeManager.StaticLadePIausLadis(aVonPI, aBisPI: int64; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create;
  try
    mProbeManager.LadePIausLadis(aVonPI,
                                 aBisPI,
                                 0, // VonPA
                                 0, // BisPA
                                 aEmptyDatasets,
                                 aUpdateMode,
                                 aMitProtokoll
                                 );
  finally
    mProbeManager.Free;
  end;
end;

/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
class function TProbeManager.StaticPIexistsLadis: Boolean;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.PIexistsLadis;
  finally
    mProbeManager.Free;
  end;
end;

/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
class function TProbeManager.StaticProbenAnalyseExistsLadis: Boolean;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.ProbenAnalyseExistsLadis;
  finally
    mProbeManager.Free;
  end;
end;

procedure TProbeManager.StaticPruefeMehrfachPI;
var
  mFileSize : Integer;
  mAbbruch: Boolean;
  mVorlauf: Boolean;
begin
exit;
  mAbbruch := false;
  // mFileSize setzen (Laufende Proben)
  mFileSize := fFilesize(fProben);
  mVorlauf := true;
  // Suche nach abzuschliessenden Proben starten
  TLadisProgressForm.StaticShowProgressSingle('Proben abschliessen',
                                              mFileSize,
                                              'Suche abzuschliessende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI aus Listen-Eintrag "%s" nicht erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                i,mAnzahlAbgeschlossen : Integer;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                s : string;
                                              begin
                                                aLadisProgressForm.Caption := 'Proben abschliessen';
                                                aLadisProgressForm.ProgressBar1.Max := aLadisProgressForm.Listbox.Count;
                                                aLadisProgressForm.btnAktion.Enabled := true;

                                                if not mVorlauf
                                                and(aLadisProgressForm.Listbox.Count > 0)
                                                then begin
                                                  aLadisProgressForm.SetAktionButtonCaption('Abbruch');

                                                  if not LadisJaNein(Format('%d Proben abschliessen?',[aLadisProgressForm.Listbox.Count]))
                                                  then begin
                                                    mAbbruch := true;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                    aLadisProgressForm.SetAktionButtonCaption('Fenster schliessen');
                                                    aLadisProgressForm.ListboxItemRightClick := nil;
                                                    aLadisProgressForm.Listbox.Hint := '';
                                                    aLadisProgressForm.Listbox.ShowHint := false;
                                                    exit;
                                                  end;//if

                                                  mAnzahlAbgeschlossen := 0;
                                                  aLadisProgressForm.Abbruch := false;
                                                  mProbe:= TProbe.Create;
                                                  try
                                                    aLadisProgressForm.InProgress := true;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;

                                                    for i := 0 to aLadisProgressForm.Listbox.Count-1
                                                    do begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        aLadisProgressForm.InProgress := false;
                                                        aLadisProgressForm.ProgressBar1.Position := 0;
                                                        aLadisProgressForm.btnAktion.Enabled := true;
                                                        break;
                                                      end;//if

                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;

                                                      s := JclStrings.StrKeepChars(aLadisProgressForm.Listbox.Items[i], Typen.cZiffern);
                                                      if not mProbe.LoadProbe(s)
                                                      then Continue;

                                                      aLadisProgressForm.ProgressBar1.StepBy(1);
                                                      Application.ProcessMessages;
                                                      mProbensatz := mProbe.LadisProbe;
                                                      mProbensatz.Abgeschlossen := 1;
                                                      mProbe.LadisProbe := mProbensatz;
                                                      mProbe.SaveProbe;
                                                      aLadisProgressForm.Listbox.Items[i] := Format('PI %s abgeschlossen',[mProbe.GetPI]);
                                                      Inc(mAnzahlAbgeschlossen);
                                                    end;//for

                                                    aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben abgeschlossen - Fenster schliessen',[mAnzahlAbgeschlossen]));
                                                  finally
                                                    mProbe.Free;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                  end;
                                                end;//if
                                              end,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                pn, sn, i : Integer;
                                                found: Boolean;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                              begin
                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                mProbe:= TProbe.Create;
                                                try
                                                  for sn := 1 to mFileSize-1
                                                  do begin
                                                    LoadProbe(sn, mProbensatz);
                                                    mProbe.LadisProbe := mProbensatz;
                                                    aLadisProgressForm.ProgressBar1.StepBy(1);
                                                    Application.ProcessMessages;
                                                    // Prüfe, ob die aktuelle Probe nicht abgeschlossen ist, aber jede ihre Analysen
                                                    if mProbe.EvalAbschluss(false, //aAbschlussWennKeineAnalysenVorhanden
                                                                            aLadisProgressForm)
                                                    then begin

                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        break;
                                                      end;//if

                                                      i := aLadisProgressForm.Listbox.Items.Add(Format('PI %s sollte abgeschlossen werden.',[mProbe.GetPI]));
                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;
                                                    end;//if
                                                  end;//for

                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;

                                                  if(aLadisProgressForm.Listbox.Count > 0)
                                                  then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                  else begin
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                    LadisMessage('Keine abzuschliessenden Proben gefunden');
                                                  end;
                                                finally
                                                  mProbe.Free;
                                                  mVorlauf := false;
                                                end;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe / Rechtsklick löscht Zeile', // aListboxHint
                                              //TListboxItemRightClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              begin
                                                if(aListItemIndex < 0)
                                                then exit;

                                                aLadisProgressForm.Listbox.UnselectAll;
                                                aLadisProgressForm.Listbox.Selected[aListItemIndex] := true;

                                                if LadisJaNein('Zeile löschen?')
                                                then aLadisProgressForm.Listbox.Items.Delete(aListItemIndex);

                                                if(aLadisProgressForm.Listbox.Count > 0)
                                                then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                else begin
                                                  aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                  aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                end;//if
                                              end
                                              );
end;

class procedure TProbeManager.StaticSpeicherProbeDB(aLadisProbe: ProbenType);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.SpeicherProbeDB(aLadisProbe);
  finally
    mProbeManager.Free;
  end;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbeManager.TCheckDoppelte *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeManager.TCheckDoppelte.CalcMonatJahr(var aMonat: Integer; aJahr: Integer);
begin
  aMonat := aMonat-1;

  if(aMonat <= 0)
  then begin
    aMonat := 12;
    aJahr := aJahr - 1;
  end;
end;

/// <summary>
/// Sucht doppelte Proben-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
/// </summary>
procedure TProbeManager.TCheckDoppelte.DoppelteProben;
var
  j,mJahr,mMonat, mMonateZurueck: Integer;
  mHeute: TDatetime;
  mFound: Boolean;
  mProbe: ProbenType;
  mCmpProbenSatzKeys: TDictionary<string,string>;
  mDoppelte: TStringlist;
  mProbenKey, mHeader, mPath, mArchiv: string;
  mKey, mCSV_Zeile: aString;
  mPair: TPair<string,string>;
  mProbenVzPtr: TMVerz;
  mMessageText: TStringlist;
  mIniFile: TIniFile;
  mDateien: TStringlist;
  //----
  procedure Execute(aIsArchiv: Boolean);
  var
    mSatzNr: integer;
  begin
    // Jede Datei nur einmal prüfen
    if mDateien.IndexOf(mProbenVzPtr.FileName) > -1
    then exit;

    mDateien.Add(mProbenVzPtr.FileName);
    mMessageText.Add(mArchiv);
    for mSatzNr := 1 to mProbenVzPtr.Anzahl do
    begin
      FillChar(mProbe,SizeOf(mProbe),0);

      if(not aIsArchiv)
      then begin
        fSeek(fProben,mSatzNr);
        fRead(fProben,mProbe);
      end else
      begin
        fSeek(fArProben,mSatzNr);
        fRead(fArProben,mProbe);
      end;//if

      if (mProbe.PIDat > 0)
      then begin
        mProbenKey:= TProbe.Static_GetPI(mProbe);
        ExtractFileName(mProbenVzPtr.FileName);
        mCSV_Zeile := mArchiv + ';'+IntToStr(mSatzNr)+';'+mProbenKey;

        if mCmpProbenSatzKeys.ContainsKey(mProbenKey)
        then begin
          mPair := mCmpProbenSatzKeys.ExtractPair(mProbenKey);
          mDoppelte.Add(mPair.Value);
          mDoppelte.Add(mCSV_Zeile);
        end
        else mCmpProbenSatzKeys.Add(mProbenKey,mCSV_Zeile);
      end;//if
    end;//for
  end;
  //----
begin
  mCmpProbenSatzKeys:= TDictionary<string,string>.Create;
  mDoppelte:= TStringlist.Create;
  mMessageText:= TStringlist.Create;
  mDateien:= TStringlist.Create;
  try
    mHeute := now;
    mJahr := DateUtils.YearOf(mHeute);
    mMonat := DateUtils.MonthOf(mHeute);

    mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
    try
      // Nicht mehr als 24 zurück Monate zulassen
      mMonateZurueck:= Math.Min(24,mInifile.ReadInteger('Doppelte-Suchen','ProbenMonateZurueck',6));
    finally
      mInifile.Free;
    end;

    mProbenVzPtr := ProbenVz;
    mArchiv := Format('Laufend %d/%d',[mMonat,mJahr]);;
    Execute(false);

    OpenArchiv(GetMJ(mMonat,mJahr));
    mProbenVzPtr := ArProbenVz;
    mArchiv := Format('Archiv %d/%d',[mMonat,mJahr]);;
    Execute(true);

    for j := 1 to mMonateZurueck do
    begin
      CalcMonatJahr(mMonat,mJahr);
      OpenArchiv(GetMJ(mMonat,mJahr));
      mProbenVzPtr := ArProbenVz;
      mArchiv := Format('Archiv %d/%d',[mMonat,mJahr]);
      Execute(true);
    end;//for

    mMessageText.Insert(0,'Suche nach doppelten Proben abgeschlossen!');
    mMessageText.Insert(1,'Gesucht wurde in:');

    if(mDoppelte.Count > 0)
    then begin
      mHeader := 'Archiv;SatzNr;PI';
      mDoppelte.Insert(0,mHeader);
      mPath := IncludeTrailingPathDelimiter(NormDirVz) + 'Doppelte-Probensätze.csv';
      mDoppelte.SaveToFile(mPath);
      mMessageText.Add('Siehe: '+ mPath);
    end
    else mMessageText.Add('Keine doppelten Probensätze gefunden!');

    LadisMessage(mMessageText.Text, mtInformation);
  finally
    mDateien.Free;
    mMessageText.Free;
    mCmpProbenSatzKeys.Free;
    mDoppelte.Free;
  end;

end;

/// <summary>
/// Sucht doppelte Pruef-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
/// </summary>
procedure TProbeManager.TCheckDoppelte.DoppeltePruefsaetze;
var
  i,j,mJahr,mMonat,mMonateZurueck: Integer;
  mHeute: TDatetime;
  mFound: Boolean;
  mPruef: PruefType;
  mCmpPruefSatzKeys: TDictionary<string,string>;
  mDoppelte: TStringlist;
  mAnsatz: AnalyseType;
  mPruefKey, mHeader, mPath, mArchiv: string;
  mKey, mCSV_Zeile: aString;
  mPair: TPair<string,string>;
  mPruefVzPtr: TMVerz;
  mDateien,mMessageText: TStringlist;
  mInifile : TIniFile;
  //----
  procedure Execute(aIsArchiv: Boolean);
  var
    i,mSatzNr: Integer;
  begin
    // Jede Datei nur einmal prüfen
    if mDateien.IndexOf(mPruefVzPtr.FileName) > -1
    then exit;

    mDateien.Add(mPruefVzPtr.FileName);
    mMessageText.Add(mArchiv);
    for mSatzNr := 1 to mPruefVzPtr.Anzahl do
    begin
      FillChar(mPruef,SizeOf(mPruef),0);

      if(not aIsArchiv)
      then LoadPruef(mSatzNr,mPruef)
      else LoadArPruef(mSatzNr,mPruef);

      LoadAnalyseart(AnalyseVz.ReadInt(mPruef.Analyseart), mAnSatz);
      mPruefKey := TPruefSatz.StaticGetPI(mPruef)+';'+IntToStr(mPruef.ULfd);
      mCSV_Zeile := mArchiv + ';'+IntToStr(mSatzNr)+';'+mPruefKey +';'+IntToStr(mAnSatz.Nummer)+';'+Strip(mAnSatz.Oberbegriff)+';'+IntToStr(mPruef.PaNr)+';'+cPruefStatus[TPruefStatus(mPruef.Status)];

      for I := 1 to Length(mPruef.Messwert)
      do mCSV_Zeile := mCSV_Zeile+';'+ FormatFloat('0.00000',mPruef.Messwert[i].Wert);

      if mCmpPruefSatzKeys.ContainsKey(mPruefKey)
      then begin
        FillChar(mAnSatz,SizeOf(mAnSatz),0);
        mPair := mCmpPruefSatzKeys.ExtractPair(mPruefKey);
        mDoppelte.Add(mPair.Value);
        mDoppelte.Add(mCSV_Zeile);
      end
      else mCmpPruefSatzKeys.Add(mPruefKey,mCSV_Zeile);
    end;//for
  end;
  //----
begin
  mCmpPruefSatzKeys:= TDictionary<string,string>.Create;
  mDoppelte:= TStringlist.Create;
  mMessageText := TStringlist.Create;
  mDateien := TStringlist.Create;
  try
    mHeute := now;
    mJahr := DateUtils.YearOf(mHeute);
    mMonat := DateUtils.MonthOf(mHeute);

    mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
    try
      // Nicht mehr als 24 zurück Monate zulassen
      mMonateZurueck:= Math.Min(24,mInifile.ReadInteger('Doppelte-Suchen','PruefMonateZurueck',6));
    finally
      mInifile.Free;
    end;

    mPruefVzPtr := PruefVz;
    mArchiv := Format('Laufend %d/%d',[mMonat,mJahr]);;
    Execute(false);

    OpenArchiv(GetMJ(mMonat,mJahr));
    mPruefVzPtr := ArPruefVz;
    mArchiv := Format('Archiv %d/%d',[mMonat,mJahr]);
    Execute(true);

    for j := 1 to mMonateZurueck do
    begin
      CalcMonatJahr(mMonat,mJahr);
      OpenArchiv(GetMJ(mMonat,mJahr));
      mPruefVzPtr := ArPruefVz;
      mArchiv := Format('Archiv %d/%d',[mMonat,mJahr]);
      Execute(true);
    end;

    mMessageText.Insert(0,'Suche nach doppelten Prüfsätzen abgeschlossen!');
    mMessageText.Insert(1,'Gesucht wurde in:');

    if(mDoppelte.Count > 0)
    then begin
      mHeader := 'Archiv;SatzNr;PI;ULfd;Analyse-Nr;Analyse;PA-Nr;Status';
      for I := 1 to Length(mPruef.Messwert)
      do mHeader := mHeader+';'+'Messwert '+IntToStr(i);

      mDoppelte.Insert(0,mHeader);
      mPath := IncludeTrailingPathDelimiter(NormDirVz) + 'Doppelte-Prüfsätze.csv';
      mDoppelte.SaveToFile(mPath);
      mMessageText.Add('Siehe: '+ mPath);
    end
    else mMessageText.Add('Keine doppelten Prüfsätze gefunden!');

    LadisMessage(mMessageText.Text, mtInformation);
  finally
    mDateien.Free;
    mMessageText.Free;
    mCmpPruefSatzKeys.Free;
    mDoppelte.Free;
  end;

end;

/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Sucht doppelte Proben-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Sucht doppelte Pruef-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Sucht doppelte Proben-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Sucht doppelte Pruef-Datensätze in den Laufenden Datensätzen und in den Archiven der, in der Ini gesetzten letzten Monate, und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Sucht doppelte Proben-Datensätze in den Laufenden Datensätzen und in den Archiven der letzten zwei Monate und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Sucht doppelte Pruef-Datensätze in den Laufenden Datensätzen und in den Archiven der letzten zwei Monate und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Sucht doppelte Pruef-Datensätze in den Laufenden Datensätzen und in den Archiven der letzten zwei Monate und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Sucht doppelte Pruef-Datensätze und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Sucht doppelte Pruef-Datensätze und schreibt diese in eine CSV-Datei.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Löscht die selektierten Daten aus mtPruef.
/// Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
/// Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Prüft, ob die Probenanalysen in der DB-Tabelle "probe_pruefauftrag" sind.
/// Wenn nicht, werden sie angelegt.
/// </summary>
/// <summary>
/// Speichert PA-Daten in die SafePA-DB-Tabellen
/// </summary>
/// <summary>
/// Sucht alle Datensätze aus der Tabelle „ProbenAnalyse” mit dem PA-Wert 0,
/// lädt dann die entsprechende Probe aus Ladis, nimmt aus dem Prüfauftrag-Array den PA-Wert
/// und setzt diesen in die Tabelle „ProbenAnalyse”.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Erstellt fehlende Proben aus DB-Daten
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Holt aus der Ladis.ini die Monate, die ab dem aktuellen Datum zurück berücksichtigt werden.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Eventuell müssen diese Listen aufgefrischt werden!
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Gelegentlich tauchen in Ladis Proben mit falschen Kunden und Analysen auf.
/// Wenn diese geöffnet und gespeichert werden, sind in den DB-Tabellen „ProbenAnalyse“ und „PerformanceInfo“ falsche Daten.
/// Diese werden hier jetzt gelöscht und mit korrigierten Werten neu erstellt.
/// </summary>
/// <summary>
/// Verwendet Kundenliste und Analysenliste, die beide Zeiger auf globale Listen sind.
/// Die Listen müssen vor Aufruf der Routine sortiert werden!
/// </summary>
/// <summary>
/// Es wird die Stored-Procedure "U_SafePA_RgNr" aufgerufen, die wie folgt funktioniert:
/// Alle Datensätze der View FakturPA_V mit @PaNr erhalten die Rechnungs-Nr. aus dem ersten Eintrag, der mit @PaNr übereinstimmt.
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Prüft, ob die PI-Nummern aus Probe_Prueftrag nicht in ProbeEx existieren.
/// Wenn, nicht wird der Ladis-Datensatz geladen.
/// Damit wird dann der fehlende Datensatz in ProbeEx angelegt.
/// </summary>
/// <summary>
/// Prüft, ob der PA gedruckt wurde.
/// Wenn nicht, wird eine E-Mail und die entsprechenden Kollegen gesendet.
/// </summary>
/// <summary>
/// Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
/// </summary>
/// <summary>
/// Ermittelt die PI Datum, ab der der Check für ProbeEx durchgeführt werden soll.
/// </summary>
/// <summary>
/// Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
/// </summary>
/// <summary>
/// Prueft, ob alle PI aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
/// <summary>
/// Prueft, ob alle Proben-Analysen aus der DB für einen Zeitraum, der in der Ladis.ini festgelegt wird, in Ladis existieren.
/// </summary>
end.
