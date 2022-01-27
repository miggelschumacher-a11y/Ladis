{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 24.06.2003
  Die Erfassung einer Probe.}

//Historie:
//ES 03.08.2011 Дnderung der Paket-Analysen-Ermittelung
//MD 01.11.2011 Verarbeitung der Unterauftragsvergabe
//MD 10.11.2011 Wenn/Dann Termin nicht automatisch setzen
//MD 15.11.2011 automatische AB
//ES 22.11.2011 abschlieЯen von PA-Nr.
//MD 24.11.2011 Kundenauftragsnummer merken
//MD 01.12.2011 verlдngerte Probenlagerzeit
//MD 12.12.2011 Bei Fix- Parametern nicht mehr fragen, falls aus einer Fix-Liste kein Parameter ausgewдhlt
//MD 28.12.2011 gemerkte Kundenauftragsnummer in Prüfsatz zurückspeichern
//MD 16.01.2012 Kundenauftragsnummer merken
//MD 23.01.2012 Keine Nachuntersuchung bei gesperrten Kunden
//MD 10.02.2012 Terminzeit nicht löschen
//MD 16.02.2012 Gemerkte Kundennummer beim "Job austragen wieder löschen"
//MD 27.02.2012 Spalte "aufgenommen am" und "aufgenommen von" sperren "vereinfachte Datumseingabe" eingebaut
//MD 23.05.2012 Bestimmungsgrenzen vorbelegen
//MD 03.08.2012 Parameter und Bestimmungsgrenzen auf die Termi- Auftragsbestдtigung
//MD 16.08.2012 Automatische AB wird an anderer Stelle gerufen
//MD 30.08.2012 PA abschlieЯen auf Button, Neue Spalte im Ergebnisgrid
//MD 27.09.2012 Mail Button eingefügt
//MD 05.10.2012 Doppelte Analysenart bei Nachuntersuchungen möglich
//MD 18.10.2012 FuerKunde- Eintrag geдndert
//MD 15.11.2012 Kundenauftragsnummer löschen
//MD 18.01.2013 Analysenummer und Text farbig hinterlegen, wenn Analyse per Unterauftrag vergeben wird
//MD 27.02.2013 Prüfberichtssprache setzen und in der Probe merken
//MD 04.06.2013 Prüfberichte auf anderen Kunden einzeln
//MD 05.06.2013 Bei Paketpreisen wird die Versionsnummer der Analysearten ignoriert
//MD 06.06.2013 Wenn Prüfauftrag für anderen Kunden, dann die achte Spalte ("Für Kunde") farbig markieren
//MD 13.06.2013 Druckkennzeichen für Proben- Papiere
//MD 27.09.2013 Kenzeichen "OnHold" und "Nachmuster" im Probendatensatz eingeführt
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//ES 04.01.2014 ErgebnisGrid OnDraw greift auf Array zu um Unterauftrдge zu entscheiden, beim Aufbau belegen
//XF 18.12.2014 Status «ERFASST» hat Vorrang von IN/AUS Labor Status
//KAF 18.06.2015 Daten aus den einzelnen - wrong place.
//KAF 22.06.2015 fix error 'Listenindex überschreitet das Maximum'
//KAF 25.06.2015 Checkbox for save XML-file.
//KAF 26.06.2015 String 'depending'
//KAF 10.07.2015 Is exist Bemerkung file - open it
//KAF 14.07.2015 Order WennDann changes after switch panels.
//KAF 04.09.2015 "Auftragsbestätigung / Order Confirmation", "Test Description" lost items.

unit Probe2a;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Menus,ImpExpUnilab,
  Typen, NetzIO,Sonstig,Calls,NeuFrage,DruFrage, CheckLst, Bemerkung, BemerkungText;

type
  TAvProbeEin = class(TForm)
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
    Label15: TLabel;
    Label16: TLabel;
    Charge2: TEdit;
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
    PBSprache: TRadioGroup;
    SBErzeugenButton: TButton;                                                  //MD 15.04.2013
    SBDruckenButton: TButton;                                                   //MD 15.04.2013
    SBPDFButton: TButton;                                                       //MD 15.04.2013
    SBBeurteilungButton: TButton;                                               //MD 13.06.2013
    pnlPGS: TPanel;                                                             //MD 13.06.2013
    pnlPA: TPanel;                                                              //MD 13.06.2013
    pnlLabel: TPanel;
    AlleProbenbegleitscheineeinesPA1: TMenuItem;
    btnPGSfPA: TButton;
    cbOnHold: TCheckBox;                                                        //MD 27.09.2013
    cbNachmuster: TCheckBox;
    TxtNrLabelDruck: TEdit;
    cbXml: TCheckBox;
    lblTatManuell: TLabel;
    EmailButton: TButton;
    procedure Load;
    procedure Einpacken(MitAnlegen:boolean);
    function  StrukturAuswahl : integer;
    //procedure SchwermetalleFragen(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:PruefType);
    procedure FixListeAbfrage(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:ProbenType; ULfd:integer);
    procedure Run(Pnr:integer; Dat:TTag; LfdNr:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure HardcopyClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure NameLabel0DblClick(Sender: TObject);
    procedure KundenEingabe(KuNr : integer);
    procedure EingangAmExit(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure Infoanzeigen1Click(Sender: TObject);
    procedure Aktualisieren1Click(Sender: TObject);
    procedure ErgebnisPopupPopup(Sender: TObject);
    procedure Vereinbarungen1Click(Sender: TObject);
    procedure BemerkungClick(Sender: TObject; create : boolean); //KAF 08.07.2015
    procedure Kundezuordnen1Click(Sender: TObject);
    procedure KuAuftragNrndern1Click(Sender: TObject);
    procedure KundeAendern1Click(Sender: TObject);
    procedure Kundenstammdaten1Click(Sender: TObject);
    procedure NameLabel0ContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure KundenAuftragsnummer1Click(Sender: TObject);
    procedure NuAm1DblClick(Sender: TObject);
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure LagerraumChange(Sender: TObject);
    procedure EtikettDruckenButtonClick(Sender: TObject);
    procedure IntTerminDatumExit(Sender: TObject);                    //MD 15.11.2011
    procedure SorteDblClick(Sender: TObject);
    procedure RightButtonClick(Sender: TObject);
    procedure StrukturLabelDblClick(Sender: TObject);
    procedure HerkunftslandExit(Sender: TObject);
    procedure Termindatumsetzen1Click(Sender: TObject);
    procedure btneMailClick(Sender: TObject);
//MD 15.04.2013 Beginn
    procedure SBErzeugenButtonClick(Sender: TObject);
    procedure SBDruckenButtonClick(Sender: TObject);
    procedure SBBeurteilungButtonClick(Sender: TObject);
    procedure Charge1Exit(Sender: TObject);
    procedure Charge2Exit(Sender: TObject);
    procedure AlleProbenbegleitscheineeinesPA1Click(Sender: TObject);
    procedure PBSpracheClick(Sender: TObject);
    procedure btnBemerkungClick(Sender: TObject);
//MD 15.04.2013 Ende

  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zдhler für Eingabe-Felder
    InArr : InArrType;
    snr   : integer;  // zum Laden und speichern
    MerkHint : TNotifyEvent;
    AktPnr : integer;
    AktDat : TTag;
    AktLfd : integer;
    MerkListboxNummern : TStringlist;
    MerkListboxUnterauftrag : TStringlist;
    LagerraumStl : TStringlist;
    Merk,Data : ProbenType;
    KuSatz : KundenType;
    PopUpKunr : integer;
    BelegeSorteNeu : boolean;
    MarkedPAs : array[1..MaxPruefAuftrag] of byte;                              //MD 15.04.2013
    MerkUnterauftrag : array [1..MaxPruefAuftrag] of byte;  // ES 03.01.2014
    ErgebnisGridCl: boolean;
    FprpMitStrukturAuswahl: Boolean;
    FprpUniLab: IUniLabImpExp;
    FprpApi: String;
    FprpMsgWin: THandle;
    function getUniLabModus: Boolean;
  public
    { Public-Deklarationen }
    MitNebenfenster : boolean;
    MerkVereinbarungHwnd : Hwnd;
    ParentHandle : Hwnd;
    TatManuell : String;
    property prpUniLabModus : Boolean read getUniLabModus;
    property prpUniLab : IUniLabImpExp read FprpUniLab write FprpUniLab;
    property prpApi : String read FprpApi;
    property prpMsgWin : THandle read FprpMsgWin write FprpMsgWin;
  end;

  //procedure logXFEmail(pWho:string);  // Das ist zum testen                   //XF 04.06.2014


implementation

uses Druck1, Funktion, Kunden2, Auswert, Combo, Match, Probe4, MemoText, GridEin, GridAusw,
     SelEin, TextEin, ProbeNU, scktcomp, InText, System.UITypes;

{$R *.DFM}

function GetAnalyseTermin(StartDat:TTag; Analyseart:integer) : TTag;
var j : integer;
    d : TTag;
    hAnSatz : AnalyseType;
begin
  d:=StartDat;
  if d=0 then d:=DatumVali(Datum);
  GetAnalyseart(Analyseart,hAnSatz);
  j:=5;   // Vorgabe: 5 Werktage
  if hAnSatz.DauerTage>0 then j:=hAnSatz.DauerTage;
  repeat
    d:=d+1;
    if DatumTest(DatumStri(d)) in [1..5] then j:=j-1;
  until j=0;
  Result:=d;
end;

procedure TAvProbeEin.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TAvProbeEin.Load;
var i,k,sn : integer;
    st : string;
    TeilAbschluss : boolean;
    Stl : TStringlist;
    Struktur : StrukturType;
    //PrSatz : PruefType;
    AnSatz : AnalyseType;
    ZuSatz : ZusatztextType;
    MitSatz : ZugriffType;
    function GiveNuLab(nr:integer):string;
    var i : integer;
        AnSatz : AnalyseType;
    begin
      Result:='';
      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
          then
            if Data.PruefAuftrag[i].NachuntersuchNr=nr
              then
                begin
                  GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                  if Length(Result)>0 then Result:=Result+', ';
                  Result:=Result+Strip(AnSatz.Oberbegriff);
                end;
    end;
begin
  LoadAvProbe(snr,Data);
//MD 15.04.2013 Beginn
  for I := 1 to MaxPruefAuftrag do MarkedPAs[i]:= 0;

//MD 15.04.2013 Ende
  // auspacken
  Produkt.Text:=Strip(Data.Produkt);
  Charge1.Text:=Strip(Data.Charge1);
  Charge2.Text:=Strip(Data.Charge2);
  EingangAm.Text:=DatumStri(Data.ProbenEingang);
  SuchIndexOfBoxInt(EingangPer,Data.EingangPer);
  GetZugriff(Data.ErfassKz,MitSatz);
  ErfassKuerzel.Text:=Stri(Data.ErfassKz)+' '+Strip(MitSatz.Kuerzel);
  SuchIndexOfBoxInt(Verpackung,Data.Verpackung);
  Anzahl.Text:=Strip(Data.Anzahl);
  if Data.Sicherung=0 then Data.Sicherung:=Fix.FixData.VorgabeSicherung;
  SuchIndexOfBoxInt(Sicherung,Data.Sicherung);
  Probenentnahme.Text:=Strip(Data.Probenentnahme);
  Siegelnummer.Text:=Strip(Data.Siegelnummer);
  Temperatur.Text:=Strip(Data.Temperatur);
  if Length(Temperatur.Text)=0 then Temperatur.Text:=Strip(Fix.FixData.VorgabeTemp);
  SuchIndexOfBoxInt(Lagerraum,Data.LagerraumKz);
  LagerraumChange(nil);
  st:=Strip(Data.HerkunftslandKz);
  if Length(st)=0
    then Herkunftsland.ItemIndex:=0
    else SuchIndexOfBoxStr(Herkunftsland,st);
  if Herkunftsland.ItemIndex<0
    then Herkunftsland.ItemIndex:=0;
  ProbLagerZeit.Text:=stri(Data.ProbLagerZeit);                                 //MD 01.12.2011
//MD 27.02.2013 Beginn
  if (PBSprache.ItemIndex = -1)
    then
      begin
        PBSprache.ItemIndex:= Data.PBSprache;
      end;
//MD 27.02.2013 Ende
//MD 13.06.2013 Beginn
  if (Data.DruckKz and 1) = 1 then pnlPGS.Color:= clgreen
                              else pnlPGS.Color:= clred;
  if (Data.DruckKz and 2) = 2 then pnlPA.Color:= clgreen
                              else pnlPA.Color:= clred;
  if (Data.DruckKz and 4) = 4 then pnlLabel.Color:= clgreen
                              else pnlLabel.Color:= clred;

//MD 13.06.2013 Ende
//MD 27.09.2013 Beginn
  if Data.OnHold = 1 then cbOnHold.Checked := true
                     else cbOnHold.Checked := false;

  if Data.Nachmuster = 1 then cbNachmuster.Checked := true
                         else cbNachmuster.Checked := false;
//MD 27.09.2013 Ende
  Sichtpruefung.Text:=Strip(Data.Sichtpruefung);
  if Length(Sichtpruefung.Text)=0 then Sichtpruefung.Text:=Strip(Fix.FixData.VorgabeSicht);
  IntTerminDatum.Text:=DatumStri(Data.TerminDat);
  IntTerminZeit.Text:=ZeitStri(Data.TerminZeit);
  IntFirma.Text:=Strip(Data.IntFirma);
  st:=Strip(Data.IntLandKz);
  if Length(st)=0
    then IntLand.ItemIndex:=0
    else SuchIndexOfBoxStr(IntLand,st);
  if IntLand.ItemIndex<0
    then IntLand.ItemIndex:=0;


  IntAenderGrund.Text:=Strip(Data.IntKopierGrund);

  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.Infos,Sizeof(Data.Infos),Stl);
  InfoMemo.Lines.Clear;
  InfoMemo.Lines.AddStrings(Stl);
  Stl.Free;
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.PaBemerkung,Sizeof(Data.PaBemerkung),Stl);
  PaBemerkung.Lines.Clear;
  PaBemerkung.Lines.AddStrings(Stl);
  Stl.Free;

  k:=0; // Gesamtergebnis neu aufbereiten, 4=nicht abschlieЯbar

  if true //Data.Gesamtergebnis=0
    then
      begin
        ErgLabel.Caption:=gx('2744:Status: offen');
        ErgLabel.ParentColor:=true;
        Data.Abgeschlossen:=0;   // kann niemals abgeschlossen sein ohne Ergebnis
      end;
  TeilAbschluss:=false;
  Produkt.ReadOnly:=TeilAbschluss;
  Charge1.ReadOnly:=TeilAbschluss;
  Charge2.ReadOnly:=TeilAbschluss;
  EingangAm.ReadOnly:=TeilAbschluss;
  EingangPer.Enabled:=not TeilAbschluss;
  //VerfallDatum.ReadOnly:=TeilAbschluss;
  Verpackung.Enabled:=not TeilAbschluss;
  Anzahl.ReadOnly:=TeilAbschluss;
  Sicherung.Enabled:=not TeilAbschluss;
  Probenentnahme.ReadOnly:=TeilAbschluss;
  Siegelnummer.ReadOnly:=TeilAbschluss;
  Temperatur.Enabled:=not TeilAbschluss;
  Herkunftsland.Enabled:=(not TeilAbschluss) or (Length(Data.HerkunftslandKz)=0);
  Sichtpruefung.ReadOnly:=TeilAbschluss;

  LoadStruktur(StrukturVz.ReadStr(Data.StrukturKey),Struktur);
  st:=Strip(Struktur.Kuerzel);
  StrukturLabel.Caption:=gx('2748:Bereich: ')+calls.GetStrukturString(Struktur)+' '+st;
  AbschlussLabel.Visible:=Data.Abgeschlossen>0; // in rot anzeigen
