{ i.i. }
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.04.2001
  Die Zeiterfassung eines Tageszettels. }

// Historie:
// MD 10.10.2011 Personenschlüssel präfixfrei suchen
// MD 18.10.2011 Unterauftragsvergabe
// MD 25.10.2011 Versandtermin bei Unteraufträgen
// MD 25.11.2011 Falls kein Wert in der Werte Liste -> Zahl andrucken
// MD 08.12.2011 mehrere Ergebnistexte auf Prüfbericht drucken
// MD 05.03.2012 Wenn Werteliste -> Flag ZusWert berücksichtigen
// MD 20.03.2012 Bestimmungsgrenzen in Probe speichern
// MD 21.03.2012 Editierte Bestimmungsgrenzen zurückspeichern
// MD 01.06.2012 Bestimmungsgrenzen überschreiben
// MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
// MD 06.11.2012 Alternative Methode auf dem Prüfbericht
// MD 06.05.2013 Vorbelegung der Bestimmungsgrenzen bei fixen Parameter überarbeitet
// MD 05.11.2013 Funktion ComboBox Personenkuerzel für Beginn und Ende der Analyse geändert
// KAF 08.07.2015 Open text file from a folder 'KUNDEN_BEMERK' by TBemerkungTextForm.
// KAF 10.07.2015 Is exist Bemerkung file - open it
// XF 30.06.2017 Schick nach Website die PB-Info, wenn «fertig+druck» Knopf gedruck ist.
// MS 14.11.2017 PB-Abschluss per Scanner
// MS 28.03.2018
// Die Routine "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.
// Wenn dieser nil ist, werden die Sprachen in der Unit "Auswert.pas" in der Routine "DruckePruefBerichtSub3" bestimmt.
// MS 12.07.2019
// NMR Import eingebaut.
// MS 05.01.2021
// Zusatz-Texte eingebaut

unit Probe4;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  uUniLabSql, uPbVersandManager, uLaborManager,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Menus,
  uStapelAbschlussPB,uWirkstoff,uKundeEx,uProbeManager,
  Typen, Sonstig, Calls, NeuFrage, NetzIO, DruFrage, CheckLst, Bemerkung,
  BemerkungText, uPruefSatz,Data.Win.ADODB, uPollenanalyse,
  uUniLabCSV, ShellApi, uPDF, uPoaPara, dC13, JvExStdCtrls, JvEdit, uZusatzInfo,
  JvExButtons, JvBitBtn, Vcl.DBCtrls, JvMenus, JvCombobox,dNMR,uProbenAnalyse,
  System.Generics.Collections, System.Generics.Defaults, uMesswertExDB, dSyncDB,
  uMesswertEx, Vcl.Mask, JvExMask, JvToolEdit, JvMaskEdit, JvCheckBox, uMessageReceiver, uBrukerProbenAnalyse, dParameter,
  uA_VersionProbenAnalyseForm;

