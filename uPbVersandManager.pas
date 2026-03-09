unit uPbVersandManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbe, Typen, uVersandData, SyncObjs,
  Data.DB, uInfoTextManager,dPerformanceInfo,
  outlook2000,    dSyncDB, dProbe,
  // Outlook_TLB,
  ComObj, ActiveX, variants, uProbenAnalyse,
  uPbVersand, uStringlistEx, JvThreadTimer,
  System.Generics.Collections, System.Generics.Defaults,
  uPB_XML, XMLDoc, XMLIntf, uPbVersandDB, Data.Win.ADODB, uException, uPbVersandFehler, uFehlerForm, uFehler,
  uBasisList, uFehlerMemData, uBrukerProbenAnalyse, uProbeManager,dPDF, uPBneuErstellt;

type
  IVersandCheck = interface(IPbVersand)
  end;

  {{
  Wird im Versandmodul zum Prüfen der Auftragsanalysen verwendet.
  Im Property VersandCheckliste wird vermerkt, was geprüft wurde.
  }
  TVersandCheck = class(TPbVersand, IVersandCheck, IProbenAnalyse)
  private
    fVersandCheckListe: TBasisList<TFehlerType>;
  public
    //1 Es wird nur die Prüfberichts-Nummer gebraucht.
    constructor Create(const aPbMitVersion: string); overload;
    destructor Destroy; override;
    property VersandCheckListe: TBasisList<TFehlerType> read fVersandCheckListe write fVersandCheckListe;
  end;

  TVersandCheckList = class(TPbVersandListe)
  end;


  TExtractFn = procedure (const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean) of object;
  TZusatzDatenCheckFn = function (const aDatei: string; aPbListe: TStringList): Boolean of object;
  TBrukerOkFn = reference to procedure;
  TCheckEinenVersandFn = reference to function(aProbe: TProbe;
                                               aVersandCheck: TVersandCheck;
                                               const aPbNrText: string):Boolean;
  TAfterCheckAllVersandFn = reference to procedure(aGenehmigt: Boolean);
  TAddFehlerFn = reference to procedure(aVersandFehler: IFehler; aFehlerInfo: TStringlist);
  TPruefeEineGenehmigungFn = reference to function(aProbe: TProbe):Boolean;
  TSucheVersandCheckFn = reference to function(aDataset: TDataset; aVersandCheckList: TVersandCheckList):TVersandCheck;
  TCheckKundeKomplettAuftragFn = reference to function(aDataset: TDataset; var aKundeNr: integer):Boolean;
  TSucheVersandNotizenFn = reference to procedure(aPI: Int64; aUlfd: integer);

  EPbVersandManager = class(ELadisException)
  end;

  EPbVersandAbbruch = class(EPbVersandManager)
  public
    constructor Create;
  end;

  // Hilfsklasse
  TPbVersandManager = class(TObject)
  private
    const
      cZusatzEmails = 'Zusatz-Emails';
      cBrukerKeineWiederholung = '_BrukerReport';
      cBrukerErsteWiederholung = 'w_BrukerReport';
      cBrukerZweiteWiederholung = 'ww_BrukerReport';
      cBrukerDritteWiederholung = 'www_BrukerReport';
    var
      {{
      Field fProbe.
      }
      fProbe: TProbe;
      {{
      Field fProbeData.
      }
      fVersandData: TVersandData;
      {{
      Field fProgressbarData.
      }
      fProgressbarData: TProgressbarHelper;
      {{
      fEinzelEmailVersandListe is the state field of the EinzelEmailVersandListe property.
      }
      fEinzelEmailVersandListe: TStringListEx;
      {{
      Besteht aus Kunden-Nummern und deren PB-Listen, die in einer Email versendet werden sollten.
      }
      fSammelListe: TStringListEx;
      {{
      Field fKundenListe.
      }
      fKundenListe: TStringListEx;
      fAbbruch: Boolean;
      fPDF: TPDF_Data;
      fPbVersandDB: TPbVersandDB;
      fVersandDatasetDB: TDataSet;
      fArbeitDataset: TDataSet;
      //1 Die Eintraege sind die Dateinamen der versendete Dateien
      fAbschlussMitarbeiterNr: TStringlist;
      fArchivOrdner: string;
      fEmailTemplateDE: string;
      fEmailTemplateEN: string;
      fOutOrdner: string;
      fMitInfo: Boolean;
      {{
      Field fOutlook.
      }
      fOutlook: TOutlookApplication;
      fMailList: TList<TMailItem>;
      fMapiNamespace: _NameSpace;
      fBackupVersandList: TPbVersandListe;
      fVersandZeitPunkte: TStringlist;
      fMsgWin: THandle;
      //1 Die Eintraege sind die Dateinamen der versendete Dateien
      fVersendeteDateien: TStringlist;
      fAnzMails: Integer;
      fAfterSentChecked: Boolean;
      fDurchsuchenLaeuftEvent: THandle;
      fGestartetWann: TDateTime;
      fInfoTimer: TJvThreadTimer;
      fPbVersandFehler: IFehler;
      fFehlerForm: TFehlerForm;
      {{
      Enthaelt die PB-Nummern, die nicht mehr geprueft
      werden sollen. Diese Entscheidung wird vom Anwender
      im FehlerForm  gefaellt.
      }
      fPB_NichtmehrPruefenListe: TStringlist;
      fBrukerOrdner: string;
      fGreenFlag: TMemoryStream;
      fRedFlag: TMemoryStream;
      fArchivEmailAdressen: TStringlist;
      fConnection: TAdoConnection;
      fSyncData: TSyncData;
      fProbeData: TProbeData;
      fPerformanceInfoData: TPerformanceInfoData;
      fProbeManager: TProbeManager;
    class var
      fStaticLockProgress: TCriticalSection;
      fStaticLockDurchsuchen: TCriticalSection;
      fStaticLockFile: TCriticalSection;
      fStaticLockInfo: TCriticalSection;
    {{
    GetVersandDtl is the read access method of the VersandDtl property.
    }
    function GetVersandDtl: TDataSet;
    {{
    GetVersandMst is the read access method of the VersandMst property.
    }
    function GetVersandMst: TDataSet;
    procedure OnMailSend(Sender: TObject; var Cancel: WordBool);
    {{
    procedure OnMailClose.
    Sender, Cancel.
    }
    procedure OnMailClose(Sender: TObject; var Cancel: WordBool);
    {{
    Es gibt zwei Situationen, in denen die Mail gespeichert wird.

    1.
    Der Anwender will die Mail speichern, um sie spaeter zu versenden.
    Das wird nicht zugelassen.
    Er muss sich entscheiden, ob er versenden oder abbrechen will.

    2.
    Der Anwender hat sich fuer den Versand entschieden.
    In dem Fall speichert Outlook automatisch und das Speichern ist in Ordnung.
    Dieser Handler wird abgeschaltet. Siehe �OnMailSend�.
    }
    procedure OnMailWrite(Sender: TObject; var Cancel: WordBool);
    {{
    Routine zum Durchsuchen des Ordners �aOrdner� nach Dateien des Typs �aDateiTyp�.
    in �aDateiListe� wird das Gefundene zurueckgegeben.
    Jede Datei, wird nur einmal in die Liste aufgenommen.
    Dateien, deren Namen einen Wert aus �aIgnorieren� enthalten, werden nicht in die Liste aufgenommen.
    }
    procedure ErstelleDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aIgnorFn: TIgnorFn = nil);
    //1 Sucht im Ordner nach Dateien, in deren Namen die PI auftaucht
    {{
    procedure SuchePiDateien.
    aOrdner, aPI, aDateiListe, aInfoListe.
    }
    procedure SuchePiDateien(const aOrdner: string; aPI: LongWord; aDateiListe, aInfoListe: TStringList; aIgnorieren: TArray<String>);
    {{
    Fuellt EinzelEmailVersandListe mit den Kunden und deren Versand-Daten,
    die in einer Email gesendet werden.
    Der Client-Dataset VersandData.mtVersandMst wird durchlaufen.
    Jeder darin befindliche Datensatz wird zunaechst geprueft, ob er generell versendet werden soll.
    Wenn ja, wird geprueft, ob er in einer Einzel-Email versendet werden soll.
    Falls auch das zutrifft, wird ein Eintrag in EinzelEmailVersandListe erzeugt.

    Das Zusammenstellen der Dateinamen erfolgt über drei Stringlisten, die hierarchisch miteinander verbunden sind.
    Die erste enthält die Kundennummern -> EinzelEmailVersandListe.
    Die nächste (mPbMitVersionListe), die in der Objektliste von EinzelEmailVersandListe angehängt ist,
    enthält die PB-Nummern mit der Versions-Nr, die zu dem jeweiligen Kunden gehören.
    Dann folgt die Liste mit den Dateinamen (mPbDateiListe), die zu der jeweiligen PB-Nummer gehören.
    Diese Liste ist in der Objektliste von mPbMitVersionListe angehängt.
    }
    procedure ErstelleEinzelEmailVersandListe;
    {{
    procedure SendeDatenFuerKunde.
    aVersandListe.
    }
    procedure SendeDatenFuerKunde(aKundeNr: Integer; aKundenNrListe: TStringList; var aMailNr: Integer; aAnzMails: Integer);
    {{
    procedure VersendeEmail.
    aPB.
    }
    procedure DoEmail(aKundeNr: Integer; aDateien: TStringList);
    {{
    Fuellt fSammelListe mit den Kunden und deren Versand-Daten, die in einer Email gesendet werden.
    Der Client-Dataset VersandData.mtVersandMst wird durchlaufen.
    Jeder darin befindliche Datensatz wird zunaechst geprueft, ob er generell versendet werden soll.
    Wenn ja, wird geprueft, ob er als Sammel-Email versendet werden soll.
    Falls auch das zutrifft, wird f�r jeden darin befindlichen Kunden ein Eintrag in fSammelListe erzeugt.
    An diesem Eintrag wird ein TPbVersandListe-Objekt gehaengt, in dem sich alle Versand-Daten befinden, die den obigen Bedingungen entsprechen.
    fSammelListe ignoriert doppelte Eintraege.
    Das heisst, jeder Kunde ist nur einmal in der Liste vorhanden.
    Desweiteren wird die Kunden-Nr. in fKundenListe eingetragen.
    fKundenListe ignoriert doppelte Eintraege.
    }
    procedure ErstelleSammelVersandListe;
    {{
    Prueft, ob der OUT-Ordner gesetzt ist und, wenn ja, ob er existiert.
    }
    function PrepOrdner(const aOrdner: string): string;
    {{
    Ruft fuer jede Datei in "aDateiListe" die Procedure "ExtractDateiData" auf.
    "ExtractDateiData" gibt jeweils eine Liste mit den Nummern der PI und PB zurueck.
    Diese Listen werden geprueft.
    Wenn alles ok ist, wird "fProbeData.ImportPruef" aufgerufen.
    Dort werden Datensaetze fuer Client-Tabellen erzeugt.
    Wenn "aInfoListe" zugewiesen ist, werden Probleme dort protokolliert.
    }
    procedure ExtractDateien(const aOrdner: string; aDateiListe: TStringList; aExtractFn: TExtractFn; aInfoListe: TStringList; aFormularTyp: TFormularTyp; aZusatzDatenCheckFn: TZusatzDatenCheckFn = nil);
    procedure ExtractPBausExcel(const aDatei: string; aPbListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean); overload;
    procedure ExtractPBundPIausExcel(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean); overload;
    //1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    procedure ExtractPBundPIausPDF(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
    {{
    Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    PB und PI werden aus dem Dateinamen extrahiert
    }
    procedure ExtractPBundPIausAI(const aDatei: string; aPbListe, aPiListe : TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
    {{
    Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    PI und PB werden aus dem Dateinamen extrahiert
    }
    procedure ExtractPBausWirkstoff(const aDatei: string; aPbListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
    {{
    Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    PB wird aus dem Dateinamen extrahiert
    }
    procedure ExtractPBundPIausBruker(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
    {{
    Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    PB wird aus dem Dateinamen extrahiert
    }
    procedure ExtractPBundPIausWirkstoff(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
    //1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    procedure ExtractPBausXml(const aDatei: string; aPbListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
    //1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    procedure ExtractPBundPIausCsv(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
    //1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    procedure ExtractPBundPIausHoneytraceJson(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
    //1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    procedure ExtractPBundPIausPolleCsv(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
    //1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
    procedure ExtractPBundPIausXml(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
    {{
    <summary>TPbVersandManager.SucheZusatzDateien
    </summary>
    <param name="aDateiTyp"> (string)
    Dateityp, nach de mgesucht werden soll.
    </param>
    <param name="aExtractFn"> (TExtractFn)
    Delegate zur Suche nach den Zusatzdaten.
    </param>
    <param name="aInfoListe"> (TStringList) </param>
    <param name="aZusatzDatenCheckFn"> (TZusatzDatenCheckFn)
    Delegate zum Pr�fen der Zusatzdaten.
    </param>
    Zusatzdaten, wie XML oder Excel suchen.
    Erstellt eine Dateiliste entsprechend "aDateiTyp".
    Wenn etwas gefunden wurde, wird die Routine "ExtractDateien" aufgerufen.
    Die Delegaten werden als Parameter durchgereicht.
    }
    procedure SucheZusatzDateien(const aDateiTyp: string; aExtractFn: TExtractFn; aInfoListe: TStringList; const aSuchPrefix: string; aZusatzDatenCheckFn: TZusatzDatenCheckFn; aFormularTyp: TFormularTyp; aIgnorFn: TIgnorFn = nil);
    {{
    Fuellt �fKundenListe� mit den Kunden aus �fVersandData.PbVersandListe� .
    Jeder Kunde wird nur einmal in die Liste aufgenommen.
    }
    procedure FuelleKundenListe;
    {{
    "aDateiListe" enthaelt die Namen der abgeschlossenen Dateien,
    die hier ins Archiv "aArchivOrdner" verschoben werden.
    }
    procedure VerschiebeInArchiv(aDateiListe: TStringList; const aArchivOrdner: string);
    //1 Pr�ft, ob der Archiv-Ordner vorhanden bzw. gesetzt ist
    function PruefeArchivOrdner(out aArchivOrdner: string): Boolean; overload;
    //1 Laden des E-Mail-Templates je nach Sprache.
    function LadeEmailTemplate(aRemoveTags: array of string; aSprache: TSprache): string;
    function GetVersandListe: TPbVersandListe;
    //1 Laden des E-Mail-Templates je nach Sprache.
    function IsWirkstoffliste(const aDateiname: string): Boolean;
    //1 Prueft, ob der Dateiname bei der Suche nach Wirkstoff-Listen ignoriert wird.
    function IgnorBeiSucheWirkstofflisten(const aDateiname: string): Boolean;
    //1 Prueft, ob es ich bei dem Dateinamen um eine Wirkstoff-Liste handelt.
    function IsAI(const aDateiname: string): Boolean;
    //1 Prueft, ob der Dateiname bei der Suche nach AI-Listen ignoriert wird.
    function IgnorBeiSucheAI(const aDateiname: string): Boolean;
    {{
    Delegate-Methode, die bei der Suche nach PB-PDF verwendet wird.
    Wirkstofflisten und AI (Zusatz-Informationen) sind auch PDF-Dateien, die aber hier ignoriert werden m�ssen.
    }
    function IgnorBeiSuchePbPDF(const aDateiname: string): Boolean;
    {{
    Prueft, ob die Dateien in �aDateiListe� an zusaetzliche E-Mail-Adressen versendet werden und
    haengt diese ggfs. im Key-Value-Format an die Dateiliste.
    }
    function SucheZusatzEmailAdressen(aDateiListe: TStringList): Boolean;
    function GetLokalOut: string;
    procedure CheckDbEintraege;
    {{
    Prueft, ob die Eintraege aus der DB in "aPbVersandListe" vorhanden sind.
    Wenn nicht, werden sie aus der DB geloescht.
    }
    procedure CheckPbNrEintraege;
    {{
    Sucht den Datensatz mit der Datei in "fBackupVersandList"
    und prueft, ob das letzte Modifikations-Zeitpunkt darin dem der "aDatei" entspricht
    }
    function CheckLastWriteTime(const aDatei: string): TEqualResult;
    function GetOutOrdner: string;
    {{
    Es kommt vor, dass die Anwender den PB drucken und spaeter
    die Ladis-Funktion "PB auf anderen Kundne drucken" ausfuehren.
    Dann muessen die DB-Eintreage und die Dateien in den OUT- und
    Kunden-Ordnern geloescht werden.

    Die Routine prueft Kunden-Nummern.
    Wenn sie nicht gleich sind, wird ein Eintrag die Liste "aDeleteData" erzeugt.
    }
    procedure PruefeKundenAenderung(aDeleteData: TPbVersandListe; aNeuKundeNr, aAltKundeNr: Integer; const aPbNr: string; out oKundeNr: Integer; aVersandListe: TPbVersandListe);
    function GetKomplettTimeInfo: string;
    //1 Sammelt alles Dateien aus dem Ordner in die Liste
    procedure ErstelleOrdnerDateiliste(const aOrdner: string; aDateiliste: TStringList);
    {{
    Prueft, ob es in der Versandliste A-Versionen gibt.
    Wenn, ja werden alle anderen Eintraege mit der gleichen PB-Nr. ebenfalls auf diese Version gesetzt.
    Das ist notwendig, da in den Namen der AI- bzw. Wirkstoffdateien kein Versions-Kennzeichen vorkommt.
    }
    procedure EvalVersion;
    procedure onInfoTimer(sender: TObject);
    {{
    Prüft, ob die PI mit der PB-Nr. geladen werden  kann.
    Falls nicht, wird ein Eintrag fuer die Problemliste erzeugt.
    }
    function CheckPiPerPbNummer(aAllePruefen: Boolean): Boolean;
    procedure onFehlerGridUpdateData(aSender: TObject);
    procedure onAllePruefenClick(aSender: TObject);
    procedure onAlleNichtPruefen(aSender: TObject);
    procedure onExtrax01(aSender: TObject);
    procedure onAlleNochmalPruefen(aSender: TObject);
    {{
    �XML-, EXCEL-, AI-Dateien usw. sind Dateien, die zu einem PB-PDF geh�ren.
    Waisen sind Dateien, deren PB-PDF nicht gefunden wird.
    Diese Routine sucht in den DB-Daten nach solchen Waisen und l�scht sie.
    }
    procedure LoescheWaisen;
    function GetMitInfo: Boolean;
    procedure SetMitInfo(Value: Boolean);
    procedure CheckBruker(aPbVersandListe: TPbVersandListe; aDateiListe: TStringList); overload;
    {{
    Fuellt "aListe" mit den PB-Nummern aus "aVersandListe".
    "aListe" darf keine Duplicate aufnehmen!
    }
    procedure ErstellePbNummernListe(aListe: TStringList; aVersandListe: TPbVersandListe; aClearList : Boolean = true);
    procedure EvalNotiz(aNotizListe: TStringlistEx; const aNotiz: string);
    procedure DoHoneytrace(aDateien: TStringList);
    procedure DoPB_PDF(aDateien: TStringList);
    function KopiereInLokalOutOrdner(const aDatei: string): string;
    function KopiereInOutOrdnerPrim(const aDatei, aOutOrdner: string): string;
  public
    {{
    Constructor Create overrides the inherited Create.
    First inherited Create is called, then the internal data structure is initialized
    }
    constructor Create(aConnection: TAdoConnection; const aOutOrdner: string);
    {{
    Destructor Destroy overrides the inherited Destroy.
    First all owned fields are free'd, finally inherited Destroy is called.
    }
    destructor Destroy; override;
    function KopiereInOutOrdner(const aDatei: string): string;
    {{
    Prueft, ob die Datei in �aDateiname� ein Pruefbericht ist.
    Dann wird versucht die Probe mit der PB-Nummer, die in �aPB� ist, zu laden.
    Wenn das nicht gelingt, ist die PB-Nr. in �aPB� ungueltig.
    Diese Kontrolle ist notwendig, weil die PB-Nummern in Ladis manchmal verloren gehen.
    (Z.B �0000000000�)
    }
    function CheckEinenVersand(aPI: int64; const aPB, aPbMitVersion: string; aAnalyseNr: Integer; const aAnalyseBez: string; aKundeNr: Integer; const aKundeName, aDateinamePB: string; aDB_ID, aUlfd: Integer; aBrukerFehlt: Boolean; const aProbe: TProbe; aVersandCheck: TVersandCheck; const aZusatzInfo: string = ''): Boolean;
    class procedure StaticBrukerFehlerEmail(aInfo: TStringList); static;
    function PruefeGenehmigungen(aDataset: TDataset; aCheckEinenVersandFn: TCheckEinenVersandFn; aAddFehlerFn: TAddFehlerFn; aPruefeEineGenehmigungFn: TPruefeEineGenehmigungFn; aVersandCheckList: TVersandCheckList; aSucheVersandCheckFn: TSucheVersandCheckFn; aSucheVersandNotizenFn: TSucheVersandNotizenFn; aAfterCheckAllVersandFn: TAfterCheckAllVersandFn; aClearFehler: Boolean = false): Boolean;
    {{
    Sucht den Datensatz mit der Datei in "fBackupVersandList"
    und prueft, ob der Kunde darin dem Kunden aus dem Parameter �aKunde� entspricht
    }
    function EqualKundeNr(const aNurDatei: string; aKundeNr: Integer): TEqualResult;
    {{
    Laedt alle noch nicht versendeten oder abgeschlossenen Daten des Mitarbeiters aus der DB.
    Es wird geprueft, ob fuer Datei-Eintraege der Datensaetze entsprechende Dateien vorhanden sind.
    Falls nicht, wird der Datenbankeintrag geloescht.
    Au�erdem wird bei Dateien, die kein PB-PDF sind, geprueft,
    ob solch ein PB-PDF fuer den PB vorhanden ist.
    Wenn nicht, werden alle Eintraege dieser PB-Nr. ebenfalls geloescht.
    }
    procedure CheckDateien(aMitarbeiterNr: Integer);
    {{
    Fuellt �fBackupVersandList� mit den Versand-Daten aus der DB.
    Wenn die Datensaetze im Client-Dataset fuer die Formular-Ansicht vorhanden sind, werden einige
    Properties fuer den Eintrag in �fBackupVersandList� mit den entsprechenden Werten aus dem
    Client-Dataset vorbelegt, sonst werden Standard-Werte verwendet.
    }
    procedure FuelleVersandListe(aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aVersandListe: TPbVersandListe);
    //1 Pr�ft, ob der Archiv-Ordner vorhanden bzw. gesetzt ist
    function PruefeArchivOrdner: Boolean; overload;
    //1 Laedt die Versand-Daten aus der DB und kopiert sie in das Client-Dataset fuer die Formular-Ansicht.
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aLockType: TADOLockType; aMitarbeiterNr: Array of Integer): Boolean; overload;
    procedure DbDataToDataset(aStatus: array of TPbVersandStatus; aDateiListe: TStringList);
    {{
    Zusammenstellen der Versand-Dateien.
    Zunaechst im Verzeichnis �aOrdner� nach PB-PDF suchen.
    Normalerweise sollte das der OUT-Ordner des aktuellen Ladis-Benutzers sein.
    Aus den gefundenen Dateien werden Daten wie PB, PI, Analyse und Kunde extrahiert.
    Jetzt werden zusaetzliche Dateien ermittelt.
    Als erstes sind das Wirkstoff-Dateien, nach denen im gleichen Ordner gesucht wird.
    Die PB und PI werden aus dem Dateinamen ermittelt.
    Ebenfalls im gleichen Ordner erfolgt die Suche nach AI-Dateien.
    Auch hier muessen PB und PI im Dateinamen zu finden sein.
    Dann wird nach XML- und Excel-Dateien in den entsprechenden Kunden-Ordnern gesucht.
    Diese befinden sich im Ladis-Verzeichnis �..\XMLS\NACH_KUNDEN\KXXXXX�.
    Da dies zusaetzliche Dateien zu PB-PDF sind, werden nur die beruecksichtigt, die einen PB-Eintrag besitzen, der vorher in einer der PB-PDF-Dateien gefunden wurde.
    Abschlie�end werden die Daten fuer die Ansicht im Versand-Formular in Client-Datasets uebertragen.
    Zentrale Routinen sind �ErstelleDateiListe�, �ExtractDateien� und �DateiExtractPB�, die jeweils mit
    verschiedenen Delegate-Methoden aufgerufen werden. �ExtractDateien� ruft diese allerdings nicht auf,
    sondern gibt sie nur weiter.
    }
    procedure OrdnerDurchsuchen(const aOrdner: string; aMitInfo: Boolean = false);
    //1 Siehe "OrdnerDurchsuchen"
    {{
    procedure StaticOrdnerDurchsuchen.
    aOrdner, aInfoListe.
    }
    class procedure StaticOrdnerDurchsuchen(aConnection: TAdoConnection; const aOrdner: string); static;
    {{
    procedure Versenden.
    }
    procedure Versenden;
    {{
    procedure ProcessScanPI.
    aOrdner, aPI, aSofortScan, aInfoListe.
    }
    procedure ProcessScanPI(const aOrdner: string; aPI: LongWord; aInfoListe: TStringList = nil);
    {{
    procedure ShowDoc.
    aOwner, aOrdner, aDatei.
    }
    procedure ShowDoc(aOwner: TComponent; const aOrdner, aDatei: string);
    procedure SetAlleEigeneMail(aStatus: Boolean);
    procedure SetAlleOk(aStatus: Boolean);
    procedure ExtractDateiData(const aDatei: string; aDateiIndex, aDateiAnz: Integer; aExtractFn: TExtractFn; aFormularTyp: TFormularTyp; aZusatzDatenCheckFn: TZusatzDatenCheckFn = nil); overload;
    procedure SucheExcelDateien(aInfoListe: TStringList);
    procedure SucheAI_Dateien(const aOrdner: string; aInfoListe: TStringList);
    procedure DoBrukerDateien;
    procedure SucheWirkstoffDateien(const aOrdner: string; aInfoListe: TStringList);
    procedure SucheCsvDateien(aInfoListe: TStringList);
    procedure SucheHoneytraceDateien(aInfoListe: TStringList);
    procedure SuchePolleCsvDateien(aInfoListe: TStringList);
    procedure SucheXmlDateien(aInfoListe: TStringList);
    function ExcelDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
    function AI_DatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
    function BrukerDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
    function WirkstoffDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
    function CsvDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
    function XmlDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
    function IsDateiInListe(const aDatei: string): Boolean;
    procedure DurchsuchenAbbrechen(Sender: TObject);
    procedure Abschliessen(aMsgWin: THandle; aDateiListe: TStringList = nil);
    procedure PrepAbschlussDaten(aStatus: TPbVersandStatus; aCheckGenehmigt: Boolean = false);
    {{
    Es gibt in der DB die View �PbVersand_V�, in der die Daten mit einem Versand-Status gespeichert
    werden. Diese Routine hier laedt die Daten mit dem VS-Status �aVersandStatus� und gibt sie an die
    Client-Datasets weiter, die fuer die Ansicht im Versand-Formular verwendet werden.
    }
    procedure PruefeStatus(aVersandStatus: array of TPbVersandStatus);
    procedure SetzeVersandStatus(aDateien: TStringList; aVersandStatus: TPbVersandStatus);
    procedure LadeMitarbeiter(aDatasource: TDatasource);
    function LadeEmailAdressen(aKundeNr: Integer; aEmailAdressen: TStringList): Boolean;
    function IsPbInListe(aPbListe: TStringList): Boolean;
    class function StaticGetLocalOUT: string; static;
    procedure SetzeStatusAfterSent(aVersendeteDateien: TStringList);
    //1 Achtung! Nicht Thread-Safe!
    procedure CheckFormDatasets(aDateiListe: TStringList);
    function IsPbPDF(const aDatei: string): Boolean;
    class procedure StaticFuelleVersandListe(aConnection: TAdoConnection; aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aVersandListe: TPbVersandListe); static;
    function GetDuration: string;
    //1 Loescht  die Dateien aus dem Lokal-Out-Ordner, wenn sie nicht in der DB vorhanden sind.
    procedure CleanLokalOut;
    procedure ShowFehler(aOwner: TComponent);
    procedure onDestroyFehlerForm(aSender: TObject);
    procedure onOeffnePB_PDF_Click(aSender: TObject);
    procedure DoInfo(aInfoFn: TInfoFn);
    procedure PI_Loeschen(aPI: Int64; aMitarbeiterNr: Integer);
    function CheckBrukerOrdner: Boolean;
    {{
    Sucht in den Dateinamen im Bruker-Ordner "aBrukerOrdner" nach der PI.
    Wenn der Dateiname gefunden wurde, wird er in "aKomplettDateiname" zurückgegeben und das Resultat der Routine ist true.
    }
    function FindBrukerPDF(aPI: Int64; const aBrukerOrdner: string; out aKomplettDateiname: string): Boolean; overload;
    function FindBrukerPDF(const aBrukerOrdner: string; aDateiListe: TStringList; aWdhLevel: array of string): Boolean; overload;
    //1 Gibt den Dateinamen des Bruker-PDFs zurück.
    class function StaticFindBrukerPDF(aConnection: TAdoConnection; aPI: Int64; out aKomplettDateiname: string): Boolean; static;
    function CheckAI(aPruefsatz: PruefType; aKundeNr, aMitarbeiterNr: Integer): Boolean;
    class function StaticCheckAI(aConnection: TAdoConnection; aPruefsatz: PruefType; aKundeNr, aMitarbeiterNr: Integer): Boolean;
    class function StaticCheckBruker(aConnection: TAdoConnection; aPruefsatz: PruefType; aAnSatz: AnalyseType; aMitInfo: Boolean; aBrukerFehlerFn: TBrukerFehlerFn; aBrukerOkFn: TBrukerOkFn = nil): Boolean;
    function CheckBruker(aPruefsatz: PruefType; aAnSatz: AnalyseType; aMitInfo: Boolean; aBrukerFehlerFn: TBrukerFehlerFn; aBrukerOkFn: TBrukerOkFn = nil): Boolean; overload;
    procedure DeleteIfExists(const aDateiname: string; aPbVersandListe: TPbVersandListe);
    procedure CheckKomplettAuftragsKunden(aDataset: TDataset; aVersandCheckList: TVersandCheckList; aCheckKundeKomplettAuftragFn: TCheckKundeKomplettAuftragFn);
    procedure DeleteFileWithLock(const aDateiname: string);
    procedure MoveFileWithLock(const aQuellDateiname, aZielDateiName: string; aReplace: Boolean = true);
    procedure DeleteMitarbeiterDateien(aPI: Int64; aUlfd, aMitarbeiterNr: Integer; aCheckFileDeletes: TPbVersandDB.TCheckFileDeleteListe);
    {{
    Diese Routine löscht alle Versanddaten, die folgende Bedingungen erfüllen:
    Die PI ist gleich der aus dem Übergabeparameter.
    Ulfd ist gleich der aus dem Übergabeparameter.
    Der Datensatzstatus ist pbvsUnbestimmt oder pbvsNeu.
    Gegebenenfalls werden auch noch die dazugehörigen Dateien aus den Ordnern gelöscht.
    Falls die zu löschenden Versand-Datensätze von einem anderen Anwender angelegt worden sind,
    wird die entsprechende Info zu diesen in „aEmailBody“ geschrieben.
    }
    procedure DeletePI_Ulfd_Dateien(aPI: Int64; aUlfd, aAnalyseNr: Integer; aCheckFileDeletes: TPbVersandDB.TCheckFileDeleteListe; aNeuErstelltePB: TPBneuErstelltList);
    class procedure StaticDeleteMitarbeiterDateien(aConnection: TAdoConnection; aPI: Int64; aUlfd, aMitarbeiterNr: Integer; aCheckFileDeletes: TPbVersandDB.TCheckFileDeleteListe); static;
    procedure PruefeDateiGenehmigungen(aDateiDataset, aAnalyseDataset: TDataset; aShowFehlerForm: Boolean);
    procedure ErmittleNotizenPerPB;
    procedure SetGenehmigtAnalyseDataset(const aPbNr: string; aGenehmigt: Boolean);
    procedure SetGenehmigtAnalyseDatasetPrim(aGenehmigt: Integer);
    {{
    Property VersandDtl is read only and run time only.
    }
    property VersandDtl: TDataSet read GetVersandDtl;
    property VersandMst: TDataSet read GetVersandMst;
    //1 Versandliste der PB, die jeweils in einewr eigenen Mail versendet werden
    {{
    Property EinzelEmailVersandListe is read / write, at run time only.
    }
    property EinzelEmailVersandListe: TStringListEx read fEinzelEmailVersandListe write fEinzelEmailVersandListe;
    property VersandDatasetDB: TDataSet read fVersandDatasetDB;
    property ArbeitDataset: TDataSet read fArbeitDataset;
    //1 Liste mit den Zugriffs-Nr. der Kollegen deren versendete PB-PDF abgeschlossen werden sollen.
    property AbschlussMitarbeiterNr: TStringlist read fAbschlussMitarbeiterNr write fAbschlussMitarbeiterNr;
    property ArchivOrdner: string read fArchivOrdner write fArchivOrdner;
    property EmailTemplateDE: string read fEmailTemplateDE write fEmailTemplateDE;
    property EmailTemplateEN: string read fEmailTemplateEN write fEmailTemplateEN;
    property VersandListe: TPbVersandListe read GetVersandListe;
    property OutOrdner: string read GetOutOrdner write fOutOrdner;
    property LokalOut: string read GetLokalOut;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property DurchsuchenLaeuftEvent: THandle read fDurchsuchenLaeuftEvent;
    property MitInfo: Boolean read GetMitInfo write SetMitInfo;
    property GestartetWann: TDateTime read fGestartetWann;
    property KomplettTimeInfo: string read GetKomplettTimeInfo;
    property MailList: TList<TMailItem> read fMailList;
    property BrukerOrdner: string read fBrukerOrdner;
    property PbVersandFehler: IFehler read fPbVersandFehler;
    property SyncData: TSyncData read fSyncData;
    {{
    Field fProbeData.
    }
    property VersandData: TVersandData read fVersandData;
    property ProbeData: TProbeData read fProbeData;
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    class property StaticLockInfo: TCriticalSection read fStaticLockInfo write fStaticLockInfo;
    class property StaticLockFile: TCriticalSection read fStaticLockFile write fStaticLockFile;
    class property StaticLockDurchsuchen: TCriticalSection read fStaticLockDurchsuchen write fStaticLockDurchsuchen;
    class property StaticLockProgress: TCriticalSection read fStaticLockProgress write fStaticLockProgress;
  end;



implementation

uses uPDF, uPruefsatz, Calls, uShowPDF, System.IOUtils, Sonstig, Excel_TLB,
  JclStrings, Druck1, uKonfig, Vcl.Menus,uLadisProgressForm,
  JclFileUtils, System.DateUtils, uEmailDB, Funktion, uDatei, uKunde, uString,
  uEMail, uMitarbeiterOrdner, uConvertDatum, JvDataSource, uAnalyseDB, TypInfo,
  uBrukerPDF, uKundeEx, uZusatzInfoPDF, bemerkung, CsvReader, uExportCSV, uLkJSON,
  uHoneytrace, dMitarbeiter;

const
  cDummyKundeNr = -1;


{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TVersandCheck *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
//1 Es wird nur die Prüfberichts-Nummer gebraucht.
constructor TVersandCheck.Create(const aPbMitVersion: string);
begin
//  inherited Create(TProbenAnalyse.StaticGetPB(aPbMitVersion),
//                   TProbenAnalyse.StaticGetVersion(aPbMitVersion),
//                   0,  //PI
//                   '', //AnalyseNr
//                   '', //AnalyseName
//                   0,  //KundeNr
//                   '', //KundeName
//                   0, // ADataRowID,
//                   0 //Ulfd
//                   );

  inherited Create('', // aDatei,
                   aPbMitVersion,
                   0, // aPI
                   '', // aAnalyse,
                   '',// aAnalyseName
                   0, // aDataRowID
                   0, // aKundeNr
                   '',// aKundeName
                   false, // aEigeneMail
                   TPbVersandStatus.pbvsUnbestimmt,
                   false, // aOk
                   0, // aULfd
                   '', // aBemerkung,
                   '', // aBemerkungPbWesen
                    0, // aDbID
                   '', //  aFileTimeStamp
                   TFormularTyp.ftUnbestimmt,
                   false, // Genehmigt
                   0, // PaNr
                   '', // Portal-Notizen
                   0 // Termindatum
                   );

  fVersandCheckListe := TBasisList<TFehlerType>.Create();
end;

destructor TVersandCheck.Destroy;
begin
  FreeAndNil(fVersandCheckListe);
  inherited Destroy;
end;


{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** EPbVersandAbbruch ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor EPbVersandAbbruch.Create;
begin
  inherited Create('Vom Anwender abgebrochen!');
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
{{
Constructor Create overrides the inherited Create.
First inherited Create is called, then the internal data structure is initialized
}
constructor TPbVersandManager.Create(aConnection: TAdoConnection; const aOutOrdner: string);
begin
  inherited Create;
  fDurchsuchenLaeuftEvent := CreateEvent(nil, true, true, '');
  fConnection := aConnection;
  fProbe := TProbe.Create();
  fVersandData := TVersandData.Create(nil);
  fSyncData := TSyncData.Create(nil);
  fProgressbarData := TProgressbarHelper.Create(Integer(Self),DurchsuchenAbbrechen);
  fSammelListe := TStringListEx.Create();
  fKundenListe := TStringListEx.Create();
  fKundenListe.Sorted := true;
  fKundenListe.Duplicates := TDuplicates.dupIgnore;
  fPbVersandDB := TPbVersandDB.Create(aConnection);
  fPDF:= TPDF_Data.Create(nil);
  fVersandDatasetDB := fPbVersandDB.SelectQuery;
  fEinzelEmailVersandListe := TStringListEx.Create();
  fAbschlussMitarbeiterNr := TStringList.Create();
  fArbeitDataset := fVersandData.mtAbschluss;
  fMitInfo := false;
  fBackupVersandList := TPbVersandListe.Create();
  fVersandZeitPunkte := TStringList.Create();
  fVersendeteDateien := TStringList.Create;
  fOutOrdner := aOutOrdner;
  fInfoTimer := TJvThreadTimer.Create(nil);
  fInfoTimer.Interval := 500;
  fInfoTimer.OnTimer := onInfoTimer;
  fMailList := TList<TMailItem>.Create();
  fPbVersandFehler := TPbVersandFehler.Create();
  fPB_NichtmehrPruefenListe := TStringList.Create();
  fPB_NichtmehrPruefenListe.Sorted := true;
  fPB_NichtmehrPruefenListe.Duplicates := TDuplicates.dupIgnore;
  fRedFlag := TMemoryStream.Create();
  fRedFlag.LoadFromFile(NormDirVz + 'icons\flag_red.png');
  fGreenFlag := TMemoryStream.Create();
  fGreenFlag.LoadFromFile(NormDirVz + 'icons\flag_green.png');
  fArchivEmailAdressen := TStringList.Create();
  fArchivEmailAdressen.Sorted := true;
  fArchivEmailAdressen.Duplicates := TDuplicates.dupIgnore;
  fProbeData := TProbeData.Create(nil);
  fPerformanceInfoData := TPerformanceInfoData.Create(AConnection);
  fProbeManager := TProbeManager.Create();
end;

{{
Destructor Destroy overrides the inherited Destroy.
First all owned fields are free'd, finally inherited Destroy is called.
}
destructor TPbVersandManager.Destroy;
begin
  FreeAndNil(fPDF);
  FreeAndNil(fProbeManager);
  FreeAndNil(fPerformanceInfoData);
  FreeAndNil(fProbeData);
  FreeAndNil(fSyncData);
  FreeAndNil(fArchivEmailAdressen);
  FreeAndNil(fGreenFlag);
  FreeAndNil(fRedFlag);
  FreeAndNil(fPB_NichtmehrPruefenListe);
  // fPbVersandFehler ist interface
  fPbVersandFehler := nil;
  FreeAndNil(fMailList);
  FreeAndNil(fInfoTimer);
  FreeAndNil(fVersendeteDateien);
  FreeAndNil(fVersandZeitPunkte);
  FreeAndNil(fBackupVersandList);
  FreeAndNil(fAbschlussMitarbeiterNr);
  FreeAndNil(fPbVersandDB);
  FreeAndNil(fKundenListe);
  FreeAndNil(fSammelListe);
  FreeAndNil(fEinzelEmailVersandListe);
  FreeAndNil(fProgressbarData);
  FreeAndNil(fVersandData);
  FreeAndNil(fProbe);
  inherited Destroy;
end;

procedure TPbVersandManager.Abschliessen(aMsgWin: THandle; aDateiListe: TStringList = nil);
var
  mDummy: TDru;
  mArchivList: TStringList;
  mPbUndKunde: TStringList;
  mPbDateiListe: TStringList;
  mPbListe: TStringListEx;
  mPbSuchListe: TPbVersandListe;
  mPB, mArchivOrdner, mKundeNrStr,
  mNurDateiName, mOutOrdner,
  mPruefKey : string;
  mKundeNr,I, mIndex: Integer;
  j: Integer;
  k: Integer;
  mProbe: TProbe;
  mPruefSatz: PruefType;
  mFehlerText : TStringlist;
  // mFehlerGefunden wird am Ende der Routine abggefragt.
  // Bei "true" wird das Fehler-Fromular geöffnet
  mFehlerListe: TStringlist;
  mPruefsatzGefunden: Boolean;
  mProbeDummy: TProbe;
begin
  mProbeDummy:= TProbe.Create;
  mPbUndKunde:= TStringList.Create;
  mFehlerListe:= TStringlist.Create;
  mFehlerText := TStringlist.Create;
  try
    VersandDatasetDB.Filtered := false;

    if VersandDatasetDB.IsEmpty
    then begin
      mFehlerText.Add('Keine Versand-Daten gefunden!');
      mFehlerText.Add('Liegt hier ein Fehler vor?');
      LadisMessage(mFehlerText.Text);
      exit;
    end;

    mDummy := nil;
    TMitarbeiterOrdnerData.StaticSucheOrdner(Zugriff.Nummer,TOrdnerTyp.otPruefbericht, mOutOrdner);
    mOutOrdner := ExpandUNCFileName(IncludeTrailingPathDelimiter(mOutOrdner));
    PruefeArchivOrdner(mArchivOrdner);
    VersandDatasetDB.DisableControls;
    mPbListe := TStringListEx.Create;
    mArchivList := TStringList.Create;
    mPbSuchListe := TPbVersandListe.Create;
    mProbe := TProbe.Create;
    try
      mArchivList.Sorted := true;
      mArchivList.Duplicates := TDuplicates.dupIgnore;
      mPbListe.Sorted := true;
      mPbListe.Duplicates := TDuplicates.dupIgnore;
      // Versand-Datenliste nach PB sortieren
      fVersandData.PbVersandListe.SortPB_MitVersion;//(TProbenAnalysenListe.TSortPB.Create);

      if(aDateiListe <> nil)
      then begin
       VersandDatasetDB.Filtered := false;
       VersandDatasetDB.Filter := '';
       for I := 0 to aDateiListe.Count - 1 do
       begin
         if i > 0
         then VersandDatasetDB.Filter := VersandDatasetDB.Filter + ' or ';

         VersandDatasetDB.Filter := VersandDatasetDB.Filter + Format('(NurDatei = %s)',[QuotedStr(TPath.GetFileName(aDateiListe[i]))]);
       end;//for
       VersandDatasetDB.Filtered := true;
     end;//if

      VersandDatasetDB.First;
      // Die PB-Nummern koennen in "VersandDatasetDB" mehrfach vorkommen.
      // Jede PB-Nummer nur EINMAL in mPbListe aufnehmen.
      while not VersandDatasetDB.Eof
      do begin
        try
          mPB := VersandDatasetDB.FieldByName('PB').AsString;
          mKundeNrStr := VersandDatasetDB.FieldByName('KundeNr').AsString;
          // Soll geprüft werden?
          if(fPB_NichtmehrPruefenListe.IndexOf(mPB) < 0)
          // Kann die Probe in Ladis gefunden werden?
          and not CheckEinenVersand(VersandDatasetDB.FieldByName('PI').AsLargeInt,
                                    IntToStr(TProbenAnalyse.StaticGetPB(mPB)), //ohne Version
                                    mPB, //mit Version
                                    VersandDatasetDB.FieldByName('AnalyseNr').AsInteger,
                                    VersandDatasetDB.FieldByName('AnalyseName').AsString,
                                    VersandDatasetDB.FieldByName('KundeNr').AsInteger,
                                    VersandDatasetDB.FieldByName('KundeName').AsString,
                                    VersandDatasetDB.FieldByName('NurDatei').AsString,
                                    VersandDatasetDB.FieldByName('ID').AsInteger,
                                    VersandDatasetDB.FieldByName('Ulfd').AsInteger,
                                    false, // Nur Dummy. Bruker ist nicht relevant
                                    mProbeDummy,
                                    // Nur Dummy
                                    TVersandCheck.Create(mPB)
                                    )
          then begin
            // Die Probe kann nicht in Ladis gefunden werden
            mFehlerListe.Add(mPB);
            continue;
          end;//if

          if not mProbe.LoadProbePerPB(IntToStr(TProbenAnalyse.StaticGetPB(mPB)),false)
          then continue;

          mIndex := mPbListe.IndexOf(mPB+';'+mKundeNrStr);

          // Liste fuer die Dateinamen erzeugen.
          // Jeden Dateinamen nur einmal aufnehmen.
          if (mIndex = -1)
          then begin
            mPbDateiListe := TStringList.Create;
            mPbDateiListe.Sorted := true;
            mPbDateiListe.Duplicates := TDuplicates.dupIgnore;
            // An den Listen-Eintrag ein TStringlist-Objekt mit den Dateinamen haengen. (PDF- XML- und Excel-Dateien)
            mIndex := mPbListe.AddObject(mPB+';'+mKundeNrStr, mPbDateiListe);
          end;

          mPbDateiListe := TStringList(mPbListe.Objects[mIndex]);
          mPbDateiListe.Add(VersandDatasetDB.FieldByName('KomplettDatei').AsString);
        finally
          VersandDatasetDB.Next;
        end;
      end; // while
      if (mPbListe.Count <= 0)
      then begin
        if(mFehlerListe.Count = 0)
        then  LadisMessage('Keine Daten für den Abschluss gefunden!')
        else LadisMessage(['Keine Daten für den Abschluss aber Fehler gefunden!']);
        exit;
      end;

      // Versand-Datenliste nach Datei sortieren
      fVersandData.PbVersandListe.SortDatei;
      // Die PB anhand der gesammelten PB-Nummern abschliessen.

      DoInfo( procedure
              begin
                fProgressbarData.Info := 'Proben-Analysen abschliessen';
                fProgressbarData.UntenText := '';
                fProgressbarData.Max := mPbListe.Count;
                SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
              end);

      mPbUndKunde.Delimiter := ';';
      for I := 0 to mPbListe.Count - 1 do
      begin
        try
          mPbUndKunde.DelimitedText := mPbListe[I];// ;
          // PB-Nummner ohne Versions-Kennung
          mPB := IntToStr(TProbenAnalyse.StaticGetPB(mPbUndKunde[0]));

          if not mProbe.LoadProbePerPB(IntToStr(TProbenAnalyse.StaticGetPB(mPB)),false)
          then continue;

          TProbenAnalyse.StaticGetPB(mPbListe[I]);
          try
            mPruefKey := GetPruefKey(TProbe.StaticExtractPiDat(mProbe.GetPI),
                                     TProbe.StaticExtractPiLfd(mProbe.GetPI),
                                     mProbe.FindPruefAuftragPerPbNr(mPB));

            mPruefsatzGefunden := TPruefSatz.StaticLoadPruefsatz(mPruefKey, mPruefSatz);
          except
            on E : EUngueltigesDatum do
              mPruefsatzGefunden := false;

            on E : SysUtils.Exception do
              raise;
          end;

          // In Ladis abschliessen
          if mPruefsatzGefunden
          then begin
            Calls.PbAbschliessen(cxPB + mPB,
                                 mDummy, // Drucker
                                 aMsgWin
                                 );
            mPruefsatzGefunden := TPruefSatz.StaticLoadPruefsatz(mPruefKey, mPruefSatz);
          end
          else begin
            mFehlerText.Clear;
            mFehlerText.Add('Kein Abschluss möglich!');
            mFehlerText.Add(Format('Prüfsatz für PB "%s" in PI "%s" nicht gefunden!', [mPB,mProbe.GetPI]));
            raise EPbVersandManager.Create(mFehlerText.Text);
          end; //if

          if not TryStrToInt(mPbUndKunde[1],mKundeNr)
          then begin
            LadisMessage([Format('PI%s - Ulfd %d',[mPruefKey,mPruefSatz.ULfd])
                          ,'Der Prüfsatz ist in Ladis abgeschlossen.'
                          ,'Allerdings kann er nicht aus den Versand-Daten entfernt'
                          ,'werden, weil keine Kunden-Nummer gefunden werden konnte!']);
            exit;
          end;//if

          if (mPruefSatz.Status = 2)
          then begin
            // In DB abschliessen
            TPbVersandDB.StaticUpdateVersand(fConnection,
                                             mPbUndKunde[0],// PB-Nummer mit evtl. Versions-Kennung
                                             TPbVersandStatus.pbvsAbgeschlossen,
                                             mKundeNr);

            mPbDateiListe := TStringList(mPbListe.Objects[I]);
            for j := 0 to mPbDateiListe.Count - 1 do
            begin
              if fVersandData.mtVersandMst.Locate('Datei',mPbDateiListe[j], [])
              then begin
                // Abgeschlossene nicht mehr in Versand-Formular zeigen
                fVersandData.mtVersandMst.Delete;
                // Abgeschlossene auch aus Versandliste entfernen.
                mPbSuchListe.Clear;
                if fVersandData.PbVersandListe.FindDatei(
                    TPath.GetFileName(mPbDateiListe[j]),
                    mPbSuchListe,
                    true// fVersandData.PbVersandListe ist weiter oben nach Datei sortiert
                ) then
                begin
                  for k := 0 to mPbSuchListe.Count - 1
                  do fVersandData.PbVersandListe.Remove(TPbVersand(mPbSuchListe[k]));
                end; // if
              end; // if

              mNurDateiName := TPath.GetFileName(mPbDateiListe[j]);

              StaticLockFile.Acquire;
              try
                if(FileExists(OutOrdner + mNurDateiName))
                // Falls die Datei im Out-Ordner existiert, wird sie in das Archiv verschoben.
                then FileMove( OutOrdner + mNurDateiName,
                               TDatei.StaticUniqueFileName(mArchivOrdner,TPath.GetFileNameWithoutExtension(mPbDateiListe[j]),
                                                           TPath.GetExtension(mPbDateiListe[j]),
                                                           TUniqueFileTyp.uqfNumber),
                                                           false (* Nicht ueberschreiben *) )

                else
                // Die Datei existiert nicht im Auto Ordner.
                // Daher die Datei aus ihrem Original-Ordner in das Archiv verschieben.
                  FileMove( mPbDateiListe[j],
                            TDatei.StaticUniqueFileName(mArchivOrdner,TPath.GetFileNameWithoutExtension(mPbDateiListe[j]),
                                                        TPath.GetExtension(mPbDateiListe[j]),
                                                        TUniqueFileTyp.uqfNumber),
                                                        false (* Nicht ueberschreiben *) );
              finally
                StaticLockFile.Release;
              end;
              // Egal woher die Datei ursprünglich gekommen ist, jetzt ist sie im Archivordner.
              // Die Datei im LocalOut-Ordner löschen.
              DeleteFileWithLock(LokalOut + mNurDateiName);
              // Die Datei im Ursprungs-Ordner löschen.
              DeleteFileWithLock(mPbDateiListe[j]);
            end; // for
          end; // if

          DoInfo( procedure
                  begin
                    fProgressbarData.UntenText := Format('PB%s abgeschlossen',[mPB]);
                    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
                  end);
        except
          on E: EPbVersandManager do
            LadisMessage(E.Message);
        end;
      end; // for
      // Sync Out-Ordner
      SendMessage(Application.MainFormHandle, cOnSyncOutOrdner, 0, 0);
    finally
      mProbe.Free;
      mPbSuchListe.Free;
      mArchivList.Free;
      mPbListe.Free;
      VersandDatasetDB.Filtered := false;
      VersandDatasetDB.EnableControls;
      DoInfo( procedure
              begin
                fProgressbarData.Info := '';
                fProgressbarData.UntenText := '';
                SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
              end);
    end;
    // PruefeStatus(TPbVersandStatus.pbvsAbgeschlossen);
    if(aDateiListe = nil)
    then PruefeStatus([TPbVersandStatus.pbvsVersendet])
    else PruefeStatus([TPbVersandStatus.pbvsVersendet,TPbVersandStatus.pbvsNeu])
  finally
    if (mFehlerListe.count > 0)
    then PostMessage(MsgWin, cOnShowPbVersandFehler, 0, 0);

    mProbeDummy.Free;
    mFehlerListe.Free;
    mFehlerText.Free;
    mPbUndKunde.Free;
  end;
end;

function TPbVersandManager.AI_DatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
begin
  result := not IsDateiInListe(aDatei) and IsPbInListe(aPbListe);
end;

function TPbVersandManager.BrukerDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
begin
  result := not IsDateiInListe(aDatei) and IsPbInListe(aPbListe);
end;

function TPbVersandManager.CheckAI(aPruefsatz: PruefType; aKundeNr, aMitarbeiterNr: Integer): Boolean;
var
  mPI: int64;
  mPbMitVersion: string;
  mID: integer;
begin
  result := true;
  mID := 0;
  TryStrToInt64(TPruefSatz.StaticGetPI(aPruefSatz),mPI);

  fPbVersandDB.LadeVersandDaten([pbvsNeuOhneDatei],
                                [], // alle MitarbeiterNr
                                mPI,
                                aPruefSatz.Ulfd,
                                aPruefSatz.Analyseart,
                                aKundeNr,
                                TFormularTyp.ftZusatzInfo);

  mPbMitVersion := TPruefSatz.StaticGetPB(aPruefSatz);

  fPbVersandDB.SelectQuery.First;
  while not fPbVersandDB.SelectQuery.Eof
  do begin
    if(fPbVersandDB.SelectQuery.FieldByName('MitarbeiterNr').AsInteger <> aMitarbeiterNr)
    then fPbVersandDB.DeleteDbEntry(fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger)
    else mID := fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger;

    fPbVersandDB.SelectQuery.Next;
  end;//while

  fPbVersandDB.IU_Versand(
      mPbMitVersion,
      mPI,
      aKundeNr,
      pbvsNeuOhneDatei,
      aPruefSatz.Analyseart,
      aMitarbeiterNr,
      '', // aDatei,
      '', //aFileTimeStamp: string;
      aPruefSatz.Ulfd,
      TFormularTyp.ftZusatzInfo,
      mID
      );
end;

function TPbVersandManager.CheckBruker(aPruefsatz: PruefType; aAnSatz: AnalyseType; aMitInfo: Boolean; aBrukerFehlerFn: TBrukerFehlerFn; aBrukerOkFn: TBrukerOkFn = nil): Boolean;
var
  mEmailPara: TStringlist;
  mMailBody: TStringlist;
  mInfo: TStringlist;
  mFrage: TStringlist;
  mEmail : TEmail;
  I: Integer;
  mPI: Int64;
  mBrukerDateiname : string;
begin
  result := true;
  if TAnalyseDB.StaticIsBruker(aAnsatz.Nummer)
  then begin
    TryStrToInt64(GetPIKey(aPruefSatz.PiDat,aPruefSatz.PiLfd),mPI);
    if TPbVersandManager.StaticFindBrukerPDF(fConnection,
                                             mPI,
                                             mBrukerDateiname)
    then begin
      if Assigned(aBrukerOkFn)
      then aBrukerOkFn;
    end
    else result := false;
  end;

  if not result
  and aMitInfo
  then begin
    mInfo := TStringlist.Create;
    try
      try
        CheckBrukerOrdner();
        mInfo.Add('Es wurde keine relevante Bruker-Datei');
        mInfo.Add(Format('im Verzeichnis "%s" gefunden!',[fBrukerOrdner]));
      except
        on E : EBrukerOrdner
        do begin
          mInfo.Add('Fehler --- Bruker-Datei!');
          mInfo.Add('');
          mInfo.Add(E.Message);
        end;
      end;

      mInfo.Add('');
      mInfo.Add(Format('PI: %s',[GetPIKey(aPruefSatz.PiDat,aPruefSatz.PiLfd)]));
      mInfo.Add(Format('Analyse-Nr: %d',[aAnsatz.Nummer]));
      mInfo.Add(Format('Analyse-Name: %s',[Strip(aAnsatz.Oberbegriff)]));

      aBrukerFehlerFn(mInfo);
// TODO:
//    mMailBody.AddStrings(mInfo);
//    mEmailPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.Bruker];
//    if (mEmail.LadeEmailAdressen(mEmailPara) > 0)
//    then begin
//      mInfo.Add('');
//      mInfo.Add('Folgende Email-Adressen zur Benachrichtigung gefunden');
//      mInfo.Add('');
//      mMailBody.Add('');
//      mMailBody.Add(Format('Sachbearbeiter: %s',[Calls.ZugriffKomplettName]));
//
//      mEmailPara.Values['From'] := 'Ladis-No-Reply@intertek.com';
//      mEmailPara.Values['Subject'] := 'Keine Bruker-Datei gefunden';
//      mEmailPara.Values['Body'] := mMailBody.Text;
//      mEmail.qrEmail.First;
//      i := 1;
//      while not mEmail.qrEmail.Eof
//      do begin
//        TEmail.StaticAddAdressToPara(mEmailPara,mEmail.qrEMail.FieldByName('Email').AsString, i);
//        mInfo.Add(Trim(mEmail.qrEMail.FieldByName('Email').AsString));
//        Inc(i);
//        mEmail.qrEmail.Next;
//      end;//while
//
//      mInfo.Add('');
//      mInfo.Add('Senden?');
//      if LadisJaNein(mInfo.Text)
//      then mEmail.SendeEmailSMTP(mEmailPara);
      //end
      //else LadisMessage(mInfo.Text);
    finally
      mInfo.Free;
    end;// try
  end; //if
end;

procedure TPbVersandManager.CheckBruker(aPbVersandListe: TPbVersandListe; aDateiListe: TStringList);
var
  I: Integer;
  mKomplettDateiname: string;
  mPrtPbVersand : TPbVersand;
begin
  for I := 0 to aPbVersandListe.Count-1
  do begin
    mPrtPbVersand := aPbVersandListe[i] as TPbVersand;
    if (mPrtPbVersand.Status in [TPbVersandStatus.pbvsNeu,TPbVersandStatus.pbvsNeuOhneDatei])
    and TAnalyseDB.StaticIsBruker(mPrtPbVersand.AnalyseAsInt)
    then begin
      if FindBrukerPDF(mPrtPbVersand.PI, fBrukerOrdner, mKomplettDateiname)
      then begin
         mPrtPbVersand.BrukerFehlt := false;
         aDateiListe.Add(mKomplettDateiname);
      end
      else mPrtPbVersand.BrukerFehlt := true;
    end;
  end;
end;

function TPbVersandManager.CheckBrukerOrdner: Boolean;
var
  s : string;
begin
  result := false;
  s := TKonfig.StaticHoleBrukerOrdner();

  if(s= '')
  then raise EBrukerOrdner.Create('Bruker-Ordner ist nicht gesetzt');

  if not DirectoryExists(s)
  then raise EBrukerOrdner.Create('Bruker-Ordner nicht gefunden');

  fBrukerOrdner := s;
  result := true;
end;

{{
Laedt alle noch nicht versendeten oder abgeschlossenen Daten des Mitarbeiters aus der DB.
Es wird geprueft, ob fuer Datei-Eintraege der Datensaetze entsprechende Dateien vorhanden sind.
Falls nicht, wird der Datenbankeintrag geloescht.
Au�erdem wird bei Dateien, die kein PB-PDF sind, geprueft,
ob solch ein PB-PDF fuer den PB vorhanden ist.
Wenn nicht, werden alle Eintraege dieser PB-Nr. ebenfalls geloescht.
}
procedure TPbVersandManager.CheckDateien(aMitarbeiterNr: Integer);
var
  mGoBackID: Integer;
  mFoundPB_PDF : Boolean;
  mPB : string;
begin
  // Nur Dateien laden, die neu oder noch nicht versendet sind und der Mitarbeiter-Nr. entsprechen.
  if LadeVersandDaten([pbvsNeu, pbvsFertigFuerVersand ],TADOLockType.ltOptimistic, [aMitarbeiterNr])
  then begin
    fPbVersandDB.SelectQuery.First;
    while not fPbVersandDB.SelectQuery.Eof do
    begin
      try
        mPB := fPbVersandDB.SelectQuery.FieldByName('PB').AsString;
        if (fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString <> '')
        then begin
          // Existiert die Datei im Pfad?
          if not FileExists(fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString)
          // Die Datei existiert nicht im Pfad
          then fPbVersandDB.DeleteDbEntry(fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger)
          // Die Datei existiert im Pfad
          // Ist es ein PB-PDF?
          else if not IsPbPDF(fPbVersandDB.SelectQuery.FieldByName('NurDatei').AsString)
          then begin
            // Es ist kein PB-PDF
            mFoundPB_PDF := false;
            // Datensatz merken
            mGoBackID := fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger;
            try
              // Pruefen, ob in den Datennsaetzen mit der gleichen PB-Nr. das PB-PDF vorhanden ist.
              // Wenn nicht, wird der urspruengliche DB-Eintrag geloescht.
              // Die Situation, dass das PB-PDF nicht vorhanden ist, kann eintreten,
              // wenn der Anwender das PB-PDF aus seinem OUT-Ordner geloescht hat.
              // Z.B, weil es irrtuemlich erstellt wurde.
              fPbVersandDB.SelectQuery.Filtered := false;
              // Datenmenge nach PB filtern.
              fPbVersandDB.SelectQuery.Filter := 'PB = ' + QuotedStr(mPB);
              fPbVersandDB.SelectQuery.Filtered := true;
              fPbVersandDB.SelectQuery.First;
              while not fPbVersandDB.SelectQuery.Eof
              do begin
                // Ist die aktuelle DB-ID ungleich der Urspruenglichen?
                if (fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger <> mGoBackID)
                // Ist der aktuelle Datensatz das PB-PDF?
                and IsPbPDF(fPbVersandDB.SelectQuery.FieldByName('NurDatei').AsString)
                then begin
                  // Der aktuelle Datensatz ist das PB-PDF.
                  // Alles ok. Schleife verlassen.
                  mFoundPB_PDF := true;
                  break;
                end;//if
                fPbVersandDB.SelectQuery.Next;
              end;//while
            finally
              fPbVersandDB.SelectQuery.Filtered := false;
              fPbVersandDB.SelectQuery.Locate('ID',mGoBackID,[]);
            end;

            // Wurde das PB-PDF gefunden?
            if not mFoundPB_PDF
            // PB-PDF wurde nicht gefunden.
            // Daher den Datensatz loeschen.
            then fPbVersandDB.DeleteDbEntry(fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger);
          end;//if
        end;
      finally
        fPbVersandDB.SelectQuery.Next;
      end;
    end; // while
  end; // if
end;

procedure TPbVersandManager.CheckDbEintraege;
var
  I,j, mKundeNr : Integer;
  mPtrPbVersand: TPbVersand;
  mPtrBackupPbVersand,
  mPtrBackupDateiVersand: TPbVersand;
  mDateTimeInfoRec: TDateTimeInfoRec;
  // Diese Liste enthaelt die PB-Nr., bei denen sich der Kunde geaendert hat.
  mGeaenderteKundenListe,
  mPbVersandListe,
  mDateiVersandListe : TPbVersandListe;
  s, mExt : string;
begin
  mPbVersandListe := TPbVersandListe.Create;
  mDateiVersandListe := TPbVersandListe.Create;
  try
//    for I := 0 to fVersandData.PbVersandListe.Count - 1
//    do begin
//      // Hilfszeiger setzen
//      mPtrPbVersand := TPbVersand(fVersandData.PbVersandListe[I]);
//      if fPbVersandDB.LadeVersandDaten(mPtrPbVersand.PbMitVersion, mPtrPbVersand.KundeNr, [pbvsNeu, pbvsNeuOhneDatei, pbvsFertigFuerVersand],[Zugriff.Nummer])
//      and not fPbVersandDB.SelectQuery.IsEmpty
//      then begin
//        if (Trim(mPtrPbVersand.Analyse) = '')
//        then mPtrPbVersand.Analyse := fPbVersandDB.SelectQuery.FieldByName('AnalyseNr').AsString;
//
//        fPbVersandDB.SelectQuery.First;
//        while not fPbVersandDB.SelectQuery.Eof
//        do begin
//          if(fPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger <> mPtrPbVersand.KundeNr)
//          // and (fPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger > 0)
//          and (mPtrPbVersand.KundeNr > 0)
//          then begin
//            fPbVersandDB.DeleteDbEntry(fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger);
//
//            mExt := (TPath.GetExtension(fPbVersandDB.SelectQuery.FieldByName('NurDatei').AsString));
//            if SameText(mExt,'.' + cExelExtension)
//            or SameText(mExt,'.XML')
//            // or IsWirkstoffliste(fPbVersandDB.SelectQuery.FieldByName('NurDatei').AsString)
//            then begin
//              FileDelete(fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString);
//            end;
//          end;
//          fPbVersandDB.SelectQuery.Next;
//        end;//while
//      end;
//    end;//for

    for I := 0 to fVersandData.PbVersandListe.Count - 1
    do begin
      // Hilfszeiger setzen
      mPtrPbVersand := TPbVersand(fVersandData.PbVersandListe[I]);
      if fPbVersandDB.LadeVersandDaten(mPtrPbVersand.PbMitVersion,
                                       mPtrPbVersand.KundeNr,
                                       [pbvsNeu, pbvsNeuOhneDatei, pbvsFertigFuerVersand],
                                       [Zugriff.Nummer],
                                       mPtrPbVersand.FormularTyp
                                       )
      then begin
        // Ist das Abfrage-Query leer?
        if fPbVersandDB.SelectQuery.IsEmpty
        // Das Abfrage-Query ist leer.
        then fPbVersandDB.IU_Versand( mPtrPbVersand.PbMitVersion,
                                      mPtrPbVersand.PI,
                                      mPtrPbVersand.KundeNr,
                                      TPbVersandStatus.pbvsNeu,
                                      mPtrPbVersand.AnalyseAsInt,
                                      Zugriff.Nummer,
                                      mPtrPbVersand.Datei,
                                      mPtrPbVersand.UnformatedFileTimeStamp,
                                      mPtrPbVersand.ULfd,
                                      mPtrPbVersand.FormularTyp
                                      );
      end;//if
    end;//for
  finally
    mDateiVersandListe.Free;
    mPbVersandListe.Free;
  end;

  mGeaenderteKundenListe:= TPbVersandListe.Create;
  try
    for I := 0 to fVersandData.PbVersandListe.Count - 1
    do begin
      mPtrPbVersand := TPbVersand(fVersandData.PbVersandListe[I]);
      // Laden der Datensaetze mit der PB-Nr, dem Versand-Status "pbvsNeu", "pbvsNeuOhneDatei" oder "pbvsFertigFuerVersand" und dem Formular-Typ
      if fPbVersandDB.LadeVersandDaten(mPtrPbVersand.PbMitVersion,
                                       mPtrPbVersand.KundeNr,
                                       [pbvsNeu, pbvsNeuOhneDatei,
                                       pbvsFertigFuerVersand],
                                       [Zugriff.Nummer],
                                       mPtrPbVersand.FormularTyp)
      // Gibt es Datensaetze mit der PB-Nr, dem Versand-Status "pbvsNeu", "pbvsNeuOhneDatei" oder "pbvsFertigFuerVersand" und dem Formular-Typ?
      and not VersandDatasetDB.IsEmpty
      then begin
        // Es gibt Datensaetze mit der PB-Nr, dem Versand-Status "pbvsNeu", "pbvsNeuOhneDatei" oder "pbvsFertigFuerVersand" und dem Formular-Typ
        VersandDatasetDB.First;
        // PB-Nr ist bei allen gleich.
        // Daher jetzt pruefen, ob es in der Datenmenge einen Datensatz mit leerem Dateinamen gibt
        // Gibt es einen Datensatz mit leerem Dateinamen?
        if VersandDatasetDB.Locate('NurDatei', '', [])
        // Jetzt pruefen, ob es in der Datenmenge einen Datensatz mit dem Dateinamen aus dem Listen-Eintrag gibt.
        or VersandDatasetDB.Locate('NurDatei', mPtrPbVersand.NurDateiname, [])
        then begin
          fPbVersandDB.IU_Versand(
            VersandDatasetDB.FieldByName('PB').AsString,
            VersandDatasetDB.FieldByName('PI').AsLargeInt,
            mPtrPbVersand.KundeNr,
            mPtrPbVersand.Status,
            VersandDatasetDB.FieldByName('AnalyseNr').AsInteger,
            Zugriff.Nummer,
            mPtrPbVersand.Datei,
            mPtrPbVersand.UnformatedFileTimeStamp,
            fPbVersandDB.SelectQuery.FieldByName('Ulfd').AsInteger,
            TFormularTyp(VersandDatasetDB.FieldByName('FormularTyp').AsInteger),
            VersandDatasetDB.FieldByName('ID').AsInteger
            );
        end
        else begin
          // Es wurde keine Datei gefunden.
          // Deshalb wird weiter unten ein neuer Datensatz angelegt.
          // Es gibt keinen Datensatz mit dem Dateinamen (und der PB-Nr. mit Status "pbvsNeu" oder "pbvsFertigFuerVersand").
          fPbVersandDB.IU_Versand(
            VersandDatasetDB.FieldByName('PB').AsString,
            VersandDatasetDB.FieldByName('PI').AsLargeInt,
            mPtrPbVersand.KundeNr,
            mPtrPbVersand.Status,
            VersandDatasetDB.FieldByName('AnalyseNr').AsInteger,
            Zugriff.Nummer,
            mPtrPbVersand.Datei,
            mPtrPbVersand.UnformatedFileTimeStamp,
            0, // Ulfd -> Bei 0 wird das Feld in der DB-Tabelle nicht geaendert!
            mPtrPbVersand.FormularTyp
            // Die Datensatz-ID wird hier nicht uebergeben, wodurch ein neuer DB-Eintrag erzeugt wird.
            );
        end; // if
      end; // if
    end; // for
  finally
    mGeaenderteKundenListe.Free;
  end;
end;

{{
Prueft, ob die Datei in �aDateiname� ein Pruefbericht ist.
Dann wird versucht die Probe mit der PB-Nummer, die in �aPB� ist, zu laden.
Wenn das nicht gelingt, ist die PB-Nr. in �aPB� ungueltig.
Diese Kontrolle ist notwendig, weil die PB-Nummern in Ladis manchmal verloren gehen.
(Z.B �0000000000�)
}
function TPbVersandManager.CheckEinenVersand(aPI: int64; const aPB, aPbMitVersion: string; aAnalyseNr: Integer; const aAnalyseBez: string; aKundeNr: Integer; const aKundeName, aDateinamePB: string; aDB_ID, aUlfd: Integer; aBrukerFehlt: Boolean; const aProbe: TProbe; aVersandCheck: TVersandCheck; const aZusatzInfo: string = ''): Boolean;
var
  mFehlerInfo : TStringlist;
  mPbNrControlListe: TStringlist;
  mFehlerID: Integer;
begin
  result := false;
  // Wurde schon vergeblich versucht die Probe per PB-Nr. zuladen?
  if (aVersandCheck.VersandCheckListe.IndexOf(fhlPIperPBladen) > -1 )
  then exit;
  result := true;

  mPbNrControlListe:= TStringlist.Create;
  mFehlerInfo := TStringlist.Create;
  try
    // Kann der Pruefbericht mit der PB-Nummer in "aPB" geladen werden?
    if not aProbe.LoadProbePerPB(aPB)
    then begin
      // Der Pruefbericht kann nicht mit der PB-Nummer in "aPB" geladen werden.
      aVersandCheck.VersandCheckListe.Add(fhlPIperPBladen);
      result := false;
      mFehlerInfo.Clear;
      mFehlerInfo.Add(Format('Konnte die Probe "PI%s" mit der PB-Nr. "%s" nicht finden!',[IntToStr(aPI),aPB]));
      mFehlerInfo.Add('Mögliche Ursache');
      mFehlerInfo.Add(Format('-> Die PB-Nr. "%s" ist ungültig!',[aPB]));
      mFehlerInfo.Add(Format('-> Die Probe "PI%s" ist nicht mehr vorhanden!',[IntToStr(aPI)]));
      mFehlerInfo.Add('---');
      mFehlerInfo.Add('Prüfen Sie bitte folgendes:');
      mFehlerInfo.Add('-> Probe in Ladis vorhanden?');
      mFehlerInfo.Add('-> Kann die Probe mit der PB-Nr. in Ladis geladen werden?');
      mFehlerInfo.Add('-> PB-PDF in Ordnung?');

      if(Trim(aZusatzInfo) <> '')
      then mFehlerInfo.Add(aZusatzInfo);

      if fPbVersandFehler.FehlerMemData.mtFehler.Locate('PB',aPbMitVersion,[])
      then mFehlerID := fPbVersandFehler.FehlerMemData.mtFehler.FieldByName('ID').AsInteger
      else mFehlerID := 0;

      fPbVersandFehler.AddFehler(aPI,
                                 aPbMitVersion,
                                 aAnalyseNr,
                                 aAnalyseBez,
                                 aKundeNr,
                                 aKundeName,
                                 mFehlerInfo.Text,
                                 aDateinamePB,
                                 false,
                                 aDB_ID,
                                 aULfd,
                                 mFehlerID,
                                 fhlPIperPBladen
                                 );
    end;//if
  finally
    mFehlerInfo.Free;
  end;
end;

//1 Achtung! Nicht Thread-Safe!
procedure TPbVersandManager.CheckFormDatasets(aDateiListe: TStringList);
var
  mOrgMstFiltered: Boolean;
  mOrgID: Integer;
begin
  mOrgID := fVersandData.mtVersandMst.FieldByName('ID').AsInteger;
  mOrgMstFiltered := fVersandData.mtVersandMst.Filtered;
  fVersandData.mtVersandMst.DisableControls;
  fVersandData.mtVersandMst.Filtered := false;
  try
    if fVersandData.mtVersandMst.IsEmpty
    then exit;

    fVersandData.mtVersandMst.First;
    while not fVersandData.mtVersandMst.Eof
    do begin
      if (aDateiListe.IndexOf(fVersandData.mtVersandMst.FieldByName('NurDateiname').AsString) = -1)
      then fVersandData.mtVersandMst.Delete
      else fVersandData.mtVersandMst.Next;
    end;//for

    fVersandData.mtVersandMst.Locate('ID', mOrgID, []);
  finally
    fVersandData.mtVersandMst.Filtered := mOrgMstFiltered;
    fVersandData.mtVersandMst.EnableControls;
  end;
end;

procedure TPbVersandManager.CheckKomplettAuftragsKunden(aDataset: TDataset; aVersandCheckList: TVersandCheckList; aCheckKundeKomplettAuftragFn: TCheckKundeKomplettAuftragFn);
var
  mBm : TBookmark;
  mKundeNr: Integer;
begin
  mBm := aDataset.Bookmark;
  aDataset.DisableControls;
  try
    aDataset.First;
    while not aDataset.Eof
    do begin
      try
        //Prüft, ob der Kunde im aktuellen Daten-Satz nur komplette Aufträge bekommt.
        if not aCheckKundeKomplettAuftragFn(aDataset,mKundeNr)
        then continue;
        // Der Kunde im aktuellen Datensatz bekommt nur komplette Aufträge


      finally
        aDataset.Next;
      end;
    end;//while

    if aDataset.BookmarkValid(mBm)
    then aDataset.GotoBookmark(mBm);
  finally
    aDataset.FreeBookmark(mBm);
    aDataset.EnableControls;
  end;
end;

{{
Sucht den Datensatz mit der Datei in "fBackupVersandList"
und prueft, ob das letzte Modifikations-Zeitpunkt darin dem der "aDatei" entspricht
}
function TPbVersandManager.CheckLastWriteTime(const aDatei: string): TEqualResult;
var
  mFileTime1, mFileTime2 : TDateTime;
  mFindList : TPbVersandListe;
  mPbVersand: TPbVersand;
begin
  result := eqNotExists;
  mFindList := TPbVersandListe.Create;
  try
    if not fBackupVersandList.FindDatei(aDatei,mFindList)
    or not FileExists(aDatei)
    then exit;

    mFileTime1 := TFile.GetLastWriteTime(aDatei);
    mPbVersand := TPbVersand(mFindList.First);
    TryStrToDateTime(mPbVersand.FormatedFileTimestamp,mFileTime2);
    if TConvertDatum.StaticSameDateTime( mFileTime1, mFileTime2)
    then result := eqEqual
    else result := eqNotEqual;
  finally
    mFindList.Free;
  end;
end;

{{
Prueft, ob die Eintraege aus der DB in "aPbVersandListe" vorhanden sind.
Wenn nicht, werden sie aus der DB geloescht.
}
procedure TPbVersandManager.CheckPbNrEintraege;
var
  I, mKundeNr : Integer;
  mDateiPbVersand: TPbVersand;
  mPbVersand: TPbVersand;
  mDateTimeInfoRec: TDateTimeInfoRec;
  mAnalyseNr: Integer;
  // Diese Liste enthaelt die PB-Nr., bei denen sich der Kunde geaendert hat.
  mDatenFindListeDB,
  mDatenFindListeDatei,
  mPbFindListe : TPbVersandListe;
  mVersandListeDB: TPbVersandListe;
  j: Integer;
  k: Integer;
begin
  mVersandListeDB := fBackupVersandList;
  if (mVersandListeDB.Count > 0)
  then begin
    fVersandData.PbVersandListe.SortPB_MitVersion;
    mVersandListeDB.SortDatei;
    mDatenFindListeDB := TPbVersandListe.Create;
    mDatenFindListeDatei := TPbVersandListe.Create;
    mPbFindListe := TPbVersandListe.Create;
    try
      for I := 0 to fVersandData.PbVersandListe.Count-1
      do begin
        mPbVersand := TPbVersand(fVersandData.PbVersandListe[i]);
        mDatenFindListeDB.Clear;
        // Alle Versand-Daten mit dem Dateinamen "mPbVersand.Datei" in "mVersandListeDB" sammeln
        if mVersandListeDB.FindDatei(mPbVersand.Datei,mDatenFindListeDB,true)
        then begin
          fVersandData.PbVersandListe.FindDatei(mPbVersand.Datei,mDatenFindListeDatei);
          for j := 0 to mDatenFindListeDB.Count-1
          do begin
            mDateiPbVersand := TPbVersand(mDatenFindListeDB[j]);
            mPbFindListe.Clear;
            if not fVersandData.PbVersandListe.FindPB(mDateiPbVersand.PbMitVersion, mPbFindListe)
            then fPbVersandDB.DeleteDbEntry(mDateiPbVersand.DbID);
          end;//for
        end;//if
      end;//for
    finally
      mPbFindListe.Free;
      mDatenFindListeDatei.Free;
      mDatenFindListeDB.Free;
    end;
  end; //if
end;

{{
Prüft, ob die PI mit der PB-Nr. geladen werden  kann.
Falls nicht, wird ein Eintrag fuer die Problemliste erzeugt.
}
function TPbVersandManager.CheckPiPerPbNummer(aAllePruefen: Boolean): Boolean;
var
  i,j,mOrgMstID,
  mAnalyseNr : integer;
  mOrgDtlFiltered : Boolean;
  mOrgDtlFilter : string;
  mOrgMstFiltered : Boolean;
  mOrgMstFilter : string;
  mPbNummernListe: TStringlist;
  mPbSuchListe: TPbVersandListe;
  mPbVersand : TPbVersand;
  mNichtPruefenListe : TList<String>;
  mDataSetPos : string;
  // Hier nur Dummy
  mProbe: TProbe;
begin
  result := true;
//  mNichtPruefenListe := TList<String>.Create;
//  mPbNummernListe := TStringlist.Create;
//  mPbSuchListe := TPbVersandListe.Create;
//  mProbe:= TProbe.Create;
//  try
//    mDataSetPos := fPbVersandFehler.FehlerMemData.mtFehler.FieldByName('PB').AsString;
//    fPbVersandFehler.FehlerMemData.mtFehler.DisableControls;
//    fPbVersandFehler.FehlerMemData.mtFehler.First;
//    while not fPbVersandFehler.FehlerMemData.mtFehler.Eof
//    do begin
//      // Hat das OK-Feld den Wert 1?
//      // Wenn ja, in Liste merken
//      if(fPbVersandFehler.FehlerMemData.mtFehler.FieldByName('OK').AsInteger = 1)
//      then mNichtPruefenListe.Add(fPbVersandFehler.FehlerMemData.mtFehler.FieldByName('PB').AsString);
//
//      fPbVersandFehler.FehlerMemData.mtFehler.Next;
//    end;//while
//
//    fPbVersandFehler.Clear;
//    ErstellePbNummernListe(mPbNummernListe,VersandListe);
//    VersandListe.SortPB_MitVersion;
//    DoInfo(procedure
//           begin
//             fProgressbarData.Info := 'Prüfe Daten';
//             fProgressbarData.UntenText := '';
//             fProgressbarData.Max := mPbNummernListe.Count;
//             SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
//           end);
//    try
//      for I := 0 to mPbNummernListe.Count - 1
//      do begin
//        mPbSuchListe.Clear;
//        if VersandListe.FindPB(mPbNummernListe[i],mPbSuchListe,true)
//        then begin
//          for j := 0 to mPbSuchListe.Count - 1
//          do begin
//            mPbVersand := TPbVersand(mPbSuchListe[j]);
//            DoInfo(procedure
//                   begin
//                     fProgressbarData.UntenText := Format('Prüfe PB "%s"',[mPbVersand.PbMitVersion]);
//                     SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
//                   end);
//            //
//            if not aAllePruefen
//            and (fPB_NichtmehrPruefenListe.IndexOf(mPbVersand.PbMitVersion) > -1)
//            then continue;
//
//            TryStrToInt(mPbVersand.Analyse,mAnalyseNr);
//            if not CheckEinenVersand(mPbVersand.PI,
//                                     IntToStr(mPbVersand.PB),
//                                     mPbVersand.PbMitVersion,
//                                     mAnalyseNr,
//                                     mPbVersand.AnalyseName,
//                                     mPbVersand.KundeNr,
//                                     mPbVersand.KundeName,
//                                     mPbVersand.Datei,
//                                     mPbVersand.DbID,
//                                     mPbVersand.ULfd,
//                                     mPbVersand.BrukerFehlt,
//                                     mProbe
//                                     )
//            then result := false;
//          end;//for
//        end;//if
//      end;//for
//    finally
//      DoInfo(procedure
//             begin
//               fProgressbarData.Info := '';
//               fProgressbarData.UntenText := '';
//               SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
//               Application.ProcessMessages;
//             end);
//    end;
//
//    for I := 0 to mNichtPruefenListe.Count - 1
//    do begin
//      // Ist der Eintrag aus "mNichtPruefenListe" im Dataset vorhanden?
//      if fPbVersandFehler.FehlerMemData.mtFehler.Locate('PB',mNichtPruefenListe[i],[])
//      then begin
//        // Der Eintrag aus "mNichtPruefenListe" ist im Dataset vorhanden.
//        // Daher das Datensatz-Feld im Dataeset entsprechend setzen.
//        fPbVersandFehler.FehlerMemData.mtFehler.Edit;
//        fPbVersandFehler.FehlerMemData.mtFehler['Ok'] := 1;
//        fPbVersandFehler.FehlerMemData.mtFehler.Post;
//      end;//if
//    end;//for
//
//    if not fPbVersandFehler.FehlerMemData.mtFehler.Locate('PB',mDataSetPos,[])
//    then fPbVersandFehler.FehlerMemData.mtFehler.First;
//
//    fPbVersandFehler.FehlerMemData.mtFehler.EnableControls;
//  finally
//    mProbe.Free;
//    mNichtPruefenListe.Free;
//    mPbSuchListe.Free;
//    mPbNummernListe.Free;
//  end;
end;

//1 Loescht  die Dateien aus dem Lokal-Out-Ordner, wenn sie nicht in der DB vorhanden sind.
procedure TPbVersandManager.CleanLokalOut;
var
  mDateiListe: TStringList;
  I: Integer;
begin
  mDateiListe := TStringList.Create();
  try
    mDateiListe.Sorted := true;
    mDateiListe.Duplicates := TDuplicates.dupIgnore;
    // Dateien aus dem Out-Ordner sammeln
    ErstelleOrdnerDateiliste(LokalOut, mDateiliste);

    if (mDateiliste.Count <= 0)
    then exit;

    if LadeVersandDaten([pbvsNeu, pbvsFertigFuerVersand ],TADOLockType.ltOptimistic, [Zugriff.Nummer])
    then begin
       // Gibt es Datensaetze fuer die Mitarbeiter-Nr. und den Status?
       if fPbVersandDB.SelectQuery.isEmpty
       then begin
         // Es gibt keine Datensaetze fuer die Mitarbeiter-Nr. und den Status.
         // Alle Dateien aus dem Out-Ordner loeschen
         for I := 0 to mDateiliste.Count-1
         do DeleteFileWithLock(mDateiliste[i]);
       end
       else begin
         // Es gibt Datensaetze fuer die Mitarbeiter-Nr. und den Status.
         // Pruefen, ob es fuer die Dateien in der Liste Eintraege in der DB gibt
         for I := 0 to mDateiliste.Count-1
         do begin
           if not fPbVersandDB.SelectQuery.Locate('NurDatei',mDateiliste[i], [])
           // Es keinen Datensatz fuer diese Datei( und der Mitarbeiter-Nr. und den Status)
           // Die Datei aus dem LokalOut-Ordner loeschen
           then DeleteFileWithLock(LokalOut + mDateiliste[i]);
         end;//for
       end;//else
    end;//if
  finally
    mDateiListe.Free;
  end;
end;

function TPbVersandManager.CsvDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
begin
  result := not IsDateiInListe(aDatei) and IsPbInListe(aPbListe);
end;

procedure TPbVersandManager.DbDataToDataset(aStatus: array of TPbVersandStatus; aDateiListe: TStringList);
var
  mOrgFiltered: Boolean;
  mSuchListe: TPbVersandListe;
  // Wird zum Sichern der Daten aus „fVersandData.PbVersandListe“ verwendet.
  mMerkListe: TPbVersandListe;
  mPbVersand: TPbVersand;
  mEigeneMail, mOk: Boolean;
  mVersion: TVersion;
  mBemerkungPI,
  mBemerkungPB: string;
  mTerminDatum: TDatetime;
begin
  aDateiListe.Clear;
  VersandDatasetDB.Filtered := false;
  fPbVersandDB.LadeVersandDaten(aStatus, TADOLockType.ltOptimistic,Zugriff.Nummer);
  mMerkListe:= TPbVersandListe.Create;
  // Daten aus „fVersandData.PbVersandListe“ in "mMerkListe" sichern
  mMerkListe.AddRange(fVersandData.PbVersandListe);
  // fVersandData.PbVersandListe leeren
  fVersandData.PbVersandListe.Clear;
  mVersion := TVersion.Create;
  mSuchListe := TPbVersandListe.Create;
  mOrgFiltered := VersandMst.Filtered;
//  VersandMst.DisableControls;
//  VersandDtl.DisableControls;
  try
    // "mMerkListe" für die suche sortieren
    mMerkListe.SortPI_Ulfd;
    VersandMst.Filtered := false;
    VersandDatasetDB.First;
    while not VersandDatasetDB.Eof do
    begin
      if (TPbVersandStatus(VersandDatasetDB.FieldByName('Status').AsInteger) in [pbvsNeu, pbvsVersendet, pbvsFertigFuerVersand] ) then
      begin
        // Bevor das Master-Dataset des Formulars geleert wird, werden dessen Daten in die "fBackupVersandList" gespeichert.
        // Hier werden jetzt die Datensätze aus der Datenbank geladen und in das Master-Dataset des Formulars zurückgeschrieben.
        // Wenn der Anwender vorher Änderungen im Formular gemacht hat, sind diese in "fBackupVersandList" enthalten und werden entsprechend zurueckgesetzt.
        mSuchListe.Clear;
        if fBackupVersandList.FindDatei(VersandDatasetDB.FieldByName('KomplettDatei').AsString, mSuchListe)
        then begin
          mEigeneMail := TPbVersand(mSuchListe.First).EigeneMail;
          mOk := TPbVersand(mSuchListe.First).Ok;
        end
        else begin
          mEigeneMail := false;
          mOk := true;
        end;

        aDateiListe.Add(VersandDatasetDB.FieldByName('NurDatei').AsString);
        mVersion.PbVersion := TPbVersand.StaticGetVersion(VersandDatasetDB.FieldByName('PB').AsString);

        mSuchListe.Clear;
        // PI und Ulfd suchen
        if mMerkListe.FindPI_Ulfd(VersandDatasetDB.FieldByName('PI').AsLargeInt,
                                  VersandDatasetDB.FieldByName('Ulfd').AsInteger,
                                  mSuchListe)
        then begin
          // TPbVersand-Element mit PI und Ulfd gefunden
          // Bemerkungen aus TPbVersand-Element der "mMerkListe" holen
          mBemerkungPI:= TPbVersand(mSuchListe.First).Bemerkung;
          mBemerkungPB:= TPbVersand(mSuchListe.First).BemerkungPbWesen;
        end else
        begin
          // TPbVersand-Element mit PI und Ulfd NICHT gefunden
          mBemerkungPI:= '';
          mBemerkungPB:= '';
        end;//if

        if Probedata.LadeProbenPruefauftragPI_Ulfd(VersandDatasetDB.FieldByName('PI').AsString,
                                                   VersandDatasetDB.FieldByName('Ulfd').AsInteger)
        then mTerminDatum := TConvertDatum.StaticIntDateToDateTime(TConvertDatum.Static_DbDateStrToInt(Probedata.qrProbePruefauftrag.FieldByName('TerminDat').AsString))
        else mTerminDatum := 0;

        fVersandData.PbVersandListe.Add(TPbVersand.Create(
                                            VersandDatasetDB.FieldByName('KomplettDatei').AsString,
                                            VersandDatasetDB.FieldByName('PB').AsString,
                                            //IntToStr(TPbVersand.StaticGetPB(VersandDatasetDB.FieldByName('PB').AsString)),//IntToStr(mPruefSatz.PruefberichtNr) + Trim(aPbVersion),
                                            VersandDatasetDB.FieldByName('PI').AsLargeInt,
                                            VersandDatasetDB.FieldByName('AnalyseNr').AsString,
                                            VersandDatasetDB.FieldByName('AnalyseName').AsString,
                                            0, // DatasetRowID
                                            VersandDatasetDB.FieldByName('KundeNr').AsInteger,
                                            VersandDatasetDB.FieldByName('KundeName').AsString,
                                            mEigeneMail,
                                            TPbVersandStatus(VersandDatasetDB.FieldByName('Status').AsInteger),
                                            mOk,
                                            VersandDatasetDB.FieldByName('Ulfd').AsInteger,
                                            mBemerkungPI,
                                            mBemerkungPB,
                                            0,// DbID
                                            '', // TimeStamp
                                            TFormularTyp(VersandDatasetDB.FieldByName('FormularTyp').AsInteger),
                                            false, // Dummy-Version
                                            0, // PaNr,
                                            '', //Portal-Notizen
                                            mTerminDatum));
      end; // if
      VersandDatasetDB.Next;
    end; // while
    fVersandData.VersandlisteToDataset;
  finally
    mMerkListe.Free;
    mVersion.Free;
    mSuchListe.Free;
    VersandMst.Filtered := mOrgFiltered;
//    VersandMst.EnableControls;
//    VersandDtl.EnableControls;
  end;
end;

procedure TPbVersandManager.DeleteFileWithLock(const aDateiname: string);
begin
  StaticLockFile.Acquire;
  try
    if FileExists(aDateiname)
    then FileDelete(aDateiname);
  finally
    StaticLockFile.Release;
  end;
end;

procedure TPbVersandManager.DeleteIfExists(const aDateiname: string; aPbVersandListe: TPbVersandListe);
var
  i : integer;
  mFindList : TPbVersandListe;
begin
  mFindList := TPbVersandListe.Create;
  try
    if aPbVersandListe.FindDatei(TPath.GetFileName(aDateiname),mFindList)
    then begin
      for I := 0 to mFindList.Count-1
      do begin
//        fPbVersandDB.DeleteDbEntry(TPbVersand(mFindList[i]).PbMitVersion);
        fPbVersandDB.DeleteDbEntry(TPbVersand(mFindList[i]).DbID);
        aPbVersandListe.Remove(mFindList[i]);
      end;
    end;
  finally
    mFindList.Free;
  end;
end;

procedure TPbVersandManager.DeleteMitarbeiterDateien(aPI: Int64; aUlfd, aMitarbeiterNr: Integer; aCheckFileDeletes: TPbVersandDB.TCheckFileDeleteListe);
begin
  fPbVersandDB.DeleteMitarbeiterDateien(  aPI
                                         ,aUlfd
                                         ,aMitarbeiterNr
                                         ,aCheckFileDeletes
                                          // TDeleteFilePrc -> Datei wird auch von der Festplatte gelöscht
                                         ,procedure(const aFullFileName: string)
                                          begin
                                            DeleteFileWithLock(aFullFileName);
                                            DeleteFileWithLock(LokalOut + TPath.GetFileName(aFullFileName));
                                          end // TDeleteFilePrc
                                         );
end;

{{
Diese Routine löscht alle Versanddaten, die folgende Bedingungen erfüllen:
Die PI ist gleich der aus dem Übergabeparameter.
Ulfd ist gleich der aus dem Übergabeparameter.
Der Datensatzstatus ist pbvsUnbestimmt oder pbvsNeu.
Gegebenenfalls werden auch noch die dazugehörigen Dateien aus den Ordnern gelöscht.
Falls die zu löschenden Versand-Datensätze von einem anderen Anwender angelegt worden sind,
wird die entsprechende Info zu diesen in „aEmailBody“ geschrieben.
}
procedure TPbVersandManager.DeletePI_Ulfd_Dateien(aPI: Int64; aUlfd, aAnalyseNr: Integer; aCheckFileDeletes: TPbVersandDB.TCheckFileDeleteListe; aNeuErstelltePB: TPBneuErstelltList);
var
  mMailAnalysen: TStringlist;
  i: integer;
  mOkDeleteFile: Boolean;
  mPtrCheckFileDelete: TpbVersandDB.TCheckFileDelete;
  mMitarbeiterData: TMitarbeiterData;
  mPI_Ulfd_List: TStringlist;
  s, mPI_Ulfd: string;
  mZugriffType: ZugriffType;
  mNeuPB: TPBneuErstellt;
  mEmailAdresse: string;
begin
  mPI_Ulfd := IntToStr(aPI)+IntToStr(aUlfd);
  // Die Versanddaten gemäß der Parameter laden
  fPbVersandDB.LadeVersandDaten([pbvsUnbestimmt,pbvsNeu]
                                ,aPI
                                ,aUlfd);
  mPI_Ulfd_List:= TStringlist.Create;
  mMailAnalysen:= TStringlist.Create;
  try
    mMailAnalysen.Sorted := true;
    mMailAnalysen.Duplicates:= TDuplicates.dupIgnore;
    fPbVersandDB.SelectQuery.First;
    // Falls Daten gefunden wurden prüfen, ob auch die dazugehörigen Dateien gelöscht werden müssen.
    while not fPbVersandDB.SelectQuery.Eof
    do begin
      // Zunächst davon ausgehen, dass die Datei, deren Dateipfad im Datensatz zu finden ist, gelöscht wird.
      mOkDeleteFile := True;
      // aCheckFileDeletes hat Einträge zur Prüfung, mit denen geprüft wird, ob der jeweilige Datensatz gelöscht werden muss
      for i := 0 to aCheckFileDeletes.count-1
      do begin
        mPtrCheckFileDelete := aCheckFileDeletes[i];
        // Entspricht der Formulartyp des Datensatzes dem aus dem Check-Eintrag?
        if (TFormularTyp(fPbVersandDB.SelectQuery.FieldByName('FormularTyp').AsInteger) = mPtrCheckFileDelete.FormularTyp)
        then begin
          // Der Formulartyp aus dem Check-Eintrag entspricht dem des Datensatzes.
          // Jetzt wird die Kundennummer geprüft.
          // Wenn sie 0 ist oder der Kundennummer aus dem Datensatz entspricht, wird die Datei nicht gelöscht
          if((mPtrCheckFileDelete.KundePruefNr = 0)
          or (mPtrCheckFileDelete.KundePruefNr = fPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger))
          then begin
            mOkDeleteFile := false;
            break;
          end;
        end; //if
      end; //for

      // Datei löschen
      if mOkDeleteFile
      then begin
        DeleteFileWithLock(fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString);
        DeleteFileWithLock(LokalOut + TPath.GetFileName(fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString));
      end;

      // Aktuellen Datenbankeintrag löschen
      fPbVersandDB.DeleteDbEntry(fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger);

      // Jetzt prüfen, ob die gelöschten Daten zu einem anderen Mitarbeiter gehören
      if(fPbVersandDB.SelectQuery.FieldByName('MitarbeiterNr').AsInteger <> Zugriff.Nummer)
      and(mPI_Ulfd_List.IndexOf(mPI_Ulfd) < 0)
      then begin
        mMitarbeiterData:= TMitarbeiterData.Create(nil);
        try
          if mMitarbeiterData.LadePerMitarbeiterNr(fPbVersandDB.SelectQuery.FieldByName('MitarbeiterNr').AsInteger)
          then begin
            GetZugriff(fPbVersandDB.SelectQuery.FieldByName('MitarbeiterNr').AsInteger, mZugriffType);
            mEmailAdresse := Strip(mZugriffType.Email);

            if(Trim(mEmailAdresse) <> '')
            then begin
              mNeuPB:= aNeuErstelltePB.FindEmailAdresse(mEmailAdresse);

              if not Assigned(mNeuPB)
              then begin
                mNeuPB := TPBneuErstellt.Create;
                mNeuPB.EmailAdresse := mEmailAdresse;
                aNeuErstelltePB.Add(mNeuPB);
              end;//if
              mMailAnalysen.Add(IntToStr(aPI));
            end;//if
           end; //if
        finally
          mMitarbeiterData.Free;
        end;
      end;//if

      mPI_Ulfd_List.Add(mPI_Ulfd);
      fPbVersandDB.SelectQuery.Next;
    end;//while

    if (mMailAnalysen.Count > 0)
    then begin
      s := Format('PI<strong>%s</strong> Zeile-Nr. <strong>%d</strong> Analyse-Nr. <strong>%d</strong>',[IntToStr(aPI),aUlfd, aAnalyseNr]);

      if (mNeuPB.EmailBody.IndexOf(s) < 0)
      then begin
        mNeuPB.EmailBody.Add('<br>');
        mNeuPB.EmailBody.Add(s);
      end;
    end;//if
  finally
    mMailAnalysen.Free;
    mPI_Ulfd_List.Free;
  end;
end;

procedure TPbVersandManager.DoBrukerDateien;
const
  cErrorPrefix = 'TPbVersandManager.DoBrukerDateien' + #13#10;
  cSucheInKeywords = true;
var
  mDateiListe: TStringList;
  I: Integer;
  mPrtPbVersand : TPbVersand;
  mPDFdm: TPDFdm;
  mDatei : string;
begin
  if fAbbruch
  then raise EPbVersandAbbruch.Create();

  mDateiListe:= TStringList.Create;
  mPDFdm := TPDFdm.Create(nil);
  try
    mDateiListe.Sorted := true;
    mDateiListe.Duplicates := TDuplicates.dupIgnore;

    CheckBruker(fBackupVersandList, mDateiListe);
    CheckBruker(VersandListe, mDateiListe);

    for I := 0 to mDateiListe.Count-1
    do begin
      mDatei := mDateiListe[i];
      if not mPDFdm.gtPDFDoc.LoadFromFile(mDatei)
      then raise EPbVersandManager.CreateFmt(cErrorPrefix + 'Fehler beim Laden von "%s"!', [mDatei]);

      mPDFdm.ExtractPruefbericht(VersandListe, i, mDateiListe.Count, cSucheInKeywords);
      KopiereInOutOrdner(mDatei);
    end;//for
  finally
    mDateiListe.Free;
    mPDFdm.Free;
  end;

 //    VersandListe
    // "ExtractPBausWirkstoff" ,"WirkstoffDatenCheck," und "IgnorBeiSucheWirkstofflisten" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von Wirkstoff-PDF-Dateien.
//    if not DirectoryExists(aOrdner)
//    then exit;
//
//    mDateiListe := TStringList.Create();
//    try
//      if fAbbruch
//      then raise EPbVersandAbbruch.Create();
//
//      ErstelleDateiListe(aOrdner, '*', 'PDF', mDateiListe, IgnorBeiSucheWirkstofflisten);
//      // Sind Dateien gefunden geworden?
//      if (mDateiListe.Count > 0)
//           // Es sind Dateien gefunden geworden
//           // Mit der Delegate-Methode �ExtractPBausWirkstoff� die Daten aus Dateien extrahieren und
//           // mit der Delegate-Methode �WirkstoffDatenCheck� die Daten pruefen.
//      then ExtractDateien(aOrdner, mDateiListe, ExtractPBundPIausWirkstoff, aInfoListe, WirkstoffDatenCheck);
//    finally
//      mDateiListe.Free;
//    end;
end;

{{
procedure VersendeEmail.
aPB.
}
procedure TPbVersandManager.DoEmail(aKundeNr: Integer; aDateien: TStringList);
var
  mMailItem: _MailItem;
  mEmailAdressen: TStringList;
  mZusatzEmailAdressen: TStringList;
  I: Integer;
  mObjectInspector: _Inspector;
  s3,s2, s1,s, mTemplateText, mSignature: string;
  mKunde: TKunde;
  mDateiAnhaenge: TStringList;
  mFehlendeDateien: TStringList;
  mMail : TMailItem;
  mRecipient: Recipient;
begin
  mKunde := TKunde.CreateSimple;
  mMailItem := fOutlook.CreateItem(olMailItem) as _MailItem;
  mEmailAdressen := TStringList.Create;
  mZusatzEmailAdressen := TStringList.Create;
  mDateiAnhaenge := TStringList.Create;
  mFehlendeDateien:= TStringList.Create;
  try
    mFehlendeDateien.Sorted := true;
    mFehlendeDateien.Duplicates := TDuplicates.dupIgnore;
    mDateiAnhaenge.Sorted := true;
    mDateiAnhaenge.Duplicates := TDuplicates.dupIgnore;
    mMail := TMailItem.Create(Application);
    try
      if not mKunde.LoadKunde(aKundeNr)
      then raise EPbVersandManager.CreateFmt('Konnte Kunde mit Nummer "%d" nicht finden!', [aKundeNr]);

      mEmailAdressen.Sorted := true;
      mEmailAdressen.Duplicates := TDuplicates.dupIgnore;
      LadeEmailAdressen(aKundeNr, mEmailAdressen);

      for I := 0 to aDateien.Count - 1
      do begin
        if (StrFind(cZusatzEmails, aDateien[I]) > 0)
        then begin
          mZusatzEmailAdressen.Text := aDateien.Values[cZusatzEmails + aDateien[I]];
          if (mZusatzEmailAdressen.Count > 0)
          then mEmailAdressen.AddStrings(mZusatzEmailAdressen);
        end; // if
      end; // for

      if (mKunde.LadisKunde.Sprache = 1)
      then mMailItem.Subject := 'Analysis results for'
      else mMailItem.Subject := 'Prüfberichte für';

      // Email-Body mit Signatur erstellen
      // mMailItem.GetInspector laedt den Body mit Signatur.
      mObjectInspector := mMailItem.GetInspector;
      // Da die Email ansonsten leer ist, kann sie nur aus der Signatur bestehen.
      mSignature := mMailItem.HTMLBody;

      // Aktuelles Body-Template laden
      if (mKunde.LadisKunde.Sprache = 1)
      // Englisch
      then mMailItem.HTMLBody := '<HTML>' + LadeEmailTemplate(['HTML', 'BODY'],TSprache.Englisch) + mSignature + '</HTML>'
      // Deutsch
      else mMailItem.HTMLBody := '<HTML>' + LadeEmailTemplate(['HTML', 'BODY'],TSprache.Deutsch) + mSignature + '</HTML>';

      // DONE -cVersand: BCC - Adressen
      // Der Adresstyp muss offenbar als erstes aufgenommen werden,
      // da die BCC-Email-Adressen sonst gelegentlich nicht in Outlook angezeigt werden.
      for I := 0 to fArchivEmailAdressen.Count - 1
      do begin
        try
          if (TEmail.StaticIsEmailValid(fArchivEmailAdressen[I]))
          then mMailItem.Recipients.Add(fArchivEmailAdressen[I]).type_ := olBCC;
        except
          on SysUtils.Exception
          do raise SysUtils.Exception.CreateFmt('"%s" ist keine gültige Email-Adresse!' + #13#10 +
                                                'Bitte prüfen Sie die Archiv-Email-Adressen',
                                                [fArchivEmailAdressen[I]]);
        end;
      end;//for

      // MailTo - Adressen
      if Main.prpDevMode
        // Im Entwicklungs-Modus
        // mMailItem.Recipients.Add('michael.schumacher@intertek.com')
      then mMailItem.Recipients.Add('michael.schumacher1@swbmail.de').Type_ := olTo
      else begin
        // Im Produktiv-Modus
        if (mEmailAdressen.Count > 0) then
        begin
          for I := 0 to mEmailAdressen.Count - 1 do
          begin
            try
              if (TEmail.StaticIsEmailValid(mEmailAdressen[I]))
              then mMailItem.Recipients.Add(mEmailAdressen[I]).Type_ := olTo;
            except
              on SysUtils.Exception do
                raise SysUtils.Exception.CreateFmt('"%s" ist keine gültige Email-Adresse!' + #13#10 +
                                                   'Bitte prüfen Sie für Kunde "%s"' + #13#10 +
                                                   'die Email-Adressen für den PB-Versand',
                                                   [mEmailAdressen[I],
                                                   Strip(mKunde.LadisKunde.Firma)]);
            end;
          end;
        end
        else LadisMessage(Format('Für Kunde %d ist keine PB-Email hinterlegt!', [aKundeNr]));
      end;


      mMail.OnSend := OnMailSend;
      mMail.OnWrite := OnMailWrite;
      mMail.OnClose := OnMailClose;
      mMail.ConnectTo(mMailItem);
      mMail.Tag := Integer(aDateien);
      // Anhaenge
      TLadisProgressForm.StaticShowProgressSingleNoList('Erstelle Dateianhänge',
                                                        mDateiAnhaenge.Count, // Max
                                                        '', // aCaptionTop
                                                        '', // aCaptionBottom1
                                                        false, // aShowButton
                                                        true, // aAutoClose
                                                        false, // aResizeable
                                                        true, // aFreeOnClose
                                                        '', // aButtonCaption
                                                        nil,// TLadisProgressOnCloseClick
                                                        // TLadisProgressAction
                                                        procedure(aLadisProgressForm: TLadisProgressForm)
                                                        var
                                                          i: integer;
                                                        begin
                                                          for I := 0 to aDateien.Count - 1 do
                                                          begin
                                                            // Ist der Listen-Eintrag eine Email?
                                                            if (StrFind(cZusatzEmails, aDateien[I]) > 0)
                                                            // Der Listen-Eintrag eine Email.
                                                            then continue;

                                                            // Datei in Dateianhang-Liste kopieren, die keine doppelten Eintraege zulaesst.
                                                            mDateiAnhaenge.Add(aDateien[I]);
                                                          end; // for

                                                          aLadisProgressForm.ProgressBar1.Max := mDateiAnhaenge.Count;
                                                          aLadisProgressForm.ProgressBar1.Position := 0;

                                                          mFehlendeDateien.Clear;
                                                          for I := 0 to mDateiAnhaenge.Count - 1 do
                                                          begin
                                                            // Ist die Datei im Lokal-Out-Ordner?
                                                            s := IncludeTrailingPathDelimiter(LokalOut) + TPath.GetFileName(mDateiAnhaenge[I]);
                                                            if not FileExists(s)
                                                            then s := Self.OutOrdner + TPath.GetFileName(mDateiAnhaenge[I]);

                                                            if not FileExists(s)
                                                            then begin
                                                              // Nein, sie ist nicht im Lokal-Out-Ordner
                                                              // Ist die Datei im OutOrdner?
                                                              s1 := IncludeTrailingPathDelimiter(OutOrdner) + TPath.GetFileName(mDateiAnhaenge[I]);
                                                              if not FileExists(s1)
                                                              then begin
                                                                // Nein, sie ist auch nicht im OutOrdner
                                                                // Ist die Datei im Bruker-Ordner?
                                                                s2 := IncludeTrailingPathDelimiter(fBrukerOrdner) + TPath.GetFileName(mDateiAnhaenge[I]);
                                                                if not FileExists(s2)
                                                                then begin
                                                                  // Nein, sie ist auch nicht im Bruker-Ordner?
                                                                  // Ist die Datei im Kunden-Ordner?
                                                                  s3 := ExpandUNCFileName(TPI_XML_Data.StaticKundeXmlOrdner(mKunde.LadisKunde.Nummer));
                                                                  s3 := IncludeTrailingPathDelimiter(s3) + TPath.GetFileName(mDateiAnhaenge[I]);
                                                                  if not FileExists(s3)
                                                                  then begin
                                                                    // Fehlermeldung für die verschiedenen Pfade erzeugen.
                                                                    mFehlendeDateien.add(Format('Anhang-Datei "%s" nicht gefunden!', [s]));
                                                                    mFehlendeDateien.add(Format('Anhang-Datei "%s" nicht gefunden!', [s1]));
                                                                    mFehlendeDateien.add(Format('Anhang-Datei "%s" nicht gefunden!', [s2]));
                                                                    mFehlendeDateien.add(Format('Anhang-Datei "%s" nicht gefunden!', [s3]));
                                                                    LadisMessage(mFehlendeDateien.Text);
                                                                    continue;
                                                                  end
                                                                  else s := s3;
                                                                end
                                                                else s := s2;
                                                              end else s := s1;
                                                            end;//if

                                                            mMailItem.Attachments.Add(s, olByValue, I + 1, TPath.GetFileName(mDateiAnhaenge[I]));
                                                          end; //for
                                                        end // <<< // TLadisProgressAction
                                                        );

      Application.ProcessMessages;
    //  MailList.Add(mMail);
//      mObjectInspector.Close(olSave);
//      if(MailList.Count = 1)then
//      mMailItem.Save;
      mMail.Display(true);
//      mMail.Display(false);
    except
      on E: EOleException
      do LadisMessage(E.Message);
    end;
  finally
    // Stop Process-Bar
    mKunde.Free;
    mZusatzEmailAdressen.Free;
    mEmailAdressen.Free;
    mFehlendeDateien.Free;
    // FreeAndNil(fMail);
  end;
end;

procedure TPbVersandManager.DoHoneytrace(aDateien: TStringList);
var
  mPbDateiListe: TPbVersandListe;
  mPbVersandPtr: TPbVersand;
  I, j : Integer;
  mPDF_Data: TFileStream;
  mVersion: TVersion;
begin
  mVersion:= TVersion.Create;
  fVersandData.PbVersandListe.SortDatei;
  mPbDateiListe := TPbVersandListe.Create;
  fVersandData.PbVersandListe.SortDatei;
  try
    for I := 0 to aDateien.Count - 1 do
    begin
      mPbDateiListe.Clear;
      if not fVersandData.PbVersandListe.FindDatei(TPath.GetFileName(aDateien[I]),
                                                   mPbDateiListe,
                                                   true //sortiert
                                                   )
      then continue;

      for j := 0 to mPbDateiListe.Count - 1 do
      begin
        mPbVersandPtr := TPbVersand(mPbDateiListe[j]);

        if(mPbVersandPtr.FormularTyp <> TFormularTyp.ftPruefberichtPDF)
        then continue;

        // Proben-Analysen mit Left-Join auf Honeytrace-Daten
        if ProbeData.LadeProbenAnalysePI_Ulfd(mPbVersandPtr.PI,
                                              mPbVersandPtr.Ulfd,
                                              [], // Keine PDF- oder Json-Daten
                                              [THoneytraceActive.htaAktiv])
        then begin
          mVersion.PbVersion := mPbVersandPtr.PbVersion;
          ProbeData.U_ProbenAnalysePB_VersionNr(ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                                IntToStr(mPbVersandPtr.PB),
                                                mVersion.PbVersionInt);
          ProbeData.U_ProbenAnalysePB_PDF_ID(ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                             mPbVersandPtr.PDF_DB_ID
                                            );

          if (ProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsInteger > 0)
          then ProbeData.U_HoneytraceStatus(ProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsInteger,
                                            THoneytraceStatus.htsPDF_Vorhanden);
        end;//if
      end; // for
    end; // for
  finally
    mVersion.Free;
    mPbDateiListe.Free;
  end;
end;

procedure TPbVersandManager.DoInfo(aInfoFn: TInfoFn);
begin
  if not MitInfo
  then exit;

  StaticLockProgress.Acquire;
  try
    aInfoFn;
  finally
    StaticLockProgress.Release;
  end;
end;

procedure TPbVersandManager.DoPB_PDF(aDateien: TStringList);
  var
    mPbDateiListe: TPbVersandListe;
    mPbVersandPtr: TPbVersand;
    I, j, mAnalyseNr: Integer;
    mPDFControlList: TStringlist;
    s :string;
    mPDF_Data: TFileStream;
    mPDF_NameNoExt: string;
begin
    fVersandData.PbVersandListe.SortDatei;
    mPDFControlList:= TStringlist.Create;
    mPDFControlList.Sorted := true;
    mPDFControlList.Duplicates := TDuplicates.dupIgnore;
    mPbDateiListe := TPbVersandListe.Create;
    fVersandData.PbVersandListe.SortDatei;
    try
      for I := 0 to aDateien.Count - 1 do
      begin
        mPbDateiListe.Clear;
        if not fVersandData.PbVersandListe.FindDatei(aDateien[I],
                                                     mPbDateiListe,
                                                     true //sortiert
                                                     )
        then continue;

        for j := 0 to mPbDateiListe.Count - 1 do
        begin
          mPbVersandPtr := TPbVersand(mPbDateiListe[j]);
          s := IntToStr(mPbVersandPtr.PI) + IntToStr(mAnalyseNr) + IntToStr(mPbVersandPtr.ULfd) ;

          if(mPbVersandPtr.FormularTyp <> TFormularTyp.ftPruefberichtPDF)
          then continue;

          if(mPDFControlList.IndexOf(mPbVersandPtr.NurDateiname)> -1)
          then continue;

          mPDFControlList.Add(mPbVersandPtr.NurDateiname);

          if(mPbVersandPtr.FormularTyp = TFormularTyp.ftPruefberichtPDF)
          then begin
            mPDF_Data:= TFileStream.Create(mPbVersandPtr.Datei, fmOpenRead);
            try
              mPDF_NameNoExt := TPath.GetFileNameWithoutExtension(mPbVersandPtr.NurDateiname);
              if fPDF.LadePerSuchname(mPDF_NameNoExt)
              // PDF-Datensatz überschreiben
              then mPbVersandPtr.PDF_DB_ID := fPDF.IU_PDF(mPDF_NameNoExt,
                                                          mPDF_Data,
                                                          fPDF.qrPDF.FieldByName('ID').Asinteger
                                                          )
              // PDF-Datensatz neu anlegen
              else mPbVersandPtr.PDF_DB_ID := fPDF.IU_PDF(mPDF_NameNoExt,
                                                          mPDF_Data);
            finally
              mPDF_Data.Free;
            end;
          end;//if
        end; // for
      end; // for
    finally
      mPDFControlList.Free;
      mPbDateiListe.Free;
    end;
end;

procedure TPbVersandManager.DurchsuchenAbbrechen(Sender: TObject);
begin
  fAbbruch := true;
end;

{{
Sucht den Datensatz mit der Datei in "fBackupVersandList"
und prueft, ob der Kunde darin dem Kunden aus dem Parameter �aKunde� entspricht
}
function TPbVersandManager.EqualKundeNr(const aNurDatei: string; aKundeNr: Integer): TEqualResult;
var
  mFindList : TPbVersandListe;
  mPbVersand: TPbVersand;
begin
  result := eqNotExists;
  mFindList := TPbVersandListe.Create;
  try
    if not fBackupVersandList.FindDatei(aNurDatei,mFindList)
    then exit;

    mPbVersand := TPbVersand(mFindList.First);
    if (mPbVersand.KundeNr = aKundeNr)
    then result := eqEqual
    else result := eqNotEqual;
  finally
    mFindList.Free;
  end;
end;

procedure TPbVersandManager.ErmittleNotizenPerPB;
var
  mDateiIndex: integer;
  mOrgMstID,
  mOrgDtlID: integer;
  mDateiNotiz: TStringlistEx;
  mVereinbarungen: TStringlistEx;
  mTmpText: TStringlist;
  mKunde: TKunde;
  mLadisKunde: KundenType;
  mNotizVorhanden: Boolean;
begin
  mDateiNotiz:= TStringlistEx.Create;
  mVereinbarungen:= TStringlistEx.Create;
  mTmpText:= TStringlist.Create;
  try
    mOrgMstID := fVersandData.mtVersandMst.FieldByName('ID').AsInteger;
    mOrgDtlID := fVersandData.mtVersandDtl.FieldByName('ID').AsInteger;
    fVersandData.mtVersandMst.First;
    DoInfo(procedure
           begin
             fProgressbarData.Max := VersandListe.Count;
             fProgressbarData.Info:= 'Suche Notizen';
             fProgressbarData.UntenText := '';
             SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData))
           end);

    mKunde := TKunde.CreateSimple;
    try
      while not fVersandData.mtVersandMst.Eof
      do begin
        mNotizVorhanden := false;
        mDateiNotiz.Clear;
        mVereinbarungen.Clear;

        fVersandData.mtVersandDtl.First;
        while not fVersandData.mtVersandDtl.Eof
        do begin
          DoInfo(procedure
                 begin
                   SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData))
                 end);

          if mKunde.LoadKunde(fVersandData.mtVersandDtl.FieldByName('KundeNr').AsInteger)
          then begin
            mTmpText.Clear;
            mLadisKunde := mKunde.LadisKunde;
            GetStlFromBuffer(mLadisKunde.PruefberichtNotizen,Sizeof(mLadisKunde.PruefberichtNotizen),mTmpText);
            EvalNotiz(mVereinbarungen,mTmpText.Text);
          end; //if

          EvalNotiz(mDateiNotiz,fVersandData.mtVersandDtl.FieldByName('PortalBemerkung').AsString);
          fVersandData.mtVersandDtl.Next;
        end;//while

        if(mDateiNotiz.Count > 0)
        then begin
          fVersandData.mtVersandMst.Edit;
          fVersandData.mtVersandMst.FieldByName('AlleNotizen').AsString := mDateiNotiz.Text;
          mNotizVorhanden := (Trim(fVersandData.mtVersandMst.FieldByName('AlleNotizen').AsString) <> '');
          fVersandData.mtVersandMst.FieldByName('NotizVorhanden').AsInteger := Integer(mNotizVorhanden);
          fVersandData.mtVersandMst.post;
        end;//if

        if(mVereinbarungen.Count > 0)
        then begin
          fVersandData.mtVersandMst.Edit;
          fVersandData.mtVersandMst.FieldByName('Vereinbarungen').AsString := mVereinbarungen.Text;
          mNotizVorhanden := mNotizVorhanden or (Trim(fVersandData.mtVersandMst.FieldByName('Vereinbarungen').AsString) <> '');
          fVersandData.mtVersandMst.FieldByName('NotizVorhanden').AsInteger := Integer(mNotizVorhanden);
          fVersandData.mtVersandMst.post;
        end;//if

        fVersandData.mtVersandMst.Next;
      end;//while
    finally
      mKunde.Free;
    end;

    fVersandData.mtVersandMst.Locate('ID',mOrgMstID,[]);
    fVersandData.mtVersandDtl.Locate('ID', mOrgDtlID,[]);

    DoInfo(procedure
           begin
             fProgressbarData.Info := '';
             fProgressbarData.UntenText := '';
             SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
           end);

  finally
    mTmpText.Free;
    mVereinbarungen.Free;
    mDateiNotiz.Free;
  end;
end;

{{
Routine zum Durchsuchen des Ordners �aOrdner� nach Dateien des Typs �aDateiTyp�.
in �aDateiListe� wird das Gefundene zurueckgegeben.
Jede Datei, wird nur einmal in die Liste aufgenommen.
Dateien, deren Namen einen Wert aus �aIgnorieren� enthalten, werden nicht in die Liste aufgenommen.
}
procedure TPbVersandManager.ErstelleDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aIgnorFn: TIgnorFn = nil);
var
  mSuchRec : TSearchRec;
  s1, s2: string;
  mSuchOrdner: string;
  mDateiHandle: THandle;
  mPbVersand: TPbVersand;
  mCheckLastWriteTimeResult: TEqualResult;
begin
  mSuchOrdner := PrepOrdner(aOrdner);

  aDateiListe.Clear;
  DoInfo(procedure
         begin
           fProgressbarData.UntenText := 'Durchsuche Ordner ' + mSuchOrdner;
           SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData))
         end);

  mDateiHandle := FindFirst(mSuchOrdner + aSuchPrefix + '.' + Trim(aDateiTyp), faAnyFile,mSuchRec);
  while (mDateiHandle = 0) do
  begin
    try
      if fAbbruch then
        raise EPbVersandAbbruch.Create();

      if (aDateiListe.IndexOf(mSuchRec.Name) > -1) then
        continue;

      if Assigned(aIgnorFn) and aIgnorFn(mSuchRec.Name) then
        continue;

      // Vergleicht den TimeStamp der letzten Aenderung der Datei mit dem aus "fBackupVersandList".
      // Wenn sich nichts geändert hat, kann sofort an den Schleifenanfang zurückgesprungen werden.
      // In CheckLastWriteTime wird geprüft, ob die Datei in fBackupVersandList vorhanden ist.
      // Falls nicht gibt CheckLastWriteTime eqNotExists zurück.
      mCheckLastWriteTimeResult := CheckLastWriteTime(mSuchOrdner + mSuchRec.Name);
      if (mCheckLastWriteTimeResult = eqEqual)
      then mCheckLastWriteTimeResult := CheckLastWriteTime(LokalOut + mSuchRec.Name);

      if (mCheckLastWriteTimeResult = eqEqual)
      then continue;

      // MS 25.01.2022
      // Wenn mCheckLastWriteTimeResult den Wert eqNotEqual hat, ist die Datei in der Liste und somit auch in der Datenbank vorhanden.
      // Da die Timestamps der Datenbank und der Datei unterschiedlich sind,
      // muss der Eintrag aus der Datenbank und fBackupVersandList gelöscht werden.
      // Sonst werden keine neuen Einträge für die DB erzeugt!
      if (mCheckLastWriteTimeResult = eqNotEqual)
      then DeleteIfExists(mSuchRec.Name,fBackupVersandList);

      aDateiListe.Add(mSuchRec.Name);
      DoInfo(procedure
       begin
         fProgressbarData.UntenText := mSuchRec.Name + ' gefunden.';
         SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
       end);
    finally
      mDateiHandle := FindNext(mSuchRec);
    end;
  end; // while

  DoInfo(procedure
         begin
           fProgressbarData.Info := '';
           fProgressbarData.UntenText := '';
           SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
         end);
end;

{{
Fuellt EinzelEmailVersandListe mit den Kunden und deren Versand-Daten,
die in einer Email gesendet werden.
Der Client-Dataset VersandData.mtVersandMst wird durchlaufen.
Jeder darin befindliche Datensatz wird zunaechst geprueft, ob er generell versendet werden soll.
Wenn ja, wird geprueft, ob er in einer Einzel-Email versendet werden soll.
Falls auch das zutrifft, wird ein Eintrag in EinzelEmailVersandListe erzeugt.

Das Zusammenstellen der Dateinamen erfolgt über drei Stringlisten, die hierarchisch miteinander verbunden sind.
Die erste enthält die Kundennummern -> EinzelEmailVersandListe.
Die nächste (mPbMitVersionListe), die in der Objektliste von EinzelEmailVersandListe angehängt ist,
enthält die PB-Nummern mit der Versions-Nr, die zu dem jeweiligen Kunden gehören.
Dann folgt die Liste mit den Dateinamen (mPbDateiListe), die zu der jeweiligen PB-Nummer gehören.
Diese Liste ist in der Objektliste von mPbMitVersionListe angehängt.
}
procedure TPbVersandManager.ErstelleEinzelEmailVersandListe;
var
  mBm: TBookmark;
//  mDateinamen: TStringList;
  mKundenNrListIndex: integer;
//  mKundenNrListe: TStringList;
  // PB_PDF_Liste
  mPB_PDF_Liste: TStringlistEx;
  mPB_PDF_ListIndex: integer;
  // PbDateiListe
  mZusatzDateiListe: TStringlist;
  mZusatzDateiListIndex: integer;
  // PbMitVersionListe
  mPbMitVersionListe: TPbVersandListe;
  mPbMitVersionListIndex: integer;

  mDateiname: string;
  mDateiExtractList: TPbVersandListe;
  mPbMitVersionPtr: IPbVersand; //IProbenAnalyse;
  mPbDateiVersandPtr: IPbVersand; //IProbenAnalyse;
  I,j: Integer;
begin
  EinzelEmailVersandListe.Clear;
  mBm := fVersandData.mtVersandMst.Bookmark;
  fVersandData.mtVersandMst.DisableControls;
  mDateiExtractList:= TPbVersandListe.Create;
  mPbMitVersionListe:= TPbVersandListe.Create;
  try
    fVersandData.mtVersandMst.First;
    while not fVersandData.mtVersandMst.Eof
    do begin
      try
        // Soll der Datensatz grundsaetzlich NICHT,
        if (fVersandData.mtVersandMst.FieldByName('OK').AsInteger = 0)
        // oder in einer Sammel-Email fuer den Kunden versendet werden?
        or (fVersandData.mtVersandMst.FieldByName('EigeneEmail').AsInteger = 0)
        or (fVersandData.mtVersandMst.FieldByName('VersandStatus').AsInteger <> Integer(TPbVersandStatus.pbvsNeu))
        or (fVersandData.mtVersandMst.FieldByName('FormularTyp').AsInteger <> Integer(TFormularTyp.ftPruefberichtPDF))
        // Der Datensatz soll grundsaetzlich NICHT, oder in einer Sammel-Email fuer den Kunden versendet werden.
        // Datensatz nicht in Liste aufnehmen, sondern gleich zum Naechsten gehen.
        then continue;

        // EinzelEmailVersandListe ist die erste Liste in der Hierarchie.
        // Die Kundennummer ist Schlüssel.
        mKundenNrListIndex := EinzelEmailVersandListe.IndexOf(fVersandData.mtVersandMst.FieldByName('KundeNr').AsString);
        if(mKundenNrListIndex < 0)
        then begin
          // Die Kunden-Nr. ist noch nicht in der Liste
          // Dann ist auch noch keine PB-PDF-Liste für den Kunden vorhanden
          // Liste für die PB-PDF erzeugen
          mPB_PDF_Liste := TStringlistEx.Create();
          mPB_PDF_Liste.Sorted := true;
          mKundenNrListIndex := EinzelEmailVersandListe.AddObject(fVersandData.mtVersandMst.FieldByName('KundeNr').AsString,
                                                                  // Leere PB-PDF-Liste anhängen
                                                                  mPB_PDF_Liste
                                                                  );
        end
        // Die Kunden-Nr. ist schon in der Liste
        // Die Liste mit den PB-PDF für die Kunden-Nr holen.
        // Die Liste muss vorhanden.
        else mPB_PDF_Liste := TStringlistEx(EinzelEmailVersandListe.Objects[mKundenNrListIndex]);

        mDateiname := LokalOut + TPath.GetFileName(fVersandData.mtVersandMst.FieldByName('Datei').AsString);

        mPB_PDF_ListIndex := mPB_PDF_Liste.IndexOf(mDateiname);
        if(mPB_PDF_ListIndex = -1)
        then begin
          mZusatzDateiListe := TStringlist.Create;
          mZusatzDateiListe.Sorted := true;
          mZusatzDateiListe.Duplicates := TDuplicates.dupIgnore;
          mPB_PDF_Liste.AddObject(mDateiname,mZusatzDateiListe);
        end
        else mZusatzDateiListe := TStringList(mPB_PDF_Liste.Objects[mPB_PDF_ListIndex]);

        mDateiExtractList.Clear;
        // Sucht nach allen Einträgen mit dem Dateiname "mDateiname"
        VersandListe.FindDatei(mDateiname, mDateiExtractList);

        if(mDateiExtractList.Count = 0)
        then continue;

        VersandListe.SortPB_MitVersion;
        for I := 0 to mDateiExtractList.Count - 1
        do begin
          mPbDateiVersandPtr:= IPbVersand(mDateiExtractList[i]);

          mPB_PDF_ListIndex := mPB_PDF_Liste.IndexOf(mDateiname);
          if(mPB_PDF_ListIndex < 0)
          // Das PB-PDF ist nicht in der Liste
          then mPB_PDF_ListIndex := mPB_PDF_Liste.Add(mDateiname);

          mPbMitVersionListe.Clear;
          VersandListe.FindPB(mPbDateiVersandPtr.PbMitVersion,
                              mPbMitVersionListe,
                              true //sortiert
                              );

          for j := 0 to mPbMitVersionListe.Count-1
          do begin
            mPbMitVersionPtr := IPbVersand(mPbMitVersionListe[j]);

            if(mPbMitVersionPtr.FormularTyp = TFormularTyp.ftPruefberichtPDF)
            then continue;

            mZusatzDateiListe.Add(mPbMitVersionPtr.Datei);
          end;//for
        end;//for

        fKundenListe.Add(fVersandData.mtVersandMst.FieldByName('KundeNr').AsString);
      finally
        fVersandData.mtVersandMst.Next;
      end;
    end; // while
  finally
    mPbMitVersionListe.Free;
    mDateiExtractList.Free;
    fVersandData.mtVersandMst.GotoBookmark(mBm);
    fVersandData.mtVersandMst.EnableControls;
  end;
end;

//1 Sammelt alles Dateien aus dem Ordner in die Liste
procedure TPbVersandManager.ErstelleOrdnerDateiliste(const aOrdner: string; aDateiliste: TStringList);
var
  mSuchRec: TSearchRec;
  s1, s2, mSuchOrdner: string;
  mDateiHandle: THandle;
  I: Integer;
begin
  mSuchOrdner := PrepOrdner(aOrdner);
  aDateiListe.Clear;
  mDateiHandle := FindFirst(mSuchOrdner + '*.*', faAnyFile,mSuchRec);
  while (mDateiHandle = 0) do
  begin
    aDateiListe.Add(mSuchRec.Name);
    mDateiHandle := FindNext(mSuchRec);
  end; // while
end;

{{
Fuellt "aListe" mit den PB-Nummern aus "aVersandListe".
"aListe" darf keine Duplicate aufnehmen!
}
procedure TPbVersandManager.ErstellePbNummernListe(aListe: TStringList; aVersandListe: TPbVersandListe; aClearList : Boolean = true);
var
  I: Integer;
begin
  if aClearList
  then aListe.Clear;

  //  "aListe" soll keine Duplicate aufnehmen!
  aListe.Sorted := true;
  aListe.Duplicates := TDuplicates.dupIgnore;
  for I := 0 to aVersandListe.Count-1
  do aListe.Add(aVersandListe[i].PbMitVersion);
end;

{{
Fuellt fSammelListe mit den Kunden und deren Versand-Daten, die in einer Email gesendet werden.
Der Client-Dataset VersandData.mtVersandMst wird durchlaufen.
Jeder darin befindliche Datensatz wird zunaechst geprueft, ob er generell versendet werden soll.
Wenn ja, wird geprueft, ob er als Sammel-Email versendet werden soll.
Falls auch das zutrifft, wird f�r jeden darin befindlichen Kunden ein Eintrag in fSammelListe erzeugt.
An diesem Eintrag wird ein TPbVersandListe-Objekt gehaengt, in dem sich alle Versand-Daten befinden, die den obigen Bedingungen entsprechen.
fSammelListe ignoriert doppelte Eintraege.
Das heisst, jeder Kunde ist nur einmal in der Liste vorhanden.
Desweiteren wird die Kunden-Nr. in fKundenListe eingetragen.
fKundenListe ignoriert doppelte Eintraege.
}
procedure TPbVersandManager.ErstelleSammelVersandListe;
var
  mBm: TBookmark;
  mSammelListenIndex: Integer;
  mDateinamen: TStringList;
begin
  // Liste leeren
  fSammelListe.Clear;
  mBm := fVersandData.mtVersandMst.Bookmark;
  fVersandData.mtVersandMst.DisableControls;
  try
    fVersandData.mtVersandMst.First;
    while not fVersandData.mtVersandMst.Eof do
    begin
      try
        // Soll der Datensatz grundsaetzlich NICHT,
        if (fVersandData.mtVersandMst.FieldByName('OK').AsInteger = 0)
        // oder in einer Eigenen-Email fuer den Kunden versendet werden?
          or (fVersandData.mtVersandMst.FieldByName('EigeneEmail').AsInteger = 1)
          or (fVersandData.mtVersandMst.FieldByName('VersandStatus').AsInteger <>Integer(TPbVersandStatus.pbvsNeu))
          then
          // Der Datensatz soll grundsaetzlich NICHT, oder in einer Eigenen-Email fuer den Kunden versendet werden.
          // Datensatz nicht in Liste aufnehmen, sondern gleich zum Naechsten gehen.
          continue;

        // Index fuer "fProbeData.mtVersandMst.FieldByName('KundeNr').AsString" vorhanden in "fSammelListe" suchen.
        mSammelListenIndex := fSammelListe.IndexOf(fVersandData.mtVersandMst.FieldByName('KundeNr').AsString);
        // Ist in "fSammelListe" bereits ein Eintrag fuer Kunde-Nr. "fProbeData.mtVersandMst.FieldByName('KundeNr').AsString" vorhanden?
        if (mSammelListenIndex < 0) then
        begin
          // Kunde-Nr. ist noch nicht in "fSammelListe" vorhanden.
          // Object-Freigabe erfolgt bei Freigabe oder Clear von fSammelListe;
          // fSammelListe hat als Schluessel die Kunden-Nummer.
          // An jeden dieser Schluessel-Eintraege wird ein Objekt vom Typ TStringlistEx angehaengt.
          // Dort befinden sich die Dateinamen, der Versand-Dateien.
          mDateinamen := TStringList.Create;
          mDateinamen.Duplicates := TDuplicates.dupIgnore;
          mDateinamen.Sort;
          mSammelListenIndex := fSammelListe.AddObject(fVersandData.mtVersandMst.FieldByName('KundeNr').AsString,mDateinamen);
        end;

        mDateinamen := TStringList(fSammelListe.Objects[mSammelListenIndex]);
        mDateinamen.Add(LokalOut + TPath.GetFileName(fVersandData.mtVersandMst.FieldByName('Datei').AsString));
        // Kunde merken
        // Die Liste ignoriert doppelte Eintraege, so dass jeder Kunde nur einmal aufgenommen wird.
        fKundenListe.Add(fVersandData.mtVersandMst.FieldByName('KundeNr').AsString);
      finally
        fVersandData.mtVersandMst.Next;
      end;
    end; // while
  finally
    fVersandData.mtVersandMst.GotoBookmark(mBm);
    fVersandData.mtVersandMst.EnableControls;
  end;
end;

procedure TPbVersandManager.EvalNotiz(aNotizListe: TStringlistEx; const aNotiz: string);
begin
  if(Trim(aNotiz) <> '' )
  and(aNotizListe.indexof(aNotiz) = -1)
  then begin
    aNotizListe.Add(aNotiz);
    aNotizListe.Add('');
  end;
end;

{{
Prueft, ob es in der Versandliste A-Versionen gibt.
Wenn, ja werden alle anderen Eintraege mit der gleichen PB-Nr. ebenfalls auf diese Version gesetzt.
Das ist notwendig, da in den Namen der AI- bzw. Wirkstoffdateien kein Versions-Kennzeichen vorkommt.
}
procedure TPbVersandManager.EvalVersion;
var
  mPbListe: TStringListEx;
  mVersionListe: TStringList;
  mVersand: TPbVersand;
  mFindListe: TPbVersandListe;
  I: Integer;
  mVersion : TVersion;
  j: Integer;
begin
  mPbListe:= TStringListEx.Create;
  mPbListe.Sorted := true;
  mPbListe.Duplicates := TDuplicates.dupIgnore;
  mFindListe:= TPbVersandListe.Create;
  try
    for I := 0 to fVersandData.PbVersandListe.Count-1
    do begin
      mVersand := TPbVersand(fVersandData.PbVersandListe[i]);
      if(Trim(mVersand.PbVersion) <> '')
      then begin
        mVersion := TVersion.Create;
        mVersion.PbVersion := mVersand.PbVersion;
        mPbListe.AddObject(IntToStr(mVersand.PB), mVersion);
      end;
    end;//for

    for I := 0 to mPbListe.Count-1
    do begin
      mFindListe.Clear;
      if fVersandData.PbVersandListe.FindPB(mPbListe[i],mFindListe)
      then begin
        for j := 0 to mFindListe.Count-1
        do TPbVersand(mFindListe[j]).PbVersion := TVersion(mPbListe.Objects[i]).PbVersion;
      end;
    end;//for
  finally
    mPbListe.Free;
    mFindListe.Free;
  end;
end;

function TPbVersandManager.ExcelDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
begin
  result := not IsDateiInListe(aDatei) and IsPbInListe(aPbListe);
end;

procedure TPbVersandManager.ExtractDateiData(const aDatei: string; aDateiIndex, aDateiAnz: Integer; aExtractFn: TExtractFn; aFormularTyp: TFormularTyp; aZusatzDatenCheckFn: TZusatzDatenCheckFn = nil);
var
  j, k: Integer;
  mPiNummer: Int64;
  mPbNummer: Int64;
  mPruefSatzIndex,
  s, mNurDatei, mNurOrdner: string;
  mAbgebrochen: Boolean;
  mPbListe: TStringListEx;
  mPiListe: TStringListEx;
  mKundeNr: Integer;
  mVersion : TVersion;
  mAnalyseNrStr: string;
  mUlfd: integer;
  mTerminDatum: TDatetime;
begin
  mVersion := TVersion.Create;
  mPiListe := TStringListEx.Create();
  mPbListe := TStringListEx.Create();
  try
    // Jede PI nur einmal in die Liste aufnehmen.
    mPiListe.Sorted := true;
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    // Jeden PB nur einmal in die Liste aufnehmen.
    mPbListe.Sorted := true;
    mPbListe.Duplicates := TDuplicates.dupIgnore;
    // Die Pruefberichts-Nummern und die PI-Nummern in die Rueckgabe-Listen kopieren.
    aExtractFn(aDatei,
               mPbListe,
               mPiListe,
               aDateiIndex + 1,
               aDateiAnz,
               mKundeNr,
               mAbgebrochen);

    if Assigned(aZusatzDatenCheckFn)
    and not aZusatzDatenCheckFn(aDatei, mPbListe)
    then exit;

    if mAbgebrochen
    then raise EPbVersandManager.Create('Abgebrochen!');

    // Wenn keine PB-Nummer gefunden wurde, stimmt wahrscheinlich etwas nicht.
    if (mPbListe.Count = 0)
    then raise EPbVersandManager.CreateFmt('Konnte keine PB-Nummern in Datei "%s" finden!', [aDatei]);

//    if(mPiListe.Count <= 0)
//    or not(TryStrToInt64(mPiListe[0], mPiNummer))
//    or (mPiNummer = 0)
//    then raise EPbVersandManager.CreateFmt('Konnte in Datei "%s" keine PI-Nummern finden!', [aDatei]);

    for j := 0 to mPbListe.Count - 1
    do begin
      s := Copy(mPbListe[j], 1, 10);
      // Ist der aktuelle Eintrag aus PB-Liste ein ganzzahliger Wert?
      if not TryStrToInt64(s, mPbNummer)
      // Der aktuelle Eintrag aus PB-Liste ist kein ganzzahliger Wert.
      then raise EPbVersandManager.CreateFmt('Datei "%s" --- Wert "%s" ist keine PB-Nummer!',[aDatei, mPbListe[j]]);

      mVersion.PbVersion := Copy(mPbListe[j], 11, Length(mPbListe[j]));
      mUlfd := 0;
      mPiNummer := 0;
      mAnalyseNrStr := '';

      // Versuche Daten aus der Tabelle "wpbverlauf" mit der PB-Nummer als Schlüssel zu laden.
      if SyncData.LadePerPruefberichtNr(mPbNummer)
      then begin
        mPiNummer := SyncData.qrAuftraege.FieldByName('PiNr').AsLargeInt;
        mAnalyseNrStr := SyncData.qrAuftraege.FieldByName('Art').AsString;
        mUlfd := SyncData.qrAuftraege.FieldByName('P_ULfd').AsInteger;
        mKundeNr := SyncData.qrAuftraege.FieldByName('KundenNummer').AsInteger;
      end;
//    else if fProbeData.LadePruef_PBmitVersion(mPbListe[j])
//    then begin
//      mPiNummer := fProbeData.qrPruef.FieldByName('PiNr').AsLargeInt;
//      mAnalyseNrStr := fProbeData.qrPruef.FieldByName('Analyseart').AsString;
//      mUlfd := fProbeData.qrPruef.FieldByName('Ulfd').AsInteger;
//      // In fProbeData.qrPruef ist keine Kunden-Nr.
//      // Daher in PerformanceInfo danach suchen, wenn noch keine vorhanden ist.
//      if (mKundeNr <= 0)
//      and fPerformanceInfoData.LadeInfoSatz(fProbeData.qrPruef.FieldByName('PiNr').AsLargeInt,
//                                            fProbeData.qrPruef.FieldByName('Analyseart').AsInteger,
//                                            fProbeData.qrPruef.FieldByName('Ulfd').AsInteger,
//                                            TAutoCloseQuery.acqDoNotAutoCloseQuery)
//      then mKundeNr := fPerformanceInfoData.qrInfoSatz.FieldByName('KundeNr').AsInteger;
//    end;//if
      SyncData.qrAuftraege.Close;
      fProbeData.qrPruef.Close;

      if (mPiNummer = 0)
      then raise EPbVersandManager.CreateFmt('Datei "%s" --- Konnte keine PI-Nummern für PB%s finden!', [aDatei,IntToStr(mPbNummer)]);

      if (mKundeNr = 0)
      then raise EPbVersandManager.CreateFmt('Datei "%s" --- Konnte keine Kunden-Nummer für PB%s finden!!',[aDatei,IntToStr(mPbNummer)]);

      mVersion.PbVersion := Copy(mPbListe[j], 11, Length(mPbListe[j]));

      if Probedata.LadeProbenPruefauftragPI_Ulfd(mPbListe[j],mUlfd)
      then mTerminDatum := TConvertDatum.StaticIntDateToDateTime(TConvertDatum.Static_DbDateStrToInt(Probedata.qrProbePruefauftrag.FieldByName('TerminDat').AsString))
      else mTerminDatum := 0;

      try
        fVersandData.PbVersandListe.Add(
          TPbVersand.Create(
            aDatei,
            mPbListe[j],
            mPiNummer,
            mAnalyseNrStr,
            '', // Strip(mAnalyse.LadisAnalyse.Oberbegriff),
            0, // DatasetRowID
            mKundeNr, // mKunde.LadisKunde.Nummer,
            '', // Strip(mKunde.LadisKunde.Firma),
            false, // EigeneMail
            TPbVersandStatus.pbvsNeu,
            true, // aOk,
            mUlfd, // mPruefSatz.LadisPruefsatz.ULfd,
            '', // mBemerkungPI.Text,
            '', // BemerkungFileOpen(mLadisProbe, false)
            0, // DbID
            FormatDateTime(cStrTimeStamp,TFile.GetLastWriteTime(aDatei)),
            aFormularTyp,
            fPbVersandDB.Genehmigt(mPbNummer,mVersion.PbVersionInt),
            { TODO -cPa-Nr : Pa-Nr }
            0, // PaNr
            '', // Portal-Notizen
            mTerminDatum
            )// Create
          ); //Add
      except
        on E: EVersandData
        do raise EPbVersandManager.Create(E.Message);
      end;
    end; // for
  finally
    mPiListe.Free;
    mPbListe.Free;
    mVersion.Free;
  end;
end;

{{
Ruft fuer jede Datei in "aDateiListe" die Procedure "ExtractDateiData" auf.
"ExtractDateiData" gibt jeweils eine Liste mit den Nummern der PI und PB zurueck.
Diese Listen werden geprueft.
Wenn alles ok ist, wird "fProbeData.ImportPruef" aufgerufen.
Dort werden Datensaetze fuer Client-Tabellen erzeugt.
Wenn "aInfoListe" zugewiesen ist, werden Probleme dort protokolliert.
}
procedure TPbVersandManager.ExtractDateien(const aOrdner: string; aDateiListe: TStringList; aExtractFn: TExtractFn; aInfoListe: TStringList; aFormularTyp: TFormularTyp; aZusatzDatenCheckFn: TZusatzDatenCheckFn = nil);
var
  I, j, k: Integer;
  mPbNummer: Int64;
  mPruefSatzIndex: Integer;
  s, mOrdner: string;
begin
  if not Assigned(aExtractFn)
  then raise EPbVersandManager.Create('ExtractDateien --- aExtractFn ist nicht zugewiesen!');

  if not Assigned(aInfoListe)
  then raise EPbVersandManager.Create('ExtractDateien --- aInfoListe ist nicht zugewiesen!');

  mOrdner := PrepOrdner(aOrdner);
  fVersandData.mtVersandMst.DisableControls;
  fVersandData.mtVersandDtl.DisableControls;
  try
    DoInfo(procedure
           begin
             fProgressbarData.UntenText := '';
             fProgressbarData.Info := '';
             SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
           end);

    DoInfo(procedure
           begin
             fProgressbarData.Max := aDateiListe.Count;
             SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
           end);

    for k := 0 to aDateiListe.Count - 1
    do begin
      if fAbbruch
      then raise EPbVersandAbbruch.Create();

      try
        DoInfo(procedure
               begin
                 fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d', [aDateiListe[k], k + 1, aDateiListe.Count]);
                 SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
               end);

        ExtractDateiData(mOrdner + aDateiListe[k], k, aDateiListe.Count, aExtractFn, aFormularTyp, aZusatzDatenCheckFn);
      except
        on E: EPbVersandManager
        do aInfoListe.Add(E.Message);

        // Sysutils.Exception auch in die Liste schreiben, um auf jeden Fall einen Abbruch vermeiden.
        on E: Sysutils.Exception
        do aInfoListe.Add(E.Message);
      end;
    end; // for
  finally
    DoInfo(procedure
           begin
             fProgressbarData.Info := '';
             fProgressbarData.UntenText := '';
             SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
           end);

    fVersandData.mtVersandMst.EnableControls;
    fVersandData.mtVersandDtl.EnableControls;
  end;
end;

procedure TPbVersandManager.ExtractPBausExcel(const aDatei: string; aPbListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
var
  mDummy: TStringListEx;
begin
  mDummy := TStringListEx.Create;
  try
    ExtractPBundPIausExcel(aDatei, aPbListe, mDummy, aDateiIndex, aDateiAnz, aKundeNr, aAbgebrochen);
  finally
    mDummy.Free;
  end;
end;

{{
Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
PI und PB werden aus dem Dateinamen extrahiert
}
procedure TPbVersandManager.ExtractPBausWirkstoff(const aDatei: string; aPbListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
var
  mDummy: TStringListEx;
begin
  aKundeNr := cDummyKundeNr;
  mDummy := TStringListEx.Create;
  try
    ExtractPBundPIausWirkstoff(aDatei, aPbListe, mDummy, aDateiIndex, aDateiAnz, aKundeNr, aAbgebrochen);
  finally
    mDummy.Free;
  end;
end;

//1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
procedure TPbVersandManager.ExtractPBausXml(const aDatei: string; aPbListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
var
  mDummy: TStringListEx;
begin
  aKundeNr := cDummyKundeNr;
  mDummy := TStringListEx.Create();
  try
    ExtractPBundPIausXml(aDatei, aPbListe, mDummy, aDateiIndex, aDateiAnz, aKundeNr, aAbgebrochen);
  finally
    mDummy.Free;
  end;
end;

{{
Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
PB und PI werden aus dem Dateinamen extrahiert
}
procedure TPbVersandManager.ExtractPBundPIausAI(const aDatei: string; aPbListe, aPiListe : TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
var
  s, s1, mNurDatei, mPI, mPB: string;
  mPdf: TZusatzInfoPDF;
  mAI_VersandListe: TPbVersandListe;
begin
  aKundeNr := cDummyKundeNr;
  mAI_VersandListe:= TPbVersandListe.Create;
  mPdf:= TZusatzInfoPDF.CreatePDF_02(nil,nil,false,false);
  StaticLockFile.Acquire;
  try
    mPdf.DateinamePDF := aDatei;
    mPdf.gtPDFDoc.LoadFromFile(aDatei);
    mPdf.ExtractPruefbericht(mAI_VersandListe,
                             aDateiIndex,
                             1, // DateiAnz --- aDateiAnz ist hier nur Dummy
                             // 29.08.2022 Die Daten nicht in Keywords!
                             false, // SuchInKeywords
                             false // ListeLeeren)
                             );
    if(mAI_VersandListe.Count > 0)
    then VersandListe.Add(mAI_VersandListe.First.Copy);
  finally
    StaticLockFile.Release;
    mPdf.Free;
    mAI_VersandListe.Free;
  end;
end;

{{
Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
PB wird aus dem Dateinamen extrahiert
}
procedure TPbVersandManager.ExtractPBundPIausBruker(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
var
  mNurDatei: string;
begin
  oKundeNr := cDummyKundeNr;
  aAbgebrochen := false;
  mNurDatei := TPath.GetFileName(aDatei);
  DoInfo(procedure
         begin
           fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d',[mNurDatei, aDateiIndex + 1, aDateiAnz]);
           SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
         end);
end;

//1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
procedure TPbVersandManager.ExtractPBundPIausCsv(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
var
  I, k: Integer;
  mPiNummer: Int64;
  mPruefSatzIndex: Integer;
  s, mNurDatei: string;
  mAbgebrochen: Boolean;
  mPiListe: TStringList;
  mPbListe: TStringList;
  mCsvReader: TCsvReader;
begin
  oKundeNr := cDummyKundeNr;
  mNurDatei := TPath.GetFileName(aDatei);

  DoInfo(procedure
         begin
           fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d',[mNurDatei, aDateiIndex + 1, aDateiAnz]);
           SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
         end);

  mCsvReader := TCsvReader.Create(nil);
  StaticLockFile.Acquire;
  try
    mCsvReader.CommaSeparator := ';';
    mCsvReader.QuoteDelimiter := ' ';
    mCsvReader.LoadFromFilename(aDatei);
    // Kopfzeile überspringen
    for I := 1 to mCsvReader.Linescount - 1
    do begin
      aPiListe.Add(mCsvReader.GetValue(GetEnumName(TypeInfo(TExportPbCSV.TSpaltenTitel),Ord(TExportPbCSV.TSpaltenTitel.SampleID)),i));
      aPbListe.add(mCsvReader.GetValue(GetEnumName(TypeInfo(TExportPbCSV.TSpaltenTitel),Ord(TExportPbCSV.TSpaltenTitel.ReportID)),i));
    end;//for
  finally
    StaticLockFile.Release;
    mCsvReader.Free;
  end;
end;

procedure TPbVersandManager.ExtractPBundPIausExcel(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
var
  mExcel: TExcelApplication;
  mLCID: Integer;
  mExcelWorkbook: ExcelWorkbook;
  mWorksheet: _Worksheet;
  mUsedRange: ExcelRange;
  I, j, mAnalyseNr: Integer;
  mStartRow, mEndRow, mPbColumnIndex, mPiColumnIndex: Integer;
  mPbVersandListe: TPbVersandListe;
  mPi: Int64;
  mPB: string;
  k: Integer;
begin
  aKundeNr := cDummyKundeNr;
  mExcel := TExcelApplication.Create(nil);
  mPbVersandListe := TPbVersandListe.Create;
  StaticLockFile.Acquire;
  try
    try
      aPiListe.Clear;
      mLCID := LOCALE_USER_DEFAULT;
      mExcel.Application.Visible[mLCID] := false;
      mExcel.DisplayAlerts[mLCID] := false;
      // Versuche ein Workbook mit dem Dateinamen zu �ffnen
      mExcelWorkbook := mExcel.Workbooks.Open(aDatei, EmptyParam, EmptyParam,
        EmptyParam, EmptyParam, EmptyParam, EmptyParam, EmptyParam, EmptyParam,
        EmptyParam, EmptyParam, EmptyParam, EmptyParam, EmptyParam,
        EmptyParam, mLCID);
      mExcelWorkbook.Application.Visible[mLCID] := false;
      // Aktives Arbeitsblatt aus Excel
      mWorksheet := mExcel.ActiveSheet as _Worksheet;
      mUsedRange := mWorksheet.UsedRange[mLCID];
      mEndRow := mUsedRange.Rows.Count;
      // PI-Spalten-Index
      mPiColumnIndex := mWorksheet.Cells.Find('SAMPLE INTERTEK', EmptyParam,
        xlValues, xlPart, xlByRows, xlNext, false, EmptyParam,
        EmptyParam).Column;
      // PB-Spalten-Index
      mPbColumnIndex := mWorksheet.Cells.Find('Columna1', EmptyParam, xlValues,
        xlPart, xlByRows, xlNext, false, EmptyParam, EmptyParam).Column;

      // 'TEST CODE' Zeilen-Index
      mStartRow := mWorksheet.Cells.Find('TEST CODE', EmptyParam, xlValues,
        xlPart, xlByRows, xlNext, false, EmptyParam, EmptyParam).Row;
      // mStartRow + 1 -> Die Uberschrift ignorieren
      for I := mStartRow + 1 to mUsedRange.Rows.Count + 1 do
      begin
        // PiNr ok?
        if (Trim(mWorksheet.Cells.Item[I, mPiColumnIndex].Value) = '') or
          not(TryStrToInt64(mWorksheet.Cells.Item[I, mPiColumnIndex].Value, mPi))
        then
          continue;

        // PB-Nr ok?
        if (Trim(mWorksheet.Cells.Item[I, mPbColumnIndex].Value) <> '') then
          mPB := Trim(mWorksheet.Cells.Item[I, mPbColumnIndex].Value)
        else
          continue;

        aPbListe.Add(mPB);
        aPiListe.Add(mWorksheet.Cells.Item[I, mPiColumnIndex].Value);
      end;
    except
      on E: SysUtils.Exception do
        raise EPbVersandManager.Create(E.Message);
    end;
  finally
    StaticLockFile.Release;
    mPbVersandListe.Free;
    mExcelWorkbook.Close(false, aDatei, EmptyParam, mLCID);
    mExcel.Quit;
    mExcel.Free;
  end;
end;

//1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
procedure TPbVersandManager.ExtractPBundPIausHoneytraceJson(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
var
  I: Integer;
  mJson, mSplit: TStringList;
  mChild,
  mDocumentBase: TlkJSONbase;
  mFirstAttribute,
  mAttributes,
  mAttachment,
  mDocumentOben: TlkJSONobject;
  mID: TlkJSONstring;
  s,mNurDatei: string;
begin
  oKundeNr := cDummyKundeNr;
  mNurDatei := TPath.GetFileName(aDatei);

  DoInfo(procedure
         begin
           fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d',[mNurDatei, aDateiIndex + 1, aDateiAnz]);
           SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
         end);

  mJson:= TStringList.Create;
  mSplit:= TStringList.Create;
  try
    mSplit.Delimiter := '_';
    mJson.LoadFromFile(aDatei);
    mDocumentBase:= TlkJSON.ParseText(mJson.Text);
    try
      if(mDocumentBase.Count = 0)
      then exit;

      mDocumentOben := TlkJSONobject(mDocumentBase.Child[0]);
      mAttributes := TlkJSONobject(mDocumentOben.Field['attributes']);

      if not Assigned(mAttributes)
      then exit;

      mAttachment := TlkJSONobject(mAttributes.Field['urn:tilkal:platform:mda#attachment']);

      if (not Assigned(mAttachment)
      or(mAttachment.Count < 1))
      then exit;

      mFirstAttribute := TlkJSONobject(mAttachment.Child[0]);
      mID := TlkJSONstring(mFirstAttribute.Field['id']);

      if not Assigned(mID)
      then exit;

      // Beispiel: 'K30011_PI2402090256_PB2402160913.json'
      mSplit.DelimitedText := TPath.GetFileNameWithoutExtension(mID.Value);

      if(mSplit.Count >= 2)
      then begin
        s := mSplit[1];
        StrReplace(s, 'PI','', [rfReplaceAll, rfIgnoreCase]);
        aPiListe.Add(s);
      end;//if

      if(mSplit.Count >= 3)
      then begin
        s := mSplit[2];
        StrReplace(s, 'PB','', [rfReplaceAll, rfIgnoreCase]);
        aPbListe.Add(s);
      end;//if
    finally
      mDocumentBase.Free;
    end;
  finally
    mSplit.Free;
    mJson.Free;
  end;
end;

//1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
procedure TPbVersandManager.ExtractPBundPIausPDF(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out aKundeNr: Integer; out aAbgebrochen: Boolean);
const
  cErrorPrefix = 'TPbVersandManager.ExtractPBausPDF' + #13#10;
var
  mPDFdm: TPDFdm;
  mKundeNr: string;
begin
  aKundeNr := cDummyKundeNr;
  mPDFdm := TPDFdm.Create(nil);
  StaticLockFile.Acquire;
  try
    if not mPDFdm.gtPDFDoc.LoadFromFile(aDatei)
    then raise EPbVersandManager.CreateFmt(cErrorPrefix + 'Fehler beim Laden von "%s"!', [aDatei]);

    mPDFdm.SucheSprache;
    if (mPDFdm.PbSprache = TSprache.Keine)
    then raise EPbVersandManager.CreateFmt(cErrorPrefix + 'Datei "%s" --- Keine Sprache gefunden!',[TPath.GetFileName(aDatei)]);
    // PB
    mPDFdm.ExtractPruefbericht(aPbListe, aDateiIndex, aDateiAnz);
    if (aPbListe.Count = 0)
    then raise EPbVersandManager.CreateFmt(cErrorPrefix + 'Datei "%s" --- Keine PB-Nummer gefunden!',[TPath.GetFileName(aDatei)]);
    // PI
//    mPDFdm.ExtractPI(aPiListe, aDateiIndex, aDateiAnz);
//    if (aPiListe.Count = 0)
//    then raise EPbVersandManager.CreateFmt(cErrorPrefix + 'Datei "%s" --- Keine PI-Nummer gefunden!',[TPath.GetFileName(aDatei)]);
    // Kunde
    mPDFdm.ExtractKundeNr(aDateiIndex, aDateiAnz, mKundeNr);
    if not(TryStrToInt(mKundeNr, aKundeNr))
    then raise EPbVersandManager.CreateFmt(cErrorPrefix + 'Datei "%s" --- Keine Kunden-Nummer gefunden!',[TPath.GetFileName(aDatei)]);
  finally
    StaticLockFile.Release;
    mPDFdm.Free;
  end;
end;

//1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
procedure TPbVersandManager.ExtractPBundPIausPolleCsv(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
var
  I, k: Integer;
  mPiNummer: Int64;
  mPruefSatzIndex: Integer;
  s, mNurDatei: string;
  mAbgebrochen: Boolean;
  mPiListe: TStringList;
  mPbListe: TStringList;
  mCsvReader: TCsvReader;
begin
  oKundeNr := cDummyKundeNr;
  mNurDatei := TPath.GetFileName(aDatei);

  DoInfo(procedure
         begin
           fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d',[mNurDatei, aDateiIndex + 1, aDateiAnz]);
           SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
         end);

  mCsvReader := TCsvReader.Create(nil);
  StaticLockFile.Acquire;
  try
    mCsvReader.CommaSeparator := ';';
    mCsvReader.QuoteDelimiter := ' ';
    mCsvReader.LoadFromFilename(aDatei);
    // Kopfzeile überspringen
    for I := 1 to mCsvReader.Linescount - 1
    do begin
      aPiListe.Add(mCsvReader.GetValue('PI',i));
      aPbListe.add(mCsvReader.GetValue('Report #',i));
    end;//for
  finally
    StaticLockFile.Release;
    mCsvReader.Free;
  end;
end;

{{
Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
PB wird aus dem Dateinamen extrahiert
}
procedure TPbVersandManager.ExtractPBundPIausWirkstoff(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);

var
  s, mNurDatei, mPi, mPB: string;
begin
  oKundeNr := cDummyKundeNr;
  aAbgebrochen := false;
  StaticLockFile.Acquire;
  try
    mNurDatei := Trim(TPath.GetFileName(aDatei));
    DoInfo(procedure
           begin
             fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d',[mNurDatei, aDateiIndex + 1, aDateiAnz]);
             SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
           end);

    // Beispiel Dateiname -> PI2104120002 - PB2104130745 - List of analytes
    s := StrBefore('PB', mNurDatei);
    mPI := Trim(StrKeepChars(s,cZiffern));
    if (mPI <> '') then
    begin
      aPiListe.Add(mPi);
      // PB-Nummer extrahieren
      s := Trim(StrAfter('PB',mNurDatei));
      mPB := Trim(StrKeepChars(s,cZiffern));
      aPbListe.Add(Trim(mPB));
    end;
  finally
    StaticLockFile.Release
  end;
end;

//1 Delegate-Methode, die in "DateiExtractPB" aufgerufen wird.
procedure TPbVersandManager.ExtractPBundPIausXml(const aDatei: string; aPbListe, aPiListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; out oKundeNr: Integer; out aAbgebrochen: Boolean);
var
  I, k: Integer;
  mPruefSatzIndex: Integer;
  s, mNurDatei: string;
  mAbgebrochen: Boolean;
  mPiListe: TStringList;
  mPbListe: TStringList;
  mXML: IXMLDocument;
  mPI_Node: IXMLNode;
  mPB_Node: IXMLNode;
  mIntertekBremenNodePB: IXMLNode;
  j: Integer;
begin
  oKundeNr := cDummyKundeNr;
  mNurDatei := TPath.GetFileName(aDatei);

  DoInfo(procedure
         begin
           fProgressbarData.Info := Format('Prüfe Datei "%s" --- %d/%d',[mNurDatei, aDateiIndex + 1, aDateiAnz]);
           SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
         end);

  mXML := TXMLDocument.Create(nil);
  StaticLockFile.Acquire;
  try
    mXML.LoadFromFile(aDatei);
    mXML.Active := true;

    for I := 0 to mXML.ChildNodes.Count - 1 do
    begin
      //In den Stammdaten des Kunden kann hinterlegt werden, ob die XML-Dateien einzeln für jeden Prüfbericht
      // oder eine XML-Datei für alle Prüfberichte, die beim Drucken ausgewählt sind, erzeugt wird.
      // Das Ausgabeformat ist nicht gleich. Deswegen muss hier an dieser Stelle unterschieden werden.

      // Handelt es sich um eine Sammel-PB-XML-Datei?
      if (mXML.ChildNodes[I].NodeName = 'INTERTEKBREMEN_PI')
      then begin
        mPI_Node := mXML.ChildNodes[I];
        // PI-Nummer in Liste aufnehmen
        aPiListe.Add(Trim(mPI_Node.Attributes['ID']));
        // Jetzt ausgehend vom PI-Node alle Brust berichtsnummern suchen.
        for j := 0 to mPI_Node.ChildNodes.Count - 1
        do begin
          if mPI_Node.ChildNodes[j].NodeName = 'INTERTEKBREMEN_PB'
          then begin
            mIntertekBremenNodePB := mPI_Node.ChildNodes[j];
            // PB-Nummer in Liste aufnehmen
            aPbListe.Add(Trim(mIntertekBremenNodePB.Attributes['ID']));
          end;//if
        end;//for
      end
      // oder handelt es sich um eine Einzel-PB-XML-Datei?
      else if (mXML.ChildNodes[I].NodeName = 'INTERTEKBREMEN_PB')
      then begin
        mIntertekBremenNodePB := mXML.ChildNodes[I];
        mPB_Node := mIntertekBremenNodePB;
        // PB-Nummer in Liste aufnehmen
        aPbListe.Add(Trim(mPB_Node.Attributes['ID']));

        mPI_Node := mPB_Node.ChildNodes.FindNode('PINUMBER');

        if not Assigned(mPI_Node)
        then exit;

        // PI-Nummer in Liste aufnehmen
        aPiListe.Add(Trim(mPI_Node.Attributes['ID']));
      end; // if
    end; // for
  finally
    StaticLockFile.Release;
  end;
end;

{{
Sucht in den Dateinamen im Bruker-Ordner "aBrukerOrdner" nach der PI.
Wenn der Dateiname gefunden wurde, wird er in "aKomplettDateiname" zurückgegeben und das Resultat der Routine ist true.
}
function TPbVersandManager.FindBrukerPDF(aPI: Int64; const aBrukerOrdner: string; out aKomplettDateiname: string): Boolean;
var
  i : integer;
  mDateiListe : TStringList;
  mPiStr : string;
begin
  result := false;
  aKomplettDateiname := '';
  mDateiListe := TStringList.Create();
  try
    mPiStr := IntToStr(aPI);
    // Wiederholungen zuerst suchen
    for I := 0 to 3
    do begin
      case i of
        // Dritte Wiederholung
        0 : ErstelleDateiListe(aBrukerOrdner, 'pi'+mPiStr+cBrukerDritteWiederholung, 'PDF', mDateiListe );
        // Zweite Wiederholung
        1 : ErstelleDateiListe(aBrukerOrdner, 'pi'+mPiStr+cBrukerZweiteWiederholung, 'PDF', mDateiListe);
        // Erste Wiederholung
        2 : ErstelleDateiListe(aBrukerOrdner, 'pi'+mPiStr+cBrukerErsteWiederholung, 'PDF', mDateiListe);
        // Keine Wiederholung
        3 : ErstelleDateiListe(aBrukerOrdner, 'pi'+mPiStr+cBrukerKeineWiederholung, 'PDF', mDateiListe);
      end;

      if(mDateiListe.Count > 0)
      then begin
        aKomplettDateiname := IncludeTrailingPathDelimiter(aBrukerOrdner) + mDateiListe[0];
        result := true;
        exit;
      end;//if
    end;//for
  finally
    mDateiListe.Free;
  end;
end;

function TPbVersandManager.FindBrukerPDF(const aBrukerOrdner: string; aDateiListe: TStringList; aWdhLevel: array of string): Boolean;
var
  i,j : integer;
  mTmpList : TStringlist;
  mPiList : TStringlist;
  s,mPiNr : string;
begin
  result := false;
  aDateiListe.Clear;
  mTmpList := TStringlist.Create;
  mPiList := TStringlist.Create;
  try
    mPiList.Sorted := true;
    mPiList.Duplicates := TDuplicates.dupIgnore;
    // Pro Wiederholung haben die Dateinamen ein "w".
    // Bruker-Beispiel-Datei
    // pi2109230004_BrukerReport.pdf -> Keine Wiederholung
    // pi2109230004w_BrukerReport.pdf -> Erste Wiederholung
    // pi2109230004ww_BrukerReport.pdf -> Zweite Wiederholung
    // pi2109230004www_BrukerReport.pdf -> Dritte Wiederholung
    for I := 0 to Length(aWdhLevel)-1
    do begin
      ErstelleDateiListe(aBrukerOrdner, 'pi*'+aWdhLevel[i], 'PDF', mTmpList);

      if (mTmpList.Count > 0)
      then begin
        // Da es für eine PI mehrere (Wiederholungen) Brucker-Dateien geben kann,
        // muss jetzt sichergestellt werden, dass die korrekte Datei (letzte Wiederholung)
        // verwendet wird. In dem Zusammenhang ist es wichtig, dass „aWdhLevel“
        // mit der höchstmöglichen Wiederholung beginnt!
        for j := 0 to mTmpList.Count - 1
        do begin
          // Aus dem Dateinamen die PI extrahieren
          // Beispiel: pi2109230004_BrukerReport -> pi2109230004
          mPiNr := StrKeepChars(mTmpList[j], cZiffern );
          s := StrBefore (mPiNr,mTmpList[j]) + mPiNr;
          // Gibt es die PI schon in der Liste?
          // Wenn es die Datei schon in der Liste gibt, handelt es sich bei dem
          // entsprechenden Listeneintrag um eine Wiederholung, die Vorrang hat.
          if (mPiList.IndexOf(s) < 0)
          // Es gibt die PI noch nicht in der Liste
          then aDateiListe.Add(mTmpList[j]);
          // In Liste aufnehmen (Duplikate werden ignoriert
          mPiList.Add(s);
        end; //for
      end;//if
    end; //for
    result := (aDateiListe.Count > 0);
  finally
    mPiList.Free;
    mTmpList.Free;
  end;
end;

{{
Fuellt �fKundenListe� mit den Kunden aus �fVersandData.PbVersandListe� .
Jeder Kunde wird nur einmal in die Liste aufgenommen.
}
procedure TPbVersandManager.FuelleKundenListe;
var
  I: Integer;
begin
  for I := 0 to fVersandData.PbVersandListe.Count - 1 do
  begin
    if fAbbruch then
      raise EPbVersandAbbruch.Create();

    if (fVersandData.PbVersandListe[I].KundeNr > 0) then
      fKundenListe.Add(IntToStr(fVersandData.PbVersandListe[I].KundeNr));
  end; // while

  for I := 0 to fBackupVersandList.Count - 1 do
  begin
    if fAbbruch then
      raise EPbVersandAbbruch.Create();

    if (fBackupVersandList[I].KundeNr > 0) then
      fKundenListe.Add(IntToStr(fBackupVersandList[I].KundeNr));
  end; // while
end;

{{
Fuellt �fBackupVersandList� mit den Versand-Daten aus der DB.
Wenn die Datensaetze im Client-Dataset fuer die Formular-Ansicht vorhanden sind, werden einige
Properties fuer den Eintrag in �fBackupVersandList� mit den entsprechenden Werten aus dem
Client-Dataset vorbelegt, sonst werden Standard-Werte verwendet.
}
procedure TPbVersandManager.FuelleVersandListe(aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aVersandListe: TPbVersandListe);
var
  mDataRowID: Integer;
  mOk: Boolean;
  mEigeneMail: Boolean;
  mVersion: TVersion;
  mTerminDatum: TDatetime;
begin
  aVersandListe.Clear;
  // Laden der Versand-Daten aus der DB
  if fPbVersandDB.LadeVersandDaten(aStatus, TADOLockType.ltReadOnly, aMitarbeiterNr) then
  begin
    fPbVersandDB.SelectQuery.First;
    while not fPbVersandDB.SelectQuery.Eof do
    begin
      // Gibt es den Datensatz im Formular-Datensatz?
      if fVersandData.mtVersandMst.Locate('Datei',VersandDatasetDB.FieldByName('NurDatei').AsString, []) then
      begin
        // Es gibt den Datensatz im Formular-Datensatz
        mDataRowID := fVersandData.mtVersandMstID.AsInteger;
        mOk := (fVersandData.mtVersandMstOk.AsInteger > 0);
        mEigeneMail := (fVersandData.mtVersandMstEigeneEmail.AsInteger > 0);
      end
      else
      begin
        // Es gibt den Datensatz nicht im Formular-Datensatz
        mDataRowID := 0;
        mOk := true;
        mEigeneMail := false;
      end; // else

      mVersion := TVersion.Create;
      try
        if Probedata.LadeProbenPruefauftragPI_Ulfd(fPbVersandDB.SelectQuery.FieldByName('PI').AsString,
                                                   fPbVersandDB.SelectQuery.FieldByName('Ulfd').AsInteger)
        then mTerminDatum := TConvertDatum.StaticIntDateToDateTime(TConvertDatum.Static_DbDateStrToInt(Probedata.qrProbePruefauftrag.FieldByName('TerminDat').AsString))
        else mTerminDatum := 0;

        mVersion.PbVersion := TPbVersand.StaticGetVersion(VersandDatasetDB.FieldByName('PB').AsString);
        // In "aVersandListe" eintragen
        aVersandListe.Add(
          TPbVersand.Create(
              fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString,
              fPbVersandDB.SelectQuery.FieldByName('PB').AsString,
              fPbVersandDB.SelectQuery.FieldByName('PI').AsLargeInt,
              fPbVersandDB.SelectQuery.FieldByName('AnalyseNr').AsString,
              fPbVersandDB.SelectQuery.FieldByName('AnalyseName').AsString,
              mDataRowID,
              fPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger,
              fPbVersandDB.SelectQuery.FieldByName('KundeName').AsString,
              mEigeneMail,
              TPbVersandStatus(fPbVersandDB.SelectQuery.FieldByName('Status').AsInteger),
              mOk,
              fPbVersandDB.SelectQuery.FieldByName('Ulfd').AsInteger,
              '', // Bemerkung
              '', // Bemerkung-PB-Wesen
              fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger,
              fPbVersandDB.SelectQuery.FieldByName('FileTimeStamp').AsString,
              TFormularTyp(fPbVersandDB.SelectQuery.FieldByName('FormularTyp').AsInteger),
              fPbVersandDB.Genehmigt(TPbVersand.StaticGetPB(VersandDatasetDB.FieldByName('PB').AsString),
                                                            mVersion.PbVersionInt),
              0, // PaNr
              { TODO -cVersand : Portal-Notizen }
              '', // Portal-Notizen
              mTerminDatum
              ));
      finally
        mVersion.Free;
      end;
      fPbVersandDB.SelectQuery.Next;
    end; // while
  end;
end;

function TPbVersandManager.GetDuration: string;
var
  mSek: integer;
  mMinutes: integer;
begin
  mSek := SecondsBetween(now,fGestartetWann);
  result := StrPadLeft(IntToStr(mSek div 60),2,'0') + ':' + StrPadLeft(IntToStr(mSek mod 60),2,'0');
end;

function TPbVersandManager.GetKomplettTimeInfo: string;
begin
  result := Format('Start um: %s Dauer: %s',[FormatDateTime('hh:nn:ss',GestartetWann), GetDuration]);
end;

function TPbVersandManager.GetLokalOut: string;
begin
  result := IncludeTrailingPathDelimiter(TPbVersandManager.StaticGetLocalOUT);
end;

function TPbVersandManager.GetMitInfo: Boolean;
begin
  StaticLockInfo.Acquire;
  try
    Result := fMitInfo;
  finally
    StaticLockInfo.Release;
  end;
end;

function TPbVersandManager.GetOutOrdner: string;
begin
  result := IncludeTrailingPathDelimiter(fOutOrdner);
end;

{{
GetVersandDtl is the read access method of the VersandDtl property.
}
function TPbVersandManager.GetVersandDtl: TDataSet;
begin
  result := fVersandData.mtVersandDtl;
end;

function TPbVersandManager.GetVersandListe: TPbVersandListe;
begin
  result := fVersandData.PbVersandListe;
end;

{{
GetVersandMst is the read access method of the VersandMst property.
}
function TPbVersandManager.GetVersandMst: TDataSet;
begin
  result := fVersandData.mtVersandMst;
end;

//1 Prueft, ob der Dateiname bei der Suche nach AI-Listen ignoriert wird.
function TPbVersandManager.IgnorBeiSucheAI(const aDateiname: string): Boolean;
begin
  result := not IsAI(aDateiname);
end;

{{
Delegate-Methode, die bei der Suche nach PB-PDF verwendet wird.
Wirkstofflisten und AI (Zusatz-Informationen) sind auch PDF-Dateien, die aber hier ignoriert werden m�ssen.
}
function TPbVersandManager.IgnorBeiSuchePbPDF(const aDateiname: string): Boolean;
begin
  result := IsWirkstoffliste(aDateiname) or IsAI(aDateiname);
end;

//1 Prueft, ob der Dateiname bei der Suche nach Wirkstoff-Listen ignoriert wird.
function TPbVersandManager.IgnorBeiSucheWirkstofflisten(const aDateiname: string): Boolean;
begin
  result := not IsWirkstoffliste(aDateiname);
end;

//1 Prueft, ob es ich bei dem Dateinamen um eine Wirkstoff-Liste handelt.
function TPbVersandManager.IsAI(const aDateiname: string): Boolean;
var
  mDummy, mAI, mNurDatei: string;
  mNr: Int64;
begin
  result := false;
  mNurDatei := TPath.GetFileNameWithoutExtension(aDateiname);
  // Beispiel-Dateiname -> PI2102220018-AI2102230342
  if StrSplit('-', mNurDatei, mDummy, mAI) then
  begin
    // Pruefen, ob im AI-Teil die 10-Stellige PB-Nr. vorhanden ist.
    mAI := StrAfter('AI', mAI);
    mAI := Copy(mAI, 1, 10);
    result := TryStrToInt64(mAI, mNr);
  end;
end;

function TPbVersandManager.IsDateiInListe(const aDatei: string): Boolean;
var
  mFindList: TPbVersandListe;
  mPbVersand: TPbVersand;
begin
  mFindList := TPbVersandListe.Create;
  try
    mFindList.Clear;
    result := fVersandData.PbVersandListe.FindDatei(TPath.GetFileName(aDatei),mFindList)
              or fBackupVersandList.FindDatei(TPath.GetFileName(aDatei),mFindList);
  finally
    mFindList.Free;
  end;
end;

function TPbVersandManager.IsPbInListe(aPbListe: TStringList): Boolean;
var
  mFindList: TPbVersandListe;
  mPbVersand: TPbVersand;
  I: Integer;
begin
  result := false;
  mFindList := TPbVersandListe.Create;
  try
    mFindList.Clear;
    for I := 0 to aPbListe.Count - 1 do
    begin
      if fVersandData.PbVersandListe.FindPB(aPbListe[I], mFindList)
      or fBackupVersandList.FindPB(aPbListe[I], mFindList)
      then begin
        result := true;
        exit;
      end; // if
    end; // for
  finally
    mFindList.Free;
  end;
end;

function TPbVersandManager.IsPbPDF(const aDatei: string): Boolean;
begin
  result := not IgnorBeiSuchePbPDF(aDatei)
            and not (SameText(TPath.GetExtension(aDatei),'.' + cExelExtension))
            and not (SameText(TPath.GetExtension(aDatei),'.XML'))
            and not (SameText(TPath.GetExtension(aDatei),'.XMLS'));
end;

//1 Laden des E-Mail-Templates je nach Sprache.
function TPbVersandManager.IsWirkstoffliste(const aDateiname: string): Boolean;
var
  s: string;
begin
  s := StrUpper(aDateiname);
  result :=   (StrFind(StrUpper(cWirkstoffDateinameTeilEN), s) > 0)
            or(StrFind(StrUpper(cWirkstoffDateinameTeilDE), s) > 0);
end;

function TPbVersandManager.KopiereInLokalOutOrdner(const aDatei: string): string;
begin
  result := KopiereInOutOrdnerPrim(aDatei, LokalOut);
end;

function TPbVersandManager.KopiereInOutOrdner(const aDatei: string): string;
begin
  result := KopiereInOutOrdnerPrim(aDatei, OutOrdner);
end;

function TPbVersandManager.KopiereInOutOrdnerPrim(const aDatei, aOutOrdner: string): string;
var
  mNurDatei,
  mNurOrdner: string;
begin
  mNurDatei := TPath.GetFileName(aDatei);
  mNurOrdner := ExtractFilePath(aDatei);
  result := aOutOrdner + mNurDatei;

  if not SameText(mNurOrdner, LokalOut)
  then CopyFile(PChar(aDatei), PChar(result), false);

  if not SameText(mNurOrdner, OutOrdner)
  then CopyFile(PChar(aDatei), PChar(result), false);
end;

function TPbVersandManager.LadeEmailAdressen(aKundeNr: Integer; aEmailAdressen: TStringList): Boolean;
  var
    mKunde: TKunde;
    mLadisKunde: KundenType;
    I: Integer;
    mTmpListe: TStringList;
    s: string;
begin
    aEmailAdressen.Clear;
    mKunde := TKunde.CreateSimple;
    mTmpListe := TStringList.Create;
    try
      if mKunde.LoadKunde(aKundeNr) then
      begin
        mLadisKunde := mKunde.LadisKunde;
        GetStlFromBuffer(mLadisKunde.BerichtPdfEmail,Sizeof(mLadisKunde.BerichtPdfEmail), mTmpListe);
        if not TEmail.StaticExtractEmailAdressen(mTmpListe.Text, aEmailAdressen)
        then TEmail.StaticExtractEmailAdressen(Strip(mLadisKunde.eMail),aEmailAdressen);
      end;
    finally
      mTmpListe.Free;
      mKunde.Free;
    end;
end;

//1 Laden des E-Mail-Templates je nach Sprache.
function TPbVersandManager.LadeEmailTemplate(aRemoveTags: array of string; aSprache: TSprache): string;
  var
    mEmailDB: TEmailDB;
    I: Integer;
    mTemplate: TStringList;
begin
  result := '';
  mTemplate := TStringList.Create;
  try
    if (aSprache = TSprache.Deutsch)
    then begin
      if not FileExists(EmailTemplateDE)
      then exit;

      mTemplate.LoadFromFile(EmailTemplateDE);
    end
    else begin
      if not FileExists(EmailTemplateEN)
      then exit;

      mTemplate.LoadFromFile(EmailTemplateEN);
    end;

    result := TString.StaticUmlautHTML(mTemplate.Text);
    for I := 0 to Length(aRemoveTags) - 1 do
    begin
      // Beginn-Tag entfernen
      result := StringReplace(result, '<' + aRemoveTags[I] + '>', '', [rfIgnoreCase]);
      // End-Tag entfernen
      result := StringReplace(result, '</' + aRemoveTags[I] + '>', '', [rfIgnoreCase]);
    end; // for
  finally
    mTemplate.Free;
  end;
end;

procedure TPbVersandManager.LadeMitarbeiter(aDatasource: TDatasource);
begin
    fPbVersandDB.LadeMitarbeiter([TPbVersandStatus.pbvsVersendet]);
    aDatasource.Dataset := fPbVersandDB.MitarbeitQuery;
end;

//1 Laedt die Versand-Daten aus der DB und kopiert sie in das Client-Dataset fuer die Formular-Ansicht.
function TPbVersandManager.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aLockType: TADOLockType; aMitarbeiterNr: Array of Integer): Boolean;
begin
  fVersandData.mtAbschluss.EmptyDataSet;
  result := false;
  if fPbVersandDB.LadeVersandDaten(aPbVersandStatus, aLockType, aMitarbeiterNr)
  then begin
    result := true;
    fPbVersandDB.SelectQuery.First;
    while not fPbVersandDB.SelectQuery.Eof
    do begin
      try
        if fVersandData.mtAbschluss.Locate('PB',fPbVersandDB.SelectQuery.FieldByName('PB').AsString, [])
        then continue;

        fVersandData.mtAbschluss.Insert();
        fVersandData.mtAbschluss['PI'] := fPbVersandDB.SelectQuery.FieldByName('PI').AsLargeInt;
        fVersandData.mtAbschluss['KundeNr'] := fPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger;
        fVersandData.mtAbschluss['KundeName'] := fPbVersandDB.SelectQuery.FieldByName('KundeName').AsString;
        fVersandData.mtAbschluss['PB'] := fPbVersandDB.SelectQuery.FieldByName('PB').AsString;
        fVersandData.mtAbschluss['Status'] := fPbVersandDB.SelectQuery.FieldByName('Status').AsInteger;
        fVersandData.mtAbschluss['MitarbeiterNr'] := fPbVersandDB.SelectQuery.FieldByName('MitarbeiterNr').AsInteger;
        fVersandData.mtAbschluss['Vorname'] := fPbVersandDB.SelectQuery.FieldByName('Vorname').AsString;
        fVersandData.mtAbschluss['Nachname'] := fPbVersandDB.SelectQuery.FieldByName('Nachname').AsString;
        fVersandData.mtAbschluss['NurDatei'] := fPbVersandDB.SelectQuery.FieldByName('NurDatei').AsString;
        fVersandData.mtAbschluss.Post;
      finally
        fPbVersandDB.SelectQuery.Next;
      end;
    end; // while
  end; // iif
end;

{{
�XML-, EXCEL-, AI-Dateien usw. sind Dateien, die zu einem PB-PDF geh�ren.
Waisen sind Dateien, deren PB-PDF nicht gefunden wird.
Diese Routine sucht in den DB-Daten nach solchen Waisen und l�scht sie.
}
procedure TPbVersandManager.LoescheWaisen;
var
  I: Integer;
  mWaisenListe : TIntegerList;
  mPtrPbVersand: TPbVersand;
  mIsWaise: Boolean;
  mVersandListe: TPbVersandListe;
begin
  mVersandListe := TPbVersandListe.Create;
  mWaisenListe := TIntegerList.Create;
  try
    FuelleVersandListe([pbvsNeu, pbvsNeuOhneDatei, pbvsFertigFuerVersand],[Zugriff.Nummer], mVersandListe);
    for I := 0 to mVersandListe.Count - 1
    do begin
      mPtrPbVersand := TPbVersand(mVersandListe[i]);
      // Handelt es sich um ein PB-PDF?
      if IsPbPDF(mPtrPbVersand.NurDateiname)
      // Es handelt es sich um ein PB-PDF, was kein Waise sein kann.
      // Daher sofort mit dem naechsten Eintrag weiter machen.
      then continue;

      // Die Datei ist kein PB-PDF.
      // Daher jetzt pruefen, ob es ein Waise ist.
      // Alle Datensaetze mit der PB-Nr. usw. aus der DB laden.
      if fPbVersandDB.LadeVersandDaten(mPtrPbVersand.PbMitVersion, [pbvsNeu, pbvsNeuOhneDatei, pbvsFertigFuerVersand],[Zugriff.Nummer])
      then begin
        // Normalerweise kann das Query nicht leer sein.
        // Trotzdem nochmal abfragen.
        if fPbVersandDB.SelectQuery.IsEmpty
        then continue;

        // Ohne PB-PDF sind die Zusatz-Dateien (XML,Excel...) ueberfluessig
        // und koennen aus der DB geloescht werden.
        // Jetzt im Query nach dem PB-PDF suchen.
        mIsWaise := true;
        fPbVersandDB.SelectQuery.First;
        while not fPbVersandDB.SelectQuery.Eof
        do begin
          // Das Abfrage-Query ist nicht leer.
          // Ist die Datei ein PB-PDF?
          if IsPbPDF(fPbVersandDB.SelectQuery.FieldByName('NurDatei').AsString)
          then begin
            // Die Datei ist ein PB-PDF.
            // Eine PB-Datei kann kein Waise sein!
            // Das bedeutet, fuer die Dateien, die mit der PB-Nr. aus �mPtrPbVersand.PbMitVersion�
            // geladen wurden, gibt es ein PB-PDF.
            // Somit sind sie keine Waisen!
            mIsWaise := false;
            break;
          end;//if
          fPbVersandDB.SelectQuery.Next;
        end;//while

        if mIsWaise
        then mWaisenListe.Add(fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger);
      end;//if
    end;//for

    for I := 0 to mWaisenListe.Count-1
    do fPbVersandDB.DeleteDbEntry(mWaisenListe[i]);
  finally
    mWaisenListe.Free;
    mVersandListe.Free;
  end;
end;

procedure TPbVersandManager.MoveFileWithLock(const aQuellDateiname, aZielDateiName: string; aReplace: Boolean = true);
begin
  StaticLockFile.Acquire;
  try
    FileMove(aQuellDateiname, aZielDateiName, aReplace);
  finally
    StaticLockFile.Release;
  end;
end;

procedure TPbVersandManager.onAlleNichtPruefen(aSender: TObject);
begin
  fPB_NichtmehrPruefenListe.Clear;
  fFehlerForm.SetAlleOk(false);
end;

procedure TPbVersandManager.onAlleNochmalPruefen(aSender: TObject);
var
  mVersandCheck: TVersandCheck;
begin
  Application.ProcessMessages;
  fPB_NichtmehrPruefenListe.Clear;
  { TODO -ccOnShowPbVersandFehler : cOnShowPbVersandFehler }
  PostMessage(MsgWin,
              cOnPruefePB,
              0,
              0);
end;

procedure TPbVersandManager.onAllePruefenClick(aSender: TObject);
var
  mID : integer;
begin
  if fFehlerForm.grdFehler.DataSource.DataSet.IsEmpty
  then exit;

  fFehlerForm.SetAlleOk(true);
  fFehlerForm.srcFehler.DataSet.DisableControls;
  try
    fPB_NichtmehrPruefenListe.Clear;
    mID := fFehlerForm.srcFehler.DataSet.FieldByName('ID').AsInteger;
    fFehlerForm.srcFehler.DataSet.First;
    while not fFehlerForm.srcFehler.DataSet.Eof
    do begin
      fPB_NichtmehrPruefenListe.Add(fFehlerForm.srcFehler.DataSet.FieldByName('PB').AsString);
      fFehlerForm.srcFehler.DataSet.Next
    end;//while
    fFehlerForm.srcFehler.DataSet.Locate('ID',mID,[]);
  finally
    fFehlerForm.srcFehler.DataSet.EnableControls;
  end;
end;

procedure TPbVersandManager.onDestroyFehlerForm(aSender: TObject);
begin
  fFehlerForm := nil;
end;

procedure TPbVersandManager.onExtrax01(aSender: TObject);
begin
  if fFehlerForm.grdFehler.DataSource.DataSet.IsEmpty
  then exit;

  if LadisJaNein(['Datensatz wird aus den Versand-Daten gelöscht!','','Sind Sie sicher?'])
  then begin
    fPbVersandDB.UpdateVersandStatus(fFehlerForm.grdFehler.DataSource.DataSet.FieldByName('DB_ID').AsInteger, TPbVersandStatus.pbvsDeleted);
    fFehlerForm.grdFehler.DataSource.DataSet.Delete;
//    fVersandData.mtVersandMst.EmptyDataSet;
//    fVersandData.mtVersandDtl.EmptyDataSet;
    FuelleVersandListe([TPbVersandStatus.pbvsNeu,TPbVersandStatus.pbvsVersendet], [Zugriff.Nummer], VersandListe);
    if (MsgWin > 0)
    then PostMessage(MsgWin, cOnCheckVersandFormData, 0, 0);
  end;//if
end;

procedure TPbVersandManager.onFehlerGridUpdateData(aSender: TObject);
var
  mIndex : integer;
begin
  if (TJvDatasource(aSender).DataSet.FieldByName('OK').AsInteger > 0)
  then fPB_NichtmehrPruefenListe.Add(TJvDatasource(aSender).DataSet.FieldByName('PB').AsString)
  else begin
    mIndex := fPB_NichtmehrPruefenListe.IndexOf(TJvDatasource(aSender).DataSet.FieldByName('PB').AsString);
    if (mIndex > -1)
    then fPB_NichtmehrPruefenListe.Delete(mIndex);
  end;
end;

procedure TPbVersandManager.onInfoTimer(sender: TObject);
begin
  SendMessage(Application.MainFormHandle, cOnPbVersandInfo, Integer(PChar(KomplettTimeInfo)), 0);
end;

{{
procedure OnMailClose.
Sender, Cancel.
}
procedure TPbVersandManager.OnMailClose(Sender: TObject; var Cancel: WordBool);
var
  mPtrMailItem: TMailItem;
begin
  mPtrMailItem := TMailItem(Sender);
//  MailList.Remove(mPtrMailItem);
  mPtrMailItem.Free;

//  if(MailList.Count > 0)
//  then MailList[0].Display(false);
end;

procedure TPbVersandManager.OnMailSend(Sender: TObject; var Cancel: WordBool);
var
  mMailItem: TMailItem;
begin
    if (Sender is TMailItem) then
    begin
      mMailItem := TMailItem(Sender);
      // Handler abschalten!
      mMailItem.OnWrite := nil;
//      Application.ProcessMessages;
      try
        try
          SetzeStatusAfterSent(TStringList(mMailItem.Tag));
        except
          on E:  SysUtils.Exception
          do begin
           LadisMessage('TPbVersandManager.OnMailSend -> SetzeStatusAfterSent'+ #13#10 + E.Message);
          end;
        end;

        try
          SetzeVersandStatus(TStringList(mMailItem.Tag),TPbVersandStatus.pbvsVersendet);
        except
          on E:  SysUtils.Exception
          do begin
           LadisMessage('TPbVersandManager.OnMailSend -> SetzeVersandStatus'+ #13#10 + E.Message);
          end;
        end;

        try
          DoPB_PDF(TStringList(mMailItem.Tag));
        except
          on E:  SysUtils.Exception
          do begin
           LadisMessage('TPbVersandManager.OnMailSend -> DoPB_PDF'+ #13#10 + E.Message);
          end;
        end;

        try
          DoHoneytrace(TStringList(mMailItem.Tag));
        except
          on E:  SysUtils.Exception
          do begin
           LadisMessage('TPbVersandManager.OnMailSend -> DoHoneytrace'+ #13#10 + E.Message);
          end;
        end;
      except
        on E:  SysUtils.Exception
        do begin
         LadisMessage('TPbVersandManager.OnMailSend'+ #13#10 + E.Message + #13#10 + cMeldenBeiIT);
        end;
      end;
      //Abschliessen(MsgWin,TStringList(mMailItem.Tag));
    end;
end;

{{
Es gibt zwei Situationen, in denen die Mail gespeichert wird.

1.
Der Anwender will die Mail speichern, um sie spaeter zu versenden.
Das wird nicht zugelassen.
Er muss sich entscheiden, ob er versenden oder abbrechen will.

2.
Der Anwender hat sich fuer den Versand entschieden.
In dem Fall speichert Outlook automatisch und das Speichern ist in Ordnung.
Dieser Handler wird abgeschaltet. Siehe �OnMailSend�.
}
procedure TPbVersandManager.OnMailWrite(Sender: TObject; var Cancel: WordBool);
begin
    Cancel := true;
    LadisMessage('Diese Mail kann nicht gespeichert werden!');
end;

procedure TPbVersandManager.onOeffnePB_PDF_Click(aSender: TObject);
begin
  if(fFehlerForm.srcFehler.DataSet.IsEmpty)
  then begin
    LadisMessage('Keine Daten!');
    exit;
  end; //if

  ShowDoc(fFehlerForm, LokalOut, fFehlerForm.srcFehler.DataSet.FieldByName('NurDateinamePB_PDF').AsString);
end;

{{
Zusammenstellen der Versand-Dateien.
Zunaechst im Verzeichnis �aOrdner� nach PB-PDF suchen.
Normalerweise sollte das der OUT-Ordner des aktuellen Ladis-Benutzers sein.
Aus den gefundenen Dateien werden Daten wie PB, PI, Analyse und Kunde extrahiert.
Jetzt werden zusaetzliche Dateien ermittelt.
Als erstes sind das Wirkstoff-Dateien, nach denen im gleichen Ordner gesucht wird.
Die PB und PI werden aus dem Dateinamen ermittelt.
Ebenfalls im gleichen Ordner erfolgt die Suche nach AI-Dateien.
Auch hier muessen PB und PI im Dateinamen zu finden sein.
Dann wird nach XML- und Excel-Dateien in den entsprechenden Kunden-Ordnern gesucht.
Diese befinden sich im Ladis-Verzeichnis �..\XMLS\NACH_KUNDEN\KXXXXX�.
Da dies zusaetzliche Dateien zu PB-PDF sind, werden nur die beruecksichtigt, die einen PB-Eintrag besitzen, der vorher in einer der PB-PDF-Dateien gefunden wurde.
Abschlie�end werden die Daten fuer die Ansicht im Versand-Formular in Client-Datasets uebertragen.
Zentrale Routinen sind �ErstelleDateiListe�, �ExtractDateien� und �DateiExtractPB�, die jeweils mit
verschiedenen Delegate-Methoden aufgerufen werden. �ExtractDateien� ruft diese allerdings nicht auf,
sondern gibt sie nur weiter.
}
procedure TPbVersandManager.OrdnerDurchsuchen(const aOrdner: string; aMitInfo: Boolean = false);
var
  s,mSuchOrdner: string;
  mDateiListe: TStringList;
  mInfoListe: TStringList;
  mOrgFilteredMst: Boolean;
  mOrgFilteredDtl: Boolean;
begin
  // Wird der Ordner schon durchsucht?
  if (WaitForSingleObject(fDurchsuchenLaeuftEvent, 500) <> WAIT_OBJECT_0)
  // Der Ordner wird schon durchsucht.
  then exit;

  try
    StaticLockDurchsuchen.Enter;
    try
      // Damit gewartet wird, bis das Durchsuchen des Ordners fertig ist.
      ResetEvent(fDurchsuchenLaeuftEvent);
    finally
      StaticLockDurchsuchen.Release;
    end;

    fGestartetWann := now;
    fInfoTimer.Enabled := true;

    if (Trim(OutOrdner) = '')
    then OutOrdner := aOrdner;

    fMitInfo := aMitInfo;
    fAbbruch := false;
    mSuchOrdner := PrepOrdner(aOrdner);
    mOrgFilteredMst := fVersandData.mtVersandMst.Filtered;
    fVersandData.mtVersandMst.Filtered := false;
    mOrgFilteredDtl := fVersandData.mtVersandDtl.Filtered;
    fVersandData.mtVersandDtl.Filtered := false;
    fVersandData.mtVersandMst.DisableControls;
    fVersandData.mtVersandDtl.DisableControls;
    mDateiListe := TStringList.Create;
    mInfoListe := TStringList.Create;
    try
      try
        fPbVersandDB.CleanUp;
        CheckDateien(Zugriff.Nummer);
        // Ausfuehren bevor mtVersandMst und mtVersandDtl geleert werden.
        FuelleVersandListe([pbvsNeu,pbvsNeuOhneDatei, pbvsVersendet], [Zugriff.Nummer],fBackupVersandList);
        // Versand-Tabellen leeren
        fVersandData.mtVersandMst.EmptyDataSet;
        fVersandData.mtVersandDtl.EmptyDataSet;
        // Versandliste leeren
        fVersandData.PbVersandListe.Clear;
        // Kundenliste leeren
        fKundenListe.Clear;
        try
          // PB-PDF-Dateien immmer zuerst suchen.
          // Normalerweise wird im OUT-Ordner des angemeldeten Ladis-Benutzers gesucht.
          // Durchsuchen des Ordners �mSuchOrdner� nach Dateien des Typs �PDF�.
          // In �mDateiListe� wird das Gefundene zurueckgegeben.
          // Jede Datei wird nur einmal in die Liste aufgenommen.
          ErstelleDateiListe(mSuchOrdner,
                             '*',
                             'PDF',
                             mDateiListe,
                             IgnorBeiSuchePbPDF);
          ExtractDateien(mSuchOrdner,
                         mDateiListe,
                         ExtractPBundPIausPDF,
                         mInfoListe,
                         TFormularTyp.ftPruefberichtPDF);
          // Kundenliste fuellen.
          FuelleKundenListe;
          // Wirkstofflisten suchen
          SucheWirkstoffDateien(mSuchOrdner, mInfoListe);
          // AI suchen
          SucheAI_Dateien(mSuchOrdner, mInfoListe);
          // XML-Dateien suchen
          SucheXmlDateien(mInfoListe);
          // Excel-Dateien suchen
          SucheExcelDateien(mInfoListe);
          // CSV-Dateien suchen
          SucheCsvDateien(mInfoListe);
          // Pollen-CSV-Dateien suchen
          SuchePolleCsvDateien(mInfoListe);
          // MS: 24.10.2024
          // Die Honeytrace-Json-Daten werden nicht per Mail versendet
          // Honeytrace-Dateien suchen
//          SucheHoneytraceDateien(mInfoListe);
          //DB-Einträge für die Bruker-Dateien werden beim Erzeugen des PDFs erstellt.
          //Siehe Probe2.pas -> CheckBruker
          EvalVersion;
          // Aufbereiten der Daten fuer die Ans�cht im Versand-Formular
          PruefeStatus([TPbVersandStatus.pbvsNeu,TPbVersandStatus.pbvsVersendet,TPbVersandStatus.pbvsAbgeschlossen]);
        finally
          CheckDbEintraege;
          CheckDateien(Zugriff.Nummer);
          CleanLokalOut;
          fPbVersandDB.CleanUp;
//        fPbVersandDB.CleanUp(Zugriff.Nummer);
        end;
      finally
        mInfoListe.Free;
        fVersandData.mtVersandMst.First;
        fVersandData.mtVersandDtl.EnableControls;
        fVersandData.mtVersandMst.EnableControls;
        fVersandData.mtVersandMst.Filtered := mOrgFilteredMst;
        fVersandData.mtVersandDtl.Filtered := mOrgFilteredDtl;
      end;
    finally
      mDateiListe.Free;
      LoescheWaisen;
      FuelleVersandListe([TPbVersandStatus.pbvsNeu,TPbVersandStatus.pbvsVersendet], [Zugriff.Nummer], VersandListe);
    end;
  finally
    StaticLockDurchsuchen.Enter;
    try
      // Das Ausfuehren dieser Routine wieder zulassen.
      SetEvent(fDurchsuchenLaeuftEvent);
    finally
      StaticLockDurchsuchen.Release;
    end;
    fInfoTimer.Enabled := false;
    Application.ProcessMessages;
    s := 'Durchsuchen des OUT-Ordners abgeschlossen um ' + FormatDateTime('hh:nn:ss',now);
    SendMessage(Application.MainFormHandle, cOnPbVersandInfo, Integer(PChar(s)), Integer(True));
  end;

  if (MsgWin > 0)
  then PostMessage(MsgWin, cOnCheckVersandFormData, 0, 0);
end;

procedure TPbVersandManager.PI_Loeschen(aPI: Int64; aMitarbeiterNr: Integer);
begin
  fPbVersandDB.DeleteDbEntry(aPI,aMitarbeiterNr);
end;

procedure TPbVersandManager.PrepAbschlussDaten(aStatus: TPbVersandStatus; aCheckGenehmigt: Boolean = false);
var
  mBm: TBookmark;
  I: Integer;
  mMitarbeiterNr: Array of Integer;
  mSuchListe: TPbVersandListe;
  mPbVersand: TPbVersand;
  mFilter: TStringList;
  s: string;
  mVersion: TVersion;
  mOk: Boolean;
begin
    VersandDatasetDB.Close;
    SetLength(mMitarbeiterNr, Self.AbschlussMitarbeiterNr.Count);

    for I := 0 to Self.AbschlussMitarbeiterNr.Count - 1
    do mMitarbeiterNr[I] := StrToInt(Self.AbschlussMitarbeiterNr[I]);

    // Lade alle Daten mit dem Status �aStatus� und den Mitarbeiter-Nummern im Array �mMitarbeiterNr�
    LadeVersandDaten(aStatus, TADOLockType.ltOptimistic, mMitarbeiterNr);
    mOk := not VersandDatasetDB.IsEmpty;

    if not mOk
    or (aStatus <> TPbVersandStatus.pbvsNeu)
    then exit;

    mBm := VersandMst.Bookmark;
    VersandMst.DisableControls;
    VersandDtl.DisableControls;
    mFilter := TStringList.Create;
    mSuchListe := TPbVersandListe.Create;
    try
      fVersandData.PbVersandListe.SortDatei;
      VersandMst.First;
      while not VersandMst.Eof
      do begin
        try
          if (VersandMst.FieldByName('OK').AsInteger = 1)
          then mFilter.Add(VersandMst.FieldByName('NurDateiname').AsString);

          if (VersandMst.FieldByName('OK').AsInteger = 0)
          or (TPbVersandStatus(VersandMst.FieldByName('VersandStatus').AsInteger) <> aStatus)
          // Jede Datei nur einmal in das Dataset aufnehmen
          or VersandDatasetDB.Locate('NurDatei',VersandMst.FieldByName('NurDateiname').AsString, [])
          then continue;

          // mSuchListe.Clear;
          // fVersandData.PbVersandListe.FindDatei(VersandMst.FieldByName('Datei').AsString,
          // mSuchListe,
          // true // Liste ist weiter oben schon nach Datei sortiert
          // );
          //
          // for I := 0 to mSuchListe.Count-1 do
          // begin
          // mPbVersand := TPbVersand(mSuchListe[i]);
          // VersandDatasetDB.Insert();
          // VersandDatasetDB.FieldByName('DateiName').AsString := Copy(VersandMst.FieldByName('Datei').AsString,1,255);
          // VersandDatasetDB.FieldByName('NurDatei').AsString := TPath.GetFileName(VersandMst.FieldByName('Datei').AsString);
          // VersandDatasetDB.FieldByName('DateiPfad').AsString := ExpandUNCFileName(IncludeTrailingPathDelimiter(TPath.GetDirectoryName(VersandMst.FieldByName('Datei').AsString)));
          // VersandDatasetDB.FieldByName('FileTimeStamp').AsDateTime := mPbVersand.FileTimeStamp;
          // VersandDatasetDB['Status'] := Integer(TPbVersandStatus.pbvsNeu);
          // VersandDatasetDB['KundeNr'] := VersandMst.FieldByName('KundeNr').Value;
          // VersandDatasetDB['KundeName'] := VersandMst.FieldByName('KundeName').Value;
          // VersandDatasetDB['PB'] := mPbVersand.PbMitVersion;
          // VersandDatasetDB['PI'] := mPbVersand.PI;
          // VersandDatasetDB['AnalyseNr'] := mPbVersand.Analyse;
          // VersandDatasetDB['AnalyseName'] := mPbVersand.AnalyseName;
          // VersandDatasetDB['MitarbeiterNr'] := Zugriff.Nummer;
          // // Daten werden noch nicht in die DB geschrieben. (Cached-Update-Modus)
          // VersandDatasetDB.Post();
          // end; //for
        finally
          VersandMst.Next;
        end;
      end;

      s := '';
      for I := 0 to mFilter.Count - 1 do
      begin
        s := s + Format('(NurDatei = %s)', [StrSingleQuote(mFilter[I])]);
        if (I < mFilter.Count - 1)
        then s := s + ' or ';
      end;
      VersandDatasetDB.Filtered := false;
      VersandDatasetDB.Filter := s;
      VersandDatasetDB.Filtered := true;

      VersandDatasetDB.First;
      if VersandMst.BookmarkValid(mBm)
      then VersandMst.GotoBookmark(mBm);
    finally
      mFilter.Free;
      mSuchListe.Free;
      VersandDtl.EnableControls;
      VersandMst.EnableControls;
      VersandMst.FreeBookmark(mBm);
    end;
end;

{{
Prueft, ob der OUT-Ordner gesetzt ist und, wenn ja, ob er existiert.
}
function TPbVersandManager.PrepOrdner(const aOrdner: string): string;
begin
    result := Trim(aOrdner);

    if (Trim(result) = '') then
      raise EPbVersandManager.Create('OUT-Ordner ist nicht gesetzt!');

    if not DirectoryExists(result) then
      raise EPbVersandManager.CreateFmt('OUT-Ordner "%s" nicht gefunden!',
        [result]);

    if (result <> '') then
      result := IncludeTrailingBackslash(result)
    else
      result := '';
end;

{{
procedure ProcessScanPI.
aOrdner, aPI, aSofortScan, aInfoListe.
}
procedure TPbVersandManager.ProcessScanPI(const aOrdner: string; aPI: LongWord; aInfoListe: TStringList = nil);
  var
    mDateiListe: TStringList;
    I: Integer;
    j: Integer;
    mOrgAfterPost: TDataSetNotifyEvent;
begin
    if not fProbe.LoadProbe(IntToStr(aPI)) then
      raise EPbVersandManager.CreateFmt('Konnte PI "%d" nicht finden!', [aPI]);

    mOrgAfterPost := fVersandData.mtVersandMst.AfterPost;
    mDateiListe := TStringList.Create();
    try
      if fVersandData.mtVersandMst.State in [dsInsert, dsEdit] then
        fVersandData.mtVersandMst.Post;

      // AfterPost abschalten, da sonst beim Ausfuehren von EmptyDataset die Versand-Daten aus Kundenliste verloren gehen.
      fVersandData.mtVersandMst.AfterPost := nil;
      fVersandData.mtVersandMst.DisableControls;
      fVersandData.mtVersandDtl.DisableControls;
      fVersandData.mtVersandMst.EmptyDataSet;
      fVersandData.mtVersandDtl.EmptyDataSet;
      // PB-PDF Dateien, in deren Namen die PI vorkommt, in "mDateiliste" sammeln.
      SuchePiDateien(aOrdner, aPI, mDateiListe, aInfoListe,TArray<String>.Create(cWirkstoffDateinameTeilEN,cWirkstoffDateinameTeilDE));
      // Wurde entsprechende Dateien gefunden?
      if (mDateiListe.Count = 0) then
        // Es wurden keine entsprechende Dateien gefunden.
        exit;

      // Es wurden entsprechende Dateien gefunden.
      // Daten aus PB-PDF extrahieren
      // Dazu Delegaten "ExtractPBundPIausPDF" uebergeben.
      ExtractDateien(aOrdner,
                     mDateiListe,
                     ExtractPBundPIausPDF,
                     aInfoListe,
                     TFormularTyp.ftPruefberichtPDF);

      FuelleKundenListe;
      // Nach XML-PB-Daten suchen
      SucheXmlDateien(aInfoListe);
      // Nach Excel-PB-Daten suchen
      SucheExcelDateien(aInfoListe);
    finally
      mDateiListe.Free;
      fVersandData.mtVersandMst.EnableControls;
      fVersandData.mtVersandDtl.EnableControls;
      // Versand-Daten aus Kundenliste in die Client-Datasets eintragen.
      fVersandData.VersandListeToDataset;
      // Afterpost wieder anschalten.
      fVersandData.mtVersandMst.AfterPost := mOrgAfterPost;
      // PruefeStatus(TPbVersandStatus.pbvsAbgeschlossen);
      PruefeStatus([TPbVersandStatus.pbvsNeu,
                    TPbVersandStatus.pbvsVersendet,
                    TPbVersandStatus.pbvsAbgeschlossen]);
    end;
end;

//1 Pr�ft, ob der Archiv-Ordner vorhanden bzw. gesetzt ist
function TPbVersandManager.PruefeArchivOrdner: Boolean;
  var
    mDummy: string;
begin
    result := false;
    try
      result := PruefeArchivOrdner(mDummy);
    except
      on E: EPbVersandManager do
        LadisMessage(E.Message);

      on E: SysUtils.Exception do
        raise SysUtils.Exception.Create(E.Message);
    end;
end;

//1 Pr�ft, ob der Archiv-Ordner vorhanden bzw. gesetzt ist
function TPbVersandManager.PruefeArchivOrdner(out aArchivOrdner: string): Boolean;
begin
    result := false;

    aArchivOrdner := Self.ArchivOrdner;
    if (Trim(aArchivOrdner) = '')
    then raise EPbVersandManager.Create('Archiv-Ordner ist nicht gesetzt!');

    if not DirectoryExists(aArchivOrdner)
    then raise EPbVersandManager.CreateFmt('Archiv-Ordner "%s" existiert nicht!',[aArchivOrdner]);

    result := true;
end;

procedure TPbVersandManager.PruefeDateiGenehmigungen(aDateiDataset, aAnalyseDataset: TDataset; aShowFehlerForm: Boolean);
var
  mAlleGenehmigtInDatei: Boolean;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
  mVersandCheckList: TVersandCheckList;
  mOk: Boolean;
  mVersion: TVersion;
  mNotizVorhanden: Boolean;
  mSuchList: TPbVersandListe;
  i,mIndex: integer;
begin
  mOk := True;
  mNotizVorhanden := false;
  mProbe := TProbe.Create();
  mVersion:= TVersion.Create;
  mVersandCheckList:= TVersandCheckList.Create;
  mSuchList:= TPbVersandListe.Create;
  VersandListe.SortPI_Ulfd;
  try
    mAlleGenehmigtInDatei := false;
    aAnalyseDataset.First;
    if not PruefeGenehmigungen(aAnalyseDataset,
                                     // TCheckEinenVersandFn
                               function(aProbe: TProbe; aVersandCheck: TVersandCheck; const aPbNrText:string):Boolean
                               begin
                                 result := CheckEinenVersand(aAnalyseDataset.FieldByname('PI').AsLargeInt,
                                                             aPbNrText,
                                                             aAnalyseDataset.FieldByname('PB').AsString,
                                                             aAnalyseDataset.FieldByname('AnalyseNr').AsInteger,
                                                             aAnalyseDataset.FieldByname('AnalyseName').AsString,
                                                             aAnalyseDataset.FieldByname('KundeNr').AsInteger,
                                                             aAnalyseDataset.FieldByname('KundeName').AsString,
                                                             TPath.GetFileName(aAnalyseDataset.FieldByname('Datei').AsString),
                                                             aAnalyseDataset.FieldByname('ID').AsInteger,
                                                             aAnalyseDataset.FieldByname('Ulfd').AsInteger,
                                                             false, //BrukerFehlt
                                                             aProbe,
                                                             aVersandCheck
                                                             );
                               end,
                                     // TAddFehlerFn
                               procedure(aVersandFehler: IFehler; aFehlerInfo: TStringlist)
                               begin
                                  aVersandFehler.AddFehler(aAnalyseDataset.FieldByname('PI').AsLargeInt,
                                                           aAnalyseDataset.FieldByname('PB').AsString,
                                                           aAnalyseDataset.FieldByname('AnalyseNr').AsInteger,
                                                           aAnalyseDataset.FieldByname('AnalyseName').AsString,
                                                           aAnalyseDataset.FieldByname('KundeNr').AsInteger,
                                                           aAnalyseDataset.FieldByname('KundeName').AsString,
                                                           aFehlerInfo.Text,
                                                           TPath.GetFileName(aAnalyseDataset.FieldByname('Datei').AsString),
                                                           false, // Ok
                                                           aAnalyseDataset.FieldByname('ID').AsInteger,
                                                           aAnalyseDataset.FieldByname('Ulfd').AsInteger,
                                                           aVersandFehler.FehlerMemData.LocatePB(aAnalyseDataset.FieldByname('PB').AsString),
                                                           fhlGenehmigung
                                                           );
                               end,
                                     // TPruefeEineGenehmigungFn
                               function(aProbe: TProbe):Boolean
                               var
                                 mPI64: int64;
                               begin
                                 // Prüfen, ob die Genehmigungen im Portal geändert wurden.
                                 TryStrToInt64(TProbe.Static_GetPI(aProbe.LadisProbe), mPI64);
                                 result :=  ProbeManager.IstGenehmigt(mPI64,
                                                                      aAnalyseDataset.FieldByname('Ulfd').AsInteger,
                                                                      aAnalyseDataset.FieldByname('PBmitVersion').AsString);
                               end,
                               mVersandCheckList,
                                     // TSucheVersandCheckFn
                               function (aDataset: TDataset; aVersandCheckList: TVersandCheckList):TVersandCheck
                               var
                                 mFindVersandCheckList: TVersandCheckList;
                               begin
                                 mFindVersandCheckList:= TVersandCheckList.Create;
                                 try
                                   if not aVersandCheckList.FindPB(aDataset.FieldByname('PB').AsString, mFindVersandCheckList)
                                   then begin
                                     result := TVersandCheck.Create(aDataset.FieldByname('PB').AsString);
                                     aVersandCheckList.Add(result);
                                   end
                                   else result := TVersandCheck(mFindVersandCheckList[0]);
                                 finally
                                   mFindVersandCheckList.Free;
                                 end;
                               end,
                               nil, // TSucheVersandNotizenFn
                               nil // TAfterCheckAllVersandFn
                               ) // PruefeGenehmigungen
    then mOk := false
    else mAlleGenehmigtInDatei := true;

    // Die verschiedenen Bemerkungen und Notizen für den jeweiligen Datensatz aus „aAnalyseDataset“ suchen und ersetzen.
    // „aAnalyseDataset“ ist die Datenmenge, die zum Darstellen der Daten im Versand Formular verwendet wird.
    aAnalyseDataset.First;
    while not aAnalyseDataset.Eof
    do begin
      aAnalyseDataset.Edit;
      mVersion.PbVersion := aAnalyseDataset.FieldByName('PbVersion').AsString;

      if SyncData.LadePerPruefberichtNr(aAnalyseDataset.FieldByName('PB').AsLargeint,mVersion.PbVersionInt)
      then aAnalyseDataset.FieldByName('PortalBemerkung').AsString := SyncData.qrAuftraege.FieldByName('KommentareVSTool').AsString
      else aAnalyseDataset.FieldByName('PortalBemerkung').AsString := '';

      if not mNotizVorhanden
      then mNotizVorhanden := Trim(aAnalyseDataset.FieldByName('PortalBemerkung').AsString) <> '';

      if mProbe.LoadProbe(aAnalyseDataset.FieldByName('PI').AsString)
      or mProbe.LoadProbePerPB(aAnalyseDataset.FieldByName('PB').AsString)
      then begin
        mLadisProbe := mProbe.LadisProbe;
        aAnalyseDataset.FieldByName('Bemerkung').AsString :=  BemerkungFileOpen(mLadisProbe, false);

        if not mNotizVorhanden
        then mNotizVorhanden := Trim(aAnalyseDataset.FieldByName('Bemerkung').AsString) <> '';

        aAnalyseDataset.FieldByName('BemerkungPbWesen').AsString := GetStrEx(mLadisProbe.Infos, Length(mLadisProbe.Infos));

        if not mNotizVorhanden
        then mNotizVorhanden := Trim(aAnalyseDataset.FieldByName('BemerkungPbWesen').AsString) <> '';

        mSuchList.Clear;
        if VersandListe.FindPI_ULfd(aAnalyseDataset.FieldByname('PI').AsLargeInt,
                                    aAnalyseDataset.FieldByname('Ulfd').AsInteger,
                                    mSuchList)
        then begin
          for I := 0 to mSuchList.Count - 1
          do begin
            mIndex := VersandListe.IndexOf(mSuchList[i]);
            if(mIndex > -1)
            then begin
              TPbVersand(VersandListe[mIndex]).Bemerkung := Trim(aAnalyseDataset.FieldByName('Bemerkung').AsString);
              TPbVersand(VersandListe[mIndex]).BemerkungPbWesen := Trim(aAnalyseDataset.FieldByName('BemerkungPbWesen').AsString);
            end;//if
          end;//for
        end;//if
      end;//if

      aAnalyseDataset.Next;
    end;//while

    if not mOk
    and aShowFehlerForm
    then PostMessage(MsgWin,
                     cOnShowPbVersandFehler,
                     0,
                     0);
  finally
    mSuchList.Free;
    mVersion.Free;
    mVersandCheckList.Free;
    mProbe.Free;
  end;

  mNotizVorhanden := mNotizVorhanden or (Trim(aDateiDataset.FieldByName('Vereinbarungen').AsString) <> '');

  aDateiDataset.Edit;
  aDateiDataset.FieldByName('Genehmigt').AsInteger := Integer(mAlleGenehmigtInDatei);
  aDateiDataset.FieldByName('NotizVorhanden').AsInteger := Integer(mNotizVorhanden);
  aDateiDataset.Post;
end;

function TPbVersandManager.PruefeGenehmigungen(aDataset: TDataset; aCheckEinenVersandFn: TCheckEinenVersandFn; aAddFehlerFn: TAddFehlerFn; aPruefeEineGenehmigungFn: TPruefeEineGenehmigungFn; aVersandCheckList: TVersandCheckList; aSucheVersandCheckFn: TSucheVersandCheckFn; aSucheVersandNotizenFn: TSucheVersandNotizenFn; aAfterCheckAllVersandFn: TAfterCheckAllVersandFn; aClearFehler: Boolean = false): Boolean;
var
  mID, mFehlerID: Integer;
  mFehlerInfo: TStringList;
  mPbNrText: string;
  mProbe: TProbe;
  mAlleOk: Boolean;
  mPtrVersandCheck: TVersandCheck;
  mPtrPruefSatz: TPruefSatz;
  I: Integer;
  s,mPbNrAusPruefAuftrag: string;
  mLadisProbe: ProbenType;
begin
  if(aClearFehler)
  then begin
    fPbVersandFehler.Clear;
    fPB_NichtmehrPruefenListe.Clear;
  end;

  mAlleOk := true;
  mID := aDataset.FieldByName('ID').AsInteger;
  aDataset.DisableControls;
  try
    mProbe:= TProbe.Create;
    mFehlerInfo:= TStringList.Create;
    try
      aDataset.First;
      while not aDataset.Eof
      do begin
        try
          mFehlerInfo.Clear;
          mPtrVersandCheck := aSucheVersandCheckFn(aDataset,aVersandCheckList);
          // Wurde schon geprüft, ob die Probe per PB-Nr geladen werden konnte?
          // Wenn das der Fall ist, wurde auch die Genehmigung schon geprüft.
          // Daher gibt es nichts weiter zu tun.
          if (mPtrVersandCheck.VersandCheckListe.IndexOf(fhlPIperPBladen) < 0)
          then begin
            // Es wurde noch nicht geprüft, ob die Probe per PB-Nr geladen werden kann.
            mPbNrText := IntToStr(TProbenAnalyse.StaticGetPB(aDataset.FieldByname('PB').AsString));
            // Kann die Probe per PB-Nr geladen werden?
            if aCheckEinenVersandFn(mProbe, mPtrVersandCheck, mPbNrText)
            then begin
              // Die Probe konnte per PB-Nr geladen werden.
              // Vermerk für das Prüfen des Ladens per PB-Nr in Versand-Check eintragen.
              mPtrVersandCheck.VersandCheckListe.add(fhlPIperPBladen);

              // Jetzt die Genehmigung prüfen.
              try
                mPtrVersandCheck.Genehmigt := Integer(false);
                if(aPruefeEineGenehmigungFn(mProbe))
                then mPtrVersandCheck.Genehmigt := Integer(true)
                else begin
                 // Der PB ist nicht genehmigt.
                  mFehlerInfo.Add(Format('Der PB mit Nummer "%s" aus der Probe "PI%s" ist nicht genehmigt!',[mPbNrText,aDataset.FieldByname('PI').AsString]));
                  mFehlerInfo.Add('Melden Sie sich deswegen beim zuständigen Prüfleiter!');
                  aAddFehlerFn(fPbVersandFehler,mFehlerInfo);
                end;//if
              except
                on E:EGenehmigung
                do begin
                  mFehlerInfo.Add(E.Message);
                  aAddFehlerFn(fPbVersandFehler,mFehlerInfo)
                end;
              end;//except
              // Vermerk für das Prüfen der Genehmigung in Versand-Check eintragen.
              // Das ist zwar nicht nötig, aber es vervollstündigt die Information fÃ¼r den PB
              mPtrVersandCheck.VersandCheckListe.Add(fhlGenehmigung);

              // Jetzt prüfen, ob Notizen vorhanden sind
              // Für mPtrVersandCheck.VersandCheckListe ist kein Eintrag erforderlich.
              if (Assigned(aSucheVersandNotizenFn))
              then aSucheVersandNotizenFn(aDataset.FieldByname('PI').AsLargeInt,
                                          aDataset.FieldByname('Ulfd').AsLargeInt);
            end;//if
          end;//if
        finally
          if(aDataset.FindField('Genehmigt') <> nil)
          then begin
            aDataset.Edit;
            aDataset.FieldByName('Genehmigt').AsInteger := Integer(mPtrVersandCheck.Genehmigt);

            if(aDataset.FindField('GenehmigtImg') <> nil)
            then SetGenehmigtAnalyseDatasetPrim(aDataset.FieldByName('Genehmigt').AsInteger);

            if(aDataset.State in [dsInsert,dsEdit])
            then aDataset.Post;
          end;//if

          mAlleOk := mAlleOk and Boolean(mPtrVersandCheck.Genehmigt);
          aDataset.Next;
        end;
      end;//while
    finally
      aDataset.EnableControls;
      aDataset.Locate('ID',mID,[]);
    end;
  finally
    mProbe.Free;
    mFehlerInfo.Free;
  end;
  result := mAlleOk;
end;

{{
Es kommt vor, dass die Anwender den PB drucken und spaeter
die Ladis-Funktion "PB auf anderen Kundne drucken" ausfuehren.
Dann muessen die DB-Eintreage und die Dateien in den OUT- und
Kunden-Ordnern geloescht werden.

Die Routine prueft Kunden-Nummern.
Wenn sie nicht gleich sind, wird ein Eintrag die Liste "aDeleteData" erzeugt.
}
procedure TPbVersandManager.PruefeKundenAenderung(aDeleteData: TPbVersandListe; aNeuKundeNr, aAltKundeNr: Integer; const aPbNr: string; out oKundeNr: Integer; aVersandListe: TPbVersandListe);
var
  mFindListe : TPbVersandListe;
  I: Integer;
begin
  oKundeNr := aAltKundeNr;

  if(aNeuKundeNr <= 0)
  then exit;

  if(aNeuKundeNr <> aAltKundeNr)
  then begin
    mFindListe := TPbVersandListe.Create;
    try
      // Die Kunden-Nr. sind ungleich.
      oKundeNr := aNeuKundeNr;
      exit;
      if aVersandListe.FindKundeNr(aAltKundeNr,mFindListe)
      then begin
        for I := 0 to mFindListe.Count-1
        do begin
          if(TPbVersand(mFindListe[i]).PbMitVersion <> aPbNr)
          then exit;
        end;//for
      end;//if
      // Das bedeutet, Daten mit der alten Kunden-Nr. und der PB-Nr muessen geloescht werden.
      // Daher sind fuer die Loeschliste nur die Kunden-Nr. und die PB-Nr, relevant.
      aDeleteData.Add(
        TPbVersand.Create('',
                          aPbNr,
                          0, // PI
                          '', // mAnalyse.LadisAnalyse.Nummer,
                          '', // Strip(mAnalyse.LadisAnalyse.Oberbegriff),
                          0, // DatasetRowID
                          aAltKundeNr, // mKunde.LadisKunde.Nummer,
                          '', // Strip(mKunde.LadisKunde.Firma),
                          false, // EigeneMail
                          TPbVersandStatus.pbvsNeu,
                          true, // aOk,
                          0, // mPruefSatz.LadisPruefsatz.ULfd,
                          '', // mBemerkungPI.Text,
                          '', // BemerkungFileOpen(mLadisProbe, false)
                          0, // DbID
                          '', // Timestamp
                          TFormularTyp.ftUnbestimmt,
                          false,
                          0, // PaNr
                          '', // Portal-Notizen
                          0 // Termindatum
                          ));
    finally
      mFindListe.Free;
    end;
  end;//if
end;

{{
Es gibt in der DB die View �PbVersand_V�, in der die Daten mit einem Versand-Status gespeichert
werden. Diese Routine hier laedt die Daten mit dem VS-Status �aVersandStatus� und gibt sie an die
Client-Datasets weiter, die fuer die Ansicht im Versand-Formular verwendet werden.
}
procedure TPbVersandManager.PruefeStatus(aVersandStatus: array of TPbVersandStatus);
  var
    mBm: TBookmark;
    I: Integer;
    mMitarbeiterNr: Array of Integer;
begin
    if fVersandData.mtVersandMst.IsEmpty
    then exit;

    SetLength(mMitarbeiterNr, Self.AbschlussMitarbeiterNr.Count);
    for I := 0 to Self.AbschlussMitarbeiterNr.Count - 1
    do mMitarbeiterNr[I] := StrToInt(Self.AbschlussMitarbeiterNr[I]);

    // Daten aus der �PBVersand_V� laden, die den Status �aVersandStatus� haben.
    LadeVersandDaten(aVersandStatus, TADOLockType.ltReadOnly, mMitarbeiterNr);
    // Relevante Daten im Client-Dataset mit dem Versand-Status aus der �PBVersand_V� versehen.
    mBm := fVersandData.mtVersandMst.Bookmark;
    try
      fVersandData.PbVersandListe.SortDatei;
      VersandDatasetDB.First;
      while not VersandDatasetDB.Eof do
      begin
        // Ist der Datensatz im Client-Dataset?
        if fVersandData.mtVersandMst.Locate('NurDateiname',VersandDatasetDB.FieldByName('NurDatei').AsString, [])
        then begin
          // Der Datensatz ist im Client-Dataset gefunden worden.
          fVersandData.mtVersandMst.Edit;
          fVersandData.mtVersandMst.FieldByName('VersandStatus').AsInteger := VersandDatasetDB.FieldByName('Status').AsInteger;
          fVersandData.mtVersandMst.Post;
        end; // if
        VersandDatasetDB.Next;
      end; // while

      if fVersandData.mtVersandMst.BookmarkValid(mBm)
      then fVersandData.mtVersandMst.GotoBookmark(mBm);
    finally
      fVersandData.mtVersandMst.FreeBookmark(mBm);
//      VersandDatasetDB.Close;
    end;
end;

{{
procedure SendeDatenFuerKunde.
aVersandListe.
}
procedure TPbVersandManager.SendeDatenFuerKunde(aKundeNr: Integer; aKundenNrListe: TStringList; var aMailNr: Integer; aAnzMails: Integer);
var
  I,j,k: Integer;
  mPbNrListe: TStringlist;
  mSuchListe : TPbVersandListe;
  mPbVersand : TPbVersand;
  mAnalyseNr: Integer;
  mpDateiListe : TStringlist;
  mOk : Boolean;
  mMailNr : integer;
begin
  mMailNr := aMailNr;
  mSuchListe := TPbVersandListe.Create();
  mPbNrListe := TStringlist.Create;
  try
    mPbNrListe.Sorted := true;
    mPbNrListe.Duplicates := TDuplicates.dupIgnore;
    VersandListe.SortDatei;
    for I := 0 to aKundenNrListe.Count - 1
    do begin
      if (aKundenNrListe[I] = IntToStr(aKundeNr))
      then begin
        mOk := true;

//        mSuchListe.Clear;
        // Alle Dateien des Kunden
//        mpDateiListe := TStringList(aKundenNrListe.Objects[I]);
//        for j := 0 to mpDateiListe.Count-1
//        do VersandListe.FindDatei(mpDateiListe[j], mSuchListe, true);

//        ErstellePbNummernListe(mPbNrListe,mSuchListe);
//        VersandListe.SortPB;
//        for j := 0 to mPbNrListe.Count-1
//        do begin
//          mSuchListe.Clear;
//          VersandListe.FindPB(mPbNrListe[j], mSuchListe, true);
//          for k := 0 to mSuchListe.Count - 1
//          do begin
//            mPbVersand :=  TPbVersand(mSuchListe[k]);
//            TryStrToInt(mPbVersand.Analyse ,mAnalyseNr);
//            if not CheckEinenVersand(mPbVersand.PI,
//                                     IntToStr(mPbVersand.PB),
//                                     mPbVersand.PbMitVersion,
//                                     mAnalyseNr,
//                                     mPbVersand.AnalyseName,
//                                     mPbVersand.KundeNr,
//                                     mPbVersand.KundeName,
//                                     mPbVersand.Datei)
//            then mOk := false;
//          end;//for
//        end;//for

        if mOk
        then begin
          DoEmail(aKundeNr, TStringList(aKundenNrListe.Objects[I]));
          Inc(aMailNr);

          DoInfo( procedure
                  begin
                    fProgressbarData.UntenText := Format('Sende Mail %d von %d',[mMailNr, aAnzMails]);
                    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
                  end);
        end
        else begin
          LadisMessage('Beim Prüfen der Versanddaten sind Fehler erkannt worden!');
          PostMessage(MsgWin, cOnShowPbVersandFehler, 0, 0);
        end;

        DoInfo( procedure
                begin
                  fProgressbarData.UntenText := '';
                  fProgressbarData.Info := '';
                  SendMessage(Application.MainFormHandle, cOnProgressbar, Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
                end);

//        PostMessage(MsgWin, cEmailVersandPB, 0, 0);
        Application.ProcessMessages;
      end; //if
    end; // for
  finally
    mPbNrListe.Free;
    mSuchListe.Free;
  end;
end;

procedure TPbVersandManager.SetAlleEigeneMail(aStatus: Boolean);
begin
    fVersandData.SetAlleEigeneEmail(aStatus);
end;

procedure TPbVersandManager.SetAlleOk(aStatus: Boolean);
begin
    fVersandData.SetAlleOk(aStatus);
end;

procedure TPbVersandManager.SetGenehmigtAnalyseDataset(const aPbNr: string; aGenehmigt: Boolean);
begin
  if not fVersandData.mtVersandDtl.Locate('PbMitVersion', aPbNr, [])
  then exit;

  SetGenehmigtAnalyseDatasetPrim(Integer(aGenehmigt));
end;

procedure TPbVersandManager.SetGenehmigtAnalyseDatasetPrim(aGenehmigt: Integer);
begin
  if not(VersandData.mtVersandDtl.State in [dsInsert,dsEdit])
  then VersandData.mtVersandDtl.Edit;

  VersandData.mtVersandDtl['Genehmigt'] := aGenehmigt;

  if (VersandData.mtVersandDtl.FieldByName('Genehmigt').AsInteger = 1)
  then TBlobField(VersandData.mtVersandDtl.FieldByName('GenehmigtImg')).LoadFromStream(fGreenFlag)
  else TBlobField(VersandData.mtVersandDtl.FieldByName('GenehmigtImg')).LoadFromStream(fRedFlag);

  VersandData.mtVersandDtl.Post;
end;

procedure TPbVersandManager.SetMitInfo(Value: Boolean);
begin
  StaticLockInfo.Acquire;
  try
    fMitInfo := Value;
  finally
    StaticLockInfo.Release;
  end;
end;

procedure TPbVersandManager.SetzeStatusAfterSent(aVersendeteDateien: TStringList);
  var
    mOrgFilter: string;
    mOrgFiltered: Boolean;
    I: Integer;
    mWaitHandle: THandle;
begin
    if (aVersendeteDateien.Count > 0) then
    begin
      mOrgFilter := VersandDatasetDB.Filter;
      mOrgFiltered := VersandDatasetDB.Filtered;
      VersandDatasetDB.DisableControls;
      try
        for I := 0 to aVersendeteDateien.Count - 1 do
        begin
          try
            VersandDatasetDB.Filtered := false;
            // AbschlussDataset.Filter := 'Dateiname = ' + QuotedStr(TPath.GetFileName(fVersendeteDateien[i]));
            //VersandDatasetDB.Locate('NurDatei',TPath.GetFileName(aVersendeteDateien[I]);
            VersandDatasetDB.Filter := 'NurDatei = ' + QuotedStr(TPath.GetFileName(aVersendeteDateien[I]));
            VersandDatasetDB.Filtered := true;
            VersandDatasetDB.First;
            while not VersandDatasetDB.Eof do
            begin
              fPbVersandDB.UpdateVersandStatus(VersandDatasetDB.FieldByName('ID').AsInteger, TPbVersandStatus.pbvsVersendet);
              if fVersandData.mtVersandMst.Locate('NurDateiname',VersandDatasetDB.FieldByName('NurDatei').AsString, [])
              then begin
                // Der Datensatz ist im Client-Dataset gefunden worden.
                fVersandData.mtVersandMst.Edit;
                fVersandData.mtVersandMst.FieldByName('VersandStatus').AsInteger := Integer(TPbVersandStatus.pbvsVersendet);
                fVersandData.mtVersandMst.Post;
              end; // if
              VersandDatasetDB.Next;
            end;
          except
            on E:SysUtils.Exception
            do begin
              // Ungültige Zeichen im Pfad ignorieren
              if (StrFind('Ungültige Zeichen im Pfad',E.Message) < 1)
              then begin
                // "Ungültige Zeichen im Pfad" kommt nicht in E.Message vor
                raise ELadisException.Create('TPbVersandManager.SetzeStatusAfterSent -> '+ E.Message);
              end;//
            end;
          end;
        end; // for
      finally
        VersandDatasetDB.Filtered := false;
        VersandDatasetDB.Filter := mOrgFilter;
        VersandDatasetDB.Filtered := mOrgFiltered;
        VersandDatasetDB.EnableControls;
      end;
//      PruefeStatus([TPbVersandStatus.pbvsVersendet]);
    end; // if
end;

procedure TPbVersandManager.SetzeVersandStatus(aDateien: TStringList; aVersandStatus: TPbVersandStatus);
  var
    mZeitpunkt: TDatetime;
    mPbDateiListe: TPbVersandListe;
    mPbVersandPtr: TPbVersand;
    I, j, mAnalyseNr: Integer;
    mControlList: TStringlist;
    mPDFControlList: TStringlist;
    s :string;
    mPDF_Data: TFileStream;
    mPDF_NameNoExt: string;
begin
    fVersandData.PbVersandListe.SortDatei;
    mZeitpunkt := now;
    mPDFControlList:= TStringlist.Create;
    mPDFControlList.Sorted := true;
    mPDFControlList.Duplicates := TDuplicates.dupIgnore;
    mControlList:= TStringlist.Create;
    mControlList.Sorted := true;
    mControlList.Duplicates := TDuplicates.dupIgnore;
    mPbDateiListe := TPbVersandListe.Create;
    fVersandData.PbVersandListe.SortDatei;
    try
      for I := 0 to aDateien.Count - 1 do
      begin
        if not fVersandData.PbVersandListe.FindDatei(aDateien[I],
                                                     mPbDateiListe,
                                                     true //sortiert
                                                     )
        then continue;

        for j := 0 to mPbDateiListe.Count - 1 do
        begin
          mPbVersandPtr := TPbVersand(mPbDateiListe[j]);
          s := IntToStr(mPbVersandPtr.PI) + IntToStr(mAnalyseNr) + IntToStr(mPbVersandPtr.ULfd) ;

          if(mControlList.IndexOf(s) > -1)
          then continue;

          mControlList.Add(s);

          if not TryStrToInt(mPbVersandPtr.Analyse, mAnalyseNr)
          then raise EPbVersandManager.CreateFmt('SetzeVersandStatus -> Datei "%s" --- Analysen-Nr. "%s" ist ungültig!',[aDateien[I], mPbVersandPtr.Analyse]);

          case aVersandStatus of
            TPbVersandStatus.pbvsVersendet:
            begin
              TPerformanceInfoData.StaticErstelleZeitpunktVersand(mPbVersandPtr.PI,
                                                                  mAnalyseNr,
                                                                  mPbVersandPtr.ULfd,
                                                                  mZeitpunkt,
                                                                  fConnection);

              if(mPbVersandPtr.FormularTyp = TFormularTyp.ftPruefberichtPDF)
              then begin
                mPDF_Data:= TFileStream.Create(mPbVersandPtr.Datei, fmOpenRead);
                try
                  mPDF_NameNoExt := TPath.GetFileNameWithoutExtension(mPbVersandPtr.NurDateiname);
                  if fPDF.LadePerSuchname(mPDF_NameNoExt)
                  // PDF-Datensatz überschreiben
                  then mPbVersandPtr.PDF_DB_ID := fPDF.IU_PDF(mPDF_NameNoExt,
                                                              mPDF_Data,
                                                              fPDF.qrPDF.FieldByName('ID').Asinteger
                                                              )
                  // PDF-Datensatz neu anlegen
                  else mPbVersandPtr.PDF_DB_ID := fPDF.IU_PDF(mPDF_NameNoExt,
                                                              mPDF_Data);
                finally
                  mPDF_Data.Free;
                end;

                mPDFControlList.Add(mPbVersandPtr.NurDateiname);
              end;//if
            end;//TPbVersandStatus.pbvsVersendet
            TPbVersandStatus.pbvsFertigFuerVersand:
              TPerformanceInfoData.StaticErstelleZeitpunktFertigfuerVersand(mPbVersandPtr.PI,
                                                                            mAnalyseNr,
                                                                            mPbVersandPtr.ULfd,
                                                                            mZeitpunkt,
                                                                            fConnection);
          end; // case
        end; // for
      end; // for
    finally
      mControlList.Free;
      mPDFControlList.Free;
      mPbDateiListe.Free;
    end;
end;

{{
procedure ShowDoc.
aOwner, aOrdner, aDatei.
}
procedure TPbVersandManager.ShowDoc(aOwner: TComponent; const aOrdner, aDatei: string);
  const
    cDateiLoeschen = true;
  var
    mTmpDateiListe: TStringList;
    mTmpDatei, mKomplettDatei: string;
    mGefunden: Boolean;
begin
  if not(SameText(TPath.GetExtension(aDatei),'.PDF'))
  then begin
    LadisMessage('Kein PDF!');
    exit;
  end;

  mTmpDatei := TPath.GetFileName(aDatei);
  mKomplettDatei := PrepOrdner(aOrdner) + mTmpDatei;
  if not FileExist(mKomplettDatei)
  then raise EDateiNichtGefunden.CreateFmt('"%s" nicht gefunden!',[mKomplettDatei]);

  if fVersandData.mtVersandMst.State in [dsInsert, dsEdit]
  then fVersandData.mtVersandMst.Post;

  mTmpDateiListe := TStringList.Create;
  try
    mTmpDateiListe.Add(mKomplettDatei);
    TShowPDF.Prepare(aOwner, mTmpDateiListe, not cDateiLoeschen, 'Prüfbericht - ' + mTmpDatei).Show;
  finally
    mTmpDateiListe.Free;
  end;
end;

procedure TPbVersandManager.ShowFehler(aOwner: TComponent);
var
  mMenuItem : TMenuItem;
  I: Integer;
  mOk: Boolean;
begin
  if not Assigned(fFehlerForm)
  then begin
    fFehlerForm := TFehlerForm.Create(aOwner,self.fPbVersandFehler);
    fFehlerForm.OnDestroy := onDestroyFehlerForm;

    fFehlerForm.mnOeffnePB_PDF.Visible := true;
    fFehlerForm.mnOeffnePB_PDF.OnClick := onOeffnePB_PDF_Click;

    fFehlerForm.mnAllePbOk.Visible := false;
    fFehlerForm.mnAllePbOk.OnClick := onAllePruefenClick;

    fFehlerForm.mnAlleNichtOk.Visible := false;
    fFehlerForm.mnAlleNichtOk.OnClick := onAlleNichtPruefen;

    fFehlerForm.mnAlleNochmalPruefen.Visible := true;
    fFehlerForm.mnAlleNochmalPruefen.OnClick := onAlleNochmalPruefen;

    fFehlerForm.mnExtra01.Visible := true;
    fFehlerForm.mnExtra01.OnClick := onExtrax01;
    fFehlerForm.popFehlerZeile.Items[TFehlerForm.popExtra01].Caption := 'Aktuellen Datensatz aus Versanddaten löschen';

    fFehlerForm.srcFehler.OnUpdateData := onFehlerGridUpdateData;


    fFehlerForm.popFehlerZeile.Items[TFehlerForm.popAlleNochmal].Caption := 'Prüfen';
    fFehlerForm.popFehlerZeile.Items[TFehlerForm.popAlleOk].Caption := 'Alle nicht mehr prüfen';


    for I := 0 to fFehlerForm.grdFehler.Columns.Count-1
    do begin
      if SameText(fFehlerForm.grdFehler.Columns[i].FieldName, 'Ok')
      then fFehlerForm.grdFehler.Columns[i].Visible := false;// fFehlerForm.grdFehler.Columns[i].Title.Caption := 'Nicht prüfen';
    end;
  end;//if

  if fFehlerForm.Visible = false
  then fFehlerForm.Show;

  fFehlerForm.BringToFront;
  fFehlerForm.WindowState := TWindowState.wsNormal;
  Application.ProcessMessages;
end;

class procedure TPbVersandManager.StaticBrukerFehlerEmail(aInfo: TStringList);
var
  mEmail: TEmail;
  mMailBody: TStringlist;
  mEmailPara: TStringlist;
  i: Integer;
begin
  mEmail := TEmail.Create(nil);
  mMailBody := TStringlist.Create;
  mEmailPara := TStringlist.Create;
  try
    mMailBody.AddStrings(aInfo);
    mEmailPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.Bruker];
    if (mEmail.LadeEmailAdressen(mEmailPara) > 0)
    then begin
      aInfo.Add('');
      aInfo.Add('Folgende Email-Adressen zur Benachrichtigung gefunden');
      aInfo.Add('');
      mMailBody.Add('');
      mMailBody.Add(Format('Sachbearbeiter: %s',[Calls.ZugriffKomplettName]));

      mEmailPara.Values['From'] := 'Ladis-No-Reply@intertek.com';
      mEmailPara.Values['Subject'] := 'Keine Bruker-Datei gefunden';
      mEmailPara.Values['Body'] := mMailBody.Text;
      mEmail.qrEmail.First;
      i := 1;
      while not mEmail.qrEmail.Eof
      do begin
        TEmail.StaticAddAdressToPara(mEmailPara,mEmail.qrEMail.FieldByName('Email').AsString, i);
        aInfo.Add(Trim(mEmail.qrEMail.FieldByName('Email').AsString));
        Inc(i);
        mEmail.qrEmail.Next;
      end;//while

      aInfo.Add('');
      aInfo.Add('Senden?');
      if LadisJaNein(aInfo.Text)
      then mEmail.SendeEmailSMTP(mEmailPara);
    end
    else LadisMessage(aInfo.Text);
  finally
    mMailBody.Free;
    mEmailPara.Free;
    mEmail.Free;
  end;
end;

class function TPbVersandManager.StaticCheckAI(aConnection: TAdoConnection; aPruefsatz: PruefType; aKundeNr, aMitarbeiterNr: Integer): Boolean;
var
  mPbVersandManager : TPbVersandManager;
begin
  mPbVersandManager := TPbVersandManager.Create(aConnection,
                                                '' // OutOrdner
                                                );
  try
    result := mPbVersandManager.CheckAI(aPruefsatz, aKundeNr, aMitarbeiterNr);
  finally
    mPbVersandManager.Free;
  end;
end;

class function TPbVersandManager.StaticCheckBruker(aConnection: TAdoConnection; aPruefsatz: PruefType; aAnSatz: AnalyseType; aMitInfo: Boolean; aBrukerFehlerFn: TBrukerFehlerFn; aBrukerOkFn: TBrukerOkFn = nil): Boolean;
var
  mPbVersandManager : TPbVersandManager;
begin
  mPbVersandManager := TPbVersandManager.Create( aConnection,
                                                 '' // OutOrdner
                                                 );
  try
    result := mPbVersandManager.CheckBruker(aPruefsatz,
                                            aAnSatz,
                                            aMitInfo,
                                            aBrukerFehlerFn,
                                            aBrukerOkFn);
  finally
    mPbVersandManager.Free;
  end;
end;

class procedure TPbVersandManager.StaticDeleteMitarbeiterDateien(aConnection: TAdoConnection; aPI: Int64; aUlfd, aMitarbeiterNr: Integer; aCheckFileDeletes: TPbVersandDB.TCheckFileDeleteListe);
var
  mPbVersandManager: TPbVersandManager;
begin
  mPbVersandManager := TPbVersandManager.Create(aConnection,
                                                Main.PbVersandManager.OutOrdner);
  try
    mPbVersandManager.DeleteMitarbeiterDateien( aPI
                                               ,aUlfd
                                               ,aMitarbeiterNr
                                               ,aCheckFileDeletes);
  finally
    mPbVersandManager.Free;
  end;
end;

//1 Gibt den Dateinamen des Bruker-PDFs zurück.
class function TPbVersandManager.StaticFindBrukerPDF(aConnection: TAdoConnection; aPI: Int64; out aKomplettDateiname: string): Boolean;
var
  mPbVersandManager: TPbVersandManager;
  mBrukerOrdner : string;
begin
  mPbVersandManager := TPbVersandManager.Create(aConnection,
                                                '' // OutOrdner
                                                );
  try
    result :=     TBrukerPDf.StaticCheckBrukerOrdner(mBrukerOrdner)
              and mPbVersandManager.FindBrukerPDF(aPI,mBrukerOrdner, aKomplettDateiname);
  finally
    mPbVersandManager.Free;
  end;
end;

class procedure TPbVersandManager.StaticFuelleVersandListe(aConnection: TAdoConnection; aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aVersandListe: TPbVersandListe);
  var
    mPbVersandManager: TPbVersandManager;
begin
    mPbVersandManager := TPbVersandManager.Create(aConnection,
                                                  '' // OutOrdner
                                                  );
    try
      mPbVersandManager.FuelleVersandListe(aStatus, aMitarbeiterNr,aVersandListe);
    finally
      mPbVersandManager.Free;
    end;
end;

class function TPbVersandManager.StaticGetLocalOUT: string;
begin
    result := IncludeTrailingPathDelimiter(GetUserDocumentFolder) + 'Lokal-Out-01';
    ForceDirectories(result);
end;

//1 Siehe "OrdnerDurchsuchen"
{{
procedure StaticOrdnerDurchsuchen.
aOrdner, aInfoListe.
}
class procedure TPbVersandManager.StaticOrdnerDurchsuchen(aConnection: TAdoConnection; const aOrdner: string);
  var
    mPbVersandManager: TPbVersandManager;
begin
    mPbVersandManager := TPbVersandManager.Create(aConnection,
                                                  '' // OutOrdner
                                                  );
    try
      mPbVersandManager.OrdnerDurchsuchen(aOrdner);
    finally
      mPbVersandManager.Free;
    end;
end;

procedure TPbVersandManager.SucheAI_Dateien(const aOrdner: string; aInfoListe: TStringList);
  var
    mDateiListe: TStringList;
    I: Integer;
begin
    // "ExtractPBausAI" ,"IgnorBeiSucheAI," und "AI_DatenCheck" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von AI-PDF-Dateien.
    if not DirectoryExists(aOrdner)
    then exit;

    mDateiListe := TStringList.Create();
    try
      if fAbbruch
      then raise EPbVersandAbbruch.Create();

      ErstelleDateiListe(aOrdner, '*-AI*', 'PDF', mDateiListe, IgnorBeiSucheAI);
      // Sind Dateien gefunden geworden?
      if (mDateiListe.Count > 0)
      then
        // Es sind Dateien gefunden geworden
        // Mit der Delegate-Methode �ExtractPBundPIausAI� die Daten aus Dateien extrahieren und
        // mit der Delegate-Methode �AI_DatenCheck� die Daten pruefen.
        ExtractDateien(aOrdner,
                       mDateiListe,
                       ExtractPBundPIausAI,
                       aInfoListe,
                       TFormularTyp.ftZusatzInfo,
                       AI_DatenCheck);
    finally
      mDateiListe.Free;
    end;
end;

procedure TPbVersandManager.SucheCsvDateien(aInfoListe: TStringList);
begin
    // "ExtractPBausCsv" und "CsvDatenCheck" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von CSV-Dateien.
    SucheZusatzDateien('CSV',
                       ExtractPBundPIausCsv,
                       aInfoListe,
                       '*',
                       CsvDatenCheck,
                       TFormularTyp.ftPruefberichtCSV
                       );
end;

procedure TPbVersandManager.SucheExcelDateien(aInfoListe: TStringList);
begin
    // "ExtractPBausExcel" und "ExcelDatenCheck" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von Excel-Dateien.
    SucheZusatzDateien(cExelExtension,
                       ExtractPBundPIausExcel,
                       aInfoListe,
                       '*',
                       ExcelDatenCheck,
                       TFormularTyp.ftPruefberichtExcel);
end;

procedure TPbVersandManager.SucheHoneytraceDateien(aInfoListe: TStringList);
begin
    // "ExtractPBundPIausHoneytraceJson" und "CsvDatenCheck" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von Honeytrace-Dateien.
    SucheZusatzDateien('JSON',
                       ExtractPBundPIausHoneytraceJson,
                       aInfoListe,
                       '*',
                       CsvDatenCheck,
                       TFormularTyp.ftHoneytraceJson);
end;

//1 Sucht im Ordner nach Dateien, in deren Namen die PI auftaucht
{{
procedure SuchePiDateien.
aOrdner, aPI, aDateiListe, aInfoListe.
}
procedure TPbVersandManager.SuchePiDateien(const aOrdner: string; aPI: LongWord; aDateiListe, aInfoListe: TStringList; aIgnorieren: TArray<String>);
  var
    mSuchRec: TSearchRec;
    mSuchText: string;
    mSuchOrdner: string;
    mDateiHandle: THandle;
    mPbLoeschListe: TPbVersandListe;
    I: Integer;
    s1: string;
    mSkip: Boolean;
begin
    mSuchOrdner := PrepOrdner(aOrdner);
    // Den Suchtext exakt auf die PI setzen.
    mSuchText := 'PI' + IntToStr(aPI);

    DoInfo(procedure
    begin
      fProgressbarData.UntenText := 'Durchsuche Ordner ' + mSuchOrdner;
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
    end);

    mPbLoeschListe := TPbVersandListe.Create;
    try
      if fVersandData.PbVersandListe.FindPI(aPI, mPbLoeschListe) then
      begin
        while (mPbLoeschListe.Count > 0) do
        begin
          fVersandData.PbVersandListe.Remove(mPbLoeschListe[0]);
          mPbLoeschListe.Delete(0);
        end; // while
      end; // if
    finally
      mPbLoeschListe.Free;
    end;

    mDateiHandle := FindFirst(mSuchOrdner + 'PI*.PDF', faAnyFile, mSuchRec);
    while (mDateiHandle = 0) do
    begin
      try
        mSkip := false;
        s1 := StrUpper(mSuchRec.Name);
        for I := 0 to Length(aIgnorieren) - 1 do
        begin
          if (StrFind(StrUpper(aIgnorieren[I]), s1) > 0) then
          begin
            mSkip := true;
            break;
          end;
        end; // for

        if mSkip then
          continue;

        // Kommt der Suchtext im gefundenen Dateinamen vor?
        if (Pos(mSuchText, mSuchRec.Name) > 0) then
        begin
          // Der der Suchtext kommt im gefundenen Dateinamen vor.
          // Gefundenen Dateinamen in Liste aufnehmen.
          aDateiListe.Add(mSuchRec.Name);

          DoInfo(procedure
          begin
            fProgressbarData.UntenText := mSuchRec.Name + ' gefunden.';
            SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
          end);
        end;

        DoInfo( procedure
                begin
                  SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
                end);
      finally
        mDateiHandle := FindNext(mSuchRec);
      end;
    end; // while

    DoInfo( procedure
            begin
              fProgressbarData.Info := '';
              fProgressbarData.UntenText := '';
              SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
            end);

    if (aInfoListe.Count = 0) and (aDateiListe.Count = 0) then
      aInfoListe.Add(Format('Konnte für PI "%d" keine Prüfberichte finden!', [aPI]));
end;

procedure TPbVersandManager.SuchePolleCsvDateien(aInfoListe: TStringList);
begin
    // "ExtractPBausCsv" und "CsvDatenCheck" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von CSV-Dateien.
    SucheZusatzDateien('CSV',
                       ExtractPBundPIausPolleCsv,
                       aInfoListe,
                       '*-Pollen',
                       CsvDatenCheck,
                       TFormularTyp.ftPruefberichtPolleCSV);
end;

procedure TPbVersandManager.SucheWirkstoffDateien(const aOrdner: string; aInfoListe: TStringList);
  var
    mDateiListe: TStringList;
    I: Integer;
begin
    // "ExtractPBausWirkstoff" ,"WirkstoffDatenCheck," und "IgnorBeiSucheWirkstofflisten" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von Wirkstoff-PDF-Dateien.
    if not DirectoryExists(aOrdner)
    then exit;

    mDateiListe := TStringList.Create();
    try
      if fAbbruch then
        raise EPbVersandAbbruch.Create();

      ErstelleDateiListe(aOrdner,
                         '*',
                         'PDF',
                         mDateiListe,
                         IgnorBeiSucheWirkstofflisten);
      // Sind Dateien gefunden geworden?
      if (mDateiListe.Count > 0) then
        // Es sind Dateien gefunden geworden
        // Mit der Delegate-Methode �ExtractPBausWirkstoff� die Daten aus Dateien extrahieren und
        // mit der Delegate-Methode �WirkstoffDatenCheck� die Daten pruefen.
        ExtractDateien(aOrdner,
                       mDateiListe,
                       ExtractPBundPIausWirkstoff,
                       aInfoListe,
                       TFormularTyp.ftWirkstoff,
                       WirkstoffDatenCheck);
    finally
      mDateiListe.Free;
    end;
end;

procedure TPbVersandManager.SucheXmlDateien(aInfoListe: TStringList);
begin
    // "ExtractPBausXml" und "XmlDatenCheck" sind Delegate-Proceduren
    // fuer das Durchsuchen und Pruefen von XMl-Dateien.
    SucheZusatzDateien('XML',
                       ExtractPBundPIausXml,
                       aInfoListe,
                       '*',
                       XmlDatenCheck,
                       TFormularTyp.ftPruefberichtXML);
end;

{{
<summary>TPbVersandManager.SucheZusatzDateien
</summary>
<param name="aDateiTyp"> (string)
Dateityp, nach de mgesucht werden soll.
</param>
<param name="aExtractFn"> (TExtractFn)
Delegate zur Suche nach den Zusatzdaten.
</param>
<param name="aInfoListe"> (TStringList) </param>
<param name="aZusatzDatenCheckFn"> (TZusatzDatenCheckFn)
Delegate zum Pr�fen der Zusatzdaten.
</param>
Zusatzdaten, wie XML oder Excel suchen.
Erstellt eine Dateiliste entsprechend "aDateiTyp".
Wenn etwas gefunden wurde, wird die Routine "ExtractDateien" aufgerufen.
Die Delegaten werden als Parameter durchgereicht.
}
procedure TPbVersandManager.SucheZusatzDateien(const aDateiTyp: string; aExtractFn: TExtractFn; aInfoListe: TStringList; const aSuchPrefix: string; aZusatzDatenCheckFn: TZusatzDatenCheckFn; aFormularTyp: TFormularTyp; aIgnorFn: TIgnorFn = nil);
  var
    mKundenOrdner: string;
    mDateiListe: TStringList;
    I: Integer;
    mKundeNr: Int64;
begin
    mDateiListe := TStringList.Create();
    try
      mDateiListe.Sorted := true;
      mDateiListe.Duplicates := TDuplicates.dupIgnore;

      for I := 0 to fKundenListe.Count - 1
      do begin
        if fAbbruch
        then raise EPbVersandAbbruch.Create();

        mDateiListe.Clear;
        TryStrToInt64(fKundenListe[I], mKundeNr);
        if (mKundeNr <= 0)
        then continue;
        // Excel- und CSV-Daten werden auch im XML-Ordner abgelegt.
        // Sucht fuer alle Kunden in �fKundenListe� nach Zusatz-Daten
        // im entsprechenden Kunden-Ordner im Ladis -Verzeichnis �..\XMLS\NACH_KUNDEN\KXXXXX�.
        // Zurzeit (15.04.2021) sind das XML- und Excel-Dateien
        mKundenOrdner := ExpandUNCFileName(TPI_XML_Data.StaticKundeXmlOrdner(mKundeNr));

        // Gibt es einen Ordner fuer den Kunden?
        if not DirectoryExists(mKundenOrdner)
          // Es gibt keinen Ordner fuer den Kunden.
        then continue;

        // Es gibt einen Ordner fuer den Kunden.
        // Alle Dateien des Typs "aDateiTyp" suchen und in "mDateiListe" zurueckgeben
        ErstelleDateiListe(mKundenOrdner, aSuchPrefix, aDateiTyp, mDateiListe, aIgnorFn);
        // Sind Dateien gefunden geworden?
        if (mDateiListe.Count > 0)
          // Es sind Dateien gefunden geworden
          // Mit der Delegate-Methode �aExtractFn� die Daten aus Dateien extrahieren und
          // mit der Delegate-Methode �aZusatzDatenCheckFn� die Daten pruefen.
        then ExtractDateien(mKundenOrdner,
                            mDateiListe,
                            aExtractFn,
                            aInfoListe,
                            aFormularTyp,
                            aZusatzDatenCheckFn);
      end; // for
    finally
      mDateiListe.Free;
    end;
end;

{{
Prueft, ob die Dateien in �aDateiListe� an zusaetzliche E-Mail-Adressen versendet werden und
haengt diese ggfs. im Key-Value-Format an die Dateiliste.
}
function TPbVersandManager.SucheZusatzEmailAdressen(aDateiListe: TStringList): Boolean;
  var
    mZusatzEmail: TStringList;
    mSuchListe: TPbVersandListe;
    I, j: Integer;
begin
    mSuchListe := TPbVersandListe.Create;
    mZusatzEmail := TStringList.Create;
    try
      mZusatzEmail.Sorted := true;
      mZusatzEmail.Duplicates := TDuplicates.dupIgnore;

      for I := 0 to aDateiListe.Count - 1 do
      begin
        mSuchListe.Clear;
        // Alle Eintraege in �VersandListe� suchen, die der aktuellen Datei �aDateiListe[i]� entsprechen
        if Self.VersandListe.FindDatei(aDateiListe[I], mSuchListe) then
        begin
          // Eintraege fuer Datei wurden gefunden
          mZusatzEmail.Text := aDateiListe.Values[cZusatzEmails + aDateiListe[I]];
          for j := 0 to mSuchListe.Count - 1 do
          begin
            // Sind Email-Adressen eingetragen
            if (Trim(TPbVersand(mSuchListe[j]).EmailAdressen.Text) <> '') then
              // Email-Adressen uebernehmen
              mZusatzEmail.AddStrings(TPbVersand(mSuchListe[j]).EmailAdressen);
          end; // for
          // Die Zusatz-Emails im Key-Value-Format in die Datei-Liste eintragen
          aDateiListe.Values[cZusatzEmails + aDateiListe[I]] := Trim(mZusatzEmail.Text);
        end; // if
      end; // for
    finally
      mSuchListe.Free;
      mZusatzEmail.Free;
    end;
end;

{{
"aDateiListe" enthaelt die Namen der abgeschlossenen Dateien,
die hier ins Archiv "aArchivOrdner" verschoben werden.
}
procedure TPbVersandManager.VerschiebeInArchiv(aDateiListe: TStringList; const aArchivOrdner: string);
  var
    I: Integer;
    mOrdner: string;
begin
    mOrdner := IncludeTrailingBackslash(aArchivOrdner);
    for I := 0 to aDateiListe.Count - 1 do
    begin
      FileMove(aDateiListe[I], TDatei.StaticUniqueFileName(mOrdner,
        TPath.GetFileNameWithoutExtension(aDateiListe[I]),
        TPath.GetExtension(aDateiListe[I]), TUniqueFileTyp.uqfNumber),
        false (* Nicht ueberschreiben *) );
    end; // for
end;

{{
procedure Versenden.
}
procedure TPbVersandManager.Versenden;
var
  I,j,k, mMailNr: Integer;
  mKundeNr: Int64;
  mIndex: Integer;
  mSentItem: OleVariant;
  mWaitHandle: THandle;
  mOutFolder, mSentFolder: outlook2000.MAPIFolder;
  mMustLogOff: Boolean;
  mPB_PDF_Liste: TStringListEx;
  //mPbListIndex: integer;
  //mPbDateiListPtr: TStringList;
  mHilfsDateiListe: TStringList;
  mHilfsKundenListe: TStringListEx;
  mZusatzDateiListPtr: TStringList;
begin
  fPbVersandFehler.Clear;
  mMustLogOff := false;
  fVersendeteDateien.Clear;
  fVersandZeitPunkte.Clear;
  fKundenListe.Clear;
  // Setzt fBrukerOrdner, wenn der Pfad in der DB abgelegt ist.
  CheckBrukerOrdner;
  // Problemliste leeren.
  // Wird ggfs. in "ErstelleEinzelEmailVersandListe" bzw. "ErstelleSammelVersandListe" gefuellt;
  ErstelleEinzelEmailVersandListe;
  ErstelleSammelVersandListe;
  // Gibt es Versanddaten?
  if (EinzelEmailVersandListe.Count <= 0) and (fSammelListe.Count <= 0)
  then begin
    // Es gibt keine Versanddaten.
    LadisMessage('Es gibt nichts zum Versenden!');
    exit;
  end;
  // Es gibt Versanddaten.
  for I := 0 to fSammelListe.Count - 1
  do SucheZusatzEmailAdressen(TStringList(fSammelListe.Objects[I]));

  SucheZusatzEmailAdressen(EinzelEmailVersandListe);
  // Nach Kunden-Nr. sortieren
  EinzelEmailVersandListe.Sort;
  // Nach Kunden-Nr. sortieren
  fSammelListe.Sort;

  fAnzMails := EinzelEmailVersandListe.Count + fSammelListe.Count;
  mMailNr := 0;
  fOutlook := TOutlookApplication.Create(Application);

  if (fOutlook.ActiveWindow = nil) then
  begin
    mMustLogOff := true;
    fMapiNamespace := fOutlook.GetNamespace('MAPI');
    fMapiNamespace.Logon('', '', false, false);
    mSentFolder := fMapiNamespace.GetDefaultFolder(olFolderSentMail);
    mSentFolder.Display;
    // mOutFolder := fMapiNamespace.GetDefaultFolder(olFolderOutbox);
    // mOutFolder.Display;
  end;

  DoInfo( procedure
          begin
            fProgressbarData.Info := 'Sende E-Mails';
            fProgressbarData.UntenText := '';
            SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
          end);


  TEmail.StaticLadeAdressenVersandBCC(procedure(aEmailDataset: TDataset)
                                      begin
                                        fArchivEmailAdressen.Clear;
                                        aEmailDataset.First;
                                        while not aEmailDataset.Eof
                                        do begin
                                          if(aEmailDataset.FieldByName('Aktiv').AsInteger = 1)
                                          then fArchivEmailAdressen.Add(Trim(aEmailDataset.FieldByName('Email').AsString));
                                          aEmailDataset.Next;
                                        end;//while
                                      end
                                      );

  mHilfsKundenListe := TStringListEx.Create;
  try
    for I := 0 to fKundenListe.Count - 1 do
    begin
      TryStrToInt64(fKundenListe[I], mKundeNr);
      SendeDatenFuerKunde(mKundeNr, fSammelListe, mMailNr, fAnzMails);
    end; // for

    //
    for I := 0 to EinzelEmailVersandListe.Count - 1 do
    begin
      TryStrToInt64(EinzelEmailVersandListe[I], mKundeNr);
      mPB_PDF_Liste := TStringlistEx(EinzelEmailVersandListe.Objects[i]);
      for j := 0 to mPB_PDF_Liste.Count - 1
      do begin
        mHilfsDateiListe:= TStringList.Create;
        mHilfsDateiListe.Add(mPB_PDF_Liste[j]);

        mZusatzDateiListPtr := TStringlist(mPB_PDF_Liste.Objects[j]);
        for k := 0 to mZusatzDateiListPtr.Count - 1
        do mHilfsDateiListe.Add(mZusatzDateiListPtr[k]);

        mHilfsKundenListe.AddObject(IntToStr(mKundeNr),mHilfsDateiListe);
        SendeDatenFuerKunde(mKundeNr, mHilfsKundenListe, mMailNr, fAnzMails);
        mHilfsKundenListe.Clear;
      end;//for
    end; // for
  finally
    mHilfsKundenListe.Free;

    if mMustLogOff then
    begin
      fMapiNamespace.Logoff;
      fOutlook.Quit;
    end;
    FreeAndNil(fOutlook);

    DoInfo( procedure
            begin
              fProgressbarData.Info := '';
              fProgressbarData.UntenText := '';
              SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
            end);
  end;
end;

function TPbVersandManager.WirkstoffDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
begin
  result := not IsDateiInListe(aDatei) and IsPbInListe(aPbListe);
end;

function TPbVersandManager.XmlDatenCheck(const aDatei: string; aPbListe: TStringList): Boolean;
begin
  result := not IsDateiInListe(aDatei) and IsPbInListe(aPbListe);
end;


initialization
  TPbVersandManager.StaticLockInfo := TCriticalSection.Create;
  TPbVersandManager.StaticLockFile := TCriticalSection.Create;
  TPbVersandManager.StaticLockDurchsuchen := TCriticalSection.Create;
  TPbVersandManager.StaticLockProgress := TCriticalSection.Create;

finalization
  TPbVersandManager.StaticLockInfo.Free;
  TPbVersandManager.StaticLockFile.Free;
  TPbVersandManager.StaticLockDurchsuchen.Free;
  TPbVersandManager.StaticLockProgress.Free;

end.