end;

procedure TAvProbeEin.Einpacken(MitAnlegen:boolean);
var i,j,k,m : integer;
    OhneSort : boolean;
    st : string;
    Stl : TStringlist;
    PrSatz : PruefType;
    AnSatz : AnalyseType;
    procedure SortWd;
    var i,j : integer;
        PiSatz : ProbenType;
        Stl : TStringlist;
    begin
      PiSatz:=Data;
      Stl:=TStringlist.Create;
      for i:=1 to 20 do
        if (Data.WennDannTab[i].WdGrp>0) and (Data.WennDannTab[i].Art>0)
          then Stl.Add(Rights('0'+Stri(Data.WennDannTab[i].WdGrp),2)+' '+Stri(i));
      for i:=1 to 20 do
        if (Data.WennDannTab[i].WdGrp=0) and (Data.WennDannTab[i].Art>0)
          then Stl.Add(Rights('0'+Stri(Data.WennDannTab[i].WdGrp),2)+' '+Stri(i));
      //Stl.Sort; //KAF 14.07.2015
      Clear(Data.WennDannTab,Sizeof(Data.WennDannTab));
      for i:=0 to Stl.Count-1 do
        begin
          j:=Vali(Copy(Stl[i],4,2));
          Data.WennDannTab[i+1]:=PiSatz.WennDannTab[j];
          {if j<>i+1
            then
              begin
                Data.WennDannTab[i+1]:=PiSatz.WennDannTab[j];
              end;}
        end;

      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].WennDannTabNr>0
          then
            for j:=0 to Stl.Count-1 do
            begin
              if Vali(Copy(Stl[j],4,2))=Data.PruefAuftrag[i].WennDannTabNr
                then
                  begin
                    Data.PruefAuftrag[i].WennDannTabNr:=j+1;  // neue Zuordnung an j.Stelle
                  end;
            end;


      Stl.Free;
    end;
    procedure SetNU(nr:integer; per,am,wer,Termin,Zeit:string);
    begin
      with Data.NachuntersuchTab[nr] do
        begin
          NachAm:=DatumVali(FormDatum(am));
          NachPer:=ValNr(per);
          NachWer:=ValNr(wer);
          TerminDat:=DatumVali(FormDatum(Termin));
          TerminZeit:=ZeitVali(Zeit);
        end;
    end;
    procedure SortLaborgruppen;
    var i,j : integer;
        Stl : TStringlist;
        hSatz : ProbenType;
    begin
      Stl:=TStringlist.Create;
      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
          then
            begin
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              Stl.Add(Rights('0'+Stri(AnSatz.LaborGruppe),2)+Stri(i));
            end;
      Stl.Sort;
      hSatz:=Data;
      for i:=1 to Stl.Count do
        begin
          j:=Vali(Copy(Stl[i-1],3,2));
          Data.PruefAuftrag[i]:=hSatz.PruefAuftrag[j];
        end;
      Stl.Free;
    end;
begin
  // einpacken

  Data.KundenNummer0:=AktPnr;
  Data.PiDat:=AktDat;
  Data.PiLfd:=AktLfd;
  Data.ProbenEingang:=DatumVali(FormDatum(EingangAm.Text));
  if Data.ErfassKz=0
    then                                // falls nicht belegt
      begin
        Data.ErfassKz:=Zugriff.Nummer;  // dann aktuell belegen
        if Zugriff.Nummer<0
          then Data.ErfassKz:=1;        // meine Anmeldung: einfach fest belegen
      end;
  SetStr(Produkt.Text,Data.Produkt,Sizeof(Data.Produkt));
  SetStr(Charge1.Text,Data.Charge1,Sizeof(Data.Charge1));
  SetStr(Charge2.Text,Data.Charge2,Sizeof(Data.Charge2));
  Data.EingangPer:=ValNr(EingangPer.Text);
  Data.Verpackung:=ValNr(Verpackung.Text);
  SetStr(Anzahl.Text,Data.Anzahl,Sizeof(Data.Anzahl));
  SetStr(Probenentnahme.Text,Data.Probenentnahme,Sizeof(Data.Probenentnahme));
  SetStr(Siegelnummer.Text,Data.Siegelnummer,Sizeof(Data.Siegelnummer));
  SetStr(Temperatur.Text,Data.Temperatur,Sizeof(Data.Temperatur));
  Data.Sicherung:=ValNr(Sicherung.Text);
  SetStr(SichtPruefung.Text,Data.SichtPruefung,Sizeof(Data.SichtPruefung));
  Data.LagerraumKz:=ValNr(Lagerraum.Text);
  Data.ProbLagerZeit := Vali(ProbLagerZeit.Text);                               //MD 01.12.2011
  Data.PBSprache:=PBSprache.ItemIndex; if (Data.PBSprache>2) then Data.PBSprache:=2;  //MD 27.02.2013
//MD 27.09.2013 Begin
  if cbOnHold.Checked then Data.Onhold := 1
                      else Data.Onhold := 0;
  if cbNachmuster.Checked then Data.Nachmuster := 1
                          else Data.Nachmuster := 0;