type
  TPruefEinzelModus = (pemNormal, pemCheckOhneBefund);
  TPollenanalysePruefen = function (aPI: Int64; aVon, aBis: integer; aMitMeldungOk: Boolean; aMitMeldungKeinePOA: Boolean): Boolean of object;
  TPruefEinzel = class(TForm)
      StatusZeile: TStatusBar;
      HelpButton: TSpeedButton;
      DrButton: TSpeedButton;
      OkButton: TButton;
      ErrButton: TButton;
      SaveButton: TButton;
      NameLabel: TLabel;
      DatumLabel: TLabel;
      Label2: TLabel;
      Label3: TLabel;
      Produkt: TEdit;
      ChargenKennung: TEdit;
      KurzLabel: TLabel;
      PruefGrid: TStringGrid;
      ErfassBox: TCheckBox;
      ErgLabel: TLabel;
      PopupOpen: TPopupMenu;
      PopRuecksetzen: TMenuItem;
      PbLabel: TLabel;
      BeginnDatum: TEdit;
      BeginnLabel: TLabel;
      EndeDatum: TEdit;
      EndeLabel: TLabel;
      BeginnPersonKuerzelBox: TComboBox;
      Label4: TLabel;
      BeginnZeit: TEdit;
      EndeZeit: TEdit;
      EndePersonKuerzelBox: TComboBox;
      BeginnButton: TButton;
      EndeButton: TButton;
      Unterschrift: TComboBox;
      ErfassGroup: TGroupBox;
      Label1: TLabel;
      PruefberichtSofortdruck: TMenuItem;
      Korrekturseite: TMenuItem;
      FertigDruck: TButton;
      Beurteilung1: TMenuItem;
      PruefLabel: TLabel;
      Unterauftrag: TCheckBox;
      PruefberichtNotizButton: TButton;
      Label5: TLabel;
      AbschlussLabel: TLabel;
      abschliessen1: TMenuItem;
      Button1: TButton;
      Label6: TLabel;
      ErgebnistextNr: TEdit;
      SuchButton: TSpeedButton;
      AbschlussButton: TButton;
      ErfassKuerzel: TEdit;
      UAuftragNehmer: TComboBox;
      LVersanddatum: TLabel;
      EVersanddatum: TEdit;
      ErgebnisTextNr2: TEdit;
      ErgebnisTextNr3: TEdit;
      ErgebnisTextNr4: TEdit;
      ErgebnisTextNr5: TEdit;
      ButtonBestGrenzen: TButton;
      cbAltMeth: TCheckBox;
      PnlPIImLabor: TPanel;
      PnlPBGenehmigung: TPanel;
      PBGenehmKuerzelBox: TComboBox;
      PBGenehmZeit: TEdit;
      PBGenehmDatum: TEdit;
      Label11: TLabel;
      Label12: TLabel;
      EndePersonImLaborKuerzelBox: TComboBox;
      Label7: TLabel;
      Label8: TLabel;
      Label9: TLabel;
      EndeDatumImLabor: TEdit;
      BeginnZeitImLabor: TEdit;
      EndeZeitImLabor: TEdit;
      EndeButtonImLabor: TButton;
      BeginnButtonImLabor: TButton;
      BeginnPersonImLaborKuerzelBox: TComboBox;
      Label10: TLabel;
      BeginnDatumImLabor: TEdit;
      btnBemerkung: TButton;
      chbStandardtext: TCheckBox;
      Label13: TLabel;
      edZusatzInfo01: TJvEdit;
      edZusatzInfo02: TJvEdit;
      edZusatzInfo03: TJvEdit;
      edZusatzInfo04: TJvEdit;
      edZusatzInfo05: TJvEdit;
      edWirkstoff: TJvEdit;
      popWirkstoff: TJvPopupMenu;
      WirkstoffeAutomatischzuordnen1: TMenuItem;
      Wirkstoffeauwhlen1: TMenuItem;
      Wirkstoffeenternen1: TMenuItem;
      Wirkstoffeansehen1: TMenuItem;
      Label14: TLabel;
      N1: TMenuItem;
      cmbAkk: TJvComboBox;
      Label15: TLabel;
      chkGenehmigt: TJvCheckBox;
    btnA_Version: TButton;
    procedure StatusAnzeige;
    procedure LoadAll;
    procedure Load;
    procedure SeiteBewerten;
    procedure Run(ProbenBegleitscheinScanned: Boolean);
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
    procedure ButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure NameLabelDblClick(Sender: TObject);
    procedure KundenEingabe(KuNr: integer);
    procedure PruefLabelAnzeige;
    procedure BemerkungClick(Sender: TObject; create: Boolean);
    procedure PruefdatenAktualisieren(Sender: TObject);
    procedure PruefGridSelectCell(Sender: TObject; ACol, ARow: integer; var CanSelect: Boolean);
    procedure ErfassBoxClick(Sender: TObject);
    procedure ErfassBoxContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure DatumChange(Sender: TObject);
    procedure BeginnEndeButtonClick(Sender: TObject);
    procedure PruefberichtSofortdruckClick(Sender: TObject);
    procedure Beurteilung1Click(Sender: TObject);
    procedure PruefberichtNotizButtonClick(Sender: TObject);
    procedure PopRuecksetzenClick(Sender: TObject);
    procedure abschliessen1Click(Sender: TObject);
    procedure SuchButtonClick(Sender: TObject);
    procedure UnterauftragClick(Sender: TObject);
    procedure ButtonBestGrenzenClick(Sender: TObject);
    procedure BlockierenImLaborFelder;
    procedure CheckGridItemsSumVrhlt(pFunktion, pRow: integer);
    procedure btnBemerkungClick(Sender: TObject);
    procedure CheckNegativeVal4C13;
    procedure EinfachExportPB2Web;
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure edWirkstoffExit(Sender: TObject);
    procedure Wirkstoffeauwhlen1Click(Sender: TObject);
    procedure Wirkstoffeenternen1Click(Sender: TObject);
    procedure WirkstoffeAutomatischzuordnen1Click(Sender: TObject);
    procedure Wirkstoffeansehen1Click(Sender: TObject);
    procedure PruefGridMouseMove(Sender: TObject; Shift: TShiftState; X, Y: integer);
    procedure btnGenehmigenClick(Sender: TObject);
    procedure PruefGridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
    procedure cmbDigitsCloseUp(Sender: TObject);
    procedure PruefGridGetEditText(Sender: TObject; ACol, ARow: integer; var Value: string);
    procedure PruefGridSetEditText(Sender: TObject; ACol, ARow: integer; const Value: string);
    procedure chkGenehmigtClick(Sender: TObject);
    procedure btnA_VersionClick(Sender: TObject);
  private
    type
      TAendereStatus = procedure (aMail: TStrings) of object;
      TImportCheckFn = function (const aPI: string; var aPSatz: PruefType; aAenderungen: TStrings): Boolean of object;
  private
    const
      cPruefGrid_lfd = 0;
      cPruefGrid_PruefungAuf = cPruefGrid_lfd + 1;
      cPruefGrid_VarWert = cPruefGrid_PruefungAuf + 1;
      cPruefGrid_Gelb = cPruefGrid_VarWert + 1;
      cPruefGrid_Gruen = cPruefGrid_Gelb + 1;
      cPruefGrid_Einheit = cPruefGrid_Gruen + 1;
      cPruefGrid_Istwert = cPruefGrid_Einheit + 1;
      cPruefGrid_MaxWert = cPruefGrid_Istwert + 1;
      cPruefGrid_Meth = cPruefGrid_MaxWert + 1;
      cPruefGrid_ColCount = cPruefGrid_Meth + 1;
    var
      fPruefEinzelModus: TPruefEinzelModus;
      fKundeEx: TKundeEx;
      fUniLabSql: TdUniLabSql;
      fC13data: TC13data;
      fNMR_Data: TNMR_Data;
      fLastActiveRow: Integer;
      fActiveCol: Integer;
      fZusatzInfo: TZusatzInfo;
      NetJobNr: Byte;
      MaxIn: Integer;
      InArr: InArrType;
      fProbeSatzNr: Integer;
      MerkHint: TNotifyEvent;
      Merk: PruefType;
      KuSatz: KundenType;
      MerkVereinbarungHwnd: hwnd;
      maxRowsOnGrid: Integer;
      fprpStapelAbschlussPB: TStapelAbschlussPB;
      FdUniLabSql: TdUniLabSql;
      FAuftragSqlID: Integer;
      fonPollenanalysePruefen: TPollenanalysePruefen;
      fFkWirkstoffID: Integer;
      fProbenAnalyseWirkstoffID: Integer;
      fPI64: Int64;
      fMesswertExListe: TMesswertExListe;
      fMesswertExDB: TMesswertExDB;
      fGenehmigungSyncDB: TSyncData;
      fOrgGenehmigungsDat: TDatetime;
      fOrgGenehmigungWer: integer;
      fGenemigungAutoZurueck: Boolean;
      fOhneBefundFehlerListePtr: TStringList;
      fBrukerFehlerFn: TBrukerFehlerFn;
      fWirkstoffFehlerFn: TWirkstoffFehlerFn;
      fMeldungFn: TMeldungFn;
      fProbenAnalysenListe: TProbenAnalysenListe;
      fParameterData: TParameterData;
      fProbeManager: TProbeManager;
      fA_VersionProbenAnalyseForm: TA_VersionProbenAnalyseForm;
    procedure FuellUnterschriftCombo;
    procedure DoBefundMessageReceiverPrc(var aMsg: TMessage);
    procedure SetzeLadeLaborzeiten;
    procedure C13_AendereStatus(aMail: TStrings);
    procedure NMR_AendereStatus(aMail: TStrings);
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
    function CheckImportPrim(aCheckFn: TImportCheckFn; aAfterImport: TAendereStatus): Boolean;
    function CheckImport: Boolean;
    procedure OnAfterExit(var Msg: TMessage); message cOnAfterExit;
    function CheckWirkstoffPflicht: Boolean;
    function getPI_Nr: string;
    procedure CheckLetzterPruefbericht;
    procedure ZusatzTextSpeichern(aZusatzEdit: TJvEdit);
    procedure ZusatzTextSetzen(aZusatzEdit: TJvEdit);
    procedure SyncZusatzTextC13;
    procedure SetWirkstoff;
    procedure SelectWirkstoff(aNameFilter: string = '');
    procedure FuelleExtraMesswert;
    procedure DoMessage(const aText: string); overload;
    procedure DoMessage(const aTexte: array of string); overload;
  public
      fPruefSatzNr: Integer;
      Data: ProbenType;
      Ulfd: Integer;
      PSatz: PruefType;
      AnSatz: AnalyseType;
      Abgeschlossen: Boolean;
      ArchivMj: TMonatJahr;
      ParentHandle: hwnd;
    {{
    08.01.2024
    Diese Routine wird aufgerufen, wenn Ladis  mit dem Parameter „/OHNE_BEFUND“ gestartet wrid.
    }
    class procedure StaticLaborManagerDoOhneBefund(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund); static;
    procedure SeiteEinpacken;
    procedure SaveAll;
    procedure CheckGenehmigt;
    {{
    Die Routine wird als Reference-Procedure im Labor-Package von TLaborManager verwendet.
    }
    function DoOhneBefund(aConnection: TAdoConnection; const aPI: string; aULfdNr: integer; aFehlerListe, aOkListe: TStringlist;aUserID: integer; const aUserKz: string): Boolean;
    class function StaticDoOhneBefund(aConnection: TAdoConnection; const aPruefKey: string; aULfdNr: integer; aFehlerListe, aOkListe: TStringlist;aUserID: integer; const aUserKz: string): Boolean; static;
    {{
    Für die Ausgabe von Nachrichten, wenn "DoOhneBefund" aufgerufen wurde.
    }
    procedure MessageBrukerDoOhneBefund(aFehlerListe: TStringList);
    {{
    Für die Ausgabe von Nachrichten, wenn "DoOhneBefund" aufgerufen wurde.
    }
    procedure MessageDoOhneBefund(aFehlerListe: TStringList);
    {{
    Für die Ausgabe von Nachrichten, wenn "DoOhneBefund" aufgerufen wurde.
    }
    procedure MessageWirkstoffDoOhneBefund(aFehlerListe: TStringList);
    {{
    Standardroutine, für die Ausgabe von Nachrichten auf dem Bildschirm.
    }
    procedure ScreenMessage(aMeldung: TStringList);
    property prpPI_Nr: string read getPI_Nr;
    property prpStapelAbschlussPB: TStapelAbschlussPB read fprpStapelAbschlussPB write fprpStapelAbschlussPB;
    property GenehmigungSyncDB: TSyncData read fGenehmigungSyncDB write fGenehmigungSyncDB;
    property ProbenAnalysenListe: TProbenAnalysenListe read fProbenAnalysenListe write fProbenAnalysenListe;
    property PruefEinzelModus: TPruefEinzelModus read fPruefEinzelModus write fPruefEinzelModus;
    property ProbeManager: TProbeManager read fProbeManager;
    property onPollenanalysePruefen: TPollenanalysePruefen read fonPollenanalysePruefen write fonPollenanalysePruefen;
  end;

implementation

uses Druck1, Funktion, Kunden2, Auswert, Combo, InFeld, MemoText, Match,
  GridEin, variants, System.TypInfo, DB,
  uStapelVerarbeitung, uExportToSqlDB, probe2, uEvalDB, uKunde, Math,
  uNummernliste, uWirkstoffForm, uWirkstoffDocManager,
  uWirkstoffProbenAnalyse, uWirkstoffAnalyse, uConvertDatum,
  uLaborDatum, uAnalyse, JclStrings, uProtokollSharedTypes,
  uAnalyseDB, dDB, uProbe, uException, uProtokoll, uDatei, uEMail;

{$R *.DFM}

{
  *************************************************************************************************************************************************************************************************************************************************** TPruefEinzel ***************************************************************************************************************************************************************************************************************************************************
}
{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPruefEinzel *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPruefEinzel.Abbruch(Sender: TObject);
var
  Control: integer;
begin
  if (Data.Abgeschlossen > 0) or (ArchivMj > 0) then
  begin
    Close;
    exit;
  end;
  if (StrCmp(PSatz, Merk, Sizeof(Merk)) <> 0) then
  begin
    WinClr(gx('3006:Änderungen verwerfen ?'));
    WinSet(gx('3007:Sie haben Änderungen im Datensatz vorgenommen.'));
    WinSet(gx('3008:Sollen diese verworfen werden ?'));
    WinShowIcon(3, 3, Control);
    if Control <> 0 then
      exit;
  end;
  StatusZeile.Panels.Items[0].Text := '';
  Close;
end;

procedure TPruefEinzel.abschliessen1Click(Sender: TObject);
var
  j, Control: integer;
  b: Boolean;
  PrArr: PruefArraySatznrType;
begin
  Control := 0; // wird nur im Dialog-Zweig gesetzt; im Scanner-Modus sonst undefiniert
  if ArchivMj > 0 then
  begin
    // MS 01.12.2017
    // Laut Frau Küstner sollen beim Abschluss per Scanner nur die Fehlermeldungen erscheinen, die ein LOCK betreffen.
    // if Assigned(prpStapelAbschlussPB) then
    // prpStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- Dieser Prüfbericht ist schon im Archiv.',[prpPI_Nr]),TInfoTyp.Error)
    // else
    if not Assigned(prpStapelAbschlussPB) then
      ZurInfo(gx('3043:Dieser Prüfbericht ist schon im Archiv!'));
    exit;
  end;
  if CheckZugriffT(72) = false then
    exit;

  // Laut Frau Küstner am 16.11.2017: Bei Abschluss per Scanner ohne Bestätigung abstellen.
  if not Assigned(prpStapelAbschlussPB) then
  begin
    WinClr(gx('3045:Prüfbericht abschließen'));
    WinSet(gx('3046:Soll dieser Prüfbericht wirklich abgeschlossen werden ?'));
    WinShowIcon(3, 3, Control);
  end;
  if Control <> 0 then
    exit;
  if fPruefSatzNr > 0 then
  begin
    fSeek(fPruef, fPruefSatzNr);
    fRead(fPruef, PSatz);
    if (PSatz.PbDat = 0) or (PSatz.PbLfd = 0) then
    begin
      // MS 01.12.2017
      // Laut Frau Küstner sollen beim Abschluss per Scanner nur die Fehlermeldungen erscheinen, die ein LOCK betreffen.
      // if Assigned(prpStapelAbschlussPB)then
      // begin
      // prpStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- Zunächst muss der Prüfbericht gedruckt werden!',[prpPI_Nr]),TInfoTyp.Error);
      // end
      // else
      { TODO :
        23.06.2020
        PB-Abschluss ohne Liste }
      if not Assigned(prpStapelAbschlussPB) then
      begin
        WinClr(gx('3045:Prüfbericht abschließen')); // doppelt belegt, s.o.
        WinSet(gx('3047:Zunächst muss der Prüfbericht gedruckt werden!'));
        WinShowIcon(0, 2, Control);
      end;
      exit;
    end;
    Clear(PrArr, Sizeof(PrArr));
    PrArr[Ulfd] := fPruefSatzNr; // merken für spätere Zugriffe
    b := PbAbschlussSub(fProbeSatzNr, fPruefSatzNr, Ulfd, Data);
    fSeek(fPruef, fPruefSatzNr);
    fRead(fPruef, PSatz);
    // MD 23.02.2012 Beginn
    Calls.PbWDMeldung(fProbeSatzNr, fPruefSatzNr, Ulfd);
    // MD 23.02.2012 Ende
    if b then // der endgültige Abschluss führt zum Verschieben ins Archiv
    begin
      for j := 1 to MaxPruefAuftrag do
        if (j <> Ulfd) and (Data.PruefAuftrag[j].Art > 0) then
          PrArr[j] := PruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, j));
      OpenArchiv(GetMjAusDat(Data.PiDat));
      AddArchiv(Data, PrArr);
      DelOffen(fProbeSatzNr, Data, PrArr);
      // MS 14.11.2017 Beginn
      if Assigned(prpStapelAbschlussPB) then
        prpStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- PB abgeschlossen!', [prpPI_Nr]), TInfoTyp.Ok);
      // MS 14.11.2017 Ende

      PostMessage(ParentHandle, WM_USER + 1, 13, 0);
      // 13=schliessen, wurde ins Archiv verschoben
      Application.ProcessMessages;
      // und ausführen, Datei freigeben per netunlock
      Visible := false;
      // NetUnlock(fProben,snr,0);  // wurde hier nicht gesperrt
      NetUnlock(fPruef, fPruefSatzNr, NetJobNr);
      fProbeSatzNr := 0; // hier nicht mehr speichern
      fPruefSatzNr := 0; // beim Schließen nicht speichern
      Close;
    end
    // MS 01.12.2017
    // Laut Frau Küstner soll beim Abschluss per Scanner nur die Fehlermeldungen erscheinen, die ein LOCK betreffen.
    else if not Assigned(prpStapelAbschlussPB) then
      ZurInfo('Es sind noch weitere Prüfaufträge offen.');
    // mindestens testhalber
  end
  // MS 01.12.2017
  // Laut Frau Küstner soll beim Abschluss per Scanner nur die Fehlermeldungen erscheinen, die ein LOCK betreffen.
  // else if Assigned(prpStapelAbschlussPB) then
  // prpStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- Diese Probe steht nicht im Speicher, psnr=0',[prpPI_Nr]),TInfoTyp.Error)
  else if not Assigned(prpStapelAbschlussPB) then
    ZurInfo('Diese Probe steht nicht im Speicher, psnr=0');
end;

procedure TPruefEinzel.BeginnEndeButtonClick(Sender: TObject);
var
  tag, mon, jahr: Word;
  hour, minute, sec, msec: Word;
  st, ti: string;
begin
  DecodeDate(Date, jahr, mon, tag);
  st := Rights('0' + stri(tag), 2) + '.' + Rights('0' + stri(mon), 2) + '.' +
    Rights('0000' + stri(jahr), 4);
  DecodeTime(Time, hour, minute, sec, msec);
  ti := Rights(' ' + stri(hour), 2) + ':' + Rights('0' + stri(minute), 2);
  if Sender = BeginnButton then
  begin
    BeginnDatum.Text := st;
    BeginnZeit.Text := ti;
    ActiveControl := BeginnPersonKuerzelBox;
  end;
  if Sender = EndeButton then
  begin
    EndeDatum.Text := st;
    EndeZeit.Text := ti;
    ActiveControl := EndePersonKuerzelBox;
  end;
  // XF 16.06.2014 Beginn
  if Sender = BeginnButtonImLabor then
  begin
    BeginnDatumImLabor.Text := st;
    BeginnZeitImLabor.Text := ti;
    ActiveControl := BeginnPersonImLaborKuerzelBox;
  end;
  if Sender = EndeButtonImLabor then
  begin
    EndeDatumImLabor.Text := st;
    EndeZeitImLabor.Text := ti;
    ActiveControl := EndePersonImLaborKuerzelBox;
  end;
  // XF 16.06.2014 Ende
end;

procedure TPruefEinzel.BemerkungClick(Sender: TObject; create: Boolean);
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

procedure TPruefEinzel.Beurteilung1Click(Sender: TObject);
var
  InFeld: TInfoFeld;
  Stl: TStringlist;
begin
  SaveButton.Click;
  Stl := TStringlist.create;
  try
    Application.CreateForm(TInfoFeld, InFeld);
    try
      InFeld.InfoLabel.Caption := gx('3040:Tragen Sie hier eine Beurteilung ein :');
      GetStlFromBuffer(PSatz.Beurteilung, Sizeof(PSatz.Beurteilung), Stl);
      InFeld.Memo1.Lines.Clear;
      InFeld.Memo1.Lines.AddStrings(Stl);
      InFeld.Memo1.MaxLength := Sizeof(PSatz.Beurteilung);
      InFeld.ActiveControl := InFeld.Memo1;
      InFeld.ShowModal;
      if InFeld.EndeCode = 0 then
      begin
        LoadAll;
        Stl.AddStrings(InFeld.Memo1.Lines);
        SetStlToBuffer(PSatz.Beurteilung, Sizeof(PSatz.Beurteilung), Stl);
        SaveAll();
      end;
    finally
      InFeld.Free;
    end;
  finally
    Stl.Free;
  end;
end;

procedure TPruefEinzel.BlockierenImLaborFelder;
begin
  BeginnDatumImLabor.Enabled := false;
  BeginnZeitImLabor.Enabled := false;
  EndeDatumImLabor.Enabled := false;
  EndeZeitImLabor.Enabled := false;
  BeginnButtonImLabor.Enabled := false;
  EndeButtonImLabor.Enabled := false;
  BeginnPersonImLaborKuerzelBox.Enabled := false;
  EndePersonImLaborKuerzelBox.Enabled := false;
end;

procedure TPruefEinzel.btnA_VersionClick(Sender: TObject);
var
  I: Integer;
begin
  if CheckZugriffT(288)=false
  then exit;

  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TA_VersionProbenAnalyseForm)
    and(TA_VersionProbenAnalyseForm(Screen.Forms[i]).PI = TProbe.Static_GetPI(Data))
    and(TA_VersionProbenAnalyseForm(Screen.Forms[i]).Ulfd = Ulfd)
    then begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := wsNormal;
      exit;
    end;
  end;

  ProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(TProbe.Static_GetPI(Data),
                                                           Ulfd,
                                                           PSatz.PbKorrNr);
  fA_VersionProbenAnalyseForm := TA_VersionProbenAnalyseForm.Create(self);
  fA_VersionProbenAnalyseForm.PI := TProbe.Static_GetPI(Data);
  fA_VersionProbenAnalyseForm.Ulfd := Ulfd;
  fA_VersionProbenAnalyseForm.KorrekturNr := PSatz.PbKorrNr;
  fA_VersionProbenAnalyseForm.Probe4Handle := Handle;
  fA_VersionProbenAnalyseForm.Caption := Format('A-Version-Text für PI%s --- Lfd-Nr: %d --- Analyse: %s',[TProbe.Static_GetPI(Data),Ulfd,Strip(Ansatz.Oberbegriff)]);
  fA_VersionProbenAnalyseForm.Show;
end;

procedure TPruefEinzel.btnBemerkungClick(Sender: TObject);
begin
  BemerkungClick(nil, true); // KAF 08.07.2015
end;

procedure TPruefEinzel.btnGenehmigenClick(Sender: TObject);
begin
  if (Data.PruefAuftrag[Ulfd].Genehmigt = 1) then
    Data.PruefAuftrag[Ulfd].Genehmigt := 0
  else
    Data.PruefAuftrag[Ulfd].Genehmigt := 1
end;

procedure TPruefEinzel.ButtonBestGrenzenClick(Sender: TObject);
begin
  // Limits werden aus den Importdaten von CSM genommen.
  // MS 13.02.2018 >>>
  // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
  //
  // if Assigned(FdUniLabSql) then
  // FdUniLabSql.BestimmeGrenzen(FAuftragSqlID,14,PSatz.Analyseart,PSatz,True)
  // else
  // <<< MS 13.02.2018
  GetBestGrenzen(PSatz.Analyseart, PSatz, true);
  // SeiteEinpacken;
  // SaveAll;
  PruefdatenAktualisieren(Sender);
end;

procedure TPruefEinzel.ButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
begin
  case Button of
    mbRight:
      begin
        if Sender = DrButton then
        begin
          StatusZeile.Panels.Items[1].Text := '';
          Delay(0);
          Print;
        end;
      end;
  end;
end;

procedure TPruefEinzel.C13_AendereStatus(aMail: TStrings);
var
  i : integer;
begin
  i := fC13data.FindAnalyseInPI(getPI_Nr(), PSatz.Analyseart);
  if(i > 0)
  then fC13data.SetzeStatus(i,TC13data.TStatus.In_Ladis_Geaendert);

  TC13data.SendMailEx(aMail);
end;

procedure TPruefEinzel.CheckGenehmigt;
var
  mDatum: TDatetime;
  mPbNr64: int64;
  mAutoZurueck: Boolean;
begin
  // Die Ausnahme fuer das automatische Zuruecknehmen der Genehmigung (ErfassBoxClick)
  // gilt nur fuer diesen einen Aufruf, sonst bleibt die Rechtepruefung dauerhaft aus.
  mAutoZurueck := fGenemigungAutoZurueck;
  fGenemigungAutoZurueck := false;
  if (CheckZugriff(78) = false)
  and(not mAutoZurueck)
  // Wenn der Anwender nicht genehmigen darf, wird hier abgebrochen.
  then exit;

  if (PSatz.PBGenehmigung.Genehmigt = 0)
  then begin
    PSatz.PBGenehmigung.Wer := 0;
    PSatz.PBGenehmigung.Dat := 0;
    PSatz.PBGenehmigung.Zeit := 0;
    mDatum := 0;
  end
  else begin
    TryStrToDateTime(DatumStri(PSatz.PBGenehmigung.Dat)+' '+ZeitStri(PSatz.PBGenehmigung.Zeit),mDatum);
  end; // if

  if(fOrgGenehmigungsDat = mDatum)
  and(fOrgGenehmigungWer = PSatz.PBGenehmigung.Wer)
  // Wenn sich der Genehmigungszeitpunkt und die genehmigende Person nicht geändert haben, wird hier abgebrochen.
  then exit;

  TryStrToInt64(TPruefSatz.StaticGetPB(PSatz.PbDat,PSatz.PbLfd,PSatz.PbKorrNr),mPbNr64);
  fGenehmigungSyncDB.SetGenehmigt(prpPI_Nr,
                                  Ulfd,
                                  mPbNr64,
                                  PSatz.PbKorrNr,
                                  PSatz.PBGenehmigung.Genehmigt,
                                  PSatz.PBGenehmigung.Wer,
                                  mDatum);
end;

procedure TPruefEinzel.CheckGridItemsSumVrhlt(pFunktion, pRow: integer);
var
  numOccurs, j: integer;
  newVal, actVal, frucVal, glucVal: real;
  iCode: integer;
  paramName: string;
  paramEinheit: string;
  tmpStr: string;
  jj: integer;
begin
  newVal := 0;
  paramName := PruefGrid.Cells[cPruefGrid_PruefungAuf, pRow];
  // Check SUMME ( X + Y + Z + K)...
  if (pFunktion = 1) and (Pos('+', paramName) > 0) then
  begin
    tmpStr := StringReplace(Strip(PruefGrid.Cells[cPruefGrid_PruefungAuf, pRow]), '+', '', [rfReplaceAll, rfIgnoreCase]);
    numOccurs := Length(Strip(PruefGrid.Cells[cPruefGrid_PruefungAuf, pRow])) - Length(Strip(tmpStr));
    if numOccurs = (pRow - 2) then
    begin
      for jj := 1 to (pRow - 1) do
      begin
        tmpStr := StringReplace(Strip(PruefGrid.Cells[cPruefGrid_Istwert, jj]),
          '.', ',', [rfReplaceAll, rfIgnoreCase]);
        try
          actVal := strtofloat(tmpStr);
          if actVal < 0 then
            actVal := 0;
        except
          actVal := 0;
        end;
        iCode := 0;
        // val(tmpStr, actVal, iCode);
        if iCode <> 0 then
          actVal := 0; // ShowMessage('tmpStr has NOT a number')
        newVal := newVal + actVal;
      end;
      //
      PruefGrid.Cells[cPruefGrid_Istwert, pRow] := Strr(newVal);
      //
    end;
    exit;
  end;
  //
  // Check SUMME («*Summe...» ==> Parameter mit *)...
  if (pFunktion = 1) and (Pos('*Summe ', paramName) > 0) then
  begin
    for jj := 1 to (pRow - 1) do
    begin
      if Pos('*', Strip(PruefGrid.Cells[cPruefGrid_PruefungAuf, jj])) > 0 then
      begin
        tmpStr := StringReplace(Strip(PruefGrid.Cells[cPruefGrid_Istwert, jj]),
          '.', ',', [rfReplaceAll, rfIgnoreCase]);
        try
          actVal := strtofloat(tmpStr);
          if actVal < 0 then
            actVal := 0;
        except
          actVal := 0;
        end;
        iCode := 0;
        // val(tmpStr, actVal, iCode);
        if iCode <> 0 then
          actVal := 0; // ShowMessage('tmpStr has NOT a number')
        newVal := newVal + actVal;
      end;
    end;
    PruefGrid.Cells[cPruefGrid_Istwert, pRow] := Strr(Round(newVal));
    exit;
  end;
  //
  // Check SUMME («Summe der Pyrrol...» ==> Parameter mit *)...
  if (pFunktion = 1) and (Pos('Summe der Pyrrol', paramName) > 0) then
  begin
    for jj := 1 to (pRow - 1) do
    begin
      tmpStr := StringReplace(Strip(PruefGrid.Cells[cPruefGrid_Istwert, jj]),
        '.', ',', [rfReplaceAll, rfIgnoreCase]);
      try
        actVal := strtofloat(tmpStr);
      except
        actVal := 0;
      end;
      iCode := 0;
      // val(tmpStr, actVal, iCode);
      if iCode <> 0 then
        actVal := 0; // ShowMessage('tmpStr has NOT a number')
      newVal := newVal + actVal;
    end;
    PruefGrid.Cells[cPruefGrid_Istwert, pRow] := Strr(Round(newVal));
    exit;
  end;
  //
  // Check Verhältnis
  if (pFunktion = 2) and (Pos('F/G', paramName) > 0) then
  begin
    frucVal := 0;
    glucVal := 0;
    for jj := 1 to (pRow - 1) do
    begin
      tmpStr := StringReplace(Strip(PruefGrid.Cells[cPruefGrid_Istwert, jj]), '.', ',', [rfReplaceAll, rfIgnoreCase]);
      try
        actVal := strtofloat(tmpStr);
      except
        actVal := 0;
      end;
      iCode := 0;
      // val(tmpStr, actVal, iCode);
      if iCode <> 0 then
        actVal := 0 // ShowMessage('tmpStr has NOT a number')
      else
      begin
        paramEinheit := Strip(PruefGrid.Cells[cPruefGrid_Einheit, jj]);
        // Nich berechnen beim % oder °/oo
        if (frucVal = 0) and
          (Pos('Fructose', Strip(PruefGrid.Cells[cPruefGrid_PruefungAuf, jj])) >
          0) and (Pos('g/', paramEinheit) > 0) then
        begin
          frucVal := Round(actVal);
        end;
        if (glucVal = 0) and
          (Pos('Glucose', Strip(PruefGrid.Cells[cPruefGrid_PruefungAuf, jj])) >
          0) and (Pos('g/', paramEinheit) > 0) then
        begin
          glucVal := Round(actVal);
        end;
        // Exit loop
        if (frucVal <> 0) and (glucVal <> 0) then
          break;
      end;
    end;
    //
    // XF 27.08.2014 -->
    if glucVal <> 0 then
    begin
      newVal := frucVal / glucVal;
      PruefGrid.Cells[cPruefGrid_Istwert, pRow] := Strr(Round(newVal));
    end;
    //
    // Check «Invertzucker (F+G)»
    while (pRow <= maxRowsOnGrid) do
    begin
      paramName := PruefGrid.Cells[cPruefGrid_PruefungAuf, pRow];
      if (Pos('Invertzucker (F+G)', paramName) > 0) then
      begin
        newVal := frucVal + glucVal;
        PruefGrid.Cells[cPruefGrid_Istwert, pRow] := Strr(Round(newVal));
      end;
      pRow := pRow + 1;
    end;
    //
    exit;
  end;
end;

function TPruefEinzel.CheckImport: Boolean;
begin
  result := true;
  // MS 12.02.2021
  // Auf Wunsch von Frau Blankenship und anderen Kollegen ausgebaut.
  exit;

  result :=     CheckImportPrim(fNMR_Data.PruefeAenderungen,self.NMR_AendereStatus)
            and CheckImportPrim(fC13data.C13PruefeAenderungen,self.C13_AendereStatus);
end;

function TPruefEinzel.CheckImportPrim(aCheckFn: TImportCheckFn; aAfterImport: TAendereStatus): Boolean;
var
  mMail, mAenderungen: TStringlist;
  mPI: longint;
  I: integer;
  mBody: string;
begin
  result := true;
  // MS 12.02.2021
  // Auf Wunsch von Frau Blankenship und anderen Kollegen ausgebaut.
  exit;

  mAenderungen := TStringlist.create;
  mMail := TStringlist.create;
  try
    mPI := ValI(prpPI_Nr);
    if aCheckFn(prpPI_Nr, PSatz, mAenderungen) then
    begin
      mMail.Values['From'] := Zugriff.Email;
      mMail.Values['subject'] :=
        Format('%s %s hat PI: %s Analyse: %d geändert!',
        [Strip(Zugriff.Vorname), Strip(Zugriff.Nachname), prpPI_Nr,
        PSatz.Analyseart]);
      mAenderungen.Add('');
      for I := 0 to mAenderungen.Count - 1
      do mBody := mBody + Format('<div> %s </div>', [mAenderungen[I]]);

      mMail.Values['body'] := mBody;
      aAfterImport(mMail);
      mAenderungen.Insert(0, 'Sie haben Werte der Analyse geändert!');
      mAenderungen.Insert(1, '');
      mAenderungen.Add('');
      mAenderungen.Add('Sind Sie sicher, dass Sie speichern wollen?');
      if (MessageDlg(mAenderungen.Text, mtWarning, [mbNo, mbYes], 0) = mrYes)
      then
      begin
        aAfterImport(mMail);
      end
      else
        result := false;
    end;
  finally
    mMail.Free;
    mAenderungen.Free;
  end;
end;

procedure TPruefEinzel.Checkinput(Sender: TObject; Control: integer);
var
  I, AktIn: integer;
  procedure SuchSensorikVar(nr: integer);
  var
    I: integer;
    st: string;
    Match: TMatchAuswahl;
  begin
    Application.CreateForm(TMatchAuswahl, Match);
    try
      Match.SuchStr := PruefGrid.Cells[PruefGrid.Col, PruefGrid.Row];
      Match.Init(11, AnSatz.Teil[nr].VarListeNr); // variablen Teil Pestizide
      Match.ShowModal;
      I := Match.SuchNummer;
      st := Match.SuchStr;
    finally
      Match.Free;
    end;
    if I > 0 then
      PruefGrid.Cells[PruefGrid.Col, PruefGrid.Row] := st; // Stri(i);
  end;
  procedure SuchSensorikWer(nr: integer);
  var
    I: integer;
    st: string;
    Match: TMatchAuswahl;
  begin
    Application.CreateForm(TMatchAuswahl, Match);
    try
      Match.SuchStr := PruefGrid.Cells[PruefGrid.Col, PruefGrid.Row];
      Match.Init(12, AnSatz.Teil[nr].WerListeNr); // Werte Teil Geschmack
      Match.ShowModal;
      I := Match.SuchNummer;
      st := Match.SuchStr;
    finally
      Match.Free;
    end;
    if I > 0 then
      PruefGrid.Cells[PruefGrid.Col, PruefGrid.Row] := st; // Stri(i);
  end;
  procedure SuchPolleGrid(nr: integer);
  var
    I, j, k, l, pnr, hnr, vonx: integer;
    st: string;
    Grid: TGridEingabe;
    Stl: TStringlist;
  begin
    vonx := 20;
    if nr = 20 then
      vonx := 1;
    if nr = 21 then
      vonx := 28;
    Stl := TStringlist.create;
    try
      Stl.LoadFromFile(NormDirvz + 'POLLEN.TXT');
      Application.CreateForm(TGridEingabe, Grid);
      try
        Grid.Caption := gx('3025:Pollen auswählen');
        Grid.InfoLabel.Caption :=
          gx('3026:Tragen Sie den Prozentanteil je Pollenart ein. Einzelpollen mit 1 angeben.');
        Grid.Width := 450;
        Grid.Height := 550;
        Grid.Grid.ColCount := 3;
        Grid.SetAnzahl(Stl.Count);
        Grid.Grid.ColWidths[0] := 30;
        Grid.Grid.ColWidths[1] := 290;
        Grid.Grid.ColWidths[2] := 80;

        Grid.Grid.Cells[0, 0] := gx('3027:Nr.');
        Grid.Grid.Cells[1, 0] := gx('3028:Pollenart');
        Grid.Grid.Cells[2, 0] := gx('3029:Prozentanteil');
        for k := 1 to Stl.Count do
        begin
          st := Stl[k - 1]; // Index geändert 06.09.06
          pnr := ValNr(st);
          Grid.Grid.Cells[0, k] := stri(k) + '.';

          l := Pos('=', st);
          j := Pos('|', st);
          if j > 0 then
            Delete(st, l + 1, j - l); // deutsch weg
          j := Pos('|', st);
          if j > 0 then
            Delete(st, l + 1, j - l); // engl. weg
          j := Pos('|', st);
          if j > 0 then
            st := Copy(st, 1, l) + Copy(st, j + 1, 255) + ',' +
              Copy(st, l + 1, j - l - 1);
          Grid.Grid.Cells[1, k] := st;
          Grid.Grid.Cells[2, k] := '';
          for j := vonx to 100 do
          begin
            hnr := ValNr(PruefGrid.Cells[cPruefGrid_PruefungAuf, j]);
            if (hnr > 0) and (hnr = pnr) then
              if j > 50 then
                Grid.Grid.Cells[2, k] := '1'
              else
                Grid.Grid.Cells[2, k] := PruefGrid.Cells[cPruefGrid_Istwert, j];
          end;
        end;
        Grid.ShowModal;
        if Grid.Ergebnis = 1 then
        begin
          for I := vonx to 100 do
          begin
            PruefGrid.Cells[cPruefGrid_PruefungAuf, I] := '';
            PruefGrid.Cells[cPruefGrid_Istwert, I] := '';
          end;
          j := vonx;
          for I := 1 to Grid.Grid.RowCount - 1 do
            if (ValNr(Grid.Grid.Cells[2, I]) > 1) and
              (ValNr(Grid.Grid.Cells[0, I]) > 0) then
            begin
              PruefGrid.Cells[cPruefGrid_PruefungAuf, j] :=
                Grid.Grid.Cells[1, I];
              PruefGrid.Cells[cPruefGrid_Istwert, j] := Grid.Grid.Cells[2, I];
              j := j + 1;
              if j > 50 then
              begin
                ZurInfo(gx('3030:Zuviele Einträge mit Prozentsatz >1 !'));
                break;
              end;
            end;
          for I := 1 to Grid.Grid.RowCount - 1 do
            if (ValNr(Grid.Grid.Cells[2, I]) = 1) and
              (ValNr(Grid.Grid.Cells[0, I]) > 0) then
            begin
              PruefGrid.Cells[cPruefGrid_PruefungAuf, j] := Grid.Grid.Cells[1, I];
              PruefGrid.Cells[cPruefGrid_Istwert, j] := '1';
              j := j + 1;
              if j > 100 then
              begin
                ZurInfo(gx('3031:Zuviele Einträge!'));
                break;
              end;
            end;
        end;
      finally
        Grid.Free;
      end;
    finally
      Stl.Free;
    end;
  end;

  procedure ErgebnistextSuche;
  var
    Match: TMatchAuswahl;
    Satz: ErgTextType;
  begin
    Application.CreateForm(TMatchAuswahl, Match);
    try
      If Sender = ErgebnistextNr then
        Match.SuchStr := ErgebnistextNr.Text;
      If Sender = ErgebnisTextNr2 then
        Match.SuchStr := ErgebnisTextNr2.Text;
      If Sender = ErgebnisTextNr3 then
        Match.SuchStr := ErgebnisTextNr3.Text;
      If Sender = ErgebnisTextNr4 then
        Match.SuchStr := ErgebnisTextNr4.Text;
      If Sender = ErgebnisTextNr5 then
        Match.SuchStr := ErgebnisTextNr5.Text;
      Match.Init(22, 0);
      Match.ShowModal;
      I := Match.SuchNummer;
    finally
      Match.Free;
    end;
    if I > 0 then
    begin
      LoadErgText(I, Satz);
      If Sender = ErgebnistextNr then
        ErgebnistextNr.Text := stri(I); // +' '+Strip(Satz.Kuerzel);
      If Sender = ErgebnisTextNr2 then
        ErgebnisTextNr2.Text := stri(I);
      If Sender = ErgebnisTextNr3 then
        ErgebnisTextNr3.Text := stri(I);
      If Sender = ErgebnisTextNr4 then
        ErgebnisTextNr4.Text := stri(I);
      If Sender = ErgebnisTextNr5 then
        ErgebnisTextNr5.Text := stri(I);
    end;
  end;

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
        if AktIn < MaxIn then
          AktIn := AktIn + 1
        else
          AktIn := 1;
        if Sender = PruefGrid then
        begin
          if EndeButton.Enabled then
            ActiveControl := EndeButton;
          exit;
        end;
        if Sender = BeginnButton then
        begin
          ActiveControl := BeginnPersonKuerzelBox;
          exit;
        end;
        if Sender = EndeButton then
        begin
          ActiveControl := EndePersonKuerzelBox;
          exit;
        end;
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
        I := InArr[AktIn].PageIndex;
        repeat
          AktIn := AktIn + 1;
        until (I <> InArr[AktIn].PageIndex) or (AktIn > MaxIn);
        if AktIn > MaxIn then
          AktIn := 1;
      end;
    9:
      begin
        I := InArr[AktIn].PageIndex;
        repeat
          AktIn := AktIn - 1;
        until (I <> InArr[AktIn].PageIndex) or (AktIn <= 1);
        if AktIn = 1 then
          AktIn := MaxIn - 1;
      end;
    1:
      AktIn := MaxIn - 2;
    7:
      AktIn := 1;
    208:
      if Sender = PruefGrid then
      begin
        case PruefGrid.Col of
          6:
            if (PruefGrid.Row > 0) and (PruefGrid.Row <= AnSatz.AnzahlWerte) and
              (AnSatz.Teil[PruefGrid.Row].WerListeNr > 0) then
            begin
              SuchSensorikWer(PruefGrid.Row);
              exit;
            end;
          2:
            if (PruefGrid.Row > 0) and (PruefGrid.Row <= AnSatz.AnzahlWerte) and
              (AnSatz.Teil[PruefGrid.Row].VarListeNr > 0) then
            begin
              SuchSensorikVar(PruefGrid.Row);
              exit;
            end;
        end;
      end
      else if Sender = ErgebnistextNr then
        ErgebnistextSuche
        // MD 08.12.2011 Beginn
      else if Sender = ErgebnisTextNr2 then
        ErgebnistextSuche
      else if Sender = ErgebnisTextNr3 then
        ErgebnistextSuche
      else if Sender = ErgebnisTextNr4 then
        ErgebnistextSuche
      else if Sender = ErgebnisTextNr5 then
        ErgebnistextSuche;
    // MD 08.12.2011 Ende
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
  end;
  if AktIn = 0 then
    exit;
  ActiveControl := InArr[AktIn].Sender;
end;

procedure TPruefEinzel.CheckLetzterPruefbericht;
var
  I: integer;
  mIsLetzter: Boolean;
begin
  mIsLetzter := true;
  for I := 1 to MaxPruefAuftrag do
  begin
    if (Data.PruefAuftrag[I].Art > 0) and
      (Data.PruefAuftrag[I].PruefErgebnis = 0) then // unbewertet
    begin
      mIsLetzter := false;
      break;
    end;
  end;

  if mIsLetzter and (ArchivMj = 0) then
    ZurInfo(gx
      ('3039:Dieses war der letzte Prüfbericht. Die PDF-Dateien können jetzt erstellt werden.')
      );

end;

procedure TPruefEinzel.CheckNegativeVal4C13;
var
  tmpStr: string;
begin
  tmpStr := Strip(PruefGrid.Cells[cPruefGrid_Istwert, PruefGrid.Row]);
  if (Length(tmpStr) > 0) then
  begin
    if ((Pos('-', tmpStr) = 0) or (Pos('-', tmpStr) > 1)) then
    begin
      tmpStr := AnsiLowerCase(tmpStr);
      tmpStr := StringReplace(tmpStr, '.', '', [rfReplaceAll, rfIgnoreCase]);
      tmpStr := StringReplace(tmpStr, ',', '', [rfReplaceAll, rfIgnoreCase]);
      if (Copy(tmpStr, 1, 2) = 'na') then
      begin
        exit;
      end;
      // Check if Numeric figure (1 to 9), cheching the ASCII Codes...
      if ((Copy(tmpStr, 1, 1) >= '1') and (Copy(tmpStr, 1, 1) <= '9')) then
      begin
        ZurInfo('Da sollte ein negativer Wert sein, oder?');
      end;
    end;
  end;
end;

function TPruefEinzel.CheckWirkstoffPflicht: Boolean;
var
  mFehler: TStringlist;
begin
  result := true;
  if ErfassBox.Checked
  and (AnSatz.WS_Pflicht)
  and (Trim(edWirkstoff.Text) = '')
  then begin
    result := false;
    mFehler:= TStringlist.Create;
    try
      mFehler.add(Format('Für Analyse "%s" muss eine Wirkstoff-Liste zugewiesen werden!',[Strip(AnSatz.Oberbegriff)]));
      fWirkstoffFehlerFn(mFehler);
    finally
      mFehler.Free;
    end;
  end;
end;

procedure TPruefEinzel.chkGenehmigtClick(Sender: TObject);
var
  mDatum: TDatetime;
  mErfassBoxClickHandler: TNotifyEvent;
  mGenehmigtBoxClickHandler: TNotifyEvent;
begin
  Enabled := false;
  mErfassBoxClickHandler := ErfassBox.OnClick;
  ErfassBox.OnClick := nil;
  mGenehmigtBoxClickHandler := chkGenehmigtClick;
  chkGenehmigt.OnClick := nil;
  try
    if (chkGenehmigt.Checked = false)
    then begin
//      ErfassBox.Checked := false;
      Data.PruefAuftrag[Ulfd].Genehmigt := 0;
      PSatz.PBGenehmigung.Genehmigt := 0;
      // PSatz.PBGenehmigung.Wer := 0;
      // PSatz.PBGenehmigung.Zeit := 0;
      // PSatz.PBGenehmigung.Dat := 0;
//      ErfassBoxClick(nil);
      PBGenehmDatum.Text := ''; // DatumStri(PSatz.PBGenehmigung.Dat);
      PBGenehmZeit.Text := ''; // ZeitStri(PSatz.PBGenehmigung.Zeit);
      PBGenehmKuerzelBox.ItemIndex := 0;
    end
    else begin
      if not ErfassBox.Checked
      then begin
        DoMessage('Analyse ist noch nicht erfasst!');
        chkGenehmigt.Checked := false;
        exit;
      end;//if

      Data.PruefAuftrag[Ulfd].Genehmigt := 1;
      PSatz.PBGenehmigung.Genehmigt := 1;
      PSatz.PBGenehmigung.Wer := Zugriff.Nummer;
      mDatum := now;
      PSatz.PBGenehmigung.Zeit := Sonstig.ZeitVali(FormatDateTime('hh:nn', mDatum));
      PSatz.PBGenehmigung.Dat := Sonstig.DatumVali(FormatDateTime('dd.mm.yyyy', mDatum));
      PBGenehmDatum.Text := DatumStri(PSatz.PBGenehmigung.Dat);
      PBGenehmZeit.Text := ZeitStri(PSatz.PBGenehmigung.Zeit);
    end; // if
  finally
    chkGenehmigt.OnClick := mGenehmigtBoxClickHandler;
    ErfassBox.OnClick := mErfassBoxClickHandler;
    Enabled := true;
  end;
end;

procedure TPruefEinzel.cmbDigitsCloseUp(Sender: TObject);
var
  I: integer;
  mMaxWert: Extended;
  mDigits: integer;
begin
  // if TryStrToInt(cmbDigits.Text, mDigits)
  // then begin
  // if(TMouseButton(cmbDigits.Tag) = TMouseButton.mbRight)
  // and (PruefGrid.RowCount > 2) // Überschriften-Zeile muss mitgezählt werden
  // and LadisJaNein('In alle Zeilen übernehmen?')
  // then begin
  // for I := 1 to PruefGrid.RowCount-1
  // do begin
  // PruefGrid.Cells[cPruefGrid_Digits,i] := cmbDigits.Text;
  // TryStrToFloatEx(PruefGrid.Cells[cPruefGrid_Digits,i],mMaxWert);
  // fMesswertExListe.AddOrUpdate(fPI64, Ulfd,i, mMaxWert, mDigits);
  // end;
  // end else
  // begin
  // PruefGrid.Cells[cPruefGrid_Digits,fLastActiveRow] := cmbDigits.Text;
  // TryStrToFloatEx(PruefGrid.Cells[cPruefGrid_Digits,fLastActiveRow],mMaxWert);
  // fMesswertExListe.AddOrUpdate(fPI64, Ulfd,fLastActiveRow, mMaxWert, mDigits);
  // end;
  // end; //if

  // cmbDigits.Visible := false;
  fLastActiveRow := -1;
  fActiveCol := -1;
end;

procedure TPruefEinzel.DatumChange(Sender: TObject);
var
  st: string;
  d, t: integer;
begin
  st := Datum;
  if Sender = BeginnDatum then
    st := BeginnDatum.Text;
  if Sender = EndeDatum then
    st := EndeDatum.Text;
  if Sender = BeginnDatumImLabor then
    st := BeginnDatumImLabor.Text; // XF 16.06.2014
  if Sender = EndeDatumImLabor then
    st := EndeDatumImLabor.Text; // XF 16.06.2014
  st := Formdatum(st);
  if DatumVali(st) > DatumVali(Datum) then
  // vom 30.07.03 auf 30.06.03 zurückschalten, falls Eingabe am 1.7.03
  begin
    t := ValNr(st);
    d := DatumVali(st);
    repeat
      d := d - 1;
    until ValNr(DatumStri(d)) = t;
    st := DatumStri(d);
  end;
  if DatumVali(st) > 0 then
    if DatumTest(st) = 0 then
      st := Datum;
  if Sender = EndeDatum then
    EndeDatum.Text := st;
  if Sender = BeginnDatum then
    BeginnDatum.Text := st;
  if Sender = BeginnDatumImLabor then
    BeginnDatumImLabor.Text := st; // XF 16.06.2014
  if Sender = EndeDatumImLabor then
    EndeDatumImLabor.Text := st; // XF 16.06.2014
end;

procedure TPruefEinzel.DoBefundMessageReceiverPrc(var aMsg: TMessage);
begin
  // Nur Dummy - Nichts tun
end;

procedure TPruefEinzel.DoMessage(const aText: string);
var
  mTextList: TStringList;
begin
  mTextList := TStringList.Create();
  try
    mTextList.Text := aText;
    fMeldungFn(mTextList);
  finally
    mTextList.Free;
  end;
end;

procedure TPruefEinzel.DoMessage(const aTexte: array of string);
var
  mTextList: TStringList;
  I: Integer;
begin
  mTextList := TStringList.Create();
  try
    for I := 0 to Length(aTexte) - 1
    do mTextList.Add(aTexte[i]);

    fMeldungFn(mTextList);
  finally
    mTextList.Free;
  end;
end;

{{
Die Routine wird als Reference-Procedure im Labor-Package von TLaborManager verwendet.
}
function TPruefEinzel.DoOhneBefund(aConnection: TAdoConnection; const aPI: string; aULfdNr: integer; aFehlerListe, aOkListe: TStringlist;aUserID: integer; const aUserKz: string): Boolean;
var
  mPruefsatz : TPruefsatz;
  mLadisPruefSatz: PruefType;
  mPiDat: Integer;
  mPiLfdNr: Integer;
  s,mPruefKey: string;
  mPruefsatzLocked: Boolean;
  mProbeLocked: Boolean;
  mMessageReveiver: TMessageReceiver;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
  mErfassBoxClickHandler: TNotifyEvent;
  mEvalDB: TEvalDB;
  I,j: Integer;
  mFilestream: TFilestream;
  mSatzNr: integer;
  mFound: Boolean;
  mStl: TStringList;
begin
  result := false;
  fOhneBefundFehlerListePtr := aFehlerListe;
  // Die Procedure "DoOhneBefund", in der sich das Programm jetzt befindet, ist für einen Server-Task vorgesehen.
  // Hier dürfen keine Bildschirm-Meldungen erscheinen.
  // Um das zu unterdrücken, werden die Procedure-Pointer "fBrukerFehlerFn", "fWirkstoffFehlerFn" und "fMeldungFn" auf eine entsprechende Routine gesetzt.
  fBrukerFehlerFn := MessageBrukerDoOhneBefund;
  fWirkstoffFehlerFn := MessageWirkstoffDoOhneBefund;
  fMeldungFn := MessageDoOhneBefund;
  PruefEinzelModus := TPruefEinzelModus.pemCheckOhneBefund;
  mProbeLocked := false; // wird im finally gelesen, aber erst spaet gesetzt
  mProbe := TProbe.Create;
  mPruefsatz := TPruefsatz.CreateSimple;
  FillChar(mLadisAnalyse,SizeOf(mLadisAnalyse),0);
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  mMessageReveiver := TMessageReceiver.CreateMessageReceiver(DoBefundMessageReceiverPrc);
  try
    mPiDat := TProbe.StaticExtractPiDat(aPI);
    mPiLfdNr := TProbe.StaticExtractPiLfd(aPI);

    FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
    mLadisPruefsatz.PIDat := mPiDat;
    mLadisPruefsatz.PILfd := mPiLfdNr;
    mLadisPruefsatz.Ulfd := aULfdNr;
    mPruefsatz.LadisPruefsatz := mLadisPruefSatz;

    mPruefsatzLocked := mPruefsatz.LockRecord(mMessageReveiver.MsgReceiver);
    if (not mPruefsatzLocked)
    then begin
      TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                             Format('PI: %s ULfd %d -> Prüfsatz konnte nicht gesperrt werden!',[aPI,aUlfdNr]),
                                             TLaborManager.TOhneBefundStatus.Pruef_Konnte_Nicht_Gesperrt_Werden);
      exit;
    end; //if

    try


  //     snr:=ProbenVz.ReadStr(GetProbenKey(AktPnr,AktDat,AktLfd))
      if not mProbe.LoadProbe(aPI)
     // if mProbe.LoadProbePerPIundKunde(aPI,aKundeNr)
      then begin
        //Probe ist nicht in Ladis vorhanden
        TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                               Format('PI: %s -> Probe ist nicht in Ladis vorhanden!',[aPI]),
                                               TLaborManager.TOhneBefundStatus.Probe_Existiert_Nicht);
        exit;
      end;//if

      Data := mProbe.LadisProbe;

      if (Data.Abgeschlossen > 0)
      then begin
        TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                               Format('PI: %s -> Ist schon abgeschlossen!',[aPI,aUlfdNr]),
                                               TLaborManager.TOhneBefundStatus.Probe_Ist_Schon_Abgeschlossen);
        exit;
      end;//if

      mPruefKey := TPruefsatz.StaticGetPruefKey(mPiDat,mPiLfdNr,aUlfdNr);
      if not mPruefsatz.LoadPruefsatz(mPruefKey)
      then begin
        //Prüfsatz ist nicht in Ladis vorhanden
        TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                               Format('PI: %s ULfd %d -> Prüfsatz ist nicht in Ladis vorhanden!',[aPI,aUlfdNr]),
                                               TLaborManager.TOhneBefundStatus.Pruef_Existiert_Nicht);
        exit;
      end;//if
      PSatz := mPruefsatz.LadisPruefsatz;
      fPruefSatzNr := mPruefsatz.SatzNr;

      //Prüfsatz konnte gesperrt werden
      try
        if not mAnalyse.LoadAnalyse(PSatz.Analyseart,
                                    false // Keine partielle Analysen-Nr suchen
                                    )
        then begin
          //Analyse konnte nicht geladen werden
          TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                 Format('PI: %s ULfd %d Analyse-Nr: %d  -> Konnte Analyse nicht finden!',[aPI,aUlfdNr,PSatz.Analyseart]),
                                                 TLaborManager.TOhneBefundStatus.Analyse_Existiert_Nicht);
          exit;
        end; //if

        // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
        if (PSatz.Status <> Integer(TPruefStatus.psOffen))
        then begin
          TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                 Format('PI: %s ULfd %d Analyse: %s -> Ist schon fertig!',[aPI,aUlfdNr,Strip(mAnalyse.LadisAnalyse.Oberbegriff)]),
                                                 TLaborManager.TOhneBefundStatus.PruefAuftrag_Ist_Schon_Fertig);
          exit;
        end;//if

        mFound := false;
        if FileExists(NormDirVz+'PERSON.DES')
        then begin
          mFilestream := TFilestream.Create(NormDirVz+'PERSON.DES',fmOpenRead or fmShareDenyNone);
          try
            for mSatzNr:=1 to (mFilestream.Size div Sizeof(Zugriff))-1
            do begin
              mFilestream.Position := mSatzNr*Sizeof(Zugriff);
              mFilestream.Read(Zugriff,Sizeof(Zugriff));
              EntschluesselnBuf(Zugriff,Sizeof(Zugriff));

              if(Zugriff.Nummer = aUserID)
              then begin
                mFound:= True;
                break;
              end;//if
            end; //
          finally
            mFilestream.Free;
          end;
        end;//if

        if not mFound
        then begin
          TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                 Format('PI: %s ULfd %d Analyse-Nr %d -> Konnte keinen Anwender mit der Nummer %d finden!',[aPI,aUlfdNr,PSatz.Analyseart,aUserID]),
                                                 TLaborManager.TOhneBefundStatus.Benutzer_Nicht_In_Ladis_Gefunden);
          exit;
        end;//if

        mProbeLocked := mProbe.LockRecord(mProbe.LadisProbe, mMessageReveiver.MsgReceiver);
        if (mProbeLocked = false)
        then begin
          //Probe konnte nicht gesperrt werden
          TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                 Format('PI: %s -> Probe konnte nicht gesperrt werden!',[aPI]),
                                                 TLaborManager.TOhneBefundStatus.Probe_Konnte_Nicht_Gesperrt_Werden);
          exit;
        end;

        Ansatz := mAnalyse.LadisAnalyse;
        // Daten laden.
        // Query muss geöffnet sein -> Siehe Procedure "ZusatzTextSetzen"
        fZusatzInfo.LadeZusatzInfoUlfd(ValI(aPI), aULfdNr);
        for I := 1 to Length(PSatz.Messwert)
        do begin
          PSatz.Messwert[i].Wert := 0;
          PSatz.Messwert[i].Eingetragen := 1;
        end;//for

        mStl := TStringlist.Create;
        try
          Calls.GetZugriffKuerzelStl(mStl, true); // MD 18.01.2012
          mStl.Sort;

          for I := 0 to mStl.Count - 1
          do mStl[I] := StrRemoveChars(mStl[I], cZiffern);

          BeginnPersonKuerzelBox.Items.Clear;
          BeginnPersonKuerzelBox.Items.Add('');
          BeginnPersonKuerzelBox.Items.AddStrings(mStl);
          EndePersonKuerzelBox.Items.Clear;
          EndePersonKuerzelBox.Items.Add('');
          EndePersonKuerzelBox.Items.AddStrings(mStl);
          // XF 16.06.2014 Beginn
          BeginnPersonImLaborKuerzelBox.Items.Clear;
          BeginnPersonImLaborKuerzelBox.Items.Add('');
          BeginnPersonImLaborKuerzelBox.Items.AddStrings(mStl);
          EndePersonImLaborKuerzelBox.Items.Clear;
          EndePersonImLaborKuerzelBox.Items.Add('');
          EndePersonImLaborKuerzelBox.Items.AddStrings(mStl);
          //
          mStl.Clear;
          Calls.GetZugriffKuerzelStl(mStl, false);

          for I := 0 to mStl.Count - 1 do
          begin
            s := mStl[I];
            j := Pos(' ', s);
            if j > 0 then
              // Delete(st,j+1,3);
              mStl[I] := Copy(s, j + 1, 4);
          end;

          mStl.Sorted := true;
          PBGenehmKuerzelBox.Items.Clear;
          PBGenehmKuerzelBox.Items.Add('');
          PBGenehmKuerzelBox.Items.AddStrings(mStl);
        finally
          mStl.Free;
        end;

        FuellUnterschriftCombo;
        PruefdatenAktualisieren(nil);
        mErfassBoxClickHandler := ErfassBox.OnClick;
        ErfassBox.OnClick := nil;
        //PSatz.ErfassKz := Zugriff.Nummer;
        //ErfassKuerzel.Text := Zugriff.Kuerzel;
        ErfassBox.Checked := true;
        ErfassBoxClick(nil);
        ErfassBox.OnClick := mErfassBoxClickHandler;
        mEvalDB := TEvalDB.CreateEvalDB( cOnEvalDB_Info,
                                         Application.MainFormHandle,
                                         Main.prpDevMode,
                                         ZugriffKomplettName,
                                         Zugriff.Nummer,
                                         Main.PbVersandManager.OutOrdner
                                         );

        try
          fProbeSatzNr := mProbe.SatzNr;
          Ulfd := aULfdNr;
          // -1 -> Darf alle Aktionen ausführen
          Zugriff.Nummer := -1;
          SaveButton.Click;
          // Gab es bis hier einen Fehlereintrag?
          if(aFehlerListe.Count > 0)
          then exit;
          //Jetzt müssen noch die DB-Daten mit denen aus den Ladis-Strukturen synchronisiert werden.
          //Das erledigt die Klasse TEvalDB, die normalerweise als Thread ausgeführt wird, was aber hier nicht nötig ist,
          //da der Code hier als Task auf dem Server ausgeführt wird.
          //mEvalDB.ArbeitsProbe := Data;
          //mEvalDB.ArbeitPruefSatz := PSatz;
          mEvalDB.PruefeProbe(Data);
          mEvalDB.ExecutePruefsatz(PSatz);
          mEvalDB.DoVersand;
          aOkListe.Add(Format('Prüfsatz auf "%d" gesetzt!',[PSatz.Status]));
        finally
          mEvalDB.Free;
        end;
      except
        on E:EBrukerOhneBefund
        do TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                  Format('PI: %s ULfd %d -> %s',[aPI,aUlfdNr,E.Message]),
                                                  TLaborManager.TOhneBefundStatus.Bruker_Fehler);

        on E:EWirkstoffOhneBefund
        do TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                  Format('PI: %s ULfd %d -> %s',[aPI,aUlfdNr,E.Message]),
                                                  TLaborManager.TOhneBefundStatus.Wirkstoff_Fehler);

        on E:Exception
        do TLaborManager.StaticDoOhneBefundFehler(aFehlerListe,
                                                  Format('PI: %s ULfd %d -> %s',[aPI,aUlfdNr,E.Message]),
                                                  TLaborManager.TOhneBefundStatus.Allgemeiner_Fehler);
      end;
    finally
      if mProbeLocked
      then mProbe.UnLockRecord;

      if mPruefsatzLocked
      then mPruefsatz.UnLockRecord();
    end;
  finally
    mMessageReveiver.Free;
    mPruefsatz.Free;
    mProbe.Free;
    mAnalyse.Free;
  end;
