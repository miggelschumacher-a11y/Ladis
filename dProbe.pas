unit dProbe;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Datasnap.DBClient, JvDataSource, uProbenAnalyse, uProbenAnalysePA,
  uHoneytrace, JvADOQuery, Typen, dDB;

type
  TAfterDelDup = reference to procedure(aDelProc: TADOStoredProc);

  TProbeData = class(TDataModule)
    qrArbeit: TADOQuery;
    prcD_ProbePruefauftragDuplikate: TADOStoredProc;
    prcD_PruefDuplikate: TADOStoredProc;
    prcD_ProbenDuplikate: TADOStoredProc;
    qrProbeDup: TADOQuery;
    qrProbepruefAuftragDup: TADOQuery;
    qrPruefDup: TADOQuery;
    Connection: TADOConnection;
    prcIU_SafePA: TADOStoredProc;
    prcD_SafePA: TADOStoredProc;
    qrPA_Master: TADOQuery;
    prcIU_SafePAPIAnalyse: TADOStoredProc;
    prcD_SafePAPIAnalyse: TADOStoredProc;
    prcD_Safe_PA_KundeNr: TADOStoredProc;
    prcD_SafePAPIAnalyse_PKPAU: TADOStoredProc;
    qrPA_Detail: TADOQuery;
    qrPruef: TADOQuery;
    qrPA_MD: TADOQuery;
    mtPA_Nachtragen: TClientDataSet;
    mtPA_NachtragenLfdNr: TSmallintField;
    mtPA_NachtragenFaktuPA: TIntegerField;
    mtPA_NachtragenFaktuPI: TStringField;
    mtPA_NachtragenPruefauftragPA: TIntegerField;
    mtPA_NachtragenPruefPA: TIntegerField;
    mtPA_NachtragenRechNr: TIntegerField;
    mtPA_NachtragenFaktuKundeNr: TIntegerField;
    prcU_SafePA_RgNr: TADOStoredProc;
    mtProbenAnalyse: TClientDataSet;
    mtProbenAnalyseAnalyseNr: TIntegerField;
    mtProbenAnalyseAnalysename: TStringField;
    mtProbenAnalysePA: TIntegerField;
    mtProbenAnalyseVersionNr: TSmallintField;
    qrPA: TADOQuery;
    mtProbenAnalyseInfo: TMemoField;
    mtProbenAnalyseUlfd: TIntegerField;
    mtProbenAnalysePAausPruef: TIntegerField;
    mtProbenAnalyseSelect: TSmallintField;
    mtProbenAnalyseNeuePA: TIntegerField;
    mtProbenAnalyseExists: TSmallintField;
    mtProbenAnalysePI: TLargeintField;
    prcIU_ProbenAnalyse: TADOStoredProc;
    qrProbenAnalyse: TADOQuery;
    prcD_ProbenAnalyse: TADOStoredProc;
    prcInc_SafePA_Version: TADOStoredProc;
    qrMaxVersion: TADOQuery;
    prcIU_Honeytrace: TADOStoredProc;
    prcU_HoneytraceAktiv: TADOStoredProc;
    qrHoneytrace: TADOQuery;
    mtProbenAnalyseFaktuPiDatum: TDateTimeField;
    mtProbenAnalyseFaktuPaDatum: TDateTimeField;
    mtProbenAnalysePruefPIdatum: TDateTimeField;
    mtProbenAnalysePruefPBdatum: TDateTimeField;
    mtProbenAnalyseProbePIdatum: TDateTimeField;
    mtProbenAnalyseFaktuDatum: TDateTimeField;
    qrProbeEx: TJvADOQuery;
    prcIU_ProbeEX: TADOStoredProc;
    prcD_ProbeEx: TADOStoredProc;
    prcD_SafePAPIAnalyse_PI_Ulfd: TADOStoredProc;
    qrFehlendeInSafePA: TADOQuery;
    qrFehlendeInSafePAPIAnalyse: TADOQuery;
    qrProbePruefauftrag: TADOQuery;
    qrProbe: TADOQuery;
    IU_ProbePruefauftrag: TADOStoredProc;
    prcTagesStatistik: TADOStoredProc;
    qrTagesStatistik: TADOQuery;
    prcD_Probe: TADOStoredProc;
    qrProbePruefauftrag_Exc_ProbeEx: TADOQuery;
    qrPAnichtGedruckt: TADOQuery;
    qrProbenAnalyseMinTermin: TADOQuery;
    prcSetProbeExPruefauftragGedrucktAm: TADOStoredProc;
    prcU_ProbenAnalyseKundeNr: TADOStoredProc;
    qrAllePIs: TADOQuery;
    qrAlleProbenAnalysen: TADOQuery;
    qrSafePA_FixPara: TADOQuery;
    prcD_SafePA_FixPara: TADOStoredProc;
    prcIU_SafePA_FixPara: TADOStoredProc;
    mtProbenAnalysePB: TLargeintField;
    mtProbenAnalysePBmitVersionsNr: TStringField;
    mtProbenAnalysePAausFaktu: TIntegerField;
    prcU_ProbenAnalyseAbschluss: TADOStoredProc;
    prcIU_Proben: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure ConnectionBeforeConnect(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure mtPA_NachtragenNewRecord(DataSet: TDataSet);
    procedure mtPANewRecord(DataSet: TDataSet);
    procedure mtPASelectGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtProbenAnalysePBmitVersionsNrGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtProbenAnalyseFaktuPiDatumGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  private
    fPruefWhere: TStringlist;
    fSafePA_Detail_Where: TStringlist;
    fSafePA_Master_Where: TStringlist;
    fSafePA_MD_Where: TStringlist;
    fProbenAnalyseWhere: TStringlist;
    fProbeExWhere: TStringlist;
    fProbePruefauftragWhere: TStringlist;
    fProbeWhere: TStringlist;
    fSafePA_FixParaWhere: TStringlist;
    function LadeProbeEx(aID: Integer; const aPI: string; aAngelegtAm: TDateTime; aMakeSql: TMakeSql; aLockType: TADOLockType = ltOptimistic): Boolean;
    procedure PrepHoneytraceModusWhereSql(aHoneytraceStatus: array of THoneytraceStatus); overload;
    procedure PrepProbeExID_WhereSql; overload;
    procedure PrepProbeExAbPI_WhereSql;
    procedure PrepProbeExAbDatum_WhereSql;
    procedure PrepProbeExPI_WhereSql;
    procedure PrepProbenAnalyseActiveWhereSql(aHoneytraceStatus: array of THoneytraceActive); overload;
    function LadeDatenPA_Detail(aSafePAPIAnalyse_ID: integer; const aPI: string; aAnalyseNr, aUlfd, aSafePA_MasterID: Integer): Boolean;
    function LadeDatenPA_FixPara(aSafePAFixPara_ID, aSafePAPIAnalyse_ID, aListenNr, aParaNummer: Integer): Boolean;
    function LadeDatenPA_Master(aSafePA_ID, aPANr, aPAVersion, aKundenNummer, aIsActive: integer): Boolean;
    function LadeDatenPA_MD(aSafePA_ID, aPANr, aPAVersion, aKundenNummer, aSafePAPIAnalyse_ID: integer; const aPI: string; aAnalyseNr, aUlfd, aIsActive: Integer): Boolean;
    function LadeProbenAnalyse(aID: Integer; aPI: int64; aUlfd, aPA: Integer; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceActiveStatus: array of THoneytraceActive): Boolean;
    function LadeProbe(aID: Integer; const aPI: string): Boolean;
    function LadeProbenPruefauftrag(aID: Integer; const aPI: string; aUlfd, aPA: Integer): Boolean;
    function MakeSqlPA_Detail: string;
    function MakeSqlPA_Master: string;
    function MakeSqlPA_MD: string;
    procedure PrepSafePA_Detail_AnalyseNr;
    procedure PrepSafePA_MD_AnalyseNr;
    procedure PrepSafePA_Detail_SafePA_ID;
    procedure PrepSafePA_MD_SafePA_ID;
    procedure PrepProbeWherePI;
    procedure PrepSafePA_Detail_PI;
    procedure PrepSafePA_MD_PI;
    procedure PrepSafePA_Detail_Ulfd;
    procedure PrepSafePA_IsActive;
    procedure PrepSafePA_MD_IsActive;
    procedure PrepSafePA_MD_Ulfd;
    procedure PrepSafePA_ID_Where;
    procedure PrepSafeSafePA_Detail_PAPIAnalyse_ID;
    procedure PrepSafeSafePA_MD_PAPIAnalyse_ID;
    procedure PrepSafePA_KundeNr_Where;
    procedure PrepSafePA_MD_KundeNr_Where;
    procedure PrepSafePA_MD_PaNr_Where;
    procedure PrepSafePA_PaNr_Where;
    function MakeProbeExSql: string;
    function MakeProbeExSqlNurPI: string;
    function MakePruefSql: string;
    procedure PrepPruefWherePbMitVersion;
    procedure PrepProbenAnalyseWhereID;
    procedure PrepProbenAnalyseWherePA;
    procedure PrepProbenAnalyseWherePI;
    procedure PrepProbenAnalyseWhereUlfd;
    procedure PrepProbePruefauftragWherePA;
    procedure PrepProbePruefauftragWherePI;
    procedure PrepProbePruefauftragWhereP_Ulfd;
    procedure PrepPruefWherePA;
    procedure PrepPruefWherePI;
    procedure PrepPruefWhereUlfd;
    function LadePruef(const aPI: string; aUlfd: Integer; const aPbMitVersion: string; aPA_Nr: Integer): Boolean;
    function MakeSqlHoneytrace(aHoneytraceFields: array of THoneytraceFields; aHoneytraceStatus: array of THoneytraceActive): string;
    function MakeSqlProbenAnalyse(aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive): string;
    function MakeSqlProbe: string;
    function MakeSqlProbePruefauftrag: string;
    function IU_Honeytrace: Integer;
    function MakePA_FixParaSql: string;
  public
    function SpeicherProbePruefauftrag(aPruefAuftrag: TPruefAuftrag; const aPI: string; aUlfd: Integer): Boolean; overload;
    function SpeicherProbePruefauftrag(aProbe: ProbenType): Boolean; overload;
    function LadeProbePI(const aPI: string): Boolean;
    function LadeProbenPruefauftragPA(aPA: Integer): Boolean;
    function LadeFehlendeSafeDetailPA(const aVonPI: string): Boolean;
    function LadeProbenPruefauftragPI(const aPI: string): Boolean;
    function LadeProbenPruefauftragPI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
    function LadeFehlendeSafePA(const aVonPI: string): Boolean;
    function LadeProbeExID(aID: Integer; aLockType: TADOLockType = ltOptimistic): Boolean;
    function LadeProbeExNurPIabPI(const aPI: string; aLockType: TADOLockType = ltOptimistic): Boolean;
    function LadeProbeExPI(const aPI: string; aLockType: TADOLockType = ltOptimistic): Boolean;
    function LadeProbeExAbPI(const aAbPI: string; aLockType: TADOLockType = ltOptimistic): Boolean; overload;
    procedure LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    function LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LoeschePaNr_KundeNr(aPaNr, aKundeNr: Integer): Boolean;
    function LoescheSafePAPIAnalyse_PI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
    function LadeProbeExAbDatum(aAbAngelegtAm: TDateTime; aLockType: TADOLockType = ltOptimistic): Boolean;
    function Loesche_PKPAU(aPaNr, aKundeNr, aAnalyseart, aUlfd: Integer; const aPI: string): Boolean;
    procedure LoeschePA_ID(aID: Integer);
    procedure LoescheProbenAnalyse(aID: Integer); overload;
    procedure LoescheProbenAnalyse(aPI: int64); overload;
    procedure LoescheProbenAnalyse(aPI: int64; aUlfd: Integer); overload;
    function LoeschePA_Nr(aPA_Nr: Integer): Boolean;
    function SetPA_AnalyseArt(aAnalyseart, aSafePAPIAnalyse_ID: Integer): Integer;
    function SetPA_Active(aIsActive, aSafePA_ID: Integer): Integer;
    function SetPA_Bemerkung(const aPA_Bemerkung: string; aSafePA_ID: Integer): Integer;
    function SetPA_KundenNr(aKundenNr, aSafePA_ID: integer): Integer;
    function SetPA_Nr(aPA_Nr, aSafePA_ID: Integer): Integer;
    function SetPA_PI(const aPI: string; aSafePAPIAnalyse_ID: Integer): Integer;
    function SetPA_PIPABemerkung(const aPIPABemerkung: string; aSafePAPIAnalyse_ID: Integer): Integer;
    /// <summary>
    /// Rechnungs-Nr. in SafePA setzen
    /// Alle Datensätzte mit @PaNr erhalten die Rechungs-Nr aus FakturPA_V.
    /// In der Abfrage für FakturPA_V wird nach @PaNr gesucht.
    /// Es wird der Wert aus dem ersten Eintrag verwendet
    /// Ein PA wird immer in einer Rechnung abgerechnet. 
    /// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein. 
    /// Ansonsten liegt ein Fehler vor.
    /// </summary>
    procedure SetPA_RechnungsNr(aPA_Nr: Integer); overload;
    function SetPA_RechnungsNr(aRechnungsnummer, aSafePA_ID: Integer): Integer; overload;
    function SetPA_Ulfd(aUlfd, aSafePAPIAnalyse_ID: Integer): Integer;
    function SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
    procedure LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
    procedure LoeschePA_PAPI_SafePA_ID(aSafePA_ID: integer);
    function SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aSafePAPIAnalyse_ID: Integer = 0): Integer;
    function LadePA_PaNr_isActive(aPaNr, aIsActive: integer): Boolean;
    function LadePA_Detail_SafePAPIAnalyse_ID(aSafePAPIAnalyse_ID: integer): Boolean;
    function LadePA_MD_SafePAPIAnalyse_ID(aSafePAPIAnalyse_ID: integer): Boolean;
    function LadePA_Detail_SafePA_ID(aSafePA_ID: integer): Boolean;
    function LadePA_MD_PaNr(aPANr: integer): Boolean;
    function LadePA_MD_PA_Status(aPANr, aAktiv: integer): Boolean;
    function LadePA_MD_PI_PaNr_Ulfd(const aPI: string; aPANr, aUlfd: integer): Boolean;
    function LadePA_MD_PAU(const aPI: string; aAnalyseNr, aUlfd: Integer): Boolean;
    function LadePA_MD_PI(const aPI: string): Boolean;
    function LadePA_MD_PI_IsActive(const aPI: string; aIsActive: Integer): Boolean;
    function LadePA_MD_PK(aPANr, aKundenNr: integer): Boolean;
    function LadePA_MD_SafePA_ID(aSafePA_ID: integer): Boolean;
    function LadePA_PAU(const aPI: string; aAnalyseNr, aUlfd: Integer): Boolean;
    function LadePA_Detail_PI(const aPI: string): Boolean;
    function LadePA_MasterID(aSafePA_ID: Integer): Boolean;
    function LadePA_PK(aPaNr, aKundenNummer: integer): Boolean;
    procedure IncVersionsNr(aSafePA_ID: integer; aIncBy: integer = 1);
    procedure SetVersionsNr(aSafePA_ID, aVersionsNr: integer);
    procedure SetVersionsNrPA(aSafePA_ID, aVersionsNr, aPA_Nr: integer);
    function LadePruef_PBmitVersion(const aPbMitVersion: string): Boolean;
    function LadePruef_PA(aPA_Nr: Integer): Boolean;
    function LadePruef_PU(const aPI: string; aUlfd: Integer): Boolean;
    function LadePA(aVonPI: int64; aBisPI: int64 = 0): Boolean;
    function LadeProbenAnalysePA(aPA: Integer; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive): Boolean;
    function LadeProbenAnalysePI(aPI: int64; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive): Boolean;
    function LadeProbenAnalysePI_Ulfd(aPI: int64; aUlfd: Integer; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceActiveStatus: array of THoneytraceActive): Boolean;
    function IU_ProbenAnalyse(aPI: int64; aUlfd, aPA: Integer; aHoneytrace: THoneytraceModus; const aPI_PA_Bemerkung, aTerminZeit, aAngelegtVon, aPB_Nr: string; aPDF_DB_Ref: Integer; const aPB_PDF_Name: string; aIsActive, aGesamtergebnis, aAnalyseNr, aStatus, aPruefErgebnis, aAbgesendet: Integer; const aProdukt: string; aFibuAusgegeben, aFuerKunde, aNachuntersuchNr, aWennDannTabNr, aTempSnr, aABSent, aStatusLabor, aFuerKundeZ1, aFuerKundeZ2, aZusatzPB4KundNr, aGenehmigt: Integer; aTerminDatum: TDateTime; aUnterschriftNr, aAkkreditiert, aUnterauftrag, aUnterauftragWer, aBeginn_Wer, aEnde_Wer: Integer; aEnde_Datum: TDateTime; const aBeurteilung: string; aErfassKz: Integer; aBeginn_Datum, aAbschluss_Datum: TDateTime; const aBeginn_Zeit, aEnde_Zeit, aKundenAuftrag: string; aVersandDatum: TDateTime; const aHistorie: string; aPBGenehmigung_Genehmigt, aPBGenehmigung_Wer: Integer; aPBGenehmigung_Datum: TDateTime; const aPBGenehmigung_Zeit: string; aPiInLabor_Status, aPiInLabor_WerIn: Integer;
        aPiInLabor_DatumIn: TDateTime; const aPiInLabor_ZeitIn: string; aPiInLabor_WerAus: Integer; aPiInLabor_DatumAus: TDateTime; const aPiInLabor_ZeitAus: string; aStandardTextVerwenden: Integer; aPOA: int64; aPruefauftragKategorie, aErgebnisTextNr1, aErgebnisTextNr2, aErgebnisTextNr3, aErgebnisTextNr4, aErgebnisTextNr5, aPI_Lfd, aKundeNr: Integer; aID: Integer = 0): Integer;
    procedure U_ProbenAnalyseAbschluss(aPI: int64; aUlfd: Integer; aAbschluss_Datum: TDateTime; aStatus: Integer; aID: Integer = 0);
    procedure D_SafePAFixPara(aSafePAPIAnalyse_ID: Integer);
    function IU_SafePAFixPara(aSafePAPIAnalyse_ID, aParaNummer, aListenNr: Integer; aID: Integer = 0): Integer;
    function U_ProbenAnalysePB_VersionNR(aID: Integer; const aPB_Nr: string; aVersionNr: Integer): Integer;
    function U_ProbenAnalysePB_PDF_ID(aID, aPDF_DB_Ref: Integer): Integer;
    function I_Honeytrace(aFK_ProbenAnalyse: Integer; const aJson, aDateiPfad, aJsonName, aAngelegtVon: string; aAngelegtAm: TDateTime): Integer;
    procedure SetProbenAnalyseHoneytrace(aID: Integer; aHoneytrace: THoneytraceModus);
    procedure SetProbenAnalysePA(aID, aPA: Integer);
    function GetMaxVersion(aPA: Integer): Integer;
    procedure U_HoneytraceActiveByFK(aFK_ProbenAnalyse, aActive: Integer);
    procedure U_HoneytraceActiveByID(aID, aActive: Integer);
    procedure U_HoneytraceResponseFields(aID: Integer; const aTilkalID, aTilkalHash: string); overload;
    procedure U_HoneytraceStatus(aID: Integer; aHoneytraceStatus: THoneytraceStatus); overload;
    procedure U_HoneytraceResponseFields(aID: Integer; const aTilkalID, aTilkalHash: string; aHoneytraceStatus: THoneytraceStatus); overload;
    function LadeHoneytrace(aID, aFK_ProbenAnalyse: Integer; aHoneytraceActiveStatus: array of THoneytraceActive; aHoneytraceStatus: array of THoneytraceStatus; aHoneytraceFields: array of THoneytraceFields): Boolean;
    function LadeHoneytraceForTilkal: Boolean;
    procedure LoescheProbeExID(aID: Integer);
    procedure LoescheProbePI(const aPI, aBenutzer: string);
    class procedure StaticLoescheProbePI(const aPI, aBenutzer: string); static;
    class procedure StaticLoescheProbeEx(aID: Integer); overload; static;
    class procedure StaticLoescheProbeEx(const aPI: string); overload; static;
    procedure LoescheProbeExPI(const aPI: string);
    function IU_ProbeEx(aID: Integer; const aPI: string; aAngelegtAm: TDateTime; const aAngelegtVon, aProduktbezeichnung3, aHoneytraceBatch: string; aPruefauftragGedrucktAm, aPIDat: TDateTime; aPI_Lfd, aKundenNummer0, aKundenNummer1, aKundenNummer2, aKopieNr: Integer; const aStrukturKey: string; aAbgeschlossen, aGesamtergebnis, aVorlaeufigKz: Integer; aPVDatum, aTerminDatum: TDateTime; const aTerminZeit: string; aPVLfd, aErfassKz: Integer; aProbenEingangDatum, aVerfallDatum: TDateTime; aEingangPer, aVerpackung: Integer; const aAnzahlStr, aTemperaturStr, aSichtpruefung, aInfos, aProdukt, aCharge1, aCharge2, aCharge3, aProbenentnahme, aIntFirma, aIntLandKz: string; aLagerraumKz: Integer; const aHerkunftslandKz, aIntKopierGrund, aPaBemerkung, aHistorie, aVersenderLand: string; aSicherung: Integer; const aSiegelnummer: string; aProbenlagerzeit: Integer): Integer; overload;
    procedure LadeTagesStatistik(aDatum: TDateTime; aAbKundeGroesser: Integer = 10000);
    function LadeProbePruefauftragNotExistInProbeEx(aPI_Datum: TDateTime): Boolean;
    function LadePA_NichtGedruckt(const aVonPI: string): Boolean;
    function HoleProbenAnalyseMinTermin(aPI: Int64): TDateTime;
    procedure ResetProbeExPruefauftragGedrucktAm(aID: Integer); overload;
    procedure ResetProbeExPruefauftragGedrucktAm(const aPI: string); overload;
    procedure SetProbeExPruefauftragGedrucktAm(aID: Integer; aDatum: TDatetime; const aAnwender: string); overload;
    procedure SetProbeExPruefauftragGedrucktAm(const aPI: string; aDatum: TDatetime; const aAnwender: string); overload;
    procedure SetProbenAnalyseKundeNr(aID, aKundeNr: Integer); overload;
    procedure SetProbenAnalyseKundeNr(const aPI: string; aUlfd, aKundeNr: Integer); overload;
    function AllePIausDB(const aVonPI: string): Boolean;
    function AllePollenAnalysenAusDB(const aVonPI: string): Boolean;
    function IU_Probe(aID: Integer; const aPI: string; aPI_Dat: TDateTime; aPI_Lfd, aKundeNr0, aKundeNr1, aKundeNr2, aKopieNr: Integer; const aStrukturKey: string; aAbgeschlossen, aGesamtergebnis, aVorlaeufigKz: Integer; aPVDat: TDateTime; aPVLfd, aReserve1, aErfassKz: Integer; aProbenEingang, aVerfallDat: TDateTime; aEingangPer, aVerpackung: Integer; const aAnzahl, aTemperatur: string; aSicherung: Integer; const aSichtpruefung, aInfos, aProdukt, aCharge1, aCharge2, aProbenentnahme: string; aTerminDat: TDateTime; const aTerminZeit, aIntFirma, aIntLandKz: string; aLagerraumKz: Integer; const aHerkunftslandKz, aIntKopierGrund, aPaBemerkung, aSiegelnummer: string; aProbenlagerzeit: Integer; const aHistorie, aVersenderLand: string): Integer;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException, uProbe, Calls, JclStrings, uConvertDatum, Sonstig, Variants;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbeData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbeData.AllePIausDB(const aVonPI: string): Boolean;