//MD 27.09.2013 Ende
  //Data.Herkunftsland:=ValNr(Herkunftsland.Text);
  st:=Strip(Herkunftsland.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if st='*'
    then  // ungültig, noch nicht ausgewдhlt
    else
      if Copy(st,1,1)='_'
      then st:='_'  // siehe Kunde
      else
      if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  SetStr(st,Data.HerkunftslandKz,Sizeof(Data.HerkunftslandKz));
  Data.TerminDat:=DatumVali(IntTerminDatum.Text);
  Data.TerminZeit:=ZeitVali(IntTerminZeit.Text);
  if (Data.TerminDat=0)
    then
      begin
        j:=5;  // 5 Werktage als Standard
        //if AnSatz.DauerTage>0 then j:=AnSatz.DauerTage;
        Data.TerminDat:=Data.PIDat;
        repeat
          Data.TerminDat:=Data.TerminDat+1;
          if DatumTest(DatumStri(Data.TerminDat)) in [1..5] then j:=j-1;
        until j=0;
      end;
  SetStr(IntFirma.Text,Data.IntFirma,Sizeof(Data.IntFirma));
  st:=Strip(IntLand.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if st='*'
    then  // ungültig, noch nicht ausgewдhlt
    else
      if Copy(st,1,1)='_'
      then st:='_'  // siehe Kunde
      else
        if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  SetStr(st,Data.IntLandKz,Sizeof(Data.IntLandKz)); // nur die Kennung speichern
  SetStr(IntAenderGrund.Text,Data.IntKopierGrund,Sizeof(Data.IntKopierGrund));

  for i:=1 to 20 do
    begin
      Data.WennDannTab[i].WdGrp:=ValNr(WDGrid.Cells[1,i]);
      Data.WennDannTab[i].Art:=ValNr(WDGrid.Cells[2,i]);
      Data.WennDannTab[i].WdDat:=DatumVali(FormDatum(WDGrid.Cells[3,i]));
      Data.WennDannTab[i].WdWer:=ValNr(WDGrid.Cells[4,i]);
      Data.WennDannTab[i].TerminDat:=DatumVali(FormDatum(WDGrid.Cells[5,i]));
      Data.WennDannTab[i].TerminZeit:=ZeitVali(WDGrid.Cells[6,i]);
    end;

  Stl:=TStringlist.Create;
  Stl.AddStrings(InfoMemo.Lines);
  SetStlToBuffer(Data.Infos,Sizeof(Data.Infos),Stl);
  Stl.Free;
  Stl:=TStringlist.Create;
  Stl.AddStrings(PaBemerkung.Lines);
  SetStlToBuffer(Data.PaBemerkung,Sizeof(Data.PaBemerkung),Stl);
  Stl.Free;
  OhneSort:=false;
  if MitAnlegen
   then
    begin
      MitAnlegen:=false;
      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
          then
            begin
              if (Data.PruefAuftrag[i].PaNr>0) or
                 (Data.PruefAuftrag[i].PBDat>0) or
                 (Data.PruefAuftrag[i].Status in [1,2])
                then OhneSort:=true;    // es gibt mind. einen Posten, der nicht verschoben werden darf
              if (PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i))=0)
                then MitAnlegen:=true  // mind. einen Datensatz richtig anlegen
                else OhneSort:=true;   // 22.06.2011 Datensatz ex. bereits, nicht nochmals sortieren
            end;
    end;
  if MitAnlegen=false
    then
      begin
        SortWd;
        exit;          // war bereits einmal ausgewertet worden zuAnfang
      end;
  if CheckZugriff(62)=false
    then
      begin
        //ZurInfo('Zum Speichern der Probendaten haben Sie keine Berechtigung.');
        //Load;  // alles unverдndert wiederherstellen
        exit;
      end;

  // nun sind alle angekreuzten Analysen als Auftrag vorhanden
  // sortieren nach Laborgruppen ab 13.04.05
  if OhneSort=false
    then SortLaborgruppen;
end;

procedure TAvProbeEin.FixListeAbfrage(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:ProbenType; ULfd:integer);
var sn:integer;
    st : string;
    PrSatz : PruefType;
begin
  st:=calls.GetPruefKey(PSatz.PiDat,PSatz.PiLfd,ULfd);
  sn:=PruefVz.ReadStr(st);
  if NetLock(fPruef,sn,NetJobNr)
    then
      begin
        fSeek(fPruef,sn);
        fRead(fPruef,PrSatz);
        if PrSatz.Status in [0]
          then
            begin
              SchwermetalleFragen(WerteDatei,AnSatz,PrSatz,nil);
              //Grundsдtzlich für alle Parameter die Bereichsgrenzen neu laden
              GetBestGrenzen(Ansatz.Nummer,PrSatz,True);
              fSeek(fPruef,sn);
              fWrite(fPruef,PrSatz);
            end
          else ZurInfo(gx('2752:Diese Analyse ist bereits abgeschlossen.'));
        NetUnLock(fPruef,sn,NetJobNr)
      end;
end;

procedure TAvProbeEin.JobEintragen(Sender: TObject);
begin
  //{$I *.txt}
  MerkHint:=Application.OnHint;
  MerkListboxNummern:=nil;
  MerkListboxUnterauftrag:=nil;
  LagerraumStl:=nil;
  MerkVereinbarungHwnd:=0;
  ParentHandle:=0;
  MitNebenfenster:= not prpUniLabModus;
  BelegeSorteNeu:=true;
  NetJobNr:=AddJob(self,gx('2756:Erfassung eines Probeneingangs'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Probe2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('2757:Job ')+stri(NetJobNr);

end;

procedure TAvProbeEin.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  if MerkVereinbarungHwnd<>0
    then PostMessage(MerkVereinbarungHwnd,WM_USER+1,11,0);
  if MerkListboxNummern<>nil then MerkListboxNummern.Free;
  if MerkListboxUnterauftrag<>nil then MerkListboxUnterauftrag.Free;
  if LagerraumStl<>nil then LagerraumStl.Free;
  MerkScreenPosition(self,WFix.Probe2Koord);
  Application.OnHint:=nil; //MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
  Main.gKundenauftrag:='';
                                                   //MD 16.02.2012 Kundenazftragsnummer austragen
  BemerkungTextForm.Close;
end;

procedure TAvProbeEin.SaveButtonClick(Sender: TObject);
var i,j,k,sn,fl : integer;
    b : boolean;
    st: string;
    Stl : TStringlist;
    PSatz : PruefType;
    AnSatz : AnalyseType;
begin
  if Sender=nil
    then Einpacken(false)
    else Einpacken(true);
  if CheckZugriff(62)=false
    then
      begin
        if StrCmp(Data,Merk,Sizeof(Merk))<>0
          then ZurInfo(gx('2758:Zum Speichern der Probendaten haben Sie keine Berechtigung.'));
        Load;
        Merk:=Data;
        exit;
      end;
  SaveAvProbe(snr,Data);
  if prpUniLabModus then
  begin
    FprpApi := GetPiKey(Data.PIDat,Data.PILfd);
    PostMessage(prpMsgWin, cDataSend,Integer(Pointer(FprpApi)),0);
    Application.ProcessMessages;
  end;
  Merk:=Data;       // gespeicherten Zustand merken
  Load;
end;

//MD 15.04.2013 Beginn
procedure TAvProbeEin.SBBeurteilungButtonClick(Sender: TObject);
var InFeld : TInputTextfeld;
    Stl : TStringlist;
begin
  Stl:=TStringlist.Create;
  Application.CreateForm(TInputTextfeld,InFeld);
  InFeld.SetGroesse(500,150,gx('5701:Beurteilung für Sammelprüfbericht'),gx('5702:Tragen Sie hier die Beurteilung ein (max. 200 Zeichen):'));
  GetStlFromBuffer(Data.SPB_Beurteilung,Sizeof(Data.SPB_Beurteilung),Stl);
  InFeld.Memo1.Lines.Clear;
  InFeld.Memo1.Lines.AddStrings(Stl);
  InFeld.Memo1.MaxLength:=Sizeof(Data.SPB_Beurteilung);
  Stl.Free;
  InFeld.ActiveControl:=InFeld.Memo1;
  InFeld.ShowModal;
  if InFeld.EndeCode=0
    then
    if True                                                                     //CheckZugriff(112)  ggf. nur mit Legitimation
     then
      begin
        //LoadAll;
        Stl:=TStringlist.Create;
        Stl.AddStrings(InFeld.Memo1.Lines);
        SetStlToBuffer(Data.SPB_Beurteilung,Sizeof(Data.SPB_Beurteilung),Stl);
        Stl.Free;
      end;
  InFeld.Free;
  if Data.Abgeschlossen = 1
    then
      begin
        SNr:= ArProbPiVz.ReadStr(GetPiKey(Data.PiDat,Data.PiLfd));
        SaveArProbe(SNR, Data)
      end
    Else
      Begin
        SNr:= ProbPiVz.ReadStr(GetPiKey(Data.PiDat,Data.PiLfd));
        SaveAvProbe(SNr, Data);
      End;
end;

procedure TAvProbeEin.SBDruckenButtonClick(Sender: TObject);
var PrNr,k : integer;
    MultiKunde : boolean;
    st : string;
    Drucker,Drucker4 : TDru;
    procedure Dr4;
    var st,sh : string;
    begin
      if Drucker4.PrintPageNr>0
            then
              begin
                GetDir(0,st);
                sh:=Strip(Wfix.eMailVerzeichnis);
                if Length(sh)>0
                  then SetCurrentDir(sh);    // auf EMail-Verzeichnis setzen
                SetPrinterNr(4);    // nun auf PDF-Drucker einstellen
                //Drucker4.Preview;          // PDF als Test vorher anzeigen
                Drucker4.Print;              // PDF direkt schreiben
                GetDir(0,sh);                // wird evtl. umgeschaltet
                if Copy(st,1,2)<>Copy(sh,1,2)
                  then Chdir(Copy(st,1,2));
                if st<>sh
                  then ChDir(st);            // zurückschalten
                GetDir(0,sh);
                if sh<>st
                  then SetCurrentDir(st); // nochmals als Notbremse mit anderem Befehl
              end
            else Drucker4.NoPrint;
    end;
begin
  PrNr:=2;
//  if Sender=SBDruckenButton then PrNr:=4;    // unter PI abspeichern
  if Sender=SBPdfButton then PrNr:=4;  // unter PB abspeichern

  MultiKunde:=(Data.KundenNummer1<>0) or (Data.KundenNummer2<>0);
  Drucker:=nil;   // für Ausdrucke
  Drucker4:=nil;
  if PrNr=2
    then
      begin
        Drucker:=TDru.Create(Main.CurrentConString);
        Drucker.Reset($12); // mit PB und evtl. archiviert
        Drucker.Titel:=gx('2823:Prüfberichte')
      end;
    k:=Vali(Inputbox(GX('5716:PB auf einen anderen Kunden drucken'),gx('5717:Kundennummer (0= Kein anderer Kunde)'),'0'));
    Drucker4:=nil;  // für Fax+PDF
    case PrNr of
      4 : begin
           Drucker4:=TDru.Create(Main.CurrentConString);      // Fax und PDF
           if MultiKunde then st:=Stri(k+1) else st:='';
           Drucker4.Reset(4);
           Drucker4.Titel:=cxAPI+GetPiKey(Data.PiDat,Data.PiLfd)+st;
          end;
      2 : ; // kein PDF-Druck wдhrend des Druckens
      5 : ; // keinen Drucker anlegen für PB-PDF
    end;
    if Drucker4<>nil
      then DruckeSammelPruefBericht(true,k,Data,Drucker4); // als PDF
    if Drucker<>nil
      then DruckeSammelPruefBericht(false,k,Data,Drucker);
    if Drucker4<>nil
      then
        begin
          Dr4;
          Drucker4.Free;
          Drucker4:=nil;               // freigeben, um gleich neu zu drucken
        end;
  if Drucker<>nil
    then
      begin
        if Drucker.PrintPageNr=0
         then begin Drucker.NoPrint; ZurInfo(gx('2825:Es ist nichts zu drucken.')); end
         else
          begin
            SetPrinterNr(2);     // nun auf normalen Drucker umschalten
            Drucker.Preview;
          end;
        Drucker.Free;
      end;
  Load;   // zeigt alles neu an
end;


procedure TAvProbeEin.SBErzeugenButtonClick(Sender: TObject);
Var I, PACount, PA, control, SNr: Integer;
    Stl: TstringList;

begin
//Sind Prüfauftrдge selectiert?
  PACount:= 0;
  PA:= 0;
  for I := 1 to Maxpruefauftrag do
    begin
      if MarkedPAs[I] = 1 then PACount:= PACount + 1;
      if Data.PruefAuftrag[I].Art > 0 then PA:= PA + 1;
    end;
  if (PACount < 2) or (PA < 2) then exit;

  //Sollen selektierte PAs zu SB zusammengefasst werden?
  WinClr(gx('5699:Sammelprüfberichtsversion neu anlegen'));
  WinSet(gx('5700:Sollen selektierte PAs zu SB zusammengefasst werden ?'));
  WinShowIcon(3,3,control);
  if control=0
    then
      Begin
//Version hochzдhlen
        Stl:= TstringList.Create;
        Data.SPBVers:= Data.SPBVers + 1;
        Clear(Data.SPB_PAs,SizeOf(data.SPB_PAs));
        Data.Spb_Dat:=DatumVali(Datum);
//Selektrion speichern
        for I := 1 to MaxPruefAuftrag do
          Begin
            if MarkedPAs[i]=1
              then Stl.Add(Stri(I));
          End;
        SetStlToBuffer(Data.SPB_PAs,SizeOf(Data.SPB_PAs),Stl);
        if Data.Abgeschlossen = 1
          then
            begin
              SNr:= ArProbPiVz.ReadStr(GetPiKey(Data.PiDat,Data.PiLfd));
              SaveArProbe(SNR, Data)
            end
          Else
            Begin
              SNr:= ProbPiVz.ReadStr(GetPiKey(Data.PiDat,Data.PiLfd));
              SaveAvProbe(SNr, Data);
            End;
        Stl.Free;
      End;
end;

//MD 25.04.2013 Ende

procedure TAvProbeEin.Abbruch(Sender: TObject);
var j,sn,control : integer;
begin
  if Sender<>nil
   then
   begin
    if CheckZugriff(62)=false
      then Load
      else Einpacken(false);

    if StrCmp(Data,Merk,Sizeof(Merk))<>0
     then
      begin
        WinClr(gx('2764:Дnderungen verwerfen ?'));
        WinSet(gx('2765:Sie haben Дnderungen im Datensatz vorgenommen.'));
        WinSet(gx('2766:Sollen diese verworfen werden ?'));
        WinShowIcon(3,3,control);
        if control<>0 then exit;
      end;
   end;
  if Length(Strip(Merk.Produkt))=0
    then
      begin
        WinClr(gx('2767:Leeren Datensatz entfernen?'));
        WinSet(sx1(gx('2768:Der Datensatz %1 ist leer.'),cxAPI+GetPiKey(Merk.PiDat,Merk.PiLfd)));
        WinSet(gx('2770:Soll er wieder gelöscht werden ?'));
        WinShowIcon(1,3,control);
        if control=0
          then
            begin
              AvProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer0,Merk.PiDat,Merk.PiLfd),snr);
              if Merk.KundenNummer1>0
                then AvProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer1,Merk.PiDat,Merk.PiLfd),snr);
              if Merk.KundenNummer2>0
                then AvProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer2,Merk.PiDat,Merk.PiLfd),snr);
              ProbPiVz.DeleteStr(GetPiKey(Merk.PiDat,Merk.PiLfd),snr);
              DeleteDatenSatz(fProben,snr);
              for j:=1 to MaxPruefAuftrag do
                if Merk.PruefAuftrag[j].Art>0
                  then
                    begin
                      sn:=PruefVZ.ReadStr(GetPruefKey(Merk.PiDat,Merk.PiLfd,j));
                      if sn>0
                        then
                          begin
                            DeleteDatenSatz(fPruef,sn);
                            PruefVZ.DeleteStr(GetPruefKey(Merk.PiDat,Merk.PiLfd,j),sn);
                          end;
                    end;
              Produkt.Text:='';
            end;
      end;
  StatusZeile.Panels.Items[0].Text:='';
  NetUnLock(fProben,snr,NetJobNr);
  Close;