end;

procedure TPruefEinzel.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text := Application.Hint;
end;

procedure TPruefEinzel.edWirkstoffExit(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterExit, 0, 0);
end;

procedure TPruefEinzel.EinfachExportPB2Web;
var
  KuNr, I: integer;
  mCmpDatum: TDatetime;
  mMessageData: TStringlist;
  mPI,mPB: int64;
begin
  if ((ErfassBox.Checked) and (ArchivMj = 0)) then
  begin
    KuNr := Data.KundenNummer0;

    if ((Data.PruefAuftrag[Ulfd].FuerKunde = 1) and (Data.KundenNummer1 <> 0))
    then KuNr := Data.KundenNummer1;

    if ((Data.PruefAuftrag[Ulfd].FuerKunde = 2) and (Data.KundenNummer2 <> 0))
    then KuNr := Data.KundenNummer2;
    //
    I := KundenNrVz.ReadInt(KuNr);
    if I = 0
    then exit;

    CheckPruefNummer(fProbeSatzNr, Ulfd, Data);
    LoadAll;
    ProbeManager.SetzeProbenAnalyse_PbNr(GetPI_Nr,
                                         PSatz.Ulfd,
                                         GetPiKey(PSatz.PbDat,PSatz.PbLfd),
                                         PSatz.PbKorrNr);

//    if (PruefEinzelModus = TPruefEinzelModus.pemNormal)
//    then begin
      // Speicher wird in Message-Ziel freigegeben
      mMessageData:= TStringlist.Create;
      mMessageData.Values['PI'] := GetPI_Nr;
      mMessageData.Values['Ulfd'] := IntToStr(PSatz.Ulfd);
      mMessageData.Values['PB'] := GetPiKey(PSatz.PbDat,PSatz.PbLfd);
      mMessageData.Values['Version'] := IntToStr(PSatz.PbKorrNr);
      PostMessage(ParentHandle,
                  cProbenAnalyseSetPB,
                  Integer(mMessageData),
                  0);
//    end;//if

    TryStrToInt64(getPI_Nr,mPI);
    TryStrToInt64(GetPiKey(PSatz.PbDat,PSatz.PbLfd),mPB);
    ProbenAnalysenListe.SetzePB(mPI,
                                PSatz.ULfd,
                                mPB);
    ProbenAnalysenListe.SetzeVersion(mPI,
                                     PSatz.ULfd,
                                     PSatz.PbKorrNr);
    ProbeManager.SpeicherProbenAnalyse(ProbenAnalysenListe);
    //
    LogExportPB2Web(PSatz, KuNr);
    TExportToSqlDB_Data.StaticDoExport(Data, PSatz, Ulfd, fPruefSatzNr);
    //
    if Data.PruefAuftrag[Ulfd].PbDat > 0
    then PbLabel.Caption := cxPB + GetPiKey(Data.PruefAuftrag[Ulfd].PbDat,Data.PruefAuftrag[Ulfd].PbLfd);
  end;
end;

