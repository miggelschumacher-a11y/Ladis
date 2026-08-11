{ i.i. }
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 24.06.2003
  Die Erfassung einer Probe. }

// Historie:
// ES 03.08.2011 änderung der Paket-Analysen-Ermittelung
// MD 01.11.2011 Verarbeitung der Unterauftragsvergabe
// MD 10.11.2011 Wenn/Dann Termin nicht automatisch setzen
// MD 15.11.2011 automatische AB
// ES 22.11.2011 abschließen von PA-Nr.
// MD 24.11.2011 Kundenauftragsnummer merken
// MD 01.12.2011 verlängerte Probenlagerzeit
// MD 12.12.2011 Bei Fix- Parametern nicht mehr fragen, falls aus einer Fix-Liste kein Parameter ausgewählt
// MD 28.12.2011 gemerkte Kundenauftragsnummer in Prüfsatz zurückspeichern
// MD 16.01.2012 Kundenauftragsnummer merken
// MD 23.01.2012 Keine Nachuntersuchung bei gesperrten Kunden
// MD 10.02.2012 Terminzeit nicht löschen
// MD 16.02.2012 Gemerkte Kundennummer beim "Job austragen wieder löschen"
// MD 27.02.2012 Spalte "aufgenommen am" und "aufgenommen von" sperren "vereinfachte Datumseingabe" eingebaut
// MD 23.05.2012 Bestimmungsgrenzen vorbelegen
// MD 03.08.2012 Parameter und Bestimmungsgrenzen auf die Termi- Auftragsbestätigung
// MD 16.08.2012 Automatische AB wird an anderer Stelle gerufen
// MD 30.08.2012 PA abschließen auf Button, Neue Spalte im Ergebnisgrid
// MD 27.09.2012 Mail Button eingefügt
// MD 05.10.2012 Doppelte Analysenart bei Nachuntersuchungen möglich
// MD 18.10.2012 FuerKunde- Eintrag geändert
// MD 15.11.2012 Kundenauftragsnummer löschen
// MD 18.01.2013 Analysenummer und Text farbig hinterlegen, wenn Analyse per Unterauftrag vergeben wird
// MD 27.02.2013 Prüfberichtssprache setzen und in der Probe merken
// MD 04.06.2013 Prüfberichte auf anderen Kunden einzeln
// MD 05.06.2013 Bei Paketpreisen wird die Versionsnummer der Analysearten ignoriert
// MD 06.06.2013 Wenn Prüfauftrag für anderen Kunden, dann die achte Spalte ("Für Kunde") farbig markieren
// MD 13.06.2013 Druckkennzeichen für Proben- Papiere
// MD 27.09.2013 Kenzeichen "OnHold" und "Nachmuster" im Probendatensatz eingeführt
// MD 03.12.2013 Feld Land aus Kundenstamm entfallen
// ES 04.01.2014 ErgebnisGrid OnDraw greift auf Array zu um Unteraufträge zu entscheiden, beim Aufbau belegen
// XF 18.12.2014 Status «ERFASST» hat Vorrang von IN/AUS Labor Status
// KAF 18.06.2015 Daten aus den einzelnen - wrong place.
// KAF 22.06.2015 fix error 'Listenindex überschreitet das Maximum'
// KAF 25.06.2015 Checkbox for save XML-file.
// KAF 26.06.2015 String 'depending'
// KAF 10.07.2015 Is exist Bemerkung file - open it
// KAF 14.07.2015 Order WennDann changes after switch panels.
// KAF 04.09.2015 "Auftragsbestätigung / Order Confirmation", "Test Description" lost items.
// MS 28.03.2018
// Die Routinen "DruckePruefBericht" bzw. "DruckePruefBericht2" werden mit einem zusätzlichen Parameter für Sprachen aufgerufen.
// Wenn dieser nil ist, werden die Sprachen in der Unit "Auswert.pas" in der Routine "DruckePruefBerichtSub3" bestimmt.
// MS 08.03.2019
// Für Kunden, die die Prüfberichte als XML-Daten benötigen, steht jetzt
// die Klasse "TPI_XML_Data" zur Verfügung.
// Mit ihr lassen sich die Prüfberichte im XML-Format aus den in "ErgebnisGrid"
// ausgewählten Zeilen sammeln.
// Das ist notwendig, für Kunden, die die Daten in einer XML-Datei wünschen.
// Die oben erwähnten ausgewählten Zeilen werden in einer Schleife durchlaufen,
// in deren Abarbeitung letztlich die Routine "DruckePruefBerichtSub3" in
// der Unit "Auswert" aufgerufen wird.
// Von dort wird die Nachricht "cOnPB_DataSent" an dieses Fenster gesendet.
// Siehe die entsprechende Message-Methode in dieser Unit.
// Angestossen wird das Ganze mit Klick auf dem Button "PdfDruckButton" in
// Konjunktion mit der angewählten Checkbox "cbXml".
// Falls der Kunde die XML-Daten per FTP gesendet bekommen möchte, werden die
// die Daten ebenfalls in der Routine "DruckePruefBerichtSub3" daraufhin geprüft.
// Sollten Fehler auftreten, wird eine Message "cOnPB_Fehler" an dieses Fenster
// gesendet. Siehe die entsprechende Message-Methode in dieser Unit.
// Die Fehlermeldungen werden gesammelt und nach Ablauf der oben
// genannten Schleife ausgegeben.
// MS 31.07.2019
// Korrektur-Formulars eingebaut
// MS 10.03.2020
// procedure OnExportForNevisExcel eingebaut.
// Für den Export zur Software mit Name "Nevis"
// Die Daten werden im Excel-Format gesendet ( *.xls und NICHT als *.csv)!
// MS 29.01.2026
// Die Bruker-Datei auf Wunsch von Herrn Beckmann in den OUT-Ordner kopieren

unit Probe2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragOhnePI, uHoneytrace,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Menus,
  uStapelAbschlussPB, uUniLabSql,
  Typen, NetzIO, Sonstig, Calls, NeuFrage, DruFrage, CheckLst, Bemerkung,
  BemerkungText, System.TypInfo,uInfoForm,
  fUniLabAuftrag, uUniLabCSV, dSyncDB, InfoText, uShowPDF, Druck1, uPDF,
  uPoaPara, uPB_XML, dKonfig, uAnalyseDB,
  uKorrektur, dFTP, dHeristo, uAnHeristo, dNMR, frxClass, frxBarcode, frxbarcod,
  Data.DB, Datasnap.DBClient, frxDBSet,
  uExportToExcel, uExportToExcelNevis, uEvalDB, uKundeEx, uPruefSatz, uProbe,
  uPollenanalyse, uBarcode, uProbenAnalysePA,
  uProbenAnalyse, uProbenAnalysePDF, dC13, uExportCSV, uExportParameter,
  uStringlistEx, JvExStdCtrls, JvCombobox,
  JvDBCombobox, uProbeManager, JvEdit, Vcl.Mask, JvExMask, JvToolEdit,
  JvMaskEdit, JvExCheckLst, JvCheckListBox, JvDataSource, JclStrings,
  Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.DBCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Vcl.DBCGrids, dProbe, JvGroupBox, JvExControls, JvSpeedButton, uPBneuErstellt, frCoreClasses;

type
  TProbeEin = class(TForm)
      StatusZeile: TStatusBar;
      OkButton: TButton;
      ErrButton: TButton;
      SaveButton: TButton;
      NameLabel0: TLabel;
      DatumLabel: TLabel;
      Label2: TLabel;
      Label3: TLabel;
      Produkt: TEdit;
      Charge1: TEdit;
      WeitereProbeButton: TButton;
      PruefDatenButton: TButton;
      PiProbenbegleitschein1: TButton;
      Label15: TLabel;
      Label16: TLabel;
      Charge2: TEdit;
      PiPruefauftragButton: TButton;
      AbschlussLabel: TLabel;
      ErgebnisPopup: TPopupMenu;
      Ergebniseingeben1: TMenuItem;
      Korrekturseiteanlegen1: TMenuItem;
      PANummerndern1: TMenuItem;
      PBdrucken1: TMenuItem;
      AnalyseHinzu1: TMenuItem;
      AnalyseWeg1: TMenuItem;
      Infoanzeigen1: TMenuItem;
      Aktualisieren1: TMenuItem;
      Abschliessen1: TMenuItem;
      NameLabel1: TLabel;
      NameLabel2: TLabel;
      Kundezuordnen1: TMenuItem;
      KuAuftragNrndern1: TMenuItem;
      KundePopup: TPopupMenu;
      KundeAendern1: TMenuItem;
      Kundenstammdaten1: TMenuItem;
      KundenAuftragNummer1: TMenuItem;
      dieseKuAuftrNrkopieren1: TMenuItem;
      KundenAuftragsnummer1: TMenuItem;
      Nachuntersuchungzuordnen1: TMenuItem;
      WennDannEintragNr1: TMenuItem;
      EtikettDruckenButton: TButton;
      WeitereSerieButton: TButton;
      weitereAenderungen1: TMenuItem;
      SchwermetalleEintragen1: TMenuItem;
      Auftragsbestaetigung: TMenuItem;
      AuftragsbestaetigungPDF: TMenuItem;
      LeftButton: TSpeedButton;
      RightButton: TSpeedButton;
      StrukturLabel: TLabel;
      ErfassKuerzel: TEdit;
      mehrereAnalysenhinzufgen1: TMenuItem;
      PBNummeraufNullsetzen1: TMenuItem;
      Auftragbesttigungaltdrucken1: TMenuItem;
      AuftragsbesttigungaltalsPDF1: TMenuItem;
      PANummerabschlieen1: TMenuItem;
      Termindatumsetzen1: TMenuItem;
      PAabschlAB: TButton;
      PBaufanderenKundendrucken1: TMenuItem;
      PageControl1: TPageControl;
      TabEingang: TTabSheet;
      Label5: TLabel;
      Label6: TLabel;
      Label7: TLabel;
      Label8: TLabel;
      Label9: TLabel;
      Label1: TLabel;
      LagerInfo1: TLabel;
      Label13: TLabel;
      Label11: TLabel;
      Label30: TLabel;
      Label28: TLabel;
      Label24: TLabel;
      Label25: TLabel;
      Label26: TLabel;
      Label19: TLabel;
      Label10: TLabel;
      LagerInfo2: TLabel;
      Label12: TLabel;
      Label17: TLabel;
      EingangAm: TEdit;
      EingangPer: TComboBox;
      Verpackung: TComboBox;
      Anzahl: TEdit;
      Sichtpruefung: TEdit;
      Probenentnahme: TEdit;
      Vereinbarungen1: TButton;
      Sicherung: TComboBox;
      Herkunftsland: TComboBox;
      Lagerraum: TComboBox;
      Temperatur: TEdit;
      IntFirma: TEdit;
      IntLand: TComboBox;
      IntTerminDatum: TEdit;
      IntTerminZeit: TEdit;
      Siegelnummer: TEdit;
      ProbLagerZeit: TEdit;
      TabNachuntersuchung: TTabSheet;
      Label4: TLabel;
      Vereinbarungen2: TButton;
      NuGrid: TStringGrid;
      TabWennDann: TTabSheet;
      Label21: TLabel;
      WdAktivierenButton: TButton;
      WdGrid: TStringGrid;
      TabBemerkung: TTabSheet;
      Label14: TLabel;
      Label29: TLabel;
      Label27: TLabel;
      InfoMemo: TMemo;
      IntAenderGrund: TEdit;
      PaBemerkung: TMemo;
      TabErgebnis: TTabSheet;
      ErgLabel: TLabel;
      ErgebnisGrid: TStringGrid;
      PbDruckButton: TButton;
      PdfDruckButton: TButton;
      ErgebnisEingabeButton: TButton;
      NeuPanrButton: TButton;
      AlleButton: TButton;
      PbPdfDruckButton: TButton;
      btneMail: TButton;
      SBErzeugenButton: TButton;
      SBDruckenButton: TButton;
      SBPDFButton: TButton;
      SBBeurteilungButton: TButton;
      pnlPGS: TPanel;
      pnlPA: TPanel;
      pnEtikettlLabel: TPanel;
      AlleProbenbegleitscheineeinesPA1: TMenuItem;
      btnPGSfPA: TButton;
      cbOnHold: TCheckBox;
      cbNachmuster: TCheckBox;
      TxtNrLabelDruck: TEdit;
      btnBemerkung: TButton;
      btnMibiProbenbegl: TButton;
      cbTatManuell: TCheckBox;
      lblTatManuell: TLabel;
      lblKeinPBDruck: TLabel;
      MibiRefDatum: TEdit;
      Zusatz1XMLKunde: TMenuItem;
      btnCSM: TButton;
      chbSprachePB: TCheckListBox;
      btnWieKunde: TButton;
      GroupBox1: TGroupBox;
      mnPollenanalyse: TMenuItem;
      mnPollenanalysesetzen: TMenuItem;
      Pollenanalyseansehen2: TMenuItem;
      btnSave: TButton;
      PollenanalysenPruefen: TMenuItem;
      Label18: TLabel;
      mnKorrektur: TMenuItem;
      frxReport1: TfrxReport;
      frxDBDataset1: TfrxDBDataset;
      dsEtikett: TClientDataSet;
      frxBarCodeObject1: TfrxBarCodeObject;
      dsEtikettBarcode: TStringField;
      dsEtikettBelegNrKurz: TStringField;
      dsEtikettTyp: TStringField;
      dsEtikettJahr: TIntegerField;
      dsEtikettMonat: TIntegerField;
      dsEtikettKunde: TStringField;
      GroupBox2: TGroupBox;
      Charge3: TEdit;
      btnEtikettLokal: TButton;
      chbAutoXML1: TCheckBox;
      chbAutoXML2: TCheckBox;
      chbAutoXML3: TCheckBox;
      cmbBarCode: TJvComboBox;
      Label20: TLabel;
      popHoneytrace: TPopupMenu;
      HoneytraceDatenerzeugen1: TMenuItem;
      KeineHoneytraceDatenerzeugen1: TMenuItem;
      mtPA: TClientDataSet;
      srcPA: TJvDataSource;
      mtPAPA: TIntegerField;
      mtPAAction: TSmallintField;
      pnPA: TJvPanel;
      mtPAText: TMemoField;
      mtPAPI: TLargeintField;
      grdPA: TDBCtrlGrid;
      mmPIPA_Bemerkung: TDBMemo;
      lblPaBemerkung: TDBEdit;
      mtPAPA_Label: TStringField;
      popPA_Bemerkung: TPopupMenu;
      SetzeTextaus1: TMenuItem;
      srcProbeEx: TJvDataSource;
      JvEdit1: TJvEdit;
      Label22: TLabel;
      cmbHoneytraceModus: TJvDBComboBox;
      lblHoneytraceModus: TLabel;
      pnHoneytrace: TJvPanel;
      btnKeinerHoneytrace: TJvSpeedButton;
      btnAllHoneytrace: TJvSpeedButton;
      grpHoneytrace: TJvGroupBox;
      btnProbenCheck: TButton;
      tmProbenCheck: TTimer;
    procedure ErgebnisAnzeigeZeile(i: integer);
    procedure UnterauftragTerminBelegen(j: integer; AnSatz: AnalyseType);
    procedure Load;
    procedure Einpacken(MitAnlegen: boolean);
    function StrukturAuswahl: Integer;
    procedure FixListeAbfrage(WerteDatei: integer; var AnSatz: AnalyseType; var PSatz: ProbenType; ULfd: integer);
    procedure PaNrVergeben(var PaStl: TStringlist);
    procedure Run(Pnr: integer; Dat: TTag; LfdNr: integer; am: TMonatJahr; aProbenBegleitscheinScanned: boolean);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender: TWinControl; PageInd: integer; InpArt: byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control: integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure HardcopyClick(Sender: TObject);
    procedure Prov(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure PaabschließenClick(Sender: TObject);
    procedure PiProbenPruefauftragButtonClick(Sender: TObject);
    procedure PiProbenbegleitschein1Click(Sender: TObject);
    procedure NameLabel0DblClick(Sender: TObject);
    procedure KundenEingabe(KuNr: integer);
    procedure PruefBerichtButtonClick(Sender: TObject);
    procedure EingangAmExit(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure PbDruckButtonClick(Sender: TObject);
    procedure ErgebnisEingabeButtonClick(Sender: TObject);
    procedure NeuPanrButtonClick(Sender: TObject);
    procedure AnalyseHinzuClick(Sender: TObject);
    procedure PANummerndern1Click(Sender: TObject);
    procedure Korrekturseiteanlegen1Click(Sender: TObject);
    procedure AlleButtonClick(Sender: TObject);
    procedure AnalyseWeg1Click(Sender: TObject);
    procedure Infoanzeigen1Click(Sender: TObject);
    procedure Aktualisieren1Click(Sender: TObject);
    procedure Abschliessen1Click(Sender: TObject);
    procedure ErgebnisPopupPopup(Sender: TObject);
    procedure Vereinbarungen1Click(Sender: TObject);
    procedure BemerkungClick(Sender: TObject; create: boolean);
    procedure Kundezuordnen1Click(Sender: TObject);
    procedure KuAuftragNrndern1Click(Sender: TObject);
    procedure KundeAendern1Click(Sender: TObject);
    procedure Kundenstammdaten1Click(Sender: TObject);
    procedure NameLabel0ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: boolean);
    procedure dieseKuAuftrNrkopieren1Click(Sender: TObject);
    procedure KundenAuftragsnummer1Click(Sender: TObject);
    procedure NuAm1DblClick(Sender: TObject);
    procedure Nachuntersuchungzuordnen1Click(Sender: TObject);
    procedure WennDannEintragNr1Click(Sender: TObject);
    procedure AnalyseperMatchcodesuchenF81Click(Sender: TObject);
    procedure WdAktivierenButtonClick(Sender: TObject);
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER + 1;
    procedure LagerraumChange(Sender: TObject);
    procedure IntTerminDatumExit(Sender: TObject);
    procedure weitereAenderungen1Click(Sender: TObject);
    procedure ErgebnisGridDrawCell(Sender: TObject; ACol, ARow: integer; Rect: TRect; State: TGridDrawState);
    procedure SchwermetalleEintragen1Click(Sender: TObject);
    procedure WdGridSelectCell(Sender: TObject; ACol, ARow: integer; var CanSelect: boolean);
    procedure AuftragsbestaetigungClick_Alt(Sender: TObject);
    procedure AuftragsbestaetigungClick(Sender: TObject);
    procedure AuftragsbestaetigungPDFStill(Sender: TObject);
    procedure SorteDblClick(Sender: TObject);
    procedure ErgebnisGridContextPopup(Sender: TObject; MousePos: TPoint; var Handled: boolean);
    procedure RightButtonClick(Sender: TObject);
    procedure StrukturLabelDblClick(Sender: TObject);
    procedure NuGridDblClick(Sender: TObject);
    procedure mehrereAnalysenhinzufgen1Click(Sender: TObject);
    procedure HerkunftslandExit(Sender: TObject);
    procedure PBNummeraufNullsetzen1Click(Sender: TObject);
    procedure PANummerabschliessen1Click(Sender: TObject);
    procedure Termindatumsetzen1Click(Sender: TObject);
    procedure btneMailClick(Sender: TObject);
    procedure SBErzeugenButtonClick(Sender: TObject);
    procedure SBDruckenButtonClick(Sender: TObject);
    procedure ErgebnisGridSelectCell(Sender: TObject; ACol, ARow: integer; var CanSelect: boolean);
    procedure ErgebnisGridClick(Sender: TObject);
    procedure SBBeurteilungButtonClick(Sender: TObject);
    procedure AlleProbenbegleitscheineeinesPA1Click(Sender: TObject);
    procedure PBSpracheClick(Sender: TObject);
    procedure btnBemerkungClick(Sender: TObject);
    procedure btnMibiProbenbeglClick(Sender: TObject);
    procedure cbTatManuellClick(Sender: TObject);
    procedure MibiRefDatumExit(Sender: TObject);
    procedure ZusatzPBKundeClick(Sender: TObject);
    procedure btnCSMClick(Sender: TObject);
    procedure btnWieKundeClick(Sender: TObject);
    procedure chbSprachePBClick(Sender: TObject);
    procedure GroupBox1Exit(Sender: TObject);
    procedure ErgebnisGridMouseMove(Sender: TObject; Shift: TShiftState; X, Y: integer);
    procedure Pollenanalysesetzen1Click(Sender: TObject);
    procedure Pollenanalyseansehen1Click(Sender: TObject);
    procedure PollenanalysenPruefenClick(Sender: TObject);
    procedure Charge1Change(Sender: TObject);
    procedure Charge1Enter(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure mnKorrekturClick(Sender: TObject);
    procedure PBaufanderenKundendrucken1Click(Sender: TObject);
    procedure EtikettDruckenButtonClick(Sender: TObject);
    procedure btnEtikettLokalClick(Sender: TObject);
    function FindPoaMeldeTyp(aMeldungTyp: TPollenanalyseSuchResult; aMeldungenPOA: array of TPollenanalyseSuchResult): Boolean;
    procedure cmbBarCodeExit(Sender: TObject);
    procedure KeineHoneytraceDatenerzeugen1Click(Sender: TObject);
    procedure chlbHinweisPAExit(Sender: TObject);
    procedure grdPAExit(Sender: TObject);
    procedure mtPABeforeInsert(DataSet: TDataSet);
    procedure mtPANewRecord(DataSet: TDataSet);
    procedure btnBemerkungUebernehmenClick(Sender: TObject);
    procedure btnAllHoneytraceClick(Sender: TObject);
    procedure CheckOneHoneytraceRow(aHoneytraceModus: THoneytraceModus);
    procedure HoneytraceDatenerzeugen1Click(Sender: TObject);
    procedure popHoneytracePopup(Sender: TObject);
    procedure SetzeTextaus1Click(Sender: TObject);
    procedure mmPIPA_BemerkungMouseEnter(Sender: TObject);
    procedure mmPIPA_BemerkungMouseLeave(Sender: TObject);
    procedure JvEdit1Enter(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure cmbHoneytraceModusCloseUp(Sender: TObject);
    procedure btnKeinerHoneytraceClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnProbenCheckClick(Sender: TObject);
    procedure tmProbenCheckTimer(Sender: TObject);
  private
      fPI64: Int64;
      FHeute: TTag;
      FOhneFrageLoeschen: Boolean;
      FShowPDF: TShowPDF;
      FOrgText: string;
      FPI_XML_Data: TPI_XML_Data;
      F_PB_PruefenInXML: TStringlist;
      F_Heristo: THeristoData;
      fKundenToExcelPB: TStringlist;
      fKundenToCsvPB: TStringListEx;
      fKundenToPolleCsv: TStringListEx;
      fOrgProbenSatz: ProbenType;
      fPruefSatzNr: Integer;
      fPruefSatz: PruefType;
      fKorrekturVermerkt: Boolean;
      fKorrektur: TKorrektur;
      fC13data: TC13data;
      fNMRdata: TNMR_Data;
      fBarCodeID: Integer;
      fAktuelleGridZeile: Integer;
      fHoneytraceSammelList: TProbenAnalysenListe;
      fInfoForm: TInfoForm;
    const
      cPGS_DruckKz = 1;
      cPruefauftragDruckKz = 2;
      cEtikettDruckKz = 4;
      cGridErgebnis_LfdNr = 0;
      cGridErgebnis_AnalyseArt = cGridErgebnis_LfdNr + 1;
      cGridErgebnis_Oberbegriff = cGridErgebnis_AnalyseArt + 1;
      cGridErgebnis_Status = cGridErgebnis_Oberbegriff + 1;
      cGridErgebnis_PruefErgebnis = cGridErgebnis_Status + 1;
      cGridErgebnis_Genehmigt = cGridErgebnis_PruefErgebnis + 1;
      cGridErgebnis_Termin = cGridErgebnis_Genehmigt + 1;
      cGridErgebnis_ABSent = cGridErgebnis_Termin + 1;
      cGridErgebnis_PaNr = cGridErgebnis_ABSent + 1;
      cGridErgebnis_FuerKunde = cGridErgebnis_PaNr + 1;
      cGridErgebnis_KundenAuftrag = cGridErgebnis_FuerKunde + 1;
      cGridErgebnis_StandardText = cGridErgebnis_KundenAuftrag + 1;
      cGridErgebnis_PbKorrNr = cGridErgebnis_StandardText + 1;
      cGridErgebnis_NachuntersuchNr = cGridErgebnis_PbKorrNr + 1;
      cGridErgebnis_WennDannTabNr = cGridErgebnis_NachuntersuchNr + 1;
      cGridErgebnis_POA = cGridErgebnis_WennDannTabNr + 1;
      cGridErgebnis_ZusatzPB4KundNr = cGridErgebnis_POA + 1;
      cGridErgebnis_KuSatzZusatz1 = cGridErgebnis_ZusatzPB4KundNr + 1;
      cGridErgebnis_Wirkstoffe = cGridErgebnis_KuSatzZusatz1 + 1;
      cGridErgebnis_Honeytrace = cGridErgebnis_Wirkstoffe + 1;
      cGridErgebnis_MaxSpalten = cGridErgebnis_Honeytrace + 1;
    var
      NetJobNr: Byte;
      MaxIn: Integer;
      InArr: InArrType;
      fSatzNr: Integer;
      MerkHint: TNotifyEvent;
      CheckOnActivate: Boolean;
      AktPnr: Integer;
      AktDat: TTag;
      AktLfd: Integer;
      fArchivMj: TMonatJahr;
      MerkListboxNummern: TStringlist;
      MerkListboxUnterauftrag: TStringlist;
      LagerraumStl: TStringlist;
      Merk: ProbenType;
      Data: ProbenType;
      KuSatz: KundenType;
      MitNebenfenster: Boolean;
      PopUpKunr: Integer;
      BelegeSorteNeu: Boolean;
      MarkedPAs: array [1 .. MaxPruefAuftrag] of byte;
      MerkUnterauftrag: array [1 .. MaxPruefAuftrag] of byte;
      ErgebnisGridCl: Boolean;
      fprpMsgWin: THandle;
      fprpStapelAbschlussPB: TStapelAbschlussPB;
      fprpAuftragOhnePi: TfAuftragOhnePi;
      FUniLabSql: TdUniLabSql;
      fProbenAnalysenListe: TProbenAnalysenListe;
      fCmpProbenAnalysenListe: TProbenAnalysenListe;
      fPA_ProbenAnalyseListe: TProbenAnalysePA_Liste;
      fSyncData: TSyncData;
      fProbeManager: TProbeManager;
      fKundeEx: TKundeEx;
      fMerkPA: Integer;
      fNoInfoForm: Boolean;
    class var
      fStaticNeuPI_List: TStringlist;
    procedure SaveArProbeMitCheck;
    procedure SelectRow(ARow: integer);
    function CheckKundeToCsvList(aKundeNr: integer): TExportParameterList;
    function CheckKundeToPollenCsvList(aKundeNr: integer): TExportParameterList;
    procedure EvalKundenXML;
    function CheckWirkstoff(aEvalData: TEvalData; aPruefsatz: PruefType; aWirkstoffListPDF: TDatenProbenAnalysePDF_List; aKunde: KundenType; aAnSatz: AnalyseType; aWirkstoffeEinbindeninPB: boolean): Boolean;
    procedure CheckBruker(aEvalData: TEvalData; aPruefsatz: PruefType; aDrucker: TDru; aKunde: KundenType; aAnSatz: AnalyseType; aMitInfo: boolean = false);
    function CheckProbenbezeichnung(aZeile: TEdit; aHg: TColor): Boolean;
    function getStandardTerminTage(out aVorgabeTage: integer): Boolean;
    function NeueAnalyseZeile(aArt: integer): TStringlist;
    function getSchwermetalleVorbelegen: Boolean;
    function checkAuftragCSM(aProbenData: ProbenType; aLfdNr: integer): Boolean;
    function checkAnalyseCSM(aPI: Int64; aAnalyse: integer): Boolean;
    procedure AddAuftraege(aAnalysartenList: TStringlist);
    procedure AddAuftrag(aProbenData: ProbenType; aLfdNr: integer);
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
    procedure OnProbenAnalyseSetPB(var Msg: TMessage); message cProbenAnalyseSetPB;
    function EvalPoa(aPruefAuftragIndex: integer; aAktuelleSprache: TStringlist; aDrucker: TDru; var aPSatz: PruefType; aSeite: integer; aMeldungPOA: array of TPollenanalyseSuchResult): Boolean;
    function PruefePollenAnalyseReferenz(var aPollenAnalyseReferenz: Cardinal; aPI: Int64): Boolean;
    procedure EntfernePIausVersandDaten;
    procedure NMR_Import(var aPrSatz: PruefType; aSnr, aFileNr: integer);
    procedure VermerkeKorrekturPruefsatzClick(Sender: TObject);
    procedure PruefEinzelFormCloseQuery(Sender: TObject; var CanClose: boolean);
    procedure PruefEinzelAbbruchButtonClick(Sender: TObject);
    procedure DruckeEtikettNetzwerk(Sender: TObject);
    procedure DruckeEtikett(aNetzWerk: boolean);
    procedure DruckeEtikettCom(Sender: TObject);
    function getPI_Nr: string;
    procedure LockErrInfoFn(aErrInfo: TErrInfo);
    procedure NetSubErrInfoFn(aNetSub: TNetSub);
    procedure ShowCSM;
    procedure OnProbeGridRefresh(var Msg: TMessage); message cProbeGridRefresh;
    procedure OnSammelHoneytrace(var Msg: TMessage); message cSammelHoneytrace;
    procedure OnHoneytraceErzeugen(var Msg: TMessage); message cHoneytraceActiveOne;
    procedure OnHoneytraceStatusAll(var Msg: TMessage); message cHoneytraceActiveAll;
    procedure OnCheckHoneytrace(var Msg: TMessage); message cCheckHoneytrace;
    procedure OnAfterExit(var Msg: TMessage); message cOnAfterExit;
    procedure OnPB_DataReceived(var Msg: TMessage); message cOnPB_DataSent;
    procedure OnPB_Fehler(var Msg: TMessage); message cOnPB_Fehler;
    procedure OnHeristo_DataReceived(var Msg: TMessage); message cOnHeristo_DataSent;
    procedure OnExportForNevisExcel(var Msg: TMessage); message cOnExportForNevisExcel;
    procedure CheckProbe(var Msg: TMessage); message cCheckProbe;
    procedure OnCsvExport(var Msg: TMessage); message cCsvExport;
    procedure NoInfoForm(var Msg: TMessage); message cNoInfoForm;
    procedure OnPollenCsvExport(var Msg: TMessage); message cPolleCsvExport;
    procedure PruefeProbenbezeichnungen;
    function PollenanalysePruefen(aPI: Int64; aVon, aBis: integer; aMeldungPOA: array of TPollenanalyseSuchResult; aFertigePruefen: boolean; aSprachen: array of TSprache; var aProbeGeaendert: boolean): Boolean;
    procedure PruefApisolParameter(aProbe: ProbenType);
    function BestimmeAutoXML(aKusatz: KundenType): Boolean;
    function SucheFreienPruefauftrag(var aProbe: ProbenType): PPruefAuftrag;
    function SucheFreiePruefauftragZeile(aProbe: ProbenType): Integer;
    procedure CheckFormulare(aPruefsatz: PruefType; aKundeNr: integer; aNeuErstelltePB: TPBneuErstelltList);
    procedure DoCsvDatei(aKundeEx: TKundeEx = nil);
    procedure DoPollenCsvDatei(aKundeEx: TKundeEx = nil);
    procedure SetBarcode(aBarCode: TfrxBarcodeType);
    procedure SetEtikettBreite(aZoom: Double);
    /// Honeytrace prüfen
    procedure InitProbenAnalysen(aKusatz: KundenType);
    procedure DoMemTablePA;
    function MakePA_Label(aPA: Integer): string;
    procedure CheckAllHoneytrace(aHoneytraceModus: THoneytraceModus; aForce: Boolean);
    procedure CheckHoneytraceKunde(aKundeNr: integer; aForce: Boolean);
    procedure onNewRecordProbeEx(aDataset: TDataset);
    procedure onBeforePostProbeEx(aDataset: TDataset);
    procedure DoPruefauftragGedrucktAm(aPI_Liste: TStrings);
    procedure ResetPruefauftragGedruckt;
    procedure SetPruefauftragGedruckt;
    procedure CheckPruefauftragDruckKz;
    procedure CheckEmailPB_Aenderung(aNeuErstelltePB: TPBneuErstelltList; const aPB: string);
    function CheckPruefsatzAI(aPruefsatz: PruefType; aAnalyse: AnalyseType): Boolean;
    function CheckA_Version(aPruefsatz: PruefType; aAnSatz: AnalyseType; const aSprache: string): Boolean;
  public
      MerkVereinbarungHwnd: Hwnd;
      ParentHandle: Hwnd;
      TatManuell: string;
    constructor CreateProbeEin;
    procedure AddPA_ProbenAnalyse(const aPI: string; aULfd: integer; aKunde: KundenType; aPA, aAnalyseNr: integer; aProbenAnalysenListe: TProbenAnalysePA_Liste);
    procedure AddDelPA_ProbenAnalyse(aProbePruefauftrag: TPruefAuftrag; aULfd: integer; aProbenAnalysenListe, aProbenAnalysenDelListe : TProbenAnalysePA_Liste);
    procedure C13_Import(var aPrSatz: PruefType; aSnr, aFileNr: integer);
    procedure SelectAnalyseZeile(aZeile: integer);
    class procedure HoleSprachen(mSprachenListePB: TStringlist; aSucheIn: byte);
    /// Prüft, ob der Kunde einen Prüfbericht möchte.
    /// In "aProbenAnalysenListe" sind alle Analysen der Probe.
    /// In "aDruckListe" sind alle Analysen, die in den Prüfbericht einfließen sollen.
    function PruefeKomplettPB(aKunde: KundenType;aProbenAnalysenListe, aDruckListe: TProbenAnalysenListe): Boolean;
    procedure DruckeAI(aKusatz: KundenType; aAnSatz: AnalyseType;aDrucker: TDru; aPSatz: PruefType; aEinBerichtWennMehrsprachig: boolean);
    procedure DoBemerkungPA(const aPI: string; aULfd, aPA, aAltePA, aAnalyseNr: integer; aKuSatz: KundenType; aAlteKundeNr: Integer);
    property prpPI_Nr: string read getPI_Nr;
    property prpMsgWin: THandle read fprpMsgWin write fprpMsgWin;
    property prpStapelAbschlussPB: TStapelAbschlussPB read fprpStapelAbschlussPB write fprpStapelAbschlussPB;
    property prpAuftragOhnePi: TfAuftragOhnePi read fprpAuftragOhnePi write fprpAuftragOhnePi;
    property prpSchwermetalleVorbelegen: Boolean read getSchwermetalleVorbelegen;
    property ProbenAnalysenListe: TProbenAnalysenListe read fProbenAnalysenListe write fProbenAnalysenListe;
    property DruckAnalysenListe: TProbenAnalysenListe read fCmpProbenAnalysenListe write fCmpProbenAnalysenListe;
    /// Die Liste ist statisch und wird bei Anlage (TProbenVorabfrage) einer oder mehrerer Proben (Serien) mit den neuen PI-Nummern gefüllt.
    /// Zurzeit (03.01.2025) wird sie bei der Initialisierung des Honeytrace-Flags der Probenanalysen bei neuen Proben verwendet.
    /// Die Liste bleibt so lange im Speicher, wie Ladis läuft.
    /// Siehe initialization in dieser Unit.
    class property StaticNeuPI_List: TStringlist read fStaticNeuPI_List write fStaticNeuPI_List;
  end;

  // procedure logXFEmail(pWho:string);  // Das ist zum testen                   //XF 04.06.2014

implementation

uses
  Funktion, Kunden2, Auswert, Combo, Match, Probe4, MemoText, GridEin, GridAusw,
  SelEin, TextEin, ProbeNU, scktcomp, InText, System.UITypes,
  uStapelVerarbeitung,Data.Win.ADODB,
  dKalender, uPollenanalyse01, Math, uNevis, uNevisDB, uException,
  uCheckDateiParameter, uPruefsatzListeEx, uPruefsatzPara,
  uAnalyse, uKunde, dPerformanceInfo, uDocuwareTyp, uPrognose,
  System.Generics.Collections,uBrukerPDF,
  uMesswertInfoDB, uZusatzInfo, uWirkstoffProbenAnalyse, uWirkstoffDocManager,
  uProbenTermin, uMesswertExDB, System.IOUtils,uReturnCheck,
  uBrukerProbenAnalyse, uPbVersandManager, uEMail, uPbVersand, uPbVersandDB,
  uBasisList, uLaborDatum, dDB, uExport, uPolleCSV, Variants, uConvertDatum,
  dWorkInProgress, uHoneytraceManager, uProbeDelThread, uPerformanceInfo, uKonfig;

{$R *.DFM}

{
  **************************************************************************************************************************************************************************************************************************************************** TProbeEin *****************************************************************************************************************************************************************************************************************************************************
}
{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbeEin ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeEin.CreateProbeEin;
begin
  inherited create(Application);
  Visible := false;
end;

procedure TProbeEin.Abbruch(Sender: TObject);
var
  j, sn, Control: integer;
begin
  if Sender <> nil then
  begin
    if CheckZugriff(62) = false then
      Load
    else
      Einpacken(false);

    if StrCmp(Data, Merk, Sizeof(Merk)) <> 0 then
    begin
      WinClr(gx('2764:änderungen verwerfen ?'));
      WinSet(gx('2765:Sie haben änderungen im Datensatz vorgenommen.'));
      WinSet(gx('2766:Sollen diese verworfen werden ?'));
      WinShowIcon(3, 3, Control);
      if Control <> 0 then
        exit;
    end;
  end;
  if Length(Strip(Merk.Produkt)) = 0 then
  begin
    WinClr(gx('2767:Leeren Datensatz entfernen?'));
    WinSet(sx1(gx('2768:Der Datensatz %1 ist leer.'),cxPI + GetPiKey(Merk.PiDat, Merk.PiLfd)));
    WinSet(gx('2770:Soll er wieder gelöscht werden ?'));
    WinShowIcon(1, 3, Control);
    if Control = 0 then
    begin
      ProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer0, Merk.PiDat,Merk.PiLfd), fSatzNr);

      if Merk.KundenNummer1 > 0
      then ProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer1, Merk.PiDat,Merk.PiLfd), fSatzNr);

      if Merk.KundenNummer2 > 0
      then ProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer2, Merk.PiDat,Merk.PiLfd), fSatzNr);

      ProbPiVz.DeleteStr(GetPiKey(Merk.PiDat, Merk.PiLfd), fSatzNr);
      DeleteDatenSatz(fProben, fSatzNr);
      for j := 1 to MaxPruefAuftrag do
        if Merk.PruefAuftrag[j].Art > 0 then
        begin
          sn := PruefVZ.ReadStr(GetPruefKey(Merk.PiDat, Merk.PiLfd, j));
          if sn > 0 then
          begin
            DeleteDatenSatz(fPruef, sn);
            PruefVZ.DeleteStr(GetPruefKey(Merk.PiDat, Merk.PiLfd, j), sn);
          end;
        end;
      Produkt.Text := '';
    end;
  end;
  StatusZeile.Panels.Items[0].Text := '';
  NetUnLock(fProben, fSatzNr, NetJobNr);
  Close;
end;

procedure TProbeEin.Abschliessen1Click(Sender: TObject);
var
  k, Control: integer;
begin
  if Data.Abgeschlossen = 1 then
    exit; // nicht doppelt abschließen
  if Calls.CheckZugriffT(63) = false then
    exit;

  k := Calls.GetPiBewertung(Data);
  case k of
    0:
      begin
        ZurInfo(gx('2895:Es ist kein Prüfauftrag vorhanden oder es sind alle Prüfaufträge deaktiviert.'));
      end;
    1, 2, 3:
      begin
        WinClr(gx('2896:Abschluss möglich'));
        WinSet(gx('2897:Es sind alle Eingaben und Ausgaben erledigt.'));
        WinSet(gx('2898:Sie können nun den Abschluss dieser Probe vornehmen, der jedoch nicht'));
        WinSet(gx('2899:wieder rückgängig zu machen ist.'));
        WinSet(gx('2900:Soll diese Probe nun endgültig und unwiderruflich abgeschlossen werden ?'));
        WinShowIcon(1, 3, Control);
        if Control = 0 then
        begin
          Data.Gesamtergebnis := k; // vernünftiges Ergebnis nochmals setzen
          Data.Abgeschlossen := 1;
          AbschlussLabel.Visible := true;
          SaveProbe(fSatzNr,
                    Data,
                    ProbenAnalysenListe);
          Merk := Data;
        end;
      end;
    4:
      ZurInfo(gx('2901:Mindestens ein Prüfauftrag wurde noch nicht eingegeben, als "fertig" eingestuft und gedruckt.'));
    5:
      ZurInfo(gx('2902:Mindestens ein Prüfauftrag wurde noch nicht ausgedruckt.'));6:
      ZurInfo(gx('2903:Mindestens ein Prüfauftrag hat einen Zuordnungsfehler. (Status=fertig, Ergebnis=unbewertet)'));
  end;

end;

procedure TProbeEin.AddAuftraege(aAnalysartenList: TStringlist);
var
  mPi: Int64;
  i, j, mZeile: integer;
  mAnalysartenZeile: TStringlist;
  mMsg: TMessage;
begin
  if Assigned(FUniLabSql) then
  begin
    try
      mPi := StrToInt64(GetPiKey(Data.PiDat, Data.PiLfd));
      for i := 1 to MaxPruefAuftrag do
      begin
        j := aAnalysartenList.IndexOf(IntToStr(i));
        if (j > -1) and (Data.PruefAuftrag[i].Art > 0) then
        begin
          mZeile := StrToInt(aAnalysartenList[j]);
          if checkAuftragCSM(Data, mZeile) then
          begin
            AddAuftrag(Data, mZeile);
          end;
        end;
      end;
      mMsg.Msg := cUniLabRefresh;
      MessageAllForms(mMsg, []);
    except
      on E: Exception do
        LadisMessage(E.Message, mtWarning);
    end;
  end;
end;

procedure TProbeEin.AddAuftrag(aProbenData: ProbenType; aLfdNr: integer);
var
  mPi: Int64;
begin
  if Assigned(FUniLabSql) then
  begin
    try
      mPi := StrToInt64(GetPiKey(Data.PiDat, Data.PiLfd));
      TdUniLabSql.AddAuftrag(Data, mPi, aLfdNr, aProbenData.PruefAuftrag[aLfdNr]
        .Art, Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)));
    except
      on E: Exception do
        LadisMessage(E.Message, mtWarning);
    end;
  end;
end;

procedure TProbeEin.AddDelPA_ProbenAnalyse(aProbePruefauftrag: TPruefAuftrag; aULfd: integer; aProbenAnalysenListe, aProbenAnalysenDelListe : TProbenAnalysePA_Liste);
var
  mPI64: Int64;
  mSuchliste: TProbenAnalysePA_Liste;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  i, mIndex: integer;
begin
  TryStrToInt64(getPI_Nr, mPI64);

  mSuchliste := TProbenAnalysePA_Liste.create();
  try
    if aProbenAnalysenListe.FindAnalysePI_Ulfd(mPI64, aULfd, mSuchliste) then
    begin
      for i := 0 to mSuchliste.Count - 1 do
      begin
        mProbenAnalysePA_Ptr := TProbenAnalysePA(mSuchliste[i]);
        aProbenAnalysenDelListe.Add(mProbenAnalysePA_Ptr);

        mIndex := aProbenAnalysenListe.IndexOf(mProbenAnalysePA_Ptr);
        if (mIndex > -1) then
          aProbenAnalysenListe.Remove(mProbenAnalysePA_Ptr);


        // aProbenAnalysenDelListe.Add(TProbenAnalysePA.Create( aProbePruefauftrag.PaNr,
        // mPI64,
        // aULfd,
        // mProbenAnalysePA_Ptr.AnalyseAsInt,
        // mProbenAnalysePA_Ptr.KundeNr
        // ));

      end; // for
    end;
  finally
    mSuchliste.Free;
  end;
end;

procedure TProbeEin.AddPA_ProbenAnalyse(const aPI: string; aULfd: integer; aKunde: KundenType; aPA, aAnalyseNr: integer; aProbenAnalysenListe: TProbenAnalysePA_Liste);
var
  mPI64: Int64;
  mSuchliste: TProbenAnalysePA_Liste;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  i, mIndex: integer;
begin
  TryStrToInt64(aPI, mPI64);

  mSuchliste := TProbenAnalysePA_Liste.create();
  try
    if aProbenAnalysenListe.FindAnalysePI_Ulfd(mPI64, aULfd, mSuchliste) then
    begin
      for i := 0 to mSuchliste.Count - 1 do
      begin
        mIndex := aProbenAnalysenListe.IndexOf(mSuchliste[i]);
        if (mIndex > -1) then
        begin
          mProbenAnalysePA_Ptr := TProbenAnalysePA(aProbenAnalysenListe[mIndex]);
          mProbenAnalysePA_Ptr.PA := aPA;
          mProbenAnalysePA_Ptr.AltPA := aPA;
        end; // if
      end; // for
    end
    else aProbenAnalysenListe.Add(TProbenAnalysePA.create(aPA, mPI64, aULfd, aAnalyseNr, aKunde.Nummer));
  finally
    mSuchliste.Free;
  end;
end;

procedure TProbeEin.Aktualisieren1Click(Sender: TObject);
begin
  Load;
  Merk := Data;
end;

procedure TProbeEin.AlleButtonClick(Sender: TObject);
var
  i: integer;
  Rect: TGridRect;
begin
  Rect.Top := 1;
  Rect.Left := 1;
  Rect.Bottom := 0;
  for i := 1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art > 0 then
      Rect.Bottom := i;
  Rect.Right := ErgebnisGrid.ColCount - 1;
  ErgebnisGrid.Selection := Rect;
end;

procedure TProbeEin.AlleProbenbegleitscheineeinesPA1Click(Sender: TObject);
var
  i, j, h, PaNr, sn: integer;
  b: boolean;
  mj: TMonatJahr;
  st: string;
  Stl: TStringlist;
  ms: TMemorystream;
  PiSatz: ProbenType;
  KuSatz: KundenType;
  FaktuSatz: FaktuType;
  Drucker: TDru;
  // Alle Pruefsaetze einer PI, die betroffen sind.
  mPI_PruefSatzListe: TPruefSatzListe;
  mProbe: TProbe;
  mPruefSatz: TPruefsatz;
  mPruefArr: PPruefArrayType;
  mLadisAnalyse: AnalyseType;
  mProbenListe: TProbenListe;
  mPaNrVorgabe: string;
  mEvalData: TEvalData;
begin
  mProbenListe := TProbenListe.create;
  try
    mPaNrVorgabe := ErgebnisGrid.Cells[cGridErgebnis_PaNr,ErgebnisGrid.Selection.Top];
    if (Trim(mPaNrVorgabe) = '') then
    begin
      for i := 1 to ErgebnisGrid.RowCount - 1 do
      begin
        mPaNrVorgabe := ErgebnisGrid.Cells[cGridErgebnis_PaNr, i];
        if (Trim(mPaNrVorgabe) <> '') then
          break;
      end;
    end;

    st := Ups(Strip(InputBox(sx1(gx('2659:Suche nach einer %1-Nummer'), cxPA),
              sx1(gx('2660:Geben Sie die gesuchte %1-Nummer ein:'), cxPA), mPaNrVorgabe)));

    if Lefts(st, cxPAl) = cxPA then
      Delete(st, 1, cxPAl);
    PaNr := Vali(st);
    if PaNr <= 0 then
      exit;
    j := FaktuVz.ReadInt(PaNr);
    if j = 0 then
    begin
      ZurInfo(sx2(gx('2661:Die %2-Nr. %1 existiert nicht.'), Stri(PaNr), cxPA));
      exit;
    end;
    fSeek(fFaktu, j);
    fRead(fFaktu, FaktuSatz);
    GetKunde(FaktuSatz.KuNr, KuSatz);
    Stl := TStringlist.create;
    ms := TMemorystream.create;
    st := GetProbenKey(FaktuSatz.KuNr, FaktuSatz.PiDat, 0); // 8+6+4
    ProbenVz.GetTeilSatznrListe(st, 8 + 6, ms);
    mEvalData := TEvalData.create;
    new(mPruefArr);
    try
      for h := 0 to (ms.Size div 4) - 1 do
      begin
        ms.Position := h * 4;
        ms.Read(sn, 4);
        LoadProbe(sn, PiSatz);
        FillChar(mPruefArr^, Sizeof(mPruefArr^), 0);
        Calls.LoadPruefArr(PiSatz, mPruefArr);

        mProbe := nil;
        b := false;
        for i := 1 to Length(mPruefArr^) do
        begin
          if mPruefArr^[i].PaNr = PaNr then
          begin
            if not Assigned(mProbe) then
            begin
              mProbe := TProbe.create;
              mProbe.LadisProbe := PiSatz;
              mProbe.SatzNr := sn;
              mProbe.PruefsatzListe.Clear;
            end;

            mPruefSatz := TPruefsatz.CreateSimple;
            mPruefSatz.LadisPruefsatz := mPruefArr^[i];
            mPruefSatz.LadisTermin := PiSatz.PruefAuftrag[i].TerminDat;
            mProbe.PruefsatzListe.Add(mPruefSatz);
            b := true;
          end;
        end; // for

        if Assigned(mProbe) then
        begin
          mProbe.SortTermin;
          mProbenListe.Add(mProbe);
        end;

        if b then
          Stl.Add('000:' + Stri(sn)); // ist dabei, lfd. Daten
      end;
      mj := GetMjAusDat(FaktuSatz.PiDat);
      OpenArchiv(mj);
      ArProbenVz.GetTeilSatznrListe(st, 8 + 6, ms);

      for h := 0 to (ms.Size div 4) - 1 do
      begin
        ms.Position := h * 4;
        ms.Read(sn, 4);
        LoadArProbe(sn, PiSatz);
        FillChar(mPruefArr^, Sizeof(mPruefArr^), 0);
        Calls.LoadPruefArr(PiSatz, mPruefArr);
        mProbe := nil;
        b := false;
        for i := 1 to Length(mPruefArr^) do
        begin
          if mPruefArr^[i].PaNr = PaNr then
          begin
            if not Assigned(mProbe) then
            begin
              mProbe := TProbe.create;
              mProbe.LadisProbe := PiSatz;
              mProbe.SatzNr := sn;
              mProbe.PruefsatzListe.Clear;
            end;

            mPruefSatz := TPruefsatz.CreateSimple;
            mPruefSatz.LadisPruefsatz := mPruefArr^[i];
            mPruefSatz.LadisTermin := PiSatz.PruefAuftrag[i].TerminDat;
            mProbe.PruefsatzListe.Add(mPruefSatz);
            b := true;
          end;
        end; // for

        if Assigned(mProbe) then
        begin
          mProbe.SortTermin;
          mProbenListe.Add(mProbe);
        end;

        if b then
          Stl.Add(Rights('000' + Stri(mj), 3) + ':' + Stri(sn));
        // ist dabei, Archiv
      end;

    finally
      Dispose(mPruefArr);
    end;
    ms.Free;

    if mProbenListe.Count = 0 then
    begin
      ZurInfo(gx('2668:Es ist kein Datensatz zu finden.'));
      exit;
    end;

    Drucker := TDru.create();
    try
      Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
      Drucker.Reset($10); // geä. wg. Druck mit Archivierung
      Drucker.Titel := gx('2806:PI-Begleitschein');
      { DONE -cDruckeProbenBegleitscheine : DruckeProbenBegleitscheine }
      mProbenListe.Sort(TProbenListe.TSortPi.create);
      for i := 0 to mProbenListe.Count - 1
      do begin
        // Sortierte Daten an Druck-Routine uebergeben
        PiSatz := mProbenListe[i].LadisProbe;
        DruckeProbenBegleitscheine(PiSatz,
                                   Drucker,
                                   false,
                                   PaNr,
                                   mProbenListe[i]);
        PiSatz.DruckKz := PiSatz.DruckKz or cPGS_DruckKz;
        mProbenListe[i].LadisProbe := PiSatz;
        mProbenListe[i].SaveProbe;
      end; // while

      Drucker.Print;
    finally
      mEvalData.Free;
      Drucker.Free;
    end;

    Stl.Free;
    Load;
  finally
    FreeAndNil(mProbenListe);
  end;
end;

procedure TProbeEin.AnalyseHinzuClick(Sender: TObject);
var
  i, j, k, mx, Control: integer;
  b, mOrgSchwermetalleVorbelegen: boolean;
  d: TTag;
  Match: TMatchAuswahl;
  AnSatz: AnalyseType;
  PrSatz: PruefType;
  arr: array [1 .. MaxPruefItems] of integer;
  mMsg: TMessage;
  mTmpProbe: ProbenType;
  // Kundenauftrag : Char30;
  mOk: boolean;
  mPI64: Int64;
  mEvalData: TEvalData;
  mProbe: TProbe;
  mKuSatz: KundenType;
  mMerkProbenSatz: ProbenType;
begin
  mMerkProbenSatz := Data;
  // j:=ErgebnisGrid.Selection.Top;
  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData := TEvalData.create;
  mProbe := TProbe.create;
  try
    j := ErgebnisGrid.Row;
    if (j < 1) or (j > MaxPruefAuftrag)
    then exit;

    if Calls.CheckZugriffT(65) = false
    then exit;

    mOk := false;
    if Data.PruefAuftrag[j].Art > 0 then
    begin
      j := 0;
      for j := 1 to MaxPruefAuftrag do
      begin
        if (Data.PruefAuftrag[j].Art = 0) then
        begin
          mOk := true;
          break;
        end; // if
      end;

      if not mOk then
      begin
        LadisMessage([Format('Es können maximal %d Analysen', [MaxPruefAuftrag]), 'in die Probe aufgenommen werden!']);
        exit;
      end; // if

      // MD 24.11.2011 Beginn
      if j > 1 then
      begin
        GetPruefung(Data.PiDat, Data.PiLfd, j - 1, PrSatz);
        if (Main.gKundenAuftrag = '')
        and (Length(Strip(PrSatz.KundenAuftrag)) <> 0) // MD 16.01.2012
        then Main.gKundenAuftrag := PrSatz.KundenAuftrag // MD 31.01.2012
        else if (Main.gKundenAuftrag <> '')
        and (Length(Strip(PrSatz.KundenAuftrag)) <> 0) // MD 31.01.2012
        then Main.gKundenAuftrag := PrSatz.KundenAuftrag // MD 31.01.2012
        else Main.gKundenAuftrag := '';
      end;
      // MD 24.11.2011 Ende
      ErgebnisGrid.Row := j;
      ErgebnisGrid.Repaint;
    end;
    if Data.Abgeschlossen = 1 then
    begin
      WinClr(gx('2842:Probenabschluss berücksichtigen'));
      WinSet(gx('2843:Diese Probe ist bereits abgeschlossen.'));
      WinSet(gx('2844:Wenn Sie jetzt weitermachen, wird das Gesamtergebnis zurückgesetzt'));
      WinSet(gx('2845:und erst wieder bestimmt, wenn die neue Analyse fertig eingegeben'));
      WinSet(gx('2846:und der letzte Prüfbericht gedruckt wurde.'));
      WinSet(gx('2847:Möchten Sie wirklich weitermachen ?'));
      WinShowIcon(3, 3, Control);

      if Control <> 0
      then exit;
    end;//if

    // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
    if Data.PruefAuftrag[j].Status = 2 then
    begin
      ZurInfo(gx('2848:Dieser Prüfauftrag ist bereits erledigt !'));
      exit;//if
    end;

    { 11.11.2010 hier per Match eine Auswahl zulassen und komplett einfügen }
    Application.CreateForm(TMatchAuswahl, Match);
    try
      Match.SuchStr := ErgebnisGrid.Cells[cGridErgebnis_Oberbegriff, j];
      Match.SuchStrukturKey := Data.StrukturKey;
      // nur die Analysen anzeigen, die passen
      Match.Init(1, 0);

      TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
      Match.ShowModal;
      if Match.SuchNummer > 0 then
      begin
        if Assigned(FUniLabSql)
        and not checkAnalyseCSM(mPI64, Match.SuchNummer)
        then exit;

        // Benötigt der aktuelle Kunde die Daten im Heristo-Format?
        if KuSatz.Heristo
        then begin
          // Der aktuelle Kunde benötigt die Daten im Heristo-Format.
          FillChar(mTmpProbe, Sizeof(mTmpProbe), 0);
          // Die aktuellen Analyse-Nummer in die Analyse-Nummer des ersten Prüfauftrages des temporären Probensatzes kopieren
          mTmpProbe.PruefAuftrag[1].Art := Match.SuchNummer;
          // THeristoData.PruefeHeristoParameter prüft, ob alle für Parameter aller Analysen der Probe die
          // entsprechenden Heristo-Parameter hinterlegt sind.
          // Da in dem temporären Probensatzes nur die erste Analyse gesetzt ist, wird auch nur deren Parameter geprüft.
          // Sind die Parameter der aktuellen Analyse im Heristo-Format hinterlegt?
          if not THeristoData.PruefeHeristoParameter(mTmpProbe) then
          begin
            // Die Parameter der aktuellen Analyse sind nicht im Heristo-Format hinterlegt.
            LadisMessage(Format('Kunde "%s" benötigt die PB-Daten im Heristo-Format.'
                                +#13#10 + 'Vorgang wird abgebrochen!', [Strip(KuSatz.Firma)]));
            exit;
          end;
        end;

        Data.PruefAuftrag[j].Art := Match.SuchNummer;
        Data.Gesamtergebnis := 0;
        Data.Abgeschlossen := 0;
        Data.PruefAuftrag[j].Status := 0;
        Data.PruefAuftrag[j].PruefErgebnis := 0;
        Data.PruefAuftrag[j].Abgesendet := 0;
        AbschlussLabel.Visible := false;
        GetAnalyseart(Data.PruefAuftrag[j].Art, AnSatz);
        d := DatumVali(Datum);

        // Vorläufiger Wert
        // Wird weiter unten nochmal geprüft und evtl. geändert.
        // Siehe "TProbe.StaticEvalLetztenTermin"
        Data.PruefAuftrag[j].TerminDat := TKalenderData.KalkTermin(AnSatz.Nummer,
                                                                   FHeute,
                                                                   Data.TerminDat,
                                                                   TProbenTermin.StaticErmittleTerminTage(self.getStandardTerminTage));
        TProbenTermin.StaticEvalLetztenTermin(Data);
        Data.PruefAuftrag[j].TerminZeit := ZeitVali(IntTerminZeit.Text);
        ResetPruefauftragGedruckt;
        try
          if AnSatz.Unterauftrag = 1
          // Termin einpflegen ab 23.07.2007, hier für Neueinträge per Rechtsklick
          then UnterauftragTerminBelegen(j, AnSatz);
        except
          ZurInfo(gx('2849:Der Unterauftrag-Termin kann nicht belegt werden.'));
        end;

        if fArchivMj > 0 then
        begin
          // hier alle PB-Analysen und PI-Rumpf aus dem Archiv holen, im laufenden Teil speichern, im Archiv löschen
          // und das Kennzeichen "abgeschlossen" wieder wegnehmen
          { TODO -cDoppelte Proben : MovePiArchivToLfd }
          // einmal komplett ummodeln und neues snr+ArchivMJ merken
          // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
          // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
          if not(TReturnCheck.StaticCheck(MovePiArchivToLfd(Data.PiDat,
                                                            Data.PiLfd,
                                                            fSatzNr,
                                                            fArchivMj,
                                                            SaveArProbeMitCheck)))
          then begin
            Data := mMerkProbenSatz;
            exit;
          end; //if

          LoadProbe(fSatzNr, Data); // aus dem neuen Datenspeicher holen
          // trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' wurde wieder geöffnet, Analyse hinzugefügt.');
        end;


        if (fArchivMj = 0)
        then SaveProbe(fSatzNr,
                       Data,
                       ProbenAnalysenListe);

        GetKunde(GetKuNrFuerAuftrag(j, Data), mKuSatz);
        // Fuer den PB-Versand
        mEvalData.PruefsatzListe.Add(TPruefsatz.create(PrSatz, TAnalyse.create(AnSatz), TKunde.create(mKuSatz)));
        // Fuer die Prognose
        if not Assigned(mProbe.KundenListe.FindByKundeNr(mKuSatz.Nummer))
        then mProbe.KundenListe.Add(TKunde.create(mKuSatz));
        // Methode TEvalDB.AddPruefsatz ist statisch.
        // Sie hängt an die Stringlist im Parameter ein Object, das den Record "PSatz" beinhaltet.
        TEvalDB.AddPruefsatz(PrSatz,
                             mEvalData.PruefListe,
                             TAktion.akKeine,
                             Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)));

        mProbe.LadisProbe := Data;
        if (mProbe.KundenListe.Count > 0)
        then TPrognose.StaticDoPrognose(mProbe,
                                        Zugriff.Nummer,
                                        false (*Ohne Prognose-Protokoll *));

        mEvalData.Probe.LadisProbe := Data;

        mEvalData.MessageWin := Handle;
        PostMessage(Application.MainFormHandle,
                    cOnEvalDB_Call,
                    integer(mEvalData),
                    Integer(cEvalDataFreeMem));
        InitProbenAnalysen(mKuSatz);

        mx := 0;
        Clear(arr, Sizeof(arr));
        for i := 1 to MaxPruefItems do
          if AnSatz.Teil[i].FixListeNr > 0 then
          begin
            b := false;
            for k := 1 to mx do
              if arr[k] = AnSatz.Teil[i].FixListeNr then
                b := true;
            if b = false then
            begin
              mx := mx + 1;
              arr[mx] := AnSatz.Teil[i].FixListeNr;
            end;
          end;
        PbAnlegen(Data.PiDat, Data.PiLfd); // PbAnlegen
        for k := 1 to mx do
        begin
          // hier jetzt Prüfsatz lesen, Metalle eintragen, speichern
          FixListeAbfrage(arr[k], AnSatz, Data, j);
          // für die j. Analyse die FixParameter abfragen
        end;
        // GetPruefung(Data.PIDat,Data.PILfd,j,PrSatz);

        if Assigned(FUniLabSql) and checkAuftragCSM(Data, j) then
        begin
          for k := 1 to MaxPruefAuftrag do
          begin
            if (Data.PruefAuftrag[k].Art > 0) then
            begin
              // TdUniLabSql.AddAuftrag(Data,
              // mPI64,
              // Data.PruefAuftrag[j].Art,
              // Trim(Strip(Zugriff.Vorname)+' '+Strip(Zugriff.Nachname)));
              mMsg.Msg := cUniLabRefresh;
              MessageAllForms(mMsg, []);
              break;
            end;
          end;
        end;
        Load;
        ShowCSM();
      end;
    finally
      Match.Free;
    end;
  finally
    mProbe.Free;
  end;
  PostMessage(Handle, cProbeGridRefresh, 0, 0);
end;

procedure TProbeEin.AnalyseperMatchcodesuchenF81Click(Sender: TObject);
var
  st: string;
  AnSatz: AnalyseType;
  Match: TMatchAuswahl;
begin
  if not(Sender is TEdit) and not(Sender = WdGrid) then
    exit;
  if Data.Abgeschlossen > 2 then
  begin
    ZurInfo(gx('2940:Dieser Prüfauftrag ist bereits erledigt !'));
    exit;
  end;
  if Sender = WdGrid then
    st := WdGrid.Cells[2, WdGrid.Row]
  else
    st := (Sender as TEdit).Text;
  GetAnalyseart(ValNr(st), AnSatz);
  // 11.11.2010 hier per Matchauswahl eine Analyse hinzufügen

  Application.CreateForm(TMatchAuswahl, Match);
  Match.SuchStr := Strip(AnSatz.Oberbegriff);
  Match.SuchStrukturKey := Data.StrukturKey;
  // nur die Felder anzeigen, die passen
  Match.Init(1, 0);

  Match.ShowModal;
  if Match.SuchNummer > 0 then
  begin
    GetAnalyseart(Match.SuchNummer, AnSatz);
    if Sender = WdGrid
    then WdGrid.Cells[2, WdGrid.Row] := Stri(AnSatz.Nummer) + ' ' + Strip(AnSatz.Oberbegriff)
    else begin
      st := Stri(AnSatz.Nummer) + ' ' + Strip(AnSatz.Kurztext);
      (Sender as TEdit).Text := st;
    end;
  end;
  Match.Free;
end;

procedure TProbeEin.AnalyseWeg1Click(Sender: TObject);
var
  f, i, sn, Control, j, mVon, mBis: integer;
  mPruefKey: string;
  mMsg: TMessage;
  mLadisPruefSatz: PruefType;
  mEvalData: TEvalData;
  mKuSatz: KundenType;
  mProbe: TProbe;
  mTempPruefEinzel: TPruefEinzel;
  mPruefSatz: TPruefsatz;
//  mProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData;
  mProbenAnalysePA: TProbenAnalysePA;
  mKundeInZeile: KundenType;
  mNeuErstelltePB: TPBneuErstelltList;
  mBrukerDateiName: string;
begin
  if Data.Abgeschlossen = 1
  then exit;

  mVon := ErgebnisGrid.Selection.Top;
  mBis := ErgebnisGrid.Selection.Bottom;

  if (mVon = 0) and (mBis = 0) then
  begin
    mVon := ErgebnisGrid.Row;
    mBis := ErgebnisGrid.Row;
  end;

  if not FOhneFrageLoeschen
  then begin
    WinClr(gx('2863:Prüfauftrag entfernen'));
    WinSet('Die ausgewählten Prüfaufträge aus dieser Liste wirklich entfernen ?');
    WinShowIcon(3, 3, Control);

    if Control <> 0
    then exit;
  end;

  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData := TEvalData.create;
  try
    for j := mVon to mBis do
    begin
      i := j; // ErgebnisGrid.Row;

      if (i < 1) or (i > MaxPruefAuftrag)
      then exit;

      if Calls.CheckZugriffT(62) = false
      then exit;

      if (Data.PruefAuftrag[i].Art > 0) and (Data.PruefAuftrag[i].Status = 2)
      then begin
        // ZurInfo(gx('2862:Dieser Prüfauftrag ist bereits abgeschlossen.'));
        ZurInfo(Format('Prüfauftrag %d ist bereits abgeschlossen.', [i]));
        continue;
      end;

      // Speicher-Freigabe erfolgt in Message-Procedure "TMain.DelProbenAnalysePA"
      //mProbenAnalysePA_ThreadData:= TProbenAnalysePA_ThreadData.Create;
//        mProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste.Add(TProbenAnalysePA.Create(Data.PruefAuftrag[i].PaNr,
//                                                                                      fPI64,
//                                                                                      i, // Ulfd
//                                                                                      Data.PruefAuftrag[i].Art,
//                                                                                      KuSatz.Nummer
//                                                                                      ));
//        PostMessage(Application.MainFormHandle,
//                    cDelProbenAnalysePA,
//                    integer(mProbenAnalysePA_ThreadData), 0);

      fProbeManager.ProbeData.LoescheSafePAPIAnalyse_PI_Ulfd(IntToStr(fPI64),i);
      Clear(Data.PruefAuftrag[i], Sizeof(Data.PruefAuftrag[i]));
      mPruefKey := GetPruefKey(Data.PiDat, Data.PiLfd, i);
      sn := PruefVZ.ReadStr(mPruefKey);
      if sn > 0 then
      begin
        fSeek(fPruef, sn);
        fRead(fPruef, mLadisPruefSatz);
        mPruefSatz := TPruefsatz.CreateSimple();
        mPruefSatz.LadisPruefsatz := mLadisPruefSatz;
        mPruefSatz.WennDannNr := Data.PruefAuftrag[i].WennDannTabNr;
        mPruefSatz.NachuntersuchNr := Data.PruefAuftrag[i].NachuntersuchNr;
        PruefVZ.DeleteStr(mPruefKey, sn); // Schlüssel wegnehmen
        mEvalData.LoeschPruefsatzListe.Add(mPruefSatz);
        // Prüfen, ob die Ergebnis-Fenster geöffnet sind
        for f := 0 to Screen.FormCount - 1 do
        begin
          if not(Screen.Forms[f] is TPruefEinzel)
          then continue;

          mTempPruefEinzel := TPruefEinzel(Screen.Forms[f]);
          if (GetPruefKey(mTempPruefEinzel.PSatz.PiDat,
                          mTempPruefEinzel.PSatz.PiLfd,
                          mTempPruefEinzel.PSatz.ULfd)= mPruefKey)
          then begin
            mTempPruefEinzel.Close;
            break;
          end;
        end; // for


        // Falls es sich um eine Bruker-Analyse (NMR) handelt, muss die eventuell vorhandene Bruker-Datei aus dem Out-Ordner gelöscht werden.
        if TAnalyseDB.StaticIsBruker(mPruefSatz.LadisPruefsatz.Analyseart)
        then begin
          if Main.PbVersandManager.FindBrukerPDF(fPI64,
                                                 TKonfig.StaticHoleBrukerOrdner(),
                                                 mBrukerDateiName)
          then begin
            mBrukerDateiName := TPath.Combine(Main.PbVersandManager.OutOrdner, TPath.GetFileName(mBrukerDateiName));
            if FileExist(mBrukerDateiName)
            then DeleteFile(mBrukerDateiName);
          end;
        end;//if

        DeleteDatenSatz(fPruef, sn);
        ProbenAnalysenListe.Loesche(fPI64, mLadisPruefSatz.ULfd);
        fProbeManager.ProbeData.LoescheProbenAnalyse(fPI64,mLadisPruefSatz.ULfd);
        fProbeManager.LadeProbenAnalysen(fPI64,
                                         [], // Keine PDF- oder Json-Daten laden
                                         [THoneytraceActive.htaAktiv]
                                         );

        // Genehmigung in Array "PruefAuftrag" zurücksetzen
        Data.PruefAuftrag[i].Genehmigt := 0;
        // Datensatz aus der DB-Tabelle "wpruef_inout" löschen
        TLaborDatum.StaticLoescheLaborzeit(fPI64, i);
        // Der Datensatz mit dem Schlüssel PI und Ulfd wird in der Tabelle „wpbVerlauf“ gelöscht.
        TSyncData.StaticLoescheGenehmigung(mPruefKey, i);
        TSyncData.StaticSetGenehmigt( mPruefKey,
                                      i, // aUlfd
                                      0, // aPbNr
                                      0, // aPbKorrNr,
                                      0, // -> Nicht genehmigt
                                      Zugriff.Nummer, 0, // aDatum
                                      TGenehmigungAenderStatus.genKeineAenderung);

        if Assigned(FUniLabSql) then
        begin
          FUniLabSql.deleteAnalyse(FUniLabSql.sucheAuftrag(GetPiKey(Data.PiDat, Data.PiLfd), i));
          mMsg.Msg := cUniLabRefresh;
          MessageAllForms(mMsg, []);
        end;
      end;

      Merk := Data;
    end; // for

    ResetPruefauftragGedruckt;
    TProbenTermin.StaticEvalLetztenTermin(Data);
    SaveProbe(fSatzNr,
              Data,
              ProbenAnalysenListe);
    Load;
    DoMemTablePA;
    GetKunde(Data.KundenNummer0, mKuSatz);
    mEvalData.Probe.LadisProbe := Data;
    mEvalData.Probe.KundenListe.Add(TKunde.create(mKuSatz));
    mEvalData.MessageWin := Handle;
    PostMessage(Application.MainFormHandle,
                cOnEvalDB_Call,
                integer(mEvalData),
                integer(cEvalDataFreeMem));
  finally
    ErgebnisGrid.Selection := cNoSelection;
  end;
end;

procedure TProbeEin.AuftragsbestaetigungClick(Sender: TObject);
// ab 27.04.07
var
  i, j, k, l, pn, nr, sn, NeuNr, PaNr, PaAnz, ArtNr, ze, Control, PaketNr,
    PaketLfd: integer;
  st, sh, fn, ky, LastSt: astring;
  r, r1: real;
  Termin, PaDat: TTag;
  amj: TMonatJahr;
  PdfFlag, found: boolean;
  NurAuftrag: boolean;
  PaUsed, PiUsed, NeuPiFlag, NichtOk: boolean;
  n64, br64: Int64;
  Stl: TStringlist;
  hStl: TStringlist;
  Data: AuftragType_Ladis;
  FaSatz: FaktuType;
  AuSatz: AuftragPostenType;
  KuSatz: KundenType;
  PrSatz, PiSatz: ProbenType;
  PSatz: PruefType;
  ms: TMemorystream;
  MerkMs: TMemorystream;
  MerkStl: TStringlist;
  // PPruefArr : PPruefArrayType;
  AnSatz: AnalyseType;
  FaktuSatz: FaktuType;
  PaketSatz: PaketType;
  // AuftragNrVz : TMVerz;
  fAuftrag: integer;
  PaketArr: array [1 .. MaxPruefAuftrag] of record PaketNr, LfdNr: integer;
  pbnr: char20;
end;
PaZuordnung:
array [1 .. MaxPruefAuftrag] of integer;
Combo:
TComboAuswahl;
Drucker:
TDru;
ParaFixSatz:
ParaFixType; // MD 03.08.2012
ParaEintrag:
boolean; // MD 03.08.2012
BestGrSt:
astring; // MD 03.08.2012
PiList:
TStringlist; // MD 30.08.2012
Archiv:
boolean; // MD 30.08.2012
Land:
astring; // MD 03.12.2013

procedure AddZeile(ArtNr: integer; st: astring; LOQ: astring; Preis: real;
  Bold: byte); // MD 03.08.2012
begin
  Clear(AuSatz, Sizeof(AuSatz));
  SetStr('', AuSatz.Einheit, Sizeof(AuSatz.Einheit));
  SetStr(st, AuSatz.Bezeichnung, Sizeof(AuSatz.Bezeichnung));
  AuSatz.LaNummer := ArtNr;
  AuSatz.Einzelpreis := Preis;
  AuSatz.RabattPreis := Termin; // außerhalb gesetzt
  SetStr(LOQ, AuSatz.LOQ_Unit, Sizeof(AuSatz.LOQ_Unit)); // MD 03.08.2012
  AuSatz.Bold := Bold;
  if ArtNr < 0 then
  begin
    AuSatz.PaketFlag := 1;
    AuSatz.LaNummer := -ArtNr;
  end;
  {
    if Preis<>0
    then
    begin
    AuSatz.Menge:=1;
    AuSatz.RabattProzent:=KuSatz.RabattProzent;
    if AnSatz.MaxRabatt>0
    then if AuSatz.RabattProzent>AnSatz.MaxRabatt then AuSatz.RabattProzent:=AnSatz.MaxRabatt;
    AuSatz.MwstKz:=KuSatz.MwstKz;
    if PPruefArr^[ze].Unterauftrag=1 then AuSatz.RabattProzent:=0; // kein Rabatt bei Unterauftrag
    if AuSatz.RabattProzent<>0
    then Preis:=Round(Preis-Round(Preis*AuSatz.RabattProzent/100));
    AuSatz.GesamtNetto:=Val64(Rdm(Preis));
    {if AuSatz.MwstKz=0
    then AuSatz.GesamtBrutto:=AuSatz.GesamtNetto
    else AuSatz.GesamtBrutto:=Val64(Rdm(Preis*(100+Fix.FixData.MwStSatz[1])/100));
    end;  { }
  ms.Write(AuSatz, Sizeof(AuSatz));
end;

procedure PaketDurchsuchen;
var
  i, j, k, l, ze, pn, sn: integer;
  b, found: boolean;
  st: astring;
  PaketSatz: PaketType;
  harr: array [1 .. 15] of integer;
  harn: array [1 .. 15] of integer;
  Stl: TStringlist;
begin
  Clear(PaketArr, Sizeof(PaketArr));
  if DatumVali(Datum) < DatumGeti(1, 4, 2010) then
    exit;
  Stl := TStringlist.create;
  PaketVz.FirstInt(pn, sn, found);
  while found do
  begin
    LoadPaket(sn, PaketSatz);
    j := 0;
    for i := 1 to 15 do
      if PaketSatz.AnalyseArr15[i].E[1] > 0 then
        j := j + 1;
    b := false;
    for i := 1 to 10 do
      if PaketSatz.NurKunde[i] > 0 then
        b := true; // einschränkung vorhanden
    if b // evtl. nicht nehmen
    then
      for i := 1 to 10 do
        if PaketSatz.NurKunde[i] = KuSatz.Nummer then
          b := false;
    if b = false then
    // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
      Stl.Add(Rights('0' + Stri(j), 2) + Rights('00000000' + Stri(pn), 8));
    PaketVz.NextInt(pn, sn, found);
  end;
  Stl.Sort;
  for k := Stl.Count - 1 downto 0 do
  // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket)
  begin // prüfe ein Paket, ob es vorhanden ist
    GetPaket(ValNr(Copy(Stl[k], 3, 8)), PaketSatz);
    Clear(harr, Sizeof(harr));
    Clear(harn, Sizeof(harn));
    for j := 1 to 15 do
    begin
      harr[j] := -1; // muss nicht vorhanden sein, nicht definiert
      if PaketSatz.AnalyseArr15[j].E[1] > 0 then
      begin
        harr[j] := 0; // nicht vorhanden, ist zu suchen
        for ze := 1 to MaxPruefAuftrag do
          if PaketArr[ze].PaketNr = 0
          // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
          then
            if PrSatz.PruefAuftrag[ze].Art > 0 then
              if (PrSatz.PruefAuftrag[ze].Status in [1, 2])
              // 1=erfaßt, 2=fertig, 3=deaktiviert
                or ((PrSatz.PruefAuftrag[ze].Status = 0) and NurAuftrag)
              // zusätzlich ab 2.9.06
              then
                if PrSatz.PruefAuftrag[ze].PaNr = PaNr then
                  if (PrSatz.PruefAuftrag[ze].PBDat = 0) and (NurAuftrag = false)
                  then
                    NichtOk := true
                  else
                    for l := 1 to 10 do // 10 oder-Verknüpfungen möglich
                      if (PrSatz.PruefAuftrag[ze].Art div 10)
                        = (PaketSatz.AnalyseArr15[j].E[l] div 10)
                      // MD 05.06.2013
                      then
                      begin
                        harr[j] := PaketSatz.Nummer;
                        harn[j] := ze;
                      end;
      end;
    end;
    b := true;
    for i := 1 to 15 do
      if harr[i] = 0 then
        b := false;
    if b then
    begin
      j := 0;
      for i := 1 to 15 do
        if harr[i] > 0 then
        begin
          ze := harn[i];
          PaketArr[ze].PaketNr := PaketSatz.Nummer;
          j := j + 1;
          PaketArr[ze].LfdNr := j; // zur Kennung, nur bei 1 wirklich anzeigen
          st := GetPiKey(PrSatz.PruefAuftrag[ze].PBDat,
            PrSatz.PruefAuftrag[ze].PBLfd);
          SetStr(st, PaketArr[harn[i]].pbnr, Sizeof(PaketArr[harn[i]].pbnr));
        end;
    end;
  end;
end;

procedure Pruefung1(amj: TMonatJahr; sn: integer; PrSatz: ProbenType);
// trägt passende Sätze in MerkStl() ein
var
  ze: integer;
begin
  PaketDurchsuchen;
  // 03.08.2011 baut Array auf, versucht Paketpreise zu ermitteln

  for ze := 1 to MaxPruefAuftrag do
    if PrSatz.PruefAuftrag[ze].Art > 0 then
      if (PrSatz.PruefAuftrag[ze].Status in [1, 2])
      // 1=erfaßt, 2=fertig, 3=deaktiviert
        or ((PrSatz.PruefAuftrag[ze].Status = 0) and NurAuftrag)
      // zusätzlich ab 2.9.06
      then
      begin
        if PrSatz.PruefAuftrag[ze].PaNr = PaNr then
          if (PrSatz.PruefAuftrag[ze].PBDat = 0) and (NurAuftrag = false) then
            NichtOk := true
          else // muss mindestens existieren
          begin
            MerkStl.Add(GetPiKey(PrSatz.PiDat, PrSatz.PiLfd) + // 10
              Rights('0000000' + Stri(PaketArr[ze].PaketNr), 8) + // 8
              Rights('0' + Stri(PaketArr[ze].LfdNr), 2) + // 2
              Rights('000' + Stri(ze), 2) + // 2
              Rights('000' + Stri(amj), 4) + // 4
              Rights('00000' + Stri(sn), 6) + // 6
              Rights('0000000' + Stri(PrSatz.PruefAuftrag[ze].Art), 8)); // 8
          end;
      end;
end;

procedure ZeileAufbereiten(sh: ansistring);
var
  j: integer;
  st: astring;
begin
  hStl.Clear;
  sh := LStrip(sh);
  while Pos('  ', sh) > 0 do
    Delete(sh, Pos('  ', sh), 1); // alle Doppelblanks weg
  st := '';
  while Length(sh) > 0 do
  begin
    j := Pos(' ', sh);
    if j = 0 then
      j := Length(sh) + 1;
    if (GetArialTextLen(36, 0, 0, 0, st + ' ' + Copy(sh, 1, j - 1)) > 6.5) or
      (Length(st + ' ' + Copy(sh, 1, j - 1)) > 60) // 11.08.2011 ES
    then // Zeile wird sonst zu lang
    begin
      if Length(st) > 0 then
        hStl.Add(st);
      st := Copy(sh, 1, j - 1); // ohne Blank übernehmen
    end
    else
    begin
      if Length(st) > 0 then
        st := st + ' '; // ein Blank hinzufügen
      st := st + Copy(sh, 1, j - 1); // ohne Blank hinzufügen
    end;
    Delete(sh, 1, j);
  end;
  if Length(st) > 0 then
    hStl.Add(st);
end;

{ function Metallpreis(MetallNr:integer) : real;
  var i : integer;
  fn : string;
  Stl : TStringlist;
  begin
  Result:=0;
  fn:=NormDirVz+'METALLE.TXT';
  if FileExists(fn)=false then exit;
  Stl:=TStringlist.Create;
  Stl.LoadFromFile(fn);
  for i:=0 to Stl.Count-1 do
  if ValNr(Stl[i])=MetallNr
  then
  begin
  fn:=Stl[i];
  if Pos('|',fn)>0 then Delete(fn,1,Pos('|',fn)) else fn:='';  // D weg
  if Pos('|',fn)>0 then Delete(fn,1,Pos('|',fn)) else fn:='';  // E weg
  Result:=Valr(fn);  // 3. Parameter bleibt übrig
  break;
  end;
  Stl.Free;
  end;  { }
begin
  if Calls.CheckZugriffT(101) = false then
    exit;
  NurAuftrag := true;
  PdfFlag := Sender = AuftragsbestaetigungPDF;
  PiList := TStringlist.create;

  st := gx('2957:Neue Auftragsbestätigung');
  PrSatz := self.Data;
  Stl := TStringlist.create;
  for i := 1 to MaxPruefAuftrag do
  begin
    PaZuordnung[i] := PrSatz.PruefAuftrag[i].PaNr;
    if PaZuordnung[i] > 0 then
      if Stl.IndexOf(Stri(PaZuordnung[i])) < 0 then
        Stl.Add(Stri(PaZuordnung[i]));
  end;
  Stl.Sort;
  if Stl.Count = 0 then
  begin
    Stl.Free;
    ZurInfo(gx('2958:Es ist noch keine PA-Nummer vergeben worden.'));
    exit;
  end;
  PaNr := ValNr(Stl[0]);
  if Stl.Count > 1 then
  begin
    Application.CreateForm(TComboAuswahl, Combo);
    Combo.Caption := gx('2959:PA-Nummer auswählen');
    Combo.ComboBox.Items.AddStrings(Stl);
    Combo.InfoLabel.Caption := gx('2960:Wählen Sie hier eine PA-Nummer aus:');
    Combo.ShowModal;
    if Combo.Ergebnis > 0 then
      PaNr := Combo.Ergebnis
    else
      PaNr := 0;
  end;
  Stl.Free;
  if PaNr = 0 then
    exit;
  nr := FaktuVz.ReadInt(PaNr);
  if nr = 0 then
  begin
    ZurInfo(sx1(gx('2961:Die PA-Nr. %1 ist nicht in der Kartei vorhanden.'),
      Stri(PaNr)));
    exit;
  end;
  // 03.08.2011 ES
  ReadDatenSatz(fFaktu, nr, FaSatz);
  PaDat := FaSatz.PiDat; // kann nur mit diesem Datum existieren

  pn := PrSatz.KundenNummer0;
  for i := 1 to MaxPruefAuftrag do
    if PaZuordnung[i] = PaNr
    // ab 30.06.2008 auf diverse Kunden prüfen und zuordnen
    then
    begin
      if PrSatz.PruefAuftrag[i].FuerKunde = 1 then
        pn := PrSatz.KundenNummer1;
      if PrSatz.PruefAuftrag[i].FuerKunde = 2 then
        pn := PrSatz.KundenNummer2;
      break;
    end;
  i := KundenNrVz.ReadInt(pn);
  if i = 0 then
  begin
    ZurInfo(gx('2962:Die Kundennummer ') + Stri(pn) +
      gx('2963: ist nicht ok.'));
    exit;
  end;
  LoadKunde(i, KuSatz);
  if FaSatz.KuNr <> KuSatz.Nummer then
  begin
    ZurInfo(gx('2962:Die Kundennummer ') + Stri(pn) +
      gx('2963: ist nicht ok.'));
    exit;
  end; // doppelte Texte!!

  Show;
  ActJob(NetJobNr, self);

  Clear(Data, Sizeof(Data));
  Data.Nummer := 0; // noch, erst vorm Speichern festlegen!
  Data.Aenderungsdat := Now;
  Data.BestellDat := DatumVali(Datum);
  Data.FibuFertig := 1;
  Data.Erledigt := 0;
  Data.RechDat := DatumVali(Datum);
  Data.KuNummer := pn;
  GetKunde(pn, KuSatz);
  st := Strip(Copy(KuSatz.KKuerzel, 1, 13)) + ' ' + cxPA + Stri(PaNr);
  SetStr(st, Data.Kuerzel, Sizeof(Data.Kuerzel));
  Data.KuName1 := KuSatz.Firma;
  SetStr(KuSatz.Zusatz1, Data.KuName2, Sizeof(Data.KuName2));
  Data.KuName3 := KuSatz.Zusatz2; // zusätzlich ab 06.09.06
  SetStr(KuSatz.KStrasse, Data.KuStrasse, Sizeof(Data.KuStrasse));
  SetStr(Strip(Strip(KuSatz.Plz) + ' ' + Strip(KuSatz.Ort)), Data.KuOrt,
    Sizeof(Data.KuOrt));
  SetStr(KuSatz.Telefon, Data.KuTelefon, Sizeof(Data.KuTelefon));
  SetStr(KuSatz.Telefax, Data.KuTelefax, Sizeof(Data.KuTelefax));
  Land := landausLandkz(KuSatz.Landkz, true); // MD 03.12.2013
  SetStr(Land, Data.KuLand, Sizeof(Data.KuLand));
  if Length(Strip(KuSatz.Rechnungadresse.Firma)) > 0 then
  begin
    Data.KuName1 := KuSatz.Rechnungadresse.Firma;
    SetStr(KuSatz.Rechnungadresse.Zusatz, Data.KuName2, Sizeof(Data.KuName2));
    SetStr('', Data.KuName3, Sizeof(Data.KuName3));
    SetStr(KuSatz.Rechnungadresse.Strasse, Data.KuStrasse,
      Sizeof(Data.KuStrasse));
    SetStr(Strip(Strip(KuSatz.Rechnungadresse.Plz) + ' ' +
      Strip(KuSatz.Rechnungadresse.Ort)), Data.KuOrt, Sizeof(Data.KuOrt));
    Data.KuLand := KuSatz.RgLand;
  end;

  Data.UmstId := KuSatz.UmstId;
  Data.MwstKz := KuSatz.MwstKz;
  Data.Sprache := KuSatz.Sprache;
  Data.SkontoTage := KuSatz.SkontoTage;
  Data.SkontoProzent := KuSatz.SkontoProzent;
  Data.NettoTage := KuSatz.NettoTage;
  Blank(Data.RechnungNummer, Sizeof(Data.RechnungNummer));
  Stl := TStringlist.create;
  Stl.Add(gx('2965:<Z> <R>'));
  SetStlToBuffer(Data.Fusstext, Sizeof(Data.Fusstext), Stl);
  Stl.Free;
  ms := TMemorystream.create;
  ms.Position := 0;
  MerkStl := TStringlist.create;
  MerkMs := TMemorystream.create;

  n64 := 0;
  PaAnz := 0; // wird später erhöht, falls alles ok
  // 03.08.2011 ES versuche, zunächst alle Proben durchzulesen und jeweils mögliche Pakete zu suchen
  NichtOk := false;
  amj := GetMjAusDat(PaDat);
  OpenArchiv(amj);
  ky := GetProbenKey(Data.KuNummer, PaDat, 0);
  ArProbenVz.GetTeilSatznrListe(ky, 8 + 6, MerkMs);
  for i := 0 to (MerkMs.Size div 4) - 1 do
  begin
    MerkMs.Position := i * 4;
    MerkMs.Read(nr, 4);
    LoadArProbe(nr, PrSatz);
    Pruefung1(amj, nr, PrSatz);
  end;
  ProbenVz.GetTeilSatznrListe(ky, 8 + 6, MerkMs);
  for i := 0 to (MerkMs.Size div 4) - 1 do
  begin
    MerkMs.Position := i * 4;
    MerkMs.Read(nr, 4);
    LoadProbe(nr, PrSatz);
    Pruefung1(0, nr, PrSatz);
  end;
  MerkStl.Sort;
  PaUsed := MerkStl.Count > 0;
  NichtOk := MerkStl.Count = 0;
  // if NichtOk
  // then ZurInfo(sx1(gx('2966:Für die Probe %1 ist noch kein Prüfbericht erstellt worden.'),cxPI+st))
  // else
  if PaUsed = false then
  begin
    ZurInfo(sx2(gx('2968:Die %1-Nr. %2 wurde bislang nicht verwendet.'), cxPA,
      Stri(PaNr)));
    NichtOk := true;
  end;
  PaUsed := false;
  PiUsed := false;

  // 03.08.2011 versuche, zunächst alle Proben durchzulesen, alle PAs zu finden und jeweils mögliche Pakete zu suchen
  LastSt := '';
  for l := 0 to MerkStl.Count - 1 do
  begin
    st := MerkStl[l];
    PaketNr := Vali(Copy(st, 11, 8));
    PaketLfd := Vali(Copy(st, 19, 2));
    ze := Vali(Copy(st, 21, 2));
    amj := Vali(Copy(st, 23, 4));
    nr := Vali(Copy(st, 27, 6));
    if amj > 0 then
      LoadArProbe(nr, PrSatz)
    else
      LoadProbe(nr, PrSatz);
    NeuPiFlag := true;
    if Copy(st, 1, 10) = LastSt then
      NeuPiFlag := false;
    LastSt := Copy(st, 1, 10);
    Termin := 0;

    if PaUsed = false then
    begin
      if Data.Sprache = 1 then
        AddZeile(0, gx('2970:Intertek-Order-No. ') + Stri(PaNr), '', 0, 0)
      else
        AddZeile(0, gx('2971:Intertek-Auftrag-Nr. ') + Stri(PaNr), '', 0, 0);
      PaUsed := true;
      PiUsed := false;
    end;
    if NeuPiFlag then
    begin
      if PiUsed then
        st := gx('2972:<L>')
      else
        st := '';
      AddZeile(0, st, '', 0, 0);
      if Data.Sprache = 1 then
        st := gx('2973:Your Reference: ')
      else
        st := gx('2974:Ihre Probe: ');
      AddZeile(0, st, '', 0, 1);
      // 23.08.2011 ES neue Zeile und Folgezeilen auf Länge 60 Zeichen begrenzen
      hStl := TStringlist.create;
      try
        st := Strip(PrSatz.Charge1);
        ZeileAufbereiten(st); // belegt zeilenweise hStl
        for i := 0 to hStl.Count - 1 do
          AddZeile(0, hStl[i], '', 0, 1);
        hStl.Clear;
        sh := Strip(PrSatz.Charge2);
        ZeileAufbereiten(sh); // belegt zeilenweise hStl
        for i := 0 to hStl.Count - 1 do
          AddZeile(0, hStl[i], '', 0, 1);
        hStl.Clear;
        sh := Strip(PrSatz.Charge3);
        ZeileAufbereiten(sh); // belegt zeilenweise hStl
        for i := 0 to hStl.Count - 1 do
          AddZeile(0, hStl[i], '', 0, 1);
      finally
        hStl.Free;
      end;

      { if Length(sh)>0
        then
        if GetArialTextLen(40,0,0,0,st+' '+sh)<=4.0
        then st:=st+' '+sh
        else begin Addzeile(0,st,0); st:=sh; end;
        Addzeile(0,st,0); }    // Ende 23.08.2011 ES auf Länge begrenzen

      if Data.Sprache = 1 then
        st := gx('2975:Our Reference: ') + cxPI + GetPiKey(PrSatz.PiDat,
          PrSatz.PiLfd) + gx('2976: dated ')
      else
        st := gx('2977:Unsere Nr: ') + cxPI + GetPiKey(PrSatz.PiDat,
          PrSatz.PiLfd) + gx('2978: vom ');
      AddZeile(0, st + Datumstri(PrSatz.PiDat), '', 0, 0);
      PiList.Add(GetPiKey(PrSatz.PiDat, PrSatz.PiLfd)) // MD 30.08.2012
    end;
    // if PaketNr>0  // 1. Möglichkeit für die Ausgabe
    // then
    // begin
    // GetPaket(PaketNr,PaketSatz);
    // Addzeile(0,'Teil des Pakets '+Strip(PaketSatz.Kuerzel),0);
    // end;
    if (PaketNr > 0) and
    // 2. Möglichkeit, einen Text für Paket-Zugehörigkeit anzuzeigen
      (PaketLfd = 1) // nur beim 1. Vorkommen dieses Pakets einmal ausgeben
    then // hier als Zusatz den Kurztext oder Langtext je nach Sprache ausgeben
    begin
      GetPaket(PaketNr, PaketSatz);
      Termin := 0;
      AddZeile(0, '', '', 0, 0); // 1 Leerzeile einfügen
      if Data.Sprache = 1 then
        AddZeile(0, gx('5479:The following tests are part of the package P') +
          Stri(PaketNr) + ':', '', 0, 0)
      else
        AddZeile(0,
          gx('5480:Folgende Analysen sind Bestandteile des Pakets Nr. P') +
          Stri(PaketNr) + ':', '', 0, 0);
      hStl := TStringlist.create;
      if KuSatz.Sprache = 1 then
        GetStlFromBuffer(PaketSatz.LangtextE, Sizeof(PaketSatz.LangtextE), hStl)
      else
        GetStlFromBuffer(PaketSatz.LangtextD,
          Sizeof(PaketSatz.LangtextD), hStl);
      st := '';
      for i := 0 to hStl.Count - 1 do
        st := st + hStl[i] + ' ';
      ZeileAufbereiten(st); // belegt zeilenweise hStl
      for i := 0 to hStl.Count - 1 do
        AddZeile(0, hStl[i], '', 0, 0);
      hStl.Free;
    end;

    LoadAnalyseart(AnalyseVz.ReadInt(PrSatz.PruefAuftrag[ze].Art), AnSatz);
    r := 0; // kein Preis in dieser Auftragsbestätigung
    j := PrSatz.PruefAuftrag[ze].TerminDat;
    { if PrSatz.PruefAuftrag[ze].NachuntersuchNr>0
      then
      begin
      j:=0;
      k:=PrSatz.PruefAuftrag[ze].NachuntersuchNr;
      if k in [1..5]
      then j:=PrSatz.NachuntersuchTab[k].TerminDat;
      if j=0
      then j:=PrSatz.PruefAuftrag[ze].TerminDat;
      end;
      if j=0
      then
      begin
      j:=PrSatz.PiDat;
      if AnSatz.Unterauftrag>0 then k:=8 else k:=5; // Standardwerte
      while k>0 do
      begin
      j:=j+1; if DatumTest(DatumStri(j))>0 then k:=k-1;
      end;
      end;
    }// auskommentiert am 17.11.2011 wg Diskussion mit Probeneingang und Frau Gamradt
    if j = 0 then
      j := PrSatz.TerminDat;

    Termin := j; // 17.11.2007

    if KuSatz.Sprache = 1 then
      st := AnSatz.LangtextE
    else
      st := AnSatz.LangtextD;
    ArtNr := AnSatz.Nummer;
    st := Strip(st);
    // MD 03.08.2012 Beginn
    BestGrSt := '';
    if AnSatz.BGnichtaufAB = 0 then // MD 15.08.2012
    begin
      if PSatz.BestGrenzen[1].Eingetragen = 27 then
      begin
        if PSatz.BestGrenzen[1].MaxWertNb > 0 then
          BestGrSt := Strr(PSatz.BestGrenzen[1].MaxWertNb) + ' ' +
            PSatz.BestGrenzen[1].Einheit;
      end
      else
      begin
        if AnSatz.Teil[1].MaxWertNbV > 0 then
          BestGrSt := Strr(AnSatz.Teil[1].MaxWertNbV) + ' ' + AnSatz.Teil
            [1].EinheitV;
      end;
    end; // MD 15.08.2012

    while GetArialTextLen(40, 0, 0, 0, st) > 4.0 do
    begin
      k := 0;
      for j := 1 to Length(st) do
        if Copy(st, j, 1) = ' ' then
          if GetArialTextLen(40, 0, 0, 0, Copy(st, 1, j - 1)) <= 4.0 then
            k := j;
      if k = 0 then // kein Blank gefunden, Trennung erzwingen
        for j := 1 to Length(st) do
          if GetArialTextLen(40, 0, 0, 0, Copy(st, 1, j)) <= 4.0 then
            k := j;
      AddZeile(ArtNr, Strip(Copy(st, 1, k)), BestGrSt, 0, 0);
      ArtNr := 0;
      Delete(st, 1, k);
    end;
    // if PaketNr>0  // 3. Möglichkeit, einen Text für Paket-Zugehörigkeit anzuzeigen
    // then    // hier als Zusatz den Kurztext oder Langtext je nach Sprache ausgeben
    // begin
    // GetPaket(PaketNr,PaketSatz);
    // Addzeile(0,'Teil des Pakets '+Strip(PaketSatz.Kuerzel),0);
    // end;

    Clear(PSatz, Sizeof(PSatz));
    if amj = 0 then
    begin
      sn := PruefVZ.ReadStr(GetPruefKey(PrSatz.PiDat, PrSatz.PiLfd, ze));
      if sn > 0 then
      begin
        fSeek(fPruef, sn);
        fRead(fPruef, PSatz);
      end;
    end
    else
    begin
      OpenArchiv(amj);
      sn := ArPruefVz.ReadStr(GetPruefKey(PrSatz.PiDat, PrSatz.PiLfd, ze));
      if sn > 0 then
      begin
        fSeek(fArPruef, sn);
        fRead(fArPruef, PSatz);
      end;
    end;
    sh := Strip(PSatz.KundenAuftrag);
    if Length(sh) > 0 then
    begin
      if KuSatz.Sprache = 1 then
        sh := gx('2979:Your Order-No. : ') + sh
      else
        sh := gx('2980:Ihre Auftragsnummer: ') + sh;
      if GetArialTextLen(40, 0, 0, 0, st + ', ' + sh) <= 4.0 then
      begin
        st := st + ', ' + sh;
        sh := '';
      end;
    end;
    r1 := 0;
    if NurAuftrag and (Length(sh) = 0) then
      r1 := r;

    // MD 03.08.2012 Beginn
    BestGrSt := '';
    if (AnSatz.BGnichtaufAB = 0) and (ArtNr > 0) then // MD 15.08.2012
    begin
      if PSatz.BestGrenzen[1].Eingetragen = 27 then
      begin
        if PSatz.BestGrenzen[1].MaxWertNb > 0 then
          BestGrSt := Strr(PSatz.BestGrenzen[1].MaxWertNb) + ' ' +
            PSatz.BestGrenzen[1].Einheit;
      end
      else
      begin
        if AnSatz.Teil[1].MaxWertNbV > 0 then
          BestGrSt := Strr(AnSatz.Teil[1].MaxWertNbV) + ' ' + AnSatz.Teil
            [1].EinheitV;
      end;
    end; // MD 15.08.2012

    if (PSatz.Unterauftrag = 1) then
    begin
      if (KuSatz.Sprache = 1) then
        st := st + ' (subcontracted)'
      else
        st := st + ' (Unterauftrag)';
    end;
    AddZeile(ArtNr, Strip(st), BestGrSt, r1, 0);
    // Rest einfügen vom Text, evtl. Preis

    ParaEintrag := false;
    if ArtNr > 0 then
    begin
      for i := 1 to MaxPruefItems do
      begin
        if PSatz.BestGrenzen[i].Eingetragen = 27 then
        begin
          if AnSatz.Teil[i].FixListeNr > 0 then
          begin
            // Parameterauswahlliste
            GetParaFix(AnSatz.Teil[i].FixListeNr, PSatz.Messwert[i].FixListItem,
              ParaFixSatz);
            if (ParaFixSatz.PBFlag = 0) and (PSatz.Messwert[i].FixListItem > 0)
            then
            begin
              if KuSatz.Sprache = 1 then
                st := '-' + ParaFixSatz.TextE
              else
                st := '-' + ParaFixSatz.TextD;
              if ParaEintrag = false then
              begin
                ParaEintrag := true;
                if KuSatz.Sprache = 1 then
                  AddZeile(0, gx('5650:with following parameter(s)'), '', 0, 0)
                else
                  AddZeile(0, gx('5651:mit folgenden Parameter(n)'), '', 0, 0);
              end;
              if PSatz.BestGrenzen[i].MaxWertNb > 0 then
                BestGrSt := Strr(PSatz.BestGrenzen[i].MaxWertNb) + ' ' +
                  PSatz.BestGrenzen[i].Einheit;
              AddZeile(0, st, BestGrSt, 0, 0);
            end;
          end
          else
            { begin
              if AnSatz.Teil[I].VarListeNr = 0 then
              Begin
              Addzeile(0,St,Strr(PSatz.BestGrenzen[I].MaxWertNb) + PSatz.BestGrenzen[I].Einheit, 0);
              end;
              end;
            } end;
      end;
    end;
    if ParaEintrag then
      AddZeile(0, '', '', 0, 0); // leere Zeile //MD 03.08.2012

    // MD 03.08.2012 Ende
    if Length(sh) > 0 then
    begin
      r1 := 0;
      if NurAuftrag then
        r1 := r;
      AddZeile(0, sh, '', r1, 0);
    end;
    if NurAuftrag = false then
    begin
      st := GetPiKey(PrSatz.PruefAuftrag[ze].PBDat,
        PrSatz.PruefAuftrag[ze].PBLfd);
      if KuSatz.Sprache = 1 then
        st := gx('2981:Analytical Report No. ') + st + gx('2982: dated ') +
          Datumstri(PrSatz.PruefAuftrag[ze].PBDat)
      else
        st := gx('2983:Prüfbericht-Nr. ') + cxPB + st + gx('2984: vom ') +
          Datumstri(PrSatz.PruefAuftrag[ze].PBDat);
      AddZeile(0, st, '', r, 0); // Rest einfügen und Preis
    end;
    // Addzeile(0,'',0);  // Leerzeile  nicht notwendig, automatisch beim nä.Posten
    n64 := n64 + Val64(Rdm(r));
    PiUsed := true;
  end;
  MerkMs.Free;
  MerkStl.Free;
  if PaUsed then
  begin
    if NichtOk then
      ZurInfo(sx2
        (gx('2985:Die %1-Nr. %2 enthält Prüfaufträge, die noch nicht fertig sind.'),
        cxPA, Stri(PaNr)));
    AddZeile(0, gx('2987:<L>'), '', 0, 0);
    PaAnz := PaAnz + 1;
    if PaAnz <= 20 then
      Data.PaList[PaAnz] := PaNr;
  end;
  ms.Position := 0;

  if PaAnz = 0 then
    ZurInfo(sx1
      (gx('2988:Es wurde keine %1-Nummer verwendet. Es wird keine Rechnung angelegt.'),
      cxPA))
  else
  begin
    NeuNr := PcNr;
    Data.Nummer := 0; // zunächst auf Null stehen lassen
    Data.RechGut := 'A';
    st := '';
    for i := 1 to PaAnz do
      st := st + Stri(Data.PaList[i]) + ' ';
    SetStr(st, Data.RechnungNummer, Sizeof(Data.RechnungNummer));
    Data.RechDat := DatumVali(Datum);
    Data.Aenderungsdat := Now;
    // nun ausdrucken
    Drucker := TDru.create();
    Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
    if PdfFlag then
      i := 4
    else
      i := 2;
    Drucker.Reset(i);
    Drucker.Titel := gx('2989:AUF') + Stri(Data.PaList[1]);
    // MD 16.08.2012 Beginn
    // AuftragDrucken(i,1,Data,ms,Drucker,False);  // 2=Brief, 4=PDF,

    AuftragDrucken(i, 1, Data, ms, Drucker, true, PSatz.PiDat, TatManuell,
      cxPI + GetPiKey(AktDat, AktLfd));
    // 2=Brief, 4=PDF, bei PDFDruck den PDFMailer verwenden
    // MD 16.08.2012
    Drucker.Preview;
    Drucker.Free;
  end;
  // MD 30.08.2012 Beginn
  // Hier in der Probe prüfen, ob sie Analyseart auf der gerade gedruckten AB steht
  for j := 0 to PiList.Count - 1 do
  begin
    sn := ProbPiVz.ReadStr(PiList[j]);
    if sn > 0 then
    begin
      LoadProbe(sn, PiSatz);
      Archiv := false;
    end
    else
    begin
      sn := ArProbPiVz.ReadStr(PiList[j]);
      LoadArProbe(sn, PiSatz);
      Archiv := true;
    end;
    for i := 1 to MaxPruefAuftrag do
    begin
      if PiSatz.PruefAuftrag[i].Art > 0 then
      begin
        if PiSatz.PruefAuftrag[i].PaNr = PaNr then
          PiSatz.PruefAuftrag[i].ABSent := 1;
      end;
    end;
    if Archiv
    then SaveArProbe(sn,
                     PiSatz,
                     ProbenAnalysenListe)
    else SaveProbe(sn,
                   PiSatz,
                   ProbenAnalysenListe);
  end;
  // MD 30.08.2012 Ende
  ms.Free;
  PiList.Free;
end;

procedure TProbeEin.AuftragsbestaetigungClick_Alt(Sender: TObject);
// ab 27.04.07  //ES 03.08.2011
var
  i, j, k, pn, nr, sn, NeuNr, PaNr, PaAnz, ArtNr, ze, Control: integer;
  st, sh, fn, ky: astring;
  r, r1: real;
  Termin: TTag;
  PdfFlag, found: boolean;
  NurAuftrag: boolean;
  PaUsed, PiUsed, NeuPiFlag, NichtOk: boolean;
  n64, br64: Int64;
  Stl: TStringlist;
  Data: AuftragType_Ladis;
  AuSatz: AuftragPostenType;
  KuSatz: KundenType;
  mProbenSatz: ProbenType;
  PSatz: PruefType;
  ms: TMemorystream;
  // PPruefArr : PPruefArrayType;
  AnSatz: AnalyseType;
  FaktuSatz: FaktuType;
  // AuftragNrVz : TMVerz;
  fAuftrag: integer;
  PaZuordnung: array [1 .. MaxPruefAuftrag] of integer;
  ZaehlArr: array [0 .. 100] of record Art, Count: integer;
end;
Combo:
TComboAuswahl;
Drucker:
TDru;
Land:
astring; // MD 03.12.2013

procedure AddZeile(ArtNr: integer; st: astring; Preis: real);
begin
  Clear(AuSatz, Sizeof(AuSatz));
  SetStr('', AuSatz.Einheit, Sizeof(AuSatz.Einheit));
  SetStr(st, AuSatz.Bezeichnung, Sizeof(AuSatz.Bezeichnung));
  AuSatz.LaNummer := ArtNr;
  AuSatz.Einzelpreis := Preis;
  AuSatz.RabattPreis := Termin; // außerhalb gesetzt
  {
    if Preis<>0
    then
    begin
    AuSatz.Menge:=1;
    AuSatz.RabattProzent:=KuSatz.RabattProzent;
    if AnSatz.MaxRabatt>0
    then if AuSatz.RabattProzent>AnSatz.MaxRabatt then AuSatz.RabattProzent:=AnSatz.MaxRabatt;
    AuSatz.MwstKz:=KuSatz.MwstKz;
    if PPruefArr^[ze].Unterauftrag=1 then AuSatz.RabattProzent:=0; // kein Rabatt bei Unterauftrag
    if AuSatz.RabattProzent<>0
    then Preis:=Round(Preis-Round(Preis*AuSatz.RabattProzent/100));
    AuSatz.GesamtNetto:=Val64(Rdm(Preis));
    {if AuSatz.MwstKz=0
    then AuSatz.GesamtBrutto:=AuSatz.GesamtNetto
    else AuSatz.GesamtBrutto:=Val64(Rdm(Preis*(100+Fix.FixData.MwStSatz[1])/100));
    end;  { }
  ms.Write(AuSatz, Sizeof(AuSatz));
end;
{ function Metallpreis(MetallNr:integer) : real;
  var i : integer;
  fn : string;
  Stl : TStringlist;
  begin
  Result:=0;
  fn:=NormDirVz+'METALLE.TXT';
  if FileExists(fn)=false then exit;
  Stl:=TStringlist.Create;
  Stl.LoadFromFile(fn);
  for i:=0 to Stl.Count-1 do
  if ValNr(Stl[i])=MetallNr
  then
  begin
  fn:=Stl[i];
  if Pos('|',fn)>0 then Delete(fn,1,Pos('|',fn)) else fn:='';  // D weg
  if Pos('|',fn)>0 then Delete(fn,1,Pos('|',fn)) else fn:='';  // E weg
  Result:=Valr(fn);  // 3. Parameter bleibt übrig
  break;
  end;
  Stl.Free;
  end;  { }
begin
  if Calls.CheckZugriffT(101) = false then
    exit;
  NurAuftrag := true;
  PdfFlag := Sender = AuftragsbesttigungaltalsPDF1;

  st := gx('2957:Neue Auftragsbestätigung');
  mProbenSatz := self.Data;
  Stl := TStringlist.create;
  for i := 1 to MaxPruefAuftrag do
  begin
    PaZuordnung[i] := mProbenSatz.PruefAuftrag[i].PaNr;
    if PaZuordnung[i] > 0 then
      if Stl.IndexOf(Stri(PaZuordnung[i])) < 0 then
        Stl.Add(Stri(PaZuordnung[i]));
  end;
  Stl.Sort;
  if Stl.Count = 0 then
  begin
    Stl.Free;
    ZurInfo(gx('2958:Es ist noch keine PA-Nummer vergeben worden.'));
    exit;
  end;
  PaNr := ValNr(Stl[0]);
  if Stl.Count > 1 then
  begin
    Application.CreateForm(TComboAuswahl, Combo);
    Combo.Caption := gx('2959:PA-Nummer auswählen');
    Combo.ComboBox.Items.AddStrings(Stl);
    Combo.InfoLabel.Caption := gx('2960:Wählen Sie hier eine PA-Nummer aus:');
    Combo.ShowModal;
    if Combo.Ergebnis > 0 then
      PaNr := Combo.Ergebnis
    else
      PaNr := 0;
  end;
  Stl.Free;
  if PaNr = 0 then
    exit;
  nr := FaktuVz.ReadInt(PaNr);
  if nr = 0 then
  begin
    ZurInfo(sx1(gx('2961:Die PA-Nr. %1 ist nicht in der Kartei vorhanden.'),
      Stri(PaNr)));
    exit;
  end;

  pn := mProbenSatz.KundenNummer0;
  for i := 1 to MaxPruefAuftrag do
    if PaZuordnung[i] = PaNr
    // ab 30.06.2008 auf diverse Kunden prüfen und zuordnen
    then
    begin
      if mProbenSatz.PruefAuftrag[i].FuerKunde = 1 then
        pn := mProbenSatz.KundenNummer1;
      if mProbenSatz.PruefAuftrag[i].FuerKunde = 2 then
        pn := mProbenSatz.KundenNummer2;
      break;
    end;
  i := KundenNrVz.ReadInt(pn);
  if i = 0 then
  begin
    ZurInfo(gx('2962:Die Kundennummer ') + Stri(pn) +
      gx('2963: ist nicht ok.'));
    exit;
  end;
  LoadKunde(i, KuSatz);

  Show;
  ActJob(NetJobNr, self);

  Clear(Data, Sizeof(Data));
  Data.Nummer := 0; // noch, erst vorm Speichern festlegen!
  Data.Aenderungsdat := Now;
  Data.BestellDat := DatumVali(Datum);
  Data.FibuFertig := 1;
  Data.Erledigt := 0;
  Data.RechDat := DatumVali(Datum);
  Data.KuNummer := pn;
  GetKunde(pn, KuSatz);
  st := Strip(Copy(KuSatz.KKuerzel, 1, 13)) + ' ' + cxPA + Stri(PaNr);
  SetStr(st, Data.Kuerzel, Sizeof(Data.Kuerzel));
  Data.KuName1 := KuSatz.Firma;
  SetStr(KuSatz.Zusatz1, Data.KuName2, Sizeof(Data.KuName2));
  Data.KuName3 := KuSatz.Zusatz2; // zusätzlich ab 06.09.06
  SetStr(KuSatz.KStrasse, Data.KuStrasse, Sizeof(Data.KuStrasse));
  SetStr(Strip(Strip(KuSatz.Plz) + ' ' + Strip(KuSatz.Ort)), Data.KuOrt,
    Sizeof(Data.KuOrt));
  SetStr(KuSatz.Telefon, Data.KuTelefon, Sizeof(Data.KuTelefon));
  SetStr(KuSatz.Telefax, Data.KuTelefax, Sizeof(Data.KuTelefax));
  Land := landausLandkz(KuSatz.Landkz, true); // MD 03.12.2013
  SetStr(Land, Data.KuLand, Sizeof(Data.KuLand)); // MD 03.12.2013
  if Length(Strip(KuSatz.Rechnungadresse.Firma)) > 0 then
  begin
    Data.KuName1 := KuSatz.Rechnungadresse.Firma;
    SetStr(KuSatz.Rechnungadresse.Zusatz, Data.KuName2, Sizeof(Data.KuName2));
    SetStr('', Data.KuName3, Sizeof(Data.KuName3));
    SetStr(KuSatz.Rechnungadresse.Strasse, Data.KuStrasse,
      Sizeof(Data.KuStrasse));
    SetStr(Strip(Strip(KuSatz.Rechnungadresse.Plz) + ' ' +
      Strip(KuSatz.Rechnungadresse.Ort)), Data.KuOrt, Sizeof(Data.KuOrt));
    Data.KuLand := KuSatz.RgLand;
  end;

  Data.UmstId := KuSatz.UmstId;
  Data.MwstKz := KuSatz.MwstKz;
  Data.Sprache := KuSatz.Sprache;
  Data.SkontoTage := KuSatz.SkontoTage;
  Data.SkontoProzent := KuSatz.SkontoProzent;
  Data.NettoTage := KuSatz.NettoTage;
  Blank(Data.RechnungNummer, Sizeof(Data.RechnungNummer));
  Stl := TStringlist.create;
  Stl.Add(gx('2965:<Z> <R>'));
  SetStlToBuffer(Data.Fusstext, Sizeof(Data.Fusstext), Stl);
  Stl.Free;
  ms := TMemorystream.create;
  ms.Position := 0;

  n64 := 0;
  PaAnz := 0; // wird später erhöht, falls alles ok
  if fArchivMj > 0 then
    OpenArchiv(fArchivMj);

  NichtOk := false;
  PaUsed := false;
  Clear(ZaehlArr, Sizeof(ZaehlArr));
  st := '';
  if fArchivMj > 0 then
    ArProbenVz.FirstStr(ky, nr, found)
  else
    ProbenVz.FirstStr(ky, nr, found);
  if PaNr < 0 then
    found := false;
  while found do
  begin
    if Vali(Copy(ky, 1, 8)) = Data.KuNummer then
    begin
      // LoadProbeUndPruefArr(nr,PrSatz,PPruefArr);
      if fArchivMj > 0 then
        LoadArProbe(nr, mProbenSatz)
      else
        LoadProbe(nr, mProbenSatz);
      for i := 1 to MaxPruefAuftrag do
        if mProbenSatz.PruefAuftrag[i].Art > 0 then
          if (mProbenSatz.PruefAuftrag[i].Status in [1, 2])
          // 1=erfaßt, 2=fertig, 3=deaktiviert
            or ((mProbenSatz.PruefAuftrag[i].Status = 0) and NurAuftrag)
          // zusätzlich ab 2.9.06
          then
          begin
            if (mProbenSatz.PruefAuftrag[i].PaNr = 0) and (fArchivMj = 0) then
            // sicherheitshalber, falls aus irgendeinem Grund nicht belegt
            begin
              k := PruefVZ.ReadStr(GetPruefKey(mProbenSatz.PiDat, mProbenSatz.PiLfd, i));
              if k > 0 then
              begin
                fSeek(fPruef, k);
                fRead(fPruef, PSatz);
                mProbenSatz.PruefAuftrag[i].PaNr := PSatz.PaNr;

                if PSatz.PaNr > 0
                then SaveProbe(nr,
                               mProbenSatz,
                               ProbenAnalysenListe); // wurde hiermit eingetragen
              end;
            end;
            if mProbenSatz.PruefAuftrag[i].PaNr = PaNr then
            begin
              PaUsed := true;
              k := 0;
              for j := 1 to 100 do
                if ZaehlArr[j].Art = mProbenSatz.PruefAuftrag[i].Art then
                  k := j;
              if k = 0 then
                for j := 1 to 100 do
                  if ZaehlArr[j].Art = 0 then
                  begin
                    k := j;
                    ZaehlArr[j].Art := mProbenSatz.PruefAuftrag[i].Art;
                    break;
                  end;
              ZaehlArr[k].Count := ZaehlArr[k].Count + 1; // kann auch 0 sein!
            end;
          end;
    end;
    if fArchivMj > 0 then
      ArProbenVz.NextStr(ky, nr, found)
    else
      ProbenVz.NextStr(ky, nr, found);
    if NichtOk then
      found := false;
  end;
  if NichtOk then
    ZurInfo(sx1
      (gx('2966:Für die Probe %1 ist noch kein Prüfbericht erstellt worden.'),
      cxPI + st))
  else if PaUsed = false then
  begin
    ZurInfo(sx2(gx('2968:Die %1-Nr. %2 wurde bislang nicht verwendet.'), cxPA,
      Stri(PaNr)));
    NichtOk := true;
  end;
  PaUsed := false;
  PiUsed := false;
  if fArchivMj > 0 then
    ArProbenVz.FirstStr(ky, nr, found)
  else
    ProbenVz.FirstStr(ky, nr, found);
  if PaNr < 0 then
    found := false;
  if NichtOk then
    found := false; // nicht erlaubt, nicht vollständig
  while found do
  begin
    if Vali(Copy(ky, 1, 8)) = Data.KuNummer then
    begin
      // LoadProbeUndPruefArr(nr,PrSatz,PPruefArr);
      if fArchivMj > 0 then
        LoadArProbe(nr, mProbenSatz)
      else
        LoadProbe(nr, mProbenSatz);
      NeuPiFlag := true;
      for ze := 1 to MaxPruefAuftrag do
        if mProbenSatz.PruefAuftrag[ze].Art > 0 then
          if (mProbenSatz.PruefAuftrag[ze].Status in [1, 2])
          // 1=erfaßt, 2=fertig, 3=deaktiviert
            or ((mProbenSatz.PruefAuftrag[ze].Status = 0) and NurAuftrag)
          // zusätzlich ab 2.9.06
          then
          begin
            if mProbenSatz.PruefAuftrag[ze].PaNr = PaNr then
              if (mProbenSatz.PruefAuftrag[ze].PBDat = 0) and (NurAuftrag = false)
              then
                NichtOk := true
              else // muss mindestens existieren
              begin
                Termin := 0;
                if PaUsed = false then
                begin
                  if Data.Sprache = 1 then
                    AddZeile(0, gx('2970:Intertek-Order-No. ') + Stri(PaNr), 0)
                  else
                    AddZeile(0, gx('2971:Intertek-Auftrag-Nr. ') +
                      Stri(PaNr), 0);
                  PaUsed := true;
                  PiUsed := false;
                end;
                if NeuPiFlag then
                begin
                  if PiUsed then
                    st := gx('2972:<L>')
                  else
                    st := '';
                  AddZeile(0, st, 0);
                  if Data.Sprache = 1 then
                    st := gx('2973:Your Reference: ')
                  else
                    st := gx('2974:Ihre Probe: ');
                  st := st + Strip(mProbenSatz.Charge1);
                  sh := Strip(mProbenSatz.Charge2);
                  if Length(sh) > 0 then
                    if GetArialTextLen(40, 0, 0, 0, st + ' ' + sh) <= 4.0 then
                      st := st + ' ' + sh
                    else
                    begin
                      AddZeile(0, st, 0);
                      st := sh;
                    end;
                  AddZeile(0, st, 0);
                  if Data.Sprache = 1 then
                    st := gx('2975:Our Reference: ') + cxPI +
                      GetPiKey(mProbenSatz.PiDat, mProbenSatz.PiLfd) + gx('2976: dated ')
                  else
                    st := gx('2977:Unsere Nr: ') + cxPI + GetPiKey(mProbenSatz.PiDat,
                      mProbenSatz.PiLfd) + gx('2978: vom ');
                  AddZeile(0, st + Datumstri(mProbenSatz.PiDat), 0);
                  NeuPiFlag := false;
                end;
                LoadAnalyseart
                  (AnalyseVz.ReadInt(mProbenSatz.PruefAuftrag[ze].Art), AnSatz);
                // k:=0;
                // for i:=1 to 100 do
                // if ZaehlArr[i].Art=AnSatz.Nummer then begin k:=i; break; end;
                // if k>0 then k:=ZaehlArr[i].Count;
                // j:=1;
                // r:=AnSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen
                r := 0; // kein Preis in dieser Auftragsbestätigung
                j := mProbenSatz.PruefAuftrag[ze].TerminDat;
                if mProbenSatz.PruefAuftrag[ze].NachuntersuchNr > 0 then
                begin
                  j := 0;
                  k := mProbenSatz.PruefAuftrag[ze].NachuntersuchNr;
                  if k in [1 .. 5] then
                    j := mProbenSatz.NachuntersuchTab[k].TerminDat;
                  if j = 0 then
                    j := mProbenSatz.PruefAuftrag[ze].TerminDat;
                end;
                { if (j=0) and (PrSatz.PruefAuftrag[ze].WennDannTabNr>0)
                  then
                  begin
                  k:=PrSatz.PruefAuftrag[ze].WennDannTabNr;
                  if k in [1..20]
                  then j:=PrSatz.WennDannTab[k].WdTermin;
                  end; doch nicht rein 06.12.07 }
                if j = 0 then
                  j := mProbenSatz.TerminDat;
                if j = 0 then
                begin
                  j := mProbenSatz.PiDat;
                  if AnSatz.Unterauftrag > 0 then
                    k := 8
                  else
                    k := 5; // Standardwerte
                  while k > 0 do
                  begin
                    j := j + 1;
                    if DatumTest(Datumstri(j)) > 0 then
                      k := k - 1;
                  end;
                end;
                Termin := j; // 17.11.2007

                if KuSatz.Sprache = 1 then
                  st := AnSatz.LangtextE
                else
                  st := AnSatz.LangtextD;
                ArtNr := AnSatz.Nummer;
                st := Strip(st);
                while GetArialTextLen(40, 0, 0, 0, st) > 4.0 do
                begin
                  k := 0;
                  for j := 1 to Length(st) do
                    if Copy(st, j, 1) = ' ' then
                      if GetArialTextLen(40, 0, 0, 0, Copy(st, 1, j - 1)) <= 4.0
                      then
                        k := j;
                  if k = 0 then // kein Blank gefunden, Trennung erzwingen
                    for j := 1 to Length(st) do
                      if GetArialTextLen(40, 0, 0, 0, Copy(st, 1, j)) <= 4.0
                      then
                        k := j;
                  AddZeile(ArtNr, Strip(Copy(st, 1, k)), 0);
                  ArtNr := 0;
                  Delete(st, 1, k);
                end;

                Clear(PSatz, Sizeof(PSatz));
                if fArchivMj = 0 then
                begin
                  sn := PruefVZ.ReadStr(GetPruefKey(mProbenSatz.PiDat,
                    mProbenSatz.PiLfd, ze));
                  if sn > 0 then
                  begin
                    fSeek(fPruef, sn);
                    fRead(fPruef, PSatz);
                  end;
                end
                else
                begin
                  OpenArchiv(fArchivMj);
                  sn := ArPruefVz.ReadStr(GetPruefKey(mProbenSatz.PiDat,
                    mProbenSatz.PiLfd, ze));
                  if sn > 0 then
                  begin
                    fSeek(fArPruef, sn);
                    fRead(fArPruef, PSatz);
                  end;
                end;
                sh := Strip(PSatz.KundenAuftrag);
                if Length(sh) > 0 then
                begin
                  if KuSatz.Sprache = 1 then
                    sh := gx('2979:Your Order-No. : ') + sh
                  else
                    sh := gx('2980:Ihre Auftragsnummer: ') + sh;
                  if GetArialTextLen(40, 0, 0, 0, st + ', ' + sh) <= 4.0 then
                  begin
                    st := st + ', ' + sh;
                    sh := '';
                  end;
                end;
                r1 := 0;
                if NurAuftrag and (Length(sh) = 0) then
                  r1 := r;
                AddZeile(ArtNr, Strip(st), r1);
                // Rest einfügen vom Text, evtl. Preis
                if Length(sh) > 0 then
                begin
                  r1 := 0;
                  if NurAuftrag then
                    r1 := r;
                  AddZeile(0, sh, r1);
                end;
                if NurAuftrag = false then
                begin
                  st := GetPiKey(mProbenSatz.PruefAuftrag[ze].PBDat,
                    mProbenSatz.PruefAuftrag[ze].PBLfd);
                  if KuSatz.Sprache = 1 then
                    st := gx('2981:Analytical Report No. ') + st +
                      gx('2982: dated ') +
                      Datumstri(mProbenSatz.PruefAuftrag[ze].PBDat)
                  else
                    st := gx('2983:Prüfbericht-Nr. ') + cxPB + st +
                      gx('2984: vom ') +
                      Datumstri(mProbenSatz.PruefAuftrag[ze].PBDat);
                  AddZeile(0, st, r); // Rest einfügen und Preis
                end;
                // Addzeile(0,'',0);  // Leerzeile  nicht notwendig, automatisch beim nä.Posten
                n64 := n64 + Val64(Rdm(r));
                PiUsed := true;
              end;
          end;
    end;
    if fArchivMj > 0 then
      ArProbenVz.NextStr(ky, nr, found)
    else
      ProbenVz.NextStr(ky, nr, found);
  end;
  if PaUsed then
  begin
    if NichtOk then
      ZurInfo(sx2
        (gx('2985:Die %1-Nr. %2 enthält Prüfaufträge, die noch nicht fertig sind.'),
        cxPA, Stri(PaNr)));
    AddZeile(0, gx('2987:<L>'), 0);
    PaAnz := PaAnz + 1;
    if PaAnz <= 20 then
      Data.PaList[PaAnz] := PaNr;
  end;
  ms.Position := 0;

  if PaAnz = 0 then
    ZurInfo(sx1
      (gx('2988:Es wurde keine %1-Nummer verwendet. Es wird keine Rechnung angelegt.'),
      cxPA))
  else
  begin
    NeuNr := PcNr;
    Data.Nummer := 0; // zunächst auf Null stehen lassen
    Data.RechGut := 'A';
    st := '';
    for i := 1 to PaAnz do
      st := st + Stri(Data.PaList[i]) + ' ';
    SetStr(st, Data.RechnungNummer, Sizeof(Data.RechnungNummer));
    Data.RechDat := DatumVali(Datum);
    Data.Aenderungsdat := Now;
    // nun ausdrucken
    Drucker := TDru.create();
    Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
    if PdfFlag then
      i := 4
    else
      i := 2;
    Drucker.Reset(i);
    Drucker.Titel := gx('2989:AUF') + Stri(Data.PaList[1]);
    AuftragDrucken(i, 1, Data, ms, Drucker, false, PSatz.PiDat, TatManuell,
      cxPI + GetPiKey(AktDat, AktLfd)); // 2=Brief, 4=PDF,
    Drucker.Preview;
    Drucker.Free;
  end;
  ms.Free;
end;

procedure TProbeEin.AuftragsbestaetigungPDFStill(Sender: TObject);
// ab 27.04.07
var
  i, j, k, l, pn, nr, sn, NeuNr, PaNr, PaAnz, ArtNr, ze, Control, PaketNr,
    PaketLfd: integer;
  st, sh, fn, ky, LastSt, vorLastSt: astring;
  r, r1: real;
  Termin, PaDat: TTag;
  amj: TMonatJahr;
  PdfFlag, found: boolean;
  NurAuftrag: boolean;
  PaUsed, PiUsed, NeuPiFlag, NichtOk: boolean;
  n64, br64: Int64;
  Stl: TStringlist;
  hStl: TStringlist;
  Data: AuftragType_Ladis;
  FaSatz: FaktuType;
  AuSatz: AuftragPostenType;
  KuSatz: KundenType;
  PrSatz: ProbenType;
  PSatz: PruefType;
  ms: TMemorystream;
  MerkMs: TMemorystream;
  MerkStl: TStringlist;
  // PPruefArr : PPruefArrayType;
  AnSatz: AnalyseType;
  FaktuSatz: FaktuType;
  PaketSatz: PaketType;
  // AuftragNrVz : TMVerz;
  fAuftrag: integer;
  PaketArr: array [1 .. MaxPruefAuftrag] of record PaketNr, LfdNr: integer;
  pbnr: char20;
end;
PaZuordnung:
array [1 .. MaxPruefAuftrag] of integer;
Combo:
TComboAuswahl;
Drucker:
TDru;
ParaFixSatz:
ParaFixType; // MD 03.08.2012
ParaEintrag:
boolean; // MD 03.08.2012
BestGrSt:
astring; // MD 03.08.2012
Land:
astring; // MD 03.12.2013
MehrerePA:
astring; // XF 24.09.2014
StlMehrerePA:
TStringlist; // XF 24.09.2014
WenDanAktGrp:
integer; // XF 24.09.2014
WenDanAktTst:
integer; // XF 24.09.2014
StatusCurrTest:
byte; // XF 24.09.2014
mLandKz:
string;

procedure AddZeile(ArtNr: integer; st: astring; LOQ: astring; Preis: real;
  Bold: byte); // MD 03.08.2012     //MD 07.06.2013
begin
  Clear(AuSatz, Sizeof(AuSatz));
  SetStr('', AuSatz.Einheit, Sizeof(AuSatz.Einheit));
  SetStr(st, AuSatz.Bezeichnung, Sizeof(AuSatz.Bezeichnung));
  AuSatz.LaNummer := ArtNr;
  AuSatz.Einzelpreis := Preis;
  AuSatz.RabattPreis := Termin; // außerhalb gesetzt
  AuSatz.Bold := Bold;
  SetStr(LOQ, AuSatz.LOQ_Unit, Sizeof(AuSatz.LOQ_Unit)); // MD 03.08.2012
  if ArtNr < 0 then
  begin
    AuSatz.PaketFlag := 1;
    AuSatz.LaNummer := -ArtNr;
  end;
  AuSatz.StatusTest := StatusCurrTest; // XF 17.10.2014
  ms.Write(AuSatz, Sizeof(AuSatz));
end;

procedure PaketDurchsuchen;
var
  i, j, k, l, ze, pn, sn: integer;
  b, found: boolean;
  st: astring;
  PaketSatz: PaketType;
  harr: array [1 .. 15] of integer;
  harn: array [1 .. 15] of integer;
  Stl: TStringlist;
begin
  Clear(PaketArr, Sizeof(PaketArr));
  if DatumVali(Datum) < DatumGeti(1, 4, 2010) then
    exit;
  Stl := TStringlist.create;
  PaketVz.FirstInt(pn, sn, found);
  while found do
  begin
    LoadPaket(sn, PaketSatz);
    j := 0;
    for i := 1 to 15 do
      if PaketSatz.AnalyseArr15[i].E[1] > 0 then
        j := j + 1;
    b := false;
    for i := 1 to 10 do
      if PaketSatz.NurKunde[i] > 0 then
        b := true; // einschränkung vorhanden
    if b // evtl. nicht nehmen
    then
      for i := 1 to 10 do
        if PaketSatz.NurKunde[i] = KuSatz.Nummer then
          b := false;
    if b = false then
    // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
      Stl.Add(Rights('0' + Stri(j), 2) + Rights('00000000' + Stri(pn), 8));
    PaketVz.NextInt(pn, sn, found);
  end;
  Stl.Sort;
  for k := Stl.Count - 1 downto 0 do
  // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket)
  begin // prüfe ein Paket, ob es vorhanden ist
    GetPaket(ValNr(Copy(Stl[k], 3, 8)), PaketSatz);
    Clear(harr, Sizeof(harr));
    Clear(harn, Sizeof(harn));
    for j := 1 to 15 do
    begin
      harr[j] := -1; // muss nicht vorhanden sein, nicht definiert
      if PaketSatz.AnalyseArr15[j].E[1] > 0 then
      begin
        harr[j] := 0; // nicht vorhanden, ist zu suchen
        for ze := 1 to MaxPruefAuftrag do
          if PaketArr[ze].PaketNr = 0
          // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
          then
            if PrSatz.PruefAuftrag[ze].Art > 0 then
              if (PrSatz.PruefAuftrag[ze].Status in [1, 2])
              // 1=erfaßt, 2=fertig, 3=deaktiviert
                or ((PrSatz.PruefAuftrag[ze].Status = 0) and NurAuftrag)
              // zusätzlich ab 2.9.06
              then
                if PrSatz.PruefAuftrag[ze].PaNr = PaNr then
                  if (PrSatz.PruefAuftrag[ze].PBDat = 0) and (NurAuftrag = false)
                  then
                    NichtOk := true
                  else
                    for l := 1 to 10 do // 10 oder-Verknüpfungen möglich
                      if (PrSatz.PruefAuftrag[ze].Art div 10)
                        = (PaketSatz.AnalyseArr15[j].E[l] div 10)
                      // MD 05.06.2013
                      then
                      begin
                        harr[j] := PaketSatz.Nummer;
                        harn[j] := ze;
                      end;
      end;
    end;
    b := true;
    for i := 1 to 15 do
      if harr[i] = 0 then
        b := false;
    if b then
    begin
      j := 0;
      for i := 1 to 15 do
        if harr[i] > 0 then
        begin
          ze := harn[i];
          PaketArr[ze].PaketNr := PaketSatz.Nummer;
          j := j + 1;
          PaketArr[ze].LfdNr := j; // zur Kennung, nur bei 1 wirklich anzeigen
          st := GetPiKey(PrSatz.PruefAuftrag[ze].PBDat,
            PrSatz.PruefAuftrag[ze].PBLfd);
          SetStr(st, PaketArr[harn[i]].pbnr, Sizeof(PaketArr[harn[i]].pbnr));
        end;
    end;
  end;
end;

procedure Pruefung1(amj: TMonatJahr; sn: integer; PrSatz: ProbenType);
// trägt passende Sätze in MerkStl() ein
var
  ze: integer;
begin
  PaketDurchsuchen;
  // 03.08.2011 baut Array auf, versucht Paketpreise zu ermitteln

  for ze := 1 to MaxPruefAuftrag do
    if PrSatz.PruefAuftrag[ze].Art > 0 then
      if (PrSatz.PruefAuftrag[ze].Status in [1, 2])
      // 1=erfaßt, 2=fertig, 3=deaktiviert
        or ((PrSatz.PruefAuftrag[ze].Status = 0) and NurAuftrag)
      // zusätzlich ab 2.9.06
      then
      begin
        if PrSatz.PruefAuftrag[ze].PaNr = PaNr then
          if (PrSatz.PruefAuftrag[ze].PBDat = 0) and (NurAuftrag = false) then
            NichtOk := true
          else // muss mindestens existieren
          begin
            MerkStl.Add(GetPiKey(PrSatz.PiDat, PrSatz.PiLfd) + // 10
              Rights('0000000' + Stri(PaketArr[ze].PaketNr), 8) + // 8
              Rights('0' + Stri(PaketArr[ze].LfdNr), 2) + // 2
              Rights('000' + Stri(ze), 2) + // 2
              Rights('000' + Stri(amj), 4) + // 4
              Rights('00000' + Stri(sn), 6) + // 6
              Rights('0000000' + Stri(PrSatz.PruefAuftrag[ze].Art), 8)); // 8
          end;
      end;
end;

procedure ZeileAufbereiten(sh: ansistring);
var
  j: integer;
  st: astring;
begin
  hStl.Clear;
  sh := LStrip(sh);
  while Pos('  ', sh) > 0 do
    Delete(sh, Pos('  ', sh), 1); // alle Doppelblanks weg
  st := '';
  while Length(sh) > 0 do
  begin
    j := Pos(' ', sh);
    if j = 0 then
      j := Length(sh) + 1;
    if (GetArialTextLen(36, 0, 0, 0, st + ' ' + Copy(sh, 1, j - 1)) > 6.5) or
      (Length(st + ' ' + Copy(sh, 1, j - 1)) > 60) // 11.08.2011 ES
    then // Zeile wird sonst zu lang
    begin
      if Length(st) > 0 then
        hStl.Add(st);
      st := Copy(sh, 1, j - 1); // ohne Blank übernehmen
    end
    else
    begin
      if Length(st) > 0 then
        st := st + ' '; // ein Blank hinzufügen
      st := st + Copy(sh, 1, j - 1); // ohne Blank hinzufügen
    end;
    Delete(sh, 1, j);
  end;
  if Length(st) > 0 then
    hStl.Add(st);
end;

//
// XF 24.09.2014 Beginn
procedure fillWennDannTests(pPI: astring);
var
  i: integer;
begin
  WenDanAktGrp := 0;
  WenDanAktTst := 0;
  for i := MaxPruefAuftrag downto 1 do
  begin
    if PrSatz.PruefAuftrag[i].Art <> 0 then
    begin
      if PrSatz.PruefAuftrag[i].PaNr = PaNr then
        WenDanAktTst := PrSatz.PruefAuftrag[i].Art;
      break;
    end;
  end;
  if WenDanAktTst > 0 then
  begin
    for i := 1 to 20 do
    begin
      if PrSatz.WennDannTab[i].Art = WenDanAktTst then
        WenDanAktGrp := PrSatz.WennDannTab[i].WdGrp;
      if PrSatz.WennDannTab[i].Art = 0 then
        break;
    end;
  end;
  if WenDanAktGrp > 0 then
  begin
    for i := 1 to 20 do
    begin
      if PrSatz.WennDannTab[i].WdGrp > WenDanAktGrp then
      begin
        MehrerePA := Stri(PrSatz.WennDannTab[i].Art);
        StlMehrerePA.Add(pPI + MehrerePA);
      end;
      if PrSatz.WennDannTab[i].Art = 0 then
        break;
    end;
  end;
end;

//
procedure printWennDannTests(pPI: astring);
var
  wdTitleUsed: boolean;
  currPA, currPI: astring;
  i: integer;
begin
  if StlMehrerePA.Count > 0 then
  begin
    wdTitleUsed := false;
    for i := 0 to StlMehrerePA.Count - 1 do
    begin
      currPI := Copy(StlMehrerePA[i], 1, 10);
      if currPI = pPI then
      begin
        currPA := Copy(StlMehrerePA[i], 11, 8);
        //
        if wdTitleUsed = false then
        begin
          AddZeile(0, ' ', '', 0, 0);
          if KuSatz.Sprache = 1 then
            AddZeile(0,
              gx('5795:Depending on the results of the above mentioned tests,'),
              '', 0, 0)
          else
            AddZeile(0,
              gx('5793:Abhängig von den Ergebnissen werden anschließend'),
              '', 0, 0);
          if KuSatz.Sprache = 1 then
            AddZeile(0,
              gx('5796: the following tests will be performed subsequently:'),
              '', 0, 0)
          else
            AddZeile(0, gx('5794: folgende Analysen durchgeführt:'), '', 0, 0);
          wdTitleUsed := true;
        end;

        LoadAnalyseart(AnalyseVz.ReadInt(Vali(currPA)), AnSatz);
        currPA := Copy(currPA, 2, 6) + ' ';
        if KuSatz.Sprache = 1 then
          currPA := currPA + AnSatz.LangtextE
        else
          currPA := currPA + AnSatz.LangtextD;
        AddZeile(0, currPA, '', 0, 0);
      end;
    end;
  end;
end;
// XF 24.09.2014 Ende
//
begin
  if Calls.CheckZugriffT(101) = false then
    exit;
  NurAuftrag := true;
  PdfFlag := true; // MD 15.11.2011

  st := gx('2957:Neue Auftragsbestätigung');
  PrSatz := self.Data;
  Stl := TStringlist.create;
  for i := 1 to MaxPruefAuftrag do
  begin
    PaZuordnung[i] := PrSatz.PruefAuftrag[i].PaNr;
    if PaZuordnung[i] > 0 then
      if Stl.IndexOf(Stri(PaZuordnung[i])) < 0 then
        Stl.Add(Stri(PaZuordnung[i]));
  end;
  Stl.Sort;
  if Stl.Count = 0 then
  begin
    Stl.Free;
    ZurInfo(gx('2958:Es ist noch keine PA-Nummer vergeben worden.'));
    exit;
  end;
  PaNr := ValNr(Stl[0]);
  if Stl.Count > 1 then
  begin
    Application.CreateForm(TComboAuswahl, Combo);
    Combo.Caption := gx('2959:PA-Nummer auswählen');
    Combo.ComboBox.Items.AddStrings(Stl);
    Combo.InfoLabel.Caption := gx('2960:Wählen Sie hier eine PA-Nummer aus:');
    Combo.ShowModal;
    if Combo.Ergebnis > 0 then
      PaNr := Combo.Ergebnis
    else
      PaNr := 0;
  end;
  Stl.Free;
  if PaNr = 0 then
    exit;
  nr := FaktuVz.ReadInt(PaNr);
  if nr = 0 then
  begin
    ZurInfo(sx1(gx('2961:Die PA-Nr. %1 ist nicht in der Kartei vorhanden.'),
      Stri(PaNr)));
    exit;
  end;
  // 03.08.2011 ES
  ReadDatenSatz(fFaktu, nr, FaSatz);
  PaDat := FaSatz.PiDat; // kann nur mit diesem Datum existieren

  pn := PrSatz.KundenNummer0;
  for i := 1 to MaxPruefAuftrag do
    if PaZuordnung[i] = PaNr
    // ab 30.06.2008 auf diverse Kunden prüfen und zuordnen
    then
    begin
      if PrSatz.PruefAuftrag[i].FuerKunde = 1 then
        pn := PrSatz.KundenNummer1;
      if PrSatz.PruefAuftrag[i].FuerKunde = 2 then
        pn := PrSatz.KundenNummer2;
      break;
    end;
  //

  i := KundenNrVz.ReadInt(pn);
  if i = 0 then
  begin
    ZurInfo(gx('2962:Die Kundennummer ') + Stri(pn) +
      gx('2963: ist nicht ok.'));
    exit;
  end;
  LoadKunde(i, KuSatz);
  if FaSatz.KuNr <> KuSatz.Nummer then
  begin
    ZurInfo(gx('2962:Die Kundennummer ') + Stri(pn) +
      gx('2963: ist nicht ok.'));
    exit;
  end; // doppelte Texte!!

  Show;
  ActJob(NetJobNr, self);

  Clear(Data, Sizeof(Data));
  Data.Nummer := 0; // noch, erst vorm Speichern festlegen!
  Data.Aenderungsdat := Now;
  Data.BestellDat := DatumVali(Datum);
  Data.FibuFertig := 1;
  Data.Erledigt := 0;
  Data.RechDat := DatumVali(Datum);
  Data.KuNummer := pn;
  GetKunde(pn, KuSatz);
  st := Strip(Copy(KuSatz.KKuerzel, 1, 13)) + ' ' + cxPA + Stri(PaNr);
  SetStr(st, Data.Kuerzel, Sizeof(Data.Kuerzel));
  Data.KuName1 := KuSatz.Firma;
  SetStr(KuSatz.Zusatz1, Data.KuName2, Sizeof(Data.KuName2));
  Data.KuName3 := KuSatz.Zusatz2; // zusätzlich ab 06.09.06
  SetStr(KuSatz.KStrasse, Data.KuStrasse, Sizeof(Data.KuStrasse));
  SetStr(Strip(Strip(KuSatz.Plz) + ' ' + Strip(KuSatz.Ort)), Data.KuOrt,
    Sizeof(Data.KuOrt));
  SetStr(KuSatz.Telefon, Data.KuTelefon, Sizeof(Data.KuTelefon));
  SetStr(KuSatz.Telefax, Data.KuTelefax, Sizeof(Data.KuTelefax));
  mLandKz := Strip(KuSatz.Landkz);
  // MS: 30.08.2017
  // Laut Herrn Kastirr, das Land nur bei deutschsprachigen Ländern in deutsch,
  // sonst in englisch.
  if (mLandKz = 'DE') or (mLandKz = 'D') or (mLandKz = 'AT') or (mLandKz = 'A')
    or (mLandKz = 'CH') then
    Land := landausLandkz(KuSatz.Landkz, true)
  else
    Land := landausLandkz(KuSatz.Landkz, false);
  SetStr(Land, Data.KuLand, Sizeof(Data.KuLand));
  if Length(Strip(KuSatz.Rechnungadresse.Firma)) > 0 then
  begin
    Data.KuName1 := KuSatz.Rechnungadresse.Firma;
    SetStr(KuSatz.Rechnungadresse.Zusatz, Data.KuName2, Sizeof(Data.KuName2));
    SetStr('', Data.KuName3, Sizeof(Data.KuName3));
    SetStr(KuSatz.Rechnungadresse.Strasse, Data.KuStrasse,
      Sizeof(Data.KuStrasse));
    SetStr(Strip(Strip(KuSatz.Rechnungadresse.Plz) + ' ' +
      Strip(KuSatz.Rechnungadresse.Ort)), Data.KuOrt, Sizeof(Data.KuOrt));
    Data.KuLand := KuSatz.RgLand;
  end;

  Data.UmstId := KuSatz.UmstId;
  Data.MwstKz := KuSatz.MwstKz;
  Data.Sprache := KuSatz.Sprache;
  Data.SkontoTage := KuSatz.SkontoTage;
  Data.SkontoProzent := KuSatz.SkontoProzent;
  Data.NettoTage := KuSatz.NettoTage;
  Blank(Data.RechnungNummer, Sizeof(Data.RechnungNummer));
  Stl := TStringlist.create;
  Stl.Add(gx('2965:<Z> <R>'));
  SetStlToBuffer(Data.Fusstext, Sizeof(Data.Fusstext), Stl);
  Stl.Free;
  ms := TMemorystream.create;
  ms.Position := 0;
  MerkStl := TStringlist.create;
  MerkMs := TMemorystream.create;

  n64 := 0;
  PaAnz := 0; // wird später erhöht, falls alles ok
  //
  MehrerePA := ''; // XF
  StlMehrerePA := TStringlist.create; // XF
  // 03.08.2011 ES versuche, zunächst alle Proben durchzulesen und jeweils mögliche Pakete zu suchen
  NichtOk := false;
  amj := GetMjAusDat(PaDat);
  OpenArchiv(amj);
  ky := GetProbenKey(Data.KuNummer, PaDat, 0);
  ArProbenVz.GetTeilSatznrListe(ky, 8 + 6, MerkMs);
  for i := 0 to (MerkMs.Size div 4) - 1 do
  begin
    MerkMs.Position := i * 4;
    MerkMs.Read(nr, 4);
    LoadArProbe(nr, PrSatz);
    Pruefung1(amj, nr, PrSatz);
    if PrSatz.WennDannTab[1].Art <> 0 then // XF
      fillWennDannTests(GetPiKey(PrSatz.PiDat, PrSatz.PiLfd)); // XF
  end;
  ProbenVz.GetTeilSatznrListe(ky, 8 + 6, MerkMs);
  for i := 0 to (MerkMs.Size div 4) - 1 do
  begin
    MerkMs.Position := i * 4;
    MerkMs.Read(nr, 4);
    LoadProbe(nr, PrSatz);
    Pruefung1(0, nr, PrSatz);
    if PrSatz.WennDannTab[1].Art <> 0 then // XF
      fillWennDannTests(GetPiKey(PrSatz.PiDat, PrSatz.PiLfd)); // XF
  end;
  MerkStl.Sort;
  PaUsed := MerkStl.Count > 0;
  NichtOk := MerkStl.Count = 0;
  if PaUsed = false then
  begin
    ZurInfo(sx2(gx('2968:Die %1-Nr. %2 wurde bislang nicht verwendet.'), cxPA,
      Stri(PaNr)));
    NichtOk := true;
  end;
  PaUsed := false;
  PiUsed := false;

  // 03.08.2011 versuche, zunächst alle Proben durchzulesen, alle PAs zu finden und jeweils mögliche Pakete zu suchen
  LastSt := '';
  vorLastSt := ''; // XF
  for l := 0 to MerkStl.Count - 1 do
  begin
    st := MerkStl[l];
    PaketNr := Vali(Copy(st, 11, 8));
    PaketLfd := Vali(Copy(st, 19, 2));
    ze := Vali(Copy(st, 21, 2));
    amj := Vali(Copy(st, 23, 4));
    nr := Vali(Copy(st, 27, 6));
    if amj > 0 then
      LoadArProbe(nr, PrSatz)
    else
      LoadProbe(nr, PrSatz);
    NeuPiFlag := true;
    if Copy(st, 1, 10) = LastSt then
      NeuPiFlag := false;
    vorLastSt := LastSt;
    LastSt := Copy(st, 1, 10);
    Termin := 0;

    if PaUsed = false then
    begin
      if Data.Sprache = 1 then
        AddZeile(0, gx('2970:Intertek-Order-No. ') + Stri(PaNr), '', 0, 0)
        // MD 03.08.2012
      else
        AddZeile(0, gx('2971:Intertek-Auftrag-Nr. ') + Stri(PaNr), '', 0, 0);
      // MD 03.08.2012
      PaUsed := true;
      PiUsed := false;
    end;
    if NeuPiFlag then
    begin
      st := '';
      if PiUsed then
      begin
        printWennDannTests(vorLastSt); // XF
        st := gx('2972:<L>')
      end;
      AddZeile(0, st, '', 0, 0); // MD 03.08.2012
      if Data.Sprache = 1 then
        st := gx('2973:Your Reference: ')
      else
        st := gx('2974:Ihre Probe: ');
      AddZeile(0, st, '', 0, 1);
      // 23.08.2011 ES neue Zeile und Folgezeilen auf Länge 60 Zeichen begrenzen    //MD 03.08.2012
      hStl := TStringlist.create;
      st := Strip(PrSatz.Charge1);
      ZeileAufbereiten(st); // belegt zeilenweise hStl
      for i := 0 to hStl.Count - 1 do
        AddZeile(0, hStl[i], '', 0, 1); // MD 03.08.2012
      hStl.Clear;
      sh := Strip(PrSatz.Charge2);
      ZeileAufbereiten(sh); // belegt zeilenweise hStl
      for i := 0 to hStl.Count - 1 do
        AddZeile(0, hStl[i], '', 0, 1); // MD 03.08.2012
      hStl.Clear;
      sh := Strip(PrSatz.Charge3);
      ZeileAufbereiten(sh); // belegt zeilenweise hStl
      for i := 0 to hStl.Count - 1 do
        AddZeile(0, hStl[i], '', 0, 1); // MD 03.08.2012
      hStl.Free;
      { if Length(sh)>0
        then
        if GetArialTextLen(40,0,0,0,st+' '+sh)<=4.0
        then st:=st+' '+sh
        else begin Addzeile(0,st,0); st:=sh; end;
        Addzeile(0,st,0); }    // Ende 23.08.2011 ES auf Länge begrenzen

      if Data.Sprache = 1 then
        st := gx('2975:Our Reference: ') + cxPI + GetPiKey(PrSatz.PiDat,
          PrSatz.PiLfd) + gx('2976: dated ')
      else
        st := gx('2977:Unsere Nr: ') + cxPI + GetPiKey(PrSatz.PiDat,
          PrSatz.PiLfd) + gx('2978: vom ');
      AddZeile(0, st + Datumstri(PrSatz.PiDat), '', 0, 0); // MD 03.08.2012
    end;
    if (PaketNr > 0) and
    // 2. Möglichkeit, einen Text für Paket-Zugehörigkeit anzuzeigen
      (PaketLfd = 1) // nur beim 1. Vorkommen dieses Pakets einmal ausgeben
    then // hier als Zusatz den Kurztext oder Langtext je nach Sprache ausgeben
    begin
      GetPaket(PaketNr, PaketSatz);
      Termin := 0;
      AddZeile(0, '', '', 0, 0);
      // 1 Leerzeile einfügen                       //MD 03.08.2012
      if Data.Sprache = 1 then
        AddZeile(0, gx('5479:The following tests are part of the package P') +
          Stri(PaketNr) + ':', '', 0, 0) // MD 03.08.2012
      else
        AddZeile(0,
          gx('5480:Folgende Analysen sind Bestandteile des Pakets Nr. P') +
          Stri(PaketNr) + ':', '', 0, 0); // MD 03.08.2012
      hStl := TStringlist.create;
      if KuSatz.Sprache = 1 then
        GetStlFromBuffer(PaketSatz.LangtextE, Sizeof(PaketSatz.LangtextE), hStl)
      else
        GetStlFromBuffer(PaketSatz.LangtextD,
          Sizeof(PaketSatz.LangtextD), hStl);
      st := '';
      for i := 0 to hStl.Count - 1 do
        st := st + hStl[i] + ' ';
      ZeileAufbereiten(st); // belegt zeilenweise hStl
      for i := 0 to hStl.Count - 1 do
        AddZeile(0, hStl[i], '', 0, 0); // MD 03.08.2012
      hStl.Free;
    end;

    LoadAnalyseart(AnalyseVz.ReadInt(PrSatz.PruefAuftrag[ze].Art), AnSatz);
    StatusCurrTest := PrSatz.PruefAuftrag[ze].Status; // XF 17.10.2014
    r := 0; // kein Preis in dieser Auftragsbestätigung
    j := PrSatz.PruefAuftrag[ze].TerminDat;
    if PrSatz.PruefAuftrag[ze].NachuntersuchNr > 0 then
    begin
      j := 0;
      k := PrSatz.PruefAuftrag[ze].NachuntersuchNr;
      j := PrSatz.PruefAuftrag[ze].TerminDat;
      // if k in [1..5]
      // then j:=PrSatz.NachuntersuchTab[k].TerminDat;
      // if j=0
      // then j:=PrSatz.PruefAuftrag[ze].TerminDat;
    end;
    if j = 0 then
      j := PrSatz.TerminDat;
    if j = 0 then
    begin
      j := PrSatz.PiDat;
      if AnSatz.Unterauftrag > 0 then
        k := 8
      else
        k := 5; // Standardwerte
      while k > 0 do
      begin
        j := j + 1;
        if DatumTest(Datumstri(j)) > 0 then
          k := k - 1;
      end;
    end;
    Termin := j; // 17.11.2007

    if KuSatz.Sprache = 1 then
      st := AnSatz.LangtextE
    else
      st := AnSatz.LangtextD;
    ArtNr := AnSatz.Nummer;
    st := Strip(st);
    while GetArialTextLen(40, 0, 0, 0, st) > 4.0 do
    begin
      k := 0;
      for j := 1 to Length(st) do
        if Copy(st, j, 1) = ' ' then
          if GetArialTextLen(40, 0, 0, 0, Copy(st, 1, j - 1)) <= 4.0 then
            k := j;
      if k = 0 then // kein Blank gefunden, Trennung erzwingen
        for j := 1 to Length(st) do
          if GetArialTextLen(40, 0, 0, 0, Copy(st, 1, j)) <= 4.0 then
            k := j;
      AddZeile(ArtNr, Strip(Copy(st, 1, k)), '', 0, 0);
      ArtNr := 0;
      Delete(st, 1, k);
    end;

    Clear(PSatz, Sizeof(PSatz));
    if amj = 0 then
    begin
      sn := PruefVZ.ReadStr(GetPruefKey(PrSatz.PiDat, PrSatz.PiLfd, ze));
      if sn > 0 then
      begin
        fSeek(fPruef, sn);
        fRead(fPruef, PSatz);
      end;
    end
    else
    begin
      OpenArchiv(amj);
      sn := ArPruefVz.ReadStr(GetPruefKey(PrSatz.PiDat, PrSatz.PiLfd, ze));
      if sn > 0 then
      begin
        fSeek(fArPruef, sn);
        fRead(fArPruef, PSatz);
      end;
    end;
    r1 := 0;
    if NurAuftrag and (Length(sh) = 0) then
      r1 := r;
    BestGrSt := '';
    if AnSatz.BGnichtaufAB = 0 then // MD 15.08.2012
    begin
      if PSatz.BestGrenzen[1].Eingetragen = 27 then
      begin
        if PSatz.BestGrenzen[1].MaxWertNb > 0 then
          BestGrSt := Strr(PSatz.BestGrenzen[1].MaxWertNb) + ' ' +
            PSatz.BestGrenzen[1].Einheit;
      end
      else
      begin
        if AnSatz.Teil[1].MaxWertNbV > 0 then
          BestGrSt := Strr(AnSatz.Teil[1].MaxWertNbV) + ' ' + AnSatz.Teil
            [1].EinheitV;
      end;
    end;

    if (PSatz.Unterauftrag = 1) then
    begin
      if (KuSatz.Sprache = 1) then
        st := st + ' (subcontracted)'
      else
        st := st + ' (Unterauftrag)';
    end; // if
    // MD 15.08.2012
    AddZeile(ArtNr, Strip(st), BestGrSt, r1, 0);
    // Rest einfügen vom Text, evtl. Preis
    ArtNr := AnSatz.Nummer; // KAF 04.09.2015
    // MD 03.08.2012 Beginn
    ParaEintrag := false;
    if ArtNr > 0 then
    begin
      for i := 1 to MaxPruefItems do
      begin
        if PSatz.BestGrenzen[i].Eingetragen = 27 then
        begin
          if AnSatz.Teil[i].FixListeNr > 0 then
          begin
            // Parameterauswahlliste
            GetParaFix(AnSatz.Teil[i].FixListeNr, PSatz.Messwert[i].FixListItem,
              ParaFixSatz);
            if (ParaFixSatz.PBFlag = 0) and (PSatz.Messwert[i].FixListItem > 0)
            then
            begin
              if KuSatz.Sprache = 1 then
                st := '-' + ParaFixSatz.TextE
              else
                st := '-' + ParaFixSatz.TextD;
              if ParaEintrag = false then
              begin
                ParaEintrag := true;
                if KuSatz.Sprache = 1 then
                  AddZeile(0, gx('5650:with following parameter(s)'), '', 0, 0)
                else
                  AddZeile(0, gx('5651:mit folgenden Parameter(n)'), '', 0, 0);
              end;
              if PSatz.BestGrenzen[i].MaxWertNb > 0 then
                BestGrSt := Strr(PSatz.BestGrenzen[i].MaxWertNb) + ' ' +
                  PSatz.BestGrenzen[i].Einheit;
              AddZeile(0, st, BestGrSt, 0, 0);
            end;
          end
          else
            { begin
              if AnSatz.Teil[I].VarListeNr = 0 then
              Begin
              Addzeile(0,St,Strr(PSatz.BestGrenzen[I].MaxWertNb) + PSatz.BestGrenzen[I].Einheit, 0);
              end;
              end;
            } end;
      end;
    end;
    if ParaEintrag then
      AddZeile(0, '', '', 0, 0); // leere Zeile //MD 03.08.2012

    // MD 03.08.2012 Ende
    sh := Strip(PSatz.KundenAuftrag);
    if Length(sh) > 0 then
    begin
      if KuSatz.Sprache = 1 then
        sh := gx('2979:Your Order-No. : ') + sh
      else
        sh := gx('2980:Ihre Auftragsnummer: ') + sh;
      if GetArialTextLen(40, 0, 0, 0, st + ', ' + sh) <= 4.0 then
      begin
        st := st + ', ' + sh;
        sh := '';
      end;
    end;
    if Length(sh) > 0 then
    begin
      r1 := 0;
      if NurAuftrag then
        r1 := r;
      AddZeile(0, sh, '', r1, 0); // MD 03.08.2012
    end;
    if NurAuftrag = false then
    begin
      st := GetPiKey(PrSatz.PruefAuftrag[ze].PBDat,
        PrSatz.PruefAuftrag[ze].PBLfd);
      if KuSatz.Sprache = 1 then
        st := gx('2981:Analytical Report No. ') + st + gx('2982: dated ') +
          Datumstri(PrSatz.PruefAuftrag[ze].PBDat)
      else
        st := gx('2983:Prüfbericht-Nr. ') + cxPB + st + gx('2984: vom ') +
          Datumstri(PrSatz.PruefAuftrag[ze].PBDat);
      AddZeile(0, st, '', r, 0);
      // Rest einfügen und Preis                    //MD 03.08.2012
    end;
    // Addzeile(0,'',0);  // Leerzeile  nicht notwendig, automatisch beim nä.Posten
    n64 := n64 + Val64(Rdm(r));
    PiUsed := true;
  end;
  vorLastSt := ''; // XF 08.04.2016
  // XF 24.09.2014 Beginn
  for i := 0 to StlMehrerePA.Count - 1 do
  begin
    if LastSt + MehrerePA = StlMehrerePA[i] then
      vorLastSt := LastSt; // ** //KAF 26.06.2015 String 'depending'
  end;
  if (Length(vorLastSt) > 0) then
    printWennDannTests(vorLastSt);
  StlMehrerePA.Free;
  // XF 24.09.2014 Ende
  MerkMs.Free;
  MerkStl.Free;
  if PaUsed then
  begin
    if NichtOk then
      ZurInfo(sx2
        (gx('2985:Die %1-Nr. %2 enthält Prüfaufträge, die noch nicht fertig sind.'),
        cxPA, Stri(PaNr)));
    AddZeile(0, gx('2987:<L>'), '', 0, 0); // MD 03.08.2012
    PaAnz := PaAnz + 1;
    if PaAnz <= 20 then
      Data.PaList[PaAnz] := PaNr;
  end;
  ms.Position := 0;

  if PaAnz = 0 then
    ZurInfo(sx1
      (gx('2988:Es wurde keine %1-Nummer verwendet. Es wird keine Rechnung angelegt.'),
      cxPA))
  else
  begin
    NeuNr := PcNr;
    Data.Nummer := 0; // zunächst auf Null stehen lassen
    Data.RechGut := 'A';
    st := '';
    for i := 1 to PaAnz do
      st := st + Stri(Data.PaList[i]) + ' ';
    SetStr(st, Data.RechnungNummer, Sizeof(Data.RechnungNummer));
    Data.RechDat := DatumVali(Datum);
    Data.Aenderungsdat := Now;
    // nun ausdrucken
    Drucker := TDru.create();
    Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
    if PdfFlag then
      i := 4
    else
      i := 2;
    Drucker.Reset(i);
    Drucker.Titel := gx('2989:AUF') + Stri(Data.PaList[1]);
    if true then

    // if (pos(UPS('PDFMailer'),UPS(strip(wfix.DruckerAnschluss[4]))) > 0) or (pos(UPS('PDF Mailer'),UPS(strip(wfix.DruckerAnschluss[4]))) > 0)                       //vorläufige Frage für die Umstellungszeit
    // then
    begin
      AuftragDrucken(i, 1, Data, ms, Drucker, true, PSatz.PiDat, TatManuell,
        cxPI + GetPiKey(AktDat, AktLfd)); // 2=Brief, 4=PDF,
      Drucker.Print;
    end;
    // MD 30.08.2012 Beginn
    // Hier in der Probe prüfen, ob sie Analyseart auf der gerade gedruckten AB steht
    for i := 1 to MaxPruefAuftrag do
    begin
      if PrSatz.PruefAuftrag[i].Art > 0 then
      begin
        if PrSatz.PruefAuftrag[i].PaNr = PaNr then
          self.Data.PruefAuftrag[i].ABSent := 1;
      end;
    end;
    // MD 30.08.2012 Ende
    Drucker.Free;
    SaveButtonClick(self);
  end;
  ms.Free;
end;

procedure TProbeEin.BemerkungClick(Sender: TObject; create: boolean);
// KAF 08.07.2015
var
  Stl: TStringlist;
  Memo: TMemotext;
begin
  if create or Bemerkung.IsExistBemerkungFile(Data) then // KAF 10.07.2015
  begin
    BemerkungTextForm.Data := Data;
    BemerkungTextForm.ReadOnly := Data.Abgeschlossen > 0;
    BemerkungTextForm.create := create;
    BemerkungTextForm.Show;
  end;
end;

function TProbeEin.BestimmeAutoXML(aKusatz: KundenType): Boolean;
begin
  result :=
  // 1. Kunde
    ((aKusatz.Nummer = Data.KundenNummer0) and (chbAutoXML1.Checked))
  // 2. Kunde
    or ((aKusatz.Nummer = Data.KundenNummer1) and (chbAutoXML2.Checked))
  // 3. Kunde
    or ((aKusatz.Nummer = Data.KundenNummer2) and (chbAutoXML3.Checked));
end;

procedure TProbeEin.btnAllHoneytraceClick(Sender: TObject);
begin
  PostMessage( Handle,
               cHoneytraceActiveAll,
               Integer(THoneytraceMessage.Create(THoneytraceModus(cmbHoneytraceModus.ItemIndex),
                                                 true, //force
                                                 KuSatz.Nummer
                                                 )),0);
end;

procedure TProbeEin.btnBemerkungClick(Sender: TObject);
begin

  BemerkungClick(nil, true); // KAF 08.07.2015

end;

procedure TProbeEin.btnBemerkungUebernehmenClick(Sender: TObject);
begin
  if (mtPA.IsEmpty)
  then exit;

  mtPA.Edit;
  mtPA['Text'] := PaBemerkung.Lines.Text;
  mtPA.Post;
end;

procedure TProbeEin.btnCSMClick(Sender: TObject);
begin
  // if Assigned(FUniLabAuftrag) then
  // begin
  // FUniLabAuftrag.Show;
  // FUniLabAuftrag.BringToFront;
  // end;
  // FUniLabAuftrag.prpProbe := Data;
  // FUniLabAuftrag.DoRefresh;
end;

procedure TProbeEin.btneMailClick(Sender: TObject);
var
  Adress, Subject, Body: astring;
begin
  if KuSatz.BerichtPdfEmail <> '' then
    Adress := Strip(KuSatz.BerichtPdfEmail)
  else
    Adress := Strip(KuSatz.eMail);

  if KuSatz.Sprache = 1 then
  Begin
    Body := gx('5674:Enclosed please find the results for your samples.') +
      '%0D%0A' + '%0D%0A'; // + crlf +crlf;
    Body := Body +
      gx('5675:In case of any residues below the limits of quantification, separate PDFs are attached to this email.')
      + '%0D%0A' + '%0D%0A'; // + crlf + crlf;
    Body := Body +
      gx('5676:The attached documents were created and signed electronically. Original signed documents will follow by postal mail or courier.')
      + '%0D%0A' + '%0D%0A'; // + crlf + crlf;
    Subject := gx('5680:Your sample report(s)');
  End
  else
  Begin
    Body := gx
      ('5677:Beiliegend erhalten Sie die Ergebnisse der durchgeführten Untersuchungen.')
      + '%0D%0A' + '%0D%0A'; // + crlf + crlf;
    Body := Body +
      gx('5678:Im Falle von Rückständen unterhalb der Bestimmungsgrenzen sind dieser Mail separate PDFs beigefügt.') + '%0D%0A' + '%0D%0A'; // + crlf + crlf;
    Body := Body +
      gx('5679:Bei den Anlagen handelt es sich um elektronisch erstellte und elektronisch unterschriebene Dokumente. Die unterschriebenen Originale folgen per Post.')
      + '%0D%0A' + '%0D%0A'; // + crlf + crlf;
    Subject := gx('5681:Ihr(e) Prüfbericht(e)');
  End;

  OpenMailWindow(self.Handle, Adress, Subject, Body);
end;

procedure TProbeEin.btnEtikettLokalClick(Sender: TObject);
begin
  DruckeEtikettCom(Sender);
end;

procedure TProbeEin.btnKeinerHoneytraceClick(Sender: TObject);
begin
  PostMessage(Handle,
              cHoneytraceActiveAll,
              Integer(THoneytraceMessage.Create(htmNoCreate,
                                                true, //force
                                                KuSatz.Nummer
                                                )),0);
end;

procedure TProbeEin.btnMibiProbenbeglClick(Sender: TObject);
var
  Drucker: TDru;
  Stl: TStringlist;
  i: integer;
  mProbe: TProbe;
  mPruefArr: PPruefArrayType;
begin
  MibiRefDatumExit(nil);
  //
  SaveButtonClick(Sender);
  Stl := nil;
  PaNrVergeben(Stl); // ohne Rückgabe der Liste
  Drucker := TDru.create();
  Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
  Drucker.Reset($10); // geä. wg. Druck mit Archivierung
  Drucker.Titel := gx('2806:PI-Begleitschein');

  // DruckeProbenBegleitscheine1(Data,Drucker, True, 0, True);  // alle Scheine drucken, pro Laborgruppe ein Blatt
  { DONE -cDruckeProbenBegleitscheine : DruckeProbenBegleitscheine }
  new(mPruefArr);
  mProbe := TProbe.create;
  try
    FillChar(mPruefArr^, Sizeof(mPruefArr^), 0);
    Calls.LoadPruefArr(Data, mPruefArr);
    mProbe.LadisProbe := Data;
    mProbe.FuellePruefauftragsListe(mPruefArr);
    mProbe.SortTermin;
    DruckeProbenBegleitscheine1(Data, Drucker, true, 0, true, DatumVali(MibiRefDatum.Text), mProbe);
    // alle Scheine drucken, pro Laborgruppe ein Blatt
  finally
    Dispose(mPruefArr);
    mProbe.Free;
  end;

  // Drucker.Preview;                                                            //XF 16.06.2014 Nicht Preview sondern PreviewModal
  Drucker.PrintEx(true);
  Drucker.Free;
  // MD 13.06.2013 Beginn
  Data.DruckKz := Data.DruckKz or cPGS_DruckKz;
  SaveButtonClick(Sender);
end;

procedure TProbeEin.btnProbenCheckClick(Sender: TObject);
begin
  tmProbenCheck.Enabled := true;
  fNoInfoForm := false;
  fInfoForm.Visible := true;
  fInfoForm.BringToFront;
end;

procedure TProbeEin.btnWieKundeClick(Sender: TObject);
begin
  LoadKunde(KundenNrVz.ReadInt(Data.KundenNummer0), KuSatz);
  Data.PBSpracheEx := KuSatz.PBSprache;
  // MS 15.03.2018 Beginn
  chbSprachePB.Checked[integer(TSprache.Deutsch)] := istSpracheGesetzt(Data.PBSpracheEx, TSprache.Deutsch);
  chbSprachePB.Checked[integer(TSprache.Englisch)] := istSpracheGesetzt(Data.PBSpracheEx, TSprache.Englisch);
  // MS 15.03.2018 Ende
end;

procedure TProbeEin.C13_Import(var aPrSatz: PruefType; aSnr, aFileNr: integer);
var
  mPI64: Int64;
begin
  if fC13data.C13Pruefen(getPI_Nr(), aPrSatz) then
  begin
    fSeek(aFileNr, aSnr);
    fWrite(aFileNr, aPrSatz);
    // MS: 07.05.2019
    // Die Kollegen aus PB-Wesen möchten keine Meldung.
    // LadisMessage('Daten für C13-Analyse aus SQL-DB in Ergebnisse eingetragen!', mtInformation);
  end;
end;

procedure TProbeEin.cbTatManuellClick(Sender: TObject);
var
  s: STring;
begin
  TatManuell := '';
  if cbTatManuell.Checked then
  begin
    s := InputBox('Fügen Sie bitte einen TAT', 'TAT', '');
    TatManuell := Copy(Trim(s), 0, 7);
  end;
  lblTatManuell.Caption := TatManuell;
  // ShowMessage('It was ' + TatManuell);
end;

procedure TProbeEin.Charge1Change(Sender: TObject);
var
  mTmp: TEdit;
  mText, mRest: string;
begin
  mTmp := (Sender as TEdit);
  mTmp.OnChange := nil;
  try
    if not mTmp.Focused then
      exit;
    if not CheckProbenbezeichnung(mTmp, mTmp.Color) then
    begin
      mTmp.Color := clRed;
    end
    else
    begin
      mTmp.Color := clWindow;
      FOrgText := mTmp.Text;
    end;
  finally
    mTmp.OnChange := Charge1Change;
  end;

  //
  // if (mTmp.MaxLength > 0) and (mLaenge > mTmp.MaxLength) then
  // begin
  // mTmp.Text := Copy(mTmp.Text,1,mTmp.MaxLength);
  // LadisMessage('Maximal '+ IntToStr(mTmp.MaxLength) + ' erlaubt!');
  // end;
end;

procedure TProbeEin.Charge1Enter(Sender: TObject);
begin
  FOrgText := (Sender as TEdit).Text;
end;

procedure TProbeEin.chbSprachePBClick(Sender: TObject);
begin
  chbSprachePB.ItemIndex := -1;
  Data.PBSpracheEx := 0;

  if chbSprachePB.Checked[integer(TSprache.Deutsch)]
  then Data.PBSpracheEx := (Data.PBSpracheEx or cSprachenBitMasks [TSprache.Deutsch]);

  if chbSprachePB.Checked[integer(TSprache.Englisch)]
  then Data.PBSpracheEx := (Data.PBSpracheEx or cSprachenBitMasks [TSprache.Englisch]);

  PruefeProbenbezeichnungen();
end;

procedure TProbeEin.CheckAllHoneytrace(aHoneytraceModus: THoneytraceModus; aForce: Boolean);
var
  I: Integer;
begin
  if not (aHoneytraceModus in [htmNoCreate, htmCreateProduction, htmCreateTest])
  then raise ELadisException.Create('TProbeEin.CheckAllHoneytrace'+#13#10+'Honeytrace-Modus ist ungültig!');

//  if (THoneytraceModus(cmbHoneytraceModus.ItemIndex) in [htmCreateProduction, htmCreateTest])
  if(aHoneytraceModus in [htmCreateProduction, htmCreateTest])
  then begin
    for I := 0 to ProbenAnalysenListe.Count - 1
    do ProbenAnalysenListe.SetzeHoneytrace(fPI64,
                                           ProbenAnalysenListe[i].ULfd,
                                           aHoneytraceModus,
                                           aForce);
  end
  else begin
    for I := 0 to ProbenAnalysenListe.Count - 1
    do ProbenAnalysenListe.SetzeHoneytrace(fPI64,
                                           ProbenAnalysenListe[i].ULfd,
                                           THoneytraceModus.htmNoCreate,
                                           true);
  end; //if

  ErgebnisGrid.Refresh;
end;

function TProbeEin.checkAnalyseCSM(aPI: Int64; aAnalyse: integer): Boolean;
var
  mFehlerListe: TStringlist;
begin
  result := true;
  if Assigned(FUniLabSql) then
  begin
    mFehlerListe := TStringlist.create;
    try
      if not TdUniLabSql.CheckAnalyseNr(aPI, aAnalyse, mFehlerListe) then
      begin
        result := false;
        LadisMessage(mFehlerListe.Text, mtInformation);
      end;
    finally
      mFehlerListe.Free;
    end;
  end;
end;

function TProbeEin.checkAuftragCSM(aProbenData: ProbenType; aLfdNr: integer): Boolean;
var
  mFehlerListe: TStringlist;
begin
  result := true;
  if Assigned(FUniLabSql) then
  begin
    mFehlerListe := TStringlist.create;
    try
      if not TdUniLabSql.CheckAuftrag(aProbenData, aLfdNr, mFehlerListe) then
      begin
        result := false;
        FOhneFrageLoeschen := true;
        ErgebnisGrid.Row := aLfdNr;
        AnalyseWeg1.Click;
        LadisMessage(mFehlerListe.Text, mtInformation);
      end;
    finally
      FOhneFrageLoeschen := false;
      mFehlerListe.Free;
    end;
  end;
end;

function TProbeEin.CheckA_Version(aPruefsatz: PruefType; aAnSatz: AnalyseType; const aSprache: string): Boolean;
var
  mA_VersionFehlerMsg: string;
  mA_VersionTextDE: TStringList;
  mA_VersionTextEN: TStringList;
begin
  mA_VersionTextEN := TStringList.Create();
  mA_VersionTextDE := TStringList.Create();
  try
    mA_VersionFehlerMsg := '';
    result := fProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(self.getPI_Nr,
                                                                        aPruefSatz.ULfd,
                                                                        aPruefSatz.PbKorrNr,
                                                                        mA_VersionTextDE,
                                                                        mA_VersionTextEN);
    if not result
    then mA_VersionFehlerMsg := Format('Für "%s" in Zeile %d ist kein A-Versions-Text hinterlegt!',[Strip(aAnSatz.Oberbegriff),aPruefSatz.ULfd])
    else begin
      if result
      then begin
        if (aSprache = GetEnumName(TypeInfo(TSprache), ord(TSprache.Englisch)))
        then begin
          if (Trim(mA_VersionTextEN.Text) = '')
          then begin
            result := false;
            mA_VersionFehlerMsg := Format('Für "%s" in Zeile %d ist kein englischer A-Versions-Text hinterlegt!',[Strip(aAnSatz.Oberbegriff),aPruefSatz.ULfd]);
          end;
        end
        else if (aSprache = GetEnumName(TypeInfo(TSprache), ord(TSprache.Deutsch)))
        then begin
          if (Trim(mA_VersionTextDE.Text) = '')
          then begin
            result := false;
            mA_VersionFehlerMsg := Format('Für "%s" in Zeile %d ist kein deutscher A-Versions-Text hinterlegt!',[Strip(aAnSatz.Oberbegriff),aPruefSatz.ULfd]);
          end;
        end
      end;//if

      if not result
      then begin
        LadisMessage(['PB-Erstellen wird abgebrochen!',mA_VersionFehlerMsg]);
        result := false;
      end;//if
    end;//if
  finally
    mA_VersionTextDE.Free;
    mA_VersionTextEN.Free;
  end;
end;

procedure TProbeEin.CheckBruker(aEvalData: TEvalData; aPruefsatz: PruefType; aDrucker: TDru; aKunde: KundenType; aAnSatz: AnalyseType; aMitInfo: boolean = false);
var
  mPbVersand: TPbVersand;
  mVersion: TVersion;
  mBrukerPBA: TBrukerPBA;
begin
  TPbVersandManager.StaticCheckBruker(DataDB.MainCon,
                                      aPruefsatz,
                                      aAnSatz,
                                      aMitInfo,
                                      TPbVersandManager.StaticBrukerFehlerEmail,
                                      // TBrukerOkFn
                                      procedure
                                      var
                                        mPB: Int64;
                                        mPi: Int64;
                                        mBrukerDateiname: string;
                                        mEmailPara: TStringlist;
                                        mMailBody: TStringlist;
                                        mInfo: TStringlist;
                                        mEmail: TEmail;
                                        i: integer;
                                      begin
                                        TryStrToInt64(GetPiKey(aPruefsatz.PiDat, aPruefsatz.PiLfd), mPi);
                                        TryStrToInt64(GetPiKey(aPruefsatz.PBDat, aPruefsatz.PBLfd), mPB);

                                        // DONE -cBruker-Berichte mit in den OUT-Ordner: TPbVersandManager.StaticCheckBruker
                                        // MS 02.02.2026
                                        // Die Bruker-Datei auf Wunsch von Klaus Beckmann in den OUT-Ordner kopieren
                                        if TPbVersandManager.StaticFindBrukerPDF(DataDB.MainCon,
                                                                                 mPi,
                                                                                 mBrukerDateiname)
                                        then begin
                                          // Die Bruker-Datei wird von dem Original-Bruker-Ordner in den OUT-Ordner kopiert
                                          // und der vollstaendige Dateipfad zurückgegeben
                                          mBrukerPBA:= TBrukerPBA.create(mBrukerDateiname,
                                                                         aAnSatz.Nummer,
                                                                         mPB,
                                                                         mPi,
                                                                         TProbenAnalyse.StaticGetVersion(GetPiKey(aPruefsatz.PBDat,aPruefsatz.PBLfd)),
                                                                         aPruefsatz.ULfd,
                                                                         aKunde.Nummer,
                                                                         aPruefsatz.PaNr);
                                          //aDrucker.BrukerListPDF.Add(mBrukerPBA);
                                          TBrukerPDF.StaticDoIdentData(ztPDF,
                                                                       mBrukerPBA,
                                                                       TSprache.Englisch);
                                          Main.PbVersandManager.KopiereInOutOrdner(mBrukerDateiname);

//                                          mVersion := TVersion.create;
//                                          try
//                                            mVersion.PbVersionInt := aPruefsatz.PbKorrNr;
//                                            // mPbVersand wird weiter unten an Liste gehängt, die den Speicher freigibt.
//                                            mPbVersand := TPbVersand.create(mBrukerDateiname,
//                                                                            IntToStr(mPB) + mVersion.PbVersion,
//                                                                            mPi,
//                                                                            IntToStr(aAnSatz.Nummer),
//                                                                            Strip(aAnSatz.Oberbegriff),
//                                                                            0, // DatasetRowID
//                                                                            aKunde.Nummer,
//                                                                            Strip(aKunde.Firma),
//                                                                            false, // EigeneMail
//                                                                            TPbVersandStatus.pbvsNeu,
//                                                                            true, // aOk,
//                                                                            aPruefsatz.ULfd,
//                                                                            '', // mBemerkungPI.Text,
//                                                                            '', // BemerkungFileOpen(mLadisProbe, false)
//                                                                            0, // DbID
//                                                                            FormatDateTime(cStrTimestamp,TFile.GetLastWriteTime(mBrukerDateiname)),
//                                                                            TFormularTyp.ftBruker,
//                                                                            TProbe.StaticGenehmigt(Data, aPruefsatz.ULfd),
//                                                                            aPruefsatz.PaNr,
//                                                                            '', // Portal-Notizen
//                                                                            TConvertDatum.StaticIntDateToDateTime(Data.PruefAuftrag[aPruefsatz.ULfd].TerminDat)
//                                                                            );
//                                          finally
//                                            mVersion.Free;
//                                          end;

                                          //aEvalData.PbVersandListe.Add(mPbVersand);
                                        end; // if
                                      end // <- TBrukerOkFn
                                      ); // <- TPbVersandManager.StaticCheckBruker
end;

procedure TProbeEin.CheckEmailPB_Aenderung(aNeuErstelltePB: TPBneuErstelltList; const aPB: string);
var
  i: integer;
  mNeuPB: TPBneuErstellt;
  mRecipients: TStringlist;
begin
  mRecipients:= TStringlist.Create;
  try
    for I := 0 to aNeuErstelltePB.Count - 1
    do begin
      mNeuPB := aNeuErstelltePB[i];
      if (mNeuPB.EmailBody.Count > 0)
      then begin
        // Die folgenden Texte vor den bereits bestehenden Text in aEmailBody einfügen
        mNeuPB.EmailBody.Insert(0,'<h2>Prüfbericht ist geändert worden!</h2>');
        mNeuPB.EmailBody.Insert(1,'Hallo,');
        mNeuPB.EmailBody.insert(2,'<br>');
        mNeuPB.EmailBody.Insert(3,Format('Ich habe am %s einen neuen Prüfbericht mit der Nummer <strong>%s</strong> für folgende Analysen erstellt',
                                   [FormatDateTime('dd.mm.yyyy hh:nn',now),aPB]));
        // Die folgenden Texte an den bereits bestehenden Text in aEmailBody anhängen
        mNeuPB.EmailBody.Add('<br>');
        mNeuPB.EmailBody.Add('Alle Dateien bezüglich der oben aufgeführten Analysen sind aus deinem OUT-Ordner und aus der DB entfernt worden.<br>');
        mNeuPB.EmailBody.Add('<br>');
        mNeuPB.EmailBody.Add('Die Daten im Versand-Tool bitte per Klick auf <strong>"Ordner durchsuchen"</strong> auffrischen.<br>');
        mNeuPB.EmailBody.Add('<br>');
        mNeuPB.EmailBody.Add('Viele Grüße');
        mNeuPB.EmailBody.Add('<br>');
        mNeuPB.EmailBody.Add(Strip(Zugriff.Kuerzel));
        mRecipients.Add(mNeuPB.EmailAdresse);
        TEmail.StaticSendeEmailMapi(mNeuPB.EmailBody,
                                    'PB wurde neu erstellt',
                                    mRecipients);
      end;//if
    end;//for
  finally
    mRecipients.Free;
  end;
end;

procedure TProbeEin.CheckFormulare(aPruefsatz: PruefType; aKundeNr: integer; aNeuErstelltePB: TPBneuErstelltList);
var
  mPI64: Int64;
  mCheckFileDelete: TPbVersandDB.TCheckFileDelete;
  // Checkliste für das Löschen der Dateien von der Festplatte
  mCheckFileDeleteListe: TPbVersandDB.TCheckFileDeleteListe;
  mPbVersandManager: TPbVersandManager;
begin
  mPbVersandManager := TPbVersandManager.create(DataDB.MainCon,
                                                Main.PbVersandManager.OutOrdner);

  mCheckFileDeleteListe := TPbVersandDB.TCheckFileDeleteListe.create;
  try
    // Bruker-Dateien werden nicht von der Festplatte gelöscht, da sie an keinen Kunden gebunden sind.
    // Die Kundennummer bleibt daher 0
//    mCheckFileDelete := TPbVersandDB.TCheckFileDelete.create;
//    mCheckFileDelete.FormularTyp := TFormularTyp.ftBruker;
//    mCheckFileDeleteListe.Add(mCheckFileDelete);

    // XML-Dateien werden evtl. nicht gelöscht, weil sie an Kunden gebunden sind.
    mCheckFileDelete := TPbVersandDB.TCheckFileDelete.create;
    // Die Kundennummer wird auf die Kundennummer aus den Parametern gesetzt.
    mCheckFileDelete.KundePruefNr := aKundeNr;
    mCheckFileDelete.FormularTyp := TFormularTyp.ftPruefberichtXML;
    mCheckFileDeleteListe.Add(mCheckFileDelete);

    // CSV-Dateien werden evtl. nicht gelöscht, weil sie an Kunden gebunden sind.
    mCheckFileDelete := TPbVersandDB.TCheckFileDelete.create;
    // Die Kundennummer wird auf die Kundennummer aus den Parametern gesetzt.
    mCheckFileDelete.KundePruefNr := aKundeNr;
    mCheckFileDelete.FormularTyp := TFormularTyp.ftPruefberichtCSV;
    mCheckFileDeleteListe.Add(mCheckFileDelete);

    // Excel-Dateien werden evtl. nicht gelöscht, weil sie an Kunden gebunden sind.
    mCheckFileDelete := TPbVersandDB.TCheckFileDelete.create;
    // Die Kundennummer wird auf die Kundennummer aus den Parametern gesetzt.
    mCheckFileDelete.KundePruefNr := aKundeNr;
    mCheckFileDelete.FormularTyp := TFormularTyp.ftPruefberichtExcel;
    mCheckFileDeleteListe.Add(mCheckFileDelete);

    TryStrToInt64(TPruefsatz.StaticGetPI(aPruefsatz), mPI64);
    mPbVersandManager.DeletePI_Ulfd_Dateien(mPI64,
                                            aPruefsatz.ULfd,
                                            aPruefsatz.Analyseart,
                                            mCheckFileDeleteListe,
                                            aNeuErstelltePB);
  finally
    mPbVersandManager.Free;
    mCheckFileDeleteListe.Free;
  end;
end;

procedure TProbeEin.CheckHoneytraceKunde(aKundeNr: integer; aForce: Boolean);
begin
  SendMessage(Handle,
              cCheckHoneytrace,
              Integer(THoneytraceMessage.Create(THoneytraceModus(cmbHoneytraceModus.ItemIndex),
                                                aForce,
                                                aKundeNr)),
              0);
end;

procedure TProbeEin.Checkinput(Sender: TObject; Control: integer);
var
  i, k, AktIn: integer;
  st, St1: astring;
  AnSatz: AnalyseType;
  MitSatz: ZugriffType;
begin
  AktIn := GetInArr(Sender, InArr);
  case Control of
    2:
      if AktIn < MaxIn then
        AktIn := AktIn + 1
      else
        AktIn := 1;
    13:
      begin
        if Sender = ErgebnisGrid then
        begin
          i := ErgebnisGrid.Row;
          if Data.PruefAuftrag[i].Art > 0 then
            ErgebnisEingabeButtonClick(nil)
          else
            AnalyseHinzuClick(Sender);
          ActiveControl := ErgebnisGrid;
          exit;
        end;
        if Sender = NuGrid then
        begin
          NuGridDblClick(Sender);
          exit;
        end;
        if Sender = WdGrid then
        begin
          st := WdGrid.Cells[WdGrid.Col, WdGrid.Row];
          case WdGrid.Col of
            2:
              begin
                GetAnalyseart(ValNr(st), AnSatz);
                st := Stri(AnSatz.Nummer) + ' ' + Strip(AnSatz.Oberbegriff);
              end;
            3:
              begin
                st := FormDatum(st);
                if DatumTest(st) = 0 then
                  st := '';
                if DatumVali(st) = 0 then
                  st := '';
              end;
            4:
              begin
                k := ValNr(st);
                if k = 0 then
                  k := Zugriff.Nummer;
                if k = -1 then
                  k := 1; // das bin ich
                GetZugriff(k, MitSatz);
                if MitSatz.Nummer > 0 then
                  st := Stri(MitSatz.Nummer) + ' ' + Strip(MitSatz.Kuerzel)
                else
                  st := '';
              end;
            // MD 27.02.2012 Beginn
            5:
              begin
                St1 := Datumstri(ParseDatum(st));
                if St1 <> st then
                  WdGrid.Cells[3, WdGrid.Row] := Datum;
                st := St1;
              end;
            // MD 27.02.2012 Ende
            6:
              begin
                i := ZeitVali(st);
                if i > 0 then
                  st := ZeitStri(i)
                else
                  st := '';
              end;
          end;
          WdGrid.Cells[WdGrid.Col, WdGrid.Row] := st;
          if WdGrid.Col < 6 then
            WdGrid.Col := WdGrid.Col + 1
          else
          begin
            WdGrid.Col := 1;
            if WdGrid.Row < 21 then
              WdGrid.Row := WdGrid.Row + 1;
          end;
          exit;
        end;
        if Sender = InfoMemo then
          exit;
        if Sender = PaBemerkung then
          exit;
        if AktIn < MaxIn then
          AktIn := AktIn + 1
        else
          AktIn := 1;
        if Sender = OkButton then
        begin
          Fertig(Sender);
          exit;
        end;
        if Sender = SaveButton then
        begin
          Fertig(Sender);
          exit;
        end;
        if Sender = ErrButton then
        begin
          Abbruch(Sender);
          exit;
        end;
      end;
    8:
      if AktIn > 1 then
        AktIn := AktIn - 1;
    3:
      begin
        i := InArr[AktIn].PageIndex;
        repeat
          AktIn := AktIn + 1;
        until (i <> InArr[AktIn].PageIndex) or (AktIn > MaxIn);
        if AktIn > MaxIn then
          AktIn := 1;
      end;
    9:
      begin
        i := InArr[AktIn].PageIndex;
        repeat
          AktIn := AktIn - 1;
        until (i <> InArr[AktIn].PageIndex) or (AktIn <= 1);
        if AktIn = 1 then
          AktIn := MaxIn - 1;
      end;
    1:
      if OkButton.Enabled then
        AktIn := MaxIn - 2
      else
        AktIn := MaxIn - 1;
    7:
      AktIn := 1;
    210:
      begin
        Fertig(Sender);
        exit;
      end;
    27, 220:
      begin
        Abbruch(Sender);
        exit;
      end;
    216:
      CheckJobChange(NetJobNr);
    208:
      begin
        if Sender = ErgebnisGrid then
          AnalyseHinzuClick(Sender);
        if (Sender = WdGrid) and (WdGrid.Col = 2) then
          AnalyseperMatchcodesuchenF81Click(Sender);
      end;
  end;
  if AktIn = 0 then
    exit;
  if InArr[AktIn].PageIndex >= 0 then
    PageControl1.ActivePageIndex := InArr[AktIn].PageIndex;
  try
    while (InArr[AktIn].Sender as TWinControl).Enabled = false do
      AktIn := AktIn + 1;
    ActiveControl := InArr[AktIn].Sender;
  except
  end;
end;

function TProbeEin.CheckKundeToCsvList(aKundeNr: integer): TExportParameterList;
var
  s: string;
  mIndex: integer;
begin
  s := IntToStr(aKundeNr);
  mIndex := fKundenToCsvPB.IndexOf(s);

  if (mIndex = -1)
  then mIndex := fKundenToCsvPB.AddObject(s, TExportParameterList.create);

  result := TExportParameterList(fKundenToCsvPB.Objects[mIndex]);
end;

function TProbeEin.CheckKundeToPollenCsvList(aKundeNr: integer): TExportParameterList;
var
  s: string;
  mIndex: integer;
begin
  s := IntToStr(aKundeNr);
  mIndex := fKundenToPolleCsv.IndexOf(s);

  if (mIndex = -1) then
    mIndex := fKundenToPolleCsv.AddObject(s, TExportParameterList.create);

  result := TExportParameterList(fKundenToPolleCsv.Objects[mIndex]);
end;

procedure TProbeEin.CheckOneHoneytraceRow(aHoneytraceModus: THoneytraceModus);
begin
  ProbenAnalysenListe.SetzeHoneytrace(fPI64,
                                      fAktuelleGridZeile,
                                      aHoneytraceModus,
                                      true //Force
                                      );
  ErgebnisGrid.Refresh;
end;

procedure TProbeEin.CheckProbe(var Msg: TMessage);
var
  s: string;
  i : integer;
begin
  fInfoForm.Memo1.Lines.Clear;
  fInfoForm.Caption := 'Checks für PI' + getPI_Nr;
  s := PChar(Msg.wParam);
  i := StrStrCount(s, '<br>');
  i := i  * 25;
  fInfoForm.Height := Min(Max(i,28),Screen.Height div 2);

  if(Trim(s) <> '')
  then fInfoForm.HtmlViewer1.Text := s;

  tmProbenCheck.Enabled := true;
//  fInfoForm.Visible := Trim(s) <> '';
end;

function TProbeEin.CheckProbenbezeichnung(aZeile: TEdit; aHg: TColor): Boolean;
var
  mLaenge: integer;
  mText, mRest: string;
begin
  mLaenge := Length(aZeile.Text);
  mText := aZeile.Text;
  mRest := '';
  if chbSprachePB.Checked[integer(TSprache.Englisch)]
  then CheckTextFit(mText, mRest, cVerfuegbareChargenPlatzEn)
  else if chbSprachePB.Checked[integer(TSprache.Deutsch)]
  then CheckTextFit(mText, mRest, cVerfuegbareChargenPlatzDE);

  if (Trim(mRest) = '')
  then begin
    aZeile.Color := clWindow;
    result := true;
  end
  else begin
    aZeile.Color := aHg;
    result := false;
  end;
end;

procedure TProbeEin.CheckPruefauftragDruckKz;
begin
//  if (Data.DruckKz and cPruefauftragDruckKz) = cPruefauftragDruckKz
  if(srcProbeEx.DataSet.FieldByName('PruefauftragGedrucktAm').IsNull)
  then pnlPA.Color := clRed
  else pnlPA.Color := clGreen;
end;

function TProbeEin.CheckPruefsatzAI(aPruefsatz: PruefType; aAnalyse: AnalyseType): Boolean;
var
  i: integer;
begin
  result := false;

  for i := 1 to aAnalyse.AnzahlWerte do
  begin
    if aPruefSatz.Messwert[i].Eingetragen <> 2
    then begin
      if aPruefSatz.BestGrenzen[i].Eingetragen <> 27
      then begin
        if (aPruefSatz.Messwert[i].Wert > 0)
        and (aPruefSatz.Messwert[i].Wert < aAnalyse.Teil[i].MaxWertNbV)
        then result := true;
      end
      else begin
        if (aPruefSatz.Messwert[i].Wert > 0)
        and (aPruefSatz.Messwert[i].Wert < aPruefSatz.BestGrenzen[i].MaxWertNb)
        then result := true;
      end;

      if result
      then break;
    end;//if
  end;//for
end;

function TProbeEin.CheckWirkstoff(aEvalData: TEvalData; aPruefsatz: PruefType; aWirkstoffListPDF: TDatenProbenAnalysePDF_List; aKunde: KundenType; aAnSatz: AnalyseType; aWirkstoffeEinbindeninPB: boolean): Boolean;
var
  mDummyID: integer;
  mFkWirkStoffID: integer;
  mDateiname: string;
  mPB: Int64;
  mPi: Int64;
  mVersion: TVersion;
  mPbVersand: TPbVersand;
  mWirkstoffPBA: TWirkstoffPBA;
  mSprache: TSprache;
begin
  result := false;
  // Pruefe, ob für den Pruefsatz Wirkstoff eingetragen ist.
  TryStrToInt64(GetPiKey(aPruefsatz.PiDat, aPruefsatz.PiLfd), mPi);
  if TWirkstoffProbenAnalyse.StaticFindByPIandUlfd(mPi, aPruefsatz.ULfd,
    mDummyID, mFkWirkStoffID, mDateiname, DataDB.MainCon) then
  begin
    TryStrToInt64(self.getPI_Nr, mPi);
    TryStrToInt64(GetPiKey(aPruefsatz.PBDat, aPruefsatz.PBLfd), mPB);
    mWirkstoffPBA := TWirkstoffPBA.create(mFkWirkStoffID,
                                          aWirkstoffeEinbindeninPB,
                                          mDateiname,
                                          aAnSatz.Nummer,
                                          mPB,
                                          mPi,
                                          TProbenAnalyse.StaticGetVersion(GetPiKey(aPruefsatz.PBDat,
                                                                          aPruefsatz.PBLfd)),
                                          aPruefsatz.ULfd, aKunde.Nummer, aPruefsatz.PaNr);

    aWirkstoffListPDF.Add(mWirkstoffPBA);
    result := true;

    // mVersion:= TVersion.Create;
    // try
    // mVersion.PbVersionInt := aPruefsatz.PbKorrNr;
    //
    // if istSpracheGesetzt(aKunde.PBSprache, TSprache.Deutsch)
    // then mSprache := TSprache.Deutsch
    // else mSprache := TSprache.Englisch;
    //
    // mPbVersand := TPbVersand.Create( mWirkstoffPBA.onPrinterTitelFn(mSprache),
    // IntToStr(mPB) + mVersion.PbVersion,
    // mPI,
    // IntToStr(aAnsatz.Nummer),
    // Strip(aAnsatz.Oberbegriff),
    // 0, // DatasetRowID
    // aKunde.Nummer,
    // Strip(aKunde.Firma),
    // false, // EigeneMail
    // TPbVersandStatus.pbvsNeu,
    // true, // aOk,
    // aPruefSatz.ULfd,
    // '', // mBemerkungPI.Text,
    // '', // BemerkungFileOpen(mLadisProbe, false)
    // 0, // DbID
    // FormatDateTime(cStrTimestamp,TFile.GetLastWriteTime(mDateiname)),
    // TFormularTyp.ftWirkstoff,
    // TProbe.StaticGenehmigt(Data,aPruefsatz.ULfd));
    // finally
    // mVersion.Free;
    // end;
    /// /
    // aEvalData.PbVersandListe.Add(mPbVersand);
  end; // if
end;

procedure TProbeEin.chlbHinweisPAExit(Sender: TObject);
// var
// i, mIndex, mPA: integer;
// mSuchListe: TProbenAnalysenListe;
// mProbenAnalysePtr: TProbenAnalyse;
begin
  // if(chlbHinweisPA.Items.Count < 0)
  // or (chlbHinweisPA.ItemIndex < 0)
  // then exit;
  /// /
  // mPA := StrToInt(chlbHinweisPA.Items[chlbHinweisPA.ItemIndex]);
  // mSuchListe:= TProbenAnalysenListe.Create;
  // try
  // if ProbenAnalysenListe.FindPA(mPA,mSuchListe)
  // then begin
  // for I := 0 to mSuchListe.Count - 1
  // do begin
  // mIndex := ProbenAnalysenListe.IndexOf(mSuchListe[i]);
  // if (mIndex < 0)
  // then Continue;
  //
  // mProbenAnalysePtr := TProbenAnalyse(ProbenAnalysenListe[mIndex]);
  // mProbenAnalysePtr.PA_BemerkungAction := chlbHinweisPA.Checked[chlbHinweisPA.ItemIndex];
  // end;//for
  // end;//if
  // finally
  // mSuchListe.Free;
  // end;
end;

procedure TProbeEin.cmbBarCodeExit(Sender: TObject);
begin
  SetBarcode(TfrxBarcodeType(cmbBarCode.ItemIndex));
  fBarCodeID := TKonfigData.StaticSaveBarcode(cmbBarCode.Text,
                                              SysInfo.Computername,
                                              TBarcodeDruckTyp.Etikett,
                                              fBarCodeID);
end;

procedure TProbeEin.cmbHoneytraceModusCloseUp(Sender: TObject);
begin
  CheckAllHoneytrace(THoneytraceModus(cmbHoneytraceModus.ItemIndex),
                     true //force
                     );

  btnAllHoneytrace.Visible := (THoneytraceModus(cmbHoneytraceModus.ItemIndex) in [htmCreateProduction, htmCreateTest]);
  btnKeinerHoneytrace.Visible := (THoneytraceModus(cmbHoneytraceModus.ItemIndex) in [htmCreateProduction, htmCreateTest]);
end;

procedure TProbeEin.dieseKuAuftrNrkopieren1Click(Sender: TObject);
var
  i, j, sn: integer;
  st: string;
  PrSatz: PruefType;
begin
  if Calls.CheckZugriffT(62) = false then
    exit;
  j := ErgebnisGrid.Selection.Top;
  st := Strip(ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, j]); // MD 30.08.2012
  if Length(st) = 0 then
    exit;
  for i := 1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art > 0 then
      if Data.PruefAuftrag[i].FuerKunde = Data.PruefAuftrag[j].FuerKunde then
      begin
        sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
        fSeek(fPruef, sn);
        fRead(fPruef, PrSatz);
        { if Length(Strip(PrSatz.KundenAuftrag))=0                             //MD 15.11.2012
          then                                                                //MD 15.11.2012
          begin                                                             //MD 15.11.2012
        } SetStr(st,
                 PrSatz.KundenAuftrag,
                 Sizeof(PrSatz.KundenAuftrag));
        fSeek(fPruef, sn);
        fWrite(fPruef, PrSatz);
        ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, i] := st; // MD 30.08.2012
        // end;                                                            //MD 15.11.2012
      end;
end;

procedure TProbeEin.DoBemerkungPA(const aPI: string; aULfd, aPA, aAltePA, aAnalyseNr: integer; aKuSatz: KundenType; aAlteKundeNr: Integer);
var
  mPIPA_Bemerkung: string;
  mPI64: Int64;
  mProbeData: TProbeData;
begin
  mPIPA_Bemerkung := '';
  TryStrToInt64(aPI, mPI64);

  if mtPA.Locate('PI;PA', VarArrayOf([mPI64, aPA]), [])
  then mPIPA_Bemerkung := mtPA.FieldByName('Text').AsString
  else begin
    if (not fProbeManager.ProbeData.qrPA_MD.Active)
    or (not fProbeManager.ProbeData.qrPA_MD.Locate('PINr', mPI64, []))
    then fProbeManager.ProbeData.LadePA_MD_PI_IsActive(IntToStr(mPI64), 1 (* Nur aktive *) );

    if fProbeManager.ProbeData.qrPA_MD.Locate('PaNr', aPA, [])
    then mPIPA_Bemerkung := fProbeManager.ProbeData.qrPA_MD.FieldByName('PIPABemerkung').AsString;
  end;

  if(aPI <> getPI_Nr)
  then begin
    mProbeData:= TProbeData.Create(nil);
    try
      if mProbeData.LadeProbenAnalysePI_Ulfd(mPI64,
                                             aUlfd,
                                             [], // Keine PDF- oder Json-Daten
                                             [THoneytraceActive.htaAktiv])
      and (mProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger <= 0)
      then begin
        mProbeData.qrProbenAnalyse.Edit;
        mProbeData.qrProbenAnalyse['PA'] := aPA;
        mProbeData.qrProbenAnalyse.Post;
      end//if
    finally
      mProbeData.Free;
    end;
  end;//if

  fPA_ProbenAnalyseListe.AddPA_ProbenAnalyse(aPI,
                                             aULfd,
                                             aKuSatz,
                                             aPA,
                                             aAnalyseNr,
                                             mPIPA_Bemerkung);
  fPA_ProbenAnalyseListe.SetzeAltPA(mPI64,
                                    aUlfd,
                                    aAltePA);

  fPA_ProbenAnalyseListe.SetzeAltKundeNr(mPI64,
                                         aUlfd,
                                         aAlteKundeNr);

  ProbenAnalysenListe.SetzePIPA_Bemerkung(mPI64,
                                          aULfd,
                                          mPIPA_Bemerkung);

  ProbenAnalysenListe.SetzePA(mPI64,
                              aULfd,
                              aPA
                              );
  ProbenAnalysenListe.SetzeAltPA(mPI64,
                                 aULfd,
                                 aPA
                                 );
  ProbenAnalysenListe.SetzeKundeNr(mPI64,
                                   aULfd,
                                   aKuSatz.Nummer
                                   );
  ProbenAnalysenListe.SetzeAltKundeNr(mPI64,
                                      aULfd,
                                      aAlteKundeNr
                                      );
end;

procedure TProbeEin.DoCsvDatei(aKundeEx: TKundeEx = nil);
var
  mKundeEx: TKundeEx;
  mFreeMem: boolean;
  mKundeNr, i: integer;
begin
  if (fKundenToCsvPB.Count <= 0)
  then exit;

  mFreeMem := false;

  if not Assigned(aKundeEx) then
  begin
    mKundeEx := TKundeEx.create(Main.CurrentConString);
    mFreeMem := true;
  end
  else mKundeEx := aKundeEx;

  try
    for i := 0 to fKundenToCsvPB.Count - 1
    do begin
      TryStrToInt(fKundenToCsvPB[i], mKundeNr);
      if (mKundeNr = 0)
      then raise ELadisException.create('TProbeEin.DoCsvDatei' + #13#10 +'Kunde-Nr ist 0!');

      if not mKundeEx.LadeKundeNr(mKundeNr) then
        raise ELadisException.CreateFmt('TProbeEin.DoCsvDatei' + #13#10 +
                                        'Kunde mit Nr: "%d" nicht gefunden!', [mKundeNr]);

      if (TExportKategorie(mKundeEx.CsvExport) = TExportKategorie.Kein)
      then continue;

      TExportPbCSV.StaticDoExport(TExportParameterList(fKundenToCsvPB.Objects[i]),
                                  TExportKategorie(mKundeEx.CsvExport),
                                  Handle);
    end; // for
    fKundenToCsvPB.Clear;
  finally
    if mFreeMem then
      mKundeEx.Free;
  end;
end;

procedure TProbeEin.DoMemTablePA;
var
  mSuchliste: TProbenAnalysePA_Liste;
  i: integer;
begin
  mSuchliste := TProbenAnalysePA_Liste.create;
  try
    mtPA.DisableControls;
    mtPA.EmptyDataSet;
    mtPA.BeforeInsert := nil;
    fProbeManager.ProbeData.LadeProbenAnalysePI(fPI64,
                                                [], // Keine PDF- oder Json-Daten laden
                                                [THoneytraceActive.htaAktiv]
                                                );

    for i := 1 to Length(Data.PruefAuftrag)
    do begin
      if (Data.PruefAuftrag[i].Art <= 0) or (Data.PruefAuftrag[i].PaNr <= 0)
      then continue;

      if not mtPA.Locate('PA', Data.PruefAuftrag[i].PaNr, []) then
      begin
        mtPA.Insert;
        mtPA['PA'] := Data.PruefAuftrag[i].PaNr;
      end
      else mtPA.Edit;

      if fProbeManager.ProbeData.qrProbenAnalyse.Locate('PA',Data.PruefAuftrag[i].PaNr, [])
      then mtPA['Text'] := fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString;

      mtPA['PA_Label'] := MakePA_Label(mtPA.FieldByName('PA').AsInteger);
      mtPA.Post;
      mSuchliste.Clear;
    end; // for

    if (fMerkPA > 0)
    then begin
      mtPA.Locate('PA', fMerkPA, []);
      fMerkPA := -1;
    end;

    mtPA.BeforeInsert := mtPABeforeInsert;
    mtPA.EnableControls;
  finally
    mSuchliste.Free;
  end;
end;

procedure TProbeEin.DoPollenCsvDatei(aKundeEx: TKundeEx = nil);
var
  mKundeEx: TKundeEx;
  mFreeMem: boolean;
  mKundeNr, i: integer;
begin
  if (fKundenToPolleCsv.Count <= 0)
  then exit;

  mFreeMem := false;

  if not Assigned(aKundeEx)
  then begin
    mKundeEx := TKundeEx.create(Main.CurrentConString);
    mFreeMem := true;
  end
  else mKundeEx := aKundeEx;

  try
    for i := 0 to fKundenToPolleCsv.Count - 1
    do begin
      TryStrToInt(fKundenToPolleCsv[i], mKundeNr);
      if (mKundeNr = 0)
      then raise ELadisException.create('TProbeEin.DoPollenCsvDatei' + #13#10 + 'Kunde-Nr ist 0!');

      if not mKundeEx.LadeKundeNr(mKundeNr)
      then raise ELadisException.CreateFmt('TProbeEin.DoPollenCsvDatei' + #13#10 + 'Kunde mit Nr: "%d" nicht gefunden!', [mKundeNr]);

      if (mKundeEx.PolleCSV = false)
      then continue;

      TPolleCSV.StaticDoExport(TExportParameterList(fKundenToPolleCsv.Objects[i]));
    end; // for
    fKundenToCsvPB.Clear;
  finally
    if mFreeMem then
      mKundeEx.Free;
  end;
end;

procedure TProbeEin.DoPruefauftragGedrucktAm(aPI_Liste: TStrings);
var
  I: Integer;
  mProbeData: TProbeData;
begin
  TProbeDelThread.StaticExecuteLock.Acquire;
  try
    if (srcProbeEx.DataSet.State in [dsInsert,dsEdit])
    then srcProbeEx.DataSet.Post;

    mProbeData:= TProbeData.Create(nil);
    try
      mProbeData.qrProbeEx.OnNewRecord := onNewRecordProbeEx;

      for I := 0 to aPI_Liste.Count - 1
      do begin
        mProbeData.LadeProbeExPI(aPI_Liste[i]);
        if mProbeData.qrProbeEx.IsEmpty
        then begin
          mProbeData.qrProbeEx.Insert;
          mProbeData.qrProbeEx['PI'] := aPI_Liste[i];
        end
        else mProbeData.qrProbeEx.Edit;

        mProbeData.qrProbeEx['PruefauftragGedrucktAm'] := now;
        mProbeData.qrProbeEx['PruefauftragGedrucktVon'] := Calls.ZugriffKomplettName;
        mProbeData.qrProbeEx.Post;
      end;//for
    finally
      mProbeData.Free;
    end;

    fProbeManager.ProbeData.LadeProbeExPI(getPI_Nr, ltBatchOptimistic);
    srcProbeEx.DataSetEdit;
  finally
    TProbeDelThread.StaticExecuteLock.Release;
  end;
end;

procedure TProbeEin.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text := Application.Hint;
end;

procedure TProbeEin.DruckeAI(aKusatz: KundenType; aAnSatz: AnalyseType;aDrucker: TDru; aPSatz: PruefType; aEinBerichtWennMehrsprachig: boolean);
var
  aDummySeitenZaehler: integer;
  mPI64: Int64;
begin
  aDummySeitenZaehler := 0;
  // MS 04.06.2021 Feld zum Weglassen der AI im Kunden-Stamm eingebaut
  if (not fKundeEx.ZusatzInfoWeglassen(aKusatz.Nummer))
  then begin
    // MS 17.03.2021 --- AI
    TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
    if ( // Prüfen, ob die Analyse das Flag „AdditionalInfo“ gesetzt ist.
         (aAnSatz.AdditionalInfo = 1)
         // Das Flag „AdditionalInfo“ ist in den Stammdaten der Analyse gesetzt.
         // Prüfen, ob der Kunde AI für die Analyse explizit ausschließt.
         and not fKundeEx.KundeAnalyseKeinAI(aKuSatz.Nummer,aAnsatz.Nummer)
         // Der Kunde schließt die Analyse nicht aus für AI.
         // Prüfen, ob eine AI in Frage kommt.
         and(CheckPruefsatzAI(aPSatz, aAnsatz))
        )
    or TZusatzInfo.StaticFindZusatzInfo(DataDB.MainCon, mPI64, aPSatz.ULfd)
    or TC13data.StaticFindZusatzInfo(mPI64, aAnSatz.Nummer)
    then begin
      aDrucker.Titel := cxPI + GetPiKey(aPSatz.PiDat, aPSatz.PiLfd) + gx('2826:-AI') + GetPiKey(aPSatz.PBDat, aPSatz.PBLfd);
      // aDrucker.Sprachen := aSprachenListePB;
      DruckePruefBericht( true, // MitLogo
                          true, // AI
                          aKusatz.Nummer, // KuNr
                          Data, // ProbenType
                          aPSatz,
                          aAnSatz,
                          aDrucker,
                          aEinBerichtWennMehrsprachig,
                          // aEinBerichtWennMehrsprachig
                          nil, // aSprachen
                          aDummySeitenZaehler // aAktuelleSeite
                        );
    end; // if
  end; // if
end;

procedure TProbeEin.DruckeEtikett(aNetzWerk: boolean);
var
  s: string;
begin
  GetKunde(GetKuNrFuerAuftrag(1, Data), KuSatz);
  s := GetPiKey(Data.PiDat, Data.PiLfd);
  dsEtikett.EmptyDataSet;
  dsEtikett.Insert;
  dsEtikett['Barcode'] := '1' + s + '0';
  dsEtikett['BelegNrKurz'] := Copy(s, 3, Length(s));
  dsEtikett['Typ'] := 'PI';
  dsEtikett['Jahr'] := Vali(Copy(s, 1, 2));
  dsEtikett['Monat'] := Vali(Copy(s, 3, 2));
  s := ConvertWinToDos(Strip(KuSatz.KKuerzel));
  s := Lefts(s, 16);
  dsEtikett['Kunde'] := s;
  dsEtikett.Post;
  frxReport1.PrintOptions.Copies := Vali(TxtNrLabelDruck.Text);

  if aNetzWerk
  then frxReport1.PrintOptions.Printer := Trim(WFix.DruckerAnschluss[6])
  else frxReport1.PrintOptions.Printer := Trim(WFix.DruckerAnschluss[5]);

  frxReport1.PrepareReport;
  frxReport1.Print;
  Data.DruckKz := Data.DruckKz or cEtikettDruckKz;
  SaveButtonClick(nil);
end;

procedure TProbeEin.DruckeEtikettCom(Sender: TObject);
var
  i: integer;
  fRika: Cardinal;
  NrLabel: integer; // XF 26.11.2014

  procedure OpenLanAnschluss;
  var
    ComNr: string;
    tiout: CommTimeOuts;
    tc: TClientSocket;
    ms: TMemorystream;
  begin
    ms := TMemorystream.create;
    ComNr := 'D14'#10;
    ms.Write(ComNr[1], Length(ComNr));
    ComNr := #10'N'#10;
    ms.Write(ComNr[1], Length(ComNr));
    ComNr := GetPiKey(Data.PiDat, Data.PiLfd);
    ComNr := '1' + ComNr + '0';

    ComNr := 'B24,2,0,1,2,8,55,N,"' + ComNr + '"'#10;
    ms.Write(ComNr[1], Length(ComNr));
    ComNr := 'A15,63,0,2,1,1,N,"PI"'#13#10;
    ms.Write(ComNr[1], Length(ComNr));
    ComNr := 'P1'#10;
    ms.Write(ComNr[1], Length(ComNr));

    ComNr := Strip(WFix.DruckerAnschluss[5]); // z.B. COM1
    // ComNr:='192.168.0.48';
    // tc:=TClientWinSocket.Create(0);
    tc := TClientSocket.create(self);
    tc.Address := ComNr;
    tc.Port := 9100;
    tc.Open;
    tc.Socket.SendStreamThenDrop(ms);
    // tc.OnSocketEvent:=nil;
    exit;

    fRika := CreateFile(PChar(ComNr), GENERIC_READ or GENERIC_WRITE,
      FILE_SHARE_READ or FILE_SHARE_Write, nil, OPEN_EXISTING, 0,
    // FILE_FLAG_WRITE_THROUGH,
    0);
    if fRika = INVALID_HANDLE_VALUE then
    begin
      ZurInfo(gx('2942:Der Anschluß') + ComNr +
        gx('2943: konnte nicht geöffnet werden...'));
      exit;
    end;
    SetupComm(fRika, $6000, $100);

    tiout.ReadIntervalTimeout := MAXDWORD;
    // speziell: ohne warten aus read zurück
    tiout.ReadTotalTimeoutMultiplier := 0;
    tiout.ReadTotalTimeoutConstant := 0;
    SetCommTimeouts(fRika, tiout);
    Delay(0);
  end;
  procedure CloseLanAnschluss;
  begin
    CloseHandle(fRika);
  end;

begin
  // DruckeEtikett(false (* Kein Netzwerk-Drucker*));
  // exit;
  // OpenLanAnschluss;
  // exit; //test
  if Length(Strip(WFix.DruckerAnschluss[5])) = 0 then
    exit;
  // fs:=TFilestream.Create(fn,fmCreate or fmOpenWrite or fmShareDenyNone);
  { von:=ErgebnisGrid.Selection.Top;
    bis:=ErgebnisGrid.Selection.Bottom;
    if von<1 then von:=1;
    if bis>MaxPruefAuftrag then bis:=MaxPruefAuftrag; }

  // XF 26.11.2014 Begin --> Mehrere Label
  NrLabel := 1;
  if Vali(TxtNrLabelDruck.Text) > 0 then
    NrLabel := Vali(TxtNrLabelDruck.Text)
  else
    NrLabel := 1;
  if NrLabel > 30 then
    NrLabel := 30;
  while NrLabel > 0 do
  begin
    OpenComAnschluss(fRika);
    i := 1;
    WriteComEtikett(fRika, i, Data, 0); // 0=PI

    { for i:=von to bis do
      if Data.PruefAuftrag[i].Art>0
      then WriteComEtikett; }
    // fs.Free;
    CloseComAnschluss(fRika);
    NrLabel := NrLabel - 1;
  end;
  TxtNrLabelDruck.Text := '1';
  // XF 26.11.2014 Ende
  //
  if OkButton.CanFocus then
    ActiveControl := OkButton;
  // MD 13.06.2013 Beginn
  Data.DruckKz := Data.DruckKz or cEtikettDruckKz;
  SaveButtonClick(Sender);
  // MD 13.06.2013 Ende
end;

procedure TProbeEin.DruckeEtikettNetzwerk(Sender: TObject);
var
  s: string;
begin
  GetKunde(GetKuNrFuerAuftrag(1, Data), KuSatz);
  s := GetPiKey(Data.PiDat, Data.PiLfd);

  if not dsEtikett.Active
  then dsEtikett.CreateDataSet;

  dsEtikett.Open;
  dsEtikett.EmptyDataSet;
  dsEtikett.Insert;
  dsEtikett['Barcode'] := '1' + s + '0';
  dsEtikett['Kunde'] := Strip(KuSatz.KKuerzel);
//  dsEtikett['BelegNrKurz'] := Copy(s,3,Length(s));
  dsEtikett['BelegNrKurz'] := 'PI'+s;
  dsEtikett['Typ'] := 'PI';
  dsEtikett['Jahr'] := Vali(Copy(s, 1, 2));
  dsEtikett['Monat'] := Vali(Copy(s, 3, 2));
  dsEtikett.Post;

  frxReport1.PrintOptions.Copies := Vali(TxtNrLabelDruck.Text);
  frxReport1.PrintOptions.Printer := Trim(WFix.DruckerAnschluss[6]);
  frxReport1.PrepareReport;
  frxReport1.Print;
  Data.DruckKz := Data.DruckKz or cEtikettDruckKz;
  SaveButtonClick(Sender);
end;

procedure TProbeEin.EingangAmExit(Sender: TObject);
begin
  EingangAm.Text := FormDatum(EingangAm.Text);

  if DatumVali(EingangAm.Text) = 0
  then EingangAm.Text := Datum;

  if DatumTest(EingangAm.Text) = 0
  then EingangAm.Text := Datum;
end;

procedure TProbeEin.Einpacken(MitAnlegen: boolean);
var
  i, j, k, m: integer;
  OhneSort: boolean;
  st: string;
  Stl: TStringlist;
  PrSatz: PruefType;
  AnSatz: AnalyseType;
  procedure SortWd;
  var
    i, j: integer;
    PiSatz: ProbenType;
    Stl: TStringlist;
  begin
    PiSatz := Data;
    Stl := TStringlist.create;
    for i := 1 to 20 do
      if (Data.WennDannTab[i].WdGrp > 0) and (Data.WennDannTab[i].Art > 0) then
        Stl.Add(Rights('0' + Stri(Data.WennDannTab[i].WdGrp), 2) + ' '
          + Stri(i));
    for i := 1 to 20 do
      if (Data.WennDannTab[i].WdGrp = 0) and (Data.WennDannTab[i].Art > 0) then
        Stl.Add(Rights('0' + Stri(Data.WennDannTab[i].WdGrp), 2) + ' '
          + Stri(i));
    // Stl.Sort; //KAF 14.07.2015
    Clear(Data.WennDannTab, Sizeof(Data.WennDannTab));
    for i := 0 to Stl.Count - 1 do
    begin
      j := Vali(Copy(Stl[i], 4, 2));
      Data.WennDannTab[i + 1] := PiSatz.WennDannTab[j];
      { if j<>i+1
        then
        begin
        Data.WennDannTab[i+1]:=PiSatz.WennDannTab[j];
        end; }
    end;

    for i := 1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].WennDannTabNr > 0 then
        for j := 0 to Stl.Count - 1 do
        begin
          if Vali(Copy(Stl[j], 4, 2)) = Data.PruefAuftrag[i].WennDannTabNr then
          begin
            Data.PruefAuftrag[i].WennDannTabNr := j + 1;
            // neue Zuordnung an j.Stelle
          end;
        end;

    Stl.Free;
  end;
  procedure SetNU(nr: integer; per, am, wer, Termin, Zeit: string);
  begin
    with Data.NachuntersuchTab[nr] do
    begin
      NachAm := DatumVali(FormDatum(am));
      NachPer := ValNr(per);
      NachWer := ValNr(wer);
      TerminDat := DatumVali(FormDatum(Termin));
      TerminZeit := ZeitVali(Zeit);
    end;
  end;
  procedure SortLaborgruppen;
  var
    i, j: integer;
    Stl: TStringlist;
    hSatz: ProbenType;
  begin
    Stl := TStringlist.create;
    for i := 1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].Art > 0 then
      begin
        GetAnalyseart(Data.PruefAuftrag[i].Art, AnSatz);
        Stl.Add(Rights('0' + Stri(AnSatz.LaborGruppe), 2) + Stri(i));
      end;
    Stl.Sort;
    hSatz := Data;
    for i := 1 to Stl.Count do
    begin
      j := Vali(Copy(Stl[i - 1], 3, 2));
      Data.PruefAuftrag[i] := hSatz.PruefAuftrag[j];
    end;
    Stl.Free;
  end;

var
  mParaFix: ParaFixType;
begin
  // einpacken
  if fArchivMj > 0 then
    exit; // wird nicht eingepackt und nicht gespeichert, muss zuvor aus Archiv geholt werden

  Data.KundenNummer0 := AktPnr;
  Data.PiDat := AktDat;
  Data.PiLfd := AktLfd;
  Data.ProbenEingang := DatumVali(FormDatum(EingangAm.Text));
  if Data.ErfassKz = 0 then // falls nicht belegt
  begin
    Data.ErfassKz := Zugriff.Nummer; // dann aktuell belegen
    if Zugriff.Nummer < 0 then
      Data.ErfassKz := 1; // meine Anmeldung: einfach fest belegen
  end;
  SetStr(Produkt.Text, Data.Produkt, Sizeof(Data.Produkt));
  SetStr(Charge1.Text, Data.Charge1, Sizeof(Data.Charge1));
  SetStr(Charge2.Text, Data.Charge2, Sizeof(Data.Charge2));
  SetStr(Charge3.Text, Data.Charge3, Sizeof(Data.Charge3));
  Data.EingangPer := ValNr(EingangPer.Text);
  Data.Verpackung := ValNr(Verpackung.Text);
  SetStr(Anzahl.Text, Data.Anzahl, Sizeof(Data.Anzahl));
  SetStr(Probenentnahme.Text, Data.Probenentnahme, Sizeof(Data.Probenentnahme));
  SetStr(Siegelnummer.Text, Data.Siegelnummer, Sizeof(Data.Siegelnummer));
  SetStr(Temperatur.Text, Data.Temperatur, Sizeof(Data.Temperatur));
  Data.Sicherung := ValNr(Sicherung.Text);
  SetStr(Sichtpruefung.Text, Data.Sichtpruefung, Sizeof(Data.Sichtpruefung));
  Data.LagerraumKz := ValNr(Lagerraum.Text);
  Data.ProbLagerZeit := Vali(ProbLagerZeit.Text); // MD 01.12.2011

  // MS 15.03.2018 Beginn
  // Vorbelegen der Sprachen für die Prüfberichte.
  // Mindestens eine muss ausgewählt sein.
  // Data.PBSprache:=PBSprache.ItemIndex;
  Data.PBSpracheEx := 0;
  if chbSprachePB.Checked[integer(TSprache.Deutsch)] then
    Data.PBSpracheEx := (Data.PBSpracheEx or cSprachenBitMasks
      [TSprache.Deutsch]);
  if chbSprachePB.Checked[integer(TSprache.Englisch)] then
    Data.PBSpracheEx := (Data.PBSpracheEx or cSprachenBitMasks
      [TSprache.Englisch]);

  if Data.PBSpracheEx = 0 then
    btnWieKunde.Click;
  // MS 15.03.2018 Ende

  if (Data.PBSprache > 2) then
    Data.PBSprache := 2; // MD 27.02.2013
  // MD 27.09.2013 Begin
  if cbOnHold.Checked then
    Data.Onhold := 1
  else
    Data.Onhold := 0;
  if cbNachmuster.Checked then
    Data.Nachmuster := 1
  else
    Data.Nachmuster := 0;
  // MD 27.09.2013 Ende
  // Data.Herkunftsland:=ValNr(Herkunftsland.Text);
  st := Strip(Herkunftsland.Text); // BR  Brasilien
  i := Pos(' ', st);
  if i > 0 then
    Delete(st, i, 255);
  st := Ups(st);
  if st = '*' then // ungültig, noch nicht ausgewählt
  else if Copy(st, 1, 1) = '_' then
    st := '_' // siehe Kunde
  else if (Copy(st, 1, 1) < 'A') or (Copy(st, 1, 1) > 'Z') then
    st := ''; // kein gültiges Kennzeichen
  SetStr(st, Data.HerkunftslandKz, Sizeof(Data.HerkunftslandKz));
  Data.TerminDat := DatumVali(IntTerminDatum.Text);
  Data.TerminZeit := ZeitVali(IntTerminZeit.Text);
  if (Data.TerminDat = 0) then
  begin
    // Data.TerminDat := TKalenderData.KalkIntTermin(Data.PIDat,getStandardTerminTage(0));
    Data.TerminDat := TKalenderData.KalkTermin(0, Data.PiDat, Data.PiDat,
      TProbenTermin.StaticErmittleTerminTage(self.getStandardTerminTage));
  end;
  SetStr(IntFirma.Text, Data.IntFirma, Sizeof(Data.IntFirma));
  st := Strip(IntLand.Text); // BR  Brasilien
  i := Pos(' ', st);
  if i > 0 then
    Delete(st, i, 255);
  st := Ups(st);
  if st = '*' then // ungültig, noch nicht ausgewählt
  else if Copy(st, 1, 1) = '_' then
    st := '_' // siehe Kunde
  else if (Copy(st, 1, 1) < 'A') or (Copy(st, 1, 1) > 'Z') then
    st := ''; // kein gültiges Kennzeichen
  SetStr(st, Data.IntLandKz, Sizeof(Data.IntLandKz));
  // nur die Kennung speichern
  SetStr(IntAenderGrund.Text, Data.IntKopierGrund, Sizeof(Data.IntKopierGrund));

  for i := 1 to 20 do
  begin
    Data.WennDannTab[i].WdGrp := ValNr(WdGrid.Cells[1, i]);
    Data.WennDannTab[i].Art := ValNr(WdGrid.Cells[2, i]);
    Data.WennDannTab[i].WdDat := DatumVali(FormDatum(WdGrid.Cells[3, i]));
    Data.WennDannTab[i].WdWer := ValNr(WdGrid.Cells[4, i]);
    Data.WennDannTab[i].TerminDat := DatumVali(FormDatum(WdGrid.Cells[5, i]));
    Data.WennDannTab[i].TerminZeit := ZeitVali(WdGrid.Cells[6, i]);
  end;

  Stl := TStringlist.create;
  Stl.AddStrings(InfoMemo.Lines);
  SetStlToBuffer(Data.Infos, Sizeof(Data.Infos), Stl);
  Stl.Free;
  Stl := TStringlist.create;
  Stl.AddStrings(PaBemerkung.Lines);
  SetStlToBuffer(Data.PaBemerkung, Sizeof(Data.PaBemerkung), Stl);
  Stl.Free;
  OhneSort := false;
  if MitAnlegen then
  begin
    MitAnlegen := false;
    for i := 1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].Art > 0 then
      begin
        if (Data.PruefAuftrag[i].PaNr > 0) or (Data.PruefAuftrag[i].PBDat > 0)
          or (Data.PruefAuftrag[i].Status in [1, 2]) then
          OhneSort := true;
        // es gibt mind. einen Posten, der nicht verschoben werden darf
        if (PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i)) = 0) then
          MitAnlegen := true // mind. einen Datensatz richtig anlegen
        else
          OhneSort := true;
        // 22.06.2011 Datensatz ex. bereits, nicht nochmals sortieren
      end;
  end;
  if MitAnlegen = false then
  begin
    SortWd;
    exit; // war bereits einmal ausgewertet worden zuAnfang
  end;
  if CheckZugriff(62) = false then
  begin
    // ZurInfo('Zum Speichern der Probendaten haben Sie keine Berechtigung.');
    // Load;  // alles unverändert wiederherstellen
    exit;
  end;

  // nun sind alle angekreuzten Analysen als Auftrag vorhanden
  // sortieren nach Laborgruppen ab 13.04.05
  if OhneSort = false then
    SortLaborgruppen;

  m := 0;
  for i := 1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      m := m + 1;
      k := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      if k = 0 then // neuen Datensatz in fPruef anlegen, Template speichern
      begin
        if m <> i // erweitert 24.07.07, falls Leerstelle ex.
        then
        begin
          Data.PruefAuftrag[m] := Data.PruefAuftrag[i];
          Clear(Data.PruefAuftrag[i], Sizeof(Data.PruefAuftrag[i]));
        end;
        InsertDatenSatz(fPruef, Data.KundenNummer0, k);
        PruefVZ.InsertStr(GetPruefKey(Data.PiDat, Data.PiLfd, m), k);
        Clear(PrSatz, Sizeof(PrSatz));
        PrSatz.PiDat := Data.PiDat;
        PrSatz.PiLfd := Data.PiLfd;
        PrSatz.ULfd := m;
        PrSatz.Analyseart := Data.PruefAuftrag[m].Art;
        // MS 01.08.2018 Beginn
        PrSatz.POA := Data.PruefAuftrag[m].POA;
        // MS 01.08.2018 Ende
        // MS 12.04.2018 Beginn
        PrSatz.StandardTextVerwenden := byte(true);
        // MS 12.04.2018 End
        if Data.PruefAuftrag[m].Art > 0 then
        begin
          // Limits werden aus den Importdaten von CSM genommen.
          // MS 13.02.2018 >>>
          // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
          // if Assigned(FUniLabSql) then
          // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,PrSatz.Analyseart,PrSatz,True)
          // else
          // <<< MS 13.02.2018
          GetBestGrenzen(Data.PruefAuftrag[m].Art, PrSatz, true);
          // MD 23.05.2012
        end;

        GetAnalyseart(Data.PruefAuftrag[m].Art, AnSatz);
        PrSatz.Akkreditiert := AnSatz.Akkreditiert; // ergänzt 02.02.04
        PrSatz.Unterauftrag := AnSatz.Unterauftrag; // ergänzt 02.02.04
        if PrSatz.Unterauftrag = 1 then
          UnterauftragTerminBelegen(m, AnSatz); // ergänzt 24.07.07
        if PrSatz.Unterauftrag = 1 then
          UnterauftragTerminBelegen(i, AnSatz);
        // ergänzt 24.07.2007, Termin setzen
        // MD 01.11.2011 Beginn
        if (PrSatz.Unterauftrag = 1) and (PrSatz.UnterauftragWer = 0) then
        begin
          Unterauftragnehmer_ermitteln(PrSatz, Data.KundenNummer0,
            AnSatz.Nummer);
        end
        else
        begin
          if AnSatz.Unterauftrag = 1 then
          begin
            PrSatz.Unterauftrag := 1;
            Unterauftragnehmer_ermitteln(PrSatz, Data.KundenNummer0,
              AnSatz.Nummer);
          end;
        end;
        // MD 01.11.2011 Ende

        fSeek(fPruef, k);
        fWrite(fPruef, PrSatz);
        Data.Abgeschlossen := 0; // steht wieder zur Verfügung
        // prüflesen ab 7.11.04:
        k := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, m));
        if k = 0 then
          trace(gx('2749:Fehler beim Anlegen m=') + Stri(m) + ' ' + cxPI +
            GetPiKey(Data.PiDat, Data.PiLfd));
      end
      else
      begin
        fSeek(fPruef, k);
        fRead(fPruef, PrSatz);
        if (PrSatz.Status in [0, 1])
        // or (PrSatz.PaNr=0) hat hier nichts zu suchen
        then
          Data.Abgeschlossen := 0; // nicht mehr abgeschlossen
        if (m <> i) and (OhneSort = false) then
        // hier gibt es eine Leerstelle, also umspeichern, falls noch möglich
        begin
          PruefVZ.DeleteStr(GetPruefKey(Data.PiDat, Data.PiLfd, i), k);
          PruefVZ.InsertStr(GetPruefKey(Data.PiDat, Data.PiLfd, m), k);
          PrSatz.ULfd := m;
          fSeek(fPruef, k);
          // Limits werden aus den Importdaten von CSM genommen.
          // MS 13.02.2018 >>>
          // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
          // if Assigned(FUniLabSql) then
          // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,PrSatz.Analyseart,PrSatz,True);
          // <<< MS 13.02.2018
          fWrite(fPruef, PrSatz);
          Data.PruefAuftrag[m] := Data.PruefAuftrag[i];
          Clear(Data.PruefAuftrag[i], Sizeof(Data.PruefAuftrag[i]));
          if PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, m)) <> k then
            trace(gx('2751:Fehler beim Umspeichern m/i=') + Stri(m) + '/'
              + Stri(i));
        end;
      end;
    end;
  SortWd;
end;

procedure TProbeEin.EntfernePIausVersandDaten;
var
  mPI_Liste: TStringlist;
  mZeile: TStringlist;
  i: integer;
begin
  mPI_Liste := TStringlist.create;
  try
    // Gibt es etwas zu prüfen?
    if F_PB_PruefenInXML.Count > 0 then
      TPI_XML_Data.EntfernePIausVersandDaten(F_PB_PruefenInXML,
        TFTP_Data.TStatus.nicht_versendet);
  finally
    mPI_Liste.Free;
  end;
end;

procedure TProbeEin.ErgebnisAnzeigeZeile(i: integer);
var
  j, sn: integer;
  d: TTag;
  b: boolean;
  st: string;
  PrSatz: PruefType;
  AnSatz: AnalyseType;
  TmpKuSatz: KundenType;
  mDummy: integer;
  mWirkstoffName: string;
  mProbe: TProbe;
  fPruefDateiNr: integer;
begin
  // XF Patch Begin ***
  // if (Data.PILfd=193) and (i=5) and (Data.PruefAuftrag[i].Art=0) then
  // Data.PruefAuftrag[i].Art:=11067060;
  // XF Patch Ende ***
  if Data.PruefAuftrag[i].Art > 0 then
  begin
    if (Data.PruefAuftrag[i].Art = BioMibiCode) OR
      (Data.PruefAuftrag[i].Art = BioMibiFumiCode) or
      isDeckblattAnalyse(Data.PruefAuftrag[i].Art) then
    begin
      btnMibiProbenbegl.Visible := true;
      MibiRefDatum.Visible := true;
    end;

    GetAnalyseart(Data.PruefAuftrag[i].Art, AnSatz);
    ErgebnisGrid.Cells[cGridErgebnis_LfdNr, i] := Stri(i);
    ErgebnisGrid.Cells[cGridErgebnis_AnalyseArt, i] := Stri(AnSatz.Nummer);
    ErgebnisGrid.Cells[cGridErgebnis_POA, i] := Stri(Data.PruefAuftrag[i].POA);
    ErgebnisGrid.Cells[cGridErgebnis_Oberbegriff, i] :=
      Strip(AnSatz.Oberbegriff);

    if AnSatz.Unterauftrag = 1 then
      MerkUnterauftrag[i] := 1 // andere Farbe
    else
      MerkUnterauftrag[i] := 0; // normale Farbe

    if fArchivMj = 0 then
    begin
      sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      if sn > 0 then
      begin
        fPruefDateiNr := fPruef;
        fSeek(fPruef, sn);
        fRead(fPruef, PrSatz);
      end
      else
        Clear(PrSatz, Sizeof(PrSatz));
    end
    else
    begin
      OpenArchiv(fArchivMj);
      sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      if sn > 0 then
      begin
        fPruefDateiNr := fArPruef;
        fSeek(fArPruef, sn);
        fRead(fArPruef, PrSatz);
      end
      else
        Clear(PrSatz, Sizeof(PrSatz));
    end; // if

    if (sn > 0)
    // Offen = 0, Fertig = 1
      and (Data.PruefAuftrag[i].Status in [0, 1]) then
    begin
      TraceEx('TProbeEin.ErgebnisAnzeigeZeile --- C13_Import(PrSatz, sn, fArPruef) --- Start',gTraceNummern);
      C13_Import(PrSatz, sn, fPruefDateiNr);
      TraceEx('TProbeEin.ErgebnisAnzeigeZeile --- C13_Import(PrSatz, sn, fArPruef) --- Ende', gTraceNummern);
      TraceEx('TProbeEin.ErgebnisAnzeigeZeile --- NMR_Import(PrSatz, sn, fArPruef) --- Start',gTraceNummern);
      NMR_Import(PrSatz, sn, fPruefDateiNr);
      TraceEx('TProbeEin.ErgebnisAnzeigeZeile --- NMR_Import(PrSatz, sn, fArPruef) --- Ende', gTraceNummern);
    end; // if
    // MS 11.03.2020

    case Data.PruefAuftrag[i].Status of
      0:
        begin
          st := gx('2733:offen');
          // XF 16.06.2014 Beginn
          if PrSatz.PiInLabor.Status = 1 then
          begin
            st := gx('5730:Im Labor');
          end;
          if PrSatz.PiInLabor.Status = 2 then
          begin
            st := gx('5733:Aus Lab.');
          end;
          // XF 16.06.2014 Ende
        end;
      1:
        begin
          st := gx('2734:erfasst'); // Default...
          // MS 21.03.2018 Beginn
          // Für den Status "Genehmigt" wird eine eigene Spalte verwendet
          // if (Data.PruefAuftrag[i].Genehmigt = 1) then
          // st:=gx('5817:Genehm.');  //XF 17.11.2017
          // MS 21.03.2018 Ende
        end;
      2:
        begin
          st := gx('2735:fertig'); // Default...
          // MS 21.03.2018 Beginn
          // Für den Status "Genehmigt" wird eine eigene Spalte verwendet
          // if (Data.PruefAuftrag[i].Genehmigt = 1) then
          // st:=gx('5817:Genehm.');  //XF 17.11.2017
          // MS 21.03.2018 Ende
        end;
      3:
        st := gx('2736:deaktiv.');
    else
      st := gx('2737:undef.');
    end;
    ErgebnisGrid.Cells[cGridErgebnis_Status, i] := st;
    case Data.PruefAuftrag[i].PruefErgebnis of
      0:
        st := gx('2738:offen');
      1:
        st := 'ok';
      2:
        st := gx('2739:bestanden');
      3:
        st := gx('2740:nicht ok');
    else
      st := gx('2741:undef.');
    end;
    ErgebnisGrid.Cells[cGridErgebnis_PruefErgebnis, i] := st;

    d := 0;
    j := 0;
    { k:=Data.PruefAuftrag[i].NachuntersuchNr;
      if k>0
      then
      begin
      d:=Data.NachuntersuchTab[k].TerminDat;   // nicht von hier, sondern Prüfauftragbezogen
      j:=Data.NachuntersuchTab[k].TerminZeit;
      end; }
    if d = 0 then
    begin
      d := Data.PruefAuftrag[i].TerminDat;
      j := Data.PruefAuftrag[i].TerminZeit;
    end;
    if d = 0 then
    begin
      d := Data.TerminDat;
      j := Data.TerminZeit;
    end;

    // MS 13.11.2017 Beginn
    if Data.PruefAuftrag[i].Genehmigt = 0 then
      ErgebnisGrid.Cells[cGridErgebnis_Genehmigt, i] := '-'
    else
      ErgebnisGrid.Cells[cGridErgebnis_Genehmigt, i] := 'Ja';
    // MS 13.11.2017 Ende

    st := Datumstri(d);
    Delete(st, 7, 2);
    b := MerkListboxUnterauftrag.IndexOf(Stri(Data.PruefAuftrag[i].Art)) >= 0;
    if j > 0 then
    begin
      if b then
        st := st + 'u' + ZeitStri(j)
      else
        st := st + ' ' + ZeitStri(j);
    end
    else if b then
      st := st + gx('2742: u');
    ErgebnisGrid.Cells[cGridErgebnis_Termin, i] := st;
    if Data.PruefAuftrag[i].ABSent > 0 // MD 30.08.2012
    then
      ErgebnisGrid.Cells[cGridErgebnis_ABSent, i] := 'X' // MD 30.08.2012
    else
      ErgebnisGrid.Cells[cGridErgebnis_ABSent, i] := ' '; // MD 30.08.2012
    ErgebnisGrid.Cells[cGridErgebnis_PaNr, i] := Stri(PrSatz.PaNr);
    Data.PruefAuftrag[i].PaNr := PrSatz.PaNr; // immer als Kopie anlegen
    //
    ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, i] := Stri(Data.PruefAuftrag[i].FuerKunde + 1);
    ErgebnisGrid.Cells[cGridErgebnis_KundenAuftrag, i] := Strip(PrSatz.KundenAuftrag);
    if (boolean(PrSatz.StandardTextVerwenden)) then
      ErgebnisGrid.Cells[cGridErgebnis_StandardText, i] := 'Ja'
    else
      ErgebnisGrid.Cells[cGridErgebnis_StandardText, i] := 'Nein';

    ErgebnisGrid.Cells[cGridErgebnis_PbKorrNr, i] := Stri(PrSatz.PbKorrNr);
    ErgebnisGrid.Cells[cGridErgebnis_NachuntersuchNr, i] := Stri(Data.PruefAuftrag[i].NachuntersuchNr);
    ErgebnisGrid.Cells[cGridErgebnis_WennDannTabNr, i] := Stri(Data.PruefAuftrag[i].WennDannTabNr);
    // -- XF 27.09.2017 Beginn
    if (Data.PruefAuftrag[i].ZusatzPB4KundNr = 0) then
    begin
      ErgebnisGrid.Cells[cGridErgebnis_ZusatzPB4KundNr, i] := '';
      ErgebnisGrid.Cells[cGridErgebnis_KuSatzZusatz1, i] := '';
    end
    else
    begin
      ErgebnisGrid.Cells[cGridErgebnis_ZusatzPB4KundNr, i] := Stri(Data.PruefAuftrag[i].ZusatzPB4KundNr);
      GetKunde(Data.PruefAuftrag[i].ZusatzPB4KundNr, TmpKuSatz);
      ErgebnisGrid.Cells[cGridErgebnis_KuSatzZusatz1, i] := Strip(TmpKuSatz.Firma) + ' ' + Strip(TmpKuSatz.Zusatz1);
    end;
    // -- XF 27.09.27 Ende

    // MS 15.02.2021
    if TWirkstoffProbenAnalyse.StaticFindByPIandUlfd(Vali(prpPI_Nr), i, mDummy,
      mDummy, mWirkstoffName, DataDB.WirkstoffCon) then
      ErgebnisGrid.Cells[cGridErgebnis_Wirkstoffe, i] := mWirkstoffName
    else
      ErgebnisGrid.Cells[cGridErgebnis_Wirkstoffe, i] := '';
  end
  else
  begin
    MerkUnterauftrag[i] := 0; // normale Farbe
    ErgebnisGrid.Cells[cGridErgebnis_LfdNr, i] := Stri(i);
    ErgebnisGrid.Cells[1, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_Oberbegriff, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_Status, i] := '-';
    ErgebnisGrid.Cells[cGridErgebnis_PruefErgebnis, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_Genehmigt, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_Termin, i] := ''; // MD 30.08.2012
    ErgebnisGrid.Cells[cGridErgebnis_ABSent, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_PaNr, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_KundenAuftrag, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_StandardText, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_PbKorrNr, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_NachuntersuchNr, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_WennDannTabNr, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_ZusatzPB4KundNr, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_KuSatzZusatz1, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_Wirkstoffe, i] := '';
    ErgebnisGrid.Cells[cGridErgebnis_Honeytrace, i] := '';
  end;
end;

procedure TProbeEin.ErgebnisEingabeButtonClick(Sender: TObject);
var
  i, sn, von, bis, Control: integer;
  Prg: TPruefEinzel;
  PSatz: PruefType;
begin
  if (Sender <> nil) and (fArchivMj = 0) then
  begin
    Einpacken(false);
    SaveProbe(fSatzNr,
              Data,
              ProbenAnalysenListe);
    Load;
    Merk := Data;
    if (Sender = PruefDatenButton) and (PageControl1.ActivePage <> TabErgebnis)
    then
    begin
      Einpacken(false);
      Load;
      AlleButton.Click;
    end;
  end;
  if (OkButton.Enabled = false) or (Length(Strip(EingangAm.Text)) = 0) then
  begin
    WinClr(gx('2827:Eingabedaten fehlen'));
    WinSet(gx('2828:Es fehlen noch Eingabedaten.'));
    // if Length(Strip(PersonKuerzelBox.Text))=0
    // then WinSet(gx('2829:Das Kürzel der registrierenden Person fehlt.'));
    if Length(Strip(EingangAm.Text)) = 0 then
      WinSet(gx('2830:Das Eingangsdatum fehlt.'));
    WinSet(gx(
      '2831:Bitte ergänzen Sie die Daten und versuchen es dann nocheinmal.'));
    WinShowIcon(0, 2, Control);
    exit;
  end;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if (Calls.CheckZugriff(70)) and // einen Prüfbericht aufrufen
    (Calls.CheckZugriff(71) = false) and // keinen Prüfbericht eingeben
    (Calls.CheckZugriff(62) = false) then // keine Probenspeicherung erlaubt
  begin
    if KuSatz.Sperrflag = 1
    // 1=gesperrter 2=vorläufiger Kunde wird nicht erfasst
    then
    begin
      WinClr(gx('5376:Probe für gesperrten Kunden'));
      WinSet(sx1(gx('5377:Der Kunde %1 ist z.Zt. gesperrt.'),
        Strip(KuSatz.KKuerzel)));
      WinSet(gx('5461:Soll die Erfassung dennoch durchgeführt werden ?'));
      WinShowIcon(3, 3, i);
      if i <> 0 then
      begin
        Close;
        exit;
      end;
    end;

    for i := bis downto von do
      if (Data.PruefAuftrag[i].Art > 0) then
      begin
        if fArchivMj > 0 then
          sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
        else
          sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
        if sn > 0 then
        begin
          Application.CreateForm(TPruefEinzel, Prg);
          if fArchivMj > 0 then
          begin
            fSeek(fArPruef, sn);
            fRead(fArPruef, PSatz);
          end
          else
          begin
            fSeek(fPruef, sn);
            fRead(fPruef, PSatz);
          end;
          // falls in der Probe noch keine Bestimmungsgrenzen eingetragen sind -> aus AnSatz holen
          if PSatz.BestGrenzen[1].Eingetragen <> 27 then
          begin
            // MS 13.02.2018 >>>
            // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
            // if Assigned(FUniLabSql) then
            // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,Data.PruefAuftrag[i].Art,PSatz,false)
            // else
            // <<< MS 13.02.2018
            GetBestGrenzen(Data.PruefAuftrag[i].Art, PSatz, false);
            if fArchivMj > 0 then
            begin
              fSeek(fArPruef, sn);
              fWrite(fArPruef, PSatz);
            end
            else
            begin
              fSeek(fPruef, sn);
              fWrite(fPruef, PSatz);
            end;
          end;

          Prg.ArchivMj := fArchivMj;
          Prg.ULfd := i;
          Prg.Data := Data;
          Prg.PSatz := PSatz;
          Prg.ParentHandle := self.Handle;
          Prg.ProbenAnalysenListe.AddRange(ProbenAnalysenListe);
          Prg.Run(false);
        end;
      end;
    exit;
  end;

  if Calls.CheckZugriffT(71) = false then
    exit; // keinen Prüfbericht eingeben
  if Calls.CheckZugriff(62) = false // keine Probenspeicherung erlaubt
  then
    for i := MaxPruefAuftrag downto 1 do
      if (Data.PruefAuftrag[i].Art > 0) then
      begin
        if PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i)) = 0 then
        begin
          ZurInfo(gx('2832:Für diese Funktion haben Sie keine Berechtigung.'));
          Load;
          Merk := Data;
          exit;
        end;
      end;
  if KuSatz.Sperrflag = 1 // 1=gesperrter 2=vorläufiger Kunde wird nicht erfasst
  then
  begin
    WinClr(gx('5376:Probe für gesperrten Kunden'));
    WinSet(sx1(gx('5377:Der Kunde %1 ist z.Zt. gesperrt.'),
      Strip(KuSatz.KKuerzel)));
    WinSet(gx('5461:Soll die Erfassung dennoch durchgeführt werden ?'));
    WinShowIcon(3, 3, i);
    if i <> 0 then
    begin
      Close;
      exit;
    end;
  end;

  if fArchivMj = 0 then
    PbAnlegen(Data.PiDat, Data.PiLfd); // falls der Datensatz noch nicht ex.
  for i := MaxPruefAuftrag downto 1 do
  begin
    if (Data.PruefAuftrag[i].Art > 0) and (i >= von) and (i <= bis) then
    begin
      if fArchivMj > 0 then
        sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
      else
        sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));

      if sn > 0 then
      begin
        if fArchivMj > 0 then
        begin
          fSeek(fArPruef, sn);
          fRead(fArPruef, PSatz);
        end
        else
        begin
          fSeek(fPruef, sn);
          fRead(fPruef, PSatz);
        end;
        if PSatz.BestGrenzen[1].Eingetragen <> 27 then
        begin
          // MS 13.02.2018 >>>
          // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
          // if Assigned(FUniLabSql) then
          // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,Data.PruefAuftrag[i].Art,PSatz,false)
          // else
          // <<< MS 13.02.2018
          GetBestGrenzen(Data.PruefAuftrag[i].Art, PSatz, false);
          if fArchivMj > 0 then
          begin
            fSeek(fArPruef, sn);
            fWrite(fArPruef, PSatz);
          end
          else
          begin
            fSeek(fPruef, sn);
            fWrite(fPruef, PSatz);
          end;
        end;

        Application.CreateForm(TPruefEinzel, Prg);
        Prg.ArchivMj := fArchivMj;
        Prg.ULfd := i;
        Prg.Data := Data;
        Prg.PSatz := PSatz;
        Prg.ParentHandle := self.Handle;
        Prg.Run(false);
      end;
    end;
  end;
end;

procedure TProbeEin.ErgebnisGridClick(Sender: TObject);
begin
  ErgebnisGridCl := true;
end;

procedure TProbeEin.ErgebnisGridContextPopup(Sender: TObject; MousePos: TPoint; var Handled: boolean);
var
  ACol, ARow: integer;
begin
  Handled := false;
  ErgebnisGrid.MouseToCell(MousePos.X, MousePos.Y, ACol, ARow);

  if (ARow < 1) or (ARow > MaxPruefAuftrag)
  then exit;
end;

procedure TProbeEin.ErgebnisGridDrawCell(Sender: TObject; ACol, ARow: integer; Rect: TRect; State: TGridDrawState);
var
  tx, ty: integer;
  d: TTag;
  st: string;
  // ASatz: AnalyseType;  // ES 03.01.2014 ausgebaut, merken beim Aufbau des Grids
  oldcolor: TColor; // MD 18.01.2013
  // XF 16.06.2014 Beginn
  PSatz: PruefType;
  // XF 16.06.2014 Ende
  kurrKund: integer;
  mSuchliste: TProbenAnalysenListe;
begin
  st := ErgebnisGrid.Cells[ACol, ARow];
  if ACol = 0 then
    Rect.Left := Rect.Left - 3
  else
    Rect.Left := Rect.Left - 4;
  // Korrektur der Koordinaten im XE2+XE5 für besseres Bild

  ErgebnisGrid.Canvas.Font := ErgebnisGrid.Font;
  tx := Rect.Left + 2;
  ty := Rect.Top + 2;
  oldcolor := clBtnFace; // MD 15.04.2013
  if gdSelected in State then // selektierte Zeile, Balken anzeigen
  begin
    ErgebnisGrid.Canvas.Brush.Color := clHighlight;
    ErgebnisGrid.Canvas.Font.Color := clWhite;
  end
  else // normale Anzeigezeile
  begin
    if Odd(ARow) then
      ErgebnisGrid.Canvas.Brush.Color := $FFFFFF // weiß
    else
      ErgebnisGrid.Canvas.Brush.Color := $F0F0F0; // leicht grau
    ErgebnisGrid.Canvas.Font.Color := clWindowText;
  end;
  if ARow = 0 then // Kopfzeile in 3D darstellen
  begin
    ErgebnisGrid.Canvas.Brush.Color := clBtnFace;
    ErgebnisGrid.Canvas.Font.Color := clWindowText;
    ErgebnisGrid.Canvas.FillRect(Rect);
    ErgebnisGrid.Canvas.Textout(tx, ty, st);
    ErgebnisGrid.Canvas.Pen.Color := clBtnHighLight;
    ErgebnisGrid.Canvas.MoveTo(Rect.Left, Rect.Bottom - 1);
    ErgebnisGrid.Canvas.LineTo(Rect.Left, Rect.Top);
    ErgebnisGrid.Canvas.LineTo(Rect.Right, Rect.Top);
    ErgebnisGrid.Canvas.Pen.Color := clBtnShadow;
    ErgebnisGrid.Canvas.LineTo(Rect.Right, Rect.Bottom - 1);
    ErgebnisGrid.Canvas.LineTo(Rect.Left, Rect.Bottom - 1);
    exit;
  end;
  case ACol of
    0:
      begin
        if gdSelected in State then
        begin
          ErgebnisGrid.Canvas.Font.Color := $D0D0D0;
        end
        else
        begin
          if Odd(ARow) then
            ErgebnisGrid.Canvas.Brush.Color := $D0D0D0
          else
            ErgebnisGrid.Canvas.Brush.Color := $C0C0C0;
          ErgebnisGrid.Canvas.Font.Color := $505050;
          oldcolor := ErgebnisGrid.Canvas.Brush.Color; // MD 15.04.2013
        end;
        if Copy(st, Length(st), 1) = ' ' // falls letztes Zeichen markiert...
        then
        begin
          if gdSelected in State then
            ErgebnisGrid.Canvas.Brush.Color := $A0D080
          else
            ErgebnisGrid.Canvas.Brush.Color := $40D080;
          ErgebnisGrid.Canvas.Font.Color := $B06040;
          oldcolor := ErgebnisGrid.Canvas.Brush.Color; // MD 15.04.2013
        end;
        if Data.PruefAuftrag[ARow].Status = 3 // deaktiviert
        then
        begin
          ErgebnisGrid.Canvas.Brush.Color := $3030FF; // dunkles rot
          ErgebnisGrid.Canvas.Font.Color := $206020;
          oldcolor := $3030FF; // MD 15.04.2013
        end;

        if MarkedPAs[ARow] = 1 then
          ErgebnisGrid.Canvas.Brush.Color := clOlive // MD 15.04.2013
        else
          ErgebnisGrid.Canvas.Brush.Color := oldcolor; // MD 15.04.2013

      end;
    // MD 18.01.2013 Beginn
    1, 2:
      begin
        // GetanalyseArt(Data.PruefAuftrag[ARow].Art, ASatz);
        // if ASatz.Unterauftrag=1 then ErgebnisGrid.Canvas.Brush.Color:= clWebLightSalmon;   //Rosa $DE9AFC, erster Versuch: $20207F
        if MerkUnterauftrag[ARow] = 1 then
        begin
          ErgebnisGrid.Canvas.Brush.Color := clWebLightSalmon;
          // Rosa $DE9AFC, erster Versuch: $20207F
        end
        else
        begin
          if ((Copy(ErgebnisGrid.Cells[cGridErgebnis_AnalyseArt, ARow], 1,7) = '1036281') or
            (Copy(ErgebnisGrid.Cells[cGridErgebnis_AnalyseArt, ARow], 1,7) = '1036290') or
            (Copy(ErgebnisGrid.Cells[cGridErgebnis_AnalyseArt, ARow], 1,7) = '1036380') or
            (Copy(ErgebnisGrid.Cells[cGridErgebnis_AnalyseArt, ARow], 1,7) = '1103628'))
          then ErgebnisGrid.Canvas.Brush.Color := clSkyBlue; // Sensorikproben
        end;
      end;
    // MD 18.01.2013 Ende
    // XF 16.06.2014 Beginn
    3:
      begin
        if Data.PruefAuftrag[ARow].Art > 0 then
        begin
          GetPruefung(Data.PiDat, Data.PiLfd, ARow, PSatz);
          if PSatz.PiInLabor.Status = 1 then
            ErgebnisGrid.Canvas.Brush.Color := $3BCDFF; // ocker
          if (PSatz.PiInLabor.Status = 2) and (PSatz.Status = 0) then
            ErgebnisGrid.Canvas.Brush.Color := $96ABFF; // Lax farbe
          // XF 27.06.2017 Beginn...
          if (PSatz.PBGenehmigung.Genehmigt = 1) and (PSatz.Status > 0) then
            ErgebnisGrid.Canvas.Brush.Color := $00FF4C; // Gruen
          // XF 27.06.2017 Ende...
          {
            case Data.PruefAuftrag[ARow].Status of
            1 : begin
            if Data.PruefAuftrag[ARow].PruefErgebnis = 0 then
            ErgebnisGrid.Canvas.Brush.Color:=$3BCDFF;  // ocker
            end;
            end;
          }
        end;
      end;
    // XF 16.06.2014 Ende
    4:
      begin
        case Data.PruefAuftrag[ARow].PruefErgebnis of
          0:
            ;
          1:
            ErgebnisGrid.Canvas.Brush.Color := $20FF20;
            // grün   FF1010=dunkelblau
          2:
            begin
              ErgebnisGrid.Canvas.Brush.Color := $00FFFF; // gelb
              ErgebnisGrid.Canvas.Font.Color := $FF8080;
            end;
          3:
            ErgebnisGrid.Canvas.Brush.Color := $2020FF; // rot
        else
          ErgebnisGrid.Canvas.Brush.Color := $D0D0D0; // l-grau
        end;
      end;
    // MS 13.11.2017 Beginn
    // Neue Spalte "Genehmigt" an Index-Pos einbauen.
    // Alle nachfolgenden Spalten nach rechts verschieben.
    5:
      begin
        if Data.PruefAuftrag[ARow].Genehmigt = 1 then
          ErgebnisGrid.Canvas.Brush.Color := $00FF4C;
      end;
    // MS 13.11.2017 Ende
    6:
      begin
        d := Data.PruefAuftrag[ARow].TerminDat;
        if Data.PruefAuftrag[ARow].NachuntersuchNr > 0 then
          d := Data.NachuntersuchTab[Data.PruefAuftrag[ARow].NachuntersuchNr].TerminDat;
        if d = 0 then
          d := Data.TerminDat;
        if d <= 0 then
        else if (d < DatumVali(Datum)) and
          (Data.PruefAuftrag[ARow].Status in [0, 1]) then
        // Termin überschritten
        begin
          if gdSelected in State then // selektierte Zeile, Balken anzeigen
            ErgebnisGrid.Canvas.Font.Color := $8080FF
          else
            ErgebnisGrid.Canvas.Font.Color := clRed;
        end
        else // Termin ist ok
          if gdSelected in State then
            ErgebnisGrid.Canvas.Font.Color := $FFFFFF
          else
            ErgebnisGrid.Canvas.Font.Color := clWindowText;
      end;
    // MD 06.06.2013 Beginn
    9:
      begin
        if (ACol = 9) then
          kurrKund := Data.PruefAuftrag[ARow].FuerKunde;
        if (kurrKund = 1) then
        begin
          if Data.KundenNummer1 < 10000 then
          begin
            ErgebnisGrid.Canvas.Brush.Color := clSkyBlue;
          end
          else
          begin
            ErgebnisGrid.Canvas.Brush.Color := clWebGreenYellow;
          end;
        end;
        if (kurrKund = 2) then
        begin
          if Data.KundenNummer2 < 10000 then
          begin
            ErgebnisGrid.Canvas.Brush.Color := clSkyBlue;
          end
          else
          begin
            ErgebnisGrid.Canvas.Brush.Color := clWebSandyBrown;
          end;
        end;
      end;
    // MD 06.06.2013 Ende
    10:
      begin
        { if Length(ErgebnisGrid.Cells[cGridErgebnis_PaNr,ARow])>0
          then ErgebnisGrid.Canvas.Brush.Color:=$F0F000  // rot    F0F000=hellblau
          else ErgebnisGrid.Canvas.Brush.Color:=$FFFFFF; }
      end;

  end;

  ErgebnisGrid.Canvas.FillRect(Rect);
  ErgebnisGrid.Canvas.Textout(tx, ty, st);

  ErgebnisGrid.Canvas.Pen.Color := clBtnFace; // einen Strich nachmalen
  if (ACol = 0) and ((Data.PruefAuftrag[ARow].Abgesendet and 1) > 0)
  // ist gedruckt
  then
    ErgebnisGrid.Canvas.Pen.Color := clRed;
  // ErgebnisGrid.Canvas.Pen.Color:=clgreen; zum Ausprobieren der Grenzen
  ErgebnisGrid.Canvas.MoveTo(Rect.Right, Rect.Top);
  ErgebnisGrid.Canvas.LineTo(Rect.Right, Rect.Bottom);

  if (ACol = cGridErgebnis_Honeytrace) then
  begin
    // MS 19.06.2024
    mSuchliste := TProbenAnalysenListe.create;
    try
      if (fProbenAnalysenListe.FindAnalysePI_Ulfd(fPI64, ARow, mSuchliste)
      and (mSuchliste.First.HoneytraceModus in [THoneytraceModus.htmCreateProduction,htmCreateTest]))
      then ErgebnisGrid.Canvas.Draw(Rect.Left, Rect.Top, Main.StaticGreenFlag);
    finally
      mSuchliste.Free;
    end;
  end; // if
end;

procedure TProbeEin.ErgebnisGridMouseMove(Sender: TObject; Shift: TShiftState; X, Y: integer);
var
  mCol: integer;
begin
  ErgebnisGrid.MouseToCell(X, Y, mCol, fAktuelleGridZeile);
  ErgebnisGrid.Hint := '';
  case mCol of
    cGridErgebnis_StandardText: ErgebnisGrid.Hint := 'Prüfbericht mit Standardtext drucken';
    cGridErgebnis_Honeytrace: ErgebnisGrid.Hint := 'Honeytrace';
  end; // case

  if (mCol = cGridErgebnis_Honeytrace)
  then ErgebnisGrid.PopupMenu := popHoneytrace
  else ErgebnisGrid.PopupMenu := ErgebnisPopup;

  ErgebnisGrid.ShowHint := (ErgebnisGrid.Hint <> '');
  Application.ProcessMessages;
end;

procedure TProbeEin.ErgebnisGridSelectCell(Sender: TObject; ACol, ARow: integer; var CanSelect: boolean);

begin
  if (ARow > 0) and (ARow <= MaxPruefAuftrag) then
  begin
    if (Data.PruefAuftrag[ARow].Art > 0) and ErgebnisGridCl and
      (Data.PruefAuftrag[ARow].Status > 0)
    then begin
      if MarkedPAs[ARow] = 1
      then MarkedPAs[ARow] := 0
      else MarkedPAs[ARow] := 1;

      ErgebnisGrid.Refresh;
    end;
  end;
end;

procedure TProbeEin.ErgebnisPopupPopup(Sender: TObject);
begin
  Abschliessen1.Enabled := Data.Abgeschlossen = 0;
end;

procedure TProbeEin.EtikettDruckenButtonClick(Sender: TObject);
begin
  DruckeEtikettNetzwerk(Sender);
  // DruckeEtikett(true(*Netzwerrk*));
end;

procedure TProbeEin.EvalKundenXML;
var
  mKuSatz: KundenType;
begin
  // 1. Kunde
  GetKunde(Data.KundenNummer0, mKuSatz);
  chbAutoXML1.Checked := mKuSatz.AutoXML;
  // 2. Kunde
  GetKunde(Data.KundenNummer1, mKuSatz);
  chbAutoXML2.Checked := mKuSatz.AutoXML;
  // 3. Kunde
  GetKunde(Data.KundenNummer2, mKuSatz);
  chbAutoXML3.Checked := mKuSatz.AutoXML;
end;

function TProbeEin.EvalPoa(aPruefAuftragIndex: integer; aAktuelleSprache: TStringlist; aDrucker: TDru; var aPSatz: PruefType; aSeite: integer; aMeldungPOA: array of TPollenanalyseSuchResult): Boolean;
var
  mPi: Int64;
  i: integer;
  mProbeGeaendert: boolean;
begin
  result := false;
  if (Data.Abgeschlossen > 1)
  then exit;

  if (Data.PruefAuftrag[aPruefAuftragIndex].Status > 2) then
    exit;

  aPSatz.POA := 0;
  TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPi);
  if not PollenanalysePruefen(mPi,
                              aPruefAuftragIndex,
                              aPruefAuftragIndex,
                              aMeldungPOA,
                              false, // aFertigePruefen
                              [TSprache.Deutsch],
                              mProbeGeaendert // Hier nur Dummy
                              )
    then exit;

  // if(Data.PruefAuftrag[aPruefAuftragIndex].POA > 0)
  // and not TPollenanalyseData.StaticIsAbgeschlossen(Data.PruefAuftrag[aPruefAuftragIndex].POA)then
  // begin
  // LadisMessage('Pollenanalyse "'+IntTostr(Data.PruefAuftrag[aPruefAuftragIndex].POA)+'" ist nicht abgeschlossen!',mtWarning);
  // result := false;
  // exit;
  // end;

  if Assigned(aDrucker) then
    aDrucker.Sprachen := aAktuelleSprache;

  aPSatz.POA := Data.PruefAuftrag[aPruefAuftragIndex].POA;
  result := true;
end;

procedure TProbeEin.Fertig(Sender: TObject);
var
  i, j, k: integer;
  st: string;
begin
  SaveButton.Click; // speichert und legt Prüfdatensätze an
  Merk := Data;
  k := 0;
  for i := 1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art > 0 then
      for j := i + 1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[j].Art = Data.PruefAuftrag[i].Art then
          k := j;
  if k > 0 then
    exit;
  Abbruch(nil);
  Main.gKundenAuftrag := ''; // MD 24.11.2011
end;

function TProbeEin.FindPoaMeldeTyp(aMeldungTyp: TPollenanalyseSuchResult; aMeldungenPOA: array of TPollenanalyseSuchResult): Boolean;
var
  i: integer;
begin
  result := false;
  for i := 0 to Length(aMeldungenPOA) - 1 do
  begin
    if (aMeldungTyp = aMeldungenPOA[i]) then
    begin
      result := true;
      exit;
    end; // if
  end; // for
end;

procedure TProbeEin.FixListeAbfrage(WerteDatei: integer; var AnSatz: AnalyseType; var PSatz: ProbenType; ULfd: integer);
var
  sn: integer;
  mPiKey, st: string;
  PrSatz: PruefType;
  mSatzListe: TStringlist;
  mParaFix: ParaFixType;
begin
  st := Calls.GetPruefKey(PSatz.PiDat, PSatz.PiLfd, ULfd);
  sn := PruefVZ.ReadStr(st);
  if NetLock(fPruef, sn, NetJobNr) then
  begin
    mSatzListe := TStringlist.create;
    try
      fSeek(fPruef, sn);
      fRead(fPruef, PrSatz);
      if PrSatz.Status in [0] then
      begin
        mPiKey := GetPiKey(PSatz.PiDat, ULfd);
        if prpSchwermetalleVorbelegen and
          (PSatz.PruefAuftrag[ULfd].NachuntersuchNr = 0) and
          ((PSatz.PruefAuftrag[ULfd].WennDannTabNr = 0)) then
        begin
          FUniLabSql.loadSaetze(FUniLabSql.sucheAuftrag(mPiKey, ULfd),
            mSatzListe);
        end;
        SchwermetalleFragen(WerteDatei, AnSatz, PrSatz, mSatzListe);
        // Grundsätzlich für alle Parameter, die Bereichsgrenzen neu laden
        // MS 13.02.2018 >>>
        // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
        // if Assigned(FUniLabSql) then
        // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,Ansatz.Nummer,PrSatz,True)
        // else
        // <<< MS 13.02.2018
        GetBestGrenzen(AnSatz.Nummer, PrSatz, true);
        fSeek(fPruef, sn);
        fWrite(fPruef, PrSatz);
      end
      else
        ZurInfo(gx('2752:Diese Analyse ist bereits abgeschlossen.'));
    finally
      NetUnLock(fPruef, sn, NetJobNr);
      mSatzListe.Free;
    end;
  end;
end;

procedure TProbeEin.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  JobAustragen(sender,Action);
end;

procedure TProbeEin.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if((Data.Abgeschlossen < 1 )
  // Prüft, ob in den List-Items mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
  and ProbenAnalysenListe.CheckHoneytraceErzeugen()
  and(Trim(srcProbeEx.DataSet.FieldByName('HoneytraceBatch').AsString) = ''))
  then CanClose := LadisJaNein(['"Honeytrace Batch-ID" ist nicht gesetzt!','Fenster trotzdem schliessen?'], TMsgDlgBtn.mbNo);
end;

procedure TProbeEin.FormCreate(Sender: TObject);
begin
  fInfoForm := TInfoForm.Create(self);
  fInfoForm.Left := 20;
  fInfoForm.Top:= 20;
  fC13Data := TC13data.create(self);
  fNMRdata := TNMR_Data.create(self);
  fProbeManager := TProbeManager.create;
  srcProbeEx.DataSet := fProbeManager.ProbeData.qrProbeEx;
  srcProbeEx.DataSet.OnNewRecord := onNewRecordProbeEx;
  srcProbeEx.DataSet.BeforePost := onBeforePostProbeEx;
  fHoneytraceSammelList := TProbenAnalysenListe.Create;
  fKundenToCsvPB := TStringListEx.create;
  fKundenToPolleCsv := TStringListEx.create;
  fSyncData := TSyncData.create(self);
  fKundeEx := TKundeEx.create(Main.CurrentConString);
  fProbenAnalysenListe := TProbenAnalysenListe.create;
  fCmpProbenAnalysenListe := TProbenAnalysenListe.create;
  fPA_ProbenAnalyseListe := TProbenAnalysePA_Liste.create;
  THoneytraceManager.StaticHoneytraceModusToStringlist(cmbHoneytraceModus.Items, cmbHoneytraceModus.Values);
  JobEintragen(Sender);
end;

procedure TProbeEin.FormDeactivate(Sender: TObject);
begin
  ShowHint := false;
end;

procedure TProbeEin.FormDestroy(Sender: TObject);
begin
  Application.ProcessMessages;
  fPA_ProbenAnalyseListe.Free;
  fProbenAnalysenListe.Free;
  fSyncData.Free;
  fHoneytraceSammelList.Free;
  fKundeEx.Free;
  fProbeManager.Free;
  fKundenToCsvPB.Free;
  fKundenToPolleCsv.Free;
  fCmpProbenAnalysenListe.Free;

  if MerkListboxNummern <> nil
  then MerkListboxNummern.Free;

  if MerkListboxUnterauftrag <> nil
  then MerkListboxUnterauftrag.Free;

  if LagerraumStl <> nil
  then LagerraumStl.Free;
end;

procedure TProbeEin.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

function TProbeEin.getPI_Nr: string;
begin
  result := GetPiKey(Data.PiDat, Data.PiLfd);
end;

function TProbeEin.getSchwermetalleVorbelegen: Boolean;
begin
  result := not Visible and Assigned(FUniLabSql);
end;

function TProbeEin.getStandardTerminTage(out aVorgabeTage: integer): Boolean;
begin
  aVorgabeTage := 0;
  result := false;
  if Assigned(prpAuftragOhnePi) and (prpAuftragOhnePi.srcKonfig.DataSet.Active)
    and (prpAuftragOhnePi.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger
    > 0) then
  begin
    aVorgabeTage := prpAuftragOhnePi.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger;
    result := true;
  end;
end;

procedure TProbeEin.grdPAExit(Sender: TObject);
begin
  if (mtPA.State in [dsInsert, dsEdit])
  then mtPA.Post;
end;

procedure TProbeEin.GroupBox1Exit(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterExit, 0, 0);
end;

procedure TProbeEin.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text := '';
  Delay(0);
  Print;
end;

procedure TProbeEin.HerkunftslandExit(Sender: TObject);
var
  i: integer;
  st: string;
begin
  st := Strip(Herkunftsland.Text); // BR  Brasilien
  i := Pos(' ', st);
  if i > 0 then
    Delete(st, i, 255);
  st := Ups(st);
  if Copy(st, 1, 1) = '_' then
    st := '_' // siehe Kunde
  else if (Copy(st, 1, 1) < 'A') or (Copy(st, 1, 1) > 'Z') then
    st := ''; // kein gültiges Kennzeichen
  Herkunftsland.ItemIndex := 0;
  if Length(st) > 0 then
  begin
    for i := 1 to Herkunftsland.Items.Count - 1 do
      if st = Ups(Copy(Herkunftsland.Items[i], 1, Length(st))) then
      begin
        Herkunftsland.ItemIndex := i;
        break;
      end;
  end;
end;

class procedure TProbeEin.HoleSprachen(mSprachenListePB: TStringlist; aSucheIn: byte);
var
  mSprache: TSprache;
begin
  mSprachenListePB.Clear;
  for mSprache := Low(TSprache) to High(TSprache) do
  begin
    if istSpracheGesetzt(aSucheIn, mSprache) then
      mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(mSprache)));
  end;
end;

procedure TProbeEin.HoneytraceDatenerzeugen1Click(Sender: TObject);
begin
  CheckOneHoneytraceRow(THoneytraceModus(srcProbeEx.DataSet.FieldByName('HoneytraceModus').AsInteger));
end;

procedure TProbeEin.Infoanzeigen1Click(Sender: TObject);
var
  j, sn, Pz: integer;
  Drucker: TDru;
  PrSatz: PruefType;
  mj: TMonatJahr;
  step: integer;
begin
  Drucker := TDru.create();
  Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
  Drucker.Titel := gx('2865:Info zu einer Probe');
  mj := 0;
  Pz := 0;
  step := 0;
  with Drucker do
  begin
    Reset(0);
    StartPage(2, 0, 0);
    PrintStand(gx('2866:Alle Infos über eine Probe'));
    SetSchrift(38, 0, 0, '');
    PrintXY(1, 5, gx('2867:Proben-Nr.   : ') + GetPiKey(Data.PiDat,
      Data.PiLfd));
    if ProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0, Data.PiDat,
      Data.PiLfd)) > 0 then
      sn := ProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0, Data.PiDat,
        Data.PiLfd))
    else
    begin
      mj := GetMjAusDat(Data.PiDat);
      sn := ArProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0, Data.PiDat,
        Data.PiLfd))
    end;
    PrintXY(61, 5, gx('2868:Satz-Nr. ') + Stri(sn));
    PrintXY(61, 6, gx('5682:Monat:   ') + GiveMonatStr(mj));
    PrintXY(1, 7, gx('2869:Kunden-Nr.   : ') + Stri(Data.KundenNummer0));
    if Data.KundenNummer1 > 0 then
      Printword(' + ' + Stri(Data.KundenNummer1));
    if Data.KundenNummer2 > 0 then
      Printword(' + ' + Stri(Data.KundenNummer2));
    PrintXY(1, 8, gx('2870:Struktur     : ') + Calls.GetStrukturStringAusKey
      (Data.StrukturKey));
    PrintXY(1, 9, gx('2871:Kopie-Nr.    : ') + Stri(Data.KopieNr));
    PrintXY(1, 11, gx('2872:Abgeschlossen-Kennzeichen : ') +
      Stri(Data.Abgeschlossen));
    PrintXY(57, 11, gx('2873:0=offen, 1=abgeschl.'));
    PrintXY(1, 12, gx('2874:Gesamtergebnis-Kennz.     : ') +
      Stri(Data.Gesamtergebnis));
    PrintXY(57, 12, gx('2875:0=offen, 1=grün,2=gelb,3=rot'));
    PrintXY(1, 14, gx('2876:Liste der Prüfaufträge...'));
    PrintXY(1, 16, gx('2877:lfd'));
    PrintXY(8, 16, gx('2878:Analyse'));
    PrintXY(17, 16, gx('2879:PB-Nummer'));
    PrintXY(27, 16, gx('2880:Status'));
    PrintXY(38, 16, gx('2881:Ergebnis'));
    PrintXY(48, 16, gx('2882:abgesendet'));
    PrintXY(65, 16, gx('2883:Fibu-KZ'));
    PrintXY(73, 16, gx('2884:Ku'));
    PrintXY(76, 16, gx('2885:Satz-Nr'));
    for j := 1 to MaxPruefAuftrag do
    begin
      if Data.PruefAuftrag[j].Art > 0 then
      begin
        Pz := Pz + step; // KAF 18.06.2015
        step := 0;

        PrintXY(1, 17 + j, Stri(j) + ': ');
        PrintXY(8, 17 + j, Stri(Data.PruefAuftrag[j].Art));
        PrintXY(17, 17 + j, GetPiKey(Data.PruefAuftrag[j].PBDat,
          Data.PruefAuftrag[j].PBLfd));
        PrintXY(28, 17 + j, Stri(Data.PruefAuftrag[j].Status));
        PrintXY(38, 17 + j, Stri(Data.PruefAuftrag[j].PruefErgebnis));
        PrintXY(48, 17 + j, Stri(Data.PruefAuftrag[j].Abgesendet));
        PrintXY(65, 17 + j, Stri(Data.PruefAuftrag[j].FibuAusgegeben_));
        PrintXY(73, 17 + j, Stri(Data.PruefAuftrag[j].FuerKunde));
        if mj = 0 then
          sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j))
        else
        begin
          // openArchiv(mj);
          sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));
        end;
        PrintXY(76, 17 + j, Stri(sn));
        Pz := Pz + 1;
      end
      else
      begin
        step := step + 1; // KAF 18.06.2015
      end;
    end;

    Pz := Pz - 1;

    if Pz >= 25 then
    begin
      PrintNewPage;
      Pz := 0;
      PrintStand(gx('2866:Alle Infos über eine Probe'));
      SetSchrift(38, 0, 0, '');
      PrintXY(1, 5, gx('2867:Proben-Nr.   : ') + GetPiKey(Data.PiDat,
        Data.PiLfd));
      if ProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0, Data.PiDat,
        Data.PiLfd)) > 0 then
        sn := ProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0, Data.PiDat,
          Data.PiLfd))
      else
      begin
        mj := GetMjAusDat(Data.PiDat);
        sn := ArProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0, Data.PiDat,
          Data.PiLfd))
      end;
      PrintXY(61, 5, gx('2868:Satz-Nr. ') + Stri(sn));
      PrintXY(61, 6, gx('5682:Monat:   ') + GiveMonatStr(mj));
    end;

    PrintXY(1, 20 + Pz, gx('2886:Daten aus den einzelnen Prüfaufträgen:'));
    PrintXY(1, 22 + Pz, gx('2887:lfd'));
    PrintXY(8, 22 + Pz, gx('2888:Analyse'));
    PrintXY(17, 22 + Pz, gx('2889:PB-Nummer'));
    PrintXY(27, 22 + Pz, gx('2890:Status'));
    PrintXY(38, 22 + Pz, gx('2891:Ergebnis'));
    PrintXY(48, 22 + Pz, gx('2892:Korr.'));
    PrintXY(65, 22 + Pz, gx('2893:PA-Nr'));
    PrintXY(76, 22 + Pz, gx('2894:Satz-Nr'));
    for j := 1 to MaxPruefAuftrag do
    begin
      // XF Begin
      // if J<=pz
      if Data.PruefAuftrag[j].Art > 0 then
      begin
        if mj = 0 then
          sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j))
        else
          sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));

        if sn > 0 then
        begin
          if mj > 0 then
          begin
            fSeek(fArPruef, sn);
            fRead(fArPruef, PrSatz);
          end
          else
          begin
            fSeek(fPruef, sn);
            fRead(fPruef, PrSatz);
          end;
          PrintXY(1, 22 + Pz + j, Stri(j) + ': ' + Stri(PrSatz.ULfd));
          PrintXY(8, 22 + Pz + j, Stri(PrSatz.Analyseart));
          PrintXY(17, 22 + Pz + j, GetPiKey(PrSatz.PBDat, PrSatz.PBLfd));
          PrintXY(28, 22 + Pz + j, Stri(PrSatz.Status));
          PrintXY(41, 22 + Pz + j, Stri(PrSatz.Gesamtergebnis));
          PrintXY(50, 22 + Pz + j, Stri(PrSatz.PbKorrNr));
          PrintXY(65, 22 + Pz + j, Stri(PrSatz.PaNr));
          PrintXY(76, 22 + Pz + j, Stri(sn));
        end
        else
          PrintXY(1, 22 + Pz + j, Stri(j) + ': ' +
            gx('5683:Prüfsatz nicht vorhanden!'));
      end;
      // XF End
    end;
    Preview;
  end;
  Drucker.Free;
end;

/// Honeytrace prüfen
procedure TProbeEin.InitProbenAnalysen(aKusatz: KundenType);
var
  mProbenAnalysenMerkListe: TProbenAnalysenListe;
  i: integer;
begin
  mProbenAnalysenMerkListe := TProbenAnalysenListe.create;
  try
    // DB-Proben-Analyse-Daten neu laden
    // fProbeManager.LadeProbenAnalysen(fPI64);
    // Proben-Analysen merken
    mProbenAnalysenMerkListe.AddRange(ProbenAnalysenListe);
    // Proben-Analysen-Liste leeren
    ProbenAnalysenListe.Clear;
    // Proben-Analysen-Liste mit Ladis-Daten füllen
    for i := 1 to MaxPruefAuftrag do
    begin
      if (Data.PruefAuftrag[i].Art = 0)
      then continue;

      ProbenAnalysenListe.AddProbenAnalyse(getPI_Nr,
                                           i, //ulfd
                                           aKusatz.Nummer,
                                           Data.PruefAuftrag[i]
                                          );
    end; // for
    // Init aus DB in Proben-Analysen-Liste setzen
    fProbeManager.InitFromDB(ProbenAnalysenListe, aKusatz.Nummer, fPI64);
    // Merkliste setzen
    fProbeManager.InitFromListe(ProbenAnalysenListe,mProbenAnalysenMerkListe, fPI64);
  finally
    mProbenAnalysenMerkListe.Free;
  end;
end;

procedure TProbeEin.IntTerminDatumExit(Sender: TObject);
begin
  if (DatumVali(FormDatum(IntTerminDatum.Text)) = 0) then
  begin
    Data.TerminDat := TKalenderData.KalkTermin(0, Data.PiDat, Data.PiDat,
      TProbenTermin.StaticErmittleTerminTage(self.getStandardTerminTage));
    IntTerminDatum.Text := Datumstri(Data.TerminDat);
  end;
end;

procedure TProbeEin.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  if MerkVereinbarungHwnd <> 0
  then PostMessage(MerkVereinbarungHwnd, WM_USER + 1, 11, 0);

  if MerkListboxNummern <> nil
  then MerkListboxNummern.Clear;

  if MerkListboxUnterauftrag <> nil
  then MerkListboxUnterauftrag.Clear;

  if LagerraumStl <> nil
  then LagerraumStl.Clear;

  MerkScreenPosition(self, WFix.Probe2Koord);

  Application.OnHint := nil; // MerkHint;
  DelJob(NetJobNr);
  Action := caFree;
  Main.gKundenAuftrag := '';
  // MD 16.02.2012 Kundenazftragsnummer austragen
  BemerkungTextForm.Close;
  MessageAllForms(cOnRefreshMesswertInfo, []);
end;

procedure TProbeEin.JobEintragen(Sender: TObject);
begin
  // {$I *.txt}
  {
    dsEtikett.Close;
    dsEtikett.FieldDefs.Clear;
    dsEtikett.FieldDefs.Add('Barcode',ftString, 12);
    dsEtikett.FieldDefs.Add('BelegNrKurz',ftString, 8);
    dsEtikett.FieldDefs.Add('Typ',ftString, 2);
    dsEtikett.FieldDefs.Add('Jahr',ftInteger);
    dsEtikett.FieldDefs.Add('Monat',ftInteger);
    dsEtikett.FieldDefs.Add('Kunde',ftString, 20);
    dsEtikett.CreateDataSet;
    dsEtikett.Open;
  }
  fHoneytraceSammelList.Clear;
  fKundenToCsvPB.Clear;
  fKundenToPolleCsv.Clear;
  fProbenAnalysenListe.Clear;
  fCmpProbenAnalysenListe.clear;
  fPA_ProbenAnalyseListe.Clear;
  CheckOnActivate := true;
  MerkHint := Application.OnHint;
  MerkListboxNummern := nil;
  MerkListboxUnterauftrag := nil;
  LagerraumStl := nil;
  MerkVereinbarungHwnd := 0;
  ParentHandle := 0;
  MitNebenfenster := true;
  BelegeSorteNeu := true;
  NetJobNr := AddJob(self, gx('2756:Erfassung eines Probeneingangs'), 1);
  if NetJobNr = 0 then
  begin
    Close;
    exit;
  end; // kein weiterer Platz für neue Jobs
  SetScreenPosition(self, WFix.Probe2Koord, NetJobNr);
  if Fix.FixData.Technisch then
    StatusZeile.Panels[2].Text := gx('2757:Job ') + Stri(NetJobNr);
  FHeute := DatumVali(DateToStr(Now));
end;

procedure TProbeEin.JvEdit1Enter(Sender: TObject);
begin
  srcProbeEx.DataSetEdit;
end;

procedure TProbeEin.KeineHoneytraceDatenerzeugen1Click(Sender: TObject);
begin
  CheckOneHoneytraceRow(THoneytraceModus.htmNoCreate);
end;

procedure TProbeEin.Korrekturseiteanlegen1Click(Sender: TObject);
var
  i, m, PgNr: integer;
begin
  PgNr := ErgebnisGrid.Row;
  if (PgNr <= 0) or (PgNr > MaxPruefAuftrag) then
    exit;
  if Data.PruefAuftrag[PgNr].Status <> 2 then
    exit; // noch veränderbar, warum abschließen?
  if Calls.CheckZugriffT(75) = false then
    exit;
  m := 0;
  for i := 1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art = 0 then
    begin
      m := i;
      break;
    end;
  if m = 0 then
  begin
    ZurInfo(sx1(gx('2861:Es sind bereits alle %1 Einträge belegt...'),
      Stri(MaxPruefAuftrag)));
    exit;
  end;
  Data.PruefAuftrag[m] := Data.PruefAuftrag[PgNr];
  Data.Abgeschlossen := 0;
  Data.PruefAuftrag[m].Status := 1;
  Data.PruefAuftrag[m].Abgesendet := 0;
  Data.PruefAuftrag[PgNr].Status := 3;
  SaveProbe(fSatzNr,
            Data,
            ProbenAnalysenListe);
  Merk := Data;
  Load;
end;

procedure TProbeEin.KuAuftragNrndern1Click(Sender: TObject);
var
  i, von, bis, k, sn: integer;
  st: string;
  PrSatz: PruefType;
begin
  if Calls.CheckZugriffT(62) = false then
    exit;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis > MaxPruefAuftrag then
    bis := MaxPruefAuftrag;
  k := -1;
  for i := von to bis do
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      if k = -1 then
        k := GetKuNrFuerAuftrag(i, Data);
      if GetKuNrFuerAuftrag(i, Data) <> k then
        k := -2;
    end;
  if k = -2 then
  begin
    ZurInfo(gx
      ('2910:Bei Splitaufträgen nur einen einheitlichen Bereich auswählen oder zeilenweise ändern.')
      );
    exit;
  end;

  st := '';
  if von = bis then
  begin
    sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, von));
    fSeek(fPruef, sn);
    fRead(fPruef, PrSatz);
    st := Strip(PrSatz.KundenAuftrag);
  end;
  st := Strip(InputBox(gx('2911:Kundenauftrag zuordnen'),
    gx('2912:Kunden-Auftragsnummer eingeben :'), st));
  // if (von<bis) {and (Length(st)=0)} then exit;                                //MD 15.11.2012
  for i := von to bis do
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      fSeek(fPruef, sn);
      fRead(fPruef, PrSatz);
      SetStr(st, PrSatz.KundenAuftrag, Sizeof(PrSatz.KundenAuftrag));
      fSeek(fPruef, sn);
      fWrite(fPruef, PrSatz);
      ErgebnisGrid.Cells[cGridErgebnis_KundenAuftrag, i] := st; // MD 30.08.2012
    end;
end;

procedure TProbeEin.KundeAendern1Click(Sender: TObject);
var
  mKuSatz: KundenType;
  mMerkKundeNr: integer;
  i,mKu0, mKu1, mKu2: integer;
  procedure CheckKuEintrag(AltKu, NeuKu: integer);
  begin
    if AltKu = NeuKu then
      exit;
    if AltKu > 0 then
      ProbenVz.DeleteStr(GetProbenKey(AltKu, Data.PiDat, Data.PiLfd), fSatzNr);
    if NeuKu > 0 then
      ProbenVz.InsertStr(GetProbenKey(NeuKu, Data.PiDat, Data.PiLfd), fSatzNr);
    // if ProbenVz.Anzahl<1000
    // then trace(gx('2913:Fehler in ProbenVz #4: Anzahl=')+Stri(ProbenVz.Anzahl)+gx('2914: am/um ')+DateTimeToStr(Now));
    // if ProbPiVz.Anzahl<1000
    // then trace(gx('2915:Fehler in ProbPiVz #4: Anzahl=')+Stri(ProbPiVz.Anzahl)+gx('2916: am/um ')+DateTimeToStr(Now));
  end;
begin
  if Sender <> nil then
  begin
    if Calls.CheckZugriffT(62) = false
    then exit;

    SaveButtonClick(nil);
  end;
  mMerkKundeNr := Data.KundenNummer0;
  mKu0 := Data.KundenNummer0;
  mKu1 := Data.KundenNummer1;
  mKu2 := Data.KundenNummer2;

  if PopUpKunr = 1
  then mKu0 := Vali(InputBoxE(gx('2917:1. Kunde'),gx('2918:1. Kunde im Split-Auftrag:'), Stri(mKu0)));

  if PopUpKunr = 2
  then mKu1 := Vali(InputBoxE(gx('2919:2. Kunde'),gx('2920:2. Kunde im Split-Auftrag:'), Stri(mKu1)));

  if PopUpKunr = 3
  then mKu2 := Vali(InputBoxE(gx('2921:3. Kunde'),gx('2922:3. Kunde im Split-Auftrag:'), Stri(mKu2)));

  if mKu0 = 0
  then begin
    ZurInfo(gx('2923:Der 1. Kunde muss immer belegt sein!'));
    exit;
  end;
  if mKu0 > 0 then
  begin
    GetKunde(mKu0, mKuSatz);
    NameLabel0.Caption := gx('2924:1. Kunde: ') + Stri(mKu0) + '  ' + Strip(mKuSatz.Firma) + ' ' + Strip(mKuSatz.Zusatz1);

    if (mKuSatz.RechZeit_u_koPBn > 4) then
    begin
      lblKeinPBDruck.Visible := true;
      NameLabel0.Caption := NameLabel0.Caption + ' (**)';
    end;

    if(Sender <> nil)
    and (mMerkKundeNr <> mKuSatz.Nummer)
    then CheckHoneytraceKunde(mKuSatz.Nummer, true);
  end
  else
    NameLabel0.Caption := gx('2925:1. Kunde: -/-');
  if mKu1 > 0 then
  begin
    GetKunde(mKu1, mKuSatz);
    NameLabel1.Caption := gx('2926:2. Kunde: ') + Stri(mKu1) + '  ' + Strip(mKuSatz.Firma) + ' ' + Strip(mKuSatz.Zusatz1);
    if (mKuSatz.RechZeit_u_koPBn > 4) then
    begin
      lblKeinPBDruck.Visible := true;
      NameLabel1.Caption := NameLabel1.Caption + ' (**)';
    end;
  end
  else NameLabel1.Caption := gx('2927:2. Kunde: -/-');

  if mKu2 > 0 then
  begin
    GetKunde(mKu2, mKuSatz);
    NameLabel2.Caption := gx('2928:3. Kunde: ') + Stri(mKu2) + '  ' +
      Strip(mKuSatz.Firma) + ' ' + Strip(mKuSatz.Zusatz1);
    if (mKuSatz.RechZeit_u_koPBn > 4) then
    begin
      lblKeinPBDruck.Visible := true;
      NameLabel2.Caption := NameLabel2.Caption + ' (**)';
    end;
  end
  else
    NameLabel2.Caption := gx('2929:3. Kunde: -/-');


  if Sender <> nil then
  begin
    AktPnr := mKu0; // eingefügt am 04.12.06
    CheckKuEintrag(Data.KundenNummer0, mKu0);
    CheckKuEintrag(Data.KundenNummer1, mKu1);
    CheckKuEintrag(Data.KundenNummer2, mKu2);

    if(Data.KundenNummer0 <> mKu0)
    or(Data.KundenNummer1 <> mKu1)
    or(Data.KundenNummer2 <> mKu2)
    then ResetPruefauftragGedruckt;

    Data.KundenNummer0 := mKu0;
    Data.KundenNummer1 := mKu1;
    Data.KundenNummer2 := mKu2;

    SaveButtonClick(nil);
    ZurInfo(gx ('2930:Denken Sie daran, dass die PA-Nummernzuordnung nun nicht mehr richtig sein kann!'));
  end;
end;

procedure TProbeEin.KundenAuftragsnummer1Click(Sender: TObject);
var
  i, sn: integer;
  st: string;
  PrSatz: PruefType;
begin
  if Sender <> nil then
  begin
    if Calls.CheckZugriffT(62) = false then
    begin
      Load;
      Merk := Data;
      exit;
    end;
    SaveButtonClick(nil);
  end;
  if PopUpKunr = 0 then
    exit;
  st := Strip(InputBox(Stri(PopUpKunr) + gx('2931:. Kunde'),
    gx('2932:Ku-Auftragsnummer für ') + Stri(PopUpKunr) +
    gx('2933:. Kunden:'), ''));
  // if Length(st)=0 then exit;
  for i := 1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art > 0 then
      if Data.PruefAuftrag[i].FuerKunde = PopUpKunr - 1 then
      begin
        sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
        fSeek(fPruef, sn);
        fRead(fPruef, PrSatz);
        if Length(Strip(PrSatz.KundenAuftrag)) < 2 then
        begin
          SetStr(st, PrSatz.KundenAuftrag, Sizeof(PrSatz.KundenAuftrag));
          fSeek(fPruef, sn);
          fWrite(fPruef, PrSatz);
          ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, i] := st; // MD 30.08.2012
          Main.gKundenAuftrag := '';
        end;
      end;

end;

procedure TProbeEin.KundenEingabe(KuNr: integer);
var
  snr: integer;
  Prg: TKundenStamm;
  KuSatz: KundenType;
begin
  if KuNr <= 0 then
    exit;
  if CheckZugriffT(21) = false then
  begin
    Load;
    Merk := Data;
    exit;
  end;
  //
  // XF 19.12.2014 --> Testing...
  // OpenMyWebPage(Self.Handle, 'https://www.google.de/?q='+stri(KuNr)+'#q='+stri(KuNr));
  // XF 19.12.2014
  //

  snr := KundenNrVz.ReadInt(KuNr);
  if snr = 0 then
  begin
    InsertIntegerSatz(fKunden, KuNr, snr);
    KundenNrVz.InsertInt(KuNr, snr);
    Clear(KuSatz, Sizeof(KuSatz));
    SetStr(gx('2810:unbekannt'), KuSatz.KKuerzel, Sizeof(KuSatz.KKuerzel));
    KuSatz.Nummer := KuNr;
    SaveKunde(snr, KuSatz);
  end;
  if snr > 0 then
  begin
    Application.CreateForm(TKundenStamm, Prg);
    // trace('Mem='+Stri(AllocMemSize)+' belegt (Probe-Kunden2-#1)');
    Prg.Run(KuNr);
    // trace('Mem='+Stri(AllocMemSize)+' belegt (Probe-Kunden2-#2)');
  end;
end;

procedure TProbeEin.Kundenstammdaten1Click(Sender: TObject);
begin
  if PopUpKunr = 1 then
    KundenEingabe(Data.KundenNummer0);
  if PopUpKunr = 2 then
    KundenEingabe(Data.KundenNummer1);
  if PopUpKunr = 3 then
    KundenEingabe(Data.KundenNummer2);
end;

procedure TProbeEin.Kundezuordnen1Click(Sender: TObject);
var
  i, von, bis, Kubis: integer;
  st: string;
  mTmpProbe: ProbenType;
  mKunde: KundenType;
  mWorkInProgressData: TWorkInProgressData;
  mFindlist: TProbenAnalysenListe;
  j: Integer;
begin
  if Calls.CheckZugriffT(62) = false
  then exit;

  Kubis := 0;
  if Data.KundenNummer1 > 0
  then Kubis := 1;

  if Data.KundenNummer2 > 0
  then begin
    GetKunde(Data.KundenNummer2, mKunde);
    Kubis := 2;
  end;

  if Kubis = 0
  then begin
    ZurInfo(gx('2906:Zunächst einen weiteren Kunden zuordnen.'));
    exit;
  end;

  st := Strip(InputBox(gx('2907:Prüfauftrag einem Kunden zuordnen'),
                       gx('2908:Welchen Kunden (1-') + Stri(Kubis + 1) +
                       gx('2909:) zuordnen ?'), ''));

  if Length(st) = 0
  then exit;

  Kubis := ValNr(st) - 1;

  if (Kubis < 0) or (Kubis > 2)
  then exit;

  if (Kubis = 2) and (Data.KundenNummer2 = 0)
  then exit;

  if (Kubis = 1) and (Data.KundenNummer1 = 0)
  then exit;

  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;

  if von < 1
  then von := 1;

  if bis > MaxPruefAuftrag
  then bis := MaxPruefAuftrag;

  if Kubis = 0
  then GetKunde(Data.KundenNummer0, mKunde)
  else if Kubis = 1
  then GetKunde(Data.KundenNummer1, mKunde)
  else if Kubis = 2
  then GetKunde(Data.KundenNummer2, mKunde);


  // MS: 25.06.2019
  // Benötigt der aktuelle Kunde die Daten im Heristo-Format?
  if mKunde.Heristo then
  begin
    // Der aktuelle Kunde benötigt die Daten im Heristo-Format.
    // Für die Heristo-Prüfung vorbereiten
    FillChar(mTmpProbe, Sizeof(mTmpProbe), 0);
    for i := von to bis do
    begin
      if Data.PruefAuftrag[i].Art > 0 then
      begin
        // Die aktuellen Analyse-Nummer in die Analyse-Nummer des Prüfauftrages des temporären Probensatzes kopieren
        mTmpProbe.PruefAuftrag[i].Art := Data.PruefAuftrag[i].Art;
      end;
    end;

    // THeristoData.PruefeHeristoParameter prüft, ob alle für Parameter aller Analysen
    // der Probe die entsprechenden Heristo-Parameter hinterlegt sind.
    // Sind die Parameter der Analysen im Heristo-Format hinterlegt?
    if not THeristoData.PruefeHeristoParameter(mTmpProbe) then
    begin
      LadisMessage(Format('Kunde "%s" benötigt die PB-Daten im Heristo-Format.'
                          + #13#10 + 'Vorgang wird abgebrochen!', [Strip(mKunde.Firma)]));
      exit;
    end;
  end;

  ResetPruefauftragGedruckt;
  mFindlist:= TProbenAnalysenListe.Create;
  mWorkInProgressData := TWorkInProgressData.Create(nil);
  try
//    mWorkInProgressData.D_WorkInProgess(IntToStr(fPI64));
    ProbenAnalysenListe.SortPI_Ulfd;
    for i := von to bis
    do begin
      if Data.PruefAuftrag[i].Art > 0 then
      begin
        // Proben-Analyse aus Liste mit PI und ulfd suchen
        mFindlist.Clear;
        if ProbenAnalysenListe.FindAnalysePI_Ulfd(fPI64,i,mFindlist,true (* sorted*) )
        then begin
          // Sollte nur ein Daten-Satz vorhanden sein
          for j := 0 to mFindlist.Count - 1
          do begin
            if(mFindlist[j].FuerKunde <> Kubis)
            // Der Listen-Eintrag hat einen anderen Kunden
            // WIP-Eintrag mit der PI und Ulfd löschen
            then mWorkInProgressData.D_WorkInProgess(IntToStr(fPI64),i);
          end;//for
        end;//if

        ProbenAnalysenListe.SetzeKundeNr(fPI64,
                                         i, //ULfd
                                         mKunde.Nummer);
        ProbenAnalysenListe.SetzeKunde0(fPI64,
                                        i, //ULfd
                                        Kubis);

        Data.PruefAuftrag[i].FuerKunde := Kubis;
        ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, i] :=  '<' + Stri(Data.PruefAuftrag[i].FuerKunde + 1) + '>'; // MD 18.10.2012
      end;
    end;//for
  finally
    mWorkInProgressData.Free;
    mFindlist.Free;
  end;
end;

procedure TProbeEin.LagerraumChange(Sender: TObject);
var
  i, nr: integer;
  st: string;
begin
  nr := ValNr(Lagerraum.Text);
  if nr = 0 then
    exit;
  for i := 0 to LagerraumStl.Count - 1 do
    if ValNr(LagerraumStl[i]) = nr then
    begin
      st := LagerraumStl[i];
      LagerInfo1.Caption := GetStringAbschnitt(st, 1);
      LagerInfo2.Caption := GetStringAbschnitt(st, 2);
      break;
    end;
end;

procedure TProbeEin.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender, InArr), Key);
end;

procedure TProbeEin.Load;
var
  i, k, sn: integer;
  st: string;
  TeilAbschluss: boolean;
  Stl: TStringlist;
  Struktur: StrukturType;
  // PrSatz : PruefType;
  AnSatz: AnalyseType;
  Zusatz: ZusatztextType;
  MitSatz: ZugriffType;

  function GiveNuLab(nr: integer): string;
  var
    i: integer;
    AnSatz: AnalyseType;
  begin
    result := '';
    for i := 1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].Art > 0 then
        if Data.PruefAuftrag[i].NachuntersuchNr = nr then
        begin
          GetAnalyseart(Data.PruefAuftrag[i].Art, AnSatz);
          if Length(result) > 0 then
            result := result + ', ';
          result := result + Strip(AnSatz.Oberbegriff);
        end;
  end;

begin
  TraceEx('TProbeEin.Load --- Start', gTraceNummern);
  if fArchivMj = 0
  then begin
    LoadProbe(fSatzNr, Data);
  end
  else
  begin
    OpenArchiv(fArchivMj);
    LoadArProbe(fSatzNr, Data);
  end;
  TraceEx('TProbeEin.Load --- Ende', gTraceNummern);

  // MD 15.04.2013 Beginn
  for i := 1 to MaxPruefAuftrag do
    MarkedPAs[i] := 0;

  // MD 15.04.2013 Ende
  // auspacken
  Produkt.Text := Strip(Data.Produkt);
  Charge1.Text := Strip(Data.Charge1);
  Charge2.Text := Strip(Data.Charge2);
  Charge3.Text := Strip(Data.Charge3);
  EingangAm.Text := Datumstri(Data.ProbenEingang);
  SuchIndexOfBoxInt(EingangPer, Data.EingangPer);
  GetZugriff(Data.ErfassKz, MitSatz);
  ErfassKuerzel.Text := Stri(Data.ErfassKz) + ' ' + Strip(MitSatz.Kuerzel);
  SuchIndexOfBoxInt(Verpackung, Data.Verpackung);
  Anzahl.Text := Strip(Data.Anzahl);
  if Data.Sicherung = 0 then
    Data.Sicherung := Fix.FixData.VorgabeSicherung;
  SuchIndexOfBoxInt(Sicherung, Data.Sicherung);
  Probenentnahme.Text := Strip(Data.Probenentnahme);
  Siegelnummer.Text := Strip(Data.Siegelnummer);
  Temperatur.Text := Strip(Data.Temperatur);
  if Length(Temperatur.Text) = 0 then
    Temperatur.Text := Strip(Fix.FixData.VorgabeTemp);
  SuchIndexOfBoxInt(Lagerraum, Data.LagerraumKz);
  LagerraumChange(nil);
  st := Strip(Data.HerkunftslandKz);
  if Length(st) = 0 then
    Herkunftsland.ItemIndex := 0
  else
    SuchIndexOfBoxStr(Herkunftsland, st);
  if Herkunftsland.ItemIndex < 0 then
    Herkunftsland.ItemIndex := 0;
  ProbLagerZeit.Text := Stri(Data.ProbLagerZeit); // MD 01.12.2011
  // MS 15.03.2018 Beginn
  // MD 27.02.2013 Beginn
  // if (PBSprache.ItemIndex = -1)
  // then
  // begin
  // PBSprache.ItemIndex:= Data.PBSprache;
  // end;
  // MD 27.02.2013 Ende

  TraceEx('TProbeEin.Load --- istSpracheGesetzt --- Start', gTraceNummern);
  chbSprachePB.Checked[integer(TSprache.Deutsch)] := istSpracheGesetzt(Data.PBSpracheEx, TSprache.Deutsch);
  chbSprachePB.Checked[integer(TSprache.Englisch)] := istSpracheGesetzt(Data.PBSpracheEx, TSprache.Englisch);
  // MS 15.03.2018 Ende
  TraceEx('TProbeEin.Load --- istSpracheGesetzt --- Ende', gTraceNummern);

  if (not srcProbeEx.Dataset.FieldByName('PruefauftragGedrucktAm').IsNull)
  then SetPruefauftragGedruckt;

  // MD 13.06.2013 Beginn

//  if (Data.DruckKz and cPGS_DruckKz) = cPGS_DruckKz
  TryStrToInt64(getPI_Nr,fPI64);
  if TPerformanceInfoData.StaticCheckDruckPBS(fPI64)
  then pnlPGS.Color := clgreen
  else pnlPGS.Color := clRed;

  CheckPruefauftragDruckKz();

  if (Data.DruckKz and cEtikettDruckKz) = cEtikettDruckKz
  then pnEtikettlLabel.Color := clgreen
  else pnEtikettlLabel.Color := clRed;

  // MD 13.06.2013 Ende
  // MD 27.09.2013 Beginn
  if Data.Onhold = 1
  then cbOnHold.Checked := true
  else cbOnHold.Checked := false;

  if Data.Nachmuster = 1
  then cbNachmuster.Checked := true
  else cbNachmuster.Checked := false;
  // MD 27.09.2013 Ende
  Sichtpruefung.Text := Strip(Data.Sichtpruefung);
  if Length(Sichtpruefung.Text) = 0 then
    Sichtpruefung.Text := Strip(Fix.FixData.VorgabeSicht);
  IntTerminDatum.Text := Datumstri(Data.TerminDat);
  IntTerminZeit.Text := ZeitStri(Data.TerminZeit);
  IntFirma.Text := Strip(Data.IntFirma);

  st := Strip(Data.IntLandKz);
  if Length(st) = 0 then
    IntLand.ItemIndex := 0
  else
    SuchIndexOfBoxStr(IntLand, st);
  if IntLand.ItemIndex < 0 then
    IntLand.ItemIndex := 0;

  TraceEx('TProbeEin.Load --- Nachuntersuchung --- Start', gTraceNummern);
  for i := 1 to 10 do
  begin
    NuGrid.Cells[0, i] := Stri(i) + '.';
    // NuGrid.Cells[1,i]:=GiveNuLab(i);
    GetZusatz(izuNuAngefordert, Data.NachuntersuchTab[i].NachPer, Zusatz);
    if Data.NachuntersuchTab[i].NachPer = 0 then
      st := ''
    else
      st := Stri(Data.NachuntersuchTab[i].NachPer) + ' ' + Strip(Zusatz.TextD);
    NuGrid.Cells[1, i] := st;
    if Data.NachuntersuchTab[i].NachAm = 0 then
      st := ''
    else
      st := Datumstri(Data.NachuntersuchTab[i].NachAm);
    NuGrid.Cells[2, i] := st;
    if Data.NachuntersuchTab[i].NachWer = 0 then
      st := ''
    else
      st := Stri(Data.NachuntersuchTab[i].NachWer) + ' ' +
        Calls.GetMitarbeiterKuerzel(Data.NachuntersuchTab[i].NachWer);
    NuGrid.Cells[3, i] := st;
    if Data.NachuntersuchTab[i].TerminDat = 0 then
      st := ''
    else
      st := Datumstri(Data.NachuntersuchTab[i].TerminDat);
    NuGrid.Cells[4, i] := st;
    if Data.NachuntersuchTab[i].TerminZeit > 0 then
      st := ZeitStri(Data.NachuntersuchTab[i].TerminZeit)
    else
      st := '';
    NuGrid.Cells[5, i] := st;
  end;
  TraceEx('TProbeEin.Load --- Nachuntersuchung --- Ende', gTraceNummern);

  TraceEx('TProbeEin.Load --- WennDann --- Start', gTraceNummern);
  for i := 1 to 20 do
  begin
    WdGrid.Rows[i].Clear;
    WdGrid.Cells[0, i] := Stri(i) + '.';
    if Data.WennDannTab[i].Art > 0 then
    begin
      GetAnalyseart(Data.WennDannTab[i].Art, AnSatz);
      WdGrid.Cells[1, i] := Stri(Data.WennDannTab[i].WdGrp);
      WdGrid.Cells[2, i] := Stri(Data.WennDannTab[i].Art) + ' ' + Strip(AnSatz.Oberbegriff);
      WdGrid.Cells[3, i] := Datumstri(Data.WennDannTab[i].WdDat);
      WdGrid.Cells[4, i] := Stri(Data.WennDannTab[i].WdWer) + ' ' + GetMitarbeiterKuerzel(Data.WennDannTab[i].WdWer);
      if Data.WennDannTab[i].TerminDat > 0 then
        WdGrid.Cells[5, i] := Datumstri(Data.WennDannTab[i].TerminDat);
      if Data.WennDannTab[i].TerminZeit > 0 then
        WdGrid.Cells[6, i] := ZeitStri(Data.WennDannTab[i].TerminZeit);
    end;
  end;
  TraceEx('TProbeEin.Load --- WennDann --- Ende', gTraceNummern);

  IntAenderGrund.Text := Strip(Data.IntKopierGrund);

  Stl := TStringlist.create;
  GetStlFromBuffer(Data.Infos, Sizeof(Data.Infos), Stl);
  InfoMemo.Lines.Clear;
  InfoMemo.Lines.AddStrings(Stl);
  Stl.Free;
  Stl := TStringlist.create;
  GetStlFromBuffer(Data.PaBemerkung, Sizeof(Data.PaBemerkung), Stl);
  PaBemerkung.Lines.Clear;
  PaBemerkung.Lines.AddStrings(Stl);
  Stl.Free;

  if fArchivMj = 0 then // nur bei offenen Proben, nicht im Archiv neu bewerten
  begin
    TraceEx('TProbeEin.Load --- Gesamtergebnis neu aufbereiten --- Start',
      gTraceNummern);
    k := 0; // Gesamtergebnis neu aufbereiten, 4=nicht abschließbar
    for i := 1 to MaxPruefAuftrag do
      if (Data.PruefAuftrag[i].Art > 0) then
      begin
        case Data.PruefAuftrag[i].Status of
          0 .. 1:
            k := 4;
          2:
            if Data.PruefAuftrag[i].PruefErgebnis in [1 .. 3] then
              k := Max(k, Data.PruefAuftrag[i].PruefErgebnis);
          3:
            ;
        end;
        sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
        if sn = 0 then
          PbAnlegen(Data.PiDat, Data.PiLfd); // autom. vervollständigen
      end;
    if ((k = 4) and (Data.Gesamtergebnis <> 0)) or
      ((Data.Gesamtergebnis = 0) and (k < 4)) then
    begin
      if k = 4 then
        Data.Gesamtergebnis := 0;
      if (Data.Gesamtergebnis = 0) and (k < 4) then
        Data.Gesamtergebnis := k;
      // falls kein Prüfauftrag ex. ist es immer offen!
      if Data.Gesamtergebnis = 0 then
        Data.Abgeschlossen := 0;
      SaveProbe(fSatzNr,
                Data,
                ProbenAnalysenListe);
    end;
    TraceEx('TProbeEin.Load --- Gesamtergebnis neu aufbereiten --- Ende',
      gTraceNummern);
  end;

  if Data.Gesamtergebnis = 0 then
  begin
    ErgLabel.Caption := gx('2744:Status: offen');
    ErgLabel.ParentColor := true;
    Data.Abgeschlossen := 0; // kann niemals abgeschlossen sein ohne Ergebnis
  end
  else
    case Data.Gesamtergebnis of
      1:
        begin
          ErgLabel.Caption := gx('2745: entspricht ');
          ErgLabel.Color := $00D000; // clGreen;
        end;
      2:
        begin
          ErgLabel.Caption := gx('2746: entspricht ');
          ErgLabel.Color := $30F0F0; // clYellow
        end;
      3:
        begin
          ErgLabel.Caption := gx('2747: entspricht nicht ');
          ErgLabel.Color := $201040F0; // clRed;
        end;
    else
      begin
        ErgLabel.Caption := '';
        ErgLabel.ParentColor := true;
      end;
    end;

  ErgebnisGrid.RowCount := MaxPruefAuftrag + 1;
  TeilAbschluss := false;
  TraceEx('TProbeEin.Load --- AnalyseVz.SetQuickFlag(true) --- Start', gTraceNummern);
  AnalyseVz.SetQuickFlag(true);
  TraceEx('TProbeEin.Load --- AnalyseVz.SetQuickFlag(true) --- Ende', gTraceNummern);

  for i := 1 to MaxPruefAuftrag do
  begin
    ErgebnisAnzeigeZeile(i);
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      if Data.PruefAuftrag[i].Status = 2 // fertig+entschieden+gedruckt
      then
        TeilAbschluss := true; // alle Eingaben nicht mehr änderbar
      { sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
        if sn=0
        then
        begin
        PbAnlegen(Data.PiDat,Data.PiLfd);  // autom. vervollständigen
        sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
        end;
        fSeek(fPruef,sn);
        fRead(fPruef,PrSatz); }
    end;
  end;

  TraceEx('TProbeEin.Load --- AnalyseVz.SetQuickFlag(false) --- Start', gTraceNummern);
  AnalyseVz.SetQuickFlag(false);
  TraceEx('TProbeEin.Load --- AnalyseVz.SetQuickFlag(false) --- Ende', gTraceNummern);
  Produkt.ReadOnly := TeilAbschluss;
  Charge1.ReadOnly := TeilAbschluss;
  Charge2.ReadOnly := TeilAbschluss;
  Charge3.ReadOnly := TeilAbschluss;
  EingangAm.ReadOnly := TeilAbschluss;
  EingangPer.Enabled := not TeilAbschluss;
  // VerfallDatum.ReadOnly:=TeilAbschluss;
  Verpackung.Enabled := not TeilAbschluss;
  Anzahl.ReadOnly := TeilAbschluss;
  Sicherung.Enabled := not TeilAbschluss;
  Probenentnahme.ReadOnly := TeilAbschluss;
  Siegelnummer.ReadOnly := TeilAbschluss;
  Temperatur.Enabled := not TeilAbschluss;
  Herkunftsland.Enabled := (not TeilAbschluss) or
    (Length(Data.HerkunftslandKz) = 0);
  Sichtpruefung.ReadOnly := TeilAbschluss;

  TraceEx('TProbeEin.Load --- LoadStruktur --- Start', gTraceNummern);
  LoadStruktur(StrukturVz.ReadStr(Data.StrukturKey), Struktur);
  TraceEx('TProbeEin.Load --- LoadStruktur --- Ende', gTraceNummern);
  st := Strip(Struktur.Kuerzel);
  StrukturLabel.Caption := gx('2748:Bereich: ') + Calls.GetStrukturString
    (Struktur) + ' ' + st;
  AbschlussLabel.Visible := Data.Abgeschlossen > 0; // in rot anzeigen
end;

procedure TProbeEin.LockErrInfoFn(aErrInfo: TErrInfo);
var
  i: integer;
begin
  if Assigned(prpStapelAbschlussPB) then
  begin
    for i := 0 to aErrInfo.prpInfoTextList.Count - 1 do
      prpStapelAbschlussPB.addMessage(aErrInfo.prpInfoTextList[i],
        TInfoTyp.Fehler);
  end;
end;

function TProbeEin.MakePA_Label(aPA: Integer): string;
var
  s: string;
  mSuchListe: TProbenAnalysenListe;
  mProbenAnalysePtr: TProbenAnalyse;
  I: Integer;
  mKuSatz: KundenType;
  mKundNrListe: TStringList;
begin
  result := '';
  s := 'PA ' + IntToStr(aPA);

  // GetKunde(FaktuSatz.KuNr, KuSatz)
 // GetKunde(GetKuNrFuerAuftrag(PSatz.ULfd, Data), OrgKuSatz)
  mKundNrListe:= TStringList.Create;
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    mKundNrListe.Sorted := true;
    mKundNrListe.Duplicates := TDuplicates.dupIgnore;
    ProbenAnalysenListe.Sort_PA;
    if(ProbenAnalysenListe.FindPA(aPA,
                                  mSuchListe,
                                  true // sorted
                                  ))
    then begin
      for I := 0 to mSuchListe.Count - 1
      do mKundNrListe.Add(IntToStr(mSuchListe[i].KundeNr));

      if (mKundNrListe.Count > 1)
      then s := s + ' - Mehrere Kunden!'
      else
      begin
        mProbenAnalysePtr := TProbenAnalyse(mSuchListe[0]);
        GetKunde(GetKuNrFuerAuftrag(mProbenAnalysePtr.ULfd, Data), mKuSatz);
        s := s + ' - "' + Strip(mKuSatz.Firma) + '"';
      end;//if
    end;//if

    if fProbeManager.ProbeData.qrProbenAnalyse.Locate('PA',aPA, [])
    then begin
      if(fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('AngelegtAm').IsNull)
      then s := s + ' - Kein Datum gefunden!'
      else s := s + ' - ' + FormatDateTime('dd.mm.yyyy',fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('AngelegtAm').AsDateTime);
    end
    else s := s + ' - ' + FormatDateTime('dd.mm.yyyy',now);

    result := s;
  finally
    mSuchListe.Free;
    mKundNrListe.Free;
  end;
end;

procedure TProbeEin.mehrereAnalysenhinzufgen1Click(Sender: TObject);
var
  i, Control: integer;
  am, d: TTag;
  GridAus: TGridAuswahl;
  hProbe: ProbenType;
  hAnSatz: AnalyseType;
  mAnalysartenList: TStringlist;
  mPruefAuftrag: PPruefAuftrag;
  mAnzahlNeu: integer;
  mPI64: Int64;
  mMerkProbenSatz: ProbenType;
begin
  mMerkProbenSatz := Data;
  mAnzahlNeu := 0;
  mAnalysartenList := TStringlist.create;
  try
    am := DatumVali(Datum);
    Clear(hProbe, Sizeof(hProbe));
    TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
    repeat
      // jetzt die Analysenarten abfragen
      Application.CreateForm(TGridAuswahl, GridAus);
      try
        GridAus.Init(Calls.GetStrukturStringAusKey(Data.StrukturKey));
        GridAus.Vorbelegen(hProbe, hProbe);
        GridAus.ShowModal;
        GridAus.Auslesen(hProbe);
        // alle gewünschten Analysenarten sind eingetragen
      finally
        GridAus.Free;
      end;

      for i := 1 to MaxPruefAuftrag do
      begin
        if (hProbe.PruefAuftrag[i].Art > 0) then
        begin
          if Assigned(FUniLabSql) and not checkAnalyseCSM(mPI64,
            hProbe.PruefAuftrag[i].Art) then
            exit;

          Inc(mAnzahlNeu);
        end;
      end;

      // Benötigt der aktuelle Kunde die Daten im Heristo-Format?
      if KuSatz.Heristo then
      begin
        // Der aktuelle Kunde benötigt die Daten im Heristo-Format.
        // THeristoData.PruefeHeristoParameter prüft, ob alle für Parameter aller Analysen
        // der Probe die entsprechenden Heristo-Parameter hinterlegt sind.
        // Sind die Parameter der Analysen im Heristo-Format hinterlegt?
        if not THeristoData.PruefeHeristoParameter(hProbe) then
        begin
          LadisMessage
            (Format('Kunde "%s" benötigt die PB-Daten im Heristo-Format.' +
            #13#10 + 'Vorgang wird abgebrochen!', [Strip(KuSatz.Firma)]));
          exit;
        end;
      end;

      if KuSatz.ExportToExcel then
      begin
        // Apisol
        if KuSatz.Nummer = 20358
        then PruefApisolParameter(hProbe);
      end;

      WinClr(gx('5457:Prüfaufträge ergänzen'));
      WinSet(sx1(gx('5458:%1 Analysen sollen hinzugefügt werden.'),Stri(mAnzahlNeu)));

      if (fArchivMj > 0)
      then WinSet(gx('5459:Der Abschluss der Probe wird gleichzeitig wieder aufgehoben.'));

      WinSet(gx('5460:Sollen die neuen Prüfaufträge jetzt eingetragen werden?'));
      WinShowIcon(1, 3, Control);

      { TODO : ResetPruefauftragGedruckt? }
      if (mAnzahlNeu > 0)
      then ResetPruefauftragGedruckt;

      if (Control = 0) then
      begin
        if fArchivMj > 0 then
        begin
          { TODO -cDoppelte Proben : MovePiArchivToLfd }
          // einmal komplett ummodeln und neues snr+ArchivMJ merken
          // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
          // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
          if not (TReturnCheck.StaticCheck(MovePiArchivToLfd(Data.PiDat,
                                                             Data.PiLfd,
                                                             fSatzNr,
                                                             fArchivMj,
                                                             SaveArProbeMitCheck)))
          then begin
            Data := mMerkProbenSatz;
            exit;
          end;//if

          LoadProbe(fSatzNr, Data); // aus dem neuen Datenspeicher holen
          // trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' wurde wieder geöffnet, '+Stri(j)+' Analysen hinzugefügt.');
        end;

        for i := 1 to MaxPruefAuftrag do
        begin
          if (hProbe.PruefAuftrag[i].Art = 0)
          then continue;

          mPruefAuftrag := SucheFreienPruefauftrag(Data);
          if not Assigned(mPruefAuftrag) then
          begin
            LadisMessage([Format('Es können maximal %d Analysen',[MaxPruefAuftrag]), 'in die Probe aufgenommen werden!']);
            break;
          end;
          //
          Clear(mPruefAuftrag^, Sizeof(mPruefAuftrag^));
          mPruefAuftrag^.Art := hProbe.PruefAuftrag[i].Art;

          GetAnalyseart(mPruefAuftrag^.Art, hAnSatz);
          mAnalysartenList.AddObject(IntToStr(mPruefAuftrag^.ULfd),NeueAnalyseZeile(mPruefAuftrag^.Art));

          // Vorläufiger Wert
          // Wird weiter unten nochmal geprüft und evtl. geändert.
          // Siehe "TProbenTermin.StaticEvalLetztenTermin"
          mPruefAuftrag^.TerminDat := TKalenderData.KalkTermin(hAnSatz.Nummer,
                                                               FHeute,
                                                               Data.TerminDat,
                                                               TProbenTermin.StaticErmittleTerminTage(self.getStandardTerminTage));

          mPruefAuftrag^.TerminZeit := ZeitVali(IntTerminZeit.Text);
        end; // for

        TProbenTermin.StaticEvalLetztenTermin(Data);
        SaveButtonClick(Sender); // speichert und legt Prüfdatensätze an
        InitProbenAnalysen(KuSatz);
        AddAuftraege(mAnalysartenList);
        exit;
      end; // if
    until false;
  finally
    for i := 0 to mAnalysartenList.Count - 1 do
    begin
      if Assigned(mAnalysartenList.Objects[i]) then
        mAnalysartenList.Objects[i].Free;
    end;
    mAnalysartenList.Free;
  end;

  PostMessage(Handle, cProbeGridRefresh, 0, 0);
end;

procedure TProbeEin.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Control: integer;
begin
  IMerkeKeyDown(Sender, Key, Shift);
  KeyinControl(GetInArt(Sender, InArr), Control);
  if (Control = 11) and ((Sender = WdGrid) or (Sender = NuGrid)) then
    Control := 0;
  if Control > 0 then
  begin
    Key := 0;
    Checkinput(Sender, Control);
  end;
end;

procedure TProbeEin.MibiRefDatumExit(Sender: TObject);
begin
  // XF 11.06.2017
  if DatumVali(MibiRefDatum.Text) = 0 then
    MibiRefDatum.Text := Datum;
  if DatumTest(MibiRefDatum.Text) = 0 then
    MibiRefDatum.Text := Datum;
end;

procedure TProbeEin.mmPIPA_BemerkungMouseEnter(Sender: TObject);
begin
  if not mtPA.IsEmpty
  then begin
    mtPA.Edit;
    mmPIPA_Bemerkung.SetFocus;
 end;//if
end;

procedure TProbeEin.mmPIPA_BemerkungMouseLeave(Sender: TObject);
begin
  if mtPA.State in [dsInsert,dsEdit]
  then mtPA.Post;
end;

procedure TProbeEin.mnKorrekturClick(Sender: TObject);
var
  mPruefEinzel: TPruefEinzel;
begin
  // Diese Routine ist zur Korrektur des Probensatzes bzw. des aktuellen Prüfsatzes bestimmt.
  // Flag wird in Methode "VermerkeKorrekturPruefsatzClick" gesetzt,
  // die an verschiedene Click-Events von "TPruefEinzel" gehängt wird. (Siehe unten)
  fKorrekturVermerkt := false;
  if (ErgebnisGrid.Row < 0) then
  begin
    LadisMessage('Keine Zeile ausgewählt!');
    exit;
  end;

  if (ErgebnisGrid.Row >= 0) and (Data.PruefAuftrag[ErgebnisGrid.Row].Art <= 0)
  then
  begin
    LadisMessage('In der ausgewählten Zeile ist keine Analyse!');
    exit;
  end;

  // Den Original-Zustand des Probensatzes merken.
  fOrgProbenSatz := Data;
  // Prüfsatz laden.
  if fArchivMj > 0 then
  begin
    fPruefSatzNr := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd,ErgebnisGrid.Row));
    fSeek(fArPruef, fPruefSatzNr);
    fRead(fArPruef, fPruefSatz);
  end
  else
  begin
    fPruefSatzNr := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd,  ErgebnisGrid.Row));
    fSeek(fPruef, fPruefSatzNr);
    fRead(fPruef, fPruefSatz);
  end;

  // Fenster für Korrektur-Vorgaben öffnen.
  // Dort werden Vorgaben gesetzt, mit denen das Ergebnis-Fenster geöffnet wird.
  fKorrektur := TKorrektur.CreateEx(nil, Data, ErgebnisGrid.Row);
  try
    if (fKorrektur.ShowModal = mrOk) then
    begin
      // Den Korrektursatz in den aktuellen Proben-Satz kopieren.
      // Um Änderungen im Ergebnis-Formular machen zu können, müssen evt. Felder im Proben- bzw. im Prüf-Satz geändert werden.
      // Deswegen hier den Proben-Satz speichern.
      Data := fKorrektur.Probe;
      if fArchivMj > 0 then
        SaveArProbe(fSatzNr,
                    Data,
                    ProbenAnalysenListe)
      else
        SaveProbe(fSatzNr,
                  Data,
                  ProbenAnalysenListe);

      // Hier den Prüf-Satz speichern.
      if fArchivMj > 0 then
      begin
        fPruefSatz.Status := Data.PruefAuftrag[ErgebnisGrid.Row].Status;
        fSeek(fArPruef, fPruefSatzNr);
        fWrite(fArPruef, fPruefSatz);
      end
      else
      begin
        fPruefSatz.Status := Data.PruefAuftrag[ErgebnisGrid.Row].Status;
        fSeek(fPruef, fPruefSatzNr);
        fWrite(fPruef, fPruefSatz);
      end;

      // Ergebnis-Fenster öffnen
      // Speicherfreigabe ist nicht nötig, da dieser beim Schliessen des Fensters freigegeben wird. (Action = caFree)
      mPruefEinzel := TPruefEinzel.create(nil);
      mPruefEinzel.ArchivMj := fArchivMj;
      mPruefEinzel.ULfd := ErgebnisGrid.Row;
      mPruefEinzel.Data := Data;
      mPruefEinzel.PSatz := fPruefSatz;
      mPruefEinzel.ParentHandle := self.Handle;
      mPruefEinzel.Run(false);
      mPruefEinzel.Abgeschlossen := false;
      mPruefEinzel.ErfassGroup.Enabled := true;
      mPruefEinzel.ArchivMj := 0;
      mPruefEinzel.Visible := false;
      // Hier die Zuweisung der Event-Handler
      mPruefEinzel.SaveButton.OnClick := VermerkeKorrekturPruefsatzClick;
      mPruefEinzel.OkButton.OnClick := VermerkeKorrekturPruefsatzClick;
      mPruefEinzel.PruefberichtSofortdruck.OnClick := VermerkeKorrekturPruefsatzClick;
      mPruefEinzel.ErrButton.OnClick := PruefEinzelAbbruchButtonClick;
      mPruefEinzel.OnCloseQuery := PruefEinzelFormCloseQuery;
      mPruefEinzel.ShowModal;
    end;
  finally
    fKorrektur.Free;
  end;
  Load;
end;

procedure TProbeEin.mtPABeforeInsert(DataSet: TDataSet);
begin
  raise EStill.create;
end;

procedure TProbeEin.mtPANewRecord(DataSet: TDataSet);
begin
  DataSet['PI'] := fPI64;
end;

procedure TProbeEin.Nachuntersuchungzuordnen1Click(Sender: TObject);
var
  i, von, bis, Kubis: integer;
  st: string;
begin
  if Calls.CheckZugriffT(104) = false then
  begin
    Load;
    Merk := Data;
    exit;
  end;
  // MD 23.01.2012 Beginn
  if KuSatz.Sperrflag = 1 // 1=gesperrter Kunde -> Keine Nachuntersuchung ?
  then
  begin
    WinClr(gx('5376:Probe für gesperrten Kunden'));
    WinSet(sx1(gx('5377:Der Kunde %1 ist z.Zt. gesperrt.'),
      Strip(KuSatz.KKuerzel)));
    WinSet(gx('5461:Soll die Erfassung dennoch durchgeführt werden ?'));
    WinShowIcon(3, 3, i);
    if i <> 0 then
    begin
      Close;
      exit;
    end;
  end;
  // MD 23.01.2012 Ende
  Kubis := 0;
  for i := 1 to 10 do
    if Data.NachuntersuchTab[i].NachAm > 0 then
      Kubis := i;
  st := Strip(InputBox(gx('2934:Nachuntersuchung zuordnen'),
    gx('2935:Welcher Nachuntersuchung 0-') + Stri(Kubis) +
    gx('2936: zuordnen ?'), ''));
  if Length(st) = 0 then
    exit;
  Kubis := ValNr(st);
  if (Kubis < 0) or (Kubis > 5) then
    exit;
  if (Kubis > 0) and (Data.NachuntersuchTab[Kubis].NachAm = 0) then
    exit;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis > MaxPruefAuftrag then
    bis := MaxPruefAuftrag;
  for i := von to bis do
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      Data.PruefAuftrag[i].NachuntersuchNr := Kubis;
      ErgebnisGrid.Cells[cGridErgebnis_NachuntersuchNr, i] :=
        Stri(Data.PruefAuftrag[i].NachuntersuchNr); // MD 30.08.2012
    end;
end;

procedure TProbeEin.NameLabel0ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: boolean);
begin
  PopUpKunr := 0;
  if Sender = NameLabel0 then
    PopUpKunr := 1;
  if Sender = NameLabel1 then
    PopUpKunr := 2;
  if Sender = NameLabel2 then
    PopUpKunr := 3;
  Handled := false;
end;

procedure TProbeEin.NameLabel0DblClick(Sender: TObject);
begin
  if Sender = NameLabel0
  then KundenEingabe(Data.KundenNummer0);

  if Sender = NameLabel1
  then KundenEingabe(Data.KundenNummer1);

  if Sender = NameLabel2
  then KundenEingabe(Data.KundenNummer2);
end;

procedure TProbeEin.NetSubErrInfoFn(aNetSub: TNetSub);
begin
  if Assigned(prpStapelAbschlussPB) then
    prpStapelAbschlussPB.addMessage(aNetSub.InfoListe.Text, TInfoTyp.Fehler);
end;

function TProbeEin.NeueAnalyseZeile(aArt: integer): TStringlist;
begin
  result := TStringlist.create;
  result.Values['Art'] := IntToStr(aArt);
end;

procedure TProbeEin.NeuPanrButtonClick(Sender: TObject);
var
  i, von, bis, nr, sn, KuNr: integer;
  PSatz: PruefType;
  mPiKey: string;
  mEvalData: TEvalData;
begin
  if Data.Abgeschlossen = 1 then
  begin
    ZurInfo(gx('2833:Diese Probe ist bereits abgeschlossen !'));
    exit;
  end;
  if CheckZugriffT(69) = false then
  begin
    Load;
    Merk := Data;
    exit;
  end;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  nr := 0;
  for i := 1 to MaxPruefAuftrag do
    if (Data.PruefAuftrag[i].Art > 0) and (i >= von) and (i <= bis) then
    begin
      sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      if sn > 0 then
      begin
        fSeek(fPruef, sn);
        fRead(fPruef, PSatz);
        if PSatz.PaNr > 0 then
          nr := PSatz.PaNr;
      end;
    end;
  if nr > 0 then
  begin
    WinClr(sx1(gx('2835:%1-Nummer verändern ?'), cxPA));
    WinSet(sx2(gx('2836:Die %1-Nr. %2 ist bereits eingetragen.'), cxPA,Stri(nr)));
    WinSet(gx('2838:Soll dieser Datensatz wirklich geändert werden ?'));
    WinShowIcon(3, 3, i);
    if i <> 0 then
      exit;
  end;
  nr := VerbrauchePaNr;
  if nr = 0 then
  begin
    WinClr(gx('2839:kein Zugriff auf PA-Nummer'));
    WinSet(gx('2840:Es kann z.Zt. keine PA-Nummer ermittelt werden.'));
    WinSet(gx('2841:Wahrscheinlich befindet sich ein anderer PC in den Systemstammdaten.'));
    WinShowIcon(0, 2, i);
    exit;
  end;

  KuNr := Data.KundenNummer0;

  if Data.PruefAuftrag[von].FuerKunde = 1 then
    KuNr := Data.KundenNummer1;

  if Data.PruefAuftrag[von].FuerKunde = 2 then
    KuNr := Data.KundenNummer2;

  FaktuAnlegen(nr, KuNr, Data.PiDat);
  // bei Mehrfachkunden nur für den 1.Kunden anlegen
  PbAnlegen(Data.PiDat, Data.PiLfd); // als ex. Datensatz garantieren
  for i := 1 to MaxPruefAuftrag
  do begin
    if (Data.PruefAuftrag[i].Art > 0) and (i >= von) and (i <= bis)
    then begin
      sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      if (sn > 0)
      then begin
        fSeek(fPruef, sn);
        fRead(fPruef, PSatz);
        PSatz.PaNr := nr;
        fSeek(fPruef, sn);
        fWrite(fPruef, PSatz);
        Data.PruefAuftrag[i].PaNr := nr;
        ProbenAnalysenListe.SetzePA(fPI64, PSatz.ULfd, nr);
        ProbenAnalysenListe.SetzePIPA_Bemerkung(fPI64, PSatz.ULfd, '');

        if Assigned(FUniLabSql) then
        begin
          mPiKey := GetPiKey(PSatz.PiDat, PSatz.PiLfd);
          FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey, PSatz.ULfd),PSatz.PaNr);
        end;//if
      end;//if
    end; //if
  end;//for
  ResetPruefauftragGedruckt;
  SaveProbe(fSatzNr,
            Data,
            ProbenAnalysenListe);
  Merk := Data;
  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData:= TEvalData.Create;
  mEvalData.Probe.LadisProbe := Data;
  mEvalData.MessageWin := Handle;
  // Sendet die Daten "mEvalData" für die Synchronisation der DB
  PostMessage(Application.MainFormHandle,
              cOnEvalDB_Call,
              integer(mEvalData),
              Integer(cEvalDataFreeMem));
  DoMemTablePA;
  Load;
end;

procedure TProbeEin.NMR_Import(var aPrSatz: PruefType; aSnr, aFileNr: integer);
begin
  { TODO -cNMR : TProbeEin.NMR_Import -- Einschalten }
  // if TNMR_Data.NMR_PruefenEx(Vali(prpPI_Nr),aPrSatz) then
  if fNMRdata.NMR_Pruefen(prpPI_Nr, aPrSatz) then
  begin
    fSeek(aFileNr, aSnr);
    fWrite(aFileNr, aPrSatz);
  end;
end;

procedure TProbeEin.NoInfoForm(var Msg: TMessage);
begin
  tmProbenCheck.Enabled := false;
  fNoInfoForm := true;
end;

procedure TProbeEin.NuAm1DblClick(Sender: TObject);
begin
  (Sender as TEdit).Text := Datum;
end;

procedure TProbeEin.NuGridDblClick(Sender: TObject);
var
  i, j, k, Y, wer, wie, Control: integer;
  am, Termin, d: TTag;
  Zeit: TTime;
  st: string;
  KorrFlag: boolean;
  Stl: TStringlist;
  NuEingabe: TProbeNuEingabe;
  GridAus: TGridAuswahl;
  hProbe: ProbenType;
  hAnSatz: AnalyseType;
  mAnalysartenList: TStringlist;
  mKuSatz: KundenType;
  mMerkProbenSatz: ProbenType;
begin
  mMerkProbenSatz := Data;
  mAnalysartenList := TStringlist.create;
  try
    Y := NuGrid.Row;
    wie := Data.NachuntersuchTab[Y].NachPer;
    wer := Data.NachuntersuchTab[Y].NachWer;
    am := Data.NachuntersuchTab[Y].NachAm;
    Termin := Data.NachuntersuchTab[Y].TerminDat;
    Zeit := Data.NachuntersuchTab[Y].TerminZeit;
    KorrFlag := wie > 0;
    if am = 0 then
      am := DatumVali(Datum);
    if Termin = 0 then
    begin
      Termin := TKalenderData.KalkTermin(0, am, am, cStandardTerminTage);
    end;
    Clear(hProbe, Sizeof(hProbe));
    repeat
      Application.CreateForm(TProbeNuEingabe, NuEingabe);
      NuEingabe.Label1.Caption := sx1(gx('5454:Nachuntersuchung zu %1'),
                                      cxPI + GetPiKey(Data.PiDat, Data.PiLfd));
      NuEingabe.AngefordertPer.Items.Clear;
      NuEingabe.AngefordertPer.Items.Add('-auswählen-');
      Stl := TStringlist.create;
      GetZusatzStl(izuNuAngefordert, Stl, true);
      NuEingabe.AngefordertPer.Items.AddStrings(Stl);
      Stl.Free;

      SuchIndexOfBoxInt(NuEingabe.AngefordertPer, wie);
      if am > 0 then
        st := Datumstri(am)
      else
        st := '';
      NuEingabe.AngefordertAm.Text := st;
      if Termin > 0 then
        st := Datumstri(Termin)
      else
        st := '';
      NuEingabe.TerminDat.Text := st;
      if Zeit > 0 then
        st := ZeitStri(Zeit)
      else
        st := '';
      NuEingabe.TerminZeit.Text := st;
      NuEingabe.ActiveControl := NuEingabe.AngefordertPer;
      NuEingabe.ShowModal;
      wie := NuEingabe.Ergebnis;
      if wie > 0 then
      begin
        am := DatumVali(FormDatum(NuEingabe.AngefordertAm.Text));
        Termin := DatumVali(FormDatum(NuEingabe.TerminDat.Text));
        Zeit := ZeitVali(NuEingabe.TerminZeit.Text);
        // wie:=ValNr(NuEingabe.AngefordertPer.Text); s.o.
      end;
      NuEingabe.Free;
      if wie = -1 then
        exit; // nicht eintragen, Abbruch
      if wie > 0 then // erster Teil ist eingegeben
      begin
        // jetzt die Analysenarten abfragen
        GridAus := TGridAuswahl.create(Application);
        try
          GridAus.Init(Calls.GetStrukturStringAusKey(Data.StrukturKey));
          GridAus.Vorbelegen(hProbe, Data);
          GridAus.ShowModal;
          GridAus.Auslesen(hProbe);
          // alle gewünschten Analysenarten sind eingetragen
          // MS 03.01.2018 >>>
          if not isMengeOk(Valr(Anzahl.Text), getBenoetigeMenge(Data)) then
            exit;
          // <<< MS 03.01.2018
        finally
          GridAus.Free;
        end;

        j := 0;
        for i := 1 to MaxPruefAuftrag do
          if hProbe.PruefAuftrag[i].Art > 0 then
          begin
            { for k:=1 to MaxPruefAuftrag do
              if hProbe.PruefAuftrag[i].Art=Data.PruefAuftrag[k].Art
              then hProbe.PruefAuftrag[i].Art:=0; }
            if hProbe.PruefAuftrag[i].Art > 0 then
              j := j + 1;
          end;

        if (j > 0) or KorrFlag then
        // mindestens eine neue Analysenart dabei oder Korrektur der Stammdaten
        begin
          WinClr('Nachuntersuchung');
          WinSet(Stri(j) + ' Analysen sollen hinzugefügt werden.');
          WinSet('Soll die eingegebene Nachuntersuchung jetzt eingetragen werden ?');
          WinShowIcon(1, 3, Control);
          if Control = 0 then
          begin
            if fArchivMj > 0 then // zunächst diese PI in lfd. verschieben
            begin
              Data.DruckKz := ((Data.DruckKz and cEtikettDruckKz) and $07);
              // MD 19.06.2013 Alle Kennzeichen außer "Label gedruckt" zurücksetzen
              { TODO -cDoppelte Proben : MovePiArchivToLfd }
              // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
              // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
              if not (TReturnCheck.StaticCheck(MovePiArchivToLfd(Data.PiDat,
                                                                 Data.PiLfd,
                                                                 fSatzNr,
                                                                 fArchivMj,
                                                                 SaveArProbeMitCheck)))
              then begin
                Data := mMerkProbenSatz;
                exit;
              end;//if
//              if (MovePiArchivToLfd(Data.PiDat,
//                                    Data.PiLfd,
//                                    fSatzNr,
//                                    fArchivMj,
//                                    SaveArProbeMitCheck) <> retOk)
//              then // einmal komplett ummodeln und neues snr+ArchivMJ merken
//              begin
//                LadisMessage(Format('PI "%s"' + #13#10 +
//                            'Es ist ein Problem beim Eintragen der NU aufgetreten!' + #13#10 +
//                            cMeldenBeiIT, [GetPiKey(Data.PiDat, Data.PiLfd)]));
//                exit;
//              end;
              LoadProbe(fSatzNr, Data); // aus dem neuen Datenspeicher holen
              // trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' wurde wieder geöffnet, '+Stri(j)+' Analysen hinzugefügt.');
            end;
            if wer = 0 then
            begin
              wer := Zugriff.Nummer;
              if wer < 0 then
                wer := 1; // das bin ich selbst
            end;
            for k := 1 to MaxPruefAuftrag do
              if hProbe.PruefAuftrag[k].Art > 0 then
              begin
                j := 0;
                for i := 1 to MaxPruefAuftrag do
                  if Data.PruefAuftrag[i].Art = 0 then
                  begin
                    j := i;
                    break;
                  end;
                if j > 0 then
                begin
                  Clear(Data.PruefAuftrag[j], Sizeof(Data.PruefAuftrag[j]));
                  Data.PruefAuftrag[j].Art := hProbe.PruefAuftrag[k].Art;
                  mAnalysartenList.AddObject(IntToStr(j),
                                             NeueAnalyseZeile(hProbe.PruefAuftrag[k].Art));
                  Data.PruefAuftrag[j].NachuntersuchNr := Y;
                  Data.PruefAuftrag[j].TerminDat := Termin;
                  Data.PruefAuftrag[j].TerminZeit := Zeit;
                  GetAnalyseart(Data.PruefAuftrag[j].Art, hAnSatz);
                  // Data.PruefAuftrag[j].TerminDat :=
                  // TKalenderData.KalkIntTermin(am,TKalenderData.KalkTerminTage(Data.PruefAuftrag[j].Art,am,getStandardTerminTage(termin - am)))
                  Data.PruefAuftrag[j].TerminDat :=
                    TKalenderData.KalkTermin(Data.PruefAuftrag[j].Art,
                                             FHeute,
                                             Termin, TProbenTermin.StaticErmittleTerminTage
                                             (self.getStandardTerminTage));
                  GetKunde(GetKuNrFuerAuftrag(j, Data), mKuSatz);
                  InitProbenAnalysen(mKuSatz);
                end;
              end;

            Data.NachuntersuchTab[Y].NachPer := wie;
            Data.NachuntersuchTab[Y].NachWer := wer;
            Data.NachuntersuchTab[Y].NachAm := am;
            Data.NachuntersuchTab[Y].TerminDat := Termin;
            Data.NachuntersuchTab[Y].TerminZeit := Zeit;
            // MD 19.06.2013 Alle Kennzeichen außer "Label gedruckt" zurücksetzen
            Data.DruckKz := ((Data.DruckKz and cEtikettDruckKz) and $07);
            SaveButtonClick(Sender);

            if (fArchivMj > 0)
            then // SaveButtonClick wurde nicht ausgeführt.
                 // Prognose auf jeden Fall ausführen.
                 TPrognose.StaticDoPrognose(Data,
                                            Zugriff.Nummer,
                                            false // Kein Protokoll
                                            );

            AddAuftraege(mAnalysartenList);
            exit;
          end;
        end;
      end;
    until false;
  finally
    for i := 0 to mAnalysartenList.Count - 1 do
    begin
      if Assigned(mAnalysartenList.Objects[i]) then
        mAnalysartenList.Objects[i].Free;
    end;
    mAnalysartenList.Free;
  end;
end;

procedure TProbeEin.OnAfterExit(var Msg: TMessage);
begin
  if Data.PBSpracheEx = 0 then
  begin
    btnWieKunde.Click;
    // ActiveControl := chbSprachePB;
    // raise Exception.Create('Sprache für Prüfbericht muss gesetzt werden!');
  end;

  if fArchivMj > 0 then
    SaveArProbe(fSatzNr,
                Data,
                ProbenAnalysenListe)
  else
    SaveProbe(fSatzNr,
              Data,
              ProbenAnalysenListe);
end;

procedure TProbeEin.OnAftershow(var Msg: TMessage);
var
  j: TfrxBarcodeType;
  i, k: integer;
  mBarCodeName: string;
begin
  cmbBarCode.Items.Clear;
  for j := Low(TfrxBarcodeType) to High(TfrxBarcodeType) do
    cmbBarCode.Items.Add(GetEnumName(TypeInfo(TfrxBarcodeType), ord(j)));

  for i := 0 to frxReport1.ComponentCount - 1 do
  begin
    if (frxReport1.Components[i] is TfrxBarCodeView) then
    begin
      k := -1;

      TKonfigData.StaticLadeBarCodePC(SysInfo.Computername,
                                      TBarcodeDruckTyp.Etikett,
                                      mBarCodeName,
                                      fBarCodeID);

      if (fBarCodeID > 0) then
        k := cmbBarCode.Items.IndexOf(Trim(mBarCodeName));

      if (k < 0) then
        k := cmbBarCode.Items.IndexOf(GetEnumName(TypeInfo(TfrxBarcodeType),
                                      ord(TfrxBarCodeView(frxReport1.Components[i]).BarType)));

      if (k > -1) then
        cmbBarCode.ItemIndex := k;

      break;
    end; // if
  end; // for

  TProbeDelThread.StaticExecuteLock.Acquire;
  try
    if(fProbeManager.ProbeData.qrProbeEx.IsEmpty)
    then begin
      fProbeManager.ProbeData.qrProbeEx.Insert;
      fProbeManager.ProbeData.qrProbeEx.Post;
      fProbeManager.ProbeData.qrProbeEx.Edit;
    end;
  finally
    TProbeDelThread.StaticExecuteLock.Release;
  end;

  cmbBarCodeExit(nil);
  PruefeProbenbezeichnungen();
end;

procedure TProbeEin.onBeforePostProbeEx(aDataset: TDataset);
var
  mProbe: TProbe;
begin
  mProbe:= TProbe.Create;
  try
    mProbe.LadisProbe := Data;
//    srcProbeEx.DataSet['KundenNummer0'] := Data.KundenNummer0;
//    srcProbeEx.DataSet['KundenNummer1'] := Data.KundenNummer1;
//    srcProbeEx.DataSet['KundenNummer2'] := Data.KundenNummer2;
//    srcProbeEx.DataSet['KopieNr'] := Data.KopieNr;
//    srcProbeEx.DataSet['StrukturKey'] := Strip(Data.StrukturKey);
//    srcProbeEx.DataSet['Gesamtergebnis'] := Data.Gesamtergebnis;
//    srcProbeEx.DataSet['VorlaeufigKz'] := Data.VorlaeufigKz;
//    srcProbeEx.DataSet['PVDat'] := TConvertDatum.StaticPrepDateIntForDB(Data.PVDat);
//    srcProbeEx.DataSet['TerminDat'] := TConvertDatum.StaticPrepDateIntForDB(Data.TerminDat);
//    srcProbeEx.DataSet['VerfallDat'] := TConvertDatum.StaticPrepDateIntForDB(Data.VerfallDat);
//    srcProbeEx.DataSet['ProbenEingang'] := TConvertDatum.StaticPrepDateIntForDB(Data.ProbenEingang);
//    srcProbeEx.DataSet['TerminZeit'] := ZeitStri(Data.TerminZeit);
//    srcProbeEx.DataSet['PVLfd'] := Data.PVLfd;
//    srcProbeEx.DataSet['ErfassKz'] := Data.ErfassKz;
//    srcProbeEx.DataSet['EingangPer'] := Data.EingangPer;
//    srcProbeEx.DataSet['Verpackung'] := Data.Verpackung;
//    srcProbeEx.DataSet['Anzahl'] := Strip(Data.Anzahl);
//    srcProbeEx.DataSet['Temperatur'] := Strip(Data.Temperatur);
//    srcProbeEx.DataSet['Sichtpruefung'] := Strip(Data.Sichtpruefung);
//    srcProbeEx.DataSet['Infos'] := mProbe.GetInfo;
//    srcProbeEx.DataSet['Produkt'] := Strip(Data.Produkt);
//    srcProbeEx.DataSet['Charge1'] := Strip(Data.Charge1);
//    srcProbeEx.DataSet['Charge2'] := Strip(Data.Charge2);
//    srcProbeEx.DataSet['Charge3'] := Strip(Data.Charge3);
//    srcProbeEx.DataSet['Probenentnahme'] := Strip(Data.Probenentnahme);
//    srcProbeEx.DataSet['IntFirma'] := Strip(Data.IntFirma);
//    srcProbeEx.DataSet['IntLandKz'] := Strip(Data.IntLandKz);
//    srcProbeEx.DataSet['LagerraumKz'] := Data.LagerraumKz;
//    srcProbeEx.DataSet['HerkunftslandKz'] := Strip(Data.HerkunftslandKz);
//    srcProbeEx.DataSet['IntKopierGrund'] := Strip(Data.IntKopierGrund);
//    srcProbeEx.DataSet['PaBemerkung'] := mProbe.GetPA_Bemerkung;
//    srcProbeEx.DataSet['Historie'] := mProbe.GetHistorie;
//    srcProbeEx.DataSet['VersenderLand'] := Strip(Data.VersenderLandKz);
//    srcProbeEx.DataSet['Sicherung'] := Data.Sicherung;
//    srcProbeEx.DataSet['Siegelnummer'] := Strip(Data.Siegelnummer);
//    srcProbeEx.DataSet['Probenlagerzeit'] := Data.ProbLagerZeit;

          fProbeManager.SpeicherProbeEx(  getPI_Nr
                                         ,now
                                         ,ZugriffKomplettName
                                         ,Strip(Data.Charge3) //aProduktbezeichnung3
                                         ,srcProbeEx.DataSet.FieldByName('HoneytraceBatch').AsString
                                         ,srcProbeEx.DataSet.FieldByName('PruefauftragGedrucktAm').AsDateTime
                                         ,TConvertDatum.StaticIntDateToDateTime(Data.PIDat)
                                         ,Data.PILfd
                                         ,Data.KundenNummer0
                                         ,Data.KundenNummer1
                                         ,Data.KundenNummer2
                                         ,Data.KopieNr
                                         ,Strip(Data.StrukturKey)
                                         ,Data.Abgeschlossen
                                         ,Data.Gesamtergebnis
                                         ,Data.VorlaeufigKz
                                         ,TConvertDatum.StaticIntDateToDateTime(Data.PVDat)
                                         ,TConvertDatum.StaticIntDateToDateTime(Data.TerminDat)
                                         ,ZeitStri(Data.TerminZeit)
                                         ,Data.PVLfd
                                         ,Data.ErfassKz
                                         ,TConvertDatum.StaticIntDateToDateTime(Data.ProbenEingang)
                                         ,TConvertDatum.StaticIntDateToDateTime(Data.VerfallDat)
                                         ,Data.EingangPer
                                         ,Data.Verpackung
                                         ,Strip(Data.Anzahl)
                                         ,Strip(Data.Temperatur)
                                         ,Strip(Data.Sichtpruefung)
                                         ,mProbe.GetInfo
                                         ,Strip(Data.Produkt)
                                         ,Strip(Data.Charge1)
                                         ,Strip(Data.Charge2)
                                         ,Strip(Data.Charge3)
                                         ,Strip(Data.Probenentnahme)
                                         ,Strip(Data.IntFirma)
                                         ,Strip(Data.IntLandKz)
                                         ,Data.LagerraumKz
                                         ,Strip(Data.HerkunftslandKz)
                                         ,Strip(Data.IntKopierGrund)
                                         ,mProbe.GetPA_Bemerkung
                                         ,mProbe.GetHistorie
                                         ,Strip(Data.VersenderLandKz)
                                         ,Data.Sicherung
                                         ,Strip(Data.Siegelnummer)
                                         ,Data.ProbLagerZeit);

  finally
    mProbe.Free;
  end;
end;

procedure TProbeEin.OnCheckHoneytrace(var Msg: TMessage);
var
  mHoneytraceMessagePtr: THoneytraceMessage;
begin
//  cmbHoneytraceModus.Visible :=  (fKundeEx.isHoneytrace(KuSatz.Nummer) in [htmCreateProduction, htmCreateTest])
//                               or(THoneytraceModus(srcProbeEx.DataSet.FieldByName('HoneytraceModus').AsInteger) in [htmCreateProduction, htmCreateTest]);

  mHoneytraceMessagePtr := THoneytraceMessage(Msg.WParam);
  try
    if not (mHoneytraceMessagePtr.HoneytraceModus in [htmNoCreate, htmCreateProduction, htmCreateTest])
    then raise ELadisException.Create('TProbeEin.OnCheckHoneytrace'+#13#10+'Honeytrace-Modus ist ungültig!');

    grpHoneytrace.Visible := (mHoneytraceMessagePtr.HoneytraceModus in [htmCreateProduction,htmCreateTest]);

    if not grpHoneytrace.Visible
    then ErgebnisGrid.ColWidths[cGridErgebnis_Honeytrace] := -1
    else ErgebnisGrid.ColWidths[cGridErgebnis_Honeytrace] := 20;

    CheckAllHoneytrace(mHoneytraceMessagePtr.HoneytraceModus,
                       mHoneytraceMessagePtr.Force);
  finally
    mHoneytraceMessagePtr.Free;
  end;
end;

procedure TProbeEin.OnCsvExport(var Msg: TMessage);
var
  mKundeNr: integer;
  mKundePI: TStringlist;
begin
  mKundePI := TStringlist(Pointer(Msg.LParam));
  if (mKundePI.Values['PI'] = getPI_Nr) then
  begin
    TryStrToInt(mKundePI.Values['KundeNr'], mKundeNr);
    CheckKundeToCsvList(mKundeNr).AddRange(TExportParameterList(Pointer(Msg.WParam)).ToArray);
  end;
end;

procedure TProbeEin.OnExportForNevisExcel(var Msg: TMessage);
var
  mPara: TStringlist;
begin
  mPara := TStringlist.create;
  try
    try
      // MS 17.03.2020
      // In mPara wird die Stringliste aus Message-WParam kopiert.
      // Die Werte der Liste betreffen den Export der PB-Daten nach Excel.
      mPara.AddStrings(TStringListEx(Pointer(Msg.WParam)));
      if InSendMessage
      then ReplyMessage(1);
    except
      raise Exception.create('Fehler in "TProbeEin.OnExportForNevisExcel"' +
                             #13#10 + 'Msg.WParam scheint nicht vom Typ TStringlist zu sein!' +
                             #13#10 + cMeldenBeiIT);
    end;

    TExportToExcelNevis.StaticAddToNevisExcelExportListe(Vali(prpPI_Nr),
                                                         Strip(Data.Charge1),
                                                         Strip(Data.Charge2),
                                                         mPara,
                                                         fKundenToExcelPB,
                                                         fPruefSatz, Handle);
  finally
    mPara.Free;
  end;
end;

procedure TProbeEin.OnHeristo_DataReceived(var Msg: TMessage);
begin
  if (Assigned(F_Heristo)) and (Msg.LParam = StrToInt(prpPI_Nr)) then
  begin
    F_Heristo.AddtoImpListe(TAnHeristo(Pointer(Msg.WParam)))
  end;
end;

procedure TProbeEin.OnHoneytraceErzeugen(var Msg: TMessage);
var
  mHoneytraceMessagePtr: THoneytraceMessage;
begin
  mHoneytraceMessagePtr:= THoneytraceMessage(Msg.WParam);
  try
  ProbenAnalysenListe.SetzeHoneytrace(fPI64,
                                      mHoneytraceMessagePtr.Ulfd,
                                      mHoneytraceMessagePtr.HoneytraceModus,
                                      mHoneytraceMessagePtr.Force
                                      );
  finally
    mHoneytraceMessagePtr.Free;
  end;

end;

procedure TProbeEin.OnHoneytraceStatusAll(var Msg: TMessage);
var
  mHoneytraceMessagePtr: THoneytraceMessage;
begin
  mHoneytraceMessagePtr:= THoneytraceMessage(Msg.WParam);
  try
    CheckAllHoneytrace(mHoneytraceMessagePtr.HoneytraceModus,
                       mHoneytraceMessagePtr.Force);
  finally
    mHoneytraceMessagePtr.Free;
  end;
end;

procedure TProbeEin.onNewRecordProbeEx(aDataset: TDataset);
begin
  aDataset['AngelegtVon'] := Calls.ZugriffKomplettName;
  aDataset['AngelegtAm'] := now;
  aDataSet['Produktbezeichnung3'] := Charge3.Text;
  aDataSet['PI'] := getPI_Nr;
end;

procedure TProbeEin.OnPB_DataReceived(var Msg: TMessage);
var
  mData: TStrings;
  mResults: TStringlist;
  i: integer;
  s: string;
begin
  s := PChar(Msg.LParam);
  if (Assigned(FPI_XML_Data)) and (s = prpPI_Nr) then
  begin
    mData := TStrings(Pointer(Msg.WParam));
    i := mData.IndexOf('ResultsParameter');
    if i > -1 then
      mResults := TStringlist(mData.Objects[i])
    else
      mResults := nil;
    FPI_XML_Data.AddPB( mData.Values['PI'], mData.Values['Produkt'],
                        mData.Values['Description1'], mData.Values['Description2'],
                        mData.Values['RcvDatum'], mData.Values['RcvVia'],
                        mData.Values['RcvTemperatur'], mData.Values['RcvStored'],
                        mData.Values['RcvPackaging'], mData.Values['RcvQuantity'],
                        mData.Values['RcvSeal'], mData.Values['KundeNr'], mData.Values['Name'],
                        mData.Values['Adresse1'], mData.Values['Adresse2'],
                        mData.Values['Strasse'], mData.Values['Plz'], mData.Values['Stadt'],
                        mData.Values['Email'], mData.Values['FTP_Versand'], mData.Values['Fax'],
                        mData.Values['PB_ID'], mData.Values['PB_Datum'], mData.Values['Nummer'],
                        mData.Values['KorrNr'], mData.Values['PA_Nummer'],
                        mData.Values['ClientOrder'], mData.Values['Interpretation'],
                        mData.Values['Scientist'], mData.Values['XmlPath'],
                        mData.Values['XmlPathKunde'], mData.Values['AnalyseID'],
                        mData.Values['AnalyseLangID'], mData.Values['AnalyseBeschreibung'],
                        mData.Values['AnalyseKurzText'], mData.Values['AnalyseStart'],
                        mData.Values['AnalyseEnde'], mResults);
  end;
end;

procedure TProbeEin.OnPB_Fehler(var Msg: TMessage);
begin
  if (PChar(Msg.LParam) = prpPI_Nr) then
    F_PB_PruefenInXML.AddStrings(TStrings(Pointer(Msg.WParam)));
end;

procedure TProbeEin.OnPollenCsvExport(var Msg: TMessage);
var
  mKundeNr: integer;
  mKundePI: TStringlist;
begin
  mKundePI := TStringlist(Pointer(Msg.LParam));
  if (mKundePI.Values['PI'] = getPI_Nr) then
  begin
    TryStrToInt(mKundePI.Values['KundeNr'], mKundeNr);
    CheckKundeToPollenCsvList(mKundeNr)
      .AddRange(TExportParameterList(Pointer(Msg.WParam)).ToArray);
  end;
end;

procedure TProbeEin.OnProbeGridRefresh(var Msg: TMessage);
begin
  ErgebnisGrid.Refresh;
end;

procedure TProbeEin.OnProbenAnalyseSetPB(var Msg: TMessage);
var
  mMessageDataPtr: TStringlist;
  mPi, mPB: int64;
  mUlfd, mVersion: integer;
begin
  mMessageDataPtr := TStringlist(Msg.WParam);
  try
    TryStrToInt64(mMessageDataPtr.Values['PI'], mPI);
    TryStrToInt(mMessageDataPtr.Values['Ulfd'], mUlfd);
    TryStrToInt64(mMessageDataPtr.Values['PB'], mPB);
    TryStrToInt(mMessageDataPtr.Values['Version'], mVersion);
    ProbenAnalysenListe.SetzePB(mPI, mUlfd, mPB);
    ProbenAnalysenListe.SetzeVersion(mPI, mUlfd, mVersion);
  finally
    mMessageDataPtr.Free;
  end;
end;

procedure TProbeEin.OnSammelHoneytrace(var Msg: TMessage);
var
  mHoneytraceMessagePtr: THoneytraceMessage;
  mSuchList: TProbenAnalysenListe;
  mIndex: Integer;
  mProbenAnalysePtr: TProbenAnalyse;
begin
  mSuchList:= TProbenAnalysenListe.Create;
  try
    mHoneytraceMessagePtr := THoneytraceMessage(Msg.WParam);
    // Daten nur einmal in die Liste aufnehmen
    if not fHoneytraceSammelList.FindAnalysePI_Ulfd(mHoneytraceMessagePtr.PI,
                                                    mHoneytraceMessagePtr.Ulfd,
                                                    mSuchList)
    then begin
      mIndex := fHoneytraceSammelList.AddProbenAnalyse(IntToStr(mHoneytraceMessagePtr.PI),
                                                       mHoneytraceMessagePtr.Ulfd,
                                                       mHoneytraceMessagePtr.KundeNr,
                                                       Data.PruefAuftrag[mHoneytraceMessagePtr.Ulfd]);

      mProbenAnalysePtr := TProbenAnalyse(fHoneytraceSammelList[mIndex]);
      mProbenAnalysePtr.HoneytraceJsonName := mHoneytraceMessagePtr.JsonDateiname;
      mProbenAnalysePtr.HontraceJsonData := mHoneytraceMessagePtr.JsonData;
    end;//if
//        then mProbeData.I_Honeytrace(mProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
//                                     fJsonData.Text,
//                                     ExtractFilePath(fDateiname),
//                                     ExtractFileName(fDateiname)
//                                     );
//        I_Honeytrace(aFK_ProbenAnalyse: Integer; const aHoneytraceJson, aDateiPfad, aJsonName: string): Integer;
  finally
    mSuchList.Free;
    mHoneytraceMessagePtr.Free;
  end;
end;

procedure TProbeEin.PaabschließenClick(Sender: TObject);
var
  i, j, k, h, sn, LfdNr, NeuSnr: integer;
  b: boolean;
  Prg: TProbeEin;
  nData: ProbenType;
  PrSatz, hPrSatz: PruefType;
  AnSatz: AnalyseType;
begin
  if CheckZugriff(109) = false then
  begin
    ZurInfo(gx('2805:Für diese Funktion haben Sie keine Berechtigung.'));
    Load;
    Merk := Data;
    exit;
  end;

  SaveButtonClick(Sender);
  ProbPiVz.SetQuickFlag(true); // 16.12.2013 versuchen, Leck abzudichten
  ProbPiVz.Lock; // exclusiven Zugriff sichern
  LfdNr := Data.PiLfd;
  repeat
    LfdNr := LfdNr + 1;
    NeuSnr := ProbPiVz.ReadStr(GetPiKey(Data.PiDat, LfdNr));
    // freie Stelle suchen
  until (NeuSnr = 0) or (LfdNr = 9999);
  nData := Data;
  nData.PiLfd := LfdNr;
  InsertIntegerSatz(fProben, nData.KundenNummer0, NeuSnr);
  // belegt neuen Speicher, liefert NeuSnr
  ProbPiVz.InsertStrTemp(GetPiKey(nData.PiDat, LfdNr), NeuSnr);
  // ab 16.12.2013 als temporären Insert
  ProbPiVz.Save; // 16.12.2013 speichern
  ProbPiVz.UnLock; // und freigeben
  ProbPiVz.SetQuickFlag(false);
  // 16.12.2013 Ende Korrekturen zum Leck abdichten

  ProbenVz.InsertStr(GetProbenKey(nData.KundenNummer0, nData.PiDat,
    LfdNr), NeuSnr);
  if nData.KundenNummer1 > 0 then
    ProbenVz.InsertStr(GetProbenKey(nData.KundenNummer1, nData.PiDat,
      LfdNr), NeuSnr);
  if nData.KundenNummer2 > 0 then
    ProbenVz.InsertStr(GetProbenKey(nData.KundenNummer2, nData.PiDat,
      LfdNr), NeuSnr);
  Blank(nData.Charge1, Sizeof(nData.Charge1));
  Blank(nData.Charge2, Sizeof(nData.Charge2));
  Blank(nData.Charge3, Sizeof(nData.Charge3));
  if Sender = WeitereSerieButton then
  begin // neu ab 28.01.2006 lt. Fr. Richards
    for i := 1 to MaxPruefAuftrag do
    begin
      j := nData.PruefAuftrag[i].Art;
      Clear(nData.PruefAuftrag[i], Sizeof(nData.PruefAuftrag[i]));
      nData.PruefAuftrag[i].Art := j;
    end;
  end
  else
  begin
    Clear(nData.PruefAuftrag, Sizeof(nData.PruefAuftrag));
  end;
  SaveProbe(NeuSnr,
            nData,
            ProbenAnalysenListe);
  PbAnlegen(nData.PiDat, nData.PiLfd);
  for i := 1 to MaxPruefAuftrag do
    if nData.PruefAuftrag[i].Art > 0 then
    begin
      sn := PruefVZ.ReadStr(GetPruefKey(nData.PiDat, nData.PiLfd, i));
      if sn > 0 then
      begin
        fSeek(fPruef, sn);
        fRead(fPruef, PrSatz);
        SetStr(ErgebnisGrid.Cells[cGridErgebnis_PaNr, i], PrSatz.KundenAuftrag,
          Sizeof(PrSatz.KundenAuftrag));
        GetAnalyseart(nData.PruefAuftrag[i].Art, AnSatz);
        b := false;
        for k := 1 to MaxPruefItems do
          if AnSatz.Teil[k].FixListeNr > 0 then
            b := true;
        if b then // die Schwermetalle usw. auch mit übernehmen
        begin
          j := 0;
          for k := 1 to MaxPruefAuftrag do
            if nData.PruefAuftrag[i].Art = Data.PruefAuftrag[k].Art then
              j := k;
          if j > 0 then
          begin
            h := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));
            if h > 0 then
            begin
              fSeek(fPruef, h);
              fRead(fPruef, hPrSatz);
              for k := 1 to MaxPruefItems do
                PrSatz.Messwert[k].VarListItem := hPrSatz.Messwert[k]
                  .VarListItem;
            end;
          end;
        end;
        // MD 01.11.2011 Beginn
        // bei einer neuen Probe aus der Serie den Unterauftranehmer vorbelegen
        if (PrSatz.Unterauftrag = 1) and (PrSatz.UnterauftragWer = 0) then
        begin
          Unterauftragnehmer_ermitteln(PrSatz, Data.KundenNummer0,
            AnSatz.Nummer);
        end
        else
        begin
          if AnSatz.Unterauftrag = 1 then
          begin
            PrSatz.Unterauftrag := 1;
            Unterauftragnehmer_ermitteln(PrSatz, Data.KundenNummer0,
              AnSatz.Nummer);
          end;
        end;
        // MD 01.11.2011 Ende
        // MS 13.02.2018 >>>
        // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
        // if Assigned(FUniLabSql) then
        // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,PrSatz.Analyseart,PrSatz,false)
        // else
        // <<< MS 13.02.2018
        GetBestGrenzen(PrSatz.Analyseart, PrSatz, false); // MD 23.05.2012
        fSeek(fPruef, sn);
        fWrite(fPruef, PrSatz);
      end;
    end;
  ActJob(NetJobNr, self);

  Application.CreateForm(TProbeEin, Prg);
  Prg.MitNebenfenster := false;
  Prg.Run(nData.KundenNummer0,
          nData.PiDat,
          nData.
          PiLfd,
          fArchivMj,
          false // aProbenBegleitscheinScanned1
          );
  // mit Hauptkunde aufrufen
end;

procedure TProbeEin.PageControl1Change(Sender: TObject);
var
  i: integer;
  // s: string;
  // MD 23.01.2012
begin
  if PageControl1.ActivePage = TabBemerkung then
  begin
    grdPA.Enabled := not mtPA.IsEmpty;
  end;

  if PageControl1.ActivePage = TabErgebnis then
  begin
    SaveButtonClick(nil);
    // ZurInfo('zwischengespeichert');
  end;
  if PageControl1.ActivePage = TabNachuntersuchung then
  begin
    // MD 23.01.2012 Beginn
    if KuSatz.Sperrflag = 1 // 1=gesperrter Kunde -> Keine Nachuntersuchung
    then begin
      WinClr(gx('5376:Probe für gesperrten Kunden'));
      WinSet(sx1(gx('5377:Der Kunde %1 ist z.Zt. gesperrt.'),
        Strip(KuSatz.KKuerzel)));
      WinSet(gx('5461:Soll die Erfassung dennoch durchgeführt werden ?'));
      WinShowIcon(3, 3, i);
      if i <> 0 then
      begin
        Close;
        exit;
      end;
    end;//if
    // MD 23.01.2012 Ende
    if (MerkVereinbarungHwnd = 0) and MitNebenfenster and Vereinbarungen1.Enabled
    then
      Vereinbarungen1Click(nil); // neu ab 06.06.06
  end;
end;

procedure TProbeEin.PaNrVergeben(var PaStl: TStringlist);
var
  i, j, k, m, z, nr, mx, sn, knr, VerbrauchbarePaNr: integer;
  ok, NeuFlag, MerkFlag: boolean;
  MerkArr: array [1 .. 50] of integer;
  FaSatz: FaktuType;
  PrSatz: PruefType;
  parr: array [1 .. MaxPruefAuftrag] of integer; // Array von Nummern
  ms: TMemorystream;
  // Der Index des ersten Prüfauftrages ohne PA
  mKeinPA_Index: integer;
begin
  mKeinPA_Index := -1;

  if PaStl <> nil then
    PaStl.Clear;
  // hier die aktuelle PA-Nummer dieses Kunden für "heute" suchen.
  // eine PA-Nr wird für max. 1 Tag, dann aber für alle PBs dieses Kunden vergeben.
  // eine PA-Nr für Nachuntersuchungen (z.B. nä.Tag) wird extra vergeben
  if Data.Abgeschlossen = 0 then
    PbAnlegen(Data.PiDat, Data.PiLfd); // autom. vervollständigen
  for k := 0 to 2 do
  begin
    case k of
      1:
        knr := Data.KundenNummer1;
      2:
        knr := Data.KundenNummer2;
    else
      knr := Data.KundenNummer0;
    end;
    if knr > 0 then
    begin
      Clear(parr, Sizeof(parr));

      for i := 1 to MaxPruefAuftrag do
        parr[i] := -1; // alle auf ungültig setzen

      m := 0;
      NeuFlag := false;
      for i := 1 to MaxPruefAuftrag do
      begin
        if (Data.PruefAuftrag[i].Art > 0) and
          (Data.PruefAuftrag[i].FuerKunde = k) then
        begin
          if ((mKeinPA_Index = -1) and (Data.PruefAuftrag[i].PaNr <= 0)) then
            mKeinPA_Index := i;

          PrSatz.PaNr := Data.PruefAuftrag[i].PaNr;
          //
          if (PrSatz.PaNr < 0) or (PrSatz.Status = 3) then // außen vor lassen
          else
          begin
            if PrSatz.PaNr > 0 then
            begin // Pa-Nr schon eingetragen, muss gedruckt werden
              parr[i] := PrSatz.PaNr;
              ok := false;
              for j := 1 to m do
              begin
                if MerkArr[j] = PrSatz.PaNr then
                  ok := true;
              end;
              if ok = false then
              begin
                m := m + 1;
                MerkArr[m] := PrSatz.PaNr;
              end;
            end
            else
            begin
              parr[i] := 0; // muss belegt werden
              if Data.Abgeschlossen = 0 then
                NeuFlag := true; // nur bei lfd.Proben neu belegen
            end;
          end;
          //
          // XF...15.11.2019
          // AuditTracePSatz(PrSatz);
          // Ende XF...15.11.2019
          //
        end;
      end;
      //
      if NeuFlag then // eine PA-Nr muss eingetragen werden
      begin
        VerbrauchbarePaNr := 0;
        for i := 1 to m do
        begin
          sn := FaktuVz.ReadInt(MerkArr[i]);
          // ist eine von den bekannten Pa noch frei?
          if sn > 0 then
          begin
            fSeek(fFaktu, sn);
            fRead(fFaktu, FaSatz);
            if (FaSatz.KuNr = knr) and // Eintrag für diesen Kunden
              (FaSatz.PiDat = Data.PiDat) and // nur am selben Tag möglich
              (FaSatz.FaktuDat = 0) and
            // noch erweiterbar, kann hier hinzufügen
              (FaSatz.Erweiterbar = 0) // ES 22.11.11 noch erweiterbar
            then
            begin
              VerbrauchbarePaNr := FaSatz.PaNr;
            end; // if
          end; // if
        end; // for

        if VerbrauchbarePaNr = 0 then
        begin
          if (mKeinPA_Index = -1) then
          begin
            ms := TMemorystream.create;
            FaktuVz.GetSatznrListe(ms);
            z := 0;
            mx := ms.Size div 4;
            for i := mx - 1 downto 0 do
            begin
              ms.Position := i * 4;
              ms.Read(sn, 4);
              fSeek(fFaktu, sn);
              fRead(fFaktu, FaSatz);
              if (FaSatz.KuNr = knr) and // Eintrag für diesen Kunden
                (FaSatz.PiDat = Data.PiDat) and // nur am selben Tag möglich
                (FaSatz.FaktuDat = 0) and
              // noch erweiterbar, kann hier hinzufügen
                (FaSatz.Erweiterbar = 0) // ES 22.11.11 noch erweiterbar
              then
              begin
                VerbrauchbarePaNr := FaSatz.PaNr;
                m := m + 1;
                MerkArr[m] := VerbrauchbarePaNr; // muss auch gedruckt werden
                z := 0;
              end
              else if FaSatz.PiDat < Data.PiDat then
              begin
                if FaSatz.PaDat >= Data.PiDat // erstellt am... vergleichen
                then
                  z := 0;
                z := z + 1;
                // ergänzt 20.12.2006, WDs und NUs können alte PAs erzeugen
                if z > 40 // min. 40 alte PAs gefunden= alle Nachberechnungen erl.
                then
                  break; // es gibt keine verbrauchbare PaNr von heute
              end
              else
                z := 0; // Zähler wieder auf 0
            end;
            ms.Free;
          end; // for
        end;
        // falls bereits etwas für diesen Tag gedruckt wurde und erweiterbar ist,
        // dann steht die PaNr in nr und läßt sich bei allen offenen Punkten eintragen.
        if VerbrauchbarePaNr = 0 then
        // keine Nummer gefunden, jetzt neue anlegen
        begin
          nr := VerbrauchePaNr; // holt eindeutige PAnr
          if nr = 0 then
          begin
            WinClr(sx1(gx('2753:kein Zugriff auf %1-Nummer'), cxPA));
            WinSet(sx1
              (gx('2754:Es kann z.Zt. keine %1-Nummer ermittelt werden.'), cxPA)
              );
            WinSet(gx(
              '2755:Wahrscheinlich befindet sich ein anderer PC in den Systemstammdaten.')
              );
            WinShowIcon(0, 2, i);
          end
          else
          begin
            FaktuAnlegen(nr, knr, Data.PiDat);
            // neuen Datensatz anlegen für Kunde/Datum/PaNr
            m := m + 1;
            MerkArr[m] := nr; // muss auch gedruckt werden
            VerbrauchbarePaNr := nr;
          end;
        end;
        if VerbrauchbarePaNr > 0 then
        begin
          MerkFlag := false;
          for i := 1 to MaxPruefAuftrag do
            if (Data.PruefAuftrag[i].Art > 0) and (parr[i] = 0) then
            // bei allen neuen Posten jetzt die neue Panr eintragen
            begin
              if Data.Abgeschlossen = 1 then
                sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
              else
                sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
              if sn > 0 then
              begin
                if fArchivMj > 0 then
                begin
                  fSeek(fArPruef, sn);
                  fRead(fArPruef, PrSatz);
                end
                else
                begin
                  fSeek(fPruef, sn);
                  fRead(fPruef, PrSatz);
                end;
                if PrSatz.PaNr = 0 then
                begin
                  PrSatz.PaNr := VerbrauchbarePaNr;
                  // Nummer nun fest einschreiben
                  if fArchivMj > 0 then
                  begin
                    fSeek(fArPruef, sn);
                    fWrite(fArPruef, PrSatz);
                  end
                  else
                  begin
                    fSeek(fPruef, sn);
                    fWrite(fPruef, PrSatz);
                    //
                    // XF...15.11.2019
                    AuditTracePSatz(PrSatz);
                    // Ende XF...15.11.2019
                    //
                  end;
                end;
              end;
              Data.PruefAuftrag[i].PaNr := VerbrauchbarePaNr;
              // 2011 auch hier eintragen
              MerkFlag := true;
            end;
          // trace('Die PaNr='+Stri(VerbrauchbarePaNr)+' wurde eingetragen.');
          if MerkFlag then
          begin
            if fArchivMj = 0 then
              SaveProbe(fSatzNr,
                        Data,
                        ProbenAnalysenListe);
          end;
        end;
      end;
      if PaStl <> nil then // falls Rückgabe der PaNummern gewünscht
        for i := 1 to m do
          PaStl.Add(Stri(MerkArr[i]));
    end;
  end;
end;

procedure TProbeEin.PANummerabschliessen1Click(Sender: TObject);
var
  j, PaNr, nr: integer;
  FaSatz: FaktuType;
begin
  if Calls.CheckZugriffT(101) = false then
    exit;
  PaNr := 0;
  j := ErgebnisGrid.Row;
  if (j > 0) and (j < MaxPruefAuftrag) then
    PaNr := Data.PruefAuftrag[j].PaNr;
  if PaNr = 0 then
  begin
    ZurInfo('PA-Nr ist 0!');
    exit;
  end;

  nr := FaktuVz.ReadInt(PaNr);
  if nr = 0 then // nur um Fehler vorzubeugen
  begin
    ZurInfo(sx1(gx('2961:Die PA-Nr. %1 ist nicht in der Kartei vorhanden.'),
      Stri(PaNr))); // Doppelte Nutzung eines Textstrings
    exit;
  end;
  if NetLock(fFaktu, nr, NetJobNr) then
  begin
    ReadDatenSatz(fFaktu, nr, FaSatz);
    FaSatz.Erweiterbar := 1; // nicht mehr erweitern
    WriteDatenSatz(fFaktu, nr, FaSatz);
    NetUnLock(fFaktu, nr, NetJobNr);
    ZurInfo(gx
      ('5653:Alle weiteren Prüfaufträge erhalten auch heute eine andere PA-Nummer.')
      );
    // MD 16.08.2012 Beginn
    // Auftragsbestätigung per PDFmailer drucken
    AuftragsbestaetigungPDFStill(self);
    // MD 16.08.2012 Ende
  end;
end;

procedure TProbeEin.PANummerndern1Click(Sender: TObject);
var
  i, nr, k, von, bis, sn, KuNr, Control: integer;
  b: boolean;
  mPiKey, st: string;
  PSatz: PruefType;
  FaSatz: FaktuType;
  JaNein: string;
  mEvalData: TEvalData;
begin
  if (Data.Abgeschlossen = 1) and (Zugriff.Nummer <> 995) // XF 03.03.2015
  then
  begin
    ZurInfo(gx('2850:Diese Probe ist bereits abgeschlossen !'));
    exit;
  end;
  // XF 03.03.2015 Beginn
  if (Data.Abgeschlossen = 1) and (Zugriff.Nummer = 995) then
  begin
    JaNein := InputBox('ABGESCHLOSSENE PROBE!!!', 'Ooops... sind Sie sicher, die PA-Nummer zu ändern?', 'Nein');
    JaNein := LowerCase(Strip(JaNein));
    if (JaNein <> 'ja') then
      exit;
  end;
  // XF 03.03.2015 Ende
  if Calls.CheckZugriffT(105) = false then
    exit;

  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis > MaxPruefAuftrag then
    bis := MaxPruefAuftrag;
  KuNr := 0;
  b := false;
  for i := von to bis do
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      k := GetKuNrFuerAuftrag(i, Data);
      if KuNr = 0
      then KuNr := k; // 1. Kundeneintrag suchen

      if KuNr <> k
      then b := true; // anderer Kunde im Eintrag? ->fehlerhaft
    end;

  if KuNr = 0
  then exit; // nur Blödsinn

  if b then
  begin
    WinClr(gx('2851:Fehler bei mehrfachen Kunden'));
    WinSet(gx('2852:Das Setzen einer PA-Nummer funktioniert bei gesplitteten Aufträgen'));
    WinSet(gx('2853:nur innerhalb eines Kunden. Einen Bereich für einen Kunden auswählen'));
    WinSet(gx('2854:und dann diese Funktion erneut anwählen!'));
    WinShowIcon(0, 2, Control);
    exit;
  end;

  st := Strip(InputBox(gx('2855:PA-Nummer ändern'),
              gx('2856:Welche PA-Nummer soll eingetragen werden ?'), ''));

  if Length(st) = 0
  then exit;

  nr := ValNr(st);
  if nr = 0 then
    sn := 0
  else
    sn := FaktuVz.ReadInt(nr);

  if sn > 0 then
  begin
    fSeek(fFaktu, sn);
    fRead(fFaktu, FaSatz);
    if FaSatz.KuNr <> KuNr then
    begin
      ZurInfo(sx2
        (gx('2857:Die PA-Nr. %1 ist dem Kunden mit der Nr. %2 zugeordnet.'),
        Stri(nr), Stri(FaSatz.KuNr)));
      exit;
    end;
    if FaSatz.PiDat <> Data.PiDat then
    begin
      ZurInfo(gx('2858:Achtung! Das Datum zur PA-Nr. ') + Stri(nr) +
                 gx('2859: ist ') + Datumstri(FaSatz.PiDat) + gx('2860:, nicht ') +
                 Datumstri(Data.PiDat) + ' !');
    end;
  end
  else if nr > 0
  then FaktuAnlegen(nr, KuNr, Data.PiDat);

  // Speicher wird in TMain.OnEvalDB_Call freigegeben.
  mEvalData := TEvalData.create;
  try
    for i := 1 to MaxPruefAuftrag
    do begin
      if (Data.PruefAuftrag[i].Art > 0) and (i >= von) and (i <= bis) then
      begin
        // sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
        if (Data.Abgeschlossen = 1) then
          sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
        else
          sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
        if sn > 0 then
        begin
          if (Data.Abgeschlossen = 1)
          then begin
            fSeek(fArPruef, sn);
            fRead(fArPruef, PSatz);
            PSatz.PaNr := nr;
            fSeek(fArPruef, sn);
            fWrite(fArPruef, PSatz);
            Data.PruefAuftrag[i].PaNr := nr;
            if Assigned(FUniLabSql) then
            begin
              mPiKey := GetPiKey(PSatz.PiDat, PSatz.PiLfd);
              FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey, PSatz.ULfd),PSatz.PaNr);
            end;
          end
          else begin
            fSeek(fPruef, sn);
            fRead(fPruef, PSatz);
            PSatz.PaNr := nr;
            fSeek(fPruef, sn);
            fWrite(fPruef, PSatz);
            Data.PruefAuftrag[i].PaNr := nr;
            if Assigned(FUniLabSql) then
            begin
              mPiKey := GetPiKey(PSatz.PiDat, PSatz.PiLfd);
              FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey, PSatz.ULfd),PSatz.PaNr);
            end;
          end;//if

          ProbenAnalysenListe.SetzePA(fPI64, PSatz.ULfd, nr);
          ProbenAnalysenListe.SetzePIPA_Bemerkung(fPI64, PSatz.ULfd, '');
          TEvalDB.AddPruefsatz(PSatz,
                               mEvalData.PruefListe,
                               TAktion.akKeine,
                               Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)));
        end;
      end;//if
    end;//for

    ResetPruefauftragGedruckt;

    if (mEvalData.PruefListe.Count > 0) then
    begin
      mEvalData.Probe.LadisProbe := Data;
      mEvalData.MessageWin := Handle;
      PostMessage(Application.MainFormHandle,
                  cOnEvalDB_Call,
                  integer(mEvalData),
                  integer(cEvalDataFreeMem));
    end; // if
  except
    on E:Exception
    do begin
      mEvalData.Free;
      raise ELadisException.Create('TProbeEin.PANummerndern1Click'+#13#10+E.Message);
    end;
  end;

  // SaveProbe(snr,Data);
  if (Data.Abgeschlossen = 1)
  then SaveArProbe(fSatzNr,
                   Data,
                   ProbenAnalysenListe)
  else SaveProbe(fSatzNr,
                 Data,
                 ProbenAnalysenListe);

  DoMemTablePA;
  Merk := Data;
  Load;
end;

procedure TProbeEin.PBaufanderenKundendrucken1Click(Sender: TObject);
const
  cPDF_DruckerNr = 4;
var
  von, bis, DrNr, KuNr, i, sp, sn, mSeitenZaehler01, mSeitenZaehler02: integer;
  mDruckeAI, mPapierDrucker, mPDF_Drucker: TDru;
  PSatz: PruefType;
  mPruefSatz: TPruefsatz;
  AnSatz: AnalyseType;
  mSprachenListePB: TStringlist;
  mAndererKunde: KundenType;
  mWirkstoffeEinbindeninPB: boolean;
  mEvalData: TEvalData;
  mProbe: TProbe;
  mExportToExcelNevis: TExportToExcelNevis;
  mExcelDateiname: string;
  mCsvDateiname: string;
  mPI64: Int64;
  mWirkstoff_PDF_List: TDatenProbenAnalysePDF_List;
  mPruefSatzListe: TStringListEx;
  mExportParameterList: TExportParameterList;
  mNeuErstelltePB: TPBneuErstelltList;
begin
  { TProbeEin.PBaufanderenKundendrucken1Click }
  fKundenToCsvPB.Clear;
  mExcelDateiname := '';
  mCsvDateiname := '';
  DrNr := 2;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;

  KuNr := ValNr(InputBox(gx('2524:Prüfbericht an anderen Kunden'),
                sx1(gx('2525:An welche Kundennummer geht der %1 ?'), cxPB), ''));

  if (KuNr = 0)
  then exit;

  GetKunde(KuNr, mAndererKunde);
  if (mAndererKunde.Nummer = 0) then
  begin
    LadisMessage(Format('Kunde: "%d" nicht gefunden!', [KuNr]), mtWarning);
    exit;
  end;

  // MS 10.03.2021
  mWirkstoffeEinbindeninPB := TKundeEx.StaticWirkstoffeInPB(mAndererKunde.Nummer);
  mProbe := TProbe.create;
  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData := TEvalData.create;;
  mSprachenListePB := TStringlist.create;
  mPapierDrucker := TDru.create();
  mPruefSatzListe := TStringListEx.create();
  mNeuErstelltePB:= TPBneuErstelltList.Create;
  try
    mPapierDrucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
    mPapierDrucker.Reset(DrNr);
    mPapierDrucker.Titel := gx('2526:Prüfberichte');
    mPDF_Drucker := nil;

    if DrNr = 2 then
    begin
      if (Length(Strip(WFix.DruckerAnschluss[4])) > 0)
      and (Strip(WFix.DruckerAnschluss[4]) <> Strip(WFix.DruckerAnschluss[2]))
      then begin
        mPDF_Drucker := TDru.create();
        mPDF_Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
        mPDF_Drucker.Reset(cPDF_DruckerNr);
      end;

      HoleSprachen(mSprachenListePB, mAndererKunde.PBSprache);

      if (mSprachenListePB.Count <= 0)
      then raise ELadisException.Create('PBaufanderenKundendrucken1Click'+#13#10+'Sprache ist nicht gesetzt!');

      mSeitenZaehler01 := 0;
      mSeitenZaehler02 := 0;

      for i := von to bis
      do begin
        if (Data.PruefAuftrag[i].Art > 0)
        and (Data.PruefAuftrag[i].Status > 0)
        // and (Data.PruefAuftrag[i].FuerKunde = mKundeIndex)
        then begin
          if fArchivMj > 0
          then sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
          else sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));

          if sn > 0 then
          begin
            if fArchivMj > 0 then
            begin
              fSeek(fArPruef, sn);
              fRead(fArPruef, PSatz);
            end
            else
            begin
              fSeek(fPruef, sn);
              fRead(fPruef, PSatz);
              CheckPruefNummer(fSatzNr, i, Data);
              // falls noch keine Nr, dann jetzt zuteilen
              fSeek(fPruef, sn);
              fRead(fPruef, PSatz);
            end;

            fPruefSatz := PSatz;
            GetAnalyseart(Data.PruefAuftrag[i].Art, AnSatz);
            // MS 24.01.2019
            PSatz.POA := Data.PruefAuftrag[i].POA;

            if not EvalPoa(i,
                           mSprachenListePB,
                           mPapierDrucker,
                           PSatz,
                           mSeitenZaehler02,
                           [TPollenanalyseSuchResult.poaMussVorhandenSein,
                            TPollenanalyseSuchResult.poaReferenzNichtGefunden,
                            TPollenanalyseSuchResult.poaGroessereReferenzGefunden,
                            TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF,
                            TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier])
            then exit;

            if (PSatz.PbKorrNr > 0)
            and not CheckA_Version(PSatz,
                                  AnSatz,
                                  mSprachenListePB[0])
            then exit;

            mPapierDrucker.Sprachen := mSprachenListePB;
            // MS 10.03.2021
            mPapierDrucker.ZielTyp := TZielTyp.ztDrucker;
            mPapierDrucker.KundeNr := KuSatz.Nummer;
            mPapierDrucker.PI := getPI_Nr;
            mPapierDrucker.PB_Nr := GetPiKey(PSatz.PBDat, PSatz.PBLfd);
            mPapierDrucker.AnalyseNr := PSatz.Analyseart;
            mPapierDrucker.KundenIndex := cDruckAufAnderenKunden;
            // Drucker.Titel:=cxPI+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+ gx('2826:-AI')+GetPiKey(PSatz.PbDat,PSatz.PbLfd);
            mPapierDrucker.Titel := cxPI + GetPiKey(PSatz.PiDat, PSatz.PiLfd);
            mProbe.KundenListe.Add(TKunde.create(mAndererKunde));
            mPapierDrucker.Sprachen := mSprachenListePB;
            // Freigabe erfolgt mit Aufruf mWirkStoffPruefSatzListe.Free
            mPruefSatz := TPruefsatz.create(PSatz, TAnalyse.create(AnSatz));
            mPruefSatzListe.AddObject(IntToStr(i), mPruefSatz);
            // Alte Formulare löschen
            CheckFormulare(PSatz,
                           mAndererKunde.Nummer,
                           mNeuErstelltePB);

            mEvalData.PruefsatzListe.Add(TPruefsatz.create(PSatz,
                                                           TAnalyse.create(AnSatz),
                                                           TKunde.create(KuSatz)));
            DruckePruefBericht(false, // Ohne Logo
                               false, // AI-Flag
                               mAndererKunde.Nummer,
                               Data,
                               PSatz,
                               AnSatz,
                               mPapierDrucker,
                               (Sender = PbDruckButton), // aEinBerichtWennMehrsprachig
                               nil, // aSprachen
                               mSeitenZaehler02);
            TPerformanceInfoData.StaticErstelleZeitpunktPB(Vali(getPI_Nr),
                                                           PSatz.Analyseart,
                                                           PSatz.ULfd,
                                                           Calls.ZugriffKomplettName,
                                                           TConvertDatum.StaticIntDateToDateTime(Data.PruefAuftrag[i].PBDat),
                                                           DataDB.MainCon);
            if mPDF_Drucker <> nil then
            begin
              fKundenToExcelPB := TStringlist.create;
              mExportParameterList := CheckKundeToCsvList(mAndererKunde.Nummer);
              // MS 28.03.2018
              // Die Routine "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.
              // MS 24.01.2019
              mPDF_Drucker.Sprachen := mSprachenListePB;
              mPDF_Drucker.ZielTyp := TZielTyp.ztDrucker;
              // MS 10.03.2021
              mPDF_Drucker.KundeNr := KuSatz.Nummer;
              mPDF_Drucker.KundenIndex := cDruckAufAnderenKunden;
              mPDF_Drucker.PI := getPI_Nr;
              mPDF_Drucker.PB_Nr := GetPiKey(PSatz.PBDat, PSatz.PBLfd);
              mPDF_Drucker.AnalyseNr := PSatz.Analyseart;
              mPDF_Drucker.ArchivierungsDoppel := true;
              mPDF_Drucker.DocuwareTyp := TDocuwareTyp.dwtPruefbericht;
              mPDF_Drucker.PDF_Erstellen := true;
              mPDF_Drucker.Titel := cxPI + getPI_Nr;
              // Jetzt den PB drucken
              DruckePruefBericht(true,
                                 false, // AI-Flag
                                 mAndererKunde.Nummer,
                                 Data,
                                 PSatz,
                                 AnSatz,
                                 mPDF_Drucker,
                                 (Sender = PbDruckButton),
                                 mSprachenListePB,
                                 mSeitenZaehler02);
              // Wirkstoff -> Drucker4
              CheckWirkstoff(mEvalData,
                             PSatz,
                             mPDF_Drucker.WirkstoffListPDF,
                             KuSatz,
                             AnSatz,
                             mWirkstoffeEinbindeninPB);
              // Bruker -Drucker4
              CheckBruker(mEvalData, PSatz, mPDF_Drucker, KuSatz, AnSatz);
            end; // if
          end; // if
        end; // if
      end; // for

      // Prognose
      mProbe.LadisProbe := Data;
      if (mProbe.KundenListe.Count > 0)
      then TPrognose.StaticDoPrognose(mProbe,
                                      Zugriff.Nummer,
                                      false // false ->  // Ohne Prognose-Protokoll
                                      );

      mEvalData.Probe.LadisProbe := Data;
      mEvalData.MessageWin := Handle;
      // PostMessage sendet die Daten "mEvalData" für die Synchronisation der DB
      PostMessage(Application.MainFormHandle,
                  cOnEvalDB_Call,
                  integer(mEvalData),
                  integer(cEvalDataFreeMem));

    end; // if

    if Assigned(mPDF_Drucker) then
    begin
      if (mPDF_Drucker.PrintPageNr > 0)
      then mPDF_Drucker.Print;
    end; // if

    if (mPruefSatzListe.Count > 0)
    then begin
      for i := 0 to mPruefSatzListe.Count - 1
      do begin
        GetAnalyseart(TPruefsatz(mPruefSatzListe.Objects[i]).LadisPruefsatz.Analyseart, AnSatz);
        mDruckeAI := TDru.create();
        try
          mDruckeAI.ProbenAnalysenListePtr := ProbenAnalysenListe;
          mDruckeAI.Reset(cPDF_DruckerNr);
          mDruckeAI.Sprachen := mSprachenListePB;
          mDruckeAI.ZielTyp := TZielTyp.ztPDF;
          mDruckeAI.KundeNr := KuSatz.Nummer;
          mDruckeAI.KundenIndex := cDruckAufAnderenKunden;
          mDruckeAI.PI := getPI_Nr;
          mDruckeAI.PB_Nr := GetPiKey(TPruefsatz(mPruefSatzListe.Objects[i]).LadisPruefsatz.PBDat,
                                      TPruefsatz(mPruefSatzListe.Objects[i]).LadisPruefsatz.PBLfd);
          mDruckeAI.AnalyseNr := TPruefsatz(mPruefSatzListe.Objects[i]).LadisPruefsatz.Analyseart;
          mDruckeAI.ArchivierungsDoppel := false;
          mDruckeAI.DocuwareTyp := TDocuwareTyp.dwtPruefbericht;
          mDruckeAI.PDF_Erstellen := false;
          DruckeAI(KuSatz,
                   AnSatz,
                   mDruckeAI,
                   TPruefsatz(mPruefSatzListe.Objects[i]).LadisPruefsatz,
                   (Sender = PbDruckButton) // aEinBerichtWennMehrsprachig
                  );
          if (mDruckeAI.PrintPageNr > 0)
          then mDruckeAI.Print;
        finally
          mDruckeAI.Free;
        end;
      end; // for
    end; // if

    if (mPapierDrucker.PrintPageNr > 0)
    then mPapierDrucker.Preview;

    CheckEmailPB_Aenderung(mNeuErstelltePB,
                           TPruefSatz.StaticGetPB(PSatz.PbDat,PSatz.PbLfd));
  finally
    mNeuErstelltePB.Free;
    mPruefSatzListe.Free;

    if Assigned(mPapierDrucker)
    then mPapierDrucker.Free;

    if Assigned(mPDF_Drucker)
    then mPDF_Drucker.Free;

    mSprachenListePB.Free;
    mProbe.Free;
  //  mEvalData.Free;
  end;
  // MS 11.07.2021
  // PB-Daten für Excel werden in "fKundenToExcelPB" in Message-Procedure "OnExportForNevisExcel" gesammelt.
  // Im Moment allerdings nur für Kunde "Apisol", der die Daten in seiner Software "Nevis" einliest
  if Assigned(fKundenToExcelPB)
  then begin
    try
      // Excel-Dateien fuer die Kunden in "fKundenToExcelPB" erstellen.
      for i := 0 to fKundenToExcelPB.Count - 1 do
      begin
        mExportToExcelNevis := (fKundenToExcelPB.Objects[i] as TExportToExcelNevis);
        mExportToExcelNevis.MakeExcel(Main.CurrentConString, mExcelDateiname);
      end;
    finally
      FreeAndNil(fKundenToExcelPB);
    end;
  end;//if

  DoCsvDatei(fKundeEx);
  DoPollenCsvDatei(fKundeEx);
end;

procedure TProbeEin.PbDruckButtonClick(Sender: TObject);
var
  i, mPrNr, k, sn, mKundenIndex: integer;
  mSprache: TSprache;
  b, mMultiKunde: boolean;
  st: string;
  fk: array [1 .. MaxPruefAuftrag] of byte;
  mAiArr: array [1 .. MaxPruefAuftrag] of byte;
  mLadisPruefSatz: PruefType;
  mAnSatz: AnalyseType;
  mKuSatz: KundenType;
  mDrucker, mDrucker4: TDru;
  j: integer;
  mWirkstoffeEinbindeninPB: boolean;
  mAuoXML: boolean;
  mPI64: Int64;
  procedure Dr4;
  var
    st, sh: string;
  begin
    if mDrucker4.PrintPageNr > 0 then
    begin
      GetDir(0, st);
      sh := Strip(WFix.eMailVerzeichnis);
      if Length(sh) > 0 then
        SetCurrentDir(sh); // auf EMail-Verzeichnis setzen
      SetPrinterNr(4); // nun auf PDF-Drucker einstellen
      // Drucker4.Preview;          // PDF als Test vorher anzeigen
      mDrucker4.Print; // PDF direkt schreiben
      GetDir(0, sh); // wird evtl. umgeschaltet
      if Copy(st, 1, 2) <> Copy(sh, 1, 2) then
        Chdir(Copy(st, 1, 2));
      if st <> sh then
        Chdir(st); // zurückschalten
      GetDir(0, sh);
      if sh <> st then
        SetCurrentDir(st); // nochmals als Notbremse mit anderem Befehl
    end
    else
      mDrucker4.NoPrint;
  end;

var
  mSprachenListePB: TStringlist;
  mAktuelleSprache: TStringlist;
  mPSatzFehlerInfo: TStringlist;
  mHeristoFehlerListe: TStringlist;
  mMesswertPara: TStringListEx;
  mTmpListe: TStringlist;
  sp, mSeite: integer;
  mPOA_ZielTyp: TZielTyp;
  mTmpProbe: ProbenType;
  mKundeNr: integer;
  mKundeInZeile: KundenType;
  mExportToExcelNevis: TExportToExcelNevis;
  // MS 15.07.2020
  // Die AI koennen jetzt(zumindest für C13-Analysen) auch manuell bestimmt werden.
  // Das passiert nicht in Ladis, sondern extern.
  // Es werden bis zu drei Zahlen in eine DB-Tabelle geschrieben, die dann in Ladis ausgelesen wird.
  mHatZusatzInfoC13: array [1 .. MaxPruefAuftrag] of boolean;
  // MS 05.01.2021
  mHatStandardZusatzInfo: array [1 .. MaxPruefAuftrag] of boolean;
  // MS 04.02.2021
  mExcelDateiname: string;
  // MS 27.07.2021
  mCsvDateiname: string;
  mEvalData: TEvalData;
  mCheckedKomplettPDF: TStringlist;
  mWirkstoff_PDF_List: TDatenProbenAnalysePDF_List;
  mMerkProbenAnalysenListe: TProbenAnalysenListe;
  mHoneytracePtr: TProbenAnalyse;
  mNeuErstelltePB: TPBneuErstelltList;
begin
//  if ((Sender = PdfDruckButton)or (Sender = PbPdfDruckButton))
//  // Prüft, ob in den List-Items mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
//  and (ProbenAnalysenListe.CheckHoneytraceErzeugen())
//  and(Trim(srcProbeEx.DataSet.FieldByName('HoneytraceBatch').AsString) = '')
//  and (not LadisJaNein(['"Honeytrace Batch-ID" ist nicht gesetzt!','Trotzdem drucken?'], TMsgDlgBtn.mbNo))
//  then exit;
  PdfDruckButton.Enabled := false;
  PbPdfDruckButton.Enabled := false;
  PbDruckButton.Enabled := False;
  fHoneytraceSammelList.Clear;
  mExcelDateiname := '';
  mCsvDateiname := '';
  FillChar(mHatZusatzInfoC13, Length(mHatZusatzInfoC13), false);
  FillChar(mHatStandardZusatzInfo, Length(mHatStandardZusatzInfo), false);
  F_PB_PruefenInXML := TStringlist.create;
  FPI_XML_Data := TPI_XML_Data.create;
  // Wenn (PrNr in [4, 5]) true ist, wird der Speicher in TMain.OnEvalDB_Call freigegeben sonst am Ende der Routine.
  mEvalData := TEvalData.create;
  mCheckedKomplettPDF := TStringlist.create;
  mWirkstoff_PDF_List := TDatenProbenAnalysePDF_List.create();
  mNeuErstelltePB:= TPBneuErstelltList.Create;
  try
    mSprachenListePB := TStringlist.create;
    mAktuelleSprache := TStringlist.create;
    mPSatzFehlerInfo := TStringlist.create;
    mHeristoFehlerListe := TStringlist.create;
    mTmpListe := TStringlist.create;
    mMesswertPara := TStringListEx.create;
    try
      mPrNr := 2;
      if (Sender = PdfDruckButton) then
      begin
        if (Sender = PdfDruckButton) then
          mPrNr := 4; // unter PI abspeichern

        F_Heristo := THeristoData.create(nil);
        fKundenToExcelPB := TStringlist.create;
      end;

      if (Sender = PbPdfDruckButton) then
      begin
        mPrNr := 5; // unter PB abspeichern
        F_Heristo := THeristoData.create(nil);
      end;

      for i := 1 to MaxPruefAuftrag do
      begin
        if (Data.PruefAuftrag[i].Art > 0) and // belegter Auftrag
          (Data.PruefAuftrag[i].PruefErgebnis in [1 .. 3]) and
        // fertig bewertet
          (i >= ErgebnisGrid.Selection.Top) and // zusätzlich ab 22.06.06
          (i <= ErgebnisGrid.Selection.Bottom) then
        begin
          if CheckZugriffT(73) = false then
          begin
            Load;
            Merk := Data;
            exit;
          end;
          CheckPruefNummer(fSatzNr, i, Data);
          // falls noch keine Nr, dann jetzt zuteilen
        end;
      end;
      //
      Load;

      if ((Sender = PbPdfDruckButton)or (Sender = PdfDruckButton))
      then begin
        TProbeDelThread.StaticExecuteLock.Acquire;
        try
          if (srcProbeEx.Dataset.State in [dsInsert,dsEdit])
          then srcProbeEx.Dataset.Post;

          srcProbeEx.DataSetEdit;
        finally
          TProbeDelThread.StaticExecuteLock.Release;
        end;

        for i := 1 to MaxPruefAuftrag do
        begin
          if (Data.PruefAuftrag[i].Art > 0) and // belegter Auftrag
            (Data.PruefAuftrag[i].PruefErgebnis in [1 .. 3]) and
          // fertig bewertet
            (i >= ErgebnisGrid.Selection.Top) and
            (i <= ErgebnisGrid.Selection.Bottom) then
          begin
            if (ProbenAnalysenListe.CheckHoneytraceErzeugen(fPI64,i)
            and(Trim(srcProbeEx.DataSet.FieldByName('HoneytraceBatch').AsString) = '')
            and (not LadisJaNein(['"Honeytrace Batch-ID" ist nicht gesetzt!','Trotzdem drucken?'], TMsgDlgBtn.mbNo)))
            then exit;
          end; // if
        end; // for
      end;//if

      mMerkProbenAnalysenListe := TProbenAnalysenListe.create;
      try
        // Kontroll-Liste merken
        mMerkProbenAnalysenListe.AddRange(ProbenAnalysenListe);
        // Kontroll-Liste leeren.
        ProbenAnalysenListe.Clear;
        // Vergleichs-Kontroll-Liste leeren.
        DruckAnalysenListe.Clear;
        Clear(fk, Sizeof(fk));
        Clear(mAiArr, Sizeof(mAiArr));
        k := 0;

        TProbeDelThread.StaticExecuteLock.Acquire;
        try
          if (srcProbeEx.Dataset.State in [dsInsert,dsEdit])
          then srcProbeEx.Dataset.Post;

          srcProbeEx.DataSetEdit;
        finally
          TProbeDelThread.StaticExecuteLock.Release;
        end;

        for i := 1 to MaxPruefAuftrag do
        begin
          GetKunde(GetKuNrFuerAuftrag(i, Data), mKundeInZeile);
          // Daten in Kontroll-Liste.
          if (Data.PruefAuftrag[i].Art > 0)
          then ProbenAnalysenListe.AddProbenAnalyse( getPI_Nr,
                                                     i, //ulfd
                                                     mKundeInZeile.Nummer,
                                                     Data.PruefAuftrag[i]
                                                    );

          if (Data.PruefAuftrag[i].Art > 0) and // belegter Auftrag
            (Data.PruefAuftrag[i].PruefErgebnis in [1 .. 3]) and
          // fertig bewertet
            (i >= ErgebnisGrid.Selection.Top) and
            (i <= ErgebnisGrid.Selection.Bottom) then
          begin
            // Daten in Vergleichs-Kontroll-Liste.
            DruckAnalysenListe.AddProbenAnalyse(getPI_Nr,
                                                i, //ulfd
                                                mKundeInZeile.Nummer,
                                                Data.PruefAuftrag[i]
                                                );
            k := k + 1;
            fk[i] := 1;
          end; // if
        end; // for
        //
        ProbenAnalysenListe.SortPI_Ulfd;
        fProbeManager.InitFromListe(ProbenAnalysenListe,
                                    mMerkProbenAnalysenListe,
                                    fPI64);
      finally
        mMerkProbenAnalysenListe.Free;
      end;

      if k = 0 then
        exit;

      TPrognose.StaticDoPrognose(Data,
                                 Zugriff.Nummer,
                                 false // Kein Protokoll
                                  );
      mMultiKunde := (Data.KundenNummer1 <> 0) or (Data.KundenNummer2 <> 0);
      mDrucker := nil; // für Ausdrucke
      mDrucker4 := nil;
      if mPrNr = 2 then
      begin
        mDrucker := TDru.create();
        mDrucker.MsgWin := Handle;
        mDrucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
        mDrucker.Reset($12); // mit PB und evtl. archiviert
        mDrucker.Titel := gx('2823:Prüfberichte')
      end;

      HoleSprachen(mSprachenListePB, Data.PBSpracheEx);
      //
      for k := 0 to 2 do
      begin
        if (k = 0) or ((k = 1) and (Data.KundenNummer1 <> 0)) or
          ((k = 2) and (Data.KundenNummer2 <> 0)) then
        begin // innerhalb der Schleife
          mKundenIndex := k;
          if Assigned(mDrucker4) then
            FreeAndNil(mDrucker4);
          // MS 05.04.2018
          // Bei PrNr 4 + 5 muss die Sprachen-Liste durchlaufen werden
          // und die aktuelle Sprache wird der Druckroutine als Parameter übergeben.
          // Bei allen anderen wird die (Sprachen-) Schleife nach einmaligem Durchlauf verlassen.
          for sp := 0 to mSprachenListePB.Count - 1 do
          begin
            if Assigned(mDrucker) then
            begin
              mDrucker.TitelSpracheKuerzel := '';
              if mSprachenListePB.Count > 1
              then mDrucker.TitelSpracheKuerzel := cSpracheKurzText[TSprache(GetEnumValue(TypeInfo(TSprache),mSprachenListePB[sp]))];
            end;

            case mPrNr of
              4:
                begin
                  mDrucker4 := TDru.create(); // Fax und PDF
                  mDrucker4.MsgWin := Handle;
                  mDrucker4.ProbenAnalysenListePtr := ProbenAnalysenListe;

                  if mMultiKunde
                  then st := Stri(k + 1)
                  else st := '';

                  mDrucker4.Reset(4);
                  mDrucker4.Titel := cxPI + GetPiKey(Data.PiDat,Data.PiLfd) + st;
                  mDrucker4.TitelSpracheKuerzel := '';

                  if mSprachenListePB.Count > 1
                  then mDrucker4.TitelSpracheKuerzel := cSpracheKurzText[TSprache(GetEnumValue(TypeInfo(TSprache),mSprachenListePB[sp]))];
                end;
              2:
                ; // kein PDF-Druck während des Druckens
              5:
                ; // keinen Drucker anlegen für PB-PDF
            end;
            // MS 05.04.2018 Beginn
            // Nur bei PrNr 5 relevant.
            mAktuelleSprache.Clear;
            mAktuelleSprache.Add(mSprachenListePB[sp]);
            mSeite := 0;
            // MS 05.04.2018 Ende
            for i := 1 to MaxPruefAuftrag do
            begin
              // MS 12.03.2020
              // Ist hier im Zuge der Entwicklung für den Daten-Export nach Excel (für Apisol-Nevis) neu eingebaut worden.
              // Prüfsatz laden.
              if fArchivMj > 0 then
              begin
                fPruefSatzNr := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
                fSeek(fArPruef, fPruefSatzNr);
                fRead(fArPruef, fPruefSatz);
              end
              else
              begin
                fPruefSatzNr := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
                fSeek(fPruef, fPruefSatzNr);
                fRead(fPruef, fPruefSatz);
              end;

              if fk[i] = 1 then // soll gedruckt werden
              begin
                if Data.PruefAuftrag[i].FuerKunde = mKundenIndex then
                // zusätzlich seriell pro Kunde ab 1.9.04
                begin
                  // MS 04.02.2021
                  mExcelDateiname := '';
                  mCsvDateiname := '';

                  GetAnalyseart(Data.PruefAuftrag[i].Art, mAnSatz);
                  if fArchivMj = 0 then
                    sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd, i))
                  else
                  begin
                    OpenArchiv(fArchivMj);
                    sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd, i))
                  end;

                  if sn >  0 then
                  begin
                    if fArchivMj = 0
                    then ReadDatenSatz(fPruef, sn, mLadisPruefSatz)
                    else ReadDatenSatz(fArPruef, sn, mLadisPruefSatz);

                    if not PasstPruefsatzZuPruefauftrag(mLadisPruefSatz, Data, i,mPSatzFehlerInfo) then
                    begin
                      mPSatzFehlerInfo.Insert(0,'Der Prüfsatz scheint nicht in Ordnung zu sein!');
                      mPSatzFehlerInfo.Insert(1,'Die Aktion wird abgebrochen.');
                      mPSatzFehlerInfo.Insert(2, '');
                      LadisMessage(mPSatzFehlerInfo.Text, mtWarning);
                      exit;
                    end;

                    // A-Version?
                    if(mLadisPruefSatz.PbKorrNr > 0)
                    then begin
                      // Es handelt sich um eine A-Version.
                      // Prüfen, ob es für die aktuelle Spache einen A-Version-Text gibt.
                      if not CheckA_Version(mLadisPruefSatz,
                                            mAnSatz,
                                            mSprachenListePB[sp])
                      then break;
                    end;//if

                    GetKunde(GetKuNrFuerAuftrag(i, Data), mKundeInZeile);
                    // Prüfen, ob der Kunde seine Ergebnisse in einem Prüfbericht bekommen möchte.
                    if (mCheckedKomplettPDF.IndexOf(IntToStr(mKundeInZeile.Nummer)) < 0)
                    and not PruefeKomplettPB(mKundeInZeile, ProbenAnalysenListe,DruckAnalysenListe)
                    then exit;

                    mCheckedKomplettPDF.Add(IntToStr(mKundeInZeile.Nummer));
                    case mPrNr of
                      2:
                        begin
                          mPOA_ZielTyp := TZielTyp.ztDrucker;
                          if (mDrucker4 <> nil)
                          and not EvalPoa(i,
                                          mSprachenListePB,
                                          mDrucker4,
                                          mLadisPruefSatz,
                                          mSeite,
                                          [TPollenanalyseSuchResult.poaMussVorhandenSein,
                                           TPollenanalyseSuchResult.poaReferenzNichtGefunden,
                                           TPollenanalyseSuchResult.poaGroessereReferenzGefunden,
                                           TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF,
                                           TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier])
                          then exit;

                          if (mDrucker <> nil)
                          and not EvalPoa(i,
                                          mSprachenListePB,
                                          mDrucker,
                                          mLadisPruefSatz,
                                          mSeite,
                                          [TPollenanalyseSuchResult.poaMussVorhandenSein,
                                           TPollenanalyseSuchResult.poaReferenzNichtGefunden,
                                           TPollenanalyseSuchResult.poaGroessereReferenzGefunden,
                                           TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF,
                                           TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier])
                          then exit;

                          if mLadisPruefSatz.Status = 1
                          then mLadisPruefSatz.AbschlussDat := DatumVali(Datum);
                          // letztes Datum merken

                          // MS 28.03.2018
                          // Die Methoden "DruckePruefBericht" bzw. "DruckePruefBericht2" werden mit einem zusätzlichen Parameter für Sprachen aufgerufen. (Hier nil)
                          if mDrucker4 <> nil then
                          begin
                            mDrucker4.ZielTyp := mPOA_ZielTyp;
                            mDrucker4.KundenIndex := mKundenIndex;
                            DruckePruefBericht(true,
                                               false,
                                               mKundeInZeile.Nummer,
                                               Data,
                                               mLadisPruefSatz,
                                               mAnSatz,
                                               mDrucker4,
                                               (Sender = PbDruckButton),
                                               nil,
                                               mSeite);
                            // als PDF
                          end;

                          if mDrucker <> nil then
                          begin
                            mDrucker.ZielTyp := mPOA_ZielTyp;
                            mDrucker.KundenIndex := mKundenIndex;
                            // MS 25.04.2018
                            // Laut Frau Küstner am 10.04.2018 kein XML erzeugen
                            DruckePruefBericht2(false,
                                                false,
                                                mKundeInZeile.Nummer,
                                                Data,
                                                mLadisPruefSatz,
                                                mAnSatz,
                                                mDrucker,
                                                false,
                                                (Sender = PbDruckButton),
                                                nil,
                                                mSeite); // KAF 22.06.2015 //KAF 25.06.2015
                          end;//if

                          if fArchivMj = 0
                          then begin
                            Data.PruefAuftrag[i].Abgesendet := Data.PruefAuftrag[i].Abgesendet or 1;
                            // 1=gedruckt
                            if mLadisPruefSatz.Status = 1 then
                            begin
                              mLadisPruefSatz.AbschlussDat := DatumVali(Datum);
                              // letztes Datum merken
                            end;
                            fSeek(fPruef, sn);
                            fWrite(fPruef, mLadisPruefSatz);
                            Data.PruefAuftrag[i].Status := mLadisPruefSatz.Status;
                            if (Data.PruefAuftrag[i].Status in [0, 1]) then
                            // nicht "fertig" oder "deaktiviert"
                            begin
                              Data.Abgeschlossen := 0;
                            end;
                            SaveProbe(fSatzNr,
                                      Data,
                                      ProbenAnalysenListe);
                            Merk := Data;
                            if Data.Abgeschlossen = 0 then
                            begin
                              AbschlussLabel.Visible := false;
                            end;
                          end;//if
                        end;
                      4: // if Drucker4<>nil then  // PI-PDF "PDF erstellen"
                        begin
                          // MS 11.02.2021
                          // "sp" ist die Schleifenvariable der Sprachen
                          // Die Wirkstoffe nur einmal drucken, also wenn "sp" = 0 ist, oder wenn die Wirkstoffe in die PB eingebunden werden sollen.
                          mWirkstoffeEinbindeninPB := TKundeEx.StaticWirkstoffeInPB(mKundeInZeile.Nummer);

                          // Alte Formulare löschen
                          // Formulare nur beim ersten Sprachen-Durchlauf prüfen
                          if (sp = 0)
                          then CheckFormulare(mLadisPruefSatz,
                                              mKundeInZeile.Nummer,
                                              mNeuErstelltePB);

                          if (sp = 0) or mWirkstoffeEinbindeninPB
                          then CheckWirkstoff( mEvalData,
                                               mLadisPruefSatz,
                                               mDrucker4.WirkstoffListPDF, // mWirkStoff_PDF_List,
                                               mKundeInZeile,
                                               mAnSatz,
                                               mWirkstoffeEinbindeninPB);

                          // MS 23.11.2021
                          // "sp" ist die Schleifenvariable der Sprachen
                          // Die Bruker nur einmal drucken, also wenn "sp" = 0 ist
                          if (sp = 0)
                          then CheckBruker( mEvalData,
                                            mLadisPruefSatz,
                                            mDrucker4,
                                            mKundeInZeile,
                                            mAnSatz,
                                            true// MitInfo -> Wenn Fehler auftritt
                                            );

                          // Benötigt der aktuelle Kunde die Daten im Heristo-Format?
                          if mKundeInZeile.Heristo then
                          begin
                            // Der aktuelle Kunde benötigt die Daten im Heristo-Format.
                            FillChar(mTmpProbe, Sizeof(mTmpProbe), 0);
                            mTmpProbe.PruefAuftrag[i] := Data.PruefAuftrag[i];
                            mTmpListe.Clear;
                            // Die aktuelle Analyse-Nummer in die Analyse-Nummer des Prüfauftrages des temporären Probensatzes kopieren
                            // THeristoData.PruefeHeristoParameter prüft, ob für alle Parameter aller Analysen
                            // der Probe die entsprechenden Heristo-Parameter hinterlegt sind.
                            // Sind die Parameter der aktuellen Analyse im Heristo-Format hinterlegt?
                            if not THeristoData.PruefeHeristoParameter(mTmpProbe, mTmpListe)
                            then begin
                              // Die Parameter der aktuellen Analyse sind nicht im Heristo-Format hinterlegt.
                              // Fehler in Liste aufnehmen, die weiter unten ausgegeben wird.
                              mTmpListe.Insert(0,
                                              (Format('PB für Zeile: %d Analyse: %d kann nicht erstellt werden!'
                                              + #13#10 +
                                              'Kunde "%s" benötigt die PB-Daten im Heristo-Format!',
                                              [i, Data.PruefAuftrag[i].Art,
                                              Strip(mKundeInZeile.Firma)])));
                              mHeristoFehlerListe.AddStrings(mTmpListe);
                              // Sofort mit der nächsten Analyen weitermachen
                              continue;
                            end;//if
                          end;//if

                          mPOA_ZielTyp := TZielTyp.ztPDF;
                          mDrucker4.ArchivierungsDoppel := true;
                          mDrucker4.DocuwareTyp := TDocuwareTyp.dwtPruefbericht;
                          mDrucker4.PDF_Erstellen := true;
                          mDrucker4.KundeNr := mKundeInZeile.Nummer;
                          mDrucker4.KundenIndex := mKundenIndex;
                          mDrucker4.PI := getPI_Nr;
                          mDrucker4.PB_Nr := GetPiKey(mLadisPruefSatz.PBDat, mLadisPruefSatz.PBLfd);
                          mDrucker4.AnalyseNr := mLadisPruefSatz.Analyseart;

                          if not EvalPoa(i,
                                         mAktuelleSprache,
                                         mDrucker4,
                                         mLadisPruefSatz,
                                         mSeite,
                                         [TPollenanalyseSuchResult.poaMussVorhandenSein,
                                          TPollenanalyseSuchResult.poaReferenzNichtGefunden,
                                          TPollenanalyseSuchResult.poaGroessereReferenzGefunden,
                                          TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF])
                          then exit;

                          // Fuer den PB-Versand
                          mEvalData.PruefsatzListe.Add(TPruefsatz.create(mLadisPruefSatz,
                                                                         TAnalyse.create(mAnSatz),
                                                                         TKunde.create(mKundeInZeile)));
                          // Methode TEvalDB.AddPruefsatz ist statisch.
                          // Sie hängt an die Stringlist im Parameter ein Object, das den Record "PSatz" beinhaltet.
                          TEvalDB.AddPruefsatz(mLadisPruefSatz,
                                               mEvalData.PruefListe,
                                               TAktion.akKeine,
                                               Trim(Strip(Zugriff.Vorname) + ' ' +
                                               Strip(Zugriff.Nachname)));

                          // MS 05.04.2018
                          // Die Routinen "DruckePruefBericht" bzw. "DruckePruefBericht2" werden mit einem zusätzlichen Parameter für Sprachen aufgerufen.
                          mAuoXML := BestimmeAutoXML(mKundeInZeile);
                          if (not mAuoXML) then
                            DruckePruefBericht(true,
                                               false,
                                               mKundeInZeile.Nummer,
                                               Data,
                                               mLadisPruefSatz,
                                               mAnSatz,
                                               mDrucker4,
                                               (Sender = PbDruckButton),
                                               mAktuelleSprache,
                                               mSeite) // pdf
                          else
                            DruckePruefBericht2(true,
                                                false,
                                                mKundeInZeile.Nummer,
                                                Data,
                                                mLadisPruefSatz,
                                                mAnSatz,
                                                mDrucker4,
                                                mAuoXML,
                                                (Sender = PbDruckButton),
                                                mAktuelleSprache,
                                                mSeite); // pdf + XML

                          // Prüfen, ob die Analyse das Flag „AdditionalInfo“ gesetzt ist.
                          if (mAnSatz.AdditionalInfo = 1)
                          // Das Flag „AdditionalInfo“ ist in den Stammdaten der Analyse gesetzt.
                          // Prüfen, ob der Kunde AI für die Analyse explizit ausschließt.
                          and not fKundeEx.KundeAnalyseKeinAI(mKundeInZeile.Nummer,Data.PruefAuftrag[i].Art)
                          then mAiArr[i] := 1; // gleich noch AI erstellen

                          // MS 04.06.2021 Feld zum Weglassen der AI im Kunden-Stamm eingebaut
                          if (not fKundeEx.ZusatzInfoWeglassen(mKundeInZeile.Nummer)) then
                          begin
                            // MS 16.12.2020
                            // Die AI koennen jetzt(zumindest für C13-Analysen) auch manuell bestimmt werden.
                            // Das passiert nicht in Ladis, sondern extern. (Excel-VBA)
                            // Es werden bis zu drei Kennz-Zahlen fuer die Zusatzinformationen in eine DB-Tabelle geschrieben,
                            // die dann in Ladis ausgelesen wird.
                            mHatZusatzInfoC13[i] := (TC13data.StaticFindZusatzInfo(Vali(getPI_Nr),mAnSatz.Nummer));
                            // MS 05.01.2021
                            // Die AI koennen jetzt auch manuell bestimmt werden.
                            TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
                            mHatStandardZusatzInfo[i] := TZusatzInfo.StaticFindZusatzInfo(DataDB.MainCon,
                                                                                          mPI64,
                                                                                          i);
                          end;

                          TPerformanceInfoData.StaticErstelleZeitpunktPB(Vali(getPI_Nr),
                                                                         mLadisPruefSatz.Analyseart,
                                                                         mLadisPruefSatz.ULfd,
                                                                         Calls.ZugriffKomplettName,
                                                                         TConvertDatum.StaticIntDateToDateTime(Data.PruefAuftrag[i].PBDat),
                                                                         DataDB.MainCon);
                          mMesswertPara.Clear;
                          mMesswertPara.Values['Status'] := IntToStr(integer(TMesswertInfoStatus.misErledigt));
                          TMesswertInfoDB.StaticUpdateMesswertInfo(Vali(getPI_Nr),
                                                                   i,
                                                                   TMesswertInfoStatus.misInLadisEingetragen,
                                                                   mMesswertPara);

                          MessageAllForms(cOnRefreshMesswertInfo, []);
                          mExcelDateiname := mDrucker4.Titel;
                          mCsvDateiname := mDrucker4.Titel;
                        end;
                      5:
                        begin // neu ab 6.4.05
                          mSeite := 0;
                          mPOA_ZielTyp := TZielTyp.ztPDF;
                          mDrucker4 := TDru.create(); // PB-PDF
                          mDrucker4.MsgWin := Handle;
                          mDrucker4.ProbenAnalysenListePtr := ProbenAnalysenListe;
                          mDrucker4.EinzelDruckPB := true;
                          fKundenToExcelPB := TStringlist.create;
                          try
                            CheckKundeToCsvList(mKundeInZeile.Nummer);
                            mDrucker4.Reset(4);
                            mDrucker4.Titel := cxPI + GetPiKey(mLadisPruefSatz.PiDat,
                                                              mLadisPruefSatz.PiLfd) + '-' +
                                                              cxPB +
                                                              GetPiKey(mLadisPruefSatz.PBDat, mLadisPruefSatz.PBLfd);
                            // zunächst PI 30.06.2009
                            mDrucker4.TitelSpracheKuerzel := '';

                            if (mSprachenListePB.Count > 1)
                            then mDrucker4.TitelSpracheKuerzel := cSpracheKurzText[TSprache(GetEnumValue(TypeInfo(TSprache),mSprachenListePB[sp]))];

                            mDrucker4.Sprachen := mSprachenListePB;

                            if not EvalPoa(i,
                                           mAktuelleSprache,
                                           mDrucker4,
                                           mLadisPruefSatz,
                                           mSeite,
                                           [TPollenanalyseSuchResult.poaMussVorhandenSein,
                                            TPollenanalyseSuchResult.poaReferenzNichtGefunden,
                                            TPollenanalyseSuchResult.poaGroessereReferenzGefunden,
                                            TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF])
                            then exit;

                            mDrucker4.ZielTyp := mPOA_ZielTyp;
                            mDrucker4.PDF_Erstellen := true;
                            mDrucker4.ArchivierungsDoppel := true;
                            mDrucker4.DocuwareTyp := TDocuwareTyp.dwtPruefbericht;
                            mDrucker4.KundeNr := mKundeInZeile.Nummer;
                            mDrucker4.PI := getPI_Nr;
                            mDrucker4.PB_Nr := GetPiKey(mLadisPruefSatz.PBDat, mLadisPruefSatz.PBLfd);
                            mDrucker4.AnalyseNr := mLadisPruefSatz.Analyseart;
                            // Fuer den PB-Versand
                            mEvalData.PruefsatzListe.Add(TPruefsatz.create(mLadisPruefSatz,
                                                                           TAnalyse.create(mAnSatz),
                                                                           TKunde.create(mKundeInZeile)));
                            // Methode TEvalDB.AddPruefsatz ist statisch.
                            // Sie hängt an die Stringlist im Parameter ein Object, das den Record "PSatz" beinhaltet.
                            TEvalDB.AddPruefsatz(mLadisPruefSatz,
                                                 mEvalData.PruefListe,
                                                 TAktion.akKeine,
                                                 Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)));
                            // MS 11.02.2021
                            // "sp" ist die Schleifenvariable der Sprachen
                            // Die Wirkstoffe nur einmal drucken, also wenn "sp" = 0 ist, oder wenn die Wirkstoffe in die PB eingebunden werden sollen.
                            mWirkstoffeEinbindeninPB := TKundeEx.StaticWirkstoffeInPB(mKundeInZeile.Nummer);

                            // Alte Formulare löschen
                            // Formulare nur beim ersten Sprachen-Durchlauf prüfen
                            if (sp = 0)
                            then CheckFormulare(mLadisPruefSatz,
                                                mKundeInZeile.Nummer,
                                                mNeuErstelltePB);

                            if (sp = 0)
                            or mWirkstoffeEinbindeninPB
                            then CheckWirkstoff(mEvalData,
                                                mLadisPruefSatz,
                                                mDrucker4.WirkstoffListPDF, // mWirkStoff_PDF_List,
                                                mKundeInZeile,
                                                mAnSatz,
                                                mWirkstoffeEinbindeninPB);

                            // MS 23.11.2021
                            // "sp" ist die Schleifenvariable der Sprachen
                            // Die Bruker-Daten nur einmal drucken, also wenn "sp" = 0 ist
                            if (sp = 0)
                            then CheckBruker( mEvalData,
                                              mLadisPruefSatz,
                                              mDrucker4,
                                              mKundeInZeile,
                                              mAnSatz,
                                              true  // MitInfo -> Wenn Fehler auftritt
                                              );

                            // Die Routine "DruckePruefBericht2" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.
                            // Nur die aktuelle Sprache übergeben.
                            DruckePruefBericht2(true,
                                                false,
                                                mKundeInZeile.Nummer,
                                                Data,
                                                mLadisPruefSatz,
                                                mAnSatz,
                                                mDrucker4,
                                                BestimmeAutoXML(mKundeInZeile),
                                                (Sender = PbDruckButton),
                                                mAktuelleSprache,
                                                mSeite); // PB-pdf
                            Dr4;

                            for j := 0 to fKundenToExcelPB.Count - 1
                            do begin
                              mExportToExcelNevis := (fKundenToExcelPB.Objects[j] as TExportToExcelNevis);
                              mExportToExcelNevis.MakeExcel(Main.CurrentConString, mDrucker4.Titel);
                            end;

                            DoCsvDatei(fKundeEx);
                            DoPollenCsvDatei(fKundeEx);
                          finally
                            fKundenToCsvPB.Clear;
                            FreeAndNil(fKundenToExcelPB);
                            mDrucker4.Free;
                            mDrucker4 := nil;
                          end;

                          // Prüfen, ob die Analyse das Flag „AdditionalInfo“ gesetzt ist.
                          if (mAnSatz.AdditionalInfo = 1)
                          // Das Flag „AdditionalInfo“ ist in den Stammdaten der Analyse gesetzt.
                          // Prüfen, ob der Kunde AI für die Analyse explizit ausschließt.
                          and not fKundeEx.KundeAnalyseKeinAI(mKundeInZeile.Nummer,Data.PruefAuftrag[i].Art)
                          then mAiArr[i] := 1; // gleich noch AI erstellen

                          // MS 04.06.202  1 Feld zum Weglassen der AI im Kunden-Stamm eingebaut
                          if (not fKundeEx.ZusatzInfoWeglassen(mKundeInZeile.Nummer))
                          then begin
                            // MS 16.12.2020
                            // Die AI koennen auch manuell bestimmt werden.
                            // Das passiert für die C13 nicht in Ladis, sondern extern.
                            // Es werden bis zu drei Kennz-Zahlen fuer die Zusatzinformationen in eine DB-Tabelle geschrieben,
                            // die dann in Ladis ausgelesen wird.
                            TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
                            mHatZusatzInfoC13[i] := (TC13data.StaticFindZusatzInfo(mPI64,mAnSatz.Nummer));
                            // MS 05.01.2021
                            // Die AI koennen jetzt auch manuell bestimmt werden.
                            mHatStandardZusatzInfo[i] := TZusatzInfo.StaticFindZusatzInfo(DataDB.MainCon,
                                                                                          Vali(getPI_Nr),
                                                                                          i);
                          end;//if

                          TPerformanceInfoData.StaticErstelleZeitpunktPB(Vali(getPI_Nr),
                                                                         mLadisPruefSatz.Analyseart,
                                                                         mLadisPruefSatz.ULfd,
                                                                         Calls.ZugriffKomplettName,
                                                                         TConvertDatum.StaticIntDateToDateTime(Data.PruefAuftrag[i].PBDat),
                                                                         DataDB.MainCon);
                          mMesswertPara.Clear;
                          mMesswertPara.Values['Status'] := IntToStr(integer(TMesswertInfoStatus.misErledigt));
                          TMesswertInfoDB.StaticUpdateMesswertInfo(Vali(getPI_Nr),
                                                                   i,
                                                                   TMesswertInfoStatus.misInLadisEingetragen,
                                                                   mMesswertPara);
                        end;
                    end; // end of case
                  end; // end of if sn>0 then
                end; // end of if Data.PruefAuftrag[i].FuerKunde=k
                //
              end; // end of if fk[i]=1
            end; // END FOR...
            //
            // MS 10.04.2018
            // Zurzeit nur zugewiesen, wenn PrNr = 4 ist!
            if Assigned(mDrucker4) then
            begin
              mDrucker4.ZielTyp := mPOA_ZielTyp;
              mDrucker4.Sprachen := mSprachenListePB;
              Dr4;
              mDrucker4.Free;
              mDrucker4 := nil;
            end;

            // MS 05.05.2018 Beginn
            // Bei PrNr 4 + 5 muss die Sprach-Schleife durchlaufen werden
            // und die aktuelle Sprache wird der Druckroutine als Parameter übergeben.
            // Bei allen anderen nicht. Daher (Sprach-) Schleife beenden.
            if not(mPrNr in [4, 5]) then
              break;
            // MS 05.05.2018 Ende
          end; // for Sprachen
          //
        end; // if...
      end; // FOR ...
      //
      if mDrucker <> nil then
      begin
        if mDrucker.PrintPageNr = 0 then
        begin
          mDrucker.NoPrint;
          ZurInfo(gx('2825:Es ist nichts zu drucken.'));
        end
        else
        begin
          SetPrinterNr(2); // nun auf normalen Drucker umschalten
          mDrucker.ZielTyp := mPOA_ZielTyp;
          mDrucker.Sprachen := mSprachenListePB;
          mDrucker.Preview;
        end;
        mDrucker.Free;
      end;
      //
      for i := 1 to MaxPruefAuftrag do
      begin
        GetAnalyseart(Data.PruefAuftrag[i].Art, mAnSatz);
        GetKunde(GetKuNrFuerAuftrag(i, Data), mKundeInZeile);

        if (mAiArr[i] = 1)
        or mHatZusatzInfoC13[i]
        or mHatStandardZusatzInfo[i]
        then
        begin // nur bei diesen ausgewählten Analysen eine AI erstellen, falls notwendig (Graubereich)
          if fArchivMj = 0 then
            sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
          else
          begin
            OpenArchiv(fArchivMj);
            sn := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i))
          end;
          //
          if (sn > 0) or mHatZusatzInfoC13[i] or mHatStandardZusatzInfo[i] then
          begin
            if fArchivMj = 0 then
            begin
              fSeek(fPruef, sn);
              fRead(fPruef, mLadisPruefSatz);
            end
            else
            begin
              fSeek(fArPruef, sn);
              fRead(fArPruef, mLadisPruefSatz);
            end;

            if not(mHatZusatzInfoC13[i] or mHatStandardZusatzInfo[i])
            then begin
              b := CheckPruefsatzAI(mLadisPruefSatz, mAnSatz);
//              b := false;
//
//              for k := 1 to AnSatz.AnzahlWerte do
//              begin
//                if PSatz.Messwert[k].Eingetragen <> 2
//                then begin
//                  if PSatz.BestGrenzen[k].Eingetragen <> 27
//                  then begin
//                    if (PSatz.Messwert[k].Wert > 0)
//                    and (PSatz.Messwert[k].Wert < AnSatz.Teil[k].MaxWertNbV)
//                    then b := true;
//                  end
//                  else begin
//                    if (PSatz.Messwert[k].Wert > 0)
//                    and (PSatz.Messwert[k].Wert < PSatz.BestGrenzen[k].MaxWertNb)
//                    then b := true;
//                  end;
//
//                  if b
//                  then break;
//                end;
//              end; // for
            end; // if

            if b or mHatZusatzInfoC13[i] or mHatStandardZusatzInfo[i] then
            // noch einmal nachsehen, ob Kunde einen AI haben will
            begin
              GetKunde(GetKuNrFuerAuftrag(i, Data), mKuSatz);

              if mKuSatz.KeinAi = 1
              // 1=keine AI erstellen
              then b := false;
            end;

            if b or mHatZusatzInfoC13[i] or mHatStandardZusatzInfo[i] then
            begin
              mPOA_ZielTyp := TZielTyp.ztPDF;
              mDrucker4 := TDru.create(); // AI-PDF
              mDrucker4.MsgWin := Handle;
              mDrucker4.ProbenAnalysenListePtr := ProbenAnalysenListe;
              mDrucker4.Reset(4);
              mDrucker4.KundenIndex := 0;
              mDrucker4.Titel := cxPI + GetPiKey(mLadisPruefSatz.PiDat, mLadisPruefSatz.PiLfd) + gx('2826:-AI') + GetPiKey(mLadisPruefSatz.PBDat, mLadisPruefSatz.PBLfd);
              // zuerst PI 30.06.2009
              mDrucker4.Sprachen := mSprachenListePB;
              // MS 28.03.2018 Beginn
              // Die Routine "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.(Hier nil)
              DruckePruefBericht(true,
                                 true,
                                 mKuSatz.Nummer,
                                 Data,
                                 mLadisPruefSatz,
                                 mAnSatz,
                                 mDrucker4,
                                 (Sender = PbDruckButton),
                                 nil,
                                 mSeite); // AI-pdf
              // MS 28.03.2018 Ende
              Dr4;
              mDrucker4.Free;
              mDrucker4 := nil;
            end;
          end; // if sn>0 then
        end; // if AiArr[i]=1
      end; // end for

      // Fehler bei Heristo vorhanden?
      if mHeristoFehlerListe.Count > 0
      then LadisMessage(mHeristoFehlerListe.Text);

      if (fHoneytraceSammelList.Count > 0)
      then begin
        for I := 0 to fHoneytraceSammelList.Count - 1
        do begin
          mHoneytracePtr := TProbenAnalyse(fHoneytraceSammelList[i]);
          if fProbeManager.ProbeData.LadeProbenAnalysePI_Ulfd(mHoneytracePtr.PI,
                                                              mHoneytracePtr.Ulfd,
                                                               [], // Keine PDF- ober Json-Daten laden
                                                             [THoneytraceActive.htaAktiv])
          then begin
            // Alle bisherigen Honeytrace-Datensaetze mit der ID des Probenanalysen-Datensatzes auf inaktiv setzen.
            fProbeManager.ProbeData.U_HoneytraceActiveByFK(fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                                           Integer(THoneytraceActive.htaNichtAktiv));
            // Neuen Honeytrace-Datensatz anlegen. Das Active-Flag wird gesetzt.
            fProbeManager.ProbeData.I_Honeytrace(fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                                 mHoneytracePtr.HontraceJsonData,
                                                 ExtractFilePath(mHoneytracePtr.HoneytraceJsonName),
                                                 ExtractFileName(mHoneytracePtr.HoneytraceJsonName),
                                                 Calls.ZugriffKomplettName,
                                                 now // AngelegtAm
                                                 );
          end;//if
        end;//for
        fHoneytraceSammelList.Clear;
      end;//if

      if (mPrNr in [4, 5])
      then begin
        mEvalData.Probe.LadisProbe := Data;
        mEvalData.MessageWin := Handle;
        // PostMessage sendet die Daten "mEvalData" fÃ¼r die Synchronisation der DB
        SendMessage(Application.MainFormHandle,
                    cOnEvalDB_Call,
                    integer(mEvalData),
                    integer(cEvalDataFreeMem));
      end; // if
    finally
      if not(mPrNr in [4, 5])
      then mEvalData.Free;

      if Assigned(mDrucker4)
      then mDrucker4.Free;

      if Assigned(mSprachenListePB)
      then mSprachenListePB.Free;

      if Assigned(mAktuelleSprache)
      then mAktuelleSprache.Free;

      if Assigned(mPSatzFehlerInfo)
      then mPSatzFehlerInfo.Free;

      if Assigned(mHeristoFehlerListe)
      then mHeristoFehlerListe.Free;

      if Assigned(mTmpListe)
      then mTmpListe.Free;

      FreeAndNil(mMesswertPara);
    end;
    //
    Load; // zeigt alles neu an

    if F_PB_PruefenInXML.Count > 0
    then EntfernePIausVersandDaten();

    if Trim(FPI_XML_Data.PI) <> ''
    then FPI_XML_Data.ErstelleXML02;

    // MS 13.06.2019
    if Assigned(F_Heristo)
    and (F_Heristo.ImportListe.Count > 0)
    // Dateien für Import in Heristo erstellen.
    then F_Heristo.ErstelleVersandDaten();

    // MS 11.03.2020
    // PB-Daten für Excel werden in "fKundenToExcelPB" in Message-Procedure "OnExportForNevisExcel" gesammelt.
    // Im Moment allerdings nur für Kunde "Apisol", der die Daten in seiner Software "Nevis" einliest
    if Assigned(fKundenToExcelPB)
    then begin
      // Excel-Dateien fuer die Kunden in "fKundenToExcelPB" erstellen.
      for i := 0 to fKundenToExcelPB.Count - 1
      do begin
        mExportToExcelNevis := (fKundenToExcelPB.Objects[i] as TExportToExcelNevis);
        mExportToExcelNevis.MakeExcel(Main.CurrentConString, mExcelDateiname);
      end; //for
    end;//if

    DoCsvDatei(fKundeEx);
    DoPollenCsvDatei(fKundeEx);
    CheckEmailPB_Aenderung(mNeuErstelltePB,
                           TPruefSatz.StaticGetPB(mLadisPruefSatz.PbDat,mLadisPruefSatz.PbLfd));
  finally
    mNeuErstelltePB.Free;
    mCheckedKomplettPDF.Free;
    mWirkstoff_PDF_List.Free;

    if Assigned(F_Heristo)
    then FreeAndNil(F_Heristo);

    if Assigned(fKundenToExcelPB)
    then FreeAndNil(fKundenToExcelPB);

    F_PB_PruefenInXML.Free;
    FreeAndNil(FPI_XML_Data);
    PdfDruckButton.Enabled := true;
    PbPdfDruckButton.Enabled := true;
    PbDruckButton.Enabled := true;
  end;
end;

procedure TProbeEin.PBNummeraufNullsetzen1Click(Sender: TObject);
var
  i, z, sn, Control: integer;
  PrSatz: PruefType;
begin
  WinClr('PB-Nummer auf Null setzen');
  WinSet('Soll diese PB-Nummer wirklich auf 0 gesetzt werden?');
  WinShowIcon(3, 3, Control);
  if Control <> 0 then
    exit;
  if fArchivMj <> 0 then
    exit;
  z := 0;
  for i := 1 to MaxPruefAuftrag do
    if (Data.PruefAuftrag[i].Art > 0) and // belegter Auftrag
      (Data.PruefAuftrag[i].PruefErgebnis in [1 .. 3]) and // fertig bewertet
      (Data.PruefAuftrag[i].PBDat > 0) and // PB ex.
      (i >= ErgebnisGrid.Selection.Top) and // zusätzlich ab 22.06.06
      (i <= ErgebnisGrid.Selection.Bottom) then
    begin
      Data.PruefAuftrag[i].PBDat := 0;
      Data.PruefAuftrag[i].PBLfd := 0;
      SaveProbe(fSatzNr,
                Data,
                ProbenAnalysenListe);
      sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, i));
      if sn > 0 then
      begin
        fSeek(fPruef, sn);
        fRead(fPruef, PrSatz);
        PrSatz.PBDat := 0;
        PrSatz.PBLfd := 0;
        if Data.PruefAuftrag[i].Art > 0 then
        begin
          // MS 13.02.2018 >>>
          // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
          // if Assigned(FUniLabSql) then
          // FUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,Data.PruefAuftrag[i].Art,PrSatz,false)
          // else
          // <<< MS 13.02.2018
          GetBestGrenzen(Data.PruefAuftrag[i].Art, PrSatz, false);
          // MD 23.05.2012
        end;

        fSeek(fPruef, sn);
        fWrite(fPruef, PrSatz);
        z := z + 1;
      end;
    end;
  ZurInfo(Stri(z) + ' Zeilen geändert.');
end;

procedure TProbeEin.PBSpracheClick(Sender: TObject);
begin
  // Hier Probe abspeichern
  // if Sender = nil then exit;
  // data.PBSprache:= PBSprache.itemindex;
  // if Archivmj > 0
  // then SaveArProbe(snr,Data)
  // else SaveProbe(snr, Data);
end;

procedure TProbeEin.PiProbenbegleitschein1Click(Sender: TObject);
var
  Drucker: TDru;
  Stl: TStringlist;
  mDruckData: ProbenType;
  mProbe: TProbe;
  mPruefArr: PPruefArrayType;
begin
  SaveButtonClick(Sender);

  if (fArchivMj > 0) then
    // SaveButtonClick wurde nicht ausgeführt.
    // Prognose auf jeden Fall ausführen.
    TPrognose.StaticDoPrognose(Data,
                               Zugriff.Nummer,
                               false // Kein Protokoll
                               );
  Stl := nil;
  PaNrVergeben(Stl); // ohne Rückgabe der Liste
  Drucker := TDru.create();
  Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
  Drucker.Reset($10); // geä. wg. Druck mit Archivierung
  Drucker.Titel := gx('2806:PI-Begleitschein');
  // Drucker.Titel:= Format('PBG-%s-%s',[GetPiKey(Data.PIDat,Data.PILfd),Strip(KuSatz.KKuerzel)]);
  //
  { DONE -cDruckeProbenBegleitscheine : DruckeProbenBegleitscheine }

  mProbe := TProbe.create;
  new(mPruefArr);
  try
    FillChar(mPruefArr^, Sizeof(mPruefArr^), 0);
    Calls.LoadPruefArr(Data, mPruefArr);
    mProbe.LadisProbe := Data;
    mProbe.FuellePruefauftragsListe(mPruefArr);
    // Nach Termin Sortieren
    mProbe.SortTermin;
    // Sortierte Daten an Druck-Routine uebergeben
    DruckeProbenBegleitscheine(Data, Drucker, true, 0, mProbe);
    // alle Scheine drucken, pro Laborgruppe ein Blatt
  finally
    Dispose(mPruefArr);
    FreeAndNil(mProbe);
  end;

  // Drucker.Preview;                                                            //XF 16.06.2014 Nicht Preview sondern PreviewModal
  Drucker.PreviewModal;
  Drucker.Free;
  // MD 13.06.2013 Beginn
  Data.DruckKz := Data.DruckKz or cPGS_DruckKz;

  SaveButtonClick(Sender);
  // MD 13.06.2013 Ende

  // XF 26.08.2014 Beginn
  // -->  PANummerabschliessen1Click(Sender);
  // XF 26.08.2014 Ende
end;

procedure TProbeEin.PiProbenPruefauftragButtonClick(Sender: TObject);
var
  Drucker: TDru;
  i, sn: integer;
  FaSatz: FaktuType;
  Stl: TStringlist;
  mEvalData: TEvalData;
  mPA_Bemerkung: string;
  mMerkListe: TProbenAnalysenListe;
  mProbenAnalysePtr: TProbenAnalyse;
  j, mIndex: Integer;
  mBeachten: integer;
  mPruefSatz: TPruefsatz;
begin
  if CheckZugriffT(110) = false
  then begin
    Load;
    Merk := Data;
    exit;
  end;

  if not fProbeManager.CheckProbe(Data,
                                  not srcProbeEx.DataSet.FieldByName('PruefauftragGedrucktAm').IsNull,
                                  Handle,
                                  [chkPAgegenKundeNr],
                                  // Info-Fenster nur bei Fehler zeigen
                                  true // aInfoNurbeiFehler
                                  )
  then begin
    btnProbenCheck.Click;
    exit;
  end;

  if mtPA.State in [dsInsert,dsEdit]
  then mtPA.Post;

  PiPruefauftragButton.Enabled := false;
  Stl := TStringlist.create;
  mMerkListe := TProbenAnalysenListe.create;
  try
    try
      mMerkListe.AddRange(ProbenAnalysenListe);
      SaveButtonClick(Sender);
      // hier die aktuelle PA-Nummer dieses Kunden für "heute" suchen.
      // eine PA-Nr wird für max. 1 Tag, dann aber für alle PBs dieses Kunden vergeben.
      // eine PA-Nr für Nachuntersuchungen (z.B. nä.Tag) wird extra vergeben
      PaNrVergeben(Stl); // Rückgabe der Liste der verwendeten PaNummern
      Drucker := TDru.create();
      try
        Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
        Drucker.Titel := gx('2808:Prüfauftrag ') + Strip(Data.Charge1);
        // MS 27.03.2026
        // In den Systemeinstellungen wurde ein eigener Druck-Slot für PA eingestellt, der auf das Array WFix.DruckerAnschluss zielt.
        // Mit Archivierung $10
        Drucker.Reset(cArchivierung or cPA_DruckSlot);
        fPA_ProbenAnalyseListe.Clear;
        mtPA.DisableControls;
        fMerkPA := mtPA.FieldByName('PA').AsInteger;
          //MS 06.03.2025
//            „DruckeProbenPruefauftrag“ wird nachfolgend zweimal aufgerufen.
//            Dabei werden alle PI-Datensätze, die zu FaSatz.PaNr gehören, ermittelt.
//            Beim ersten Mal wird nicht gedruckt, sondern die Daten nur gesammelt,
//            was durch das Argument „TPruefauftragModus.pamDatensammeln“ erreicht wird.
//            Im nächsten Schritt wird die Procedure „DoProbenAnalysePA“ aufgerufen, die die gesammelten Datensätze in die Datenbank schreibt.
//            Beim zweiten Mal wird tatsächlich gedruckt, was durch das Argument „TPruefauftragModus.pamDruck“ erreicht wird.
//            Anfangs wurde das Sammeln und das Drucken in einem Aufruf von „DruckeProbenPruefauftrag“ durchgeführt
//            und danach die Procedure „DoProbenAnalysePA“ bzw. ein Thread zum Schreiben der Daten in die Datenbank gestartet.
//            Gelegentlich kam es aber dabei vor, dass der Druck in Ordnung war, aber Ladis später abstürzte,
//            weswegen die Daten nicht in die Datenbank geschrieben wurden.
//            Deswegen werden das Schreiben der Daten in die Datenbank und das Drucken nun getrennt ausgeführt.
        for i := 0 to Stl.Count - 1 do
        begin
          sn := FaktuVz.ReadInt(Vali(Stl[i]));
          if sn > 0 then
          begin
            fSeek(fFaktu, sn);
            fRead(fFaktu, FaSatz);

            if FaSatz.FaktuDat > 0
            then mBeachten := 2 // nur alte
            else mBeachten := 3;// auch neue hinzufügen

            // Nicht drucken, sondern nur in Liste sammeln
            DruckeProbenPruefauftrag( FaSatz.PaNr,
                                      FaSatz.KuNr,
                                      mBeachten,
                                      Data.PiDat,
                                      Drucker,
                                      DoBemerkungPA,
                                      fProbeManager.GetPIPA_Bemerkung,
                                      fProbeManager.SpeicherProbenAnalyse, // TSaveProbenAnalysenListe
                                      ProbenAnalysenListe,
                                      fProbeManager.HoleProbenAnalysePA_BemerkungDB,
                                      nil, // DoPruefauftragGedrucktAm,
                                      TPruefauftragModus.pamDatensammeln
                                      );
          end
          else LadisMessage(Format('PA: %d nicht gefunden!', [Vali(Stl[i])]));
        end; // for

        fPA_ProbenAnalyseListe.SortPI_Ulfd();
        fPA_ProbenAnalyseListe.AddPruefSaetze(Data);
        // Gesammelte Daten in Datenbank schreiben.
        fProbeManager.DoProbenAnalysenPA(fPA_ProbenAnalyseListe,
                                         Zugriff.Nummer,
                                         getPI_Nr,
                                         Handle);
        ProbenAnalysenListe.SyncAltPAzuPA;
        ProbenAnalysenListe.SyncAltKundeNrZuKundeNr;

        for i := 0 to Stl.Count - 1 do
        begin
          sn := FaktuVz.ReadInt(Vali(Stl[i]));
          if sn > 0 then
          begin
            fSeek(fFaktu, sn);
            fRead(fFaktu, FaSatz);

            if FaSatz.FaktuDat > 0
            then mBeachten := 2 // nur alte
            else mBeachten := 3;// auch neue hinzufügen

            // Nur drucken und nicht in Liste sammeln
            DruckeProbenPruefauftrag( FaSatz.PaNr,
                                      FaSatz.KuNr,
                                      mBeachten,
                                      Data.PiDat,
                                      Drucker,
                                      nil, //DoBemerkungPA,
                                      fProbeManager.GetPIPA_Bemerkung,
                                      nil, // fProbeManager.SpeicherProbenAnalyse, // TSaveProbenAnalysenListe
                                      nil, // ProbenAnalysenListe,
                                      nil, // fProbeManager.HoleProbenAnalysePA_BemerkungDB,
                                      DoPruefauftragGedrucktAm,
                                      TPruefauftragModus.pamDruck
                                      );
          end
          else LadisMessage(Format('PA: %d nicht gefunden!', [Vali(Stl[i])]));
        end; // for

        SetPruefauftragGedruckt;
        Drucker.Preview;
      finally
        Drucker.Free;
      end;

  //    Data.DruckKz := (Data.DruckKz or cPruefauftraDruckKz) and $7;

      srcProbeEx.DataSet.Locate('PI',getPI_Nr,[]);
      TProbeDelThread.StaticExecuteLock.Acquire;
      try
        srcProbeEx.DataSetEdit;
        if (srcProbeEx.DataSet.State in [dsInsert,dsEdit])
        then begin
          srcProbeEx.DataSet['PruefauftragGedrucktAm'] := now;
          srcProbeEx.DataSet['PruefauftragGedrucktVon'] := Calls.ZugriffKomplettName;
          srcProbeEx.DataSet.Post;
          srcProbeEx.DataSetEdit;
        end;
      finally
        TProbeDelThread.StaticExecuteLock.Release;
      end;

//      if (ArchivMj > 0)
//      then begin
//        Merk.DruckKz := (Data.DruckKz or cPruefauftragDruckKz);
//        SaveArProbe(snr, Merk);
//        Load;
//      end;//if

      DoMemTablePA;
      SaveButtonClick(Sender);
      Load;
    finally
      mtPA.EnableControls;
      PiPruefauftragButton.Enabled := true;
      mMerkListe.Free;
      Stl.Free;
    end;
  except
    on E:Exception
    do begin
      TraceEx('Exception in  PiProbenPruefauftragButtonClick'+#13#10+E.Message, gTraceNummern);
      raise ELadisException.Create('PiProbenPruefauftragButtonClick'+#13#10+E.Message);
    end;
  end;
end;

procedure TProbeEin.Pollenanalyseansehen1Click(Sender: TObject);
var
  mPoaNr: string;
  i, mNr, von, bis: integer;
  mIndexList01: TStringlist;
  mIndexList02: TStringlist;
  mMeldungen: TStringlist;
  mPoaGefunden: boolean;
begin
  mPoaGefunden := false;
  if Assigned(FShowPDF) then
    FShowPDF.Close;

  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  mIndexList01 := TStringlist.create;
  mMeldungen := TStringlist.create;
  try
    if bis > MaxPruefAuftrag then
      bis := MaxPruefAuftrag;
    for i := von to bis do
    begin
      if Data.PruefAuftrag[i].POA > 0 then
      begin
        if not TPollenanalyseData.StaticIsAbgeschlossen
          (Data.PruefAuftrag[i].POA, DataDB.MainCon) then
        begin
          LadisMessage('Pollenanalyse "' + IntToStr(Data.PruefAuftrag[i].POA) +
            '" ist nicht abgeschlossen.' + #13#10 +
            'Daher gibt es auch noch kein PDF!', mtWarning);
          exit;
        end;

        mPoaGefunden := true;
        if mIndexList01.IndexOf(IntToStr(Data.PruefAuftrag[i].POA)) < 0 then
        begin
          mIndexList02 := TStringlist.create;
          mIndexList02.Values['PI'] := GetPiKey(Data.PiDat, Data.PiLfd);
          mIndexList02.Values['Referenz'] := IntToStr(Data.PruefAuftrag[i].POA);
          mIndexList02.Values['Art'] := IntToStr(Data.PruefAuftrag[i].Art);
          mIndexList01.AddObject(IntToStr(Data.PruefAuftrag[i].POA),
            mIndexList02);
        end;
      end;
    end;

    FShowPDF := TPollenanalyseData.StaticPrepMultiPDF(self, mIndexList01,
      mMeldungen, DataDB.MainCon);
    if Assigned(FShowPDF) then
    begin
      FShowPDF.Show;
      if FShowPDF.pDateinamen.Count = 0 then
        LadisMessage
          ('Es gibt keine Pollenanalysen für die ausgewählten Analysen!',
          mtInformation);
    end;

    if (mMeldungen.Count > 0) then
      LadisMessage(mMeldungen.Text, mtWarning)

  finally
    for i := 0 to mIndexList01.Count - 1 do
      mIndexList01.Objects[i].Free;
    mIndexList01.Free;
    mMeldungen.Free;
  end;
end;

procedure TProbeEin.PollenanalysenPruefenClick(Sender: TObject);
var
  mPI64: Int64;
  mProbeGeaendert: boolean;
begin
  TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
  PollenanalysePruefen(mPI64, 1, MaxPruefAuftrag,
    [TPollenanalyseSuchResult.poaGefunden,
    TPollenanalyseSuchResult.poaReferenzNichtGefunden,
    TPollenanalyseSuchResult.poaGroessereReferenzGefunden,
    TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF,
    TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier,
    TPollenanalyseSuchResult.poaKeineVorgesehen], true, // aFertigePruefen
  [TSprache.Deutsch, TSprache.Englisch], mProbeGeaendert // Hier nur Dummy
    );
end;

function TProbeEin.PollenanalysePruefen(aPI: Int64; aVon, aBis: integer; aMeldungPOA: array of TPollenanalyseSuchResult; aFertigePruefen: boolean; aSprachen: array of TSprache; var aProbeGeaendert: boolean): Boolean;
var
  i: integer;
  mPoaSollteVorhandenSein: boolean;
  mAnsatz: AnalyseType;
  mFehlerMeldungen: TStringlist;
  mMeldungen: TStringlist;
  mPOA: Cardinal;
  mMaxPOA: Cardinal;
  mSuchResult: TPollenanalyseSuchResult;
  // ------------------------
  procedure DoMeldung(const aText: string; aMeldungen: TStringlist);
  begin
    if (Trim(aText) = '') then
      exit;

    if (aMeldungen.IndexOf(aText) = -1) then
      aMeldungen.Add(aText);
  end;

// ------------------------
begin
  aProbeGeaendert := false;
  mPoaSollteVorhandenSein := false;
  mFehlerMeldungen := TStringlist.create();
  mMeldungen := TStringlist.create();
  try
    result := true;
    for i := aVon to aBis do
    begin
      if (Data.PruefAuftrag[i].Art <= 0) then
        continue;

      mPOA := Data.PruefAuftrag[i].POA;
      GetAnalyseart(Data.PruefAuftrag[i].Art, mAnsatz);

      if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaMussVorhandenSein,aMeldungPOA) and (mPOA <= 0) and (mAnsatz.POA_Erlaubt) then
      begin
        DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mFehlerMeldungen);
        mFehlerMeldungen.Add('Keine POA gesetzt!');
        mFehlerMeldungen.Add('In den Stammdaten ist der Haken');
        mFehlerMeldungen.Add('für die Pollenanalyse gesetzt!');
        mFehlerMeldungen.Add('Daher muss im Auftrag eine POA vorhanden sein!');
        continue;
      end; // if

      if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaMussAbgeschlossenSein,aMeldungPOA) and (mPOA > 0)
      and (mAnsatz.POA_Erlaubt)
      and not TPollenanalyseData.StaticIsAbgeschlossen(mPOA, DataDB.MainCon) then
      begin
        DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mFehlerMeldungen);
        mFehlerMeldungen.Add(Format('POA %s ist nicht abgeschlossen',[IntToStr(mPOA)]));
        continue;
      end; // if

      if ((Data.Abgeschlossen = 0) or aFertigePruefen)
      // and ((Data.PruefAuftrag[I].Status in [0,1])or aFertigePruefen)
      // and (mPOA > 0)
      and mAnsatz.POA_Erlaubt
      then begin
        // Flag, ob eine POA in der Probe vorhanden sein sollte
        mPoaSollteVorhandenSein := mPoaSollteVorhandenSein or (mAnsatz.POA_Erlaubt);

        mMaxPOA := mPOA;
        { DONE : TPollenanalyseData.StaticPruefVersion }
        mSuchResult := TPollenanalyseData.StaticPruefVersion(mPOA,
                                                             mMaxPOA,
                                                             aPI,
                                                             aSprachen,
                                                             [TZielTyp.ztPDF, TZielTyp.ztDrucker],
                                                             DataDB.MainCon);

        if (mFehlerMeldungen.Count > 0)
        // Leerzeile zwischen den Analysen
        then
          mFehlerMeldungen.Add('');

        if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaReferenzNichtGefunden,aMeldungPOA)
        and (mSuchResult = TPollenanalyseSuchResult.poaReferenzNichtGefunden)
        // Referenz nicht gefunden
        then begin
          DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mFehlerMeldungen);
          DoMeldung(Format('POA %s', [IntToStr(mPOA)]), mFehlerMeldungen);
          mFehlerMeldungen.Add('Nicht in DB gefunden!');
          // Da keine Referenz gefunden wurde, sind die weiteren Prüfungen überflüssig.
          continue;
        end; // if

        if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaGroessereReferenzGefunden, aMeldungPOA)
        and (mSuchResult = TPollenanalyseSuchResult.poaGroessereReferenzGefunden)
        // Abweichende Referenz gefunden
        then
        begin
          if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaAutoSet, aMeldungPOA)
          then
          begin
            // Es wurde eine größere Referenz gefunden.
            // Diese wird eingetragen.
            // Eine Meldung wird nicht ausgegeben
            Data.PruefAuftrag[i].POA := mMaxPOA;
            aProbeGeaendert := true;
          end
          else
          begin
            // Es wurde eine größere Referenz gefunden.
            // Diese wird eingetragen.
            // Eine Meldung wird ausgegeben
            Data.PruefAuftrag[i].POA := mMaxPOA;
            aProbeGeaendert := true;
            DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mFehlerMeldungen);
            // DoMeldung(Format('POA %s',[IntToStr(mPOA)]), mFehlerMeldungen);
            mFehlerMeldungen.Add(Format('Abweichende POA gefunden!',[IntToStr(mMaxPOA)]));
            mFehlerMeldungen.Add(Format('Eingetragene POA: %s --- Gefundene POA %s',[IntToStr(mPOA), IntToStr(mMaxPOA)]));
          end; // if
        end; // if

        if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF, aMeldungPOA)
        and (mSuchResult = TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF)
        // Keine Daten für das Erstellen eines PDFs gefunden
        then
        begin
          DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mFehlerMeldungen);
          DoMeldung(Format('POA %s', [IntToStr(mPOA)]), mFehlerMeldungen);
          mFehlerMeldungen.Add('Keine PDF-Daten gefunden!');
        end; // if

        if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier,aMeldungPOA)
        and (mSuchResult = TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier)
        // Keine Daten für das Erstellen eines PDFs gefunden
        then begin
          DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mFehlerMeldungen);
          DoMeldung(Format('POA %s', [IntToStr(mPOA)]), mFehlerMeldungen);
          mFehlerMeldungen.Add('Keine Daten für Papierdruck gefunden!');
        end; // if

        if FindPoaMeldeTyp(TPollenanalyseSuchResult.poaGefunden, aMeldungPOA)
        and (mSuchResult = TPollenanalyseSuchResult.poaGefunden)
        // Referenz wurde gefunden und ist ok.
        then
        begin
          DoMeldung(Format('Analyse "%s"', [Strip(mAnsatz.Oberbegriff)]),mMeldungen);
          DoMeldung(Format('POA %s', [IntToStr(mPOA)]), mMeldungen);
          mMeldungen.Add(Format('Mit POA %s ist alles OK', [IntToStr(mPOA)]));
        end; // if
      end; // if
    end; // for

    if (Length(aMeldungPOA) > 0) then
    begin
      if (mMeldungen.Count > 0) and (mFehlerMeldungen.Count > 0)
      then LadisMessage([Trim(mMeldungen.Text), mFehlerMeldungen.Text,'Bitte sprechen Sie ggf. die Kollegen der zuständigen Abteilung an!'],mtInformation)
      else begin
        if (mMeldungen.Count > 0)
        then LadisMessage(mMeldungen.Text, mtInformation)
        else if (mFehlerMeldungen.Count > 0)
        then LadisMessage([mFehlerMeldungen.Text,'Bitte sprechen Sie ggf. die Kollegen der zuständigen Abteilung an!'],mtInformation)
        else if (mMeldungen.Count = 0) and (mPoaSollteVorhandenSein = false)
        and (FindPoaMeldeTyp(TPollenanalyseSuchResult.poaKeineVorgesehen,
                             aMeldungPOA))
        then LadisMessage('Für keine der Analysen ist eine Pollenanalyse vorgesehen!',mtInformation);
      end; // if
    end; // if
    result := (mFehlerMeldungen.Count = 0);
  finally
    mMeldungen.Free;
    mFehlerMeldungen.Free;
  end;
end;

procedure TProbeEin.Pollenanalysesetzen1Click(Sender: TObject);
var
  mPoaNr: string;
  mNr: Cardinal;
  mPi, mCmpPI64: Int64;
  von, bis: integer;
  mAnsatz: AnalyseType;
  i: integer;
  mMeldungen: TStringlist;
  mMaxPoaRef: Cardinal;
begin
  if Data.Abgeschlossen = 1 then
  begin
    LadisMessage('Auftrag ist abgeschlossen!', mtWarning);
    exit;
  end;

  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis - von > 0 then
  begin
    exit;
  end;

  if (Data.PruefAuftrag[von].Art <= 0) then
  begin
    LadisMessage('Analyse ist in dieser Zeile nicht gesetzt!', mtWarning);
    exit;
  end;

  GetAnalyseart(Data.PruefAuftrag[von].Art, mAnsatz);
  if not mAnsatz.POA_Erlaubt then
  begin
    LadisMessage(Format('Pollenanalyse ist für die Analyse "%d" nicht erlaubt!',[Data.PruefAuftrag[von].Art]), mtWarning);
    exit;
  end;

  if not inputquery('Pollenanalyse-Nr.', '', mPoaNr) then
    exit;

  mNr := Vali(mPoaNr);

  if (mNr > 0) then
  begin
    // Prüfe, ob die Pollenanalyse schon in der PI ist.
    for i := 1 to MaxPruefAuftrag do
    begin
      if (Data.PruefAuftrag[i].POA = mNr) and (i <> von) then
      begin
        LadisMessage('Pollenanalyse kann nur einer Analyse zugeordnet werden!', mtWarning);
        exit;
      end;
    end;

    if not TPollenanalyseData.StaticPoaExists(mNr, DataDB.MainCon) then
    begin
      LadisMessage('Pollenanalyse "' + IntToStr(mNr) + '" existiert nicht!',
        mtWarning);
      exit;
    end;

    mPi := TPollenanalyseData.StaticLadePI(mNr, DataDB.MainCon);
    TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mCmpPI64);
    if (mPi <> mCmpPI64) then
    begin
      LadisMessage('Pollenanalyse "' + IntToStr(mNr) + '" gehört nicht zu dieser PI!', mtWarning);
      exit;
    end;

    mMeldungen := TStringlist.create;
    try
      if not PruefePollenAnalyseReferenz(mNr, mPi) and (mMeldungen.Count > 0)
      then
      begin
        LadisMessage(mMeldungen.Text, mtWarning);
        exit;
      end; // if
    finally
      mMeldungen.Free;
    end;
  end;

  if (Data.PruefAuftrag[von].POA <> mNr)
  then begin
    Data.PruefAuftrag[von].POA := mNr;
    von := ErgebnisGrid.Selection.Top;
    bis := ErgebnisGrid.Selection.Bottom;

    if (von < 1)
    then von := 1;

    if (bis > MaxPruefAuftrag)
    then bis := MaxPruefAuftrag;

    SaveProbe(fSatzNr,
              Data,
              ProbenAnalysenListe);
    Load;
  end;
end;

procedure TProbeEin.popHoneytracePopup(Sender: TObject);
var
  mCol, mRow: Integer;
begin
  ErgebnisGrid.MouseToCell(Mouse.CursorPos.X,
                           Mouse.CursorPos.Y,
                           mCol,
                           mRow);
  ErgebnisGrid.Tag := mRow;
end;

procedure TProbeEin.Prov(Sender: TObject);
var
  mPi: Int64;
  mProbeGeaendert: boolean;
begin
  Application.OnHint := DoShowHint;
  mnPollenanalysesetzen.Visible := CheckZugriff(268);
  mnKorrektur.Visible := CheckZugriff(269);
  ShowHint := true;
  Main.AktStat(gx('2804:Erfassung der Probe ') + cxPI +  GetPiKey(AktDat, AktLfd));

  if (PageControl1.ActivePage = TabErgebnis)
  then begin
    Load;
    if CheckOnActivate
    then begin
      CheckOnActivate := false;
      TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPi);
      // Es wird geprüft, ob Pollenanalysen vorhanden sind
      // Falls ja, wird für die entsprechende Analyse die Pollenanalyse-Referenz eingetragen.
      // Eine Meldung wird NICHT ausgegeben.
      PollenanalysePruefen( mPi
                           ,1
                           ,MaxPruefAuftrag
                           ,[TPollenanalyseSuchResult.poaGroessereReferenzGefunden
                           , TPollenanalyseSuchResult.poaAutoSet]
                           ,false // aFertigePruefen
                           ,[TSprache.Deutsch, TSprache.Englisch]
                           ,mProbeGeaendert);
      if (mProbeGeaendert)
      then begin
        SaveProbe(fSatzNr,
                  Data,
                  ProbenAnalysenListe);
        Load;
      end; // if
    end;
  end;
end;

procedure TProbeEin.PruefApisolParameter(aProbe: ProbenType);
begin
  // if ArchivMj > 0 then
  // begin
  // fPruefSatzNr := ArPruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
  // fSeek(fArPruef,fPruefSatzNr);
  // fRead(fArPruef,fPruefSatz);
  // end
  // else
  // begin
  // fPruefSatzNr := PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
  // fSeek(fPruef,fPruefSatzNr);
  // fRead(fPruef,fPruefSatz);
  // end;

end;

procedure TProbeEin.PruefBerichtButtonClick(Sender: TObject);
var
  k, Control, sn: integer;
  st, SuchStr: astring;
  KuNr: integer;
  found: boolean;
  ComboAuswahl: TComboAuswahl;
  hSatz: ProbenType;
begin
  WinClr(gx('2811:Prüfberichte zusammenfassen'));
  WinSet(gx('2812:An dieser Stelle werden alle Prüfberichte der Proben vom ') +
    Datumstri(Data.PiDat));
  WinSet(gx(
    '2813:zusammengefaßt. Sie können vorher zwischen Briefdruck, Fax und Datei wählen.')
    );
  WinSet(gx('2814:Möchten Sie alle anstehenden Prüfberichte abrufen ?'));
  WinShowIcon(3, 3, Control);
  if Control <> 0 then
    exit;
  Application.CreateForm(TComboAuswahl, ComboAuswahl);
  ComboAuswahl.InfoLabel.Caption :=
    gx('2815:Welche Art von Prüfbericht wünschen Sie ?');
  ComboAuswahl.ComboBox.Clear;
  ComboAuswahl.ComboBox.Items.Add(gx('2816:-Abbrechen-'));
  ComboAuswahl.ComboBox.Items.Add(gx('2817:Druck auf Formular'));
  ComboAuswahl.ComboBox.Items.Add(gx('2818:Druck per Fax mit Briefkopf'));
  ComboAuswahl.ComboBox.Items.Add(gx('2819:Datei erstellen für eMail'));
  ComboAuswahl.ComboBox.ItemIndex := 1;
  ComboAuswahl.ShowModal;
  Control := ComboAuswahl.ComboBox.ItemIndex;
  ComboAuswahl.Free;
  if Control <= 0 then
    exit;
  WinClr(gx('2820:Liste der Prüfberichte'));
  for k := 0 to 2 do
  begin
    KuNr := Data.KundenNummer0;
    if k = 1 then
      KuNr := Data.KundenNummer1;
    if k = 2 then
      KuNr := Data.KundenNummer2;
    st := GetPiKey(Data.PiDat, 1);
    SuchStr := Copy(st, 1, 6);
    ProbPiVz.SearchStr(st, sn, found);
    if KuNr = 0 then
      found := false; // im 2.und 3. Durchlauf
    while found do
    begin
      if Copy(st, 1, 6) = SuchStr then
      begin
        LoadProbe(sn, hSatz);
        if (hSatz.KundenNummer0 = KuNr) or (hSatz.KundenNummer1 = KuNr) or
          (hSatz.KundenNummer2 = KuNr) then
        begin
          WinSet(cxPI + GetPiKey(hSatz.PiDat, hSatz.PiLfd) + ' ');
          // DruckePruefBericht(hSatz,
        end;
        ProbPiVz.NextStr(st, sn, found);
      end
      else
        found := false;
    end;
  end;
  WinSet(gx('2821:Ausgabe per 1=Druck/2=Fax/3=Datei : ') + Stri(Control));
  WinShowIcon(0, 1, Control);
end;

procedure TProbeEin.PruefEinzelAbbruchButtonClick(Sender: TObject);
begin
  TPruefEinzel(TButton(Sender).Owner).Close;
end;

procedure TProbeEin.PruefEinzelFormCloseQuery(Sender: TObject; var CanClose: boolean);
var
  mPruefEinzel: TPruefEinzel;
  mOk: boolean;
begin
  mOk := false;
  mPruefEinzel := TPruefEinzel(Sender);
  // Falls Korrekturen vorhanden sind, noch mal fragen, ob gespeichert werden soll.
  if fKorrekturVermerkt
  and (MessageDlg('Vermerkte Korrekturen speichern?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
  begin
    // Die Korrekturen sollen gespeichert werden.
    // ACHTUNG!
    // Es werden nicht alle Prüfungen, die sonst standardmäßig gemacht werden, durchgeführt!
    mOk := true;
    mPruefEinzel.SeiteBewerten;
    mPruefEinzel.SeiteEinpacken;
    // Den Status aus dem Korrektur-Fenster nehmen.
    mPruefEinzel.PSatz.Status := fKorrektur.grpAnalyseStatus.ItemIndex;
    // Auch im Original-Satz den Status setzen.
    fOrgProbenSatz.PruefAuftrag[ErgebnisGrid.Row].Status := fKorrektur.grpAnalyseStatus.ItemIndex;
    Data.PruefAuftrag[ErgebnisGrid.Row].Status := fKorrektur.grpAnalyseStatus.ItemIndex;
    // Analyse-Ergebnis auch im Original-Satz setzen.
    fOrgProbenSatz.PruefAuftrag[ErgebnisGrid.Row].PruefErgebnis := mPruefEinzel.PSatz.Gesamtergebnis;
    Data.PruefAuftrag[ErgebnisGrid.Row].PruefErgebnis := mPruefEinzel.PSatz.Gesamtergebnis;
    // Die PA-Nummern fehlt öfters im ProbePruefAuftrag.
    // Daher hier jetzt setzen.
    Data.PruefAuftrag[ErgebnisGrid.Row].PaNr := mPruefEinzel.PSatz.PaNr;
    // Prüfsatz speichern.
    if fArchivMj > 0 then
    begin
      fSeek(fArPruef, fPruefSatzNr);
      fWrite(fArPruef, mPruefEinzel.PSatz);
    end
    else
    begin
      fSeek(fPruef, fPruefSatzNr);
      fWrite(fPruef, mPruefEinzel.PSatz);
    end;
  end;

  // Soll der Original-Proben-Satz gespeichert werden? (Daten werden sozusagen zurückgesetzt)
  if fKorrektur.chbOriginal.Checked then
  begin
    // Den Original-Proben-Satz speichern.
    // Allerdings können Status und Ergebnis der aktuellen Prüfzeile geändert worden sein! (siehe oben)
    if fArchivMj > 0
    then SaveArProbe(fSatzNr, fOrgProbenSatz)
    else SaveProbe(fSatzNr, fOrgProbenSatz);
  end
  else if mOk then
  begin
    // Den geänderten Proben-Satz speichern.
    if fArchivMj > 0
    then SaveArProbe(fSatzNr,
                     Data,
                     ProbenAnalysenListe)
    else SaveProbe(fSatzNr,
                   Data,
                   ProbenAnalysenListe);
  end;
end;

/// Prüft, ob der Kunde einen Prüfbericht möchte.
/// In "aProbenAnalysenListe" sind alle Analysen der Probe.
/// In "aDruckListe" sind alle Analysen, die in den Prüfbericht einfließen sollen.
function TProbeEin.PruefeKomplettPB(aKunde: KundenType;aProbenAnalysenListe, aDruckListe: TProbenAnalysenListe): Boolean;
var
  mPtrPruefSatz: TPruefsatz;
  mFindKundenAnalysenListe: TProbenAnalysenListe;
  mFindKundenDruckListe: TProbenAnalysenListe;
  i: integer;
  // Probe
begin
  result := true;
  // Prüfen, ob der Kunde alle Aufträge, die ihn betreffen, in einem Prüfbericht haben möchte
  if not TKundeEx.StaticKompletterAuftragInPB(aKunde.Nummer)
  // Dem Kunden ist es egal, ob er die Prüfberichte komplett oder einzeln erhält.
  // Weitere Prüfungen sind somit überflüssig und die Routine kann verlassen werden.
  then
    exit;
  // Der Kunde möchte seine Prüfberichte komplett erhalten
  mFindKundenAnalysenListe := TProbenAnalysenListe.create();
  mFindKundenDruckListe := TProbenAnalysenListe.create();
  try
    // Alle Analysen der Probe suchen, die zu dem Kunden gehören.
    aProbenAnalysenListe.FindKundeNr(aKunde.Nummer, mFindKundenAnalysenListe);
    // Alle Analysen des Kunden aus der Druckliste suchen.
    aDruckListe.FindKundeNr(aKunde.Nummer, mFindKundenDruckListe);
    // Die Anzahl der gefundenen Analysen, die für den Kunden gedruckt werden sollen,
    // muss gleich der Anzahl der Analysen für den Kunden in der Probe sein.
    if (mFindKundenAnalysenListe.Count <> mFindKundenDruckListe.Count) then
      result := LadisJaNein([Format('Kunde: "%s"', [Strip(aKunde.Firma)]),
        'möchte seine Ergebnisse in einem Prüfbericht!', '', // Leerzeile
      'Trotzdem erstellen?']);
  finally
    mFindKundenDruckListe.Free;
    mFindKundenAnalysenListe.Free;
  end;
end;

function TProbeEin.PruefePollenAnalyseReferenz(var aPollenAnalyseReferenz: Cardinal; aPI: Int64): Boolean;
var
  mTmpRef: Cardinal;
begin
  result := true;
  if (aPollenAnalyseReferenz <= 0) then
  begin
    aPollenAnalyseReferenz := TPollenanalyseData.SuchePOAinPI(aPI);
    result := (aPollenAnalyseReferenz > 0);
  end
  else
  begin
    TPollenanalyseData.StaticPruefVersion(aPollenAnalyseReferenz, mTmpRef, aPI,
      [], // Sprachen
    [], // ZielTypen
    DataDB.MainCon);
    if (aPollenAnalyseReferenz < mTmpRef) and (mTmpRef > 0) then
      aPollenAnalyseReferenz := mTmpRef;
  end;
end;

procedure TProbeEin.PruefeProbenbezeichnungen;
var
  mFehler: TStringlist;
begin
  mFehler := TStringlist.create;
  try
    if not CheckProbenbezeichnung(Charge1, clRed) then
      mFehler.Add('"Probenbezeichnung 1" ist für den Prüfbericht zu lang!');

    if not CheckProbenbezeichnung(Charge2, clRed) then
      mFehler.Add('"Probenbezeichnung 2" ist für den Prüfbericht zu lang!');

    if not CheckProbenbezeichnung(Charge3, clRed) then
      mFehler.Add('"Probenbezeichnung 3" ist für den Prüfbericht zu lang!');

    if mFehler.Count > 0 then
      LadisMessage(mFehler.Text);
  finally
    mFehler.Free;
  end;
end;

procedure TProbeEin.ResetPruefauftragGedruckt;
begin
  // Bit 2 für Pruefauftrag-Druck auf 0 setzen
  // 253 -> Binär 1111 1101
  Data.DruckKz := Data.DruckKz and 253;
  CheckPruefauftragDruckKz;
  TProbeDelThread.StaticExecuteLock.Acquire;
  try
    srcProbeEx.DataSetEdit;
    srcProbeEx.Dataset.FieldByName('PruefauftragGedrucktAm').Clear;
    srcProbeEx.Dataset.FieldByName('PruefauftragGedrucktVon').Clear;
    srcProbeEx.Dataset.Post;
    srcProbeEx.DataSetEdit;
  finally
    TProbeDelThread.StaticExecuteLock.Release;
  end;
end;

procedure TProbeEin.RightButtonClick(Sender: TObject);
var
  nr, sn, arnr: integer;
  found, Vorwaerts: boolean;
  mj: TMonatJahr;
  st, sh, sa: astring;
  Action: TCloseAction;
  mIndex:integer;
begin
  SaveButtonClick(Sender); // speichert und legt Prüfdatensätze an
  Vorwaerts := Sender = RightButton;
  { ProbenVz.FirstStr(st,sn,found);
    while found do
    begin
    trace('probenvz: '+st+' '+Stri(sn));
    ProbenVz.NextStr(st,sn,found);
    end; }
  sh := GetProbenKey(Data.KundenNummer0, Data.PiDat, Data.PiLfd);
  nr := 0;
  arnr := 0;
  // Clear(Data,Sizeof(Data));
  // WriteDatensatz(fproben,1,Data);
  mj := GetMjAusDat(Data.PiDat);
  OpenArchiv(mj);
  st := sh;
  ArProbenVz.SearchStr(st, sn, found);
  if Vorwaerts then
  begin
    if found = false then
      ArProbenVz.FirstStr(st, sn, found);
    while found do
    begin
      if (Copy(st, 1, 8 + 6) = Copy(sh, 1, 8 + 6)) and (st > sh) then
      begin
        arnr := sn;
        sa := st;
        found := false;
      end
      else if (Copy(st, 1, 8 + 6) > Copy(sh, 1, 8 + 6)) then
        found := false
      else
        ArProbenVz.NextStr(st, sn, found);
    end;
  end
  else
  begin
    if found = false then
      ArProbenVz.LastStr(st, sn, found);
    while found do
    begin
      if (Copy(st, 1, 8 + 6) = Copy(sh, 1, 8 + 6)) and (st < sh) then
      begin
        arnr := sn;
        sa := st;
        found := false;
      end
      else if (Copy(st, 1, 8 + 6) < Copy(sh, 1, 8 + 6)) then
        found := false // nicht mehr dieser Kunde oder dieses Datum
      else
        ArProbenVz.BackStr(st, sn, found);
    end;
  end;
  st := sh;
  ProbenVz.SearchStr(st, sn, found);
  if Vorwaerts then
  begin
    if found = false then
      ProbenVz.FirstStr(st, sn, found);
    while found do
    begin
      if (Copy(st, 1, 8 + 6) = Copy(sh, 1, 8 + 6)) and (st > sh) then
      begin
        nr := sn;
        found := false;
      end
      else if (Copy(st, 1, 8 + 6) > Copy(sh, 1, 8 + 6)) then
        found := false
      else
        ProbenVz.NextStr(st, sn, found);
    end;
  end
  else // rückwärts suchen
  begin
    if found = false then
      ProbenVz.LastStr(st, sn, found);
    while found do
    begin
      if (Copy(st, 1, 8 + 6) = Copy(sh, 1, 8 + 6)) and (st < sh) then
      begin
        nr := sn;
        found := false;
      end
      else if (Copy(st, 1, 8 + 6) < Copy(sh, 1, 8 + 6)) then
        found := false
      else
        ProbenVz.BackStr(st, sn, found);
    end;
  end;
  if Length(st) = 0 then
    nr := 0;
  if Length(sa) = 0 then
    arnr := 0;

  if (arnr > 0) and (nr > 0) // vergleichen nur, wenn beide vorhanden
  then
    if Vorwaerts then
    begin
      if sa < st then
        nr := 0; // dann das Archiv nehmen
      if st < sa then
        arnr := 0; // dann lfd nehmen
    end
    else
    begin
      if sa > st then
        nr := 0; // dann das Archiv nehmen
      if st > sa then
        arnr := 0; // dann lfd nehmen
    end;

  if (nr = 0) and (arnr = 0) then
    ZurInfo(sx2(gx('2990:Es gibt keine weitere Probe vom %1 für Kunde %2'), Datumstri(Data.PiDat), Stri(Data.KundenNummer0)))
  else
  begin
    if((Data.Abgeschlossen < 1 )
    // Prüft, ob in den List-Items mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    and ProbenAnalysenListe.CheckHoneytraceErzeugen()
    and(Trim(srcProbeEx.DataSet.FieldByName('HoneytraceBatch').AsString) = ''))
    and not LadisJaNein(['"Honeytrace Batch-ID" ist nicht gesetzt!','Fenster trotzdem schliessen?'], TMsgDlgBtn.mbNo)
    then exit;

    if nr > 0 then
    begin
      LoadProbe(nr, Data);
      mj := 0;
    end; // lfd. Probe

    if arnr > 0
    then LoadArProbe(arnr, Data); // Archiv-Probe

    JobAustragen(Sender, Action); // aber ohne Schließen!
    JobEintragen(Sender); // ganz neu anfangen
    Run(Data.KundenNummer0,
        Data.PiDat,
        Data.PiLfd,
        mj,
        false // aProbenBegleitscheinScanned1
        );
    // komplett neu anfangen, in diesem Bild
  end;
end;

procedure TProbeEin.Run(Pnr: integer; Dat: TTag; LfdNr: integer; am: TMonatJahr; aProbenBegleitscheinScanned: boolean);
var
  i, j: integer;
  st: string;
  // AnSatz : AnalyseType;
  Struktur: StrukturType;
  Stl: TStringlist;
  mOk: boolean;
  mErrInfo: TErrInfo;
  mPiKey: string;
  mPI64: Int64;
  mPruefSatz: TPruefsatz;
  k: integer;
  mKundeInZeile: KundenType;
  mIndex: integer;
begin
  ErgebnisGrid.OnSelectCell := nil;
  grdPA.AllowInsert := false;
  grdPA.AllowDelete := false;
  mtPA.Close;
  mtPA.CreateDataSet;
  mtPA.Open;

  AktPnr := Pnr;
  AktDat := Dat;
  AktLfd := LfdNr;
  fArchivMj := am;
  PopUpKunr := 0;
  cmbBarCode.Enabled := CheckZugriff(286);

  TraceEx('TProbeEin.Run --- Start', gTraceNummern);
  try
    // 15.07.2011 Fehlerhafter Aufruf der Inputbox beim Blättern verhindern
    LoadKunde(KundenNrVz.ReadInt(AktPnr), KuSatz);
    if KuSatz.Deaktiviert = 1 // erweitert am 2.9.06
    then
    begin
      WinClr(gx('2771:Probe für deaktivierten Kunden'));
      WinSet(gx('2772:Der Kunde ') + Strip(KuSatz.KKuerzel) + gx('2773: ist z.Zt. deaktiviert.'));
      WinSet(gx('2774:Soll er wieder aktiviert werden?'));
      WinShowIcon(1, 3, i);
      if i = 0 then
      begin
        i := KundenNrVz.ReadInt(AktPnr);
        LoadKunde(i, KuSatz);
        KuSatz.Deaktiviert := 0;
        SaveKunde(i, KuSatz);
      end;
    end;
    Caption := cxPI + GetPiKey(AktDat, AktLfd) + gx('2775: von ') + Strip(KuSatz.KKuerzel);
    NameLabel0.Caption := gx('2776:Kunde: ') + Stri(AktPnr) + '  ' + Strip(KuSatz.Firma) + ' ' + Strip(KuSatz.Zusatz1);
    if (KuSatz.RechZeit_u_koPBn > 4) then
    begin
      lblKeinPBDruck.Visible := true;
      NameLabel0.Caption := NameLabel0.Caption + ' (**)';
    end;
    DatumLabel.Caption := gx('2777:Datum : ') + Datumstri(AktDat);
    if fArchivMj = 0 then
      fSatzNr := ProbenVz.ReadStr(GetProbenKey(AktPnr, AktDat, AktLfd))
    else
    begin
      TraceEx('TProbeEin.Run --- OpenArchiv --- Start', gTraceNummern);
      OpenArchiv(fArchivMj);
      TraceEx('TProbeEin.Run --- OpenArchiv --- Ende', gTraceNummern);
      fSatzNr := ArProbenVz.ReadStr(GetProbenKey(AktPnr, AktDat, AktLfd));
    end;
    if fSatzNr = 0 then
    begin
      if CheckZugriff(65) = false then
      begin
        Close;
        exit;
      end;
      if fArchivMj > 0 then
      begin
        Close;
        exit;
      end; // nicht gefunden, ablehnen
      InsertDatenSatz(fProben, AktPnr, fSatzNr);
      ProbenVz.InsertStr(GetProbenKey(AktPnr, AktDat, AktLfd), fSatzNr);
      // hier nur 1.Kunde
      ProbPiVz.InsertStr(GetPiKey(AktDat, AktLfd), fSatzNr);
      Clear(Data, Sizeof(Data));
      Data.KundenNummer0 := AktPnr;
      Data.PiDat := AktDat;
      Data.PiLfd := AktLfd;
      Data.PBSprache := 2;

      // KuSatz.Sprache;                                         //MD 27.02.2013
      SaveProbe(fSatzNr,
                Data,
                ProbenAnalysenListe);
    end;

    // snr:=ProbenVz.ReadStr(GetProbenKey(AktPnr,AktDat,AktLfd)); nicht nochmal neu
    if fSatzNr = 0 then
    begin
      Close;
      exit;
    end; // Zugriff geht nicht oder sonstwas

    mOk := not((fArchivMj = 0) and (NetLock(fProben, fSatzNr, NetJobNr) = false));
    if not mOk then // nur bei offenen PIs sperren
    begin
      Close;
      exit; // keine Korrektur möglich wegen Netzwerksperre
    end;

    TraceEx('TProbeEin.Run --- LoadProbe/LoadArProbe --- Start', gTraceNummern);
    if fArchivMj = 0
    then LoadProbe(fSatzNr, Data)
    else
    begin
      OpenArchiv(fArchivMj);
      LoadArProbe(fSatzNr, Data);
    end;
    TraceEx('TProbeEin.Run --- LoadProbe/LoadArProbe --- Ende', gTraceNummern);

    TProbeDelThread.StaticExecuteLock.Acquire;
    try
      fProbeManager.ProbeData.LadeProbeExPI(getPI_Nr, ltBatchOptimistic);

      if srcProbeEx.DataSet.IsEmpty
      then begin
        srcProbeEx.DataSet.Insert;
        srcProbeEx.DataSet.Post;
      end;//if

      srcProbeEx.DataSetEdit;
    finally
      TProbeDelThread.StaticExecuteLock.Release;
    end;

    if (fArchivMj = 0) and (Valr(Data.StrukturKey) = 0) and not aProbenBegleitscheinScanned
    then
    begin
      i := StrukturAuswahl;
      TraceEx('TProbeEin.Run --- LoadStruktur --- Start', gTraceNummern);
      LoadStruktur(i, Struktur);
      TraceEx('TProbeEin.Run --- LoadStruktur --- End', gTraceNummern);
      Data.StrukturKey := Struktur.Kennung;
      Data.PBSprache := 2;
      // KuSatz.Sprache; //Zur Sicherheit                        //MD 27.02.2013
      SaveProbe(fSatzNr,
                Data,
                ProbenAnalysenListe);

      if Valr(Data.StrukturKey) = 0 // ohne Struktur wird der Datensatz gelöscht
      then
      begin
        ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0, Data.PiDat, Data.PiLfd), fSatzNr);

        if Data.KundenNummer1 > 0
        then ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1, Data.PiDat, Data.PiLfd), fSatzNr);

        if Data.KundenNummer2 > 0
        then ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2, Data.PiDat, Data.PiLfd), fSatzNr);

        ProbPiVz.DeleteStr(GetPiKey(Data.PiDat, Data.PiLfd), fSatzNr);
        DeleteDatenSatz(fProben, fSatzNr);
        StatusZeile.Panels.Items[0].Text := '';
        NetUnLock(fProben, fSatzNr, NetJobNr);
        Close;
        exit;
      end;
    end;

    TryStrToInt64(TProbe.Static_GetPI(Data), mPI64);

    TraceEx('TProbeEin.Run --- fC13data.LadePI --- Start', gTraceNummern);
    fC13data.LadePI(mPI64);
    TraceEx('TProbeEin.Run --- fC13data.LadePI --- Ende', gTraceNummern);

    TraceEx('TProbeEin.Run --- fNMRdata.LadePI --- Start', gTraceNummern);
    // NMR-Daten für aktuelle PI laden
    fNMRdata.LadePI(mPI64);
    TraceEx('TProbeEin.Run --- fNMRdata.LadePI --- Ende', gTraceNummern);

    Clear(MerkUnterauftrag, Sizeof(MerkUnterauftrag));
    MerkListboxNummern := TStringlist.create;
    MerkListboxUnterauftrag := TStringlist.create;
    Stl := TStringlist.create;
    TraceEx('TProbeEin.Run --- GetZusatzStl #1 --- Start', gTraceNummern);
    Calls.GetZusatzStl(izuHerkunftsland, Stl, true); // Land
    TraceEx('TProbeEin.Run --- GetZusatzStl #1 --- Ende', gTraceNummern);
    Herkunftsland.Items.Clear;
    Herkunftsland.Items.Add(gx('2778:- undefiniert -'));
    Herkunftsland.Items.Add('unbekannt');
    Herkunftsland.Items.Add('_ ' + gx('2779:siehe Kunde'));
    for i := 0 to Stl.Count - 1 do
    begin
      st := Stl[i];
      j := Pos('=', st);
      if j > 0 then
        Delete(st, 1, j); // Ziffer wegnehmen
      j := Pos('|', st);
      if j > 0 then
      begin
        st := Strip(Copy(st, j + 1, 5)) + '  ' + Strip(Copy(st, 1, j - 1));
        Herkunftsland.Items.Add(st);
      end;
    end;
    IntLand.Items.Clear;
    IntLand.Items.AddStrings(Herkunftsland.Items);
    LagerraumStl := TStringlist.create;
    TraceEx('TProbeEin.Run --- GetZusatzStl #2 --- Start', gTraceNummern);
    GetZusatzStl(izuLagerraum, LagerraumStl, true);
    TraceEx('TProbeEin.Run --- GetZusatzStl #2 --- Start', gTraceNummern);
    Lagerraum.Items.Clear;
    Lagerraum.Items.Add('');
    TraceEx('TProbeEin.Run --- pruefLagerraum --- Start', gTraceNummern);
    for i := 0 to LagerraumStl.Count - 1 do
    begin
      st := LagerraumStl[i];
      st := GetStringAbschnitt(st, 0);
      if (Length(st) > 0) and pruefLagerraum(st) then
      begin
        Lagerraum.Items.Add(st);
      end;
    end;
    TraceEx('TProbeEin.Run --- pruefLagerraum --- Ende', gTraceNummern);
    TraceEx('TProbeEin.Run --- GetZusatzStl (izuVerpackung) --- Start', gTraceNummern);
    GetZusatzStl(izuVerpackung, Stl, true); // Verpackung
    TraceEx('TProbeEin.Run --- GetZusatzStl (izuVerpackung) --- Ende',gTraceNummern);
    Verpackung.Items.Clear;
    Verpackung.Items.Add('');
    Verpackung.Items.AddStrings(Stl);
    TraceEx('TProbeEin.Run --- GetZusatzStl (izuSicherun) --- Start',gTraceNummern);
    GetZusatzStl(izuSicherung, Stl, true); // VerschlussSicherung
    TraceEx('TProbeEin.Run --- GetZusatzStl (izuSicherun) --- Ende', gTraceNummern);
    Sicherung.Items.Clear;
    Sicherung.Items.Add('');
    Sicherung.Items.AddStrings(Stl);
    TraceEx('TProbeEin.Run --- GetZusatzStl (izuTransporteur) --- Start', gTraceNummern);
    GetZusatzStl(izuTransporteur, Stl, true); // Transporteure
    TraceEx('TProbeEin.Run --- GetZusatzStl (izuTransporteur) --- Ende', gTraceNummern);
    EingangPer.Items.Clear;
    EingangPer.Items.Add('');
    EingangPer.Items.AddStrings(Stl);

    NuGrid.RowCount := 11;
    NuGrid.ColCount := 6;
    NuGrid.ColWidths[0] := 25;
    NuGrid.ColWidths[1] := 140;
    NuGrid.ColWidths[2] := 120;
    NuGrid.ColWidths[3] := 120;
    NuGrid.ColWidths[4] := 71;
    NuGrid.ColWidths[5] := 42;
    NuGrid.Cells[0, 0] := gx('2780:lfd.');
    // NuGrid.Cells[1,0]:=gx('2781:Analyse');
    NuGrid.Cells[1, 0] := gx('2782:angefordert');
    NuGrid.Cells[2, 0] := gx('2783:aufgenommen am');
    NuGrid.Cells[3, 0] := gx('2784:aufgenommen von');
    NuGrid.Cells[4, 0] := gx('2785:Termin');
    NuGrid.Cells[5, 0] := gx('2786:Zeit');

    WdGrid.RowCount := 21;
    WdGrid.ColCount := 7;
    WdGrid.ColWidths[0] := 19;
    WdGrid.ColWidths[1] := 40;
    WdGrid.ColWidths[2] := 182;
    WdGrid.ColWidths[3] := 90;
    WdGrid.ColWidths[4] := 98;
    WdGrid.ColWidths[5] := 61;
    WdGrid.ColWidths[6] := 42;
    WdGrid.Cells[0, 0] := gx('2787:lfd.');
    WdGrid.Cells[1, 0] := gx('2788:Gruppe');
    WdGrid.Cells[2, 0] := gx('2789:Analysenart');
    WdGrid.Cells[3, 0] := gx('2790:aufgenommen am');
    WdGrid.Cells[4, 0] := gx('2791:aufgenommen von');
    WdGrid.Cells[5, 0] := gx('2792:Termin');
    WdGrid.Cells[6, 0] := gx('2793:Zeit');

    // ErgebnisGrid.ColCount:=13;
    // ErgebnisGrid.ColCount:=15;                                                  //XF 26.09.2017
    ErgebnisGrid.ColCount := cGridErgebnis_MaxSpalten; // MS 25.04.2018
    ErgebnisGrid.ColWidths[cGridErgebnis_LfdNr] := 18;
    ErgebnisGrid.ColWidths[cGridErgebnis_AnalyseArt] := 63;
    ErgebnisGrid.ColWidths[cGridErgebnis_Oberbegriff] := 120;
    ErgebnisGrid.ColWidths[cGridErgebnis_Status] := 40;
    ErgebnisGrid.ColWidths[cGridErgebnis_PruefErgebnis] := 40;
    // MS 13.11.2017 Beginn
    // Spalte 5 wird jetzt für das Feld "Genehmigt" verwendet
    // Alle anderen Spalten werden nach rechts geschoben
    ErgebnisGrid.ColWidths[cGridErgebnis_Genehmigt] := 23;
    ErgebnisGrid.ColWidths[cGridErgebnis_Termin] := 78;
    ErgebnisGrid.ColWidths[cGridErgebnis_ABSent] := 23; // MD 30.08.2012
    ErgebnisGrid.ColWidths[cGridErgebnis_PaNr] := 42;
    ErgebnisGrid.ColWidths[cGridErgebnis_FuerKunde] := 20;
    ErgebnisGrid.ColWidths[cGridErgebnis_KundenAuftrag] := 67 + 20 + 30;
    ErgebnisGrid.ColWidths[cGridErgebnis_StandardText] := 35;
    ErgebnisGrid.ColWidths[cGridErgebnis_PbKorrNr] := 29;
    ErgebnisGrid.ColWidths[cGridErgebnis_NachuntersuchNr] := 21;
    ErgebnisGrid.ColWidths[cGridErgebnis_WennDannTabNr] := 23;
    ErgebnisGrid.ColWidths[cGridErgebnis_POA] := 60;
    ErgebnisGrid.ColWidths[cGridErgebnis_ZusatzPB4KundNr] := 50;
    // XF 26.09.2017
    ErgebnisGrid.ColWidths[cGridErgebnis_KuSatzZusatz1] := 150; // XF 26.09.2017
    ErgebnisGrid.ColWidths[cGridErgebnis_Wirkstoffe] := 100; // MS 15.02.2021
    ErgebnisGrid.ColWidths[cGridErgebnis_Honeytrace] := 20;

    ErgebnisGrid.Cells[cGridErgebnis_AnalyseArt, 0] := gx('5425:Code');
    ErgebnisGrid.Cells[cGridErgebnis_Oberbegriff, 0] := gx('2794:Analyse');
    ErgebnisGrid.Cells[cGridErgebnis_Status, 0] := gx('2795:Status');
    ErgebnisGrid.Cells[cGridErgebnis_PruefErgebnis, 0] := gx('2796:Ergebnis');

    // Spalte 5 wird jetzt für das Feld "Genehmigt" verwendet
    // Alle anderen Spalten werden nach rechts geschoben
    ErgebnisGrid.Cells[cGridErgebnis_Genehmigt, 0] := 'Gen';

    ErgebnisGrid.Cells[cGridErgebnis_Termin, 0] := gx('2797:Termin');
    ErgebnisGrid.Cells[cGridErgebnis_ABSent, 0] := gx('5664:AB');
    // MD 30.08.2012
    ErgebnisGrid.Cells[cGridErgebnis_PaNr, 0] := gx('2798:PA-Nr.');
    ErgebnisGrid.Cells[cGridErgebnis_FuerKunde, 0] := gx('2799:Ku');
    ErgebnisGrid.Cells[cGridErgebnis_KundenAuftrag, 0] := gx('2800:Ku-Auftr.-Nr');
    ErgebnisGrid.Cells[cGridErgebnis_StandardText, 0] := 'PB-ST';
    ErgebnisGrid.Cells[cGridErgebnis_PbKorrNr, 0] := gx('2801:Korr.');
    ErgebnisGrid.Cells[cGridErgebnis_NachuntersuchNr, 0] := gx('2802:NU');
    ErgebnisGrid.Cells[cGridErgebnis_WennDannTabNr, 0] := gx('2803:WD');
    ErgebnisGrid.Cells[cGridErgebnis_POA, 0] := 'POA';
    ErgebnisGrid.Cells[cGridErgebnis_ZusatzPB4KundNr, 0] := gx('5820:K-Nr.(PB)'); // XF 27.09.2017
    ErgebnisGrid.Cells[cGridErgebnis_KuSatzZusatz1, 0] := gx('5821:Kundenname')
      + ' (PB-Xml)'; // XF 27.09.2017
    ErgebnisGrid.Cells[cGridErgebnis_Wirkstoffe, 0] := 'Wirkstoffe';
    // MS 15.02.2021
    ErgebnisGrid.Cells[cGridErgebnis_Honeytrace, 0] := 'HT'; // MS 19.06.2024

    Stl.Clear;
    // calls.GetZugriffKuerzelStl(Stl);

    GetStlFromBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen), Stl);
    if Stl.Count = 0 then
    begin
      Vereinbarungen1.Enabled := false;
      Vereinbarungen2.Enabled := false;
    end
    else if (Data.PruefAuftrag[1].Art = 0) and MitNebenfenster then
    begin
      TraceEx('TProbeEin.Run --- Vereinbarungen1Click --- Start',gTraceNummern);
      Vereinbarungen1Click(nil);
      TraceEx('TProbeEin.Run --- Vereinbarungen1Click --- Ende', gTraceNummern);
      // BemerkungClick(nil); //KAF 08.07.2015
    end;

    Stl.Free;

    MaxIn := 0;
    SetFeld(Produkt, -1, 0);
    SetFeld(Charge1, -1, 0);
    SetFeld(Charge2, -1, 0);
    SetFeld(Charge3, -1, 0);
    SetFeld(EingangAm, 0, 0);
    SetFeld(EingangPer, 0, 0);
    SetFeld(IntTerminDatum, 0, 4);
    SetFeld(IntTerminZeit, 0, 6);
    SetFeld(Herkunftsland, 0, 0);
    SetFeld(Verpackung, 0, 0);
    SetFeld(Anzahl, 0, 0);
    SetFeld(Sicherung, 0, 0);
    SetFeld(IntFirma, 0, 0);
    SetFeld(IntLand, 0, 0);
    SetFeld(Sichtpruefung, 0, 0);
    SetFeld(Siegelnummer, 0, 0);
    SetFeld(Probenentnahme, 0, 0);
    SetFeld(Lagerraum, 0, 0);
    SetFeld(Temperatur, 0, 0);

    { SetFeld(NuAm1    ,3,4);
      SetFeld(NuPer1   ,3,0);
      SetFeld(NuTermin1,3,0);
      SetFeld(NuZeit1  ,3,6);
      SetFeld(NuKrzl1  ,3,0);
      SetFeld(NuAm2    ,3,4);
      SetFeld(NuPer2   ,3,0);
      SetFeld(NuTermin2,3,0);
      SetFeld(NuZeit2  ,3,6);
      SetFeld(NuKrzl2  ,3,0);
      SetFeld(NuAm3    ,3,4);
      SetFeld(NuPer3   ,3,0);
      SetFeld(NuTermin3,3,0);
      SetFeld(NuZeit3  ,3,6);
      SetFeld(NuKrzl3  ,3,0);
      SetFeld(NuAm4    ,3,4);
      SetFeld(NuPer4   ,3,0);
      SetFeld(NuTermin4,3,0);
      SetFeld(NuZeit4  ,3,6);
      SetFeld(NuKrzl4  ,3,0);
      SetFeld(NuAm5    ,3,4);
      SetFeld(NuPer5   ,3,0);
      SetFeld(NuTermin5,3,0);
      SetFeld(NuZeit5  ,3,6);
      SetFeld(NuKrzl5  ,3,0); }
    SetFeld(NuGrid, 1, 9); // 9=Grid ohne ändern
    SetFeld(WdGrid, 2, 7); // 7=mit ändern im Grid
    SetFeld(IntAenderGrund, 3, 0);
    SetFeld(ErgebnisGrid, 4, 9);
    SetFeld(OkButton, -1, 0);
    SetFeld(ErrButton, -1, 0);
    SetFeld(SaveButton, -1, 0);
    ActiveControl := Produkt;
    PageControl1.ActivePageIndex := 0;
    StatusZeile.Panels.Items[1].Text := '';
    TraceEx('TProbeEin.Run --- Load --- Start', gTraceNummern);
    Load;
    TraceEx('TProbeEin.Run --- Load --- Ende', gTraceNummern);
    // Prüfen, ob es Änderungen im Portal gab.
    { DONE : TSyncData.StaticGenehmigungPruefAuftraege }
    TraceEx('TProbeEin.Run --- TSyncData.StaticGenehmigungPruefAuftraege --- Start',gTraceNummern);
    fSyncData.ProbenSatzNr := fSatzNr;
    fSyncData.ProbeMonatJahr := fArchivMj;
    fSyncData.GenehmigungPruefAuftraege(Data,
                                        [],// Alle -> TGenehmigungAenderStatus
                                        true, // aResetChangeStatus
                                        0 // aUlfd
                                          );
    TraceEx('TProbeEin.Run --- TSyncData.StaticGenehmigungPruefAuftraege --- End',gTraceNummern);

    TraceEx('TProbeEin.Run --- AddProbenAnalyse --- Start',gTraceNummern);
    TryStrToInt64(getPI_Nr, fPI64);
    ProbenAnalysenListe.Clear;
    DruckAnalysenListe.Clear;
    for i := 1 to MaxPruefAuftrag do
    begin
      GetKunde(GetKuNrFuerAuftrag(i, Data), mKundeInZeile);
      // Daten in Kontroll-Liste.
      if (Data.PruefAuftrag[i].Art > 0)
      then ProbenAnalysenListe.AddProbenAnalyse(getPI_Nr,
                                                i, //ulfd
                                                mKundeInZeile.Nummer,
                                                Data.PruefAuftrag[i]
                                                );
    end; // for
    TraceEx('TProbeEin.Run --- AddProbenAnalyse --- End',gTraceNummern);

    fProbenAnalysenListe.SortPI_Ulfd;
    TraceEx('TProbeEin.Run --- fProbeManager.InitFromDB --- Start',gTraceNummern);
    fProbeManager.InitFromDB(ProbenAnalysenListe, KuSatz.Nummer, fPI64);
    TraceEx('TProbeEin.Run --- fProbeManager.InitFromDB --- End',gTraceNummern);

    TraceEx('TProbeEin.Run --- DoMemTablePA --- Start',gTraceNummern);
    DoMemTablePA;
//    fProbeManager.ProbeData.LadeProbenAnalysePI(fPI64);
    TraceEx('TProbeEin.Run --- DoMemTablePA --- End',gTraceNummern);

    // fSyncData.GenehmigungPruefAuftraege(snr,
    // ArchivMj,
    // Data,
    // [], // Alle -> TGenehmigungAenderStatus
    // true, // aResetChangeStatus
    // 0  // Ulfd
    // );

    Merk := Data;
    TraceEx('TProbeEin.Run --- KundeAendern1Click --- Start', gTraceNummern);
    KundeAendern1Click(nil);
    TraceEx('TProbeEin.Run --- KundeAendern1Click --- Ende', gTraceNummern);
    j := 0;
    for i := 1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].Art > 0 then
      begin
        j := i;
        break;
      end;
    if j > 0 then
    begin
      PageControl1.ActivePage := TabErgebnis; // es gibt ein Ergebnis
      if ErgebnisGrid.CanFocus then
        ActiveControl := ErgebnisGrid;
      ErgebnisGrid.Row := 1;
      for i := 1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art > 0 then
          ErgebnisGrid.Row := i;
    end;
    // MD 23.08.2012 Für neues Recht "77=Bestimmte Felder im Probeneingang editieren" Felder auf "ReadOnly" setzen
    // Zusätzlich muss das Recht 62=Eine Probe ändern vergeben sein
    if CheckZugriff(77) then
    Begin
      EingangPer.Enabled := false;
      Verpackung.Enabled := false;
      // ErgebnisGrid.Enabled:= False;
      Sicherung.Enabled := false;
      Lagerraum.Enabled := false;
      Herkunftsland.Enabled := false;
      IntLand.Enabled := false;
      NuGrid.Enabled := false;
      WdGrid.Enabled := false;
      Anzahl.ReadOnly := true;
      Charge1.ReadOnly := true;
      Charge2.ReadOnly := true;
      Charge3.ReadOnly := true;
      EingangAm.ReadOnly := true;
      ErfassKuerzel.ReadOnly := true;
      InfoMemo.ReadOnly := true;
      IntAenderGrund.ReadOnly := true;
      IntFirma.ReadOnly := true;
      IntTerminDatum.ReadOnly := true;
      IntTerminZeit.ReadOnly := true;
      Probenentnahme.ReadOnly := true;
      PaBemerkung.ReadOnly := false;
      // MD 23.08.2012 Als erstes nur dieses Feld editieren
      Produkt.ReadOnly := true;
      ProbLagerZeit.ReadOnly := true;
      Sichtpruefung.ReadOnly := true;
      Siegelnummer.ReadOnly := true;
      Temperatur.ReadOnly := true;
    End;
    // MD 23.08.2012 Ende
    BemerkungClick(nil, false); // KAF 08.07.2015
    //
    TraceEx('TProbeEin.Run --- EvalKundenXML --- Start', gTraceNummern);
    EvalKundenXML();
    TraceEx('TProbeEin.Run --- EvalKundenXML --- Ende', gTraceNummern);

    if (Legitimation = 995) then
    begin
      chbAutoXML1.Enabled := true;
      chbAutoXML2.Enabled := true;
      chbAutoXML3.Enabled := true;
      WdGrid.Enabled := true;
    end; // if
    //
    MibiRefDatum.Text := FormatDateTime('dd.mm.yyyy', Now);
    mPiKey := GetPiKey(Data.PiDat, Data.PiLfd);
    { DONE : if TdUniLabSql.sucheAuftrag(mPiKey) }
    if TdUniLabSql.sucheAuftrag(mPiKey) then
    begin
      if not Assigned(FUniLabSql) then
        FUniLabSql := TdUniLabSql.create(self);
      btnCSM.Visible := true;
    end
    else
      btnCSM.Visible := false;

    if not aProbenBegleitscheinScanned then
      Show;
  finally
    TraceEx('TProbeEin.Run --- Ende', gTraceNummern);
  end;

  mIndex := TProbeEin.StaticNeuPI_List.IndexOf(getPI_Nr);
  if(mIndex > -1)
  // Neue PI-Nummer nur einmal prüfen.
  then TProbeEin.StaticNeuPI_List.Delete(mIndex);

  if ((mIndex > -1) or (srcProbeEx.DataSet.FieldByName('HoneytraceModus').IsNull))
  then begin
    TProbeDelThread.StaticExecuteLock.Acquire;
    try
      srcProbeEx.DataSetEdit;
      srcProbeEx.DataSet['HoneytraceModus'] := fKundeEx.isHoneytrace(KuSatz.Nummer);
    finally
      TProbeDelThread.StaticExecuteLock.Release;
    end;
  end;//if

  cmbHoneytraceModus.Visible :=  (fKundeEx.isHoneytrace(KuSatz.Nummer) in [htmCreateProduction, htmCreateTest])
                               or(THoneytraceModus(srcProbeEx.DataSet.FieldByName('HoneytraceModus').AsInteger) in [htmCreateProduction, htmCreateTest]);
  lblHoneytraceModus.Visible := cmbHoneytraceModus.Visible;

  CheckHoneytraceKunde(KuSatz.Nummer,
                      // Honeytrace-Flag bei NeuAnlage (mIndex > -1) immer setzen, wenn Honeytrace für den Kunden vorgesehen ist.
                       ((mIndex > -1) and (THoneytraceModus(srcProbeEx.DataSet.FieldByName('HoneytraceModus').AsInteger) in [htmCreateProduction, htmCreateTest]))
                      );
  ErgebnisGrid.OnSelectCell := ErgebnisGridSelectCell;
  ErgebnisGrid.Refresh;
  Application.ProcessMessages;
end;

procedure TProbeEin.SaveArProbeMitCheck;
begin
  // Richtiges Archiv sollte schon geöffnet sein.
  // Aber nochmal kontrollieren
  if (ArMj <> fArchivMj)
  then OpenArchiv(fArchivMj);

  SaveArProbe(fSatzNr,Data);
end;

procedure TProbeEin.SaveButtonClick(Sender: TObject);
var
  i, j, k, sn, fl: integer;
  b: boolean;
  mPiKey, st: string;
  mSatzListe, Stl: TStringlist;
  mPruefSatz: PruefType;
  AnSatz: AnalyseType;
  mEvalData: TEvalData;
  mKuSatz: KundenType;
  mProbe: TProbe;
  mPI64: Int64;
  mProbenAnalysePtr: TProbenAnalyse;
begin
  btnSave.Enabled := false;
  try
    Application.ProcessMessages;
    if (fArchivMj > 0)
    then exit; // hier nichts mehr speichern

    try
      if((Sender = btnSave)
      // Prüft, ob in den List-Items mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
      and ProbenAnalysenListe.CheckHoneytraceErzeugen()
      and(Trim(srcProbeEx.DataSet.FieldByName('HoneytraceBatch').AsString) = ''))
      then LadisMessage('"Honeytrace Batch-ID" ist nicht gesetzt!');

      if Sender = nil
      then Einpacken(false)
      else Einpacken(true);

      if CheckZugriff(62) = false then
      begin
        if StrCmp(Data, Merk, Sizeof(Merk)) <> 0
        then ZurInfo(gx('2758:Zum Speichern der Probendaten haben Sie keine Berechtigung.'));

        Load;
        Merk := Data;
        exit;
      end;
      // Prüfen, ob Analysen nicht mehr in der Probe vorhanden sind
      k := 0;
      for i := 1 to MaxPruefAuftrag do
      begin
        if Data.PruefAuftrag[i].Art > 0 then
        begin
          for j := i + 1 to MaxPruefAuftrag do
          begin
            if (Data.PruefAuftrag[j].Art = Data.PruefAuftrag[i].Art)
            then k := j;
          end;
        end;
      end;

      if k > 0 then
      begin
        ZurInfo(gx('2759:Die Analyse in Zeile ') + Stri(k) + gx('2760: ist doppelt vorhanden !'));
      end;
      //

      TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
      mProbe := TProbe.create;
      // Speicher wird in TMain.OnEvalDB_Call freigegeben
      mEvalData := TEvalData.create;
      try
        for I := 0 to ProbenAnalysenListe.Count - 1
        do begin
          mProbenAnalysePtr := TProbenAnalyse(ProbenAnalysenListe[i]);

          if (mProbenAnalysePtr.PI = fPI64)
          and (mtPA.Locate('PA', mProbenAnalysePtr.PA, []))
          then mProbenAnalysePtr.PIPABemerkung := mtPA.FieldByName('Text').AsString;
        end;//for

        SaveProbe(fSatzNr,
                  Data,
                  ProbenAnalysenListe);
        Merk := Data; // gespeicherten Zustand merken

  //      fProbeManager.SpeicherProbenAnalyse(ProbenAnalysenListe);
        fProbeManager.InitProbenAnalyse(ProbenAnalysenListe, KuSatz.Nummer, fPI64);
        try
          DoMemTablePA;
        except
          on E:Exception
          do raise Exception.Create('DoMemTablePA -> ' + E.Message);
        end;
        srcProbeEx.DataSet.Locate('PI',getPI_Nr,[]);
        TProbeDelThread.StaticExecuteLock.Acquire;
        try
          if not (srcProbeEx.DataSet.State in [dsInsert,dsEdit])
          then srcProbeEx.DataSetEdit;

          srcProbeEx.DataSet['Produktbezeichnung3'] := Charge3.Text;
          srcProbeEx.DataSet['PI'] := getPI_Nr;
          srcProbeEx.DataSet.Post;
          srcProbeEx.DataSetEdit;
        finally
          TProbeDelThread.StaticExecuteLock.Release;
        end;

        //
        for j := 1 to MaxPruefAuftrag do
        begin
          if Data.PruefAuftrag[j].Art > 0 then
          begin
            GetAnalyseart(Data.PruefAuftrag[j].Art, AnSatz);
            sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));
            if sn = 0 then // It's a new record....
            begin
              InsertIntegerSatz(fPruef, Data.KundenNummer0, sn);
              PruefVZ.InsertStr(GetPruefKey(Data.PiDat, Data.PiLfd, j), sn);
              Clear(mPruefSatz, Sizeof(mPruefSatz));
              mPruefSatz.PiDat := Data.PiDat;
              mPruefSatz.PiLfd := Data.PiLfd;
              mPruefSatz.ULfd := j;
              mPruefSatz.StandardTextVerwenden := byte(true);
              mPruefSatz.Analyseart := Data.PruefAuftrag[j].Art;
              SetStr(Main.gKundenAuftrag, mPruefSatz.KundenAuftrag,Sizeof(mPruefSatz.KundenAuftrag));
              mPruefSatz.Akkreditiert := integer(TAkkreditierStatus.akkAusAnalyse);
              // AnSatz.Akkreditiert;
              mPruefSatz.Unterauftrag := AnSatz.Unterauftrag;
              try
                if mPruefSatz.Unterauftrag = 1
                then UnterauftragTerminBelegen(j, AnSatz);

                if (mPruefSatz.Unterauftrag = 1) and (mPruefSatz.UnterauftragWer = 0) then
                begin
                  Unterauftragnehmer_ermitteln(mPruefSatz, Data.KundenNummer0,AnSatz.Nummer);
                end
                else
                begin
                  if AnSatz.Unterauftrag = 1 then
                  begin
                    mPruefSatz.Unterauftrag := 1;
                    Unterauftragnehmer_ermitteln(mPruefSatz, Data.KundenNummer0,AnSatz.Nummer);
                  end;
                end;
              except
                ZurInfo(gx('2761:Unterauftrag-Termin kann nicht belegt werden.'));
              end;
              fSeek(fPruef, sn);
              fWrite(fPruef, mPruefSatz);
              sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));
              if sn = 0 then
              begin
                ZurInfo(gx('2762:Fehler! Der Pruefauftrag wurde nicht richtig gespeichert!'));
                trace(gx('2763:Fehler! Der Pruefauftrag wurde nicht richtig gespeichert!'));
              end;
            end
            //
            else
            begin // Record already exists
              GetPruefung(Data.PiDat, Data.PiLfd, j, mPruefSatz);
              if (Main.gKundenAuftrag <> '') and
                (Length(Strip(mPruefSatz.KundenAuftrag)) = 0) then
              begin
                SetStr(Main.gKundenAuftrag, mPruefSatz.KundenAuftrag,Sizeof(mPruefSatz.KundenAuftrag));
                sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));
                if NetLock(fPruef, sn, NetJobNr) then
                begin
                  try
                    fSeek(fPruef, sn);
                    fWrite(fPruef, mPruefSatz);
                  finally
                    NetUnLock(fPruef, sn, NetJobNr);
                  end;
                end;
              end
              else
              begin
                if Length(Strip(mPruefSatz.KundenAuftrag)) <> 0
                then Main.gKundenAuftrag := mPruefSatz.KundenAuftrag
                else Main.gKundenAuftrag := '';
              end;
            end;
            //
            Stl := TStringlist.create;
            try
              for i := 1 to AnSatz.AnzahlWerte do
              begin
                if AnSatz.Teil[i].FixListeNr > 0 then
                begin
                  st := Stri(AnSatz.Teil[i].FixListeNr);
                  if Stl.IndexOf(st) = -1
                  then Stl.Add(st);
                end;
              end;

              if (Stl.Count > 0) and (Sender <> btnMibiProbenbegl) then
              begin
                if NetLock(fPruef, sn, NetJobNr) then
                begin
                  fSeek(fPruef, sn);
                  fRead(fPruef, mPruefSatz);
                  mSatzListe := TStringlist.create;
                  try
                    for k := 0 to Stl.Count - 1 do
                    begin
                      b := false;
                      fl := ValNr(Stl[k]); // jetzt Liste fl prüfen, ob bereits belegt
                      for i := 1 to AnSatz.AnzahlWerte do
                      begin
                        if AnSatz.Teil[i].FixListeNr = fl then
                        begin
                          if mPruefSatz.Messwert[i].FixListItem > 0 then
                            b := true;
                        end;
                      end;
                      if b = false then
                      begin
                        mSatzListe.Clear;
                        if prpSchwermetalleVorbelegen and
                          (Data.PruefAuftrag[j].NachuntersuchNr = 0) and
                          (Data.PruefAuftrag[j].WennDannTabNr = 0) then
                        begin
                          mPiKey := GetPiKey(mPruefSatz.PiDat, mPruefSatz.PiLfd);
                          FUniLabSql.loadSaetze(FUniLabSql.sucheAuftrag(mPiKey,mPruefSatz.PiLfd), mSatzListe);
                        end;
                        //
                        SchwermetalleFragen(fl, AnSatz, mPruefSatz, mSatzListe);
                        GetBestGrenzen(mPruefSatz.Analyseart, mPruefSatz, true);
                        fSeek(fPruef, sn);
                        fWrite(fPruef, mPruefSatz);
                      end;
                    end;
                  finally
                    NetUnLock(fPruef, sn, NetJobNr);
                    mSatzListe.Free;
                  end;
                end;
              end;

              // MS 20.04.2020
              GetKunde(GetKuNrFuerAuftrag(j, Data), mKuSatz);
              // MS 28.06.2021
              // Fuer den PB-Versand
              mEvalData.PruefsatzListe.Add(TPruefsatz.create(mPruefSatz,
                                                             TAnalyse.create(AnSatz),
                                                             TKunde.create(mKuSatz)));
              // Methode TEvalDB.AddPruefsatz ist statisch.
              // Sie hängt an die Stringlist im Parameter ein Object, das den Record "PSatz" beinhaltet.
              if (Sender = PiProbenbegleitschein1)
              then TEvalDB.AddPruefsatz( mPruefSatz,
                                         mEvalData.PruefListe,
                                         TAktion.akPBSgedruckt,
                                         Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)))
              else TEvalDB.AddPruefsatz( mPruefSatz,
                                         mEvalData.PruefListe,
                                         TAktion.akKeine,
                                         Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)));
            finally
              Stl.Free;
            end;
          end; // if Data.PruefAuftrag[j].Art>0...
        end; // FOR...
        //
        Load;
        if Assigned(prpAuftragOhnePi)
        and not Assigned(FUniLabSql)
        then FUniLabSql := TdUniLabSql.create(self);

        btnCSM.Visible := false;
        //
        mPiKey := GetPiKey(mPruefSatz.PiDat, mPruefSatz.PiLfd);
        if Assigned(FUniLabSql)
        then FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey, mPruefSatz.ULfd),mPruefSatz.PaNr);

        mEvalData.Probe.LadisProbe := Data;
        mEvalData.MessageWin := Handle;
        PostMessage(Application.MainFormHandle,
                    cOnEvalDB_Call,
                    integer(mEvalData),
                    Integer(cEvalDataFreeMem));

  //      mProbe.LadisProbe := Data;
  //      for I := 0 to ProbenAnalysenListe.Count - 1
  //      do begin
  //        mProbenAnalysePtr := TProbenAnalyse(ProbenAnalysenListe[i]);
  //
  //        if (mProbenAnalysePtr.PI = fPI64)
  //        and (mtPA.Locate('PA', mProbenAnalysePtr.PA, []))
  //        then mProbenAnalysePtr.PIPABemerkung := mtPA.FieldByName('Text').AsString;
  //      end;//for
  //
  //      fProbeManager.SpeicherProbenAnalyse(ProbenAnalysenListe);
  //      fProbeManager.InitProbenAnalyse(ProbenAnalysenListe, KuSatz.Nummer, fPI64);
  //      DoMemTablePA;
  //      srcProbeEx.DataSet.Locate('PI',getPI_Nr,[]);
  //      TProbeDelThread.StaticExecuteLock.Acquire;
  //      try
  //        srcProbeEx.DataSetEdit;
  //        if (srcProbeEx.DataSet.State in [dsInsert,dsEdit])
  //        then begin
  //          srcProbeEx.DataSet['Produktbezeichnung3'] := Charge3.Text;
  //          srcProbeEx.DataSet['PI'] := getPI_Nr;
  //          srcProbeEx.DataSet.Post;
  //          srcProbeEx.DataSetEdit;
  //        end;
  //      finally
  //        TProbeDelThread.StaticExecuteLock.Release;
  //      end;
      finally
//        mEvalData.Free;
        if Assigned(mProbe)
        then FreeAndNil(mProbe);
      end;
    except
      on E: Exception
      do begin
        TraceEx('Exception in SaveButtonClick'+#13#10+E.Message,gTraceNummern);
        raise ELadisException.Create('SaveButtonClick -> '+ E.Message);
      end;
    end;
  finally
    btnSave.Enabled := true;
  end;
end;

procedure TProbeEin.SBBeurteilungButtonClick(Sender: TObject);
var
  InFeld: TInputTextfeld;
  Stl: TStringlist;
begin
  Stl := TStringlist.create;
  Application.CreateForm(TInputTextfeld, InFeld);
  InFeld.SetGroesse(500, 150, gx('5701:Beurteilung für Sammelprüfbericht'), gx('5702:Tragen Sie hier die Beurteilung ein (max. 200 Zeichen):'));
  GetStlFromBuffer(Data.SPB_Beurteilung, Sizeof(Data.SPB_Beurteilung), Stl);
  InFeld.Memo1.Lines.Clear;
  InFeld.Memo1.Lines.AddStrings(Stl);
  InFeld.Memo1.MaxLength := Sizeof(Data.SPB_Beurteilung);
  Stl.Free;
  InFeld.ActiveControl := InFeld.Memo1;
  InFeld.ShowModal;
  if InFeld.EndeCode = 0 then
    if true // CheckZugriff(112)  ggf. nur mit Legitimation
    then
    begin
      // LoadAll;
      Stl := TStringlist.create;
      Stl.AddStrings(InFeld.Memo1.Lines);
      SetStlToBuffer(Data.SPB_Beurteilung, Sizeof(Data.SPB_Beurteilung), Stl);
      Stl.Free;
    end;
  InFeld.Free;
  if Data.Abgeschlossen = 1 then
  begin
    fSatzNr := ArProbPiVz.ReadStr(GetPiKey(Data.PiDat, Data.PiLfd));
    SaveArProbe(fSatzNr,
                Data,
                ProbenAnalysenListe)
  end
  Else
  Begin
    fSatzNr := ProbPiVz.ReadStr(GetPiKey(Data.PiDat, Data.PiLfd));
    SaveProbe(fSatzNr,
              Data,
              ProbenAnalysenListe);
  End;
end;

procedure TProbeEin.SBDruckenButtonClick(Sender: TObject);
var
  PrNr, k: integer;
  MultiKunde: boolean;
  st: string;
  Drucker, Drucker4: TDru;
  procedure Dr4;
  var
    st, sh: string;
  begin
    if Drucker4.PrintPageNr > 0 then
    begin
      GetDir(0, st);
      sh := Strip(WFix.eMailVerzeichnis);
      if Length(sh) > 0 then
        SetCurrentDir(sh); // auf EMail-Verzeichnis setzen
      SetPrinterNr(4); // nun auf PDF-Drucker einstellen
      // Drucker4.Preview;          // PDF als Test vorher anzeigen
      Drucker4.Print; // PDF direkt schreiben
      GetDir(0, sh); // wird evtl. umgeschaltet
      if Copy(st, 1, 2) <> Copy(sh, 1, 2) then
        Chdir(Copy(st, 1, 2));
      if st <> sh then
        Chdir(st); // zurückschalten
      GetDir(0, sh);
      if sh <> st then
        SetCurrentDir(st); // nochmals als Notbremse mit anderem Befehl
    end
    else
      Drucker4.NoPrint;
  end;

begin
  PrNr := 2;
  // if Sender=SBDruckenButton then PrNr:=4;    // unter PI abspeichern
  if Sender = SBPDFButton then
    PrNr := 4; // unter PB abspeichern

  MultiKunde := (Data.KundenNummer1 <> 0) or (Data.KundenNummer2 <> 0);
  Drucker := nil; // für Ausdrucke
  Drucker4 := nil;
  if PrNr = 2 then
  begin
    Drucker := TDru.create();
    Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
    Drucker.Reset($12); // mit PB und evtl. archiviert
    Drucker.Titel := gx('2823:Prüfberichte')
  end;
  k := Vali(InputBox(gx('5716:PB auf einen anderen Kunden drucken'),
    gx('5717:Kundennummer (0= Kein anderer Kunde)'), '0'));
  Drucker4 := nil; // für Fax+PDF
  case PrNr of
    4:
      begin
        Drucker4 := TDru.create(); // Fax und PDF
        Drucker4.ProbenAnalysenListePtr := ProbenAnalysenListe;
        if MultiKunde then
          st := Stri(k + 1)
        else
          st := '';
        Drucker4.Reset(4);
        Drucker4.Titel := cxPI + GetPiKey(Data.PiDat, Data.PiLfd) + st;
      end;
    2:
      ; // kein PDF-Druck während des Druckens
    5:
      ; // keinen Drucker anlegen für PB-PDF
  end;
  if Drucker4 <> nil then
    DruckeSammelPruefBericht(true, k, Data, Drucker4); // als PDF
  if Drucker <> nil then
    DruckeSammelPruefBericht(false, k, Data, Drucker);
  if Drucker4 <> nil then
  begin
    Dr4;
    Drucker4.Free;
    Drucker4 := nil; // freigeben, um gleich neu zu drucken
  end;
  if Drucker <> nil then
  begin
    if Drucker.PrintPageNr = 0 then
    begin
      Drucker.NoPrint;
      ZurInfo(gx('2825:Es ist nichts zu drucken.'));
    end
    else
    begin
      SetPrinterNr(2); // nun auf normalen Drucker umschalten
      Drucker.Preview;
    end;
    Drucker.Free;
  end;
  Load; // zeigt alles neu an
end;

procedure TProbeEin.SBErzeugenButtonClick(Sender: TObject);
Var
  i, PACount, PA, Control, snr: integer;
  Stl: TStringlist;

begin
  // Sind Prüfaufträge selectiert?
  PACount := 0;
  PA := 0;
  for i := 1 to MaxPruefAuftrag do
  begin
    if MarkedPAs[i] = 1 then
      PACount := PACount + 1;
    if Data.PruefAuftrag[i].Art > 0 then
      PA := PA + 1;
  end;
  if (PACount < 2) or (PA < 2) then
    exit;

  // Sollen selektierte PAs zu SB zusammengefasst werden?
  WinClr(gx('5699:Sammelprüfberichtsversion neu anlegen'));
  WinSet(gx('5700:Sollen selektierte PAs zu SB zusammengefasst werden ?'));
  WinShowIcon(3, 3, Control);
  if Control = 0 then
  Begin
    // Version hochzählen
    Stl := TStringlist.create;
    Data.SPBVers := Data.SPBVers + 1;
    Clear(Data.SPB_PAs, Sizeof(Data.SPB_PAs));
    Data.Spb_Dat := DatumVali(Datum);
    // Selektrion speichern
    for i := 1 to MaxPruefAuftrag do
    Begin
      if MarkedPAs[i] = 1 then
        Stl.Add(Stri(i));
    End;
    SetStlToBuffer(Data.SPB_PAs, Sizeof(Data.SPB_PAs), Stl);
    if Data.Abgeschlossen = 1 then
    begin
      snr := ArProbPiVz.ReadStr(GetPiKey(Data.PiDat, Data.PiLfd));
      SaveArProbe(snr,
                  Data,
                  ProbenAnalysenListe)
    end
    Else
    Begin
      snr := ProbPiVz.ReadStr(GetPiKey(Data.PiDat, Data.PiLfd));
      SaveProbe(snr,
                Data,
                ProbenAnalysenListe);
    End;
    Stl.Free;
  End;
end;

procedure TProbeEin.SchwermetalleEintragen1Click(Sender: TObject);
var
  i, j, k, mx: integer;
  b: boolean;
  AnSatz: AnalyseType;
  arr: array [1 .. MaxPruefItems] of integer;
begin
  j := ErgebnisGrid.Row;
  if Data.PruefAuftrag[j].Art > 0 then
  begin
    GetAnalyseart(Data.PruefAuftrag[j].Art, AnSatz);
    mx := 0;
    Clear(arr, Sizeof(arr));
    for i := 1 to MaxPruefItems do
      if AnSatz.Teil[i].FixListeNr > 0 then
      begin
        b := false;
        for k := 1 to mx do
          if arr[k] = AnSatz.Teil[i].FixListeNr then
            b := true;
        if b = false then
        begin
          mx := mx + 1;
          arr[mx] := AnSatz.Teil[i].FixListeNr;
        end;
      end;
    PbAnlegen(Data.PiDat, Data.PiLfd); // PbAnlegen
    for k := 1 to mx do
    begin
      // hier jetzt Prüfsatz lesen, Metalle eintragen, speichern
      FixListeAbfrage(arr[k], AnSatz, Data, j);
      // für die j. Analyse die FixParameter abfragen
    end;
  end;
end;

procedure TProbeEin.SelectAnalyseZeile(aZeile: integer);
var
  mRect: TGridRect;
begin
  if not Math.InRange(aZeile, 1, MaxPruefAuftrag) or
    (Data.PruefAuftrag[aZeile].Art <= 0) then
    exit;

  mRect.Left := 1;
  mRect.Top := Math.Min(MaxPruefAuftrag, Math.Max(aZeile, 1));
  mRect.Bottom := Math.Max(1, Math.Min(aZeile, MaxPruefAuftrag));
  mRect.Right := ErgebnisGrid.ColCount - 1;
  ErgebnisGrid.Selection := mRect;
end;

procedure TProbeEin.SelectRow(ARow: integer);
var
  i: integer;
  Rect: TGridRect;
begin
  Rect.Top := 1;
  Rect.Left := 1;
  Rect.Bottom := 0;
  for i := 1 to MaxPruefAuftrag do
  begin
    if Data.PruefAuftrag[i].Art > 0 then
      Rect.Bottom := i;
  end;
  Rect.Right := ErgebnisGrid.ColCount - 1;
  ErgebnisGrid.Selection := Rect;
end;

procedure TProbeEin.SetBarcode(aBarCode: TfrxBarcodeType);
var
  i: integer;
begin
  for i := 0 to frxReport1.ComponentCount - 1 do
  begin
    if (frxReport1.Components[i] is TfrxBarCodeView) then
    begin
      TfrxBarCodeView(frxReport1.Components[i]).BarType := aBarCode;
      break;
    end; // if
  end; // for
end;

procedure TProbeEin.SetEtikettBreite(aZoom: Double);
var
  i: integer;
  mReportPage: TfrxReportPage;
  mBarcodeView: TfrxBarCodeView;
  mBarcodeViewBreite: Extended;
begin
  mBarcodeViewBreite := 0;
  // for I := 0 to frxReport1.ComponentCount - 1
  // do begin
  // if (frxReport1.Components[i] is TfrxBarcodeView)
  // then begin
  // mBarcodeView := TfrxBarcodeView(frxReport1.Components[i]);
  // mBarcodeView.Zoom := aZoom;
  // mBarcodeView.Width := fBarcodeDesignWidth * aZoom;
  // mBarcodeViewBreite := mBarcodeView.Width;
  // break;
  // end;//if
  // end;//for

  for i := 0 to frxReport1.ComponentCount - 1 do
  begin
    if (frxReport1.Components[i] is TfrxReportPage) then
    begin
      mReportPage := TfrxReportPage(frxReport1.Components[i]);

      if (mReportPage.Width - 0.2 < mBarcodeViewBreite) then
      begin
        while (mReportPage.Width - 0.2 < mBarcodeViewBreite) do
          mReportPage.Width := mReportPage.Width + 0.1;
      end
      else if (mReportPage.Width > mBarcodeViewBreite + 0.2) then
      begin
        while (mReportPage.Width + 0.2 > mBarcodeViewBreite) do
          mReportPage.Width := mReportPage.Width - 0.1;
      end;

      break;
    end;
  end;
end;

procedure TProbeEin.SetFeld(Sender: TWinControl; PageInd: integer; InpArt: byte);
begin
  MaxIn := MaxIn + 1;
  InArr[MaxIn].Sender := Sender;
  InArr[MaxIn].PageIndex := PageInd;
  InArr[MaxIn].InputArt := InpArt;
  InArr[0].InputArt := MaxIn;
end;

procedure TProbeEin.SetPruefauftragGedruckt;
begin
  Data.DruckKz := (Data.DruckKz or cPruefauftragDruckKz);
  CheckPruefauftragDruckKz;
end;

procedure TProbeEin.SetzeTextaus1Click(Sender: TObject);
begin
  mtPA.Edit;
  mtPA['Text'] := PaBemerkung.Lines.Text;
  mtPA.Post;
end;

procedure TProbeEin.ShowCSM;
begin
  exit;
  // if Assigned(FUniLabAuftrag) then
  // begin
  // FUniLabAuftrag.BringToFront;
  // FUniLabAuftrag.prpProbe := Data;
  // FUniLabAuftrag.DoRefresh;
  // FUniLabAuftrag.Show;
  // end;
end;

procedure TProbeEin.SorteDblClick(Sender: TObject);
var
  Prg: TTextEingabe;
begin
  Application.CreateForm(TTextEingabe, Prg);
  Prg.Init(18); // ermöglicht die Bearbeitung der Datei SORTEN.TXT
  BelegeSorteNeu := true;
end;

function TProbeEin.StrukturAuswahl: Integer;
var
  Match: TMatchAuswahl;
begin
  Application.CreateForm(TMatchAuswahl, Match);
  Match.Init(14, 0);
  Match.ShowModal;
  if Match.SuchNummer > 0 then
    result := Match.SuchNummer
  else
    result := 0;
  Match.Free;
end;

procedure TProbeEin.StrukturLabelDblClick(Sender: TObject);
var
  i: integer;
  st: string;
  Struktur: StrukturType;
  Match: TMatchAuswahl;
begin
  st := Calls.GetStrukturStringAusKey(Data.StrukturKey);
  Application.CreateForm(TMatchAuswahl, Match);
  Match.SuchStr := st;
  Match.Init(14, 0);
  Match.Caption := gx('2992:Zuordnung');
  Match.ShowModal;
  i := Match.SuchNummer;
  LoadStruktur(i, Struktur);
  st := Match.SuchStr;
  Match.Free;
  Data.StrukturKey := Struktur.Kennung;
  StrukturLabel.Caption := gx('2993:Bereich: ') + st;
end;

function TProbeEin.SucheFreienPruefauftrag(var aProbe: ProbenType): PPruefAuftrag;
var
  i: integer;
begin
  result := nil;
  i := SucheFreiePruefauftragZeile(aProbe);
  if ((i > 0) and (i <= MaxPruefAuftrag)) then
  begin
    result := Addr(aProbe.PruefAuftrag[i]);
    FillChar(result^, Sizeof(aProbe.PruefAuftrag[i]), 0);
    result^.ULfd := i;
  end;
end;

function TProbeEin.SucheFreiePruefauftragZeile(aProbe: ProbenType): Integer;
var
  i: integer;
begin
  result := -1;
  for i := 1 to MaxPruefAuftrag do
  begin
    if (aProbe.PruefAuftrag[i].Art = 0) then
    begin
      result := i;
      exit;
    end; // if
  end; // for
end;

procedure TProbeEin.Termindatumsetzen1Click(Sender: TObject);
var
  sDatum: astring;
  dDatum: TTag;
  i, von, bis: integer;
begin
  sDatum := InputBox(gx('5552:Termin für markierte Analysen der Probe setzen'),
    gx('5553:Bitte Datum eingeben:'), 'T');
  dDatum := ParseDatum(sDatum);
  // zurinfo(datumstri(dDatum));
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis > MaxPruefAuftrag then
    bis := MaxPruefAuftrag;

  for i := von to bis do
    if (Data.PruefAuftrag[i].Art > 0) and (Data.PruefAuftrag[i].Status <= 1) and
      (Data.Abgeschlossen = 0) then
      Data.PruefAuftrag[i].TerminDat := dDatum;
  SaveProbe(fSatzNr,
            Data,
            ProbenAnalysenListe);
  Load;
end;

procedure TProbeEin.tmProbenCheckTimer(Sender: TObject);
begin
  if (fPI64 > 0)
  and(fInfoForm.Visible)
  and(not fNoInfoForm)
  then begin
    tmProbenCheck.Enabled := false;
    fProbeManager.CheckProbe(Data,
                             not srcProbeEx.DataSet.FieldByName('PruefauftragGedrucktAm').IsNull,
                             Handle,
                             [chkPruefVorhanden,
                              chkPruefauftragGedruckt,
                              chkPAgegenKundeNr,
                              chkPruefgegenProbePruefauftrag,
                              chkProbenbegleitscheinGedruckt],
                              // Info-Fenster immer zeigen
                              false // aInfoNurbeiFehler
                              );
  end;
end;

procedure TProbeEin.UnterauftragTerminBelegen(j: integer; AnSatz: AnalyseType);
var
  d, k: integer;
  st: string;
  Stl: TStringlist;
begin
  if Data.PruefAuftrag[j].TerminDat = 0 then
  begin
    Stl := TStringlist.create;
    GetStlFromBuffer(AnSatz.Unterauftragnehmer,
      Sizeof(AnSatz.Unterauftragnehmer), Stl);
    if Stl.Count > 0 then
      st := GetStringAbschnitt(Stl[0], 1)
    else
      st := '';
    Stl.Free;
    k := Vali(st);
    d := DatumVali(Datum); // heute eingetragen
    if Data.PiDat > d then
      d := Data.PiDat; // für morgen eingetragen
    if k = 0 then
      d := Data.TerminDat
    else if Pos(gx('2743:WT'), Ups(st)) > 0 then
    begin
      while k > 0 do
      begin
        d := d + 1;
        if DatumTest(Datumstri(d)) in [1 .. 5] then
          k := k - 1;
      end;
    end
    else
    begin
      while k > 0 do
      begin
        d := d + 1;
        if DatumTest(Datumstri(d)) in [1 .. 7] then
          k := k - 1;
      end;
    end;
    Data.PruefAuftrag[j].TerminDat := d;
    // Data.PruefAuftrag[j].TerminZeit:=0;                             //MD 10.02.2012 Zeit darf nicht auf auf 0 gesetzt werden
  end;

end;

procedure TProbeEin.Vereinbarungen1Click(Sender: TObject);
var
  Stl: TStringlist;
  Memo: TMemotext;
begin
  Application.CreateForm(TMemotext, Memo);
  Memo.InfoLabel.Caption := gx('2904:Folgende Vereinbarungen bestehen mit diesem Kunden:');
  Memo.Caption := gx('2905:Vereinbarungen');
  Memo.TextFeld.Color := $80FFFF; // clYellow;
  Stl := TStringlist.create;
  GetStlFromBuffer(KuSatz.ProbeneingangNotizen,
                   Sizeof(KuSatz.ProbeneingangNotizen), Stl);
  Memo.TextFeld.Lines.Clear;
  Memo.TextFeld.Lines.AddStrings(Stl);
  Stl.Free;
  Memo.Init; // muss später selbst geschlossen werden
  MerkVereinbarungHwnd := Memo.Handle;
  self.BringToFront; // das aktuelle Fenster bleibt aktiv!
end;

procedure TProbeEin.VermerkeKorrekturPruefsatzClick(Sender: TObject);
begin
  // Korrektur vermerken
  // Beim Schliessen vom Ergebnis-Fenster abfragen.
  fKorrekturVermerkt := true;
  LadisMessage('Korrekturen sind vermerkt!' + #13#10'(Nicht gespeichert!)');
end;

procedure TProbeEin.WdAktivierenButtonClick(Sender: TObject);
var
  i, j, k, gr, mxwd: integer;
  d: TTag;
  ar: array [1 .. 20] of byte;
  mAnalyseList: TStringlist;
  mAnsatz: AnalyseType;
  s: string;
  mPI64: Int64;
  mKuSatz: KundenType;
  mMerkProbenSatz: ProbenType;
begin
  mMerkProbenSatz := Data;
  mAnalyseList := TStringlist.create;
  try
    if Calls.CheckZugriffT(102) = false then
    begin
      Load;
      Merk := Data;
      exit;
    end;
    SaveButtonClick(Sender);
    Clear(ar, Sizeof(ar));
    k := 0;
    mxwd := 0;
    for i := 1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].WennDannTabNr in [1 .. 20] then
        if Data.PruefAuftrag[i].WennDannTabNr > mxwd then
          mxwd := Data.PruefAuftrag[i].WennDannTabNr;
    // höchste bisherige wd-Stufe suchen
    // begin
    // Data.WennDannTab[Data.PruefAuftrag[i].WennDannTabNr].WdAnalyse:=Data.PruefAuftrag[i].Art;
    // ar[Data.PruefAuftrag[i].WennDannTabNr]:=1;
    // end;
    mxwd := mxwd + 1; // nächste wd-Stufe errechnen
    for i := 1 to 20 do
      // if (Data.WennDannTab[i].WdAnalyse>0) and (Data.WennDannTab[i].WdGrp>0) and (ar[i]=0)
      if (Data.WennDannTab[i].Art > 0) and (Data.WennDannTab[i].WdGrp = mxwd)
      then // noch nicht verbucht
      begin
        k := i;
        { for j:=1 to MaxPruefauftrag do
          if Data.PruefAuftrag[j].Art=Data.WennDannTab[i].WdAnalyse
          then begin k:=0; break; end; }
        if k > 0 then
          break;
      end;
    if k = 0 then
      ZurInfo(gx('2941:Es ist keine Wenn/Dann-Analyse mehr fällig.'))
    else
    begin
      // gr:=Data.WennDannTab[k].WdGrp;  // gewünschte Gruppe übernehmen
      if fArchivMj > 0 then
      begin
        // hier alle PB-Analysen und PI-Rumpf aus dem Archiv holen und im laufenden Teil speichern und im Archiv löschen
        // und das Kennzeichen "abgeschlossen" wieder wegnehmen
        Data.DruckKz := ((Data.DruckKz and cEtikettDruckKz) and $07);
        { TODO -cDoppelte Proben : MovePiArchivToLfd }
        // MD 19.06.2013 Alle Kennzeichen außer "Label gedruckt" zurücksetzen
        // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
        // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
        if not(TReturnCheck.StaticCheck(MovePiArchivToLfd(Data.PiDat,
                                                          Data.PiLfd,
                                                          fSatzNr,
                                                          fArchivMj,
                                                          SaveArProbeMitCheck)))
        then begin
          Data := mMerkProbenSatz;
          exit;
        end;//if

        // einmal komplett ummodeln und neues snr+ArchivMJ merken
        LoadProbe(fSatzNr, Data); // aus dem neuen Datenspeicher holen
        // trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' wurde wieder geöffnet, Analyse hinzugefügt.');
      end;//if

      gr := mxwd; // nächste gewünschte Gruppe
      for i := 1 to 20 do
        // if (Data.WennDannTab[i].WdAnalyse>0) and (Data.WennDannTab[i].WdGrp=gr) and (ar[i]=0)
        if (Data.WennDannTab[i].Art > 0) and (Data.WennDannTab[i].WdGrp = gr)
        then begin
          Data.WennDannTab[i].WdDat := DatumVali(Datum);
          // MD 10.11.2011 Beginn
          if Data.WennDannTab[i].TerminDat = 0 then
          begin
            Data.WennDannTab[i].TerminDat := Data.TerminDat;
          end;
          // MD 10.11.2011 Ende
          Data.WennDannTab[i].WdWer := Zugriff.Nummer;
          if Zugriff.Nummer = -1 then
            Data.WennDannTab[i].WdWer := 1; // das bin ich
          WdGrid.Cells[3, i] := Datumstri(Data.WennDannTab[i].WdDat);
          WdGrid.Cells[4, i] := Stri(Data.WennDannTab[i].WdWer) + ' ' + GetMitarbeiterKuerzel(Data.WennDannTab[i].WdWer);
          WdGrid.Cells[5, i] := Datumstri(Data.WennDannTab[i].TerminDat);
          WdGrid.Cells[6, i] := '';
          TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
          if not Assigned(FUniLabSql)
          or checkAnalyseCSM(mPI64, Data.WennDannTab[i].Art) then
          begin
            for j := 1 to MaxPruefAuftrag do
              if Data.PruefAuftrag[j].Art = 0 then // freie Stelle gefunden
              begin
                Clear(Data.PruefAuftrag[j], Sizeof(Data.PruefAuftrag[j]));
                Data.PruefAuftrag[j].Art := Data.WennDannTab[i].Art;
                Data.PruefAuftrag[j].WennDannTabNr := gr;
                // hier die Gruppe einspeichern
                Data.PruefAuftrag[j].FuerKunde := 0; // immer vorgeben
                s := Datumstri(Data.WennDannTab[i].TerminDat);
                Data.PruefAuftrag[j].TerminDat := TKalenderData.KalkTermin(Data.WennDannTab[i].Art, FHeute,
                // MS: 06.07.2018
                // Data.WennDannTab[i].TerminDat nicht als
                // BisDatum übergeben, sondern FHeute.
                // Data.WennDannTab[i].TerminDat,
                FHeute, TProbenTermin.StaticErmittleTerminTage(self.getStandardTerminTage));
                Data.PruefAuftrag[j].TerminZeit := Data.WennDannTab[i].TerminZeit;
                mAnalyseList.AddObject(IntToStr(j),
                                       NeueAnalyseZeile(Data.WennDannTab[i].Art));
                GetKunde(GetKuNrFuerAuftrag(j, Data), mKuSatz);
                InitProbenAnalysen(mKuSatz);
                break;
              end;//if
          end;//if
        end;// if
      // Einpacken(false);
      // PbAnlegen(Data.PiDat,Data.PiLfd);
      Data.DruckKz := ((Data.DruckKz and cEtikettDruckKz) and $07);
      // MD 19.06.2013 Alle Kennzeichen außer "Label gedruckt" zurücksetzen
      SaveButtonClick(nil);
      AddAuftraege(mAnalyseList);
      PbAnlegen(Data.PiDat, Data.PiLfd); // autom. vervollständigen
    end;
  finally
    for i := 0 to mAnalyseList.Count - 1 do
    begin
      if Assigned(mAnalyseList.Objects[i]) then
        mAnalyseList.Objects[i].Free;
    end;
    mAnalyseList.Free;
  end;
end;

procedure TProbeEin.WdGridSelectCell(Sender: TObject; ACol, ARow: integer; var CanSelect: boolean);
var
  X, Y, d, k, mTage: integer;

  MitSatz: ZugriffType;
begin
  CanSelect := false;
  if (ACol > 2) and (ValNr(WdGrid.Cells[2, ARow]) = 0) then
    exit; // keine Analysenart
  if (ACol = 3) and (DatumVali(WdGrid.Cells[3, ARow]) > 0) then
  begin { canselect:= True; }
    exit;
  End;
  if (ACol = 4) and (DatumVali(WdGrid.Cells[3, ARow]) > 0) then
  begin { canselect:= True; }
    exit;
  End;
  CanSelect := true;
  X := WdGrid.Col;
  Y := WdGrid.Row;
  if ValNr(WdGrid.Cells[2, Y]) > 0 then
  begin
    case X of
      2:
        begin
          if DatumVali(WdGrid.Cells[3, Y]) = 0 then
          begin
            WdGrid.Cells[3, Y] := Datum;
            WdGrid.Cells[5, Y] := ''; // neu belegen
          end;
          if Length(WdGrid.Cells[4, Y]) = 0 then
          begin
            WdGrid.Cells[4, Y] := Stri(Zugriff.Nummer) + ' ' +
              Strip(Zugriff.Kuerzel);
            if Zugriff.Nummer = -1 then
              WdGrid.Cells[4, Y] := '1 *'; // das bin ich
          end;
          if DatumVali(WdGrid.Cells[5, Y]) = 0 then
          begin
            d := TKalenderData.KalkTermin(ValNr(WdGrid.Cells[2, Y]), FHeute, 0,
              TProbenTermin.StaticErmittleTerminTage
              (self.getStandardTerminTage));

            WdGrid.Cells[5, Y] := Datumstri(d);
            if (Y > 1) and (WdGrid.Cells[5, Y] = WdGrid.Cells[5, Y - 1]) then
              WdGrid.Cells[6, Y] := WdGrid.Cells[6, Y - 1];
          end;
        end;
      3:
        if (DatumVali(WdGrid.Cells[3, Y]) = 0) then
        begin
          if (DatumVali(WdGrid.Cells[3, Y]) = 0) then
          begin
            WdGrid.Cells[3, Y] := Datum;
            d := TKalenderData.KalkTermin(ValNr(WdGrid.Cells[2, Y]), FHeute,
              FHeute, TProbenTermin.StaticErmittleTerminTage
              (self.getStandardTerminTage));

            WdGrid.Cells[5, Y] := Datumstri(d);
          end;
        end;
      5:
        if (DatumVali(WdGrid.Cells[5, Y]) = 0) then
        begin
          WdGrid.Cells[3, Y] := Datum;
          d := TKalenderData.KalkTermin(ValNr(WdGrid.Cells[2, Y]), FHeute,
            FHeute, TProbenTermin.StaticErmittleTerminTage
            (self.getStandardTerminTage));

          WdGrid.Cells[5, Y] := Datumstri(d);
        end;
    end;
    Y := ARow;
    case ACol of
      3:
        if (DatumVali(WdGrid.Cells[3, Y]) = 0) then
        begin
          if (DatumVali(WdGrid.Cells[3, Y]) = 0) then
          begin
            WdGrid.Cells[3, Y] := Datum;
            d := TKalenderData.KalkTermin(ValNr(WdGrid.Cells[2, Y]),
              DatumVali(WdGrid.Cells[3, Y]), DatumVali(WdGrid.Cells[3, Y]),
              TProbenTermin.StaticErmittleTerminTage
              (self.getStandardTerminTage));

            WdGrid.Cells[5, Y] := Datumstri(d);
          end;
        end;
      4:
        if (Y > 0) { and
          (ValNr(WdGrid.Cells[4,y])=0) }
        // MD 27.02.2012
        then
        begin
          WdGrid.Cells[4, Y] := Stri(Zugriff.Nummer) + ' ' +
            Strip(Zugriff.Kuerzel);
          if Zugriff.Nummer = -1 then
            WdGrid.Cells[4, Y] := '1 *';
        end;
      5:
        if (Y > 0) and (DatumVali(WdGrid.Cells[5, Y]) = 0) then
        begin
          if Trim(WdGrid.Cells[5, Y]) = '' then
          Begin
            d := TKalenderData.KalkTermin(ValNr(WdGrid.Cells[2, Y]),
              DatumVali(WdGrid.Cells[3, Y]), DatumVali(WdGrid.Cells[3, Y]),
              TProbenTermin.StaticErmittleTerminTage
              (self.getStandardTerminTage));

            WdGrid.Cells[3, Y] := Datum;
          End
          else
          Begin
            d := ParseDatum(WdGrid.Cells[5, Y]);
          End;
          WdGrid.Cells[5, Y] := Datumstri(d);
        end;
      6:
        if (Y > 1) and (DatumVali(WdGrid.Cells[3, Y])
          = DatumVali(WdGrid.Cells[3, Y - 1])) and
          (DatumVali(WdGrid.Cells[5, Y]) = DatumVali(WdGrid.Cells[5, Y - 1]))
          and (Length(WdGrid.Cells[6, Y - 1]) > 0) and
          (Length(WdGrid.Cells[6, Y]) = 0) then
          WdGrid.Cells[6, Y] := WdGrid.Cells[6, Y - 1];
      // aus vorheriger Zeile übernehmen
    end;
    k := ValNr(WdGrid.Cells[4, Y]);
    GetZugriff(k, MitSatz);
    if MitSatz.Nummer = 0 then
      WdGrid.Cells[4, Y] := '';
  end;
end;

procedure TProbeEin.weitereAenderungen1Click(Sender: TObject);
var
  i, z, sn: integer;
  Grid: TGridEingabe;
  PrSatz: PruefType;
begin
  z := ErgebnisGrid.Row;
  if (z < 1) or (z > MaxPruefAuftrag) then
    exit;
  if Data.PruefAuftrag[z].Art = 0 then
    exit;
  sn := PruefVZ.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, z));
  if sn = 0 then
    exit;
  fSeek(fPruef, sn);
  fRead(fPruef, PrSatz);

  Application.CreateForm(TGridEingabe, Grid);
  Grid.Caption := gx('2948:Eingaben zu ') + cxPI + GetPiKey(Data.PiDat,
    Data.PiLfd) + '-' + Stri(z);
  Grid.SetAnzahl(5);
  Grid.Grid.Cells[0, 0] := gx('2949:lfd.');
  Grid.Grid.Cells[1, 0] := gx('2950:Art');
  Grid.Grid.Cells[2, 0] := gx('2951:Wert');
  for i := 1 to 5 do
    Grid.Grid.Cells[0, i] := Stri(i) + '.';
  Grid.Grid.Cells[1, 1] := gx('2952:Kundenauftrag-Nummer');
  Grid.Grid.Cells[1, 2] := gx('2953:Nachuntersuchung-Zuordnung (Zeile)');
  Grid.Grid.Cells[1, 3] := gx('2954:abweichender Termin');
  Grid.Grid.Cells[1, 4] := gx('2955:abw. Termin - Uhrzeit');
  Grid.Grid.Cells[1, 5] := gx('2956:Wenn/Dann-Zurordnung');
  Grid.Grid.Cells[2, 1] := Strip(PrSatz.KundenAuftrag);
  Grid.Grid.Cells[2, 2] := Stri(Data.PruefAuftrag[z].NachuntersuchNr);
  Grid.Grid.Cells[2, 3] := Datumstri(Data.PruefAuftrag[z].TerminDat);
  Grid.Grid.Cells[2, 4] := ZeitStri(Data.PruefAuftrag[z].TerminZeit);
  Grid.Grid.Cells[2, 5] := Stri(Data.PruefAuftrag[z].WennDannTabNr);
  Grid.ShowModal;
  if Grid.Ergebnis = 1 then
  begin
    fSeek(fPruef, sn);
    fRead(fPruef, PrSatz);
    SetStr(Grid.Grid.Cells[2, 1], PrSatz.KundenAuftrag,
      Sizeof(PrSatz.KundenAuftrag));
    fSeek(fPruef, sn);
    fWrite(fPruef, PrSatz);
    Data.PruefAuftrag[z].NachuntersuchNr := ValNr(Grid.Grid.Cells[2, 2]);
    Data.PruefAuftrag[z].TerminDat :=
      DatumVali(FormDatum(Grid.Grid.Cells[2, 3]));
    Data.PruefAuftrag[z].TerminZeit := ZeitVali(Grid.Grid.Cells[2, 4]);
    Data.PruefAuftrag[z].WennDannTabNr := ValNr(Grid.Grid.Cells[2, 5]);
    ErgebnisAnzeigeZeile(z);

  end;

end;

procedure TProbeEin.WennDannEintragNr1Click(Sender: TObject);
var
  i, von, bis, Kubis: integer;
  st: string;
begin
  if Calls.CheckZugriffT(103) = false then
  begin
    Load;
    Merk := Data;
    exit;
  end;
  Kubis := 0;
  for i := 1 to 20 do
    if Data.WennDannTab[i].Art > 0 then
      Kubis := i;
  st := Strip(InputBox(gx('2937:Wenn/Dann zuordnen'),
    gx('2938:Welchem Wenn/Dann-Eintrag 0-') + Stri(Kubis) +
    gx('2939: zuordnen ?'), ''));
  if Length(st) = 0 then
    exit;
  Kubis := ValNr(st);
  if (Kubis < 0) or (Kubis > 20) then
    exit;
  if (Kubis > 0) and (Data.WennDannTab[Kubis].Art = 0) then
    exit;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis > MaxPruefAuftrag then
    bis := MaxPruefAuftrag;
  for i := von to bis do
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      Data.PruefAuftrag[i].WennDannTabNr := Kubis;
      ErgebnisGrid.Cells[cGridErgebnis_WennDannTabNr, i] := Stri(Kubis);
      // MD 30.08.2012
    end;

end;

procedure TProbeEin.WMSteuerung(var iMessage: TWMChar);
begin
  if iMessage.CharCode = 10 then
    SaveButtonClick(nil)
  else if iMessage.CharCode = 11 // neu laden
  then
  begin
    Load;
    Merk := Data;
  end
  else if iMessage.CharCode = 12 // Position setzen
  then
  begin
    if iMessage.KeyData in [1 .. MaxPruefAuftrag] then
      ErgebnisGrid.Row := iMessage.KeyData;
  end
  else if iMessage.CharCode = 13 // schließen, ins Archiv verschoben
  then
  begin
    Close; // evtl. eine Message an Auswahlfenster diesen Kunden zu schließen
    if true then
      PostMessage(ParentHandle, WM_USER + 1, 21, fSatzNr)
      // 21=Node mit snr schliessen
    else
    begin
      PostMessage(ParentHandle, WM_USER + 1, 20, Data.KundenNummer0);
      // 20=Kundenzweig schliessen
      if Data.KundenNummer1 > 0 then
        PostMessage(ParentHandle, WM_USER + 1, 20, Data.KundenNummer1);
      // 20=Kundenzweig schliessen
      if Data.KundenNummer2 > 0 then
        PostMessage(ParentHandle, WM_USER + 1, 20, Data.KundenNummer2);
      // 20=Kundenzweig schliessen
    end;
  end
  else
    inherited; // sucht in der Behandlungsroutine weiter nach oben durch
end;

procedure TProbeEin.ZusatzPBKundeClick(Sender: TObject);
var
  i, von, bis, Kubis: integer;
  st: string;
  KuSatzXML: KundenType;
begin
  if Calls.CheckZugriffT(62) = false then
    exit;
  SaveButtonClick(nil);
  Kubis := 0;
  Kubis := Vali(InputBoxE(gx('5822:Zusatz PB-XML für Kunde'),
    gx('1622:Kunde-Nr.'), Stri(Kubis)));
  if (Kubis > 0) then
  begin
    GetKunde(Kubis, KuSatzXML);
    st := Strip(KuSatzXML.Firma) + ' ' + Strip(KuSatzXML.Zusatz1);
    Kubis := KuSatzXML.Nummer;
  end
  else
  begin
    st := '';
  end;
  von := ErgebnisGrid.Selection.Top;
  bis := ErgebnisGrid.Selection.Bottom;
  if von < 1 then
    von := 1;
  if bis > MaxPruefAuftrag then
    bis := MaxPruefAuftrag;
  for i := von to bis do
  begin
    if Data.PruefAuftrag[i].Art > 0 then
    begin
      Data.PruefAuftrag[i].ZusatzPB4KundNr := Kubis;
      ErgebnisGrid.Cells[cGridErgebnis_NachuntersuchNr, i] :=
        Stri(Data.PruefAuftrag[i].ZusatzPB4KundNr);
      ErgebnisGrid.Cells[cGridErgebnis_WennDannTabNr, i] := st;
    end;
  end;
end;

/// Honeytrace prüfen
/// Prüft, ob der Kunde einen Prüfbericht möchte.
/// In "aProbenAnalysenListe" sind alle Analysen der Probe.
/// In "aDruckListe" sind alle Analysen, die in den Prüfbericht einfließen sollen.
/// Honeytrace prüfen
/// Prüft, ob der Kunde einen Prüfbericht möchte.
/// In "aProbenAnalysenListe" sind alle Analysen der Probe.
/// In "aDruckListe" sind alle Analysen, die in den Prüfbericht einfließen sollen.
{{
Honeytrace prüfen
}
{{
Prüft, ob der Kunde einen Prüfbericht möchte.
In "aProbenAnalysenListe" sind alle Analysen der Probe.
In "aDruckListe" sind alle Analysen, die in den Prüfbericht einfließen sollen.
}



initialization
  TProbeEin.StaticNeuPI_List:= TStringlist.Create;
  TProbeEin.StaticNeuPI_List.Sorted := true;
  TProbeEin.StaticNeuPI_List.Duplicates:= TDuplicates.dupIgnore;
finalization
  TProbeEin.StaticNeuPI_List.Free;

end.

