end;

procedure TAvProbeEin.Fertig(Sender: TObject);
var i,j,k : integer;
    st : string;
begin
  SaveButtonClick(Sender);   // speichert und legt Prüfdatensдtze an
  Merk:=Data;
  if not prpUniLabModus then
  begin
    st:=Herkunftsland.Text;
    i:=Pos(' ',st);
    if i>0 then Delete(st,i,255);
    if Copy(st,1,1)<>'_'
     then
       if (Length(st)=0) or (Length(st)>3) or (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z')
         then
           begin
             try
               PageControl1.ActivePageIndex:=0;
               ActiveControl:=Herkunftsland;
             except
             end;
             exit;
           end;
    k:=0;
    for i:=1 to MaxPruefAuftrag do
      if Data.PruefAuftrag[i].Art>0
        then
          for j:=i+1 to MaxPruefAuftrag do
            if Data.PruefAuftrag[j].Art=Data.PruefAuftrag[i].Art then k:=j;
    if k>0 then exit;
  end;
  Abbruch(nil);
  //NetUnlock(fProben,snr,NetJobNr);
  //Close;
//MD 15.11.2011 Beginn
//MD 16.08.2012 Auskommentiert, weil Aufruf "halbautomatisch erfolgen soll
{  if Main.NeueProbe
    then
      begin
        AuftragsbestaetigungPDFStill(Self);
//        zurinfo('Hier bin ich');
        Main.NeueProbe := false;
      end;}
//MD 16.08.2012 Ende
//MD 15.11.2011 Ende
//
//XF 04.06.2014 --> Das ist nur ein Test
//  st := Stri(Data.KundenNummer0);
//  logXFEmail(st);
//XF 04.06.2014 Ende
//
  Main.gKundenauftrag :='';                                                     //MD 24.11.2011
end;


//
//XF 04.06.2014 --> Das ist nur ein Test
//procedure logXFEmail(pWho:string);
//var
//  Stl : TStringlist;
//  Handle: THandle;
//  Len: LongInt;
//  Title: string;
//  EmailFileName: string;
//  fh: integer;
//begin
//  EmailFileName := NormDirVz+'MAIL_SENDER\PNDEMAIL'+pWho+'.TXT';
//  if FileExists(EmailFileName)=false
//    then begin
//      fh:= FileCreate(EmailFileName);
//      fileclose(fh);
//    end;
//  Handle := GetForegroundWindow;
//  if Handle <> 0 then
//  begin
//    Len := GetWindowTextLength(Handle) + 1;
//    SetLength(Title, Len);
//    GetWindowText(Handle, PChar(Title), Len);
//    pWho := CONCAT('<TIME>', DateToStr(Now), ':', TimeToStr(Now),'</TIME>'
//                  ,'<CLIENT>', pWho, '</CLIENT>'
//                  ,'<PI>', COPY(TrimRight(Title), 1, 12) , '</PI>');
//  end;
//  Stl:=TStringlist.Create;
//  Stl.Loadfromfile(EmailFileName);
//  Stl.Append(pWho);
//  Stl.SaveToFile(EmailFileName);
//  Stl.Free;
//end;
//XF 04.06.2014 Ende
//



function TAvProbeEin.StrukturAuswahl : integer;
var Match : TMatchAuswahl;
begin
  Application.CreateForm(TMatchAuswahl,Match);
  Match.Init(14,0);
  Match.ShowModal;
  if Match.SuchNummer>0
    then Result:=Match.SuchNummer
    else Result:=0;
  Match.Free;
end;

procedure TAvProbeEin.Run(Pnr:integer; Dat:TTag; LfdNr:integer);
var i,j : integer;
    st : string;
    //AnSatz : AnalyseType;
    Struktur : StrukturType;
    Stl : TStringlist;
begin
  AktPnr:=Pnr;
  AktDat:=Dat;
  AktLfd:=LfdNr;
  PopupKunr:=0;                   //15.07.2011 Fehlerhafter Aufruf der Inputbox beim Blдttern verhindern
  LoadKunde(KundenNrVz.ReadInt(AktPnr),KuSatz);
  if KuSatz.Deaktiviert=1         // erweitert am 2.9.06
    then
      begin
        WinClr(gx('2771:Probe für deaktivierten Kunden'));
        WinSet(gx('2772:Der Kunde ')+Strip(KuSatz.KKuerzel)+gx('2773: ist z.Zt. deaktiviert.'));
        WinSet(gx('2774:Soll er wieder aktiviert werden?'));
        WinShowIcon(1,3,i);
        if i=0
          then
            begin
              i:=KundenNrVz.ReadInt(AktPnr);
              LoadKunde(i,KuSatz);
              KuSatz.Deaktiviert:=0;
              SaveKunde(i,KuSatz);
            end;
      end;
  Caption:=cxAPI+GetPiKey(AktDat,AktLfd)+gx('2775: von ')+Strip(KuSatz.KKuerzel);
  NameLabel0.Caption:=gx('2776:Kunde: ')+Stri(AktPnr)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
  DatumLabel.Caption:=gx('2777:Datum : ')+DatumStri(AktDat);
  snr:=AvProbenVz.ReadStr(GetProbenKey(AktPnr,AktDat,AktLfd));
  if snr=0
    then
      begin
        if CheckZugriff(65)=false then begin Close; exit; end;
        InsertDatenSatz(fProben,AktPnr,snr);
        AvProbenVz.InsertStr(GetProbenKey(AktPnr,AktDat,AktLfd),snr);  // hier nur 1.Kunde
        ProbPiVz.InsertStr(GetPiKey(AktDat,AktLfd),snr);
        Clear(Data,Sizeof(Data));
        Data.KundenNummer0:=AktPnr;
        Data.PIDat:=AktDat;
        Data.PILfd:=AktLfd;
        Data.PBSprache:= 2;//KuSatz.Sprache;                                         //MD 27.02.2013
        SaveAvProbe(snr,Data);
      end;

  //snr:=AvProbenVz.ReadStr(GetProbenKey(AktPnr,AktDat,AktLfd)); nicht nochmal neu
  if snr=0 then begin Close; exit; end; // Zugriff geht nicht oder sonstwas
  if NetLock(fProben,snr,NetJobNr)=false
    then   // nur bei offenen PIs sperren
      begin
        Close;
        exit;      // keine Korrektur möglich wegen Netzwerksperre
      end;

  LoadAvProbe(snr,Data);
  if (Valr(Data.StrukturKey)=0)    // fraglich, muss nicht unbedingt hier schon feststehen !
    then
      begin
        if not prpUniLabModus then
        begin
          i:=StrukturAuswahl;
          LoadStruktur(i,Struktur);
          Data.StrukturKey:=Struktur.Kennung;
        end;
        data.PBSprache:= 2; //KuSatz.Sprache; //Zur Sicherheit                        //MD 27.02.2013
        SaveAvProbe(snr,Data);

        {if Valr(Data.StrukturKey)=0  // ohne Struktur wird der Datensatz gelöscht
          then
            begin
              AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd),snr);
              if Data.KundenNummer1>0
                then AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1,Data.PiDat,Data.PiLfd),snr);
              if Data.KundenNummer2>0
                then AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2,Data.PiDat,Data.PiLfd),snr);
              ProbPiVz.DeleteStr(GetPiKey(Data.PiDat,Data.PiLfd),snr);
              DeleteDatenSatz(fProben,snr);
              StatusZeile.Panels.Items[0].Text:='';
              NetUnLock(fProben,snr,NetJobNr);
              Close;
              exit;
            end; }
      end;

  Clear(MerkUnterauftrag,Sizeof(MerkUnterauftrag));
  MerkListboxNummern:=TStringlist.Create;
  MerkListboxUnterauftrag:=TStringlist.Create;
  Stl:=TStringList.Create;
  calls.GetZusatzStl(izuHerkunftsland,Stl, True);  // Land
  Herkunftsland.Items.Clear;
  Herkunftsland.Items.Add(gx('2778:- undefiniert -'));
  Herkunftsland.Items.Add('_ '+gx('2779:siehe Kunde'));
  for i:=0 to Stl.Count-1 do
    begin
      st:=Stl[i];
      j:=Pos('=',st);
      if j>0 then Delete(st,1,j); // Ziffer wegnehmen
      j:=Pos('|',st);
      if j>0
        then
          begin
            st:=Strip(Copy(st,j+1,5))+'  '+Strip(Copy(st,1,j-1));
            Herkunftsland.Items.Add(st);
          end;
    end;
  IntLand.Items.Clear;
  IntLand.Items.AddStrings(Herkunftsland.Items);
  LagerraumStl:=TStringlist.Create;
  GetZusatzStl(izuLagerraum,LagerraumStl,True);
  Lagerraum.Items.Clear;
  Lagerraum.Items.Add('');
  for i:=0 to LagerraumStl.Count-1 do
    begin
      st:=LagerraumStl[i];
      st:=GetStringAbschnitt(st,0);
      if Length(st)>0
        then
          begin
            Lagerraum.Items.Add(st);
          end;
    end;
  GetZusatzStl(izuVerpackung,Stl, True); // Verpackung
  Verpackung.Items.Clear;
  Verpackung.Items.Add('');
  Verpackung.Items.AddStrings(Stl);
  GetZusatzStl(izuSicherung,Stl, True); // VerschlussSicherung
  Sicherung.Items.Clear;
  Sicherung.Items.Add('');
  Sicherung.Items.AddStrings(Stl);
  GetZusatzStl(izuTransporteur,Stl, True); // Transporteure
  EingangPer.Items.Clear;
  EingangPer.Items.Add('');
  EingangPer.Items.AddStrings(Stl);

  NuGrid.RowCount:=11;
  NuGrid.ColCount:=6;
  NuGrid.ColWidths[0]:=25;
  NuGrid.ColWidths[1]:=140;
  NuGrid.ColWidths[2]:=120;
  NuGrid.ColWidths[3]:=120;
  NuGrid.ColWidths[4]:=71;
  NuGrid.ColWidths[5]:=42;
  NuGrid.Cells[0,0]:=gx('2780:lfd.');
  //NuGrid.Cells[1,0]:=gx('2781:Analyse');
  NuGrid.Cells[1,0]:=gx('2782:angefordert');
  NuGrid.Cells[2,0]:=gx('2783:aufgenommen am');
  NuGrid.Cells[3,0]:=gx('2784:aufgenommen von');
  NuGrid.Cells[4,0]:=gx('2785:Termin');
  NuGrid.Cells[5,0]:=gx('2786:Zeit');

  WdGrid.RowCount:=21;
  WdGrid.ColCount:=7;
  WdGrid.ColWidths[0]:=19;
  WdGrid.ColWidths[1]:=40;
  WdGrid.ColWidths[2]:=182;
  WdGrid.ColWidths[3]:=90;
  WdGrid.ColWidths[4]:=98;
  WdGrid.ColWidths[5]:=61;
  WdGrid.ColWidths[6]:=42;
  WdGrid.Cells[0,0]:=gx('2787:lfd.');
  WdGrid.Cells[1,0]:=gx('2788:Gruppe');
  WdGrid.Cells[2,0]:=gx('2789:Analysenart');
  WdGrid.Cells[3,0]:=gx('2790:aufgenommen am');
  WdGrid.Cells[4,0]:=gx('2791:aufgenommen von');
  WdGrid.Cells[5,0]:=gx('2792:Termin');
  WdGrid.Cells[6,0]:=gx('2793:Zeit');

  ErgebnisGrid.ColCount:=13;
  ErgebnisGrid.ColWidths[0]:=18;
  ErgebnisGrid.ColWidths[1]:=63;
  ErgebnisGrid.ColWidths[2]:=120;
  ErgebnisGrid.ColWidths[3]:=40;
  ErgebnisGrid.ColWidths[4]:=40;
  ErgebnisGrid.ColWidths[5]:=78;
  ErgebnisGrid.ColWidths[6]:=23;                                                //MD 30.08.2012
  ErgebnisGrid.ColWidths[7]:=42;
  ErgebnisGrid.ColWidths[8]:=20;
  ErgebnisGrid.ColWidths[9]:=67+20+30;
  ErgebnisGrid.ColWidths[10]:=29;
  ErgebnisGrid.ColWidths[11]:=21;
  ErgebnisGrid.ColWidths[12]:=23;

  ErgebnisGrid.Cells[1,0]:=gx('5425:Code');
  ErgebnisGrid.Cells[2,0]:=gx('2794:Analyse');
  ErgebnisGrid.Cells[3,0]:=gx('2795:Status');
  ErgebnisGrid.Cells[4,0]:=gx('2796:Ergebnis');
  ErgebnisGrid.Cells[5,0]:=gx('2797:Termin');
  ErgebnisGrid.Cells[6,0]:=gx('5664:AB');                                       //MD 30.08.2012
  ErgebnisGrid.Cells[7,0]:=gx('2798:PA-Nr.');
  ErgebnisGrid.Cells[8,0]:=gx('2799:Ku');
  ErgebnisGrid.Cells[9,0]:=gx('2800:Ku-Auftr.-Nr');
  ErgebnisGrid.Cells[10,0]:=gx('2801:Korr.');
  ErgebnisGrid.Cells[11,0]:=gx('2802:NU');
  ErgebnisGrid.Cells[12,0]:=gx('2803:WD');

  Stl.Clear;
  //calls.GetZugriffKuerzelStl(Stl);

  GetStlFromBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
  if Stl.Count=0
    then
      begin
        Vereinbarungen1.Enabled:=false;
        Vereinbarungen2.Enabled:=false;
      end
    else
      if (Data.PruefAuftrag[1].Art=0) and MitNebenfenster
        then
        begin
          Vereinbarungen1Click(nil);
          //BemerkungClick(nil); //KAF 08.07.2015
        end;


  Stl.Free;

  MaxIn:=0;
  SetFeld(Produkt,-1,0);
  SetFeld(Charge1,-1,0);
  SetFeld(Charge2,-1,0);
  SetFeld(EingangAm,0,0);
  SetFeld(EingangPer,0,0);
  SetFeld(IntTerminDatum,0,4);
  SetFeld(IntTerminZeit,0,6);
  SetFeld(Herkunftsland,0,0);
  SetFeld(Verpackung,0,0);
  SetFeld(Anzahl,0,0);
  SetFeld(Sicherung,0,0);
  SetFeld(IntFirma,0,0);
  SetFeld(IntLand,0,0);
  SetFeld(Sichtpruefung,0,0);
  SetFeld(Siegelnummer,0,0);
  SetFeld(Probenentnahme,0,0);
  SetFeld(Lagerraum,0,0);
  SetFeld(Temperatur,0,0);

 {SetFeld(NuAm1    ,3,4);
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
  //SetFeld(NuGrid   ,1,9);  // 9=Grid ohne Дndern
  //SetFeld(WdGrid   ,2,7);  // 7=mit Дndern im Grid

  //SetFeld(IntAenderGrund,3,0);
  //SetFeld(ErgebnisGrid,4,9);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=Produkt;
  PageControl1.ActivePageIndex:=0;

  StatusZeile.Panels.Items[1].Text:='';

  Load;
  Merk:=Data;
  KundeAendern1Click(nil);
  j:=0;
  for i:=1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art>0 then begin j:=i; break; end;
  if j>0
    then
      begin
        PageControl1.ActivePage:=TabErgebnis;  // es gibt ein Ergebnis
        ActiveControl:=ErgebnisGrid;
        ErgebnisGrid.Row:=1;
        for i:=1 to MaxPruefAuftrag do
          if Data.PruefAuftrag[i].Art>0 then ErgebnisGrid.Row:=i;
      end;
//MD 23.08.2012 Für neues Recht "77=Bestimmte Felder im Probeneingang editieren" Felder auf "ReadOnly" setzen
//Zusдtzlich muss das Recht 62=Eine Probe дndern vergeben sein
  if false
  then  // nicht bei Probenvorerfassung, ausgeblendet 09.01.2016 ES
  if CheckZugriff(77)
    then
      Begin
        EingangPer.Enabled:= False;
        Verpackung.Enabled:= False;
        //ErgebnisGrid.Enabled:= False;
        Sicherung.Enabled:= False;
        Lagerraum.Enabled:= False;
        Herkunftsland.Enabled:= False;
        IntLand.Enabled:= False;
        NuGrid.Enabled:= False;
        WdGrid.Enabled:= False;

        Anzahl.ReadOnly:= True;
        Charge1.ReadOnly:= True;
        Charge2.ReadOnly:= True;
        EingangAm.ReadOnly:= True;
        ErfassKuerzel.ReadOnly:= True;
        InfoMemo.ReadOnly:= True;
        IntAenderGrund.ReadOnly:= True;
        IntFirma.ReadOnly:= True;
        IntTerminDatum.ReadOnly:= True;
        IntTerminZeit.ReadOnly:= True;
        Probenentnahme.ReadOnly:= True;
        PaBemerkung.ReadOnly:= False;             //MD 23.08.2012 Als erstes nur dieses Feld editieren
        Produkt.ReadOnly:= True;
        ProbLagerZeit.ReadOnly:= True;
        Sichtpruefung.ReadOnly:= True;
        Siegelnummer.ReadOnly:= True;
        Temperatur.ReadOnly:= True;
      End;
//MD 23.08.2012 Ende
  BemerkungClick(nil, false); //KAF 08.07.2015
  if not prpUniLabModus then
    Show;
end;
//MD 07.05.2013 Beginn
procedure TAvProbeEin.Charge1Exit(Sender: TObject);
begin
if GetArialTextLen(36,1,0,0,charge1.Text)>4.7 then                              //4.7 zoll ist der minimal verfügbar Platz auf dem Prüfbericht
  begin
    zurinfo(gx('5703:Der eingegebene Text für Probenbezeichnung 1 ist zu lang! Bitte дndern.'));
  end;
end;

procedure TAvProbeEin.Charge2Exit(Sender: TObject);
begin
if GetArialTextLen(36,1,0,0,charge2.Text)>4.7 then                              //4.7 zoll ist der minimal verfügbar Platz auf dem Prüfbericht
  begin
    zurinfo(gx('5704:Der eingegebene Text für Probenbezeichnung 2 ist zu lang! Bitte дndern.'));
  end;
end;
//MD 07.05.2013 Ende


procedure TAvProbeEin.Checkinput(Sender: TObject; Control:integer);
var i,k,AktIn : integer;
    st, St1 : astring;
    AnSatz : AnalyseType;
    MitSatz : ZugriffType;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if Sender=InfoMemo then exit;
          if Sender=PaBemerkung then exit;
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=SaveButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1;
    3 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn+1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn>MaxIn);
          if AktIn>MaxIn then AktIn:=1;
        end;
    9 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn-1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn<=1);
          if AktIn=1 then AktIn:=MaxIn-1;
        end;
    1 : if OkButton.Enabled then AktIn:=MaxIn-2 else AktIn:=MaxIn-1;
    7 : AktIn:=1;
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
    208 : begin
          end;
  end;
  if AktIn=0 then exit;
  if InArr[AktIn].PageIndex>=0
    then PageControl1.ActivePageIndex:=InArr[AktIn].PageIndex;
  try
    while (InArr[AktIn].Sender as TWinControl).Enabled=false do AktIn:=AktIn+1;
    ActiveControl:=InArr[AktIn].Sender;
  except
  end;