procedure TPruefEinzel.ErfassBoxClick(Sender: TObject);
var
  mErfassBoxClickHandler: TNotifyEvent;
  mSprachenListePB: TStringlist;
  i: integer;
begin
  Enabled := false;
  mErfassBoxClickHandler := ErfassBox.OnClick;
  ErfassBox.OnClick := nil;
  try
    if not ErfassBox.Checked
    and chkGenehmigt.Checked
    then begin
      fGenemigungAutoZurueck := true;
      chkGenehmigt.Checked := false;
      chkGenehmigtClick(nil);
    end;//if

    if ErfassBox.Checked
    and not CheckWirkstoffPflicht
    and not Abgeschlossen then
    begin
      ErfassBox.Checked := false;
      Application.ProcessMessages;
      exit;
    end;

    if Assigned(sender)
    and ErfassBox.Checked
    and not Abgeschlossen then
    begin
       if not TPbVersandManager.StaticCheckBruker(DataDB.MainCon,
                                                  PSatz,
                                                  AnSatz,
                                                  true, // Mit Info
                                                  fBrukerFehlerFn)
      then begin
        ErfassBox.Checked := false;
        Application.ProcessMessages;
        exit;
      end;

      if (PSatz.PbKorrNr > 0) then
      begin
        mSprachenListePB:= TStringlist.Create;
        try
          TProbeEin.HoleSprachen(mSprachenListePB, Data.PBSpracheEx);
          for I := 0 to mSprachenListePB.Count-1 do
          begin
            if not ProbeManager.CheckA_Version(PSatz,
                                               AnSatz,
                                               mSprachenListePB[i])
            then begin
              ErfassBox.Checked := false;
              Application.ProcessMessages;
              exit;
            end;
          end;//for
        finally
          mSprachenListePB.Free;
        end;
      end;//if
    end;//if

    if Abgeschlossen or (Data.Abgeschlossen > 0)
    then ErfassBox.Checked := true
    else begin
      if ErfassBox.Checked
      then begin
        if Length(ErfassKuerzel.Text) = 0
        then ErfassBox.Checked := false
        else begin
          PSatz.Status := 0; // wird auf 0 gesetzt, zum speichern
          SeiteEinpacken;
          PSatz.Status := 1; // wird auf 1 gesetzt, druckbereit
          SeiteBewerten;
          // trägt das Ergebnis ein, wird hier doppelt ausgeführt!???
        end;//if
      end
      else begin
        // aufgemacht
        if CheckZugriff(71) = false
        then begin
          if Length(ErfassKuerzel.Text) = 0
          then ErfassBox.Checked := false
          else ErfassBox.Checked := true; // darf nicht öffnen
        end
        else begin
          PSatz.Status := 0;
          PSatz.GesamtErgebnis := 0; // alles wieder offen!
          Data.GesamtErgebnis := 0; // Endergebnis auch offen!
          Data.PruefAuftrag[Ulfd].Abgesendet := 0;
        end;//if
      end;//if
    end;//if

    PruefLabelAnzeige;
    StatusAnzeige;
    ActiveControl := OkButton;
    // edWirkstoff.Enabled := not ErfassBox.Checked;
  finally
    ErfassBox.OnClick := mErfassBoxClickHandler;
    Enabled := true;
  end;
end;

procedure TPruefEinzel.ErfassBoxContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  Handled := false;
  PopRuecksetzen.Visible := Abgeschlossen;
  Handled := not(Abgeschlossen);
end;

procedure TPruefEinzel.Fertig(Sender: TObject);
begin
  SaveButtonClick(nil);
  Close;
end;

procedure TPruefEinzel.FormActivate(Sender: TObject);
begin
  Application.OnHint := DoShowHint;
  ShowHint := true;
  Main.AktStat(gx('3033:Erfassen der Prüfergebnisse zu ') + cxPI +  GetPiKey(Data.PiDat, Data.PiLfd));
  LoadLieferantenListe(UAuftragNehmer);
end;

procedure TPruefEinzel.FormDeactivate(Sender: TObject);
begin
  Application.OnHint := Nil;
end;

procedure TPruefEinzel.FormDestroy(Sender: TObject);
begin
  FreeAndNil(fProbeManager);
  FreeAndNil(fParameterData);
  FreeAndNil(fProbenAnalysenListe);
  FreeAndNil(fKundeEx);
  FreeAndNil(fUniLabSql);
  FreeAndNil(fZusatzInfo);;
  FreeAndNil(fMesswertExDB);;
  FreeAndNil(fMesswertExListe);
  FreeAndNil(fGenehmigungSyncDB);
end;

procedure TPruefEinzel.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefEinzel.FuelleExtraMesswert;
var
  I: integer;
  mTmpList: TMesswertExListe;
begin
  mTmpList := TMesswertExListe.create();
  try
    for I := 1 to PruefGrid.RowCount - 1 do
    begin
      mTmpList.Clear;
      if fMesswertExListe.Find(fPI64, Ulfd, I, mTmpList) then
      begin
        if (TMesswertEx(mTmpList.First).MaxWert = TMesswertEx.StaticMaxWertNull)
        then PruefGrid.Cells[cPruefGrid_MaxWert, I] := ''
        else PruefGrid.Cells[cPruefGrid_MaxWert, I] := Strr(mTmpList.First.MaxWert);

        // if(mTmpList.First.Digits = TMesswertEx.StaticDigitNull)
        // then PruefGrid.Cells[cPruefGrid_Digits,i] := IntToStr(Ansatz.Teil[i].dpV)
        // else PruefGrid.Cells[cPruefGrid_Digits,i] := Strr(mTmpList.First.Digits);
      end
      // else PruefGrid.Cells[cPruefGrid_Digits,i] := IntToStr(Ansatz.Teil[i].dpV);
    end; // for
  finally
    mTmpList.Free;
  end;
end;

procedure TPruefEinzel.FuellUnterschriftCombo;
var
  st: string;
  i,k,j:integer;
  Stl: TStringList;
  hZugriff: ZugriffType;
begin
  Stl:= TStringList.Create;
  try
    for I := 1 to fFilesize(fZugriff) - 1
    do begin
      fSeek(fZugriff, I);
      fRead(fZugriff, hZugriff);

      if (hZugriff.Nummer > 0)
      and (hZugriff.Laborleiter = 1)
      then Stl.Add(stri(hZugriff.Nummer) + '=' + Strip(hZugriff.Vorname) + ' ' +  Strip(hZugriff.Nachname) + '|' + Strip(hZugriff.Funktion));
    end;

    if Stl.Count = 0
    then Stl.Add('');

    Unterschrift.Items.Clear;
    st := GetLaborgruppe(AnSatz.Laborgruppe);
    // liefert Laborname|UnterschriftNr,UnterschriftNr,...
    st := GetStringAbschnitt(st, 1);

    if Length(st) > 0
    then begin
      while Length(st) > 0
      do begin
        j := ValNr(st);
        k := -1;

        if j > 0
        then begin
          for I := 1 to 30 do
          begin
            if Fix.FixData.PruefleiterAnwesenheit_[I] = j
            then begin
              k := j;
              break;
            end; // Eintrag gefunden
          end;
        end;

        if k > 0
        then begin
          j := -1;
          for I := 0 to Stl.Count - 1
          do begin
            if ValNr(Stl[I]) = k
            then begin
              j := I;
              break;
            end;//if
          end;//for

          if (j >= 0)
          and (Rights(Stl[j], 1) <> '*')
          // keine ausgeschiedenen, 14.06.2010
          then Unterschrift.Items.Add(GetStringAbschnitt(Stl[j], 0));
        end;

        while (Length(st) > 0) and (Pos(st[1], '0123456789') > 0)
        do Delete(st, 1, 1);

        while (Length(st) > 0) and (Pos(st[1], '0123456789') = 0)
        and (Length(st) > 1)
        do Delete(st, 1, 1);

        if ((Length(st) = 1) and (st = ','))
        then Delete(st, 1, 1);
      end;//while
    end
     // ohne Definition alle zulassen
    else begin
      for I := 0 to Stl.Count - 1
      do Unterschrift.Items.Add(GetStringAbschnitt(Stl[I], 0));
    end;
  finally
    Stl.Free;
  end;
end;

function TPruefEinzel.getPI_Nr: string;
begin
  result := GetPiKey(Data.PiDat, Data.PiLfd);
end;

procedure TPruefEinzel.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text := '';
  Delay(0);
  Print;
end;

procedure TPruefEinzel.HelpButtonClick(Sender: TObject);
begin
  // HelpAnzeige(gx('3032:Zweite Seite vom Hilfesystem'));
end;

procedure TPruefEinzel.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  try
    if fPruefSatzNr > 0 then
      NetUnlock(fPruef, fPruefSatzNr, NetJobNr);
  except
    // Fehler loggen, aber trotzdem fortfahren
    on E: Exception do
      Application.ShowException(E);
  end;

  try
    if MerkVereinbarungHwnd <> 0 then
      PostMessage(MerkVereinbarungHwnd, WM_USER + 1, 11, 0);
  except end;

  try
    MerkScreenPosition(self, WFix.Probe3Koord);
  except end;

  Application.OnHint := nil;
  DelJob(NetJobNr);
  Action := caFree;

  if Assigned(BemerkungTextForm) then
    BemerkungTextForm.Close;

  Application.ProcessMessages;
end;

procedure TPruefEinzel.JobEintragen(Sender: TObject);
var
  I: integer;
begin
{$I *.txt}
  try
    fProbeManager := TProbeManager.Create;
    fParameterData:= TParameterData.Create(nil);
    fProbenAnalysenListe := TProbenAnalysenListe.Create;
    fKundeEx := TKundeEx.Create(Main.CurrentConString);
    fUniLabSql:= TdUniLabSql.Create(Application);
    fMesswertExListe := TMesswertExListe.create;
    fMesswertExDB := TMesswertExDB.create();
    fGenehmigungSyncDB := TSyncData.create(self);
    fZusatzInfo := TZusatzInfo.create(DataDB.MainCon);
    PruefEinzelModus := TPruefEinzelModus.pemNormal;
    // 04.01.2024
    // Procedure-Pointer für Fehler beim Bruker-Check setzen
    // Wird in "DoOhneBefund" geändert
    fBrukerFehlerFn := TPbVersandManager.StaticBrukerFehlerEmail;
    // 05.01.2024
    // Procedure-Pointer für Fehler beim Wirkstoff-Check setzen
    // Wird in "DoOhneBefund" geändert
    fWirkstoffFehlerFn := ScreenMessage;
    // 05.01.2024
    // Procedure-Pointer für verschiedene Meldungen setzen
    // Wird in "DoOhneBefund" geändert
    fMeldungFn := ScreenMessage;
    TPruefsatz.StaticFuelleAkkListe(cmbAkk.Items);
    MerkVereinbarungHwnd := 0;
    ParentHandle := 0;
    fPruefSatzNr := 0;
    fProbeSatzNr := 0;
    ArchivMj := 0; // in offenen Proben
    MerkHint := Application.OnHint;
    NetJobNr := AddJob(self, gx('3004:Erfassung von Prüfergebnissen'), 1);

    if NetJobNr = 0 then
    begin
      Close;
      exit;
    end; // kein weiterer Platz für neue Jobs

    SetScreenPosition(self, WFix.Probe3Koord, NetJobNr);
    if Fix.FixData.Technisch then
      StatusZeile.Panels[2].Text := gx('3005:Job ') + stri(NetJobNr);

    edWirkstoff.Enabled := CheckZugriff(276);
  except
     on E: Exception do
    begin
      // Alle Objekte sind bereits initialisiert oder nil
      // FormDestroy kümmert sich um Cleanup
      raise;
    end;
  end;
end;

procedure TPruefEinzel.KundenEingabe(KuNr: integer);
var
  snr: integer;
  Prg: TKundenStamm;
begin
  if KuNr <= 0 then
    exit;
  snr := KundenNrVz.ReadInt(KuNr);
  if snr <= 0 then
    exit;
  Application.CreateForm(TKundenStamm, Prg);
  Prg.Run(KuNr);
end;

procedure TPruefEinzel.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender, InArr), Key);
end;

procedure TPruefEinzel.Load;
var
  st: string;
  I: integer;
begin
  if ArchivMj = 0 then
    LoadAll;
  // auspacken
  Produkt.Text := Strip(Data.Produkt);
  Produkt.ReadOnly := true;
  st := Strip(Data.Charge1);
  if Length(Strip(Data.Charge2)) > 0 then
    st := st + ' | ' + Strip(Data.Charge2);
  ChargenKennung.Text := st;
  ChargenKennung.ReadOnly := true;
  DatumLabel.Caption := gx('2999:Probeneingang : ') +
    DatumStri(Data.ProbenEingang);
  if (PSatz.ErfassKz = 0) or (PSatz.PbDat = 0)
  // solange Dat=0, neu setzen 03.01.06
  then
  begin
    I := Zugriff.Nummer;
    if I < 0 then
      I := 1; // meine Nr
    PSatz.ErfassKz := I;
    ErfassKuerzel.Text := stri(I) + ' ' + Strip(Zugriff.Kuerzel);
  end;

  TryStrToInt64(prpPI_Nr, fPI64);
  PruefdatenAktualisieren(nil);
  BemerkungClick(nil, false); // KAF 08.07.2015
end;

procedure TPruefEinzel.LoadAll;
var
  mMeldung: TStringlist;
begin
  LoadProbe(fProbeSatzNr, Data);
  fSeek(fPruef, fPruefSatzNr);
  fRead(fPruef, PSatz);
  mMeldung := TStringlist.create;
  try
    try
      PSatz.PbDat := Data.PruefAuftrag[Ulfd].PbDat;
      PSatz.PbLfd := Data.PruefAuftrag[Ulfd].PbLfd;
    except
      on E: Exception do
      begin
        mMeldung.Add(E.Message);
        mMeldung.Add('Ulfd = ' + IntToStr(Ulfd));
        raise Exception.create(mMeldung.Text);
      end;
    end;
  finally
    mMeldung.Free;
  end;
end;

procedure TPruefEinzel.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Control, rw: integer;
  autoCalcNOTFound: Boolean;
begin
  // XF 16.06.2014 Beginn
  if (Key = 40) and (maxRowsOnGrid > 2) then
  begin
    autoCalcNOTFound := true;
    rw := 3;
    while (rw <= maxRowsOnGrid) and (autoCalcNOTFound) do
    begin
      if (Pos('Summe', PruefGrid.Cells[cPruefGrid_PruefungAuf, rw]) > 0) then
      begin
        CheckGridItemsSumVrhlt(1, rw);
      end
      else if (Pos('Verhältnis', PruefGrid.Cells[cPruefGrid_PruefungAuf, rw]) > 0) then
      begin
        CheckGridItemsSumVrhlt(2, rw);
      end;
      //
      rw := rw + 1;
    end;
    rw := PruefGrid.Row + 1;
  end;
  // XF 16.06.2014 Ende

  // XF 20.03.2017 Beginn
  if (Key = 40) and (maxRowsOnGrid > 6) and (PruefGrid.Row < 7) then
  begin
    if ((Data.PruefAuftrag[Ulfd].Art div 10) = 1101158) then
    begin
      CheckNegativeVal4C13;
    end;
  end;
  // XF 20.03.2017 Ende

  IMerkeKeyDown(Sender, Key, Shift);
  KeyinControl(GetInArt(Sender, InArr), Control);
  if Control > 0 then
  begin
    Key := 0;
    Checkinput(Sender, Control);
  end;
end;