begin
  try
    qrAllePIs.Close;
    qrAllePIs.Parameters.ParamByName('VonPI').Value := aVonPI;
    // Nur Proben bis zum aktuellem Datum laden
    qrAllePIs.Parameters.ParamByName('BisPI').Value := TProbe.StaticDateToPI(now,9999);
    qrAllePIs.Open;
    result := not qrAllePIs.IsEmpty;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.AllePIausDB'+#13#10+E.Message);
  end;
end;

function TProbeData.AllePollenAnalysenAusDB(const aVonPI: string): Boolean;
begin
  try
    qrAlleProbenAnalysen.Close;
    qrAlleProbenAnalysen.Parameters.ParamByName('VonPI').Value := aVonPI;
    qrAlleProbenAnalysen.Parameters.ParamByName('BisPI').Value := TProbe.StaticDateToPI(now,9999);
    qrAlleProbenAnalysen.Open;
    result := not qrAlleProbenAnalysen.IsEmpty;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.AllePollenAnalysenAusDB'+#13#10+E.Message);
  end;
end;

procedure TProbeData.ConnectionBeforeConnect(Sender: TObject);
begin
  Connection.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TProbeData.DataModuleCreate(Sender: TObject);
begin
  fProbeWhere:= TStringList.Create;
  fProbePruefauftragWhere:= TStringList.Create;
  fProbeExWhere:= TStringList.Create;
  fPruefWhere := TStringList.Create();
  fProbenAnalyseWhere := TStringList.Create();
  fSafePA_MD_Where := TStringlist.Create;
  fSafePA_Master_Where := TStringlist.Create;
  fSafePA_Detail_Where := TStringlist.Create;
  prcD_ProbePruefauftragDuplikate.Parameters.Refresh;
  prcD_ProbenDuplikate.Parameters.Refresh;
  prcD_PruefDuplikate.Parameters.Refresh;
  prcIU_SafePA.Parameters.Refresh;
  prcD_SafePA.Parameters.Refresh;
  prcIU_SafePAPIAnalyse.Parameters.Refresh;
  prcD_SafePAPIAnalyse.Parameters.Refresh;
  prcD_Safe_PA_KundeNr.Parameters.Refresh;
  prcD_SafePAPIAnalyse_PKPAU.Parameters.Refresh;
  prcD_ProbenAnalyse.Parameters.Refresh;
  mtPA_Nachtragen.CreateDataSet;
  mtProbenAnalyse.CreateDataset;
end;

procedure TProbeData.DataModuleDestroy(Sender: TObject);
begin
  fProbeWhere.Free;
  fProbePruefauftragWhere.Free;
  fProbeExWhere.Free;
  fPruefWhere.Free;
  fProbenAnalyseWhere.Free;
  fSafePA_Master_Where.Free;
  fSafePA_Detail_Where.Free;
  fSafePA_MD_Where.Free;
end;

procedure TProbeData.D_SafePAFixPara(aSafePAPIAnalyse_ID: Integer);
begin
  try
    prcD_SafePA_FixPara.Parameters.Refresh;
    prcD_SafePA_FixPara.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcD_SafePA_FixPara.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.D_SafePAFixPara'+#13#10+E.Message);
  end;
end;

function TProbeData.GetMaxVersion(aPA: Integer): Integer;
begin
  qrMaxVersion.Close;
  qrMaxVersion.Parameters.ParamByName('PA').Value := aPA;
  qrMaxVersion.Open;
  Result := qrMaxVersion.FieldByName('MaxVersion').AsInteger;
  qrMaxVersion.Close;
end;

function TProbeData.HoleProbenAnalyseMinTermin(aPI: Int64): TDateTime;
var
  mDatum: TDatetime;