end;

procedure TAvProbeEin.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TAvProbeEin.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if (control=11) and ((Sender=WdGrid) or (Sender=NuGrid)) then control:=0;
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TAvProbeEin.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TAvProbeEin.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TAvProbeEin.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('2804:Erfassung der Probe ')+cxAPI+GetPiKey(AktDat,AktLfd));
  if PageControl1.ActivePage=TabErgebnis then Load;
end;

procedure TAvProbeEin.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
end;


function TAvProbeEin.getUniLabModus: Boolean;
begin
  result := Assigned(prpUniLab);
  {$ifdef DEV-Unilab}
  result := true;
  {$endif}
end;

procedure TAvProbeEin.NameLabel0DblClick(Sender: TObject);
begin
  if Sender=NameLabel0 then KundenEingabe(Data.KundenNummer0);
  if Sender=NameLabel1 then KundenEingabe(Data.KundenNummer1);
  if Sender=NameLabel2 then KundenEingabe(Data.KundenNummer2);
end;



procedure TAvProbeEin.KundenEingabe(KuNr : integer);
var snr : integer;
    Prg : TKundenStamm;
    KuSatz : KundenType;
begin
  if KuNr<=0 then exit;
  if CheckZugriffT(21)=false
    then
      begin
        Load;
        Merk:=Data;
        exit;
      end;
  //
  //XF 19.12.2014 --> Testing...
  //OpenMyWebPage(Self.Handle, 'https://www.google.de/?q='+stri(KuNr)+'#q='+stri(KuNr));
  //XF 19.12.2014
  //

  snr:=KundenNrVz.ReadInt(KuNr);
  if snr=0
    then
      begin
        InsertIntegerSatz(fKunden,KuNr,snr);
        KundenNrVz.InsertInt(KuNr,snr);
        Clear(KuSatz,Sizeof(KuSatz));
        SetStr(gx('2810:unbekannt'),KuSatz.KKuerzel,Sizeof(KuSatz.KKuerzel));
        KuSatz.Nummer:=KuNr;
        SaveKunde(snr,KuSatz);
      end;
  if snr>0
    then
      begin
        Application.CreateForm(TKundenStamm,Prg);
        //trace('Mem='+Stri(AllocMemSize)+' belegt (Probe-Kunden2-#1)');
        Prg.Run(KuNr);
        //trace('Mem='+Stri(AllocMemSize)+' belegt (Probe-Kunden2-#2)');
      end;