{{
Für die Ausgabe von Nachrichten, wenn "DoOhneBefund" aufgerufen wurde.
}
procedure TPruefEinzel.MessageBrukerDoOhneBefund(aFehlerListe: TStringList);
begin
  raise EBrukerOhneBefund.Create(aFehlerListe.Text);
end;

{{
Für die Ausgabe von Nachrichten, wenn "DoOhneBefund" aufgerufen wurde.
}
procedure TPruefEinzel.MessageDoOhneBefund(aFehlerListe: TStringList);
begin
  TLaborManager.StaticDoOhneBefundFehler(fOhneBefundFehlerListePtr,
                                         aFehlerListe.Text,
                                         TLaborManager.TOhneBefundStatus.Allgemeiner_Fehler);
end;

{{
Für die Ausgabe von Nachrichten, wenn "DoOhneBefund" aufgerufen wurde.
}
procedure TPruefEinzel.MessageWirkstoffDoOhneBefund(aFehlerListe: TStringList);
begin
  raise EWirkstoffOhneBefund.Create(aFehlerListe.Text);
end;

procedure TPruefEinzel.NameLabelDblClick(Sender: TObject);
var
  kn: integer;
begin
  kn := Data.KundenNummer0;
  if Data.PruefAuftrag[Ulfd].FuerKunde = 1 then
    kn := Data.KundenNummer1;
  if Data.PruefAuftrag[Ulfd].FuerKunde = 2 then
    kn := Data.KundenNummer2;
  KundenEingabe(kn);
end;

procedure TPruefEinzel.NMR_AendereStatus(aMail: TStrings);
begin
  if(fNMR_Data.qrMessung.FieldByName('ID').AsInteger > 0)
  then begin
    fNMR_Data.SetzeStatus(fNMR_Data.qrMessung.FieldByName('ID').AsInteger,
                          TNMR_Data.TStatus.In_Ladis_Geaendert);
    TNMR_Data.SendMailEx(aMail);
  end;
end;

procedure TPruefEinzel.OnAfterExit(var Msg: TMessage);
var
  mWirkstoffListe: TWirkstoffListe;
begin
  mWirkstoffListe := TWirkstoffListe.create;
  try
    // Ist der Wirkstoffname geaendert und nicht leer?
    if edWirkstoff.Modified and (Trim(edWirkstoff.Text) <> '') then
    begin
      // if edWirkstoff.Modified and (Trim(edWirkStoff.Text) <> '') then begin
      // Der Wirkstoffname ist geaendert und nicht leer.
      // Suche die Wirkstoffe, deren Name mit edWirkstoff.Text beginnt der DB
      if TWirkstoffDocManager.StaticFindDoc(edWirkstoff.Text,
        mWirkstoffListe, TWirkstoffAktivMode.wsaAktiv) then
      begin
        // Es wurden Wirkstoffe in der DB gefunden und in mWirkstoffListe zurueckgegeben.
        // Fall nur ein Wert in der Liste vorhanden ist, wird dieser uebernommen.
        if (mWirkstoffListe.Count = 1) then
        begin
          fFkWirkstoffID := mWirkstoffListe.First.ID;
          edWirkstoff.Text := mWirkstoffListe.First.Name;
        end
        else
        begin
          // Es wurden mehrere Wirkstoffe gefunden, deren Name mit dem Text aus edWirkStoff beginnt.
          // Es ist also noch nicht eindeutig, was verwendet werden soll.
          // Deshalb wird der Focus wieder auf edWirkStoff gesetzt.
          // Dann wird das Formular zur Auswahl eines Wirkstoffes geoeffnet.
          // Die Daten werden beim Aufruf mit dem Text aus edWirkStoff gefiltert.
          edWirkstoff.SetFocus;
          SelectWirkstoff(edWirkstoff.Text);
        end;
      end
      else
      begin
        // edWirkstoff.Text wurde nicht in der DB gefunden.
        DoMessage(Format('Wirkstoff-Liste mit Namen "%s" nicht gefunden!',[edWirkstoff.Text]));
        // Der Anwender wird wieder auf das Edit-Feld edWirkstoff zurueckgefuehrt, bis er einen
        // gueltigen Namen eingegeben hat, oder den Text in edWirkstoff komplett geloescht hat.
        edWirkstoff.SetFocus;
      end;
    end;
  finally
    mWirkstoffListe.Free;
  end;
end;

procedure TPruefEinzel.OnAftershow(var Msg: TMessage);
var
  mPI64: Int64;
begin
  if Assigned(fonPollenanalysePruefen) then
  begin
    TryStrToInt64(GetPiKey(Data.PiDat, Data.PiLfd), mPI64);
    onPollenanalysePruefen(mPI64, Ulfd, Ulfd, false, false);
    onPollenanalysePruefen := nil;
  end;
  BringToFront;
end;

procedure TPruefEinzel.PopRuecksetzenClick(Sender: TObject);
begin
  if (Data.Abgeschlossen = 0)
  and ErfassBox.Checked and (PSatz.Status <> 2)
  and CheckZugriffT(64)
  then ErfassBox.Checked := false;
end;

procedure TPruefEinzel.PruefberichtNotizButtonClick(Sender: TObject);
var
  Stl: TStringlist;
  Memo: TMemotext;
begin
  // Im pemCheckOhneBefund-Modus läuft Ladis als Server-Task. Daher kein Fenster öffnen.
  if (PruefEinzelModus = TPruefEinzelModus.pemCheckOhneBefund)
  then exit;

  Application.CreateForm(TMemotext, Memo);
  Memo.InfoLabel.Caption :=
    gx('3041:Folgende Vereinbarungen bestehen mit diesem Kunden:');
  Memo.Caption := gx('3042:Vereinbarungen');
  Memo.TextFeld.Color := $80FFFF; // clYellow;
  Stl := TStringlist.create;
  try
    GetStlFromBuffer(KuSatz.PruefberichtNotizen,
                     Sizeof(KuSatz.PruefberichtNotizen),
                     Stl);
    Memo.TextFeld.Lines.Clear;
    Memo.TextFeld.Lines.AddStrings(Stl);
  finally
    Stl.Free;
  end;
  Memo.Init; // muss später selbst geschlossen werden
  MerkVereinbarungHwnd := Memo.Handle;
  self.BringToFront; // das aktuelle Fenster bleibt aktiv!
end;

procedure TPruefEinzel.PruefberichtSofortdruckClick(Sender: TObject);
var
  I, kn: integer;
  // control : integer;
  // Aufmachbar : boolean;
  b: Boolean;
  Drucker: TDru;
  Drucker4: TDru;
  KuNr, mSeite: integer;
  mKuSatz: KundenType;
  mSprachenListePB: TStringlist;
  mTmpDatum: TDatetime;
  mPI: Int64;
  mBrukerDateiname: string;
  mOrgCursor: TCursor;
  mErfassBoxClickHandler: TNotifyEvent;
begin
  mOrgCursor := Cursor;
  Cursor := crHourglass;
  Enabled := false;
  try
    Application.ProcessMessages;
    mSeite := 0;
    if ErfassBox.Checked = false then
    begin
      if not CheckWirkstoffPflicht then
      begin
        ErfassBox.Checked := false;
        exit;
      end;

      if not TryStrToDateTime(BeginnDatum.Text, mTmpDatum) then
      begin
        DoMessage('Beginn-Datum der Untersuchung ist nicht gesetzt');
        exit;
      end; // if

      if not TryStrToDateTime(EndeDatum.Text, mTmpDatum) then
      begin
        DoMessage('Ende-Datum der Untersuchung ist nicht gesetzt');
        exit;
      end; // if

      if not TPbVersandManager.StaticCheckBruker(DataDB.MainCon,
                                                 PSatz,
                                                 AnSatz,
                                                 true, // Mit Info
                                                 fBrukerFehlerFn
                                                 )
      then
      begin
        exit;
      end;

      // ErfassBox.Checked := true loest ueber OnClick bereits ErfassBoxClick aus.
      // Danach lief ErfassBoxClick(nil) ein zweites Mal: Einpacken/Bewerten doppelt, und
      // nach einer abgelehnten Pruefung setzte der zweite Aufruf den Status zurueck.
      // Jetzt: Handler abhaengen, Haken setzen, ErfassBoxClick genau einmal mit Sender
      // aufrufen (wie bisher ueber OnClick, inkl. Bruker- und A-Versions-Pruefung).
      mErfassBoxClickHandler := ErfassBox.OnClick;
      ErfassBox.OnClick := nil;
      try
        ErfassBox.Checked := true;
      finally
        ErfassBox.OnClick := mErfassBoxClickHandler;
      end;
      ErfassBoxClick(ErfassBox);
      Enabled := false; // ErfassBoxClick gibt das Formular im finally wieder frei

      // Eine Pruefung in ErfassBoxClick hat die Erfassung abgelehnt
      if not ErfassBox.Checked then
        exit;
    end;

    //
    if ErfassBox.Checked then
    begin
      if Data.PruefAuftrag[Ulfd].Art = 0 then
        exit;

      if ArchivMj = 0 then
      begin
        SaveButton.Click; // komplette Speicherung und Bewertung
        Enabled := false; // SaveButtonClick gibt das Formular im finally wieder frei
      end;

      if PSatz.Status = 0 then
        exit;

      if (Data.PruefAuftrag[Ulfd].Art > 0) and // belegter Auftrag
        (Data.PruefAuftrag[Ulfd].PruefErgebnis in [1 .. 3]) // fertig bewertet
      then
      begin
        if ArchivMj = 0 then
        begin
          CheckPruefNummer(fProbeSatzNr, Ulfd, Data);
          // falls noch keine Nr, dann jetzt zuteilen
          LoadAll;
        end;
        //
        Drucker := TDru.create();
        mSprachenListePB := TStringlist.create;
        try
          Drucker.ProbenAnalysenListePtr := ProbenAnalysenListe;
          PSatz.POA := Data.PruefAuftrag[Ulfd].POA;
          Drucker.Reset(2); // auf Firmenpapier
          Drucker.Titel := gx('3038:Prüfbericht');
          Drucker.Sprachen := mSprachenListePB;
          // MS 24.01.2019
          // Kunde muss hier geladen werden, denn es wird geprüft,
          // ob er einen gedruckten PB bekommt.
          kn := Calls.GetKuNrFuerAuftrag(Ulfd, Data);
          LoadKunde(KundenNrVz.ReadInt(kn), mKuSatz);
          // (mKuSatz.RechZeit_u_koPBn > 4) -> Der Kunde benötigt keinen gedruckten PB
          if (mKuSatz.RechZeit_u_koPBn > 4) then
            Drucker.ZielTyp := TZielTyp.ztPDF
          else
            Drucker.ZielTyp := TZielTyp.ztDrucker;

          TProbeEin.HoleSprachen(mSprachenListePB, Data.PBSpracheEx);
          // MS 28.03.2018
          // Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.
          DruckePruefBericht(false, false, 0, Data, PSatz, AnSatz, Drucker, true, mSprachenListePB, mSeite);

          // XF 30.06.2017 Beginn --> Das war früher im «Auswert.pas»
          if ErfassBox.Checked then
          begin
            KuNr := Data.KundenNummer0;
            if ((Data.PruefAuftrag[Ulfd].FuerKunde = 1) and
              (Data.KundenNummer1 <> 0)) then
            begin
              KuNr := Data.KundenNummer1;
            end;
            if ((Data.PruefAuftrag[Ulfd].FuerKunde = 2) and
              (Data.KundenNummer2 <> 0)) then
            begin
              KuNr := Data.KundenNummer2;
            end;
            //
            LogExportPB2Web(PSatz, KuNr);
          end;
          // XF 30.06.2017 Ende
          //
          Data.PruefAuftrag[Ulfd].Abgesendet := Data.PruefAuftrag[Ulfd].Abgesendet or 1; // 1=gedruckt
          // Abgeschlossen:=true;
          if ArchivMj = 0 then
            SaveProbe(fProbeSatzNr, Data);

          // MS 24.01.2019
          // Kunde wird jetzt weiter oben geladen.
          // kn:=calls.GetKuNrFuerAuftrag(Ulfd,Data);
          // LoadKunde(KundenNrVz.ReadInt(kn),mKuSatz);

          // MS 26.03.2018
          // (mKuSatz.RechZeit_u_koPBn > 4) -> Der Kunde benötigt keinen gedruckten PB
          if (Drucker.PrintPageNr > 0) and (mKuSatz.RechZeit_u_koPBn <= 4) then
          // if (Drucker.PrintPageNr>0)  then
          begin
            Drucker.Print;
          end
          else
            Drucker.NoPrint;
        finally
          if Assigned(mSprachenListePB)
          then mSprachenListePB.Free;

          if Assigned(Drucker)
          then Drucker.Free;
        end;
        CheckLetzterPruefbericht();
      end; // if
      //
//      if(fKundeEx.SofortAuftragInPB(mKuSatz.Nummer))
//      then begin
//        TryStrToInt64(getPI_Nr,mPI);
//        if(mPI > 0)
//        then begin
////          LadisMessage(Format('Kunde "%s" möchte seine PB sofort bekommen.',[Strip(mKusatz.Firma)]), mtInformation);
//          PostMessage(Application.MainFormHandle,
//                      cPBfuerEineAnalyseDrucken,
//                      mPI,
//                      Ulfd);
//        end;
//      end;//if
      { TODO : fKundeEx.SofortAuftragInPB(mKuSatz.Nummer); }

      Delay(0);
    end;
  finally
    Cursor := mOrgCursor;
    Enabled := true;
  end;
  // Fertig(nil);
end;

procedure TPruefEinzel.PruefdatenAktualisieren(Sender: TObject);
var
  j, k, LastFixListNr, LastVarListNr, LastWerListNr: integer;
  st, sth: astring; // MD 12.10.2012
  ErgText: ErgTextType;
  MitSatz: ZugriffType;
  Merk: TNotifyEvent;
  ParaVar: ParaVarType;
  ParaFix: ParaFixType;
  ParaWer: ParaWerType;
  fsv, fsx, fsw: TFilestream;
  LSatz: KundenType;
  I, I1: integer; // MD 12.10.2012
  Stl: TStringlist;
  mMaxWert: Extended; // MD 12.10.2012
  mDigits: integer;
  mPI64: Int64;
begin
  PruefGrid.TopRow := 1;
  PruefGrid.Row := 1;
  // Delphi-Fehler: wird hier einfach ignoriert wg. "in-change-Phase"
  ErfassGroup.Enabled := not(Abgeschlossen); // nicht änderbar, falls fertig
  Unterauftrag.Enabled := not(Abgeschlossen); // nicht änderbar, falls fertig
  cmbAkk.Enabled := not(Abgeschlossen); // nicht änderbar, falls fertig
  PnlPBGenehmigung.Enabled := not(Abgeschlossen);
  AbschlussButton.Enabled := not(Abgeschlossen);

  for I := 0 to PopupOpen.Items.count-1
  do PopupOpen.Items[i].Enabled := not(Abgeschlossen);
  // MS 16.04.2018
  chbStandardtext.Enabled := CheckZugriff(267);

  if(Abgeschlossen)
  then StatusZeile.Panels.Items[1].Text := 'Abgeschlossen';

  // vor dem try vorbelegen, der finally gibt sie frei
  fsv := nil;
  fsw := nil;
  fsx := nil;
  Stl := TStringlist.create;
  try
    // if PSatz.Status=0
    // then PSatz.UnterschriftNr:=WFix.LastUnterschriftNr;  // Standardvorgabe auf diesem PC
    if PSatz.Status = 0 then
    begin
      st := GetLaborgruppe(AnSatz.Laborgruppe);
      st := GetStringAbschnitt(st, 1);
      PSatz.UnterschriftNr := ValNr(st); // 1. Eintrag in Unterschriftenliste
    end;

    try
      SuchIndexOfBoxInt(Unterschrift, PSatz.UnterschriftNr);
      // Unterschrift.ItemIndex:=PSatz.UnterschriftNr;
    except
      Unterschrift.ItemIndex := 0;
    end;
    PbLabel.Caption := '';
    with Data.PruefAuftrag[Ulfd] do
      if PbDat > 0 then
        PbLabel.Caption := cxPB + GetPiKey(PbDat, PbLfd);

    SetzeLadeLaborzeiten();

    GetZugriff(PSatz.Beginn.Wer, MitSatz);
    SuchIndexOfBoxStrEindeutig(BeginnPersonKuerzelBox, Strip(MitSatz.Kuerzel));
    // MD 10.10.2011
    if PSatz.Beginn.Wer = 0
    then BeginnPersonKuerzelBox.ItemIndex := 0;

    GetZugriff(PSatz.Ende.Wer, MitSatz);
    SuchIndexOfBoxStrEindeutig(EndePersonKuerzelBox, Strip(MitSatz.Kuerzel));
    // MD 10.10.2011
    if PSatz.Ende.Wer = 0
    then EndePersonKuerzelBox.ItemIndex := 0;
    // XF 16.06.2014 Beginn
    GetZugriff(PSatz.PiInLabor.WerIn, MitSatz);
    SuchIndexOfBoxStrEindeutig(BeginnPersonImLaborKuerzelBox, Strip(MitSatz.Kuerzel));

    if PSatz.PiInLabor.WerIn = 0
    then BeginnPersonImLaborKuerzelBox.ItemIndex := 0;

    GetZugriff(PSatz.PiInLabor.WerAus, MitSatz);
    SuchIndexOfBoxStrEindeutig(EndePersonImLaborKuerzelBox,Strip(MitSatz.Kuerzel));

    if PSatz.PiInLabor.WerAus = 0
    then EndePersonImLaborKuerzelBox.ItemIndex := 0;

    GetZugriff(PSatz.PBGenehmigung.Wer, MitSatz);

    SuchIndexOfBoxStrEindeutig(PBGenehmKuerzelBox, Strip(MitSatz.Kuerzel));

    if PSatz.PBGenehmigung.Wer = 0
    then PBGenehmKuerzelBox.ItemIndex := 0;

    // XF 16.06.2014 Ende
    ErfassKuerzel.Text := stri(PSatz.ErfassKz) + ' ' + GetMitarbeiterKuerzel(PSatz.ErfassKz);

    if PSatz.ErfassKz = 0 then
    begin
      PSatz.ErfassKz := Zugriff.Nummer;
      if Zugriff.Nummer <= 0 then
        PSatz.ErfassKz := 1; // meine Version
      ErfassKuerzel.Text := stri(PSatz.ErfassKz) + ' ' + Strip(Zugriff.Kuerzel);
    end;

    Unterauftrag.Checked := PSatz.Unterauftrag = 1;
    // MD 25.10.2011 Beginn
    if Unterauftrag.Checked then
    begin
      GetLiefer(PSatz.UnterauftragWer, LSatz); // MD 18.10.2011
      If UAuftragNehmer.Text = '' Then
        UAuftragNehmer.Text := Strip(LSatz.LKuerzel) + ' - ' +
          Strip(stri(PSatz.UnterauftragWer)); // MD 18.10.2011
      if PSatz.VersDatum = 0 then
        EVersanddatum.Text := '' // MD 25.10.2011
      else
        EVersanddatum.Text := DatumStri(PSatz.VersDatum); // MD 25.10.2011
      UAuftragNehmer.Visible := true;
      EVersanddatum.Visible := true;
    end
    else
    begin
      UAuftragNehmer.Visible := false;
      EVersanddatum.Visible := false;
    end;
    // MD 25.10.2011 Ende

    cmbAkk.ItemIndex := cmbAkk.Items.IndexOf(cAkkStatusText[TAkkreditierStatus(PSatz.Akkreditiert)]);
    chbStandardtext.Checked := Boolean(PSatz.StandardTextVerwenden);

    // XF 16.06.2014 Beginn
    BeginnDatumImLabor.Text := DatumStri(PSatz.PiInLabor.DatIn);
    BeginnZeitImLabor.Text := ZeitStri(PSatz.PiInLabor.ZeitIn);
    if PSatz.PiInLabor.DatIn = 0
    then BeginnDatumImLabor.Text := '';

    EndeDatumImLabor.Text := DatumStri(PSatz.PiInLabor.DatAus);
    EndeZeitImLabor.Text := ZeitStri(PSatz.PiInLabor.ZeitAus);

    if PSatz.PiInLabor.DatAus = 0 then
      EndeDatumImLabor.Text := '';

    if CheckZugriff(79) = false then
      BlockierenImLaborFelder;

    if CheckZugriff(78) = false then
    begin
      PBGenehmDatum.Enabled := false;
      PBGenehmZeit.Enabled := false;
      PBGenehmKuerzelBox.Enabled := false;
      chkGenehmigt.Enabled := false;
    end;
    //
    if (PSatz.PBGenehmigung.Genehmigt = 1) then
    begin
      PBGenehmDatum.Text := DatumStri(PSatz.PBGenehmigung.Dat);
      PBGenehmZeit.Text := ZeitStri(PSatz.PBGenehmigung.Zeit);
    end
    else
    begin
      PBGenehmKuerzelBox.ItemIndex := 0;
      PBGenehmDatum.Text := '';
      PBGenehmZeit.Text := '';
    end;
    st := '';

    if not CheckZugriff(274) then
    begin
      edZusatzInfo01.Enabled := false;
      edZusatzInfo02.Enabled := false;
      edZusatzInfo03.Enabled := false;
      edZusatzInfo04.Enabled := false;
      edZusatzInfo05.Enabled := false;
    end;

    ZusatzTextSetzen(edZusatzInfo01);
    ZusatzTextSetzen(edZusatzInfo02);
    ZusatzTextSetzen(edZusatzInfo03);
    ZusatzTextSetzen(edZusatzInfo04);
    ZusatzTextSetzen(edZusatzInfo05);

    // MD 08.12.2011 Beginn
    for I := 1 to 5 do // MD 26.03.2012
    begin
      st := '';
      if PSatz.ErgebnisTextNrArr[I] > 0 then
      begin
        { TODO : LoadErgText anpassen }
        LoadErgText(PSatz.ErgebnisTextNrArr[I], ErgText);
        if ErgText.Nummer > 0 then
          st := stri(ErgText.Nummer) // +' '+Strip(ErgText.Kuerzel);
      end;
      if I = 1 then
        ErgebnistextNr.Text := st;
      if I = 2 then
        ErgebnisTextNr2.Text := st;
      if I = 3 then
        ErgebnisTextNr3.Text := st;
      if I = 4 then
        ErgebnisTextNr4.Text := st;
      if I = 5 then
        ErgebnisTextNr5.Text := st;
    end;
    // MD 08.12.2011 Ende
    Merk := ErfassBox.OnClick;
    ErfassBox.OnClick := nil;
    // sonst könnte die Routine "einpacken" aufgerufen werden
    ErfassBox.OnClick := Merk;
    k := 0;
    for j := 1 to AnSatz.AnzahlWerte do
      if (Length(Strip(AnSatz.Teil[j].BezeichnungD)) > 0) or
        ((AnSatz.Teil[j].FixListeNr > 0) and (PSatz.Messwert[j].FixListItem > 0))
      then
        k := j;
    if k = 0 then
      k := 1; // hier fehlt die Zuordnung von irgendwelchen Schwermetallen

    PruefGrid.RowCount := k + 1;
    fsv := nil;
    LastVarListNr := 0;
    fsw := nil;
    LastWerListNr := 0;
    fsx := nil;
    LastFixListNr := 0;

    for j := 1 to k do
      if (Length(Strip(AnSatz.Teil[j].BezeichnungD)) > 0)
      or ((AnSatz.Teil[j].FixListeNr > 0) and (PSatz.Messwert[j].FixListItem > 0))
      then begin
        if ValNr(PruefGrid.Cells[cPruefGrid_lfd, j]) = 0
        then PruefGrid.Cells[cPruefGrid_lfd, j] := stri(j);
        // sonst aus Bewertung stehen lassen

        st := Strip(AnSatz.Teil[j].BezeichnungD);
        if (AnSatz.Teil[j].FixListeNr > 0) then
        begin
          if Assigned(fsx) and (AnSatz.Teil[j].FixListeNr <> LastFixListNr)
          then FreeAndNil(fsx);

          if fsx = nil then
          begin
            Calls.OpenParaFix(AnSatz.Teil[j].FixListeNr, fsx);
            LastFixListNr := AnSatz.Teil[j].FixListeNr;
          end;

          Calls.LoadParaFix(PSatz.Messwert[j].FixListItem, ParaFix, fsx);
//          st := Strip(ParaFix.TextD);
          if (PSatz.Messwert[j].FixListItem = 0)
          then st := '' // 17.06.2011
          else begin
            fParameterData.LadeFixParaEx(AnSatz.Teil[j].FixListeNr,ParaFix.Nummer);
            st := fParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString;
          end;


          if (ParaFix.Methode > 0) and (PSatz.BestGrenzen[j].Eingetragen <> 27)
          // oder anderes Kz verwenden
          then
          begin
            PSatz.BestGrenzen[j].MinWertGruen := ParaFix.Vorgaben.MinWertGruen;
            // MD 20.03.2012
            PSatz.BestGrenzen[j].MaxWertGruen := ParaFix.Vorgaben.MaxWertGruen;
            // MD 20.03.2012
            PSatz.BestGrenzen[j].MinWertGelb := ParaFix.Vorgaben.MinWertGelb;
            // MD 20.03.2012
            PSatz.BestGrenzen[j].MaxWertGelb := ParaFix.Vorgaben.MaxWertGelb;
            // MD 20.03.2012
            PSatz.BestGrenzen[j].MaxWertNn := ParaFix.Vorgaben.MaxWertNn;
            // MD 20.03.2012
            PSatz.BestGrenzen[j].MaxWertNb := ParaFix.Vorgaben.MaxWertNb;
            // MD 20.03.2012
            PSatz.BestGrenzen[j].Einheit := ParaFix.Vorgaben.Einheit;
            // MD 06.05.2013
            PSatz.BestGrenzen[j].dp := ParaFix.Vorgaben.dp; // MD 20.03.2012
          end
          else
          begin
            if ParaFix.Methode = 0 then
            begin
              PSatz.BestGrenzen[j].MinWertGruen := AnSatz.Teil[j].MinWertGruenV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].MaxWertGruen := AnSatz.Teil[j].MaxWertGruenV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].MinWertGelb := AnSatz.Teil[j].MinWertGelbV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].MaxWertGelb := AnSatz.Teil[j].MaxWertGelbV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].MaxWertNn := AnSatz.Teil[j].MaxWertNnV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].MaxWertNb := AnSatz.Teil[j].MaxWertNbV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].Einheit := AnSatz.Teil[j].EinheitV;
              // MD 06.05.2013
              PSatz.BestGrenzen[j].dp := AnSatz.Teil[j].dpV; // MD 06.05.2013
            end
            else
            begin
              if PSatz.BestGrenzen[j].Eingetragen <> 27 then
              begin
                PSatz.BestGrenzen[j].MinWertGruen := ParaFix.Vorgaben.MinWertGruen; // MD 06.05.2013
                PSatz.BestGrenzen[j].MaxWertGruen := ParaFix.Vorgaben.MaxWertGruen; // MD 06.05.2013
                PSatz.BestGrenzen[j].MinWertGelb :=  ParaFix.Vorgaben.MinWertGelb; // MD 06.05.2013
                PSatz.BestGrenzen[j].MaxWertGelb := ParaFix.Vorgaben.MaxWertGelb; // MD 06.05.2013
                PSatz.BestGrenzen[j].MaxWertNn := ParaFix.Vorgaben.MaxWertNn;
                // MD 06.05.2013
                PSatz.BestGrenzen[j].MaxWertNb := ParaFix.Vorgaben.MaxWertNb;
                // MD 06.05.2013
                PSatz.BestGrenzen[j].Einheit := ParaFix.Vorgaben.Einheit;
                // MD 06.05.2013
                PSatz.BestGrenzen[j].dp := ParaFix.Vorgaben.dp; // MD 06.05.2013
              end; // if
            end; // if
          end; // if
        end; // if

        PruefGrid.Cells[cPruefGrid_PruefungAuf, j] := st;
        // dieses in 2.Spalte nehmen
        st := '';

        if (AnSatz.Teil[j].VarListeNr > 0) then
        begin
          if (fsv <> nil)
          and (AnSatz.Teil[j].VarListeNr = LastVarListNr) then
          else
          begin
            if Assigned(fsv)
            then FreeAndNil(fsv);

            OpenParaVar(AnSatz.Teil[j].VarListeNr, fsv);
            LastVarListNr := AnSatz.Teil[j].VarListeNr;
          end;

          if PSatz.Messwert[j].VarListItem > 0
          then begin
            Calls.LoadParaVar(PSatz.Messwert[j].VarListItem, ParaVar, fsv);
            GetStlFromBuffer(ParaVar.TextD, Sizeof(ParaVar.TextD), Stl);
            // MD 17.10.2012
            sth := '';

            for I1 := 0 to Stl.Count - 1
            do sth := sth + Stl[I1] + ' '; // MD 17.10.2012

            Stl.Clear;
            st := stri(PSatz.Messwert[j].VarListItem) + '=' + Strip(Strip(sth));
            // MD 17.10.2012
          end
          else
            st := '?';
        end;

        PruefGrid.Cells[cPruefGrid_VarWert, j] := st;
        // Pestizide, Pollen in 3.Spalte nehmen
        st := Strr(PSatz.BestGrenzen[j].MinWertGelb); // MD 20.03.2012

        if PSatz.BestGrenzen[j].MaxWertGelb <> PSatz.BestGrenzen[j].MinWertGelb
        // MD 20.03.2012
        then
          st := st + '-' + Strr(PSatz.BestGrenzen[j].MaxWertGelb);
        // MD 20.03.2012

        PruefGrid.Cells[cPruefGrid_Gelb, j] := st;
        st := Strr(PSatz.BestGrenzen[j].MinWertGruen); // MD 20.03.2012

        if PSatz.BestGrenzen[j].MaxWertGruen <> PSatz.BestGrenzen[j].MinWertGruen // MD 20.03.2012
        then
          st := st + '-' + Strr(PSatz.BestGrenzen[j].MaxWertGruen);
        // MD 20.03.2012

        PruefGrid.Cells[cPruefGrid_Gruen, j] := st;
        PruefGrid.Cells[cPruefGrid_Einheit, j] := Strip(PSatz.BestGrenzen[j].Einheit); // MD 20.03.2012

        if AnSatz.Teil[j].WerListeNr > 0 then
        begin
          if (fsw <> nil) and (AnSatz.Teil[j].WerListeNr = LastWerListNr) then
          else
          begin
            if Assigned(fsw) then
              FreeAndNil(fsw);

            OpenParaWer(AnSatz.Teil[j].WerListeNr, fsw);
            LastWerListNr := AnSatz.Teil[j].WerListeNr;
          end;

          if PSatz.Messwert[j].WerListItem > 0 then
          begin
            Calls.LoadParaWer(PSatz.Messwert[j].WerListItem, ParaWer, fsw);
            // MD 12.10.2012

            GetStlFromBuffer(ParaWer.TextD, Sizeof(ParaWer.TextD), Stl);
            // MD 12.10.2012
            sth := '';

            for I1 := 0 to Stl.Count - 1 do
              sth := sth + Stl[I1] + ' '; // MD 12.10.2012

            Stl.Clear;
            st := stri(PSatz.Messwert[j].WerListItem) + '=' + Strip(Strip(sth));
            // MD 12.10.2012

            if ParaWer.ZusWert = 1
            then st := stri(PSatz.Messwert[j].WerListItem) + '=' + Strr(PSatz.Messwert[j].Wert);
          end
          else st := '';
        end
        else
          case PSatz.Messwert[j].Eingetragen of
            1:
              st := Strr(PSatz.Messwert[j].Wert);
            2:
              st := gx('3037:n.a.');
          else
            st := '';
          end;

        PruefGrid.Cells[cPruefGrid_Istwert, j] := st;

        // cPruefGrid_MaxWert
        if not TryStrToFloatEx(PruefGrid.Cells[cPruefGrid_MaxWert, j], mMaxWert)
        // Kein Wert. Daher TMesswertEx.StaticMaxWertNull verwenden.
        then
          mMaxWert := TMesswertEx.StaticMaxWertNull;

        // cPruefGrid_Digits
        // if not TryStrToInt(PruefGrid.Cells[cPruefGrid_Digits,j],mDigits)
        // Kein Wert. Daher cMesswertNullDigit verwenden.
        // then mDigits := TMesswertEx.StaticDigitNull;

        // mMaxWert und mDigits in Liste eintragen
        TryStrToInt64(prpPI_Nr, fPI64);
        fMesswertExListe.AddOrUpdate(fPI64, Ulfd, j, mMaxWert,PSatz.BestGrenzen[j].dp);
        // fMesswertExListe.AddOrUpdate(fPI64, Ulfd,j, mMaxWert, mDigits);

        // MD 06.11.2012 Beginn
        if PSatz.Messwert[j].EnAltMeth > 0 then
          PruefGrid.Cells[cPruefGrid_Meth, j] := 'X'
        else
          PruefGrid.Cells[cPruefGrid_Meth, j] := ' ';
        // MD 06.11.2012 Ende
        //
        if Length(Strip(PruefGrid.Cells[cPruefGrid_PruefungAuf, j])) > 0 then
          maxRowsOnGrid := j; // XF 16.06.2014
      end
      else
      begin
        PruefGrid.Rows[j].Clear;
        PruefGrid.Cells[cPruefGrid_lfd, j] := stri(j);
        PruefGrid.Cells[cPruefGrid_PruefungAuf, j] := '???';
        // auf Fehler hinweisen, kein Fixwert eingetragen
      end;
  finally
    Stl.Free; // MD 12.10.2012
    if Assigned(fsv) then
      fsv.Free;
    if Assigned(fsw) then
      fsw.Free;
    if Assigned(fsx) then
      fsx.Free;
  end;

  PruefLabelAnzeige;
  if Abgeschlossen then
  begin
    PruefGrid.Options := PruefGrid.Options - [goEditing] + [goRowSelect];
    PruefGrid.Row := 1;
    PruefGrid.Col := cPruefGrid_Istwert;
  end
  else
  begin
    PruefGrid.Options := PruefGrid.Options + [goEditing] - [goRowSelect];
    if CheckZugriff(71) = false
    // evtl. keine Eingaben erlauben, 25.10.06 Bartsch
    then
      PruefGrid.Options := PruefGrid.Options - [goEditing];
    { trace('Rowcount='+Stri(Pruefgrid.RowCount));
      trace('Colcount='+Stri(Pruefgrid.ColCount));
      trace('Row='+Stri(PruefGrid.Row)+'  Col='+Stri(PruefGrid.Col)); { }
    try
      PruefGrid.Row := 1;
      // Delphi-Fehler: wird hier einfach ignoriert wg. "in-change-Phase"
      PruefGrid.Col := cPruefGrid_Istwert;
      // fest auf dieses 1. Feld setzen (Delphi-Fehler tritt hier auf)
    except
      PruefGrid.Update; // Delphi-Fehler: colcount=7, col:=6 ergibt Fehler!???
    end;
  end;
  ActiveControl := PruefGrid;
  PruefGrid.Update;
  // k
end;

procedure TPruefEinzel.PruefGridGetEditText(Sender: TObject; ACol, ARow: integer; var Value: string);
var
  mMaxWert: Extended;
begin
  if ((PSatz.GesamtErgebnis <> 0) or (Data.Abgeschlossen = 1)) then
    exit;

  if (ACol = cPruefGrid_MaxWert) then
  begin
    if not TryStrToFloatEx(Value, mMaxWert) then
      Value := ''
    else if (mMaxWert = TMesswertEx.StaticMaxWertNull) then
    begin
      DoMessage(Format('Der Wert %s ist nicht erlaubt!', [Value]));
      Value := '';
    end; // if
  end; // if
end;

procedure TPruefEinzel.PruefGridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
var
  mCol, mRow: integer;
  mCellRect: TRect;
begin
  if ((PSatz.GesamtErgebnis <> 0) or (Data.Abgeschlossen = 1)) then
    exit;

  PruefGrid.MouseToCell(X, Y, mCol, mRow);

  // if (mCol = cPruefGrid_Digits)
  // then begin
  // fLastActiveRow:= mRow;
  // mCellRect := PruefGrid.CellRect(mCol,mRow);
  // cmbDigits.Left := PruefGrid.Left + mCellRect.Left + 1;
  // cmbDigits.Top := PruefGrid.Top + mCellRect.Top;
  // cmbDigits.Visible := true;
  // cmbDigits.Tag := Integer(Button);
  // cmbDigits.DroppedDown := true;
  // end;//if
end;

procedure TPruefEinzel.PruefGridMouseMove(Sender: TObject; Shift: TShiftState; X, Y: integer);
var
  mRow: integer;
begin
  if Abgeschlossen then
    exit;

  PruefGrid.MouseToCell(X, Y, fActiveCol, mRow);

  // if (fActiveCol <> cPruefGrid_Digits)
  // or (mRow <> fLastActiveRow)
  // then begin
  // cmbDigits.DroppedDown := false;
  // cmbDigits.Visible := false;
  // end;

  if (fActiveCol = cPruefGrid_MaxWert) and not CheckZugriff(277) then
    PruefGrid.Hint := 'Zur Eingabe wird Berechtigung #277 wird benötigt'
  else
    PruefGrid.Hint := '';

  Application.ActivateHint(Mouse.CursorPos);
end;

procedure TPruefEinzel.PruefGridSelectCell(Sender: TObject; ACol, ARow: integer; var CanSelect: Boolean);
begin
  // cPruefGrid_lfd = 0;                          0
  // cPruefGrid_PruefungAuf = cPruefGrid_lfd + 1;     1
  // cPruefGrid_VarWert = cPruefGrid_PruefungAuf + 1; 2
  // cPruefGrid_Gelb = cPruefGrid_VarWert + 1;        3
  // cPruefGrid_Gruen = cPruefGrid_Gelb + 1;          4
  // cPruefGrid_Einheit = cPruefGrid_Gruen + 1;       5
  // cPruefGrid_Istwert = cPruefGrid_Einheit + 1;     6
  // cPruefGrid_MaxWert = cPruefGrid_Istwert + 1;     7
  // cPruefGrid_Meth = cPruefGrid_MaxWert + 1;        8
  // cPruefGrid_ColCount = cPruefGrid_Meth + 1;       9

  if ACol in [cPruefGrid_VarWert, cPruefGrid_Istwert] then
    SuchButton.Enabled := true
  else
    SuchButton.Enabled := false;

  CanSelect := false;
  if Abgeschlossen then
    CanSelect := true
  else
  begin
    // MD 11.04.2012 beginn
    if (ARow < 1) then
      exit;

    if CheckZugriff(76) then
    begin
      // Bestimmungsgrenzen in Ergebnismaske editieren
      if (ACol in [cPruefGrid_VarWert, cPruefGrid_Gelb, cPruefGrid_Gruen,
        cPruefGrid_Einheit, cPruefGrid_Istwert, cPruefGrid_MaxWert]) and
        not cbAltMeth.Checked // MD 06.11.2012
      then
        if (ACol = cPruefGrid_VarWert) and (AnSatz.Teil[ARow].VarListeNr = 0)
        then // nicht erlauben
        else
          CanSelect := true;
    end
    else
    begin
      if (ACol in [cPruefGrid_VarWert, cPruefGrid_Gelb, cPruefGrid_Gruen,
        cPruefGrid_Istwert, cPruefGrid_MaxWert]) then
        if (ACol = cPruefGrid_VarWert) and (AnSatz.Teil[ARow].VarListeNr = 0)
          and not cbAltMeth.Checked // MD 06.11.2012
        then // nicht erlauben
        else
          CanSelect := true;
    end;

    if (ACol = cPruefGrid_MaxWert) then
      CanSelect := CheckZugriff(277);

    if cbAltMeth.Checked then
      CanSelect := (ACol = cPruefGrid_Meth);
  end; // if
end;

procedure TPruefEinzel.PruefGridSetEditText(Sender: TObject; ACol, ARow: integer; const Value: string);
var
  mMaxWert: Extended;
begin
  if ((PSatz.GesamtErgebnis <> 0) or (Data.Abgeschlossen = 1)) then
    exit;

  if (ACol = cPruefGrid_MaxWert) and (TryStrToFloatEx(Value, mMaxWert) and
    (mMaxWert = TMesswertEx.StaticMaxWertNull)) then
  begin
    DoMessage(Format('Der Wert %s ist nicht erlaubt!', [Value]));
    PruefGrid.Cells[ACol, ARow] := '';
  end; // if
end;

procedure TPruefEinzel.PruefLabelAnzeige;
begin
  if PSatz.Status = 0 then
  begin
    ErgLabel.Caption := '';
    ErgLabel.ParentColor := true;
  end
  else
    case PSatz.GesamtErgebnis of
      1:
        begin
          ErgLabel.Caption := gx('3034: entspricht ');
          ErgLabel.Color := $00D000; // clGreen;
        end;
      2:
        begin
          ErgLabel.Caption := gx('3035: entspricht ');
          ErgLabel.Color := $30F0F0; // clYellow
        end;
      3:
        begin
          ErgLabel.Caption := gx('3036: entspricht nicht ');
          ErgLabel.Color := $201040F0; // clRed;
        end;
    else
      begin
        ErgLabel.Caption := '';
        ErgLabel.ParentColor := true;
      end;
    end;
end;

procedure TPruefEinzel.Run(ProbenBegleitscheinScanned: Boolean);
var
  I, j, k, kn: integer;
  st: string;
  Stl: TStringlist;
  hZugriff: ZugriffType;
  Control: integer;
  mPiKey: String;
  mPI64: Int64;
  mPruefEingangsStatus: TStringlist;
  mOrgGenehmigtClickFn: TNotifyEvent;
  mMitarbeiter: ZugriffType;
  mErfassBoxEvent: TNotifyEvent;
begin
  fC13data := nil;
  fNMR_Data := nil;

  try
    fC13data:= TC13data.Create(self);
    fNMR_Data:= TNMR_Data.Create(self);
    fZusatzInfo.LadeZusatzInfoUlfd(ValI(prpPI_Nr), PSatz.Ulfd);
    SetWirkstoff();
    kn := Calls.GetKuNrFuerAuftrag(Ulfd, Data);
    LoadKunde(KundenNrVz.ReadInt(kn), KuSatz);
    GetAnalyseart(Data.PruefAuftrag[Ulfd].Art, AnSatz);
    // 1x holen, konstant im Speicher
    Caption := gx('3010:Prüfauftrag ') + Strip(AnSatz.Kurztext) + gx('3011: zu ')
                  + cxPI + GetPiKey(Data.PiDat, Data.PiLfd) + gx('3012: von ')
                  + Strip(KuSatz.KKuerzel);
    NameLabel.Caption := gx('3013:Kunde: ') + stri(KuSatz.Nummer) + '  ' + Strip(KuSatz.Firma) + ' ' + Strip(KuSatz.Zusatz1);
    DatumLabel.Caption := gx('3014:Datum : ') + DatumStri(Data.PiDat);
    PruefLabel.Caption := gx('3015:Prüfauftrag: ') + Strip(AnSatz.Oberbegriff);
    PSatz.PBGenehmigung.Genehmigt := Data.PruefAuftrag[Ulfd].Genehmigt;
    PruefGrid.ColCount := cPruefGrid_ColCount; // MD 06.11.2012
    PruefGrid.ColWidths[cPruefGrid_lfd] := 25;
    PruefGrid.ColWidths[cPruefGrid_PruefungAuf] := 140;
    PruefGrid.ColWidths[cPruefGrid_VarWert] := 120;
    PruefGrid.ColWidths[cPruefGrid_Gelb] := 70;
    PruefGrid.ColWidths[cPruefGrid_Gruen] := 70;
    PruefGrid.ColWidths[cPruefGrid_Einheit] := 85;
    PruefGrid.ColWidths[cPruefGrid_Istwert] := 100;
    PruefGrid.ColWidths[cPruefGrid_Meth] := 80;
    PruefGrid.ColWidths[cPruefGrid_MaxWert] := 80;
    // PruefGrid.ColWidths[cPruefGrid_Digits]:=20;
    PruefGrid.Cells[cPruefGrid_lfd, 0] := gx('3016:lfd');
    PruefGrid.Cells[cPruefGrid_PruefungAuf, 0] := gx('3017:Prüfung auf');
    PruefGrid.Cells[cPruefGrid_VarWert, 0] := gx('3018:Var-Wert');
    PruefGrid.Cells[cPruefGrid_Gelb, 0] := gx('3019:Gelb');
    PruefGrid.Cells[cPruefGrid_Gruen, 0] := gx('3020:Grün');
    PruefGrid.Cells[cPruefGrid_Einheit, 0] := gx('3021:Einheit');
    PruefGrid.Cells[cPruefGrid_Istwert, 0] := gx('3022:Istwert');
    PruefGrid.Cells[cPruefGrid_Meth, 0] := gx('5686:a. Meth.');
    PruefGrid.Cells[cPruefGrid_MaxWert, 0] := 'Max. Wert';
    // PruefGrid.Cells[cPruefGrid_Digits,0]:= 'dp';

    if fProbeSatzNr = 0 then
      Calls.SuchPiEintrag(GetPiKey(Data.PiDat, Data.PiLfd), fProbeSatzNr, ArchivMj);
    // einmal neu suchen
    if (CheckZugriff(71) = false) and (fProbeSatzNr = 0) then
    begin
      Close;
      exit;
    end;

    Stl := TStringlist.create;
    try
      Calls.GetZugriffKuerzelStl(Stl, true); // MD 18.01.2012
      Stl.Sort;
      for I := 0 to Stl.Count - 1
      do Stl[I] := StrRemoveChars(Stl[I], cZiffern);

      BeginnPersonKuerzelBox.Items.Clear;
      BeginnPersonKuerzelBox.Items.Add('');
      BeginnPersonKuerzelBox.Items.AddStrings(Stl);
      EndePersonKuerzelBox.Items.Clear;
      EndePersonKuerzelBox.Items.Add('');
      EndePersonKuerzelBox.Items.AddStrings(Stl);
      // XF 16.06.2014 Beginn
      BeginnPersonImLaborKuerzelBox.Items.Clear;
      BeginnPersonImLaborKuerzelBox.Items.Add('');
      BeginnPersonImLaborKuerzelBox.Items.AddStrings(Stl);
      EndePersonImLaborKuerzelBox.Items.Clear;
      EndePersonImLaborKuerzelBox.Items.Add('');
      EndePersonImLaborKuerzelBox.Items.AddStrings(Stl);
      //
      Stl.Clear;
      Calls.GetZugriffKuerzelStl(Stl, false);
      Stl.Sort;
      for I := 0 to Stl.Count - 1 do
      begin
        st := Stl[I];
        j := Pos(' ', st);
        if j > 0 then
          // Delete(st,j+1,3);
          Stl[I] := Copy(st, j + 1, 4);
      end;
      PBGenehmKuerzelBox.Items.Clear;
      PBGenehmKuerzelBox.Items.Add('');
      PBGenehmKuerzelBox.Items.AddStrings(Stl);
      // XF 16.06.2014 Ende
      // Fix.Load;  // 19.06.2010 Willers, 21.06.2010 verhindert die vorzeitige Eingabe

      Stl.Clear;
      for I := 1 to fFilesize(fZugriff) - 1 do
      begin
        fSeek(fZugriff, I);
        fRead(fZugriff, hZugriff);
        if (hZugriff.Nummer > 0) and (hZugriff.Laborleiter = 1) then
          Stl.Add(stri(hZugriff.Nummer) + '=' + Strip(hZugriff.Vorname) + ' ' +  Strip(hZugriff.Nachname) + '|' + Strip(hZugriff.Funktion));
      end;
      // GetStlFromBuffer(Fix.FixData.UnterschriftPruef_,Sizeof(Fix.FixData.UnterschriftPruef_),Stl);
      if Stl.Count = 0 then
        Stl.Add('');

      Unterschrift.Items.Clear;
      st := GetLaborgruppe(AnSatz.Laborgruppe);
      // liefert Laborname|UnterschriftNr,UnterschriftNr,...
      st := GetStringAbschnitt(st, 1);

      if Length(st) > 0 then // es gibt eine Definition, nur diese übernehmen
      begin
        while Length(st) > 0 do
        begin
          j := ValNr(st);
          k := -1;

          if j > 0 then
          begin
            for I := 1 to 30 do
            begin
              if Fix.FixData.PruefleiterAnwesenheit_[I] = j then
              begin
                k := j;
                break;
              end; // Eintrag gefunden
            end;
          end;

          if k > 0 then
          begin
            j := -1;
            for I := 0 to Stl.Count - 1 do
            begin
              if ValNr(Stl[I]) = k then
              begin
                j := I;
                break;
              end;
            end;
            if (j >= 0) and (Rights(Stl[j], 1) <> '*')
            // keine ausgeschiedenen, 14.06.2010
            then
              Unterschrift.Items.Add(GetStringAbschnitt(Stl[j], 0));
          end;

          while (Length(st) > 0) and (Pos(st[1], '0123456789') > 0) do
            Delete(st, 1, 1);

          while (Length(st) > 0) and (Pos(st[1], '0123456789') = 0) and
            (Length(st) > 1) do
            Delete(st, 1, 1);
          if ((Length(st) = 1) and (st = ',')) then
          begin
            Delete(st, 1, 1);
          end;

        end;
      end
      else // ohne Definition alle zulassen
      begin
        for I := 0 to Stl.Count - 1 do
        begin
          Unterschrift.Items.Add(GetStringAbschnitt(Stl[I], 0));
        end;
      end;

      GetStlFromBuffer(KuSatz.PruefberichtNotizen,Sizeof(KuSatz.PruefberichtNotizen), Stl);

      if Stl.Count = 0 then
        PruefberichtNotizButton.Enabled := false
      else
      begin
        PruefberichtNotizButtonClick(nil);
        // BemerkungClick(nil); //KAF 08.07.2015
      end;
    finally
      Stl.Free;
    end;

    if ArchivMj > 0 then
      LoadArProbe(fProbeSatzNr, Data)
    else
      LoadProbe(fProbeSatzNr, Data);
    if fPruefSatzNr = 0 then
      if ArchivMj > 0 then
        fPruefSatzNr := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, Ulfd))
      else
        fPruefSatzNr := PruefVz.ReadStr(GetPruefKey(Data.PiDat, Data.PiLfd, Ulfd));
    Abgeschlossen := false;
    if Data.PruefAuftrag[Ulfd].Art > 0 then
    begin
      if fPruefSatzNr = 0 then
      begin
        ZurInfo('Sollte an diese Stelle #P4-562run nicht hin kommen!');
        InsertIntegerSatz(fPruef, kn, fPruefSatzNr);
        PruefVz.InsertStr(GetPruefKey(Data.PiDat, Data.PiLfd, Ulfd), fPruefSatzNr);
        Clear(PSatz, Sizeof(PSatz));
        PSatz.PiDat := Data.PiDat;
        PSatz.PiLfd := Data.PiLfd;
        PSatz.Ulfd := Ulfd;
        // MS 13.03.2018 Beginn
        PSatz.StandardTextVerwenden := byte(true);
        // MS 13.03.2018 Ende
        fSeek(fPruef, fPruefSatzNr);
        fWrite(fPruef, PSatz);
      end;
      Data.PBSprache := 2;
      // KuSatz.Sprache; //zur Sicherheit                        //MD 27.02.2013
      if (Data.PruefAuftrag[Ulfd].Status = 2) or (Data.Abgeschlossen = 1) then
        Abgeschlossen := true;
      if ArchivMj = 0 then
      begin
        if NetLock(fPruef, fPruefSatzNr, NetJobNr) = false then
          Clear(PSatz, Sizeof(PSatz))
        else
        begin
          fSeek(fPruef, fPruefSatzNr);
          fRead(fPruef, PSatz);
        end;
      end;
      if PSatz.Status >= 2 // fertig oder korr-alt
      then
        Abgeschlossen := true
      else if PSatz.Status = 1 // fertig erfasst, aber offen
      then
      else
      begin
        Data.GesamtErgebnis := 0; // falls ein Punkt nicht fertig
        Data.PruefAuftrag[Ulfd].FibuAusgegeben_ := 0;
      end;
      PruefdatenAktualisieren(self);
    end
    else
      Clear(PSatz, Sizeof(PSatz));

    if PSatz.PiDat = 0 then
    begin
      Close;
      exit;
    end; // kein Zugriff möglich oder fehlerhaft

    btnA_Version.Visible := PSatz.PbKorrNr > 0;
    StatusAnzeige;
    MaxIn := 0;

    // mPiKey := GetPiKey(Data.PIDat,Data.PILfd);
    // if TdUniLabSql.sucheAuftrag(mPiKey,FAuftragSqlID) then
    // begin
    // FdUniLabSql := TdUniLabSql.Create(self);
    // FdUniLabSql.LoadAuftrag(FAuftragSqlID);
    // end;

    SetFeld(PruefGrid, -1, 9);
    SetFeld(BeginnButton, -1, 0);
    SetFeld(BeginnPersonKuerzelBox, -1, 0);
    SetFeld(EndeButton, -1, 0);
    SetFeld(EndePersonKuerzelBox, -1, 0);
    SetFeld(ErfassBox, -1, 0);
    // XF 16.06.2014 Beginn
    SetFeld(BeginnButtonImLabor, -1, 0);
    SetFeld(BeginnPersonImLaborKuerzelBox, -1, 0);
    SetFeld(EndeButtonImLabor, -1, 0);
    SetFeld(EndePersonImLaborKuerzelBox, -1, 0);
    SetFeld(PBGenehmKuerzelBox, -1, 0);
    // XF 16.06.2014 Ende

    SetFeld(OkButton, -1, 0);
    SetFeld(ErrButton, -1, 0);
    SetFeld(SaveButton, -1, 0);

    ActiveControl := OkButton;

    StatusZeile.Panels.Items[1].Text := '';
    Load;

    TryStrToInt64(prpPI_Nr, mPI64);
    fNMR_Data.LadePI(mPI64);
    fNMR_Data.FindAnalyseInMessung(prpPI_Nr,PSatz.Analyseart);
    fC13data.LadePI(mPI64);
    fC13data.FindAnalyseInPI(prpPI_Nr,PSatz.Analyseart);

    fGenehmigungSyncDB.LadeProbe(mPI64,
                                 [] // Alle -> TGenehmigungAenderStatus
                                 );

    if fGenehmigungSyncDB.qrAuftraege.Locate('PiNr;PbNr;PbKorrNr;P_Ulfd',
                                             VarArrayOf([ self.getPI_Nr
                                                         ,TPruefSatz.StaticGetPB(Data.PruefAuftrag[Ulfd].PbDat,
                                                                                 Data.PruefAuftrag[Ulfd].PbLfd)
                                                         ,PSatz.PbKorrNr
                                                         ,Ulfd]),[])
    then begin
      PSatz.PBGenehmigung.Genehmigt := fGenehmigungSyncDB.qrAuftraege.FieldByName('Status').AsInteger;
      Data.PruefAuftrag[Ulfd].Genehmigt := fGenehmigungSyncDB.qrAuftraege.FieldByName('Status').AsInteger;

      if (fGenehmigungSyncDB.qrAuftraege.FieldByName('Status').AsInteger = 1)
      then begin
        PSatz.PBGenehmigung.Wer := fGenehmigungSyncDB.qrAuftraege.FieldByName('Genehmigt_Wer').AsInteger;
        // Mitarbeiter in Zugriff-Daten suchen
        GetZugriff(PSatz.PBGenehmigung.Wer, mMitarbeiter);
        // Genehmigungs-Combo-Box mit mMitarbeiter.Kuerzel auf richtigen Eintrag setzen
        SuchIndexOfBoxStrEindeutig(PBGenehmKuerzelBox, Strip(mMitarbeiter.Kuerzel));
        PSatz.PBGenehmigung.Dat := Sonstig.DatumVali(FormatDateTime('dd.mm.yyyy',fGenehmigungSyncDB.qrAuftraege.FieldByName('Genehmigt_Dat').AsDateTime));
        PSatz.PBGenehmigung.Zeit := Sonstig.ZeitVali(FormatDateTime('hh:nn',fGenehmigungSyncDB.qrAuftraege.FieldByName('Genehmigt_Dat').AsDateTime));
      end
      else begin
        PSatz.PBGenehmigung.Wer := 0;
        PSatz.PBGenehmigung.Dat := 0;
        PSatz.PBGenehmigung.Zeit := 0;
      end; // if
    end; // if

    fOrgGenehmigungWer := PSatz.PBGenehmigung.Wer;
    TryStrToDateTime(DatumStri(PSatz.PBGenehmigung.Dat)+' '+ZeitStri(PSatz.PBGenehmigung.Zeit),fOrgGenehmigungsDat);
    Data.PruefAuftrag[Ulfd].Genehmigt := PSatz.PBGenehmigung.Genehmigt;
    // Die Checkbox "chkGenehmigt" wird gesetzt
    // Dabei ist zu beachten, dass der OnClick-Handler abgeschaltet wird.
    // OnClick-Handler merken
    mOrgGenehmigtClickFn := chkGenehmigt.OnClick;
    // OnClick-Handler abschalten
    chkGenehmigt.OnClick := nil;
    // Chekcbox setzen
    chkGenehmigt.Checked := Boolean(PSatz.PBGenehmigung.Genehmigt);
    // OnClick-Handler wieder anschalten.
    chkGenehmigt.OnClick := mOrgGenehmigtClickFn;
    mErfassBoxEvent := ErfassBox.OnClick;
    ErfassBox.OnClick := nil;
    ErfassBox.Checked := PSatz.Status > 0;
    ErfassBox.OnClick := mErfassBoxEvent;

    if ErfassBox.Checked
    then edWirkstoff.Enabled := false;

    Merk := PSatz;
    if not ProbenBegleitscheinScanned
    then Show;

    if not Abgeschlossen
    and not TPbVersandManager.StaticCheckBruker(DataDB.MainCon,
                                                PSatz,
                                                AnSatz,
                                                true,// Mit Info
                                                fBrukerFehlerFn
                                                )
    then Application.ProcessMessages;

    SyncZusatzTextC13();
    TC13data.StaticSetzeZusatztext(ValI(getPI_Nr), PSatz.Analyseart,ValI(edZusatzInfo01.Text), edZusatzInfo01.tag);
    TC13data.StaticSetzeZusatztext(ValI(getPI_Nr), PSatz.Analyseart,ValI(edZusatzInfo02.Text), edZusatzInfo02.tag);
    TC13data.StaticSetzeZusatztext(ValI(getPI_Nr), PSatz.Analyseart,ValI(edZusatzInfo03.Text), edZusatzInfo03.tag);

    fMesswertExDB.FuelleMesswertListe(fPI64, Ulfd, fMesswertExListe);
    FuelleExtraMesswert;
  except
    on E: Exception do
    begin
      if Assigned(fC13data) then
        FreeAndNil(fC13data);

      if Assigned(fNMR_Data) then
        FreeAndNil(fNMR_Data);
      raise;
    end;
  end;