begin
  try
    try
      qrProbenAnalyseMinTermin.Close;
      qrProbenAnalyseMinTermin.Parameters.ParamByName('PI').Value := aPI;
      qrProbenAnalyseMinTermin.Open;

      if qrProbenAnalyseMinTermin.IsEmpty
      then begin
        result := TConvertDatum.Static_GetLadisMinDateTime;
        exit;
      end;//if

      result :=  TConvertDatum.StaticIntDateToDateTime(TConvertDatum.Static_DbDateStrToInt(qrProbenAnalyseMinTermin.FieldByName('MinTermin').AsString));
    except on E: Exception
      do raise ELadisException.Create('TProbeData.GetProbenAnalyseMinTermin'+#13#10+E.Message);
    end;
  finally
    qrProbenAnalyseMinTermin.Close;
  end;
end;

procedure TProbeData.IncVersionsNr(aSafePA_ID: integer; aIncBy: integer = 1);
begin
  try
    prcInc_SafePA_Version.Parameters.Refresh;
    prcInc_SafePA_Version.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcInc_SafePA_Version.Parameters.ParamByName('@Inc').Value := aIncBy;
    prcInc_SafePA_Version.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.IncVersionsNr'+#13#10+E.Message);
  end;
end;

function TProbeData.IU_Honeytrace: Integer;
begin
  try
    prcIU_Honeytrace.ExecProc;
    result := prcIU_Honeytrace.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.IU_Honeytrace'+#13#10+E.Message);
  end;
end;

function TProbeData.IU_Probe(aID: Integer; const aPI: string; aPI_Dat: TDateTime; aPI_Lfd, aKundeNr0, aKundeNr1, aKundeNr2, aKopieNr: Integer; const aStrukturKey: string; aAbgeschlossen, aGesamtergebnis, aVorlaeufigKz: Integer; aPVDat: TDateTime; aPVLfd, aReserve1, aErfassKz: Integer; aProbenEingang, aVerfallDat: TDateTime; aEingangPer, aVerpackung: Integer; const aAnzahl, aTemperatur: string; aSicherung: Integer; const aSichtpruefung, aInfos, aProdukt, aCharge1, aCharge2, aProbenentnahme: string; aTerminDat: TDateTime; const aTerminZeit, aIntFirma, aIntLandKz: string; aLagerraumKz: Integer; const aHerkunftslandKz, aIntKopierGrund, aPaBemerkung, aSiegelnummer: string; aProbenlagerzeit: Integer; const aHistorie, aVersenderLand: string): Integer;
begin
  try
    prcIU_Proben.Parameters.Refresh;
    prcIU_Proben.Parameters.ParamByName('@PiNr').Value := aPI;
    prcIU_Proben.Parameters.ParamByName('@PIDat').Value := aPI_Dat;
    prcIU_Proben.Parameters.ParamByName('@PILfd').Value := aPI_Lfd;
    prcIU_Proben.Parameters.ParamByName('@KundenNummer0').Value := aKundeNr0;
    prcIU_Proben.Parameters.ParamByName('@KundenNummer1').Value := aKundeNr1;
    prcIU_Proben.Parameters.ParamByName('@KundenNummer2').Value := aKundeNr2;
    prcIU_Proben.Parameters.ParamByName('@KopieNr').Value := aKopieNr;
    prcIU_Proben.Parameters.ParamByName('@StrukturKey').Value := aStrukturKey;
    prcIU_Proben.Parameters.ParamByName('@Abgeschlossen').Value := aAbgeschlossen;
    prcIU_Proben.Parameters.ParamByName('@Gesamtergebnis').Value := aGesamtergebnis;
    prcIU_Proben.Parameters.ParamByName('@VorlaeufigKz').Value := aVorlaeufigKz;
    prcIU_Proben.Parameters.ParamByName('@PVDat').Value := aPVDat;
    prcIU_Proben.Parameters.ParamByName('@PVLfd').Value := aPVLfd;
    prcIU_Proben.Parameters.ParamByName('@Reserve1').Value := aReserve1;
    prcIU_Proben.Parameters.ParamByName('@ErfassKz').Value := aErfassKz;
    prcIU_Proben.Parameters.ParamByName('@ProbenEingang').Value := aProbenEingang;
    prcIU_Proben.Parameters.ParamByName('@VerfallDat').Value := aVerfallDat;
    prcIU_Proben.Parameters.ParamByName('@EingangPer').Value := aEingangPer;
    prcIU_Proben.Parameters.ParamByName('@Verpackung').Value := aVerpackung;
    prcIU_Proben.Parameters.ParamByName('@Anzahl').Value := aAnzahl;
    prcIU_Proben.Parameters.ParamByName('@Temperatur').Value := aTemperatur;
    prcIU_Proben.Parameters.ParamByName('@Sicherung').Value := aSicherung;
    prcIU_Proben.Parameters.ParamByName('@Sichtpruefung').Value := aSichtpruefung;
    prcIU_Proben.Parameters.ParamByName('@Infos').Value := aInfos;
    prcIU_Proben.Parameters.ParamByName('@Produkt').Value := aProdukt;
    prcIU_Proben.Parameters.ParamByName('@Charge1').Value := aCharge1;
    prcIU_Proben.Parameters.ParamByName('@Charge2').Value := aCharge2;
    prcIU_Proben.Parameters.ParamByName('@Probenentnahme').Value := aProbenentnahme;
    prcIU_Proben.Parameters.ParamByName('@TerminDat').Value := aTerminDat;
    prcIU_Proben.Parameters.ParamByName('@TerminZeit').Value := aTerminZeit;
    prcIU_Proben.Parameters.ParamByName('@IntFirma').Value := aIntFirma;
    prcIU_Proben.Parameters.ParamByName('@IntLandKz').Value := aIntLandKz;
    prcIU_Proben.Parameters.ParamByName('@LagerraumKz').Value := aLagerraumKz;
    prcIU_Proben.Parameters.ParamByName('@HerkunftslandKz').Value := aHerkunftslandKz;
    prcIU_Proben.Parameters.ParamByName('@IntKopierGrund').Value := aIntKopierGrund;
    prcIU_Proben.Parameters.ParamByName('@PaBemerkung').Value := aPaBemerkung;
    prcIU_Proben.Parameters.ParamByName('@Siegelnummer').Value := aSiegelnummer;
    prcIU_Proben.Parameters.ParamByName('@Probenlagerzeit').Value := aProbenlagerzeit;
    prcIU_Proben.Parameters.ParamByName('@Historie').Value := aHistorie;
    prcIU_Proben.Parameters.ParamByName('@VersenderLand').Value := aVersenderLand;
    prcIU_Proben.ExecProc;
    result := prcIU_Proben.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.IU_Probe'+#13#10+E.Message);
  end;
end;

function TProbeData.IU_ProbeEx(aID: Integer; const aPI: string; aAngelegtAm: TDateTime; const aAngelegtVon, aProduktbezeichnung3, aHoneytraceBatch: string; aPruefauftragGedrucktAm, aPIDat: TDateTime; aPI_Lfd, aKundenNummer0, aKundenNummer1, aKundenNummer2, aKopieNr: Integer; const aStrukturKey: string; aAbgeschlossen, aGesamtergebnis, aVorlaeufigKz: Integer; aPVDatum, aTerminDatum: TDateTime; const aTerminZeit: string; aPVLfd, aErfassKz: Integer; aProbenEingangDatum, aVerfallDatum: TDateTime; aEingangPer, aVerpackung: Integer; const aAnzahlStr, aTemperaturStr, aSichtpruefung, aInfos, aProdukt, aCharge1, aCharge2, aCharge3, aProbenentnahme, aIntFirma, aIntLandKz: string; aLagerraumKz: Integer; const aHerkunftslandKz, aIntKopierGrund, aPaBemerkung, aHistorie, aVersenderLand: string; aSicherung: Integer; const aSiegelnummer: string; aProbenlagerzeit: Integer): Integer;
begin
  try
    prcIU_ProbeEx.Parameters.Refresh;
    prcIU_ProbeEx.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ProbeEx.Parameters.ParamByName('@PI').Value := aPI;
    prcIU_ProbeEx.Parameters.ParamByName('@AngelegtAm').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aAngelegtAm),
                                                                                                                    true // Gibt null zurueck bei ungültigem Datum
                                                                                                                    );
    prcIU_ProbeEx.Parameters.ParamByName('@PruefauftragGedrucktAm').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aPruefauftragGedrucktAm),
                                                                                                                  true // Gibt null zurueck bei ungültigem Datum
                                                                                                                  );
    prcIU_ProbeEx.Parameters.ParamByName('@PIDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aPIDat),
                                                                                                 true // Gibt null zurueck bei ungültigem Datum
                                                                                                 );
    prcIU_ProbeEx.Parameters.ParamByName('@PVDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aPVDatum),
                                                                                                 true // Gibt null zurueck bei ungültigem Datum
                                                                                                 );
    prcIU_ProbeEx.Parameters.ParamByName('@ProbenEingang').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aProbenEingangDatum),
                                                                                                       true // Gibt null zurueck bei ungültigem Datum
                                                                                                       );
    prcIU_ProbeEx.Parameters.ParamByName('@VerfallDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aVerfallDatum),
                                                                                                      true // Gibt null zurueck bei ungültigem Datum
                                                                                                      );
    prcIU_ProbeEx.Parameters.ParamByName('@TerminDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aTerminDatum),
                                                                                                     true // Gibt null zurueck bei ungültigem Datum
                                                                                                     );
    prcIU_ProbeEx.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    prcIU_ProbeEx.Parameters.ParamByName('@Produktbezeichnung3').Value := aProduktbezeichnung3;
    prcIU_ProbeEx.Parameters.ParamByName('@HoneytraceBatch').Value := aHoneytraceBatch;
    prcIU_ProbeEx.Parameters.ParamByName('@PILfd').Value := aPI_Lfd;
    prcIU_ProbeEx.Parameters.ParamByName('@KundenNummer0').Value := aKundenNummer0;
    prcIU_ProbeEx.Parameters.ParamByName('@KundenNummer1').Value := aKundenNummer1;
    prcIU_ProbeEx.Parameters.ParamByName('@KundenNummer2').Value := aKundenNummer2;
    prcIU_ProbeEx.Parameters.ParamByName('@KopieNr').Value := aKopieNr;
    prcIU_ProbeEx.Parameters.ParamByName('@StrukturKey').Value := aStrukturKey;
    prcIU_ProbeEx.Parameters.ParamByName('@Abgeschlossen').Value := aAbgeschlossen;
    prcIU_ProbeEx.Parameters.ParamByName('@Gesamtergebnis').Value := aGesamtergebnis;
    prcIU_ProbeEx.Parameters.ParamByName('@VorlaeufigKz').Value := aVorlaeufigKz;
    prcIU_ProbeEx.Parameters.ParamByName('@PVLfd').Value := aPVLfd;
    prcIU_ProbeEx.Parameters.ParamByName('@ErfassKz').Value := aErfassKz;
    prcIU_ProbeEx.Parameters.ParamByName('@EingangPer').Value := aEingangPer;
    prcIU_ProbeEx.Parameters.ParamByName('@Verpackung').Value := aVerpackung;
    prcIU_ProbeEx.Parameters.ParamByName('@Anzahl').Value := aAnzahlStr;
    prcIU_ProbeEx.Parameters.ParamByName('@Temperatur').Value := aTemperaturStr;
    prcIU_ProbeEx.Parameters.ParamByName('@Sicherung').Value := aSicherung;
    prcIU_ProbeEx.Parameters.ParamByName('@Sichtpruefung').Value := aSichtpruefung;
    prcIU_ProbeEx.Parameters.ParamByName('@Infos').Value := aInfos;
    prcIU_ProbeEx.Parameters.ParamByName('@Produkt').Value := aProdukt;
    prcIU_ProbeEx.Parameters.ParamByName('@Charge1').Value := aCharge1;
    prcIU_ProbeEx.Parameters.ParamByName('@Charge2').Value := aCharge2;
    prcIU_ProbeEx.Parameters.ParamByName('@Charge3').Value := aCharge3;
    prcIU_ProbeEx.Parameters.ParamByName('@Probenentnahme').Value := aProbenentnahme;
    prcIU_ProbeEx.Parameters.ParamByName('@TerminZeit').Value := aTerminZeit;
    prcIU_ProbeEx.Parameters.ParamByName('@IntFirma').Value := aIntFirma;
    prcIU_ProbeEx.Parameters.ParamByName('@IntLandKz').Value := aIntLandKz;
    prcIU_ProbeEx.Parameters.ParamByName('@LagerraumKz').Value := aLagerraumKz;
    prcIU_ProbeEx.Parameters.ParamByName('@HerkunftslandKz').Value := aHerkunftslandKz;
    prcIU_ProbeEx.Parameters.ParamByName('@IntKopierGrund').Value := aIntKopierGrund;
    prcIU_ProbeEx.Parameters.ParamByName('@PaBemerkung').Value := aPaBemerkung;
    prcIU_ProbeEx.Parameters.ParamByName('@Siegelnummer').Value := aSiegelnummer;
    prcIU_ProbeEx.Parameters.ParamByName('@Probenlagerzeit').Value := aProbenlagerzeit;
    prcIU_ProbeEx.Parameters.ParamByName('@Historie').Value := aHistorie;
    prcIU_ProbeEx.Parameters.ParamByName('@VersenderLand').Value := aVersenderLand;
    prcIU_ProbeEx.ExecProc;
    result := prcIU_ProbeEx.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.IU_ProbeEX'+#13#10+E.Message);
  end;
end;

function TProbeData.IU_ProbenAnalyse(aPI: int64; aUlfd, aPA: Integer; aHoneytrace: THoneytraceModus; const aPI_PA_Bemerkung, aTerminZeit, aAngelegtVon, aPB_Nr: string; aPDF_DB_Ref: Integer; const aPB_PDF_Name: string; aIsActive, aGesamtergebnis, aAnalyseNr, aStatus, aPruefErgebnis, aAbgesendet: Integer; const aProdukt: string; aFibuAusgegeben, aFuerKunde, aNachuntersuchNr, aWennDannTabNr, aTempSnr, aABSent, aStatusLabor, aFuerKundeZ1, aFuerKundeZ2, aZusatzPB4KundNr, aGenehmigt: Integer; aTerminDatum: TDateTime; aUnterschriftNr, aAkkreditiert, aUnterauftrag, aUnterauftragWer, aBeginn_Wer, aEnde_Wer: Integer; aEnde_Datum: TDateTime; const aBeurteilung: string; aErfassKz: Integer; aBeginn_Datum, aAbschluss_Datum: TDateTime; const aBeginn_Zeit, aEnde_Zeit, aKundenAuftrag: string; aVersandDatum: TDateTime; const aHistorie: string; aPBGenehmigung_Genehmigt, aPBGenehmigung_Wer: Integer; aPBGenehmigung_Datum: TDateTime; const aPBGenehmigung_Zeit: string; aPiInLabor_Status, aPiInLabor_WerIn:
    Integer; aPiInLabor_DatumIn: TDateTime; const aPiInLabor_ZeitIn: string; aPiInLabor_WerAus: Integer; aPiInLabor_DatumAus: TDateTime; const aPiInLabor_ZeitAus: string; aStandardTextVerwenden: Integer; aPOA: int64; aPruefauftragKategorie, aErgebnisTextNr1, aErgebnisTextNr2, aErgebnisTextNr3, aErgebnisTextNr4, aErgebnisTextNr5, aPI_Lfd, aKundeNr: Integer; aID: Integer = 0): Integer;
begin
  try
    prcIU_ProbenAnalyse.Parameters.Refresh;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PI').Value := IntToStr(aPI);
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PA').Value := aPA;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Honeytrace').Value := Integer(aHoneytrace);
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PI_PA_Bemerkung').Value := aPI_PA_Bemerkung;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PB_Nr').Value := aPB_Nr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@RefPDF').Value := aPDF_DB_Ref;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PB_PDF_Name').Value := aPB_PDF_Name;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@isActive').Value := aIsActive;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Produkt').Value := aProdukt;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@GesamtErgebnis').Value := aGesamtergebnis;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Art').Value := aAnalyseNr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Status').Value := aStatus;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PruefErgebnis').Value := aPruefErgebnis;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Abgesendet').Value := aAbgesendet;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@FibuAusgegeben').Value := aFibuAusgegeben;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@FuerKunde').Value := aFuerKunde;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@NachuntersuchNr').Value := aNachuntersuchNr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@WennDannTabNr').Value := aWennDannTabNr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@TerminDat').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aTerminDatum),
                                                                                                           true // Gibt null zurueck bei ungültigem Datum
                                                                                                          );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@TerminZeit').Value := aTerminZeit;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@TempSnr').Value := aTempSnr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ABSent').Value := aABSent;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@StatusLabor').Value := aStatusLabor;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@FuerKundeZ1').Value := aFuerKundeZ1;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@FuerKundeZ2').Value := aFuerKundeZ2;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Genehmigt').Value := aGenehmigt;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ZusatzPB4KundNr').Value := aZusatzPB4KundNr;

    prcIU_ProbenAnalyse.Parameters.ParamByName('@UnterschriftNr').Value := aUnterschriftNr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Akkreditiert').Value := aAkkreditiert;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Unterauftrag').Value := aUnterauftrag;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@UnterauftragWer').Value := aUnterauftragWer;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Beginn_Wer').Value := aBeginn_Wer;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Beginn_Datum').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aBeginn_Datum),
                                                                                                              true // Gibt null zurueck bei ungültigem Datum
                                                                                                              );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Beginn_Zeit').Value := aBeginn_Zeit;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Ende_Wer').Value := aEnde_Wer;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Ende_Datum').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aEnde_Datum),
                                                                                                            true // Gibt null zurueck bei ungültigem Datum
                                                                                                            );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Ende_Zeit').Value := aEnde_Zeit;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Beurteilung').Value := aBeurteilung;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@AbschlussDat').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aAbschluss_Datum),
                                                                                                              true // Gibt null zurueck bei ungültigem Datum
                                                                                                              );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ErfassKz').Value := aErfassKz;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@KundenAuftrag').Value := aKundenAuftrag;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@VersandDatum').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aVersandDatum),
                                                                                                              true // Gibt null zurueck bei ungültigem Datum
                                                                                                              );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Historie').Value := aHistorie;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PBGenehmigung_Genehmigt').Value := aPBGenehmigung_Genehmigt;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PBGenehmigung_Wer').Value := aPBGenehmigung_Wer;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PBGenehmigung_Datum').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aPBGenehmigung_Datum),
                                                                                                                     true // Gibt null zurueck bei ungültigem Datum
                                                                                                                    );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PBGenehmigung_Zeit').Value := aPBGenehmigung_Zeit;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_Status').Value := aPiInLabor_Status;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_WerIn').Value := aPiInLabor_WerIn;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_DatumIn').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aPiInLabor_DatumIn),
                                                                                                                   true // Gibt null zurueck bei ungültigem Datum
                                                                                                                   );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_ZeitIn').Value := aPiInLabor_ZeitIn;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_WerAus').Value := aPiInLabor_WerAus;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_DatumAus').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aPiInLabor_DatumAus),
                                                                                                                    true // Gibt null zurueck bei ungültigem Datum
                                                                                                                    );
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PiInLabor_ZeitAus').Value := aPiInLabor_ZeitAus;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@StandardTextVerwenden').Value := aStandardTextVerwenden;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@POA').Value := aPOA;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PruefauftragKategorie').Value := aPruefauftragKategorie;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ErgebnisTextNr1').Value := aErgebnisTextNr1;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ErgebnisTextNr2').Value := aErgebnisTextNr2;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ErgebnisTextNr3').Value := aErgebnisTextNr3;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ErgebnisTextNr4').Value := aErgebnisTextNr4;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ErgebnisTextNr5').Value := aErgebnisTextNr5;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PI_Lfd').Value := aPI_Lfd;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PbNr').Value := aPb_Nr;
    prcIU_ProbenAnalyse.ExecProc;
    result := prcIU_ProbenAnalyse.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_ProbenAnalyse'+#13#10+E.Message);
  end;
end;

function TProbeData.IU_SafePAFixPara(aSafePAPIAnalyse_ID, aParaNummer, aListenNr: Integer; aID: Integer = 0): Integer;
var
  mParameter: TParameter;
begin
  try
    prcIU_SafePA_FixPara.Parameters.Refresh;
    prcIU_SafePA_FixPara.Parameters.ParamByName('@SafePAFixParaID').Value := aID;
    prcIU_SafePA_FixPara.Parameters.ParamByName('@SafePAPIAnalyseID').Value := aSafePAPIAnalyse_ID;
    prcIU_SafePA_FixPara.Parameters.ParamByName('@ParaNummer').Value := aParaNummer;
    prcIU_SafePA_FixPara.Parameters.ParamByName('@ListenNr').Value := aListenNr;
    prcIU_SafePA_FixPara.ExecProc;
    result := prcIU_SafePA_FixPara.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.IU_SafePAFixPara'+#13#10+E.Message);
  end;
end;