end;

procedure TAvProbeEin.EingangAmExit(Sender: TObject);
begin
  EingangAm.Text:=FormDatum(EingangAm.Text);
  if DatumVali(EingangAm.Text)=0 then EingangAm.Text:=Datum;
  if DatumTest(EingangAm.Text)=0 then EingangAm.Text:=Datum;
end;

procedure TAvProbeEin.PageControl1Change(Sender: TObject);
var i: integer;                                                                 //MD 23.01.2012
begin
  if PageControl1.ActivePage=TabErgebnis
    then
      begin
        SaveButtonClick(nil);
        //ZurInfo('zwischengespeichert');
      end;
  if PageControl1.ActivePage=TabNachuntersuchung
    then
      begin
//MD 23.01.2012 Beginn
        if KuSatz.Sperrflag=1         // 1=gesperrter Kunde -> Keine Nachuntersuchung
          then
            begin
              WinClr(gx('5376:Probe für gesperrten Kunden'));
              WinSet(sx1(gx('5377:Der Kunde %1 ist z.Zt. gesperrt.'),Strip(KuSatz.KKuerzel)));
              WinSet(gx('5461:Soll die Erfassung dennoch durchgeführt werden ?'));
              WinShowIcon(3,3,i);
              if i<>0
                then
                  begin
                    Close;
                    exit;
                  end;
            end;
//MD 23.01.2012 Ende
        if (MerkVereinbarungHwnd=0) and MitNebenfenster and Vereinbarungen1.Enabled
          then Vereinbarungen1Click(nil);    // neu ab 06.06.06
      end;
end;

procedure TAvProbeEin.Infoanzeigen1Click(Sender: TObject);
var j,sn, Pz : integer;
    Drucker : TDru;
    PrSatz : PruefType;
    mj: TMonatJahr;
    step : integer;
begin
  Drucker:=TDru.Create(Main.CurrentConString);
  Drucker.Titel:=gx('2865:Info zu einer Probe');
  mj:= 0;
  pz:= 0;
  step:=0;
  with Drucker do
    begin
      Reset(0);
      StartPage(2,0,0);
      PrintStand(gx('2866:Alle Infos über eine Probe'));
      SetSchrift(38,0,0,'');
      PrintXY(1,5,gx('2867:Proben-Nr.   : ')+GetPiKey(Data.PIDat,Data.PiLfd));
      if AvProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd)) > 0
        then sn := AvProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd))
        else sn:=0;
      PrintXY(61,5,gx('2868:Satz-Nr. ')+Stri(sn));
      PrintXY(61,6,gx('5682:Monat:   ')+GiveMonatStr(mj));
      PrintXY(1,7,gx('2869:Kunden-Nr.   : ')+Stri(Data.KundenNummer0));
      if Data.KundenNummer1>0 then Printword(' + '+Stri(Data.KundenNummer1));
      if Data.KundenNummer2>0 then Printword(' + '+Stri(Data.KundenNummer2));
      PrintXY(1,8,gx('2870:Struktur     : ')+calls.GetStrukturStringAusKey(Data.StrukturKey));
      PrintXY(1,9,gx('2871:Kopie-Nr.    : ')+Stri(Data.KopieNr));
      PrintXY(1,11,gx('2872:Abgeschlossen-Kennzeichen : ')+Stri(Data.Abgeschlossen));
      PrintXY(57,11,gx('2873:0=offen, 1=abgeschl.'));
      PrintXY(1,12,gx('2874:Gesamtergebnis-Kennz.     : ')+Stri(Data.Gesamtergebnis));
      PrintXY(57,12,gx('2875:0=offen, 1=grün,2=gelb,3=rot'));
      PrintXY(1,14,gx('2876:Liste der Prüfauftrдge...'));
      PrintXY( 1,16,gx('2877:lfd'));
      PrintXY( 8,16,gx('2878:Analyse'));
      PrintXY(17,16,gx('2879:PB-Nummer'));
      PrintXY(27,16,gx('2880:Status'));
      PrintXY(38,16,gx('2881:Ergebnis'));
      PrintXY(48,16,gx('2882:abgesendet'));
      PrintXY(65,16,gx('2883:Fibu-KZ'));
      PrintXY(73,16,gx('2884:Ku'));
      PrintXY(76,16,gx('2885:Satz-Nr'));
      pz:=pz-1;

      if pz>= 25
       then
         begin
           PrintNewPage;
           pz:= 0;
           PrintStand(gx('2866:Alle Infos über eine Probe'));
           SetSchrift(38,0,0,'');
           PrintXY(1,5,gx('2867:Proben-Nr.   : ')+GetPiKey(Data.PIDat,Data.PiLfd));
           sn := AvProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd));
           PrintXY(61,5,gx('2868:Satz-Nr. ')+Stri(sn));
           PrintXY(61,6,gx('5682:Monat:   ')+GiveMonatStr(mj));
         end;

      Preview;
    end;
  Drucker.Free;
end;

procedure TAvProbeEin.Aktualisieren1Click(Sender: TObject);
begin
  Load; Merk:=Data;
end;

procedure TAvProbeEin.ErgebnisPopupPopup(Sender: TObject);
begin
  Abschliessen1.Enabled:=false; //Data.Abgeschlossen=0;
end;


procedure TAvProbeEin.Termindatumsetzen1Click(Sender: TObject);
var sDatum : astring;
    dDatum : TTag;
    I, von, bis : Integer;
begin
sDatum:= Inputbox(gx('5552:Termin für markierte Analysen der Probe setzen'),gx('5553:Bitte Datum eingeben:'),'T');
dDatum:= ParseDatum(sDatum);
//zurinfo(datumstri(dDatum));
von:=ErgebnisGrid.Selection.Top;
bis:=ErgebnisGrid.Selection.Bottom;
if von<1 then von:=1;
if bis>MaxPruefAuftrag then bis:=MaxPruefAuftrag;

for I := von to bis do
  if (Data.PruefAuftrag[I].Art > 0) and (Data.PruefAuftrag[I].Status <= 1) and (Data.Abgeschlossen = 0)
    then Data.PruefAuftrag[I].TerminDat := dDatum;
SaveAvProbe(snr,Data);
load;
end;

procedure TAvProbeEin.Vereinbarungen1Click(Sender: TObject);
var Stl : TStringlist;
    Memo : TMemotext;
begin
  Application.CreateForm(TMemotext,Memo);
  Memo.InfoLabel.Caption:=gx('2904:Folgende Vereinbarungen bestehen mit diesem Kunden:');
  Memo.Caption:=gx('2905:Vereinbarungen');
  Memo.TextFeld.Color:=$80FFFF; //clYellow;
  Stl:=TStringlist.Create;
  GetStlFromBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
  Memo.Textfeld.Lines.Clear;
  Memo.Textfeld.Lines.AddStrings(Stl);
  Stl.Free;
  Memo.Init;  // muss spдter selbst geschlossen werden
  MerkVereinbarungHwnd:=Memo.Handle;
  self.BringToFront; // das aktuelle Fenster bleibt aktiv!
end;

procedure TAvProbeEin.BemerkungClick(Sender: TObject; create : boolean); //KAF 08.07.2015
var Stl : TStringlist;
    Memo : TMemotext;
begin
  if create or Bemerkung.IsExistBemerkungFile(Data) then //KAF 10.07.2015
  begin
    BemerkungTextForm.Data:=Data;
    BemerkungTextForm.ReadOnly:=Data.Abgeschlossen>0;
    BemerkungTextForm.Create:=create;
    BemerkungTextForm.Show;
  end;
end;

procedure TAvProbeEin.Kundezuordnen1Click(Sender: TObject);
var i,von,bis,Kubis : integer;
    st : string;