end;

procedure TPruefEinzel.SaveAll;
var
  I, k: integer;
  hData: ProbenType;
  LSatz: KundenType; // MD 18.10.2011
  mMsg: TMessage;
  mDB_ID: integer;
  s: string;
  mMaxWert: Extended;
  mDigits: integer;
  mTmpList: TMesswertExListe;
begin
  if CheckZugriffT(71) = false then
    exit; // Eingeben nicht erlaubt

  if ArchivMj <> 0 then
    exit; // wird nicht gespeichert

  PSatz.PiDat := Data.PiDat;
  PSatz.PiLfd := Data.PiLfd;
  PSatz.Ulfd := Ulfd;
  PSatz.Akkreditiert := integer(TPruefsatz.StaticEvalAkkreditierung(cmbAkk.Text));

  if Unterauftrag.Checked
  then begin
    if Strip(UAuftragNehmer.Text) = ''
    then UnterAuftragnehmer_ermitteln(PSatz, Data.KundenNummer0, PSatz.Analyseart);
    // MD 18.10.2011
    GetLiefer(PSatz.UnterauftragWer, LSatz); // MD 18.10.2011
    if Strip(UAuftragNehmer.Text) = ''
    then UAuftragNehmer.Text := Strip(LSatz.LKuerzel) + ' - ' + Strip(stri(PSatz.UnterauftragWer)); // MD 18.10.2011
    PSatz.UnterauftragWer := ValNr(Strip(Rights(UAuftragNehmer.Text, 5)));
    // MD 18.10.2011
    PSatz.VersDatum := DatumVali(EVersanddatum.Text); // MD 25.10.2011
  end;
  // MS 13.03.2018 Beginn
  PSatz.StandardTextVerwenden := byte(chbStandardtext.Checked);

  // MS 22.08.2022
  // mTmpList:= TMesswertExListe.Create;
  // try
  // for I := 1 to Length(PSatz.Messwert)
  // do begin
  // mTmpList.Clear;
  // if fMesswertExListe.Find(fPI64, Ulfd, i, mTmpList)
  // and (mTmpList.First.Digits <> TMesswertEx.StaticDigitNull)
  // then PSatz.BestGrenzen[i].dp := mTmpList.First.Digits;
  // end;//for
  // finally
  // mTmpList.Free
  // end;


  // MS 13.03.2018 Ende
  fSeek(fPruef, fPruefSatzNr);
  fWrite(fPruef, PSatz);
  for I := 1 to PruefGrid.RowCount - 1 do
  begin
    // Max-Wert aus Grid-Spalte
    if not TryStrToFloatEx(PruefGrid.Cells[cPruefGrid_MaxWert, I], mMaxWert)
    then
      mMaxWert := TMesswertEx.StaticMaxWertNull;

    // Digits aus Grid-Spalte
    // if not TryStrToInt(PruefGrid.Cells[cPruefGrid_Digits,i],mDigits)
    // then mDigits := TMesswertEx.StaticDigitNull;
    // mDigits := TMesswertEx.StaticDigitNull;

    fMesswertExListe.AddOrUpdate(fPI64, Ulfd, I, mMaxWert, PSatz.BestGrenzen[I].dp);
  end; // for

  // for I := 1 to PruefGrid.RowCount-1
  // do begin
  // // Digits aus Grid-Spalte
  /// /    if not TryStrToInt(PruefGrid.Cells[cPruefGrid_Digits,i],mDigits)
  /// /    then mDigits := TMesswertEx.StaticDigitNull;
  /// /    mDigits := TMesswertEx.StaticDigitNull;
  //
  // fMesswertExListe.AddOrUpdate(fPI64, Ulfd, i, mMaxWert, PSatz.BestGrenzen[i].dp);
  // end;//for

  for I := 0 to fMesswertExListe.Count - 1 do
  begin
    mDB_ID := fMesswertExDB.LadePI_Ulfd_ZeileNr(fPI64, Ulfd, fMesswertExListe[I].MesswertZeileNr);

    fMesswertExDB.IU_MesswertEx(fPI64,
                                Ulfd,
                                fMesswertExListe[I].MesswertZeileNr, fMesswertExListe[I].MaxWert,
                                fMesswertExListe[I].Digits,
                                mDB_ID);
  end;
  //
  // TODO: Log PSatz to a file for Audir/Tracing...
  //
  Data.PruefAuftrag[Ulfd].PruefErgebnis := PSatz.GesamtErgebnis;
  if PSatz.PaNr = -1 then
    Data.PruefAuftrag[Ulfd].PruefErgebnis := 4; // deaktiviert
  Data.PruefAuftrag[Ulfd].Status := PSatz.Status;
  Data.PruefAuftrag[Ulfd].StatusLabor := PSatz.PiInLabor.Status;
  // XF 16.06.2014
  LoadProbe(fProbeSatzNr, hData);
  // nur lokal im gespeicherten Datensatz ändern, letzter PB machts richtig
  hData.PruefAuftrag[Ulfd] := Data.PruefAuftrag[Ulfd];
  k := 0;
  for I := 1 to MaxPruefAuftrag do
    if hData.PruefAuftrag[I].Art > 0 then
      case hData.PruefAuftrag[I].Status of
        0, 1:
          k := 4; // min. 1x nicht abgeschlossen
        2:
          begin // abgeschlossen
            if hData.PruefAuftrag[I].Abgesendet = 0 then
              k := 5; // min. 1x nicht abgesendet
            if hData.PruefAuftrag[I].PruefErgebnis > k then
              k := hData.PruefAuftrag[I].PruefErgebnis;
            if hData.PruefAuftrag[I].PruefErgebnis = 0 then
              k := 6; // fehlerhaft! Status=2,Erg=0 !!
          end;
        3:
          ; // zählt nicht, deaktiviert
      end;
  if k > 3 then
    k := 0;
  hData.GesamtErgebnis := k; // falls kein Prüfauftrag ex. ist es immer offen!
  SaveProbe(fProbeSatzNr,
            hData,
            ProbenAnalysenListe);
  CheckGenehmigt;
  Data := hData; // aktuellen Stand für internes merken
  if ParentHandle <> 0 then
  begin
    PostMessage(ParentHandle, WM_USER + 1, 11, 0); // 11=neu laden
    Application.ProcessMessages;
    PostMessage(ParentHandle, WM_USER + 1, 12, Ulfd);
    // 12=Position auf Ulfd setzen
    Application.ProcessMessages;
  end;
  //
  AuditTracePSatz(PSatz);
  //

  if Assigned(FdUniLabSql)
  then begin
    if not FdUniLabSql.qrDetail.Active
    or (FdUniLabSql.qrMaster.FieldByName('ID').AsInteger <> FAuftragSqlID)
    then FdUniLabSql.LoadAuftrag(FAuftragSqlID);

    FdUniLabSql.setDataCSM(Data, [], FAuftragSqlID);
  end;

  if not CheckZugriff(276)
  then exit;

  if (Trim(edWirkstoff.Text) = '') and (fProbenAnalyseWirkstoffID > 0)
  then TWirkstoffProbenAnalyse.StaticDeleteByID(fProbenAnalyseWirkstoffID,
                                                DataDB.MainCon)
  else if (fFkWirkstoffID > 0)
  then fProbenAnalyseWirkstoffID := TWirkstoffProbenAnalyse.StaticSave( fProbenAnalyseWirkstoffID,
                                                                        fFkWirkstoffID,
                                                                        ValI(prpPI_Nr),
                                                                        PSatz.Ulfd,
                                                                        Calls.ZugriffKomplettName,
                                                                        PSatz.Analyseart,
                                                                        DataDB.MainCon);