function TProbeData.I_Honeytrace(aFK_ProbenAnalyse: Integer; const aJson, aDateiPfad, aJsonName, aAngelegtVon: string; aAngelegtAm: TDateTime): Integer;
begin
  try
    prcIU_Honeytrace.Parameters.Refresh;
    prcIU_Honeytrace.Parameters.ParamByName('@FK_ProbenAnalyse').Value := aFK_ProbenAnalyse;
    prcIU_Honeytrace.Parameters.ParamByName('@isActive').Value := Integer(THoneytraceActive.htaAktiv);
    prcIU_Honeytrace.Parameters.ParamByName('@Status').Value := Integer(THoneytraceStatus.htsNeu);
    prcIU_Honeytrace.Parameters.ParamByName('@PB_Json').Value := aJson;
    prcIU_Honeytrace.Parameters.ParamByName('@DateiPfad').Value := aDateiPfad;
    prcIU_Honeytrace.Parameters.ParamByName('@JsonName').Value := aJsonName;
    prcIU_Honeytrace.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    prcIU_Honeytrace.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
    result := IU_Honeytrace();
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.I_Honeytrace'+#13#10+E.Message);
  end;
end;

function TProbeData.LadeDatenPA_Detail(aSafePAPIAnalyse_ID: integer; const aPI: string; aAnalyseNr, aUlfd, aSafePA_MasterID: Integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  try
    qrPA_Detail.Close;
    qrPA_Detail.Sql.Clear;
    qrPA_Detail.Sql.Text := MakeSqlPA_Detail;
    qrPA_Detail.Sql.Add('where 1=1');
    qrPA_Detail.Sql.AddStrings(fSafePA_Detail_Where);
    qrPA_Detail.Prepared := true;

    mPara := qrPA_Detail.Parameters.FindParam('SafePAPIAnalyse_ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aSafePAPIAnalyse_ID;
    end;

    mPara := qrPA_Detail.Parameters.FindParam('SafePA_ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aSafePA_MasterID;
    end;

    mPara := qrPA_Detail.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPI;
    end;

    mPara := qrPA_Detail.Parameters.FindParam('AnalyseArt');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseNr;
    end;

    mPara := qrPA_Detail.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

//      LadisSaveToFile(qrPA.SQL);
    qrPA_Detail.Open;
    result := not qrPA_Detail.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeDaten.LadeDatenPA_Detail'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeDatenPA_FixPara(aSafePAFixPara_ID, aSafePAPIAnalyse_ID, aListenNr, aParaNummer: Integer): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    raise ELadisException.Create('Prep-Routinen fehlen');
//    qrSafePA_FixPara.Close;
//    qrSafePA_FixPara.Sql.Clear;
//    qrSafePA_FixPara.Sql.Text := MakePA_FixParaSql;
//    qrSafePA_FixPara.Sql.AddStrings(fSafePA_FixParaWhere);
//    qrSafePA_FixPara.Prepared := true;
//
//    mPara := qrSafePA_FixPara.Parameters.FindParam('SafePAFixPara_ID');
//    if (mPara <> nil) then
//    begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftInteger;
//      mPara.Value := aSafePAFixPara_ID;
//    end;
//
//    mPara := qrSafePA_FixPara.Parameters.FindParam('SafePAPIAnalyse_ID');
//    if (mPara <> nil) then
//    begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftInteger;
//      mPara.Value := aSafePAPIAnalyse_ID;
//    end;
//
//    mPara := qrSafePA_FixPara.Parameters.FindParam('ListenNr');
//    if (mPara <> nil) then
//    begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftInteger;
//      mPara.Value := aListenNr;
//    end;
//
//    mPara := qrSafePA_FixPara.Parameters.FindParam('ParaNummer');
//    if (mPara <> nil) then
//    begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftInteger;
//      mPara.Value := aParaNummer;
//    end;
//
//    mPara := qrSafePA_FixPara.Parameters.FindParam('isActive');
//    if (mPara <> nil) then
//    begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftInteger;
//      mPara.Value := aIsActive;
//    end;
//
//    qrSafePA_FixPara.Open;
//    result := not qrSafePA_FixPara.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeDaten.LadeDatenPA_FixPara'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeDatenPA_Master(aSafePA_ID, aPANr, aPAVersion, aKundenNummer, aIsActive: integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  try
    qrPA_Master.Close;
    qrPA_Master.Sql.Clear;
    qrPA_Master.Sql.Text := MakeSqlPA_Master;
    qrPA_Master.Sql.Add('where 1=1');
    qrPA_Master.Sql.AddStrings(fSafePA_Master_Where);
    qrPA_Master.Prepared := true;

    mPara := qrPA_Master.Parameters.FindParam('SafePA_ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aSafePA_ID;
    end;

    mPara := qrPA_Master.Parameters.FindParam('KundenNummer');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aKundenNummer;
    end;

    mPara := qrPA_Master.Parameters.FindParam('PANr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPANr;
    end;

    mPara := qrPA_Master.Parameters.FindParam('PAVersion');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPAVersion;
    end;

    mPara := qrPA_Master.Parameters.FindParam('isActive');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aIsActive;
    end;

//      LadisSaveToFile(qrPA.SQL);
    qrPA_Master.Open;
    result := not qrPA_Master.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeDaten.LadeDatenPA_Master'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeDatenPA_MD(aSafePA_ID, aPANr, aPAVersion, aKundenNummer, aSafePAPIAnalyse_ID: integer; const aPI: string; aAnalyseNr, aUlfd, aIsActive: Integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  try
    qrPA_MD.Close;
    qrPA_MD.Sql.Clear;
    qrPA_MD.Sql.Text := MakeSqlPA_MD;
    qrPA_MD.Sql.Add('where 1=1');
    qrPA_MD.Sql.AddStrings(fSafePA_MD_Where);
    qrPA_MD.Prepared := true;

    mPara := qrPA_MD.Parameters.FindParam('SafePA_ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aSafePA_ID;
    end;

    mPara := qrPA_MD.Parameters.FindParam('PANr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPANr;
    end;

    mPara := qrPA_MD.Parameters.FindParam('isActive');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aIsActive;
    end;

    mPara := qrPA_MD.Parameters.FindParam('KundenNummer');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aKundenNummer;
    end;

    mPara := qrPA_MD.Parameters.FindParam('PAVersion');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPAVersion;
    end;

    mPara := qrPA_MD.Parameters.FindParam('SafePAPIAnalyse_ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aSafePAPIAnalyse_ID;
    end;

    mPara := qrPA_MD.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPI;
    end;

    mPara := qrPA_MD.Parameters.FindParam('AnalyseArt');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseNr;
    end;

    mPara := qrPA_MD.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

//      LadisSaveToFile(qrPA_MD.SQL);
    qrPA_MD.Open;
    result := not qrPA_MD.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeDaten.LadeDatenPA_MD'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeFehlendeSafeDetailPA(const aVonPI: string): Boolean;
var
  mPI: int64;
begin
  try
    TryStrToInt64(aVonPI,mPI);
    qrFehlendeInSafePAPIAnalyse.Close;
    qrFehlendeInSafePAPIAnalyse.Parameters.ParamValues['VonPI1'] := mPI;
    qrFehlendeInSafePAPIAnalyse.Parameters.ParamValues['VonPI2'] := mPI;
//    LadisSaveToFile(qrFehlendeInSafePAPIAnalyse.SQL);
    qrFehlendeInSafePAPIAnalyse.Open;
    result := not qrFehlendeInSafePAPIAnalyse.IsEmpty;
  except
    on E : Exception do
    raise Exception.CreateFmt('TProdeData.LadeFehlendeSafeDetailPA'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeFehlendeSafePA(const aVonPI: string): Boolean;
begin
  try
    qrFehlendeInSafePA.Close;
    qrFehlendeInSafePA.Parameters.ParamValues['VonPI'] := aVonPI;
//    LadisSaveToFile(qrFehlendeInSafePA.SQL);
    qrFehlendeInSafePA.Open;
    result := not qrFehlendeInSafePA.IsEmpty;
  except
    on E : Exception do
    raise Exception.CreateFmt('TProdeData.LadeFehlendeSafePA'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeHoneytrace(aID, aFK_ProbenAnalyse: Integer; aHoneytraceActiveStatus: array of THoneytraceActive; aHoneytraceStatus: array of THoneytraceStatus; aHoneytraceFields: array of THoneytraceFields): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  try
    qrHoneytrace.Close;
    qrHoneytrace.Sql.Clear;
    qrHoneytrace.Sql.Text := MakeSqlHoneytrace(aHoneytraceFields,
                                               aHoneytraceActiveStatus);
    qrHoneytrace.Sql.Add('where 1=1');
    qrHoneytrace.Sql.AddStrings(fProbenAnalyseWhere);
    qrHoneytrace.Prepared := true;

    mPara := qrHoneytrace.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrHoneytrace.Parameters.FindParam('FK_ProbenAnalyse');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aFK_ProbenAnalyse;
    end;

    for I := 0 to Length(aHoneytraceActiveStatus)-1
    do begin
      mPara := qrHoneytrace.Parameters.FindParam('isActive' + IntToStr(i));
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := Integer(aHoneytraceActiveStatus[i]);
      end;
    end;//for

    for I := 0 to Length(aHoneytraceStatus)-1
    do begin
      mPara := qrHoneytrace.Parameters.FindParam('Status' + IntToStr(i));
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := Integer(aHoneytraceStatus[i]);
      end;
    end;//for

//    qrHoneytrace.SQL.SaveToFile('sql.txt');
//    LadisSaveToFile(qrHoneytrace.SQL);
    qrHoneytrace.Open;
    result := not qrHoneytrace.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeDaten.LadeHoneytrace'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeHoneytraceForTilkal: Boolean;
begin
  fProbenAnalyseWhere.clear;
  PrepProbenAnalyseActiveWhereSql([THoneytraceActive.htaAktiv]);
  PrepHoneytraceModusWhereSql([THoneytraceStatus.htsPDF_Vorhanden]);
  result := LadeHoneytrace(0, // ID -> Wird hier nicht verwendet
                           0, // aFK_ProbenAnalyse -> Wird hier nicht verwendet
                           [THoneytraceActive.htaAktiv],
                           [THoneytraceStatus.htsPDF_Vorhanden],
                           [THoneytraceFields.htfPB_PDF]
                          );

//  THoneytraceStatus = (htsNeu, htsPDF_Vorhanden, htsDatenAnTilkalVersendet);
//  THoneytraceActive = (htaNichtAktiv, htaAktiv);
//  THoneytraceFields = (pampMitPB_PDF, pampMitJson);
end;

function TProbeData.LadePA(aVonPI: int64; aBisPI: int64 = 0): Boolean;
begin
  try
    qrPA.close;
    qrPA.Sql.Clear;
    qrPA.Sql.Add('select distinct PA from PerformanceInfo_V');
    qrPA.Sql.Add('where 1=1');
    qrPA.Sql.Add('and PI >= :VonPI');
    qrPA.Parameters.ParamByName('VonPI').Value := aVonPI;

    if(aBisPI > 0)
    then begin
      qrPA.Sql.Add('and PI >= :BisPI');
      qrPA.Parameters.ParamByName('BisPI').Value := aBisPI;
    end;//if

    qrPA.Open;
    result := not qrPA.IsEmpty;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LadePA'+#13+#10+E.Message);
  end;
end;

function TProbeData.LadePA_Detail_PI(const aPI: string): Boolean;
begin
  fSafePA_Detail_Where.Clear;
  PrepSafePA_Detail_PI;
  result := LadeDatenPA_Detail( 0, // SafePAPIAnalyse_ID - wird hier nicht verwendet
                                aPI,
                                0, // aAnalyseNr - wird hier nicht verwendet
                                0, // aUlfd - wird hier nicht verwendet
                                0 //aSafePA_MasterID - wird hier nicht verwendet
                                );
end;

function TProbeData.LadePA_Detail_SafePAPIAnalyse_ID(aSafePAPIAnalyse_ID: integer): Boolean;
begin
  fSafePA_Detail_Where.Clear;
  PrepSafeSafePA_Detail_PAPIAnalyse_ID;
  result := LadeDatenPA_Detail( aSafePAPIAnalyse_ID,
                                '', // aPI - wird hier nicht verwendet
                                0, // aAnalyseNr - wird hier nicht verwendet
                                0, // aUlfd - wird hier nicht verwendet
                                0 // aSafePA_ID - wird hier nicht verwendet
                                );
end;

function TProbeData.LadePA_Detail_SafePA_ID(aSafePA_ID: integer): Boolean;
begin
  fSafePA_Detail_Where.Clear;
  PrepSafePA_Detail_SafePA_ID;
  result := LadeDatenPA_Detail( 0, // SafePAPIAnalyse_ID - wird hier nicht verwendet
                                '', // aPI - wird hier nicht verwendet
                                0, // aAnalyseNr - wird hier nicht verwendet
                                0, // aUlfd - wird hier nicht verwendet
                                aSafePA_ID
                                );
end;

function TProbeData.LadePA_MasterID(aSafePA_ID: Integer): Boolean;
begin
  fSafePA_Master_Where.Clear;
  PrepSafePA_ID_Where;
  result := LadeDatenPA_Master( aSafePA_ID,
                                0, // aPaNr - wird hier nicht verwendet
                                0, // aPAVersion - wird hier nicht verwendet
                                0, // aKundenNummer - wird hier nicht verwendet
                                0  // aIsActive - wird hier nicht verwendet
                                );
end;

function TProbeData.LadePA_MD_PaNr(aPANr: integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PaNr_Where;
  result := LadeDatenPA_MD(0, //aSafePA_ID,
                           aPANr,
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           '', // PI
                           0, // aAnalyseNr
                           0,  // aUlfd
                           0  // IsActive
                           );
end;

function TProbeData.LadePA_MD_PAU(const aPI: string; aAnalyseNr, aUlfd: Integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PI;
  PrepSafePA_MD_AnalyseNr;
  PrepSafePA_MD_Ulfd;
  result := LadeDatenPA_MD(0, // aSafePA_ID
                           0, // aPANr
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           aPI,
                           aAnalyseNr,
                           aUlfd,
                           0 // IsActive
                           );
end;

function TProbeData.LadePA_MD_PA_Status(aPANr, aAktiv: integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PaNr_Where;
  PrepSafePA_MD_IsActive;
  result := LadeDatenPA_MD(0, //aSafePA_ID,
                           aPANr,
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           '', // PI
                           0, // aAnalyseNr
                           0,  // aUlfd
                           aAktiv
                           );
end;

function TProbeData.LadePA_MD_PI(const aPI: string): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PI;
  result := LadeDatenPA_MD(0, //aSafePA_ID,
                           0, // aPANr
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           aPI,
                           0, // aAnalyseNr
                           0,  // aUlfd
                           0 // IsActive
                           );
end;

function TProbeData.LadePA_MD_PI_IsActive(const aPI: string; aIsActive: Integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PI;
  PrepSafePA_MD_IsActive;
  result := LadeDatenPA_MD(0, //aSafePA_ID,
                           0, // aPANr
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           aPI,
                           0, // aAnalyseNr
                           0,  // aUlfd
                           aIsActive
                           );
end;

function TProbeData.LadePA_MD_PI_PaNr_Ulfd(const aPI: string; aPANr, aUlfd: integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PI;
  PrepSafePA_MD_PaNr_Where;
  PrepSafePA_MD_Ulfd;
  result := LadeDatenPA_MD(0, //aSafePA_ID,
                           aPANr,
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           aPI, // PI
                           0, // aAnalyseNr
                           aUlfd,
                           0 // IsActive
                           );
end;

function TProbeData.LadePA_MD_PK(aPANr, aKundenNr: integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_PaNr_Where;
  PrepSafePA_MD_KundeNr_Where;
  result := LadeDatenPA_MD(0, //aSafePA_ID,
                           aPANr,
                           0, // aPAVersion
                           aKundenNr,
                           0, // aSafePAPIAnalyse_ID
                           '', //aPI
                           0, // aAnalyseNr
                           0,  // aUlfd
                           0 // IsActive
                           );
end;

function TProbeData.LadePA_MD_SafePAPIAnalyse_ID(aSafePAPIAnalyse_ID: integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafeSafePA_MD_PAPIAnalyse_ID;
  result := LadeDatenPA_MD(0, // aSafePA_ID,
                           0, // aPANr
                           0, // aPAVersion
                           0, // aKundenNummer
                           aSafePAPIAnalyse_ID,
                           '', // PI
                           0, // aAnalyseNr
                           0,  // aUlfd
                           0 // IsActive
                           );
end;

function TProbeData.LadePA_MD_SafePA_ID(aSafePA_ID: integer): Boolean;
begin
  fSafePA_MD_Where.Clear;
  PrepSafePA_MD_SafePA_ID;
  result := LadeDatenPA_MD(aSafePA_ID,
                           0, // aPANr
                           0, // aPAVersion
                           0, // aKundenNummer
                           0, // aSafePAPIAnalyse_ID
                           '', // PI
                           0, // aAnalyseNr
                           0,  // aUlfd
                           0 // IsActive
                           );
end;

function TProbeData.LadePA_NichtGedruckt(const aVonPI: string): Boolean;
begin
  result := false;
  try
    qrPAnichtGedruckt.Close;
    qrPAnichtGedruckt.Prepared := true;
    qrPAnichtGedruckt.Parameters.ParamByName('VonPI').Value := aVonPI;
    qrPAnichtGedruckt.Open;
    result := not qrPAnichtGedruckt.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeData.LadePAnichtGedruckt'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadePA_PaNr_isActive(aPaNr, aIsActive: integer): Boolean;
begin
  fSafePA_Master_Where.Clear;
  PrepSafePA_PaNr_Where();
  PrepSafePA_IsActive();
  result := LadeDatenPA_Master( 0, // aSafePA_ID - wird hier nicht verwendet
                                aPaNr,
                                0, // aPAVersion - wird hier nicht verwendet
                                0, // aKundenNummer - wird hier nicht verwendet
                                aIsActive
                                );

//PrepSafePA_MD_IsActive;
//result := LadeDatenPA_MD(0, //aSafePA_ID,
//                         0, // aPANr
//                         0, // aPAVersion
//                         0, // aKundenNummer
//                         0, // aSafePAPIAnalyse_ID
//                         aPI,
//                         0, // aAnalyseNr
//                         0,  // aUlfd
//                         aIsActive
//                         );
end;

function TProbeData.LadePA_PAU(const aPI: string; aAnalyseNr, aUlfd: Integer): Boolean;
begin
  fSafePA_Detail_Where.Clear;
  PrepSafePA_Detail_PI;
  PrepSafePA_Detail_AnalyseNr;
  PrepSafePA_Detail_Ulfd;
  result := LadeDatenPA_Detail( 0, // SafePAPIAnalyse_ID - wird hier nicht verwendet
                                aPI,
                                aAnalyseNr,
                                aUlfd,
                                0 //aSafePA_MasterID - wird hier nicht verwendet
                                );
end;

function TProbeData.LadePA_PK(aPaNr, aKundenNummer: integer): Boolean;
begin
  fSafePA_Master_Where.Clear;
  PrepSafePA_PaNr_Where();
  PrepSafePA_KundeNr_Where();
  result := LadeDatenPA_Master( 0, // aSafePA_ID - wird hier nicht verwendet
                                aPaNr,
                                0, // aPAVersion - wird hier nicht verwendet
                                aKundenNummer,
                                0  // aIsActive - wird hier nicht verwendet
                                );
end;

function TProbeData.LadeProbe(aID: Integer; const aPI: string): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    qrProbe.Close;
    qrProbe.Sql.Clear;
    qrProbe.Sql.Text := MakeSqlProbe();
    qrProbe.Sql.AddStrings(fProbeWhere);
    qrProbe.Prepared := true;

    mPara := qrProbe.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrProbe.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeint;
      mPara.Value := aPI;
    end;

//    LadisSaveToFile(qrProbe.SQL);
    qrProbe.Open;
    result := not qrProbe.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeData.LadeProbe'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeProbeEx(aID: Integer; const aPI: string; aAngelegtAm: TDateTime; aMakeSql: TMakeSql; aLockType: TADOLockType = ltOptimistic): Boolean;

var
  mPara : TParameter;
begin
  result := false;
  try
    qrProbeEx.Close;
    qrProbeEx.Sql.Clear;
    qrProbeEx.Sql.Text := aMakeSql;
    qrProbeEx.Sql.AddStrings(fProbeExWhere);
    qrProbeEx.Prepared := true;
    qrProbeEx.LockType := aLockType;

    mPara := qrProbeEx.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrProbeEx.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPI;
    end;

    mPara := qrProbeEx.Parameters.FindParam('AngelegtAm');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftDatetime;
      mPara.Value := aAngelegtAm;
    end;

//      LadisSaveToFile(qrPA.SQL);
    qrProbeEx.Open;
    result := not qrProbeEx.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeDaten.LadeProbeEx'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeProbeExAbDatum(aAbAngelegtAm: TDateTime; aLockType: TADOLockType = ltOptimistic): Boolean;
begin
  fProbeExWhere.clear;
  PrepProbeExAbDatum_WhereSql;
  result := LadeProbeEx(0, // ID
                        '', // PI
                        aAbAngelegtAm,
                        MakeProbeExSql,
                        aLockType
                       );
end;

function TProbeData.LadeProbeExAbPI(const aAbPI: string; aLockType: TADOLockType = ltOptimistic): Boolean;
begin
  fProbeExWhere.clear;
  PrepProbeExAbPI_WhereSql;
  result := LadeProbeEx(0, // ID
                        aAbPI,
                        0, // AngelegtAm
                        MakeProbeExSql,
                        aLockType
                       );
end;

function TProbeData.LadeProbeExID(aID: Integer; aLockType: TADOLockType = ltOptimistic): Boolean;
begin
  fProbeExWhere.clear;
  PrepProbeExID_WhereSql;
  result := LadeProbeEx(aID,
                        '', // PI
                        0, // AngelegtAm
                        MakeProbeExSql,
                        aLockType
                       );
end;

function TProbeData.LadeProbeExNurPIabPI(const aPI: string; aLockType: TADOLockType = ltOptimistic): Boolean;
begin
  fProbeExWhere.clear;
  PrepProbeExAbPI_WhereSql;
  result := LadeProbeEx(0, // ID
                        aPI,
                        0, // AngelegtAm
                        MakeProbeExSqlNurPI,
                        aLockType
                       );
end;

function TProbeData.LadeProbeExPI(const aPI: string; aLockType: TADOLockType = ltOptimistic): Boolean;
begin
  fProbeExWhere.clear;
  PrepProbeExPI_WhereSql;
  result := LadeProbeEx(0, // ID
                        aPI,
                        0, // AngelegtAm
                        MakeProbeExSql,
                        aLockType
                       );
end;

function TProbeData.LadeProbenAnalyse(aID: Integer; aPI: int64; aUlfd, aPA: Integer; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceActiveStatus: array of THoneytraceActive): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  try
    qrProbenAnalyse.Close;
    qrProbenAnalyse.Sql.Clear;
    qrProbenAnalyse.Sql.Text := MakeSqlProbenAnalyse(aProbenAnalyseFields,
                                                     aHoneytraceActiveStatus);
    qrProbenAnalyse.Sql.Add('where 1=1');
    qrProbenAnalyse.Sql.AddStrings(fProbenAnalyseWhere);
    qrProbenAnalyse.Prepared := true;

    mPara := qrProbenAnalyse.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrProbenAnalyse.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeint;
      mPara.Value := aPI;
    end;

    mPara := qrProbenAnalyse.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := qrProbenAnalyse.Parameters.FindParam('PA');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPA;
    end;

    for I := 0 to Length(aHoneytraceActiveStatus)-1
    do begin
      mPara := qrProbenAnalyse.Parameters.FindParam('isActive' + IntToStr(i));
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := Integer(aHoneytraceActiveStatus[i]);
      end;
    end;//for

//    LadisSaveToFile(qrProbenAnalyse.SQL);
    qrProbenAnalyse.Open;
    result := not qrProbenAnalyse.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeData.LadeProbenAnalyse'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeProbenAnalysePA(aPA: Integer; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive): Boolean;
begin
  fProbenAnalyseWhere.Clear;
  PrepProbenAnalyseWherePA;
  result := LadeProbenAnalyse( 0, // ID - wird hier nicht verwendet
                               0, // PI - wird hier nicht verwendet
                               0, // Ulfd - wird hier nicht verwendet
                               aPA,
                               aProbenAnalyseFields,
                               aHoneytraceStatus
                               );
end;

function TProbeData.LadeProbenAnalysePI(aPI: int64; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive): Boolean;
begin
  fProbenAnalyseWhere.Clear;
  PrepProbenAnalyseWherePI;
  result := LadeProbenAnalyse( 0, // ID - wird hier nicht verwendet
                               aPI,
                               0, // Ulfd - wird hier nicht verwendet
                               0, // PA - wird hier nicht verwendet
                               aProbenAnalyseFields,
                               aHoneytraceStatus
                               );
end;

function TProbeData.LadeProbenAnalysePI_Ulfd(aPI: int64; aUlfd: Integer; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceActiveStatus: array of THoneytraceActive): Boolean;
begin
  fProbenAnalyseWhere.Clear;
  PrepProbenAnalyseWherePI;
  PrepProbenAnalyseWhereUlfd;
  result := LadeProbenAnalyse( 0, // ID - wird hier nicht verwendet
                               aPI,
                               aUlfd,
                               0, // PA - wird hier nicht verwendet
                               aProbenAnalyseFields,
                               aHoneytraceActiveStatus
                               );
end;

function TProbeData.LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrProbeDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbenDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadeProbenPruefauftrag(aID: Integer; const aPI: string; aUlfd, aPA: Integer): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    qrProbePruefauftrag.Close;
    qrProbePruefauftrag.Sql.Clear;
    qrProbePruefauftrag.Sql.Text := MakeSqlProbePruefauftrag();
    qrProbePruefauftrag.Sql.AddStrings(fProbePruefauftragWhere);
    qrProbePruefauftrag.Prepared := true;

    mPara := qrProbePruefauftrag.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrProbePruefauftrag.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPI;
    end;

    mPara := qrProbePruefauftrag.Parameters.FindParam('P_Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := qrProbePruefauftrag.Parameters.FindParam('PANr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPA;
    end;

//    LadisSaveToFile(qrProbePruefauftrag.SQL);
    qrProbePruefauftrag.Open;
    result := not qrProbePruefauftrag.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeData.LadeProbenPruefauftrag '+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeProbenPruefauftragPA(aPA: Integer): Boolean;
begin
  fProbePruefauftragWhere.Clear;
  PrepProbePruefauftragWherePA;
  result := LadeProbenPruefauftrag(0, //aID
                                   '',  // aPI
                                   0, //aUlfd
                                   aPA);
end;

function TProbeData.LadeProbenPruefauftragPI(const aPI: string): Boolean;
begin
  fProbePruefauftragWhere.Clear;
  PrepProbePruefauftragWherePI;
  result := LadeProbenPruefauftrag(0, //aID
                                   aPI,  // aPI
                                   0, //aUlfd
                                   0 // PA
                                   );
end;

function TProbeData.LadeProbenPruefauftragPI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
begin
  fProbePruefauftragWhere.Clear;
  PrepProbePruefauftragWherePI;
  PrepProbePruefauftragWhereP_Ulfd;
  result := LadeProbenPruefauftrag(0, //aID
                                   aPI,  // aPI
                                   aUlfd, //aUlfd
                                   0 // PA
                                   );
end;

function TProbeData.LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrProbepruefAuftragDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbenPruefauftrgaDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadeProbePI(const aPI: string): Boolean;
begin
  fProbeWhere.Clear;
  PrepProbeWherePI;
  try
    result := LadeProbe(0, // ID
                        aPI
                       );
  except
    on E : Exception
    do raise Exception.CreateFmt('TPobeData.LadeProbePI'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadeProbePruefauftragNotExistInProbeEx(aPI_Datum: TDateTime): Boolean;
begin
  try
    qrProbePruefauftrag_Exc_ProbeEx.Close;
    qrProbePruefauftrag_Exc_ProbeEx.Parameters.ParamByName('Datum').Value := aPI_Datum;
    qrProbePruefauftrag_Exc_ProbeEx.Open;
    result := not qrProbePruefauftrag_Exc_ProbeEx.IsEmpty;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbePruefauftragNotExistInProbeEx'+#13#10+E.Message);
  end;
end;

function TProbeData.LadePruef(const aPI: string; aUlfd: Integer; const aPbMitVersion: string; aPA_Nr: Integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  try
    qrPruef.Close;
    qrPruef.Parameters.Clear;
    qrPruef.Sql.Text := MakePruefSql;
    qrPruef.Sql.Add('where 1=1');
    qrPruef.Sql.AddStrings(fPruefWhere);

    mPara := qrPruef.Parameters.FindParam('PI');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Size := Length(aPI);
      mPara.Value := aPI;
    end;

    mPara := qrPruef.Parameters.FindParam('ULfd');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := qrPruef.Parameters.FindParam('PaNr');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPA_Nr;
    end;


//    for I := 0 to Length(aStatus)-1
//    do begin
//      mPara := qrPruef.Parameters.FindParam('Status' + IntToStr(i));
//      if (mPara <> nil)
//      then begin
//        mPara.Direction := TParameterDirection.pdInput;
//        mPara.DataType := TFieldType.ftInteger;
//        mPara.Value := Integer(aStatus[i]);
//      end;
//    end;//for

//    mPara := qrPruef.Parameters.FindParam('PbNr');
//    if (mPara <> nil)
//    then begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftLargeInt;
//      mPara.Value := aPB;
//    end;

      mPara := qrPruef.Parameters.FindParam('PbMitVersion');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Size := Length(aPbMitVersion);
        mPara.Value := aPbMitVersion;
      end;

    qrPruef.Open;
    result := not qrPruef.IsEmpty;
  except
    on E : Exception do
    raise Exception.CreateFmt('TProdeData.LadePruef'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrPruefDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadePruefDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadePruef_PA(aPA_Nr: Integer): Boolean;
begin
  fPruefWhere.clear;
  PrepPruefWherePA;
  result := LadePruef('', // PI,
                      0, // Ulfd,
                      '', // PBmitVersion
                      aPA_Nr
                      );
end;

function TProbeData.LadePruef_PBmitVersion(const aPbMitVersion: string): Boolean;
begin
  if(Trim(aPbMitVersion) = '')
  then begin
    result := false;
    exit;
  end;

  fPruefWhere.clear;
  PrepPruefWherePbMitVersion;
  result := LadePruef('', // PI
                      0, // aUlfd
                      aPbMitVersion,
                      0 //PA
                      );
end;

function TProbeData.LadePruef_PU(const aPI: string; aUlfd: Integer): Boolean;
begin
  if(Trim(aPI) = '')
  then begin
    result := false;
    exit;
  end;

  fPruefWhere.clear;
  PrepPruefWherePI;
  PrepPruefWhereUlfd;
  result := LadePruef(aPI,
                      aUlfd,
                      '', // aPBmitVersion
                      0 // PA
                      );
end;

procedure TProbeData.LadeTagesStatistik(aDatum: TDateTime; aAbKundeGroesser: Integer = 10000);
begin
  try
    prcTagesStatistik.Parameters.Refresh;
    prcTagesStatistik.Parameters.ParamByName('@Datum').Value := aDatum;
    prcTagesStatistik.Parameters.ParamByName('@AbKundeNr').Value := aAbKundeGroesser;
    prcTagesStatistik.ExecProc;
//    prcTagesStatistik.Parameters.ParamByName('@AnzProben').Value;
//    prcTagesStatistik.Parameters.ParamByName('@AnzAnalysen').Value;
//    prcTagesStatistik.Parameters.ParamByName('@Pruefberichte').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LadeTagesStatistik'+#13#10+E.Message);
  end;
end;

function TProbeData.LoeschePaNr_KundeNr(aPaNr, aKundeNr: Integer): Boolean;
begin
  try
    prcD_Safe_PA_KundeNr.Parameters.Refresh;
    prcD_Safe_PA_KundeNr.Parameters.ParamByName('@PaNr').Value := aPaNr;
    prcD_Safe_PA_KundeNr.Parameters.ParamByName('@KundenNr').Value := aKundeNr;
    prcD_Safe_PA_KundeNr.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePaNr_KundeNr'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePA_ID(aID: Integer);
begin
  try
    prcD_SafePA.Parameters.Refresh;
    prcD_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aID;
    prcD_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_ID'+#13#10+E.Message);
  end;
end;

function TProbeData.LoeschePA_Nr(aPA_Nr: Integer): Boolean;
begin
  try
    prcD_SafePA.Parameters.Refresh;
    prcD_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcD_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_Nr'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
begin
  try
    prcD_SafePAPIAnalyse.Parameters.Refresh;
    prcD_SafePAPIAnalyse.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcD_SafePAPIAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_PI_Analyse'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePA_PAPI_SafePA_ID(aSafePA_ID: integer);
begin
  try
    prcD_SafePAPIAnalyse.Parameters.Refresh;
    prcD_SafePAPIAnalyse.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcD_SafePAPIAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_PAPI_SafePA_ID'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbeExID(aID: Integer);
begin
  try
    prcD_ProbeEx.Parameters.Refresh;
    prcD_ProbeEx.Parameters.ParamByName('@ID').Value := aID;
    prcD_ProbeEx.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbeExID'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbeExPI(const aPI: string);
begin
  try
    prcD_ProbeEx.Parameters.Refresh;
    prcD_ProbeEx.Parameters.ParamByName('@PI').Value := aPI;
    prcD_ProbeEx.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbeExPI'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbenAnalyse(aID: Integer);
begin
  try
    prcD_ProbenAnalyse.Parameters.Refresh;
    prcD_ProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcD_ProbenAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenAnalyse(aID: Integer)'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbenAnalyse(aPI: int64);
begin
  try
    prcD_ProbenAnalyse.Parameters.Refresh;
    prcD_ProbenAnalyse.Parameters.ParamByName('@PI').Value := IntToStr(aPI);
    prcD_ProbenAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenAnalyse(aPI: int64)'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbenAnalyse(aPI: int64; aUlfd: Integer);
begin
  try
    prcD_ProbenAnalyse.Parameters.Refresh;
    prcD_ProbenAnalyse.Parameters.ParamByName('@PI').Value := IntToStr(aPI);
    prcD_ProbenAnalyse.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcD_ProbenAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenAnalyse(aPI: int64; aUlfd: Integer)'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_ProbenDuplikate.Close;
    prcD_ProbenDuplikate.Parameters.Refresh;
    prcD_ProbenDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbenDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_ProbenDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbePI(const aPI, aBenutzer: string);
begin
  try
    prcD_Probe.Parameters.Refresh;
    prcD_Probe.Parameters.ParamByName('@PI').Value := aPI;
    prcD_Probe.Parameters.ParamByName('@LoeschWer').Value := aBenutzer;
    prcD_Probe.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbePI'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_ProbePruefauftragDuplikate.Close;
    prcD_ProbePruefauftragDuplikate.Parameters.Refresh;
    prcD_ProbePruefauftragDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbePruefauftragDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_ProbePruefauftragDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbePruefauftragDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_PruefDuplikate.Close;
    prcD_PruefDuplikate.Parameters.Refresh;
    prcD_PruefDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_PruefDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_PruefDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePruefDuplikate'+#13#10+E.Message);
  end;
end;

function TProbeData.LoescheSafePAPIAnalyse_PI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
begin
  try
    prcD_SafePAPIAnalyse_PI_Ulfd.Parameters.Refresh;
    prcD_SafePAPIAnalyse_PI_Ulfd.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcD_SafePAPIAnalyse_PI_Ulfd.Parameters.ParamByName('@PI').Value := aPI;
    prcD_SafePAPIAnalyse_PI_Ulfd.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheSafePAPIAnalyse_PI_Ulfd'+#13#10+E.Message);
  end;
end;

function TProbeData.Loesche_PKPAU(aPaNr, aKundeNr, aAnalyseart, aUlfd: Integer; const aPI: string): Boolean;
begin
  try
    prcD_SafePAPIAnalyse_PKPAU.Parameters.Refresh;
    prcD_SafePAPIAnalyse_PKPAU.Parameters.ParamByName('@PA').Value := aPaNr;
    prcD_SafePAPIAnalyse_PKPAU.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcD_SafePAPIAnalyse_PKPAU.Parameters.ParamByName('@AnalyseArt').Value := aAnalyseArt;
    prcD_SafePAPIAnalyse_PKPAU.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcD_SafePAPIAnalyse_PKPAU.Parameters.ParamByName('@PI').Value := aPI;
    prcD_SafePAPIAnalyse_PKPAU.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.Loesche_PKPAU'+#13#10+E.Message);
  end;
end;

function TProbeData.MakePA_FixParaSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('SafePAFixPara_ID');
    mSql.Add(',SafePAPIAnalyse_ID');
    mSql.Add(',ParaNummer');
    mSql.Add(',ListenNr');
    mSql.Add('from SafePAFixPara_V');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeProbeExSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('ID');
    mSql.Add(',AngelegtAm');
    mSql.Add(',AngelegtVon');
    mSql.Add(',Produktbezeichnung3');
    mSql.Add(',HoneytraceBatch');
    mSql.Add(',HoneytraceModus');
    mSql.Add(',PI');
    mSql.Add(',PruefauftragGedrucktAm');
    mSql.Add(',PruefauftragGedrucktVon');
    mSql.Add(',PIDat');
    mSql.Add(',PILfd');
    mSql.Add(',KundenNummer0');
    mSql.Add(',KundenNummer1');
    mSql.Add(',KundenNummer2');
    mSql.Add(',KopieNr');
    mSql.Add(',StrukturKey');
    mSql.Add(',Abgeschlossen');
    mSql.Add(',Gesamtergebnis');
    mSql.Add(',VorlaeufigKz');
    mSql.Add(',PVDat');
    mSql.Add(',PVLfd');
    mSql.Add(',ErfassKz');
    mSql.Add(',ProbenEingang');
    mSql.Add(',VerfallDat');
    mSql.Add(',EingangPer');
    mSql.Add(',Verpackung');
    mSql.Add(',Anzahl');
    mSql.Add(',Temperatur');
    mSql.Add(',Sicherung');
    mSql.Add(',Sichtpruefung');
    mSql.Add(',Infos');
    mSql.Add(',Produkt');
    mSql.Add(',Charge1');
    mSql.Add(',Charge2');
    mSql.Add(',Charge3');
    mSql.Add(',Probenentnahme');
    mSql.Add(',TerminDat');
    mSql.Add(',TerminZeit');
    mSql.Add(',IntFirma');
    mSql.Add(',IntLandKz');
    mSql.Add(',LagerraumKz');
    mSql.Add(',HerkunftslandKz');
    mSql.Add(',IntKopierGrund');
    mSql.Add(',PaBemerkung');
    mSql.Add(',Siegelnummer');
    mSql.Add(',Probenlagerzeit');
    mSql.Add(',Historie');
    mSql.Add(',VersenderLand');
    mSql.Add('from ProbeEx');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeProbeExSqlNurPI: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('PI');
    mSql.Add('from ProbeEx');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakePruefSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('REC_ID');
    mSql.Add(',PiNr');
    mSql.Add(',PiDat');
    mSql.Add(',PiLfd');
    mSql.Add(',ULfd');
    mSql.Add(',PbDat');
    mSql.Add(',PbLfd');
    mSql.Add(',PbKorrNr');
    mSql.Add(',PaNr');
    mSql.Add(',Analyseart');
    mSql.Add(',UnterschriftNr');
    mSql.Add(',Status');
    mSql.Add(',GesamtErgebnis');
    mSql.Add(',Akkreditiert');
    mSql.Add(',Unterauftrag');
    mSql.Add(',UnterauftragWer');
    mSql.Add(',Beginn_Wer');
    mSql.Add(',Beginn_Dat');
    mSql.Add(',Beginn_Zeit');
    mSql.Add(',Ende_Wer');
    mSql.Add(',Ende_Dat');
    mSql.Add(',Ende_Zeit');
    mSql.Add(',Beurteilung');
    mSql.Add(',AbschlussDat');
    mSql.Add(',ErfassKz');
    mSql.Add(',KundenAuftrag');
    mSql.Add(',VersDatum');
    mSql.Add(',ErgebnisTextNrArr1');
    mSql.Add(',ErgebnisTextNrArr2');
    mSql.Add(',ErgebnisTextNrArr3');
    mSql.Add(',ErgebnisTextNrArr4');
    mSql.Add(',ErgebnisTextNrArr5');
    mSql.Add(',Historie');
    mSql.Add(',PBNr');
    mSql.Add(',Monat');
    mSql.Add(',Satz_Nr');
    mSql.Add(',PBGenehm_Genehmigt');
    mSql.Add(',PBGenehm_Wer');
    mSql.Add(',PBGenehm_Dat');
    mSql.Add(',PBGenehm_Zeit');
    mSql.Add(',PiInLabor_Status');
    mSql.Add(',PiInLabor_WerIn');
    mSql.Add(',PiInLabor_DatIn');
    mSql.Add(',PiInLabor_ZeitIn');
    mSql.Add(',PiInLabor_WerAus');
    mSql.Add(',PiInLabor_DatAus');
    mSql.Add(',PiInLabor_ZeitAus');
    mSql.Add(',POA');
    mSql.Add(',PbMitVersion');
    mSql.Add('FROM pruef');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlHoneytrace(aHoneytraceFields: array of THoneytraceFields; aHoneytraceStatus: array of THoneytraceActive): string;
var
  mSql: TStringList;
  i: integer;
  s: string;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' ID');
    mSql.Add(',AngelegtAm');
    mSql.Add(',AngelegtVon');
    mSql.Add(',PB_PDF');
    mSql.Add(',PB_Json');
    mSql.Add(',TilkalID');
    mSql.Add(',Status');
    mSql.Add(',isActive');
    mSql.Add(',PDF_ID');
    mSql.Add(',Honeytrace');
    mSql.Add(',HoneytraceBatch');
    mSql.Add(',PB_PDF_NAME');
    mSql.Add('FROM Honeytrace_V H');

//  s := '';
//  for i := 0 to Length(aHoneytraceFields)-1
//  do begin
//    if(i > 0)
//    then s := ',' + s;
//
//    s := s + IntToStr(Integer(aHoneytraceFields[i]));
//  end;//for
//
//  if(Trim(s) <> '' )
//  then mSql.Add(Format('and H.Status in (%s)',[s]));
//
//  s := '';
//  for i := 0 to Length(aHoneytraceStatus)-1
//  do begin
//    if(i > 0)
//    then s := ',' + s;
//
//    s := s + IntToStr(Integer(aHoneytraceStatus[i]));
//  end;//for
//
//  if(Trim(s) <> '' )
//    then mSql.Add(Format('and H.isActive in (%s)',[s]));

    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlPA_Detail: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' P.SafePAPIAnalyse_ID');
    mSql.Add(',P.SafePA_ID');
    mSql.Add(',P.PINr');
    mSql.Add(',P.PIPABemerkung');
    mSql.Add(',P.Ulfd');
    mSql.Add(',P.Analyseart');
    mSql.Add('  FROM SafePAPIAnalyse_V P');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlPA_Master: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' P.SafePA_ID');
    mSql.Add(',P.PANr');
    mSql.Add(',P.PAVersion');
    mSql.Add(',P.Kundennummer');
    mSql.Add(',P.PABemerkung');
    mSql.Add(',P.CreatedOn');
    mSql.Add(',P.isActive');
    mSql.Add(',P.Rechnungsnummer');
    mSql.Add(',P.CreatedByID');
    mSql.Add('  FROM SafePA_V P');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlPA_MD: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' SafePA_ID');
    mSql.Add(',PANr');
    mSql.Add(',PAVersion');
    mSql.Add(',Kundennummer');
    mSql.Add(',PABemerkung');
    mSql.Add(',CreatedOn');
    mSql.Add(',isActive');
    mSql.Add(',Rechnungsnummer');
    mSql.Add(',CreatedByID');
    mSql.Add(',PINr');
    mSql.Add(',Ulfd');
    mSql.Add(',Analyseart');
    mSql.Add(',PIPABemerkung');
    mSql.Add(',SafePAPIAnalyse_ID');
    mSql.Add('FROM SafePA_MasterDetail_V');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlProbe: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('REC_ID');
    mSql.Add(',PINr');
    mSql.Add(',PIDat');
    mSql.Add(',PILfd');
    mSql.Add(',KundenNummer0');
    mSql.Add(',KundenNummer1');
    mSql.Add(',KundenNummer2');
    mSql.Add(',KopieNr');
    mSql.Add(',StrukturKey');
    mSql.Add(',Abgeschlossen');
    mSql.Add(',Gesamtergebnis');
    mSql.Add(',VorlaeufigKz');
    mSql.Add(',PVDat');
    mSql.Add(',PVLfd');
    mSql.Add(',ErfassKz');
    mSql.Add(',ProbenEingang');
    mSql.Add(',VerfallDat');
    mSql.Add(',EingangPer');
    mSql.Add(',Verpackung');
    mSql.Add(',Anzahl');
    mSql.Add(',Temperatur');
    mSql.Add(',Sicherung');
    mSql.Add(',Sichtpruefung');
    mSql.Add(',Infos');
    mSql.Add(',Produkt');
    mSql.Add(',Charge1');
    mSql.Add(',Charge2');
    mSql.Add(',Probenentnahme');
    mSql.Add(',TerminDat');
    mSql.Add(',TerminZeit');
    mSql.Add(',IntFirma');
    mSql.Add(',IntLandKz');
    mSql.Add(',LagerraumKz');
    mSql.Add(',HerkunftslandKz');
    mSql.Add(',IntKopierGrund');
    mSql.Add(',PaBemerkung');
    mSql.Add(',Siegelnummer');
    mSql.Add(',Probenlagerzeit');
    mSql.Add(',Historie');
    mSql.Add(',VersenderLand');
    mSql.Add('FROM proben');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlProbenAnalyse(aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive): string;
var
  mSql: TStringList;
  i: integer;
  s: string;
  //-----------
  function FindHoneytracField(aSuchFeld: TProbenAnalyseFields):Boolean;
  var
    i: integer;
  begin
    result := False;
    for i := 0 to Length(aProbenAnalyseFields)-1
    do begin
      if(aSuchFeld = aProbenAnalyseFields[i])
      then begin
        result := true;
        exit;
      end;//if
    end;//for
  end;
  //-----------
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' P.ID');
    mSql.Add(',P.RefPDF');
    mSql.Add(',P.PI');
    mSql.Add(',P.PA');
    mSql.Add(',P.PI_PA_Bemerkung');
    mSql.Add(',P.PB_Nr');
    mSql.Add(',P.PB_Datum');
    mSql.Add(',H.Status');
    mSql.Add(',P.Honeytrace');
    mSql.Add(',P.AngelegtAm');
    mSql.Add(',P.AngelegtVon');

    if FindHoneytracField(pafPB_PDF)
    then mSql.Add(',P.PB_PDF');

    if FindHoneytracField(pafJson)
    then mSql.Add(',H.PB_Json');

    mSql.Add(',P.PB_PDF_Name');
    mSql.Add(',P.PDF_SuchName');
    mSql.Add(',H.TilkalID');
    mSql.Add(',H.TilkalHash');
    mSql.Add(',H.isActive');
    mSql.Add(',P.Ulfd');
    mSql.Add(',P.GesamtErgebnis');
    mSql.Add(',P.Produkt');
    mSql.Add(',H.ID HoneytraceID');
    mSql.Add(',P.AngelegtAmNurDatum');
    mSql.Add(',P.PI_Datum');
    mSql.Add(',P.Art');
    mSql.Add(',P.PruefErgebnis');
    mSql.Add(',P.Abgesendet');
    mSql.Add(',P.FibuAusgegeben_');
    mSql.Add(',P.FuerKunde');
    mSql.Add(',P.NachuntersuchNr');
    mSql.Add(',P.WennDannTabNr');
    mSql.Add(',P.TerminDat');
    mSql.Add(',P.TerminZeit');
    mSql.Add(',P.TempSnr');
    mSql.Add(',P.ABSent');
    mSql.Add(',P.StatusLabor');
    mSql.Add(',P.FuerKundeZ1');
    mSql.Add(',P.FuerKundeZ2');
    mSql.Add(',P.Genehmigt');
    mSql.Add(',P.ZusatzPB4KundNr');
    mSql.Add(',P.PbKorrNr');
    mSql.Add(',P.UnterschriftNr');
    mSql.Add(',P.Akkreditiert');
    mSql.Add(',P.Unterauftrag');
    mSql.Add(',P.UnterauftragWer');
    mSql.Add(',P.Beginn_Wer');
    mSql.Add(',P.Beginn_Datum');
    mSql.Add(',P.Beginn_Zeit');
    mSql.Add(',P.Ende_Wer');
    mSql.Add(',P.Ende_Datum');
    mSql.Add(',P.Ende_Zeit');
    mSql.Add(',P.Beurteilung');
    mSql.Add(',P.AbschlussDat');
    mSql.Add(',P.ErfassKz');
    mSql.Add(',P.KundenAuftrag');
    mSql.Add(',P.VersandDatum');
    mSql.Add(',P.Historie');
    mSql.Add(',P.PBGenehmigung_Genehmigt');
    mSql.Add(',P.PBGenehmigung_Wer');
    mSql.Add(',P.PBGenehmigung_Datum');
    mSql.Add(',P.PBGenehmigung_Zeit');
    mSql.Add(',P.PiInLabor_Status');
    mSql.Add(',P.PiInLabor_WerIn');
    mSql.Add(',PiInLabor_DatumIn');
    mSql.Add(',P.PiInLabor_ZeitIn');
    mSql.Add(',P.PiInLabor_WerAus');
    mSql.Add(',P.PiInLabor_DatumAus');
    mSql.Add(',P.PiInLabor_ZeitAus');
    mSql.Add(',P.StandardTextVerwenden');
    mSql.Add(',P.POA');
    mSql.Add(',P.ErgebnisTextNr1');
    mSql.Add(',P.ErgebnisTextNr2');
    mSql.Add(',P.ErgebnisTextNr3');
    mSql.Add(',P.ErgebnisTextNr4');
    mSql.Add(',P.ErgebnisTextNr5');
    mSql.Add(',P.PI_Lfd');
    mSql.Add(',P.PbNr');
    mSql.Add(',P.PB_Lfd');
    mSql.Add(',P.PB_NrMitKorr');
    mSql.Add(',P.PruefauftragKategorie');
    mSql.Add(',P.HoneytraceBatch');
    mSql.Add(',P.PruefauftragGedrucktAm');
    mSql.Add(',P.KundeNr');
    mSql.Add('FROM ProbenAnalyse_V P');
    mSql.Add('Left join Honeytrace H on H.FK_ProbenAnalyse = P.ID');

    s := '';
    for i := 0 to Length(aProbenAnalyseFields)-1
    do begin
      if(i > 0)
      then s := ',' + s;

      s := s + IntToStr(Integer(aProbenAnalyseFields[i]));
    end;//for

    if(Trim(s) <> '' )
    then mSql.Add(Format('and Status in (%s)',[s]));

    s := '';
    for i := 0 to Length(aHoneytraceStatus)-1
    do begin
      if(i > 0)
      then s := ',' + s;

      s := s + IntToStr(Integer(aHoneytraceStatus[i]));
    end;//for

    if(Trim(s) <> '' )
    then mSql.Add(Format('and isActive in (%s)',[s]));

    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

function TProbeData.MakeSqlProbePruefauftrag: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('REC_ID');
    mSql.Add(',PINr');
    mSql.Add(',P_ULfd');
    mSql.Add(',Art');
    mSql.Add(',PaNr');
    mSql.Add(',PbDat');
    mSql.Add(',PBLfd');
    mSql.Add(',ULfd');
    mSql.Add(',Status');
    mSql.Add(',PruefErgebnis');
    mSql.Add(',Abgesendet');
    mSql.Add(',FibuAusgegeben_');
    mSql.Add(',FuerKunde');
    mSql.Add(',NachuntersuchNr');
    mSql.Add(',WennDannTabNr');
    mSql.Add(',TerminDat');
    mSql.Add(',TerminZeit');
    mSql.Add(',TempSnr');
    mSql.Add(',ABSent');
    mSql.Add(',StatusLabor');
    mSql.Add(',FuerKundeZ1');
    mSql.Add(',FuerKundeZ2');
    mSql.Add(',Genehmigt');
    mSql.Add(',ZusatzPB4KundNr');
    mSql.Add('FROM probe_pruefauftrag');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TProbeData.mtPANewRecord(DataSet: TDataSet);
begin
  Dataset['Exists'] := 1;
  Dataset['Select'] := 0;
  Dataset['InfoStatus'] := 0;
end;

procedure TProbeData.mtPASelectGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

procedure TProbeData.mtPA_NachtragenNewRecord(DataSet: TDataSet);
begin
  Dataset['FaktuPA'] := 0;
  Dataset['PruefauftragPA'] := 0;
  Dataset['PruefPA'] := 0;
  Dataset['RechNr'] := 0;
  Dataset['FaktuKundeNr'] := 0;
end;

procedure TProbeData.mtProbenAnalyseFaktuPiDatumGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin

  if(mtProbenAnalyse.IsEmpty
  or (TDateTimeField(Sender).AsString = '30.12.1899'))
  then Text := ''
  else Text := FormatDateTime('dd.mm.yyyy', TDateTimeField(Sender).AsDateTime);
end;

procedure TProbeData.mtProbenAnalysePBmitVersionsNrGetText(Sender: TField; var Text: string; DisplayText: Boolean);
var
  mPB64: int64;
  s: string;
begin
  s := StrKeepChars(Sender.AsString, cZiffern);
  TryStrToInt64(s,mPB64);
  if (mPB64 = 0)
  then Text := ''
end;

procedure TProbeData.PrepHoneytraceModusWhereSql(aHoneytraceStatus: array of THoneytraceStatus);
var
  I: Integer;
  s : string;
begin
  s := '';
  for I := 0 to Length(aHoneytraceStatus)-1
  do begin
    s := s + ':Status' + IntToStr(i);
    if(i < Length(aHoneytraceStatus)-1)
    then s := s + ',';
  end;

  if(Trim(s) <> '')
  then fProbenAnalyseWhere.Add('and Status in ('+s+')');
end;

procedure TProbeData.PrepProbeExAbDatum_WhereSql;
begin
  fProbeExWhere.Add('and AngelegtAm > :AngelegtAm');
end;

procedure TProbeData.PrepProbeExAbPI_WhereSql;
begin
  fProbeExWhere.Add('and PI >= :PI');
end;

procedure TProbeData.PrepProbeExID_WhereSql;
begin
  fProbeExWhere.Add('and ID = :ID');
end;

procedure TProbeData.PrepProbeExPI_WhereSql;
begin
  fProbeExWhere.Add('and PI = :PI');
end;

procedure TProbeData.PrepProbenAnalyseActiveWhereSql(aHoneytraceStatus: array of THoneytraceActive);
var
  I: Integer;
  s : string;
begin
  s := '';
  for I := 0 to Length(aHoneytraceStatus)-1
  do begin
    s := s + ':isActive' + IntToStr(i);
    if(i < Length(aHoneytraceStatus)-1)
    then s := s + ',';
  end;

  if(Trim(s) <> '')
  then fProbenAnalyseWhere.Add('and H.isActive in ('+s+')');
end;

procedure TProbeData.PrepProbenAnalyseWhereID;
begin
  fProbenAnalyseWhere.Add('and P.ID = :ID');
end;

procedure TProbeData.PrepProbenAnalyseWherePA;
begin
  fProbenAnalyseWhere.Add('and P.PA = :PA');
end;

procedure TProbeData.PrepProbenAnalyseWherePI;
begin
  fProbenAnalyseWhere.Add('and P.PI = :PI');
end;

procedure TProbeData.PrepProbenAnalyseWhereUlfd;
begin
  fProbenAnalyseWhere.Add('and P.Ulfd = :Ulfd');
end;

procedure TProbeData.PrepProbePruefauftragWherePA;
begin
  fProbePruefauftragWhere.Add('and PaNr = :PaNr');
end;

procedure TProbeData.PrepProbePruefauftragWherePI;
begin
  fProbePruefauftragWhere.Add('and PiNr = :PI');
end;

procedure TProbeData.PrepProbePruefauftragWhereP_Ulfd;
begin
  fProbePruefauftragWhere.Add('and P_Ulfd = :P_Ulfd');
end;

procedure TProbeData.PrepProbeWherePI;
begin
  fProbeWhere.Add('and PiNr = :PI');
end;

procedure TProbeData.PrepPruefWherePA;
begin
  fPruefWhere.Add('and PaNr = :PaNr');
end;

procedure TProbeData.PrepPruefWherePbMitVersion;
begin
  fPruefWhere.Add('and PbMitVersion = :PbMitVersion');
end;

procedure TProbeData.PrepPruefWherePI;
begin
  fPruefWhere.Add('and PiNr = :PI');
end;

procedure TProbeData.PrepPruefWhereUlfd;
begin
  fPruefWhere.Add('and ULfd = :ULfd');
end;

procedure TProbeData.PrepSafePA_Detail_AnalyseNr;
begin
  fSafePA_Detail_Where.Add('and P.AnalyseArt = :AnalyseArt');
end;

procedure TProbeData.PrepSafePA_Detail_PI;
begin
  fSafePA_Detail_Where.Add('and P.PiNr = :PI');
end;

procedure TProbeData.PrepSafePA_Detail_SafePA_ID;
begin
  fSafePA_Detail_Where.Add('and P.SafePA_ID = :SafePA_ID');
end;

procedure TProbeData.PrepSafePA_Detail_Ulfd;
begin
  fSafePA_Detail_Where.Add('and P.Ulfd = :Ulfd');
end;

procedure TProbeData.PrepSafePA_ID_Where;
begin
  fSafePA_Master_Where.Add('and P.SafePA_ID = :SafePA_ID');
end;

procedure TProbeData.PrepSafePA_IsActive;
begin
  fSafePA_Master_Where.Add('and IsActive = :IsActive');
end;

procedure TProbeData.PrepSafePA_KundeNr_Where;
begin
  fSafePA_Master_Where.Add('and P.KundenNummer = :KundenNummer');
end;

procedure TProbeData.PrepSafePA_MD_AnalyseNr;
begin
  fSafePA_MD_Where.Add('and AnalyseArt = :AnalyseArt');
end;

procedure TProbeData.PrepSafePA_MD_IsActive;
begin
  fSafePA_MD_Where.Add('and IsActive = :IsActive');
end;

procedure TProbeData.PrepSafePA_MD_KundeNr_Where;
begin
  fSafePA_MD_Where.Add('and KundenNummer = :KundenNummer');
end;

procedure TProbeData.PrepSafePA_MD_PaNr_Where;
begin
  fSafePA_MD_Where.Add('and PANr = :PANr');
end;

procedure TProbeData.PrepSafePA_MD_PI;
begin
  fSafePA_MD_Where.Add('and PiNr = :PI');
end;

procedure TProbeData.PrepSafePA_MD_SafePA_ID;
begin
  fSafePA_MD_Where.Add('and SafePA_ID = :SafePA_ID');
end;

procedure TProbeData.PrepSafePA_MD_Ulfd;
begin
  fSafePA_MD_Where.Add('and Ulfd = :Ulfd');
end;

procedure TProbeData.PrepSafePA_PaNr_Where;
begin
  fSafePA_Master_Where.Add('and P.PANr = :PANr');
end;

procedure TProbeData.PrepSafeSafePA_Detail_PAPIAnalyse_ID;
begin
  fSafePA_Detail_Where.Add('and P.SafePAPIAnalyse_ID = :SafePAPIAnalyse_ID');
end;

procedure TProbeData.PrepSafeSafePA_MD_PAPIAnalyse_ID;
begin
  fSafePA_Detail_Where.Add('and D.SafePAPIAnalyse_ID = :SafePAPIAnalyse_ID');
end;

procedure TProbeData.ResetProbeExPruefauftragGedrucktAm(aID: Integer);
begin
  try
    prcSetProbeExPruefauftragGedrucktAm.Parameters.Refresh;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@ID').Value := aID;
    prcSetProbeExPruefauftragGedrucktAm.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.ResetProbeExPruefauftragGedrucktAm'+#13#10
                                    +'ID: '+IntToStr(aID)+#13#10
                                    +E.Message);
  end;
end;

procedure TProbeData.ResetProbeExPruefauftragGedrucktAm(const aPI: string);
begin
  try
    prcSetProbeExPruefauftragGedrucktAm.Parameters.Refresh;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@PI').Value := aPI;
    prcSetProbeExPruefauftragGedrucktAm.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.ResetProbeExPruefauftragGedrucktAm'+#13#10
                                    +'PI: '+aPI+#13#10
                                    +E.Message);
  end;
end;

function TProbeData.SetPA_Active(aIsActive, aSafePA_ID: Integer): Integer;
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@IsActive').Value := aIsActive;
    prcIU_SafePA.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_IsActive'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_AnalyseArt(aAnalyseart, aSafePAPIAnalyse_ID: Integer): Integer;
begin
  try
    prcIU_SafePAPIAnalyse.Parameters.Refresh;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@AnalyseArt').Value := aAnalyseart;
    prcIU_SafePAPIAnalyse.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_AnalyseArt'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_Bemerkung(const aPA_Bemerkung: string; aSafePA_ID: Integer): Integer;
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PABemerkung').Value := aPA_Bemerkung;
    prcIU_SafePA.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_Bemerkung'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_KundenNr(aKundenNr, aSafePA_ID: integer): Integer;
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@Kundennummer').Value := aKundenNr;
    prcIU_SafePA.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_KundenNr'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_Nr(aPA_Nr, aSafePA_ID: Integer): Integer;
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcIU_SafePA.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_Nr'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_PI(const aPI: string; aSafePAPIAnalyse_ID: Integer): Integer;
begin
  try
    prcIU_SafePAPIAnalyse.Parameters.Refresh;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@PINr').Value := aPI;
    prcIU_SafePAPIAnalyse.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_PI'+#13#10
                                    +'PI'+aPI+#13#10
                                    +'aSafePAPIAnalyse_ID: '+IntToStr(aSafePAPIAnalyse_ID)+#13#10
                                    +E.Message);
  end;
end;

function TProbeData.SetPA_PIPABemerkung(const aPIPABemerkung: string; aSafePAPIAnalyse_ID: Integer): Integer;
begin
  try
    prcIU_SafePAPIAnalyse.Parameters.Refresh;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@PIPABemerkung').Value := aPIPABemerkung;
    prcIU_SafePAPIAnalyse.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_PIPABemerkung'+#13#10
                                    +'aSafePAPIAnalyse_ID: '+IntToStr(aSafePAPIAnalyse_ID)+#13#10
                                    +E.Message);
  end;
end;

/// <summary>
/// Rechnungs-Nr. in SafePA setzen
/// Alle Datensätzte mit @PaNr erhalten die Rechungs-Nr aus FakturPA_V.
/// In der Abfrage für FakturPA_V wird nach @PaNr gesucht.
/// Es wird der Wert aus dem ersten Eintrag verwendet
/// Ein PA wird immer in einer Rechnung abgerechnet. 
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein. 
/// Ansonsten liegt ein Fehler vor.
/// </summary>
procedure TProbeData.SetPA_RechnungsNr(aPA_Nr: Integer);
begin
  try
    prcU_SafePA_RgNr.Parameters.Refresh;
    prcU_SafePA_RgNr.Parameters.ParamByName('@PaNr').Value := aPA_Nr;
    prcU_SafePA_RgNr.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_RechnungsNr(aPA_Nr: Integer)'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_RechnungsNr(aRechnungsnummer, aSafePA_ID: Integer): Integer;
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@Rechnungsnummer').Value := aRechnungsnummer;
    prcIU_SafePA.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_RechnungsNr(aRechnungsnummer, aSafePA_ID: Integer)'+#13#10+E.Message);
  end;
end;

function TProbeData.SetPA_Ulfd(aUlfd, aSafePAPIAnalyse_ID: Integer): Integer;
begin
  try
    prcIU_SafePAPIAnalyse.Parameters.Refresh;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcIU_SafePAPIAnalyse.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetPA_Ulfd'+#13#10
                                    +'aSafePAPIAnalyse_ID: '+IntToStr(aSafePAPIAnalyse_ID)+#13#10
                                    +E.Message);
  end;
end;

procedure TProbeData.SetProbeExPruefauftragGedrucktAm(aID: Integer; aDatum: TDatetime; const aAnwender: string);
begin
  try
    prcSetProbeExPruefauftragGedrucktAm.Parameters.Refresh;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@ID').Value := aID;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@PruefauftragGedrucktAm').Value := aDatum;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@Anwender').Value := aAnwender;
    prcSetProbeExPruefauftragGedrucktAm.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetProbeExPruefauftragGedrucktAm'+#13#10
                                    +'ID: '+IntToStr(aID)+#13#10
                                    +E.Message);
  end;
end;

procedure TProbeData.SetProbeExPruefauftragGedrucktAm(const aPI: string; aDatum: TDatetime; const aAnwender: string);
begin
  try
    prcSetProbeExPruefauftragGedrucktAm.Parameters.Refresh;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@PI').Value := aPI;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@PruefauftragGedrucktAm').Value := aDatum;
    prcSetProbeExPruefauftragGedrucktAm.Parameters.ParamByName('@Anwender').Value := aAnwender;
    prcSetProbeExPruefauftragGedrucktAm.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetProbeExPruefauftragGedrucktAm'+#13#10
                                    +'PI: '+ aPI+#13#10
                                    +E.Message);
  end;
end;

procedure TProbeData.SetProbenAnalyseHoneytrace(aID: Integer; aHoneytrace: THoneytraceModus);
begin
  try
    prcIU_ProbenAnalyse.Parameters.Refresh;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@Honeytrace').Value := Integer(aHoneytrace);
    prcIU_ProbenAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetProbenAnalyseHoneytrace'+#13#10+E.Message);
  end;
end;

procedure TProbeData.SetProbenAnalyseKundeNr(aID, aKundeNr: Integer);
begin
  try
    prcU_ProbenAnalyseKundeNr.Parameters.Refresh;
    prcU_ProbenAnalyseKundeNr.Parameters.ParamByName('@ID').Value := aID;
    prcU_ProbenAnalyseKundeNr.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcU_ProbenAnalyseKundeNr.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetProbenAnalyseKundeNr(aID, aKundeNr: Integer)'+#13#10+E.Message);
  end;
end;

procedure TProbeData.SetProbenAnalyseKundeNr(const aPI: string; aUlfd, aKundeNr: Integer);
begin
  try
    prcU_ProbenAnalyseKundeNr.Parameters.Refresh;
    prcU_ProbenAnalyseKundeNr.Parameters.ParamByName('@PI').Value := aPI;
    prcU_ProbenAnalyseKundeNr.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcU_ProbenAnalyseKundeNr.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcU_ProbenAnalyseKundeNr.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetProbenAnalyseKundeNr(const aPI: string; aUlfd, aKundeNr: Integer)'+#13#10+E.Message);
  end;
end;

procedure TProbeData.SetProbenAnalysePA(aID, aPA: Integer);
begin
  try
    prcIU_ProbenAnalyse.Parameters.Refresh;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PA').Value := aPA;
    prcIU_ProbenAnalyse.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetProbenAnalysePA'+#13#10+E.Message);
  end;
end;

procedure TProbeData.SetVersionsNr(aSafePA_ID, aVersionsNr: integer);
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PAVersion').Value := aVersionsNr;
    prcIU_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetVersionsNr'+#13#10+E.Message);
  end;
end;

procedure TProbeData.SetVersionsNrPA(aSafePA_ID, aVersionsNr, aPA_Nr: integer);
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PAVersion').Value := aVersionsNr;
    prcIU_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcIU_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SetVersionsNrPA'+#13#10+E.Message);
  end;
end;

function TProbeData.SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
begin
  try
    prcIU_SafePA.Parameters.Refresh;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcIU_SafePA.Parameters.ParamByName('@PAVersion').Value := aPA_Version;
    prcIU_SafePA.Parameters.ParamByName('@Kundennummer').Value := aKundennummer;
    prcIU_SafePA.Parameters.ParamByName('@PABemerkung').Value := aPA_Bemerkung;
    prcIU_SafePA.Parameters.ParamByName('@CreatedOn').Value := aCreatedOn;
    prcIU_SafePA.Parameters.ParamByName('@CreatedByID').Value := aCreatedByID;
    prcIU_SafePA.Parameters.ParamByName('@isActive').Value := aIsActive;
    prcIU_SafePA.Parameters.ParamByName('@Rechnungsnummer').Value := aRechnungsnummer;
    prcIU_SafePA.ExecProc;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SpeicherPA'+#13#10+E.Message);
  end;
end;

function TProbeData.SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aSafePAPIAnalyse_ID: Integer = 0): Integer;
begin
  try
    prcIU_SafePAPIAnalyse.Parameters.Refresh;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@SafePAPIAnalyse_ID').Value := aSafePAPIAnalyse_ID;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@PINr').Value := aPI;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@PIPABemerkung').Value := aPI_PA_Bemerkung;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcIU_SafePAPIAnalyse.Parameters.ParamByName('@Analyseart').Value := aAnalyseart;
    prcIU_SafePAPIAnalyse.ExecProc;

    result := prcIU_SafePAPIAnalyse.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SpeicherPA_PI_Analyse'+#13#10
                                    +'aSafePA_ID:'+IntToStr(aSafePA_ID)+#13#10
                                    +'PI:'+aPI+#13#10
                                    +'aUlfd:'+IntToStr(aUlfd)+#13#10
                                    +'aAnalyseArt:'+IntToStr(aAnalyseArt)+#13#10
                                    +'aSafePAPIAnalyse_ID: '+IntToStr(aSafePAPIAnalyse_ID)+#13#10
                                    +E.Message);

  end;
end;

function TProbeData.SpeicherProbePruefauftrag(aProbe: ProbenType): Boolean;
var
  i : integer;
begin
  for i := 1 to Length(aProbe.PruefAuftrag) do
  begin
    if(aProbe.PruefAuftrag[i].Art <= 0)
    then continue;

    result := SpeicherProbePruefauftrag(aProbe.PruefAuftrag[i],
                                        TProbe.Static_GetPI(aProbe),
                                        i);
  end; //for
end;

function TProbeData.SpeicherProbePruefauftrag(aPruefAuftrag: TPruefAuftrag; const aPI: string; aUlfd: Integer): Boolean;
begin
  try
    IU_ProbePruefauftrag.Parameters.Refresh;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMPINr').Value := aPI;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMPULfd').Value := aUlfd;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMArt').Value := aPruefauftrag.Art;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMPANr').Value := aPruefauftrag.PaNr;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMPBDat').Value := TConvertDatum.StaticIntDateToDateTime(aPruefAuftrag.PBDat);
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMPBLfd').Value := aPruefauftrag.PBLfd;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMULfd').Value := aPruefauftrag.ULfd;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMStatus').Value := aPruefauftrag.Status;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMPruefErgebnis').Value := aPruefauftrag.PruefErgebnis;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMAbgesendet').Value := aPruefauftrag.Abgesendet;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMFibuAusgegeben_').Value := aPruefauftrag.FibuAusgegeben_;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMFuerKunde').Value := aPruefauftrag.FuerKunde;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMNachuntersuchNr').Value := aPruefauftrag.NachuntersuchNr;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMWennDannTabNr').Value := aPruefauftrag.WennDannTabNr;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMTerminDat').Value := TConvertDatum.StaticIntDateToDateTime(aPruefauftrag.TerminDat);

    if(aPruefauftrag.TerminZeit > 0)
    then IU_ProbePruefauftrag.Parameters.ParamByName('@PRMTerminZeit').Value := ZeitStri(aPruefauftrag.TerminZeit)
    else IU_ProbePruefauftrag.Parameters.ParamByName('@PRMTerminZeit').Value := '00:00:00';

    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMTempSnr').Value := aPruefauftrag.TempSnr;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMABSent').Value := aPruefauftrag.ABSent;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMStatusLabor').Value := aPruefauftrag.StatusLabor;