begin
  if calls.CheckZugriffT(62)=false then exit;
  Kubis:=0;
  if Data.KundenNummer1>0 then Kubis:=1;
  if Data.KundenNummer2>0 then Kubis:=2;
  if Kubis=0 then begin ZurInfo(gx('2906:Zunдchst einen weiteren Kunden zuordnen.')); exit; end;
  st:=Strip(InputBox(gx('2907:Prüfauftrag einem Kunden zuordnen'),gx('2908:Welchen Kunden (1-')+Stri(Kubis+1)+gx('2909:) zuordnen ?'),''));
  if Length(st)=0 then exit;
  Kubis:=ValNr(st)-1;
  if (Kubis<0) or (Kubis>2) then exit;
  if (Kubis=2) and (Data.KundenNummer2=0) then exit;
  if (Kubis=1) and (Data.KundenNummer1=0) then exit;
  von:=ErgebnisGrid.Selection.Top;
  bis:=ErgebnisGrid.Selection.Bottom;
  if von<1 then von:=1;
  if bis>MaxPruefAuftrag then bis:=MaxPruefAuftrag;
  for i:=von to bis do
    if Data.PruefAuftrag[i].Art>0
      then
        begin
          //if Data.PruefAuftrag[i].FuerKunde<>Kubis
          //  then Data.PruefAuftrag[i].PaNr:=0; // dringend geboten, diese PANr auf Null zu setzen!!!!
          Data.PruefAuftrag[i].FuerKunde:=Kubis;
          ErgebnisGrid.Cells[8,i]:='<'+Stri(Data.PruefAuftrag[i].FuerKunde+1)+'>';       //MD 18.10.2012
        end;
end;

procedure TAvProbeEin.KuAuftragNrndern1Click(Sender: TObject);
var i,von,bis,k,sn : integer;
    st : string;
    PrSatz : PruefType;