end;

procedure TPruefEinzel.SaveButtonClick(Sender: TObject);
var
  I: integer;
  mEvalData: TEvalData;
  mOrgCursor: TCursor;
begin
  mOrgCursor := Cursor;
  Cursor := crHourglass;
  Enabled := false;
  try
    Application.ProcessMessages;
    if not CheckWirkstoffPflicht
    then exit;

    if (Data.Abgeschlossen > 0) and (PSatz.GesamtErgebnis > 0)
    then begin
      DoMessage('Abbruch -- Ist schon abgeschlossen!');
      exit;
    end;

    if CheckZugriff(71) = false
    then begin
      DoMessage('Abbruch -- Keine Berechtigung!');
      exit;
    end;

   // Archiv ist fertig und wird nicht gespeichert
    if (ArchivMj > 0)
    then begin
      DoMessage('Abbruch -- Ist schon im Archiv!');
      exit;
    end;

    // XF 12.03.2019 Beginn -- Delete from Worklists
    if (ErfassBox.Checked)
    then begin
      try
        fUniLabSql.Send2WorklistLOG(GetPiKey(Data.PiDat, Data.PiLfd),
                                    Ulfd,
                                    Data.PruefAuftrag[Ulfd].Art,
                                    Zugriff.Kuerzel);
      except
        on E: Exception do
        begin
          DoMessage([E.Message, '', 'procedure Send2WorklistLOG', '', 'Bei diesem Fehler sollte Sie weiter arbeiten können!', '',cMeldenBeiIT]);
          I := 0;
        end;
      end; // except
    end;

    // XF 12.03.2019 Ende
    //
   if CheckImport then
    begin
      mEvalData := TEvalData.create;
      try
        SeiteEinpacken; // mit neuer lokaler Bewertung dieser Eingabe
        SaveAll();
        // speichert Seite und Data lokal mit neuer Bewertung, holt neues Data
        //
        // XF 07.11.2017 Beginn -- Wenn der Kunde Kein gedruckte PB möchte..
        EinfachExportPB2Web;
        // XF 07.11.2017 Ende

        // MS 07.04.2020
        // Daten für DB-Synchronisation per Thread
        mEvalData.Probe.LadisProbe := Data;
        mEvalData.Probe.FuellePruefauftragsListe;
        mEvalData.Probe.KundenListe.Add(TKunde.create(KuSatz));
        mEvalData.Probe.PruefsatzListe.Add(TPruefsatz.create(PSatz,TAnalyse.create(AnSatz)));
        mEvalData.PruefsatzListe.Add(TPruefsatz.create(PSatz,TAnalyse.create(AnSatz), TKunde.create(KuSatz)));
        // Daten für DB-Synchronisation per Thread

        TEvalDB.StaticAddPruefsatz(PSatz, mEvalData.PruefListe, TAktion.akKeine,Trim(Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname)));
        // Nachricht an Mainform zur DB-Synchronisation senden.
        PostMessage(Application.MainFormHandle,
                    cOnEvalDB_Call,
                    integer(mEvalData),
                    0);
        Application.ProcessMessages;

        if Sender = nil
        then exit;

        ActiveControl := OkButton;
        Load;
        Merk := PSatz;
      finally
        FreeAndNil(mEvalData);
      end;
    end;
  finally
    Cursor := mOrgCursor;
    Enabled := true;
  end;
end;