// TODO -cTProbeData.SpeicherProbePruefauftrag: @PRMFuerKundeZ1
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMFuerKundeZ1').Value := 0;
// TODO -cTProbeData.SpeicherProbePruefauftrag: @PRMFuerKundeZ2
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMFuerKundeZ2').Value := 0;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMGenehmigt').Value := aPruefauftrag.Genehmigt;
    IU_ProbePruefauftrag.Parameters.ParamByName('@PRMZusatzPB4KundNr').Value := aPruefauftrag.ZusatzPB4KundNr;
    IU_ProbePruefauftrag.ExecProc;
    result := true;
  except
    on E : Exception
    do raise ELadisException.Create('Fehler in TProbeData.SpeicherProbePruefauftrag(aPruefAuftrag: TPruefAuftrag; const aPI: string; aUlfd: Integer)'+#13#10+E.Message);
  end;
end;

class procedure TProbeData.StaticLoescheProbeEx(aID: Integer);
var
  mProbeData: TProbeData;
begin
  mProbeData:= TProbeData.Create(nil);
  try
    mProbeData.LoescheProbeExID(aID);
  finally
    mProbeData.Free;
  end;
end;

class procedure TProbeData.StaticLoescheProbeEx(const aPI: string);
var
  mProbeData: TProbeData;
begin
  mProbeData:= TProbeData.Create(nil);
  try
    mProbeData.LoescheProbeExPI(aPI);
  finally
    mProbeData.Free;
  end;
end;

class procedure TProbeData.StaticLoescheProbePI(const aPI, aBenutzer: string);
var
  mProbeData: TProbeData;
begin
  mProbeData := TProbeData.Create(nil);
  try
    mProbeData.LoescheProbePI(aPI, aBenutzer);
  finally
    mProbeData.Free;
  end;
end;

procedure TProbeData.U_HoneytraceActiveByFK(aFK_ProbenAnalyse, aActive: Integer);
begin
  try
    prcU_HoneytraceAktiv.Parameters.Refresh;
    prcU_HoneytraceAktiv.Parameters.ParamByName('@FK_ProbenAnalyse').Value := aFK_ProbenAnalyse;
    prcU_HoneytraceAktiv.Parameters.ParamByName('@ActiveStatus').Value := aActive;
    prcU_HoneytraceAktiv.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_HoneytraceActiveByID'+#13#10+E.Message);
  end;
end;

procedure TProbeData.U_HoneytraceActiveByID(aID, aActive: Integer);
begin
  try
    prcU_HoneytraceAktiv.Parameters.Refresh;
    prcU_HoneytraceAktiv.Parameters.ParamByName('@ID').Value := aID;
    prcU_HoneytraceAktiv.Parameters.ParamByName('@ActiveStatus').Value := aActive;
    prcU_HoneytraceAktiv.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_HoneytraceActiveByID'+#13#10+E.Message);
  end;
end;

procedure TProbeData.U_HoneytraceResponseFields(aID: Integer; const aTilkalID, aTilkalHash: string);
begin
  U_HoneytraceResponseFields(aID,
                             aTilkalID,
                             aTilkalHash,
                             htsDatenAnTilkalVersendet);
end;

procedure TProbeData.U_HoneytraceResponseFields(aID: Integer; const aTilkalID, aTilkalHash: string; aHoneytraceStatus: THoneytraceStatus);
begin
  try
    prcIU_Honeytrace.Parameters.Refresh;
    prcIU_Honeytrace.Parameters.ParamByName('@ID').Value := aID;
    prcIU_Honeytrace.Parameters.ParamByName('@TilkalID').Value := aTilkalID;
    prcIU_Honeytrace.Parameters.ParamByName('@TilkalHash').Value := aTilkalHash;
    prcIU_Honeytrace.Parameters.ParamByName('@Status').Value := Integer(htsDatenAnTilkalVersendet);
    prcIU_Honeytrace.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_HoneytraceResponseFields'+#13#10+E.Message);
  end;
end;

procedure TProbeData.U_HoneytraceStatus(aID: Integer; aHoneytraceStatus: THoneytraceStatus);
begin
  try
    prcIU_Honeytrace.Parameters.Refresh;
    prcIU_Honeytrace.Parameters.ParamByName('@ID').Value := aID;
    prcIU_Honeytrace.Parameters.ParamByName('@Status').Value := Integer(aHoneytraceStatus);
    prcIU_Honeytrace.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_HoneytraceStatus'+#13#10+E.Message);
  end;
end;

procedure TProbeData.U_ProbenAnalyseAbschluss(aPI: int64; aUlfd: Integer; aAbschluss_Datum: TDateTime; aStatus: Integer; aID: Integer = 0);
begin
  try
    prcU_ProbenAnalyseAbschluss.Parameters.Refresh;
    prcU_ProbenAnalyseAbschluss.Parameters.ParamByName('@ID').Value := aID;
    prcU_ProbenAnalyseAbschluss.Parameters.ParamByName('@PI').Value := IntToStr(aPI);
    prcU_ProbenAnalyseAbschluss.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcU_ProbenAnalyseAbschluss.Parameters.ParamByName('@Status').Value := aStatus;
    prcU_ProbenAnalyseAbschluss.Parameters.ParamByName('@AbschlussDatum').Value := TConvertDatum.StaticDateStringToDate(DateToStr(aAbschluss_Datum),
                                                                                                                                  true // Gibt null zurueck bei ungültigem Datum
                                                                                                                                  );
    prcU_ProbenAnalyseAbschluss.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_ProbenAnalyseAbschluss'+#13#10+E.Message);
  end;
end;

function TProbeData.U_ProbenAnalysePB_PDF_ID(aID, aPDF_DB_Ref: Integer): Integer;
begin
  try
    prcIU_ProbenAnalyse.Parameters.Refresh;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@RefPDF').Value := aPDF_DB_Ref;
    prcIU_ProbenAnalyse.ExecProc;
    result := prcIU_ProbenAnalyse.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_ProbenAnalysePB_PDF_ID'+#13#10+E.Message);
  end;
end;

function TProbeData.U_ProbenAnalysePB_VersionNR(aID: Integer; const aPB_Nr: string; aVersionNr: Integer): Integer;
begin
  try
    prcIU_ProbenAnalyse.Parameters.Refresh;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PB_Nr').Value := aPB_Nr;
    prcIU_ProbenAnalyse.Parameters.ParamByName('@PbKorrNr').Value := aVersionNr;
    prcIU_ProbenAnalyse.ExecProc;
    result := prcIU_ProbenAnalyse.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.U_ProbenAnalysePbDatum_PbLfd'+#13#10+E.Message);
  end;
end;

/// <summary>
/// Rechnungs-Nr. in SafePA setzen
/// Alle Datensätzte mit @PaNr erhalten die Rechungs-Nr aus FakturPA_V.
/// In der Abfrage für FakturPA_V wird nach @PaNr gesucht.
/// Es wird der Wert aus dem ersten Eintrag verwendet
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Rechnungs-Nr. in SafePA setzen
/// Alle Datensätzte mit @PaNr erhalten die Rechungs-Nr aus FakturPA_V.
/// In der Abfrage für FakturPA_V wird nach @PaNr gesucht.
/// Es wird der Wert aus dem ersten Eintrag verwendet
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
/// <summary>
/// Rechnungs-Nr. in SafePA setzen
/// Alle Datensätzte mit @PaNr erhalten die Rechungs-Nr aus FakturPA_V.
/// In der Abfrage für FakturPA_V wird nach @PaNr gesucht.
/// Es wird der Wert aus dem ersten Eintrag verwendet
/// Ein PA wird immer in einer Rechnung abgerechnet.
/// Daher sollte für ein PA auch immer nur eine Rechnungsnummer vorhanden sein.
/// Ansonsten liegt ein Fehler vor.
/// </summary>
{{
Lade alle aktiven Honeytrace-Datansätze
}
{{
Lade alle PA von PI bis PI aus PerformanceInfo-Tabelle
}
{{
Lade Daten mit der PI, Analyse und Ulfd
}
{{
Laedt alle PI-Nummern aus ProbeEx ab PI-Datum
}
{{
Lade alle PA von PI bis PI aus PerformanceInfo-Tabelle
}
{{
Lade alle PA von PI bis PI aus PerformanceInfo-Tabelle
}
{{
Lade alle PI-Nummern aus Probe_Prueftrag, die nicht in ProbeEx existieren.
}
{{
Es wird in der Datenbank die Routine „U_SafePA_RgNr“  aufgerufen,
in der nach der Rechnungsnummer gesucht wird, die dann gegebenenfalls eingetragen wird.
}
{{
Tilkal gibt nach dem Versand des JSON-PDFs eine ID und einen Hash zurück,
die in die Honeytrace-Tabelle eingetragen werden.
}
{{
Tilkal gibt nach dem Versand des JSON-PDFs eine ID und einen Hash zurück,
die in die Honeytrace-Tabelle eingetragen werden.
}
end.






































