begin
  if calls.CheckZugriffT(62)=false then exit;
  von:=ErgebnisGrid.Selection.Top;
  bis:=ErgebnisGrid.Selection.Bottom;
  if von<1 then von:=1;
  if bis>MaxPruefAuftrag then bis:=MaxPruefAuftrag;
  k:=-1;
  for i:=von to bis do
    if Data.PruefAuftrag[i].Art>0
      then
        begin
          if k=-1 then k:=GetKuNrFuerAuftrag(i,Data);
          if GetKuNrFuerAuftrag(i,Data)<>k then k:=-2;
        end;
  if k=-2
    then
      begin
        ZurInfo(gx('2910:Bei Splitauftrдgen nur einen einheitlichen Bereich auswдhlen oder zeilenweise дndern.'));
        exit;
      end;

  st:='';
  if von=bis
    then
      begin
        sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,von));
        fSeek(fPruef,sn);
        fRead(fPruef,PrSatz);
        st:=Strip(PrSatz.KundenAuftrag);
      end;
  st:=Strip(InputBox(gx('2911:Kundenauftrag zuordnen'),gx('2912:Kunden-Auftragsnummer eingeben :'),st));
 // if (von<bis) {and (Length(st)=0)} then exit;                                //MD 15.11.2012
  for i:=von to bis do
    if Data.PruefAuftrag[i].Art>0
      then
        begin
          sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
          fSeek(fPruef,sn);
          fRead(fPruef,PrSatz);
          SetStr(st,PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
          fSeek(fPruef,sn);
          fWrite(fPruef,PrSatz);
          ErgebnisGrid.Cells[9,i]:=st;                                          //MD 30.08.2012
        end;
end;

procedure TAvProbeEin.KundeAendern1Click(Sender: TObject);
var KuSatz : KundenType;
    Ku0,Ku1,Ku2 : integer;
    procedure CheckKuEintrag(AltKu,NeuKu:integer);
    begin
      if AltKu=NeuKu then exit;
      if AltKu>0
        then AvProbenVz.DeleteStr(GetProbenKey(AltKu,Data.PiDat,Data.PiLfd),snr);
      if NeuKu>0
        then AvProbenVz.InsertStr(GetProbenKey(NeuKu,Data.PiDat,Data.PiLfd),snr);
      //if AvProbenVz.Anzahl<1000
      //  then trace(gx('2913:Fehler in AvProbenVz #4: Anzahl=')+Stri(AvProbenVz.Anzahl)+gx('2914: am/um ')+DateTimeToStr(Now));
      //if ProbPiVz.Anzahl<1000
      //  then trace(gx('2915:Fehler in ProbPiVz #4: Anzahl=')+Stri(ProbPiVz.Anzahl)+gx('2916: am/um ')+DateTimeToStr(Now));
    end;
begin
  if Sender<>nil
    then
      begin
        if calls.CheckZugriffT(62)=false then exit;
        SaveButtonClick(nil);
      end;
  Ku0:=Data.KundenNummer0;
  Ku1:=Data.KundenNummer1;
  Ku2:=Data.KundenNummer2;

  if PopupKunr=1 then Ku0:=Vali(InputBoxE(gx('2917:1. Kunde'),gx('2918:1. Kunde im Split-Auftrag:'),Stri(Ku0)));
  if PopupKunr=2 then Ku1:=Vali(InputBoxE(gx('2919:2. Kunde'),gx('2920:2. Kunde im Split-Auftrag:'),Stri(Ku1)));
  if PopupKunr=3 then Ku2:=Vali(InputBoxE(gx('2921:3. Kunde'),gx('2922:3. Kunde im Split-Auftrag:'),Stri(Ku2)));
  if Ku0=0 then begin ZurInfo(gx('2923:Der 1. Kunde muss immer belegt sein!')); exit; end;
  if Ku0>0
    then
      begin
        GetKunde(Ku0,KuSatz);
        NameLabel0.Caption:=gx('2924:1. Kunde: ')+Stri(Ku0)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
      end
    else NameLabel0.Caption:=gx('2925:1. Kunde: -/-');
  if Ku1>0
    then
      begin
        GetKunde(Ku1,KuSatz);
        NameLabel1.Caption:=gx('2926:2. Kunde: ')+Stri(Ku1)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
      end
    else NameLabel1.Caption:=gx('2927:2. Kunde: -/-');
  if Ku2>0
    then
      begin
        GetKunde(Ku2,KuSatz);
        NameLabel2.Caption:=gx('2928:3. Kunde: ')+Stri(Ku2)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
      end
    else NameLabel2.Caption:=gx('2929:3. Kunde: -/-');
  if Sender<>nil
    then
      begin
        AktPnr:=Ku0; // eingefügt am 04.12.06
        CheckKuEintrag(Data.KundenNummer0,Ku0);
        CheckKuEintrag(Data.KundenNummer1,Ku1);
        CheckKuEintrag(Data.KundenNummer2,Ku2);

        Data.KundenNummer0:=Ku0;
        Data.KundenNummer1:=Ku1;
        Data.KundenNummer2:=Ku2;
        SaveButtonClick(nil);
        ZurInfo(gx('2930:Denken Sie daran, dass die PA-Nummernzuordnung nun nicht mehr richtig sein kann!'));
      end;
end;

procedure TAvProbeEin.Kundenstammdaten1Click(Sender: TObject);
begin
  if PopupKunr=1 then KundenEingabe(Data.KundenNummer0);
  if PopupKunr=2 then KundenEingabe(Data.KundenNummer1);
  if PopupKunr=3 then KundenEingabe(Data.KundenNummer2);
end;



procedure TAvProbeEin.NameLabel0ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  PopupKunr:=0;
  if Sender=NameLabel0 then PopupKunr:=1;
  if Sender=NameLabel1 then PopupKunr:=2;
  if Sender=NameLabel2 then PopupKunr:=3;
  Handled:=false;
end;

procedure TAvProbeEin.KundenAuftragsnummer1Click(Sender: TObject);
var i,sn : integer;
    st : string;
    PrSatz : PruefType;
begin
  if Sender<>nil
    then
      begin
        if calls.CheckZugriffT(62)=false
          then
            begin
              Load;
              Merk:=Data;
              exit;
            end;
        SaveButtonClick(nil);
      end;
  if PopupKunr=0 then exit;
  st:=Strip(InputBox(Stri(PopupKunr)+gx('2931:. Kunde'),gx('2932:Ku-Auftragsnummer für ')+Stri(PopupKunr)+gx('2933:. Kunden:'),''));
//  if Length(st)=0 then exit;
  for i:=1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art>0
     then
      if Data.PruefAuftrag[i].FuerKunde=PopupKunr-1
       then
        begin
          sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
          fSeek(fPruef,sn);
          fRead(fPruef,PrSatz);
          if Length(Strip(PrSatz.KundenAuftrag))< 2
            then
              begin
                SetStr(st,PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
                fSeek(fPruef,sn);
                fWrite(fPruef,PrSatz);
                ErgebnisGrid.Cells[9,i]:=st;                                    //MD 30.08.2012
                Main.gKundenauftrag:='';
              end;
        end;

end;

procedure TAvProbeEin.NuAm1DblClick(Sender: TObject);
begin
  (Sender as TEdit).Text:=Datum;
end;

procedure TAvProbeEin.WMSteuerung(var iMessage: TWMChar);
begin
  if iMessage.CharCode = 10
    then SaveButtonClick(nil)
    else
  if iMessage.CharCode = 11                        // neu laden
    then begin Load; Merk:=Data; end
    else
  if iMessage.CharCode = 12                        // Position setzen
    then
      begin
        if iMessage.KeyData in [1..MaxPruefauftrag]
          then ErgebnisGrid.Row:=iMessage.KeyData;
      end
    else
  if iMessage.CharCode = 13                        // schlieЯen, ins Archiv verschoben
    then
      begin
        Close;  // evtl. eine Message an Auswahlfenster diesen Kunden zu schlieЯen
        if true
          then PostMessage(ParentHandle,WM_USER+1,21,snr)   // 21=Node mit snr schliessen
          else
            begin
              PostMessage(ParentHandle,WM_USER+1,20,Data.KundenNummer0);      // 20=Kundenzweig schliessen
              if Data.KundenNummer1>0
                then
                  PostMessage(ParentHandle,WM_USER+1,20,Data.KundenNummer1);  // 20=Kundenzweig schliessen
              if Data.KundenNummer2>0
                then
                  PostMessage(ParentHandle,WM_USER+1,20,Data.KundenNummer2);  // 20=Kundenzweig schliessen
            end;
      end
    else
      inherited;   // sucht in der Behandlungsroutine weiter nach oben durch
end;

procedure TAvProbeEin.LagerraumChange(Sender: TObject);
var i,nr : integer;
    st : string;
begin
  nr:=ValNr(Lagerraum.Text);
  if nr=0 then exit;
  for i:=0 to LagerraumStl.Count-1 do
    if ValNr(LagerraumStl[i])=nr
      then
        begin
          st:=LagerraumStl[i];
          Lagerinfo1.Caption:=GetStringAbschnitt(st,1);
          Lagerinfo2.Caption:=GetStringAbschnitt(st,2);
          break;
        end;
end;

procedure TAvProbeEin.EtikettDruckenButtonClick(Sender: TObject);
var i : integer;
    fRika : cardinal;
    NrLabel: integer;                                                           //XF 26.11.2014

    procedure OpenLanAnschluss;
    var ComNr : string;
        tiout : CommTimeOuts;
        tc : TClientSocket;
        ms : TMemorystream;
    begin
      ms:=TMemorystream.Create;
      ComNr:='D14'#10;   ms.Write(ComNr[1],Length(ComNr));
      ComNr:=#10'N'#10;  ms.Write(ComNr[1],Length(ComNr));
      ComNr:=GetPiKey(Data.PiDat,Data.PiLfd);
      ComNr:='9'+ComNr+'0';   // 9=API zum Einlesen in Probe1 vorbereiten

      ComNr:='B24,2,0,1,2,8,55,N,"'+ComNr+'"'#10; ms.Write(ComNr[1],Length(ComNr));
      ComNr:='A15,63,0,2,1,1,N,"API"'#13#10;     ms.Write(ComNr[1],Length(ComNr));
      ComNr:='P1'#10;                           ms.Write(ComNr[1],Length(ComNr));

      ComNr:=Strip(WFix.DruckerAnschluss[5]);   // z.B. COM1
      //ComNr:='192.168.0.48';
      //tc:=TClientWinSocket.Create(0);
      tc:=TClientSocket.Create(self);
      tc.Address:=ComNr;
      tc.Port:=9100;
      tc.Open;
      tc.Socket.SendStreamThenDrop(ms);
      //tc.OnSocketEvent:=nil;
      exit;

      fRika:=CreateFile(PChar(ComNr),
                     GENERIC_READ or GENERIC_WRITE,
                     FILE_SHARE_READ or FILE_SHARE_Write,
                     nil,
                     OPEN_EXISTING,
                     0, //FILE_FLAG_WRITE_THROUGH,
                     0);
      if fRika=INVALID_HANDLE_VALUE
        then
          begin
            ZurInfo(gx('2942:Der AnschluЯ ')+ComNr+gx('2943: konnte nicht geöffnet werden...'));
            exit;
          end;
      SetupComm(fRika,$6000,$100);

      tiout.ReadIntervalTimeout:=MAXDWORD; // speziell: ohne warten aus read zurück
      tiout.ReadTotalTimeoutMultiplier:=0;
      tiout.ReadTotalTimeoutConstant:=0;
      SetCommTimeouts(fRika,tiout);
      Delay(0);
    end;
    procedure CloseLanAnschluss;
    begin
      CloseHandle(fRika);
    end;
begin
  //OpenLanAnschluss;
  //exit; //test
  if Length(Strip(WFix.DruckerAnschluss[5]))=0 then exit;
  //fs:=TFilestream.Create(fn,fmCreate or fmOpenWrite or fmShareDenyNone);
  {von:=ErgebnisGrid.Selection.Top;
  bis:=ErgebnisGrid.Selection.Bottom;
  if von<1 then von:=1;
  if bis>MaxPruefAuftrag then bis:=MaxPruefAuftrag;}

  //XF 26.11.2014 Begin --> Mehrere Label
  NrLabel := 1;
  if vali(TxtNrLabelDruck.Text)>0
    then NrLabel := vali(TxtNrLabelDruck.Text)
    else NrLabel := 1;
  if NrLabel > 30 then NrLabel := 30;
  while NrLabel>0 do begin
    OpenComAnschluss(fRiKa);
    i:=1; WriteComEtikett(fRiKa, i, Data, 2); // 2=API
    {for i:=von to bis do
      if Data.PruefAuftrag[i].Art>0
        then WriteComEtikett;}
    //fs.Free;
    CloseComAnschluss(fRiKa);
    NrLabel := NrLabel - 1;
  end;
  TxtNrLabelDruck.Text := '1';
  //XF 26.11.2014 Ende
  //
  if OkButton.CanFocus
    then ActiveControl:=OkButton;
//MD 13.06.2013 Beginn
  Data.DruckKz:= data.DruckKz or $4;
  SaveButtonClick(Sender);
//MD 13.06.2013 Ende
end;

procedure TAvProbeEin.IntTerminDatumExit(Sender: TObject);
var j : integer;
    d : TTag;
begin
  d:=DatumVali(FormDatum(IntTerminDatum.Text));
  if (d=0)
    then
      begin
        j:=5;     // 5 Werktage
        d:=Data.PIDat;
        repeat
          d:=d+1;
          if DatumTest(DatumStri(d)) in [1..5] then j:=j-1;
        until j=0;
        Data.TerminDat:=d;
        IntTerminDatum.Text:=DatumStri(d);
      end;
end;

procedure TAvProbeEin.SorteDblClick(Sender: TObject);
var Prg : TTextEingabe;
begin
  Application.CreateForm(TTextEingabe,Prg);
  Prg.Init(18);   // ermöglicht die Bearbeitung der Datei SORTEN.TXT
  BelegeSorteNeu:=true;
end;

procedure TAvProbeEin.RightButtonClick(Sender: TObject);
var nr,sn : integer;
    found,Vorwaerts : boolean;
    st,sh,sa : astring;
    Action: TCloseAction;
begin
  SaveButtonClick(Sender);   // speichert und legt Prüfdatensдtze an
  Vorwaerts:=Sender=RightButton;
  sh:=GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd);
  nr:=0;
  st:=sh;
  AvProbenVz.SearchStr(st,sn,found);
  if Vorwaerts
    then
      begin
        if found=false
          then AvProbenVz.FirstStr(st,sn,found);
        while found do
          begin
            if (Copy(st,1,8+6)=Copy(sh,1,8+6)) and (st>sh)
              then begin nr:=sn; found:=false; end
              else
            if (Copy(st,1,8+6)>Copy(sh,1,8+6))
              then found:=false
              else AvProbenVz.NextStr(st,sn,found);
          end;
      end
    else   // rückwдrts suchen
      begin
        if found=false
          then AvProbenVz.LastStr(st,sn,found);
        while found do
          begin
            if (Copy(st,1,8+6)=Copy(sh,1,8+6)) and (st<sh)
              then begin nr:=sn; found:=false; end
              else
            if (Copy(st,1,8+6)<Copy(sh,1,8+6))
              then found:=false
              else AvProbenVz.BackStr(st,sn,found);
          end;
      end;
  if Length(st)=0 then nr:=0;

  if nr=0
    then ZurInfo(sx2(gx('2990:Es gibt keine weitere Probe vom %1 für Kunde %2'),DatumStri(Data.PiDat),Stri(Data.KundenNummer0)))
    else
      begin
        if nr>0
          then LoadAvProbe(nr,Data);   // lfd. Probe
        JobAustragen(Sender,Action);   // aber ohne SchlieЯen!
        JobEintragen(Sender);          // ganz neu anfangen
        Run(Data.KundenNummer0,Data.PiDat,Data.PILfd);  // komplett neu anfangen, in diesem Bild
      end;
end;

procedure TAvProbeEin.StrukturLabelDblClick(Sender: TObject);
var i : integer;
    st : string;
    Struktur : StrukturType;
    Match : TMatchAuswahl;
begin
  st:=calls.GetStrukturStringAusKey(Data.StrukturKey);
  Application.CreateForm(TMatchAuswahl,Match);
  Match.SuchStr:=st;
  Match.Init(14,0);
  Match.Caption:=gx('2992:Zuordnung');
  Match.ShowModal;
  i:=Match.SuchNummer;
  LoadStruktur(i,Struktur);
  st:=Match.SuchStr;
  Match.Free;
  Data.StrukturKey:=Struktur.Kennung;
  StrukturLabel.Caption:=gx('2993:Bereich: ')+st;
end;


procedure TAvProbeEin.HerkunftslandExit(Sender: TObject);
var i : integer;
    st : string;
begin
  st:=Strip(Herkunftsland.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if Copy(st,1,1)='_'
    then st:='_'  // siehe Kunde
    else
      if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  Herkunftsland.ItemIndex:=0;
  if Length(st)>0
    then
      begin
        for i:=1 to Herkunftsland.Items.Count-1 do
          if st=Ups(Copy(Herkunftsland.Items[i],1,Length(st)))
            then begin Herkunftsland.ItemIndex:=i; break; end;
      end;
end;

procedure TAvProbeEin.PBSpracheClick(Sender: TObject);
begin
// Hier Probe abspeichern
  if Sender = nil then exit;
  data.PBSprache:= PBSprache.itemindex;
  SaveAvProbe(snr, Data);
end;

procedure TAvProbeEin.btnBemerkungClick(Sender: TObject);
begin
  BemerkungClick(nil, true); //KAF 08.07.2015
end;

procedure TAvProbeEin.btneMailClick(Sender: TObject);
var Adress, Subject, Body : astring;
begin
  Data.DruckKz:= data.DruckKz or $2;  // Email erstellt
  SaveButtonClick(Sender);
  if Length(Strip(KuSatz.BerichtPdfEmail))>0
    then
      Adress:= Strip(kuSatz.BerichtPdfEmail)
    else
      Adress:= Strip(kuSatz.eMail);

  if KuSatz.Sprache=1
   then
     Begin    // bitte übersetzen!
       Subject:= gx('5680:Your sample report(s)');
       Body:= gx('5674:Enclosed please find the results for your samples.') + '%0D%0A' + '%0D%0A'; //+ crlf +crlf;
       Body:= Body + gx('5675:In case of any residues below the limits of quantification, separate PDFs are attached to this email.') + '%0D%0A' + '%0D%0A'; //+ crlf + crlf;
       Body:= body + gx('5676:The attached documents were created and signed electronically. Original signed documents will follow by postal mail or courier.') + '%0D%0A' + '%0D%0A'; //+ crlf + crlf;
     End
   else
     Begin  // kann in Sprachendatei integriert werden
       Subject:= 'Eingangsbestätigung für eingesandte Proben';
       Body:= 'Sehr geehrte Damen und Herren,' + '%0D%0A' + '%0D%0A';//+ crlf + crlf;
       Body:= body + 'beiliegend erhalten Sie die Eingangsbestätigung der bei uns eingetroffenen Proben.' + '%0D%0A' + '%0D%0A';//+ crlf + crlf;
       Body:= body + 'Bitte senden Sie uns umgehend einen Prüfauftrag mit den vorzunehmenden Untersuchungen zu.' + '%0D%0A' + '%0D%0A'; //+ crlf + crlf;
       Body:= body + 'Falls wir innerhalb von 14 Tagen keinen Prüfauftrag erhalten, müssen wir die Proben leider wieder vernichten.' + '%0D%0A' + '%0D%0A'; //+ crlf + crlf;
       Body:= body + 'Mit freundlichem Gruß' + '%0D%0A'; //+ crlf
       Body:= body + 'Intertek-Probenannahme' + '%0D%0A'; //+ crlf
     End;
  OpenMailWindow(Self.Handle, Adress, Subject, Body);
end;

procedure TAvProbeEin.AlleProbenbegleitscheineeinesPA1Click(Sender: TObject);
var i : integer;
    PdfFlag : boolean;
    Drucker : TDru;
begin
  Data.DruckKz:= data.DruckKz or $1;   // Bestätigung gedruckt
  SaveButtonClick(Sender);

  PdfFlag:=true;
  Drucker:=TDru.Create(Main.CurrentConString);
  if PdfFlag then i:=4 else i:=2;
  Drucker.Reset(i);
  Drucker.Titel:=cxAPI+GetPiKey(AktDat,AktLfd);
  Auswert.DruckeEingangsbestaetigung(Data,Drucker);
  Drucker.Preview;
  Drucker.Free;
end;


{s.d.g.}

end.