{{
Standardroutine, für die Ausgabe von Nachrichten auf dem Bildschirm.
}
procedure TPruefEinzel.ScreenMessage(aMeldung: TStringList);
begin
  LadisMessage(aMeldung.Text);
end;

procedure TPruefEinzel.SeiteBewerten;
var
  j, k: integer;
  c: Char;
  r: real;
  Fertig: Boolean;
  ParaWer: ParaWerType;
begin
  k := 0;
  Fertig := true;
  for j := 1 to MaxPruefItems do
    if (Length(Strip(AnSatz.Teil[j].BezeichnungD)) > 0) or
      ((AnSatz.Teil[j].FixListeNr > 0) and (PSatz.Messwert[j].FixListItem > 0))
    then
    begin
      PruefGrid.Cells[cPruefGrid_lfd, j] := stri(j);
      case PSatz.Messwert[j].Eingetragen of
        0:
          begin
            Fertig := false;
            c := '/';
          end;
        2:
          begin
            c := '.';
          end; // nicht berücksichtigen
        1:
          begin
            r := PSatz.Messwert[j].Wert;
            if AnSatz.Teil[j].WerListeNr > 0 then
            // MD 05.03.2012 Beginn
            begin
              GetParaWer(AnSatz.Teil[j].WerListeNr, PSatz.Messwert[j].WerListItem, ParaWer);

              if ParaWer.ZusWert = 1 then
                r := PSatz.Messwert[j].Wert
              else
                r := PSatz.Messwert[j].WerListItem;
              // 03.06.2011 Wi für Bewertung bei Pos/Neg usw.
            end;
            // MD 05.03.2012 Ende
            if (r >= PSatz.BestGrenzen[j].MinWertGruen) and // MD 20.03.2012
              (r <= PSatz.BestGrenzen[j].MaxWertGruen) // MD 20.03.2012
            then
            begin
              k := Max(k, 1);
              c := '+';
            end // grün
            else if (r >= PSatz.BestGrenzen[j].MinWertGelb) and // MD 20.03.2012
              (r <= PSatz.BestGrenzen[j].MaxWertGelb) // MD 20.03.2012
            then
            begin
              k := Max(k, 2);
              c := 'o';
            end // gelb
            else
            begin
              k := Max(k, 3);
              c := '-';
            end; // rot
          end;
      else
        c := '?';
      end;
      PruefGrid.Cells[cPruefGrid_lfd, j] := stri(j) + ' ' + c;
    end;

  if (Fertig = false)
  or (k = 0)
  or (PSatz.Beginn.Dat = 0)
  or (PSatz.Ende.Dat = 0)
  or (PSatz.ErfassKz = 0)
  then PSatz.Status := 0; // noch nicht komplett

  if PSatz.Status = 0
  then PSatz.GesamtErgebnis := 0
  else if k in [1, 2, 3]
  then PSatz.GesamtErgebnis := k // grün, gelb, rot
  else begin
    PSatz.GesamtErgebnis := 0; // unentschieden
    PSatz.Status := 0; // Probe ohne Ergebnis nicht zulassen
  end;

  if PSatz.PaNr = -1
  then PSatz.GesamtErgebnis := 4; // deaktiviert

  Data.PruefAuftrag[Ulfd].PruefErgebnis := PSatz.GesamtErgebnis;
  // zuerst das Teilergebnis setzen
  k := Calls.GetPiBewertung(Data); // endgültiges Ergebnis errechnen
  if k in [1 .. 3]
  then Data.GesamtErgebnis := k // falls kein Prüfauftrag ex. ist es immer offen!
  else Data.GesamtErgebnis := 0; // keine Bewertung möglich

  StatusAnzeige;
end;

procedure TPruefEinzel.SeiteEinpacken;
var
  I, j, k: integer;
  st: string;
  buf: array [1 .. 100] of byte;
  Stl: TStringlist;
  ParaWer: ParaWerType;
  mWert: Extended; // MD 30.11.2011

  // MD 21.03.2012 Beginn
  procedure Gridauswerten;
  Var
    StGelb, StGruen: astring;
    I: integer;
    StCell1: astring;
  begin
    for I := 1 to MaxPruefItems do
    begin
      StCell1 := PruefGrid.Cells[cPruefGrid_PruefungAuf, I];
      if Length(Strip(StCell1)) > 0 then
      begin
        If Length(Strip(PruefGrid.Cells[cPruefGrid_Einheit, I])) > 0 then
          SetStr(PruefGrid.Cells[cPruefGrid_Einheit, I],
            PSatz.BestGrenzen[I].Einheit, Sizeof(PSatz.BestGrenzen[I].Einheit))
          // Stumpf den Eintrag nehmen
        else
          SetStr('', PSatz.BestGrenzen[I].Einheit,
            Sizeof(PSatz.BestGrenzen[I].Einheit));
        // Nun die Bereichgrenzen auswerten
        StGelb := Strip(PruefGrid.Cells[cPruefGrid_Gelb, I]);
        StGruen := Strip(PruefGrid.Cells[cPruefGrid_Gruen, I]);
        if Length(StGruen) > 0 then
        begin
          // Pos('-',copy(StGruen,2,length(StGruen)-1)) meint, dass das erste "-" (falls vorhanden) ignoriert wird
          if Pos('-', Lefts(StGruen, 2)) > 0 then
          begin
            PSatz.BestGrenzen[I].MinWertGruen :=
              valr(Strip(Copy(StGruen, 1, Pos('-', Copy(StGruen, 2,
              Length(StGruen) - 1)))));
            PSatz.BestGrenzen[I].MaxWertGruen :=
              valr(Strip(Copy(StGruen, Pos('-', Copy(StGruen, 2,
              Length(StGruen) - 1)) + 2, Length(StGruen) - Pos('-',
              Copy(StGruen, 2, Length(StGruen) - 1)))));
          end;
        end;

        if Length(StGelb) > 0 then
        begin
          // Pos('-',copy(StGelb,2,length(StGelb)-1)) meint, dass das erste "-" (falls vorhanden) ignoriert wird
          if Pos('-', Copy(StGelb, 2, Length(StGelb) - 1)) > 0 then
          begin
            PSatz.BestGrenzen[I].MinWertGelb :=
              valr(Strip(Copy(StGelb, 1, Pos('-', Copy(StGelb, 2,
              Length(StGelb) - 1)))));
            PSatz.BestGrenzen[I].MaxWertGelb :=
              valr(Strip(Copy(StGelb, Pos('-', Copy(StGelb, 2,
              Length(StGelb) - 1)) + 2, Length(StGelb) - Pos('-',
              Copy(StGelb, 2, Length(StGelb) - 1)))));
          end;
        end;
      end;
    end;
  end;

// MD 21.03.2012 Ende;
begin
  // eine Tab-Seite einpacken
  if Abgeschlossen and (PSatz.GesamtErgebnis > 0) then
  begin
    DoMessage('Abbruch -- Ist bereits Abgeschlossen!');
    exit; // keine Änderung erlaubt
  end;

  if ArchivMj > 0 then
  begin
    DoMessage('Abbruch -- Ist bereits im Archiv!');
    exit; // ist bereits im Archiv
  end;

  if PSatz.Status = 0 then
  begin
    Gridauswerten;
    PSatz.Unterauftrag := 0;
    if Unterauftrag.Checked then
      PSatz.Unterauftrag := 1; // neu ab 17.07.2003
    PSatz.Akkreditiert := integer(TPruefsatz.StaticEvalAkkreditierung(cmbAkk.Text));
    PSatz.StandardTextVerwenden := byte(chbStandardtext.Checked);
    PSatz.Beginn.Dat := DatumVali(Formdatum(BeginnDatum.Text));
    PSatz.Ende.Dat := DatumVali(Formdatum(EndeDatum.Text));
    PSatz.Beginn.Zeit := ZeitVali(BeginnZeit.Text);
    PSatz.Ende.Zeit := ZeitVali(EndeZeit.Text);
    // XF 16.06.2014 Beginn
    PSatz.PiInLabor.DatIn := DatumVali(Formdatum(BeginnDatumImLabor.Text));
    PSatz.PiInLabor.DatAus := DatumVali(Formdatum(EndeDatumImLabor.Text));
    PSatz.PiInLabor.ZeitIn := ZeitVali(BeginnZeitImLabor.Text);
    PSatz.PiInLabor.ZeitAus := ZeitVali(EndeZeitImLabor.Text);
    // XF 16.06.2014 Ende
    Stl := TStringlist.create;
    try
      GetZugriffKuerzelStl(Stl, true);
      Stl.Sort;
      for I := 0 to Stl.Count - 1 do
      begin
        // MD 05.11.2013 Beginn
        st := Stl[I];
        j := Pos(' ', st);
        // if Ups(Copy(st,j+1,4))=Ups(Strip(BeginnPersonKuerzelBox.Text))
        if Ups(Copy(st, 1, j - 1)) = Ups(Strip(BeginnPersonKuerzelBox.Text))
        then
          PSatz.Beginn.Wer := ValNr(Copy(st, j + 1, 4));
        // Nummer aus Kürzel rückentwickeln
        // if Ups(Copy(st,j+1,4))=Ups(Strip(EndePersonKuerzelBox.Text))
        if Ups(Copy(st, 1, j - 1)) = Ups(Strip(EndePersonKuerzelBox.Text)) then
          PSatz.Ende.Wer := ValNr(Copy(st, j + 1, 4));
        // Nummer aus Kürzel rückentwickeln
        // MD 05.11.2013 Ende
        // XF 16.06.2014 Beginn
        if Ups(Copy(st, 1, j - 1))
          = Ups(Strip(BeginnPersonImLaborKuerzelBox.Text)) then
          PSatz.PiInLabor.WerIn := ValNr(Copy(st, j + 1, 4));
        // Nummer aus Kürzel rückentwickeln
        if Ups(Copy(st, 1, j - 1)) = Ups(Strip(EndePersonImLaborKuerzelBox.Text))
        then
          PSatz.PiInLabor.WerAus := ValNr(Copy(st, j + 1, 4));
        // Nummer aus Kürzel rückentwickeln
        if Ups(Copy(st, 1, j - 1)) = Ups(Strip(PBGenehmKuerzelBox.Text)) then
          PSatz.PBGenehmigung.Wer := ValNr(Copy(st, j + 1, 4));
        // Nummer aus Kürzel rückentwickeln
        // XF 16.06.2014 Ende
      end;
    finally
      Stl.Free;
    end;

    if (PSatz.Ende.Dat > 0) and (PSatz.Ende.Dat < PSatz.Beginn.Dat) then
      PSatz.Ende.Dat := PSatz.Beginn.Dat;
    // XF 16.06.2014 Beginn
    if (PSatz.PiInLabor.DatAus > 0) and
      (PSatz.PiInLabor.DatAus < PSatz.PiInLabor.DatIn) then
      PSatz.PiInLabor.DatAus := PSatz.PiInLabor.DatIn;
    if (PSatz.PiInLabor.WerAus > 0) and (PSatz.PiInLabor.DatAus > 0) then
      PSatz.PiInLabor.Status := 2
    else if (PSatz.PiInLabor.WerIn > 0) and (PSatz.PiInLabor.DatIn > 0) then
      PSatz.PiInLabor.Status := 1
    else
      PSatz.PiInLabor.Status := 0;

//    if PSatz.PBGenehmigung.Wer > 0 then
//      PSatz.PBGenehmigung.Genehmigt := 1
//    else
//      PSatz.PBGenehmigung.Genehmigt := 0;

    // XF 16.06.2014 Ende
    if Unterschrift.ItemIndex >= 0 then
      PSatz.UnterschriftNr := ValNr(Unterschrift.Items[Unterschrift.ItemIndex]);

    PSatz.ErgebnisTextNrArr[1] := ValNr(ErgebnistextNr.Text);
    // eingestelltes Ergebnis
    // MD 08.12.2011 Beginn
    PSatz.ErgebnisTextNrArr[2] := ValNr(ErgebnisTextNr2.Text);
    PSatz.ErgebnisTextNrArr[3] := ValNr(ErgebnisTextNr3.Text);
    PSatz.ErgebnisTextNrArr[4] := ValNr(ErgebnisTextNr4.Text);
    PSatz.ErgebnisTextNrArr[5] := ValNr(ErgebnisTextNr5.Text);
    // MD 08.12.2011 Ende

    // MS 05.01.2021
    ZusatzTextSpeichern(edZusatzInfo01);
    ZusatzTextSpeichern(edZusatzInfo02);
    ZusatzTextSpeichern(edZusatzInfo03);
    ZusatzTextSpeichern(edZusatzInfo04);
    ZusatzTextSpeichern(edZusatzInfo05);
    // MS 12.01.2021
    TC13data.StaticSetzeZusatztext(ValI(getPI_Nr), PSatz.Analyseart,ValI(edZusatzInfo01.Text), edZusatzInfo01.tag);
    TC13data.StaticSetzeZusatztext(ValI(getPI_Nr), PSatz.Analyseart,ValI(edZusatzInfo02.Text), edZusatzInfo02.tag);
    TC13data.StaticSetzeZusatztext(ValI(getPI_Nr), PSatz.Analyseart,ValI(edZusatzInfo03.Text), edZusatzInfo03.tag);

    for j := 1 to MaxPruefItems do
    begin
      if ((Length(Strip(AnSatz.Teil[j].BezeichnungD)) > 0)
      or ((AnSatz.Teil[j].FixListeNr > 0) and (PSatz.Messwert[j].FixListItem > 0)))
      then begin
        I := ValNr(PruefGrid.Cells[cPruefGrid_VarWert, j]); // Var-Eintrag

        if AnSatz.Teil[j].VarListeNr = 0
        then I := 0;

        PSatz.Messwert[j].VarListItem := I;
        PSatz.Messwert[j].WerListItem := 0;
        // cPruefGrid_Istwert
        st := Ups(PruefGrid.Cells[cPruefGrid_Istwert, j]);

        if (Pos(gx('3000:NA'), Ups(AnSatz.Teil[j].Formel)) > 0)
        and ErfassBox.Checked
        and (Length(Strip(PruefGrid.Cells[cPruefGrid_Istwert, j])) = 0)
        then begin
          st := gx('3001:NA'); // automatisch eintragen, z.B. Pollen
          PruefGrid.Cells[cPruefGrid_Istwert, j] := 'n.a.';
        end; // if

        if (st = gx('3002:N.A.')) or (st = gx('3003:NA'))
        then begin
          PSatz.Messwert[j].Eingetragen := 2; // nicht analysiert
          PSatz.Messwert[j].Wert := 0;
        end
        else if AnSatz.Teil[j].WerListeNr = 0
        then begin
          PSatz.Messwert[j].Wert := valr(PruefGrid.Cells[cPruefGrid_Istwert, j]);

          if ErfassBox.Checked
          or (Length(Strip(PruefGrid.Cells[cPruefGrid_Istwert, j])) > 0)
          then PSatz.Messwert[j].Eingetragen := 1; // analysiert
        end
        else begin
          I := ValNr(PruefGrid.Cells[cPruefGrid_Istwert, j]); // Wer-Eintrag
          PSatz.Messwert[j].WerListItem := I;

          if ErfassBox.Checked
          or (Length(Strip(PruefGrid.Cells[cPruefGrid_Istwert, j])) > 0)
          then PSatz.Messwert[j].Eingetragen := 1; // analysiert

          GetParaWer(AnSatz.Teil[j].WerListeNr, I, ParaWer);
          if ParaWer.ZusWert = 1
          then begin
            st := Strip(PruefGrid.Cells[cPruefGrid_Istwert, j]);
            // MD 10.04.2012

            // Indexziffern löschen
            while Pos(Copy(st, 1, 1), '0123456789') > 0
            do Delete(st, 1, 1);

            // Trennzeichen löschen
            while (Pos(Copy(st, 1, 1), '0123456789') = 0)
            and (Length(st) > 1)
            do Delete(st, 1, 1);

            PSatz.Messwert[j].Wert := valr(st); // Wert merken
          end; // if
        end; // if

        if Length(Strip(PruefGrid.Cells[cPruefGrid_Meth, j])) > 0
        then PSatz.Messwert[j].EnAltMeth := 1
        else PSatz.Messwert[j].EnAltMeth := 0;
      end; // if
    end; // for
  end;

  if AnSatz.AutoSortWert = 1 then // sortieren nach absteigender Größe
  begin
    j := MaxPruefItems - 1;
    repeat
      k := 0;
      for I := 1 to j do
        if PSatz.Messwert[I].Wert < PSatz.Messwert[I + 1].Wert then
        begin
          Move(PSatz.Messwert[I], buf, Sizeof(PSatz.Messwert[I]));
          PSatz.Messwert[I] := PSatz.Messwert[I + 1];
          Move(buf, PSatz.Messwert[I + 1], Sizeof(PSatz.Messwert[I]));
          k := 1;
          j := I; // der letzte, den ich getauscht habe
        end;
    until k = 0;
  end;

  SeiteBewerten; // trägt das Ergebnis ein
  if (PSatz.Status = 0) and (ErfassBox.Checked) then
    PSatz.Status := 1; // nun fertig

  // XF 12.06.2014 --> Beginn. Komment die folgende 2 Zeilen und neue Zeilen hinzufügen
  // if (PSatz.Beginn.Dat=0) or (PSatz.Ende.Dat=0) or (PSatz.ErfassKz=0)
  // then PSatz.Status:=0;  // noch nicht komplett
  { ------------> Block beginn
    if (PSatz.Beginn.Dat<>0) and (PSatz.Status<2)
    then
    PSatz.Status:=1
    else
  } // ------------> Block ende
  if (PSatz.Beginn.Dat = 0) or (PSatz.Ende.Dat = 0) or (PSatz.ErfassKz = 0) then
    PSatz.Status := 0; // noch nicht komplett
  // XF 12.06.2014 --> Ende. Komment die folgende 2 Zeilen und neue Zeilen hinzufügen

  if PSatz.ErfassKz = 0 then
  begin
    PSatz.ErfassKz := Zugriff.Nummer;
    if Zugriff.Nummer = -1 then
      PSatz.ErfassKz := 1; // mein Programm
    ErfassKuerzel.Text := stri(PSatz.ErfassKz) + ' ' + Strip(Zugriff.Kuerzel);
  end;

  if PSatz.Status = 0 then
    PSatz.GesamtErgebnis := 0;

  Data.PruefAuftrag[Ulfd].PruefErgebnis := PSatz.GesamtErgebnis;
  PSatz.PBGenehmigung.Genehmigt := integer(chkGenehmigt.Checked);
  Data.PruefAuftrag[Ulfd].Genehmigt := integer(chkGenehmigt.Checked);
end;

procedure TPruefEinzel.SelectWirkstoff(aNameFilter: string = '');
var
  mName: string;
  mSelectedWirkstoffID: integer;
begin
  // MS 09.02.2021
  // Wirkstoff aus Liste waehlen.
  if TWirkstoffForm.StaticSelectDoc(mSelectedWirkstoffID,
                                    mName,
                                    aNameFilter)
  then begin
    // Wirkstoff gewaehlt.
    // Der Wirkstoff mit dem Namen ist vorhanden.
    // Die DB-ID ist in mSelectedWirkstoffID
    // Name in Edit-Feld kopieren
    fFkWirkstoffID := mSelectedWirkstoffID;
    edWirkstoff.Text := mName;
  end
end;

procedure TPruefEinzel.SetFeld(Sender: TWinControl; PageInd: integer; InpArt: byte);
begin
  MaxIn := MaxIn + 1;
  InArr[MaxIn].Sender := Sender;
  InArr[MaxIn].PageIndex := PageInd;
  InArr[MaxIn].InputArt := InpArt;
  InArr[0].InputArt := MaxIn;
end;

procedure TPruefEinzel.SetWirkstoff;
var
  mName: string;
begin
  // MS 09.02.2021
  // Ist der Wirkstoff mit der AnalyseNr vorhanden?
  if TWirkstoffProbenAnalyse.StaticFindPiUlfdAnalyse(ValI(prpPI_Nr),
                                                     PSatz.Ulfd,
                                                     PSatz.Analyseart,
                                                     fProbenAnalyseWirkstoffID,
                                                     fFkWirkstoffID,
                                                     mName,
                                                     DataDB.MainCon)
  // Das Feld Analyse-Nummer ist nachträglich in die DB-Tabelle eingebaut worden.
  // Das bedeutet für die älteren Datensätze in denen das Feld leer ist, wird die Suche mit der Analysen- Nummer nicht funktionieren.
  // Deshalb wird, falls nichts gefunden wurde, der Suchvorgang nochmal ohne die Analysen-Nummer durchgeführt.
  or TWirkstoffProbenAnalyse.StaticFindByPIandUlfd(ValI(prpPI_Nr),
                                                   PSatz.Ulfd,
                                                   fProbenAnalyseWirkstoffID,
                                                   fFkWirkstoffID,
                                                   mName,
                                                   DataDB.MainCon)
  // Der Wirkstoff mit der AnalyseNr ist vorhanden.
  // Die DB-ID sind in fFkWirkstoffID und fAnalyseWirkstoffID.
  // Name in Edit-Feld kopieren
  then edWirkstoff.Text := mName
  else begin
    // Der Wirkstoff mit der AnalyseNr ist nicht vorhanden.
    edWirkstoff.Text := '';
    fProbenAnalyseWirkstoffID := 0;
    fFkWirkstoffID := 0;
  end;
end;

procedure TPruefEinzel.SetzeLadeLaborzeiten;
var
  mBeginnDat: integer;
  mBeginnZeit: integer;
  mBeginnWer: integer;
  mBeginnVorname: string;
  mBeginnNachname: string;
  mBeginnKuerzel: string;
  mEndeDat: integer;
  mEndeZeit: integer;
  mEndeWer: integer;
  mEndeVorname: string;
  mEndeNachname: string;
  mEndeKuerzel: string;
begin
  if (PSatz.Status = integer(TPruefStatus.psOffen))
  and TLaborDatum.StaticLadeLaborzeiten(ValI(getPI_Nr),
                                        PSatz.Ulfd, mBeginnDat, mBeginnZeit, mEndeDat, mEndeZeit, mBeginnWer,
                                        mBeginnVorname, mBeginnNachname, mBeginnKuerzel, mEndeWer, mEndeVorname,
                                        mEndeNachname, mEndeKuerzel)
  then
  begin
    if (PSatz.Beginn.Dat <= 0) and (mBeginnDat > 0) then
    begin
      PSatz.Beginn.Dat := mBeginnDat;
      PSatz.Beginn.Zeit := mBeginnZeit;
      PSatz.Beginn.Wer := mBeginnWer;
    end;

    if ((PSatz.Ende.Dat <= 0)) and (mEndeDat > 0) then
    begin
      PSatz.Ende.Dat := mEndeDat;
      PSatz.Ende.Zeit := mEndeZeit;
      PSatz.Ende.Wer := mEndeWer;
    end;
  end;

  BeginnDatum.Text := DatumStri(PSatz.Beginn.Dat);
  BeginnZeit.Text := ZeitStri(PSatz.Beginn.Zeit);

  if PSatz.Beginn.Dat = 0
  then BeginnDatum.Text := '';

  EndeDatum.Text := DatumStri(PSatz.Ende.Dat);
  EndeZeit.Text := ZeitStri(PSatz.Ende.Zeit);

  if PSatz.Ende.Dat = 0
  then EndeDatum.Text := '';
end;

class function TPruefEinzel.StaticDoOhneBefund(aConnection: TAdoConnection; const aPruefKey: string; aULfdNr: integer; aFehlerListe, aOkListe: TStringlist;aUserID: integer; const aUserKz: string): Boolean;
var
  mPruefEinzel: TPruefEinzel;
begin
  mPruefEinzel:= TPruefEinzel.Create(Application);
  try
    result := mPruefEinzel.DoOhneBefund(aConnection,
                                        aPruefKey,
                                        aULfdNr,
                                        aFehlerListe,
                                        aOkListe,
                                        aUserID,
                                        aUserKz);
  finally
    mPruefEinzel.Close;
  end;
end;

{{
08.01.2024
Diese Routine wird aufgerufen, wenn Ladis  mit dem Parameter „/OHNE_BEFUND“ gestartet wrid.
}
class procedure TPruefEinzel.StaticLaborManagerDoOhneBefund(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund);
var
  mLaborManager: TLaborManager;
  mProtokoll : IProtokoll;
begin
  mProtokoll := TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'Ohne-Befund-Protokolle' //Ordner
                                   ,'Ohne-Befund' // Dateiname,
                                   ,'.prot' // Prot-Datei-Extension
                                   ,30 // TageZurueck
                                   ,10000 // MaxProtZeilen
                                   ,uqfTag
                                   ,' --- Ohne-Befund-Start' // HeaderSuffix,
                                   ,' --- Ohne-Befund-Ende' // FooterSuffix
                                   ,TEmail.TEmailTyp.OhneBefund
                                   ,'Fehler bei Prüfen auf "Ohne Befund"');

  mLaborManager := TLaborManager.Create(aConnectionString,
                                        aDoOhneBefund,
                                        mProtokoll);
  try
    mLaborManager.DoOhneBefund;
  finally
    mProtokoll := nil;
    mLaborManager.Free;
  end;
end;

procedure TPruefEinzel.StatusAnzeige;
begin
  case PSatz.Status of
    1:
      AbschlussLabel.Caption := gx('2995:Status: fertig erfasst');
    2:
      AbschlussLabel.Caption := gx('2996:Status: abgeschlossen');
    3:
      AbschlussLabel.Caption := gx('2997:Status: deaktiviert');
  else
    AbschlussLabel.Caption := gx('2998:Status: offen');
  end;
  // XF 16.06.2014 Beginn
  if PSatz.Status > 0 then
    BlockierenImLaborFelder;
  // XF 16.06.2014 Ende
end;

procedure TPruefEinzel.SuchButtonClick(Sender: TObject);
begin
  Checkinput(PruefGrid, 208); // auf Suche gehen im Grid, abhängig von Position
end;

procedure TPruefEinzel.SyncZusatzTextC13;
var
  mZusatzNrListe: TNummernListe;
  I: integer;
  mPI64: Int64;
begin
  // MS 12.01.2021
  // fZusatzInfo.ZusatzInfoQuery muss geoeffnet sein!
  mZusatzNrListe := TNummernListe.create(3);
  try
    mPI64 := StrToInt64(self.getPI_Nr);
    TC13data.StaticFindZusatzInfo(mPI64, PSatz.Analyseart, mZusatzNrListe);
    for I := 0 to mZusatzNrListe.Count - 1 do
    begin
      if not fZusatzInfo.ZusatzInfoQuery.Locate('TextNr', mZusatzNrListe[I], [])
      then
      begin
        case I of
          0:
            begin
              edZusatzInfo01.Text := IntToStr(mZusatzNrListe[I]);
              ZusatzTextSpeichern(edZusatzInfo01);
            end;

          1:
            begin
              edZusatzInfo02.Text := IntToStr(mZusatzNrListe[I]);
              ZusatzTextSpeichern(edZusatzInfo02);
            end;

          2:
            begin
              edZusatzInfo03.Text := IntToStr(mZusatzNrListe[I]);
              ZusatzTextSpeichern(edZusatzInfo03);
            end
        else
          exit;
        end;
      end;
    end;
  finally
    mZusatzNrListe.Free;
  end;
end;

procedure TPruefEinzel.UnterauftragClick(Sender: TObject);
var
  LSatz: KundenType;

begin
  if Unterauftrag.Checked then
  begin
    if PSatz.UnterauftragWer = 0 then
    begin
      UnterAuftragnehmer_ermitteln(PSatz, Data.KundenNummer0, AnSatz.Nummer);
      GetLiefer(PSatz.UnterauftragWer, LSatz);
      UAuftragNehmer.Text := Strip(LSatz.LKuerzel) + ' - ' +
        Strip(stri(PSatz.UnterauftragWer));
      UAuftragNehmer.Visible := true;
      LVersanddatum.Visible := true; // MD 25.10.2011
      EVersanddatum.Visible := true; // MD 25.10.2011
    end
    else
    begin
      GetLiefer(PSatz.UnterauftragWer, LSatz);
      UAuftragNehmer.Text := Strip(LSatz.LKuerzel) + ' - ' +
        Strip(stri(PSatz.UnterauftragWer));
      UAuftragNehmer.Visible := true;
      LVersanddatum.Visible := true; // MD 25.10.2011
      EVersanddatum.Visible := true; // MD 25.10.2011
    end;
  end
  else
  begin
    UAuftragNehmer.Text := '';
    PSatz.UnterauftragWer := 0;
    UAuftragNehmer.Visible := false;
    LVersanddatum.Visible := false; // MD 25.10.2011
    EVersanddatum.Visible := false; // MD 25.10.2011
  end
end;

procedure TPruefEinzel.Wirkstoffeansehen1Click(Sender: TObject);
begin
  TWirkstoffDocManager.StaticShowDoc(self, fFkWirkstoffID);
end;

procedure TPruefEinzel.WirkstoffeAutomatischzuordnen1Click(Sender: TObject);
var
  mName: string;
  mSelectedWirkstoffID: integer;
  mDummyID: integer;
begin
  if not CheckZugriffT(276) then
    exit;
  // MS 09.02.2021
  // Pruefen, ob fuer die Analyse Wirkstoffe hinterlegt sind und diese ggf. eintragen.
  if TWirkstoffAnalyse.StaticFindByAnalyseNr(DataDB.MainCon,
                                             PSatz.Analyseart,
                                             mDummyID,
                                             mSelectedWirkstoffID,
                                             mName) then
  begin
    // Wirkstoff ist fuer die Analyse hinterlegt.
    // Die DB-ID ist in mSelectedWirkstoffID
    // Name in Edit-Feld kopieren
    fFkWirkstoffID := mSelectedWirkstoffID;
    edWirkstoff.Text := mName;
  end
  else
    DoMessage(Format('Für Analyse-Nr. "%d" sind keine Wirkstoffe hinterlegt!',[PSatz.Analyseart]));
end;

procedure TPruefEinzel.Wirkstoffeauwhlen1Click(Sender: TObject);
begin
  if not CheckZugriffT(276) then
    exit;

  SelectWirkstoff();
end;

procedure TPruefEinzel.Wirkstoffeenternen1Click(Sender: TObject);
begin
  if not CheckZugriffT(276) then
    exit;

  edWirkstoff.Clear;
end;

procedure TPruefEinzel.ZusatzTextSetzen(aZusatzEdit: TJvEdit);
begin
  // Der Wert im Tag-Property des Edit-Feldes gibt die Lfd-Nr in der Analyse an.
  if fZusatzInfo.ZusatzInfoQuery.Locate('LfdNr', aZusatzEdit.tag, [])
  then aZusatzEdit.Text := fZusatzInfo.ZusatzInfoQuery.FieldByName('TextNr').AsString
  else aZusatzEdit.Text := '';
end;

procedure TPruefEinzel.ZusatzTextSpeichern(aZusatzEdit: TJvEdit);
var
  mTextNr: integer;
  mGefunden: Boolean;
  mPI64: Int64;
begin
  if not(Math.InRange(aZusatzEdit.tag, 1, 5)) then
    raise Exception.CreateFmt('TPruefEinzel.ZusatzTextSpeichern -> aZusatzEdit.Tag (%d) ist ungueltig!',[aZusatzEdit.tag]);

  mTextNr := ValI(aZusatzEdit.Text);
  // Der Wert im Tag-Property des Edit-Feldes gibt die Lfd-Nr in Der Analyse an.
  mGefunden := fZusatzInfo.ZusatzInfoQuery.Locate('LfdNr', aZusatzEdit.tag, []);
  if (mTextNr <= 0) then
  begin
    if mGefunden then
      // Eintrag wurde in DB gefunden, aber Text-Nr. vom Anwender hier im Formular geloescht.
      // Daher auch in DB loeschen.
      fZusatzInfo.ZusatzInfoQuery.Delete;
    exit;
  end;

  if (mTextNr > 0) and not mGefunden then
  begin
    // Text-Nr. wurde in nicht DB gefunden, ist aber vom Anwender hier im Formular gesetzt worden.
    // Daher in DB anlegen.
    fZusatzInfo.ZusatzInfoQuery.Insert;
    fZusatzInfo.ZusatzInfoQuery['LfdNr'] := aZusatzEdit.tag;
    TryStrToInt64(prpPI_Nr, mPI64);
    fZusatzInfo.ZusatzInfoQuery['PI'] := mPI64;
    fZusatzInfo.ZusatzInfoQuery['Ulfd'] := Ulfd;
    fZusatzInfo.ZusatzInfoQuery['AngelegtVon'] := Calls.ZugriffKomplettName;
  end;

  if not(fZusatzInfo.ZusatzInfoQuery.State in [dsEdit, dsInsert]) then
    // Text-Nr. wurde in DB gefunden und hat einen Wert > 0.
    fZusatzInfo.ZusatzInfoQuery.Edit;

  fZusatzInfo.ZusatzInfoQuery['TextNr'] := ValI(aZusatzEdit.Text);
  fZusatzInfo.ZusatzInfoQuery.Post;
end;

end.























