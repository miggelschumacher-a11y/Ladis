{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Werten per Tabelle, definieren im Aufrufprogramm}

//Historie:
//MD 29.07.2011 Kennzeichen "Herkunftsland s. Kunde" wird gegen LandKZ aus dem Kunden ausgetauscht
//MD 04.11.2011 automatisches setzen der Unterauftragsvergabe
//MD 10.11.2011 Siegelnummer schon auf der Eigangseite der Probeneingabe "abfragen"
//MD 15.11.2011 automatische AB
//MD 17.11.2011 KundenauftragsNr bei Probenregistrierung in den Ergebnisbereich schreiben
//MD 24.11.2011 Kundenauftragsnummer merken
//MD 01.12.2011 verlängerte Probenlagerzeit
//MD 10.02.2012 TerminZeil nicht auf Null setzen
//MD 23.05.2012 Bestimmingsgrenzen vorbelegen
//MD 17.08.2012 Meldung, ob die Vorbelegung "RT" richtig ist
//MD 27.02.2013 Prüfberichtssprache in Probensatz speichern
//MD 04.03.2013 Oberbegrif statt Kurztext in der WD-Eingabe Tabelle
//MD 15.04.2013 Sammelprüfbericht
//MD 08.04.2014 VersenderLand- Eingabe
//XF 16.06.2014 Falls gibt es «Zusammenfassende Beurteilung», geht es IMMER auf Position #1
//XF 04.03.2015 «IKEA Zusammenfassende Beurteilung», neu kode
//MS 15.09.2020 -> DB-Eintraege für Prognose und PerformanceInfo bei Anlage eingebaut.


unit ProbVor1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,ImpExpUnilab,uAuftragOhnePI,uUniLabSql,
  Typen, Sonstig, Calls, NetzIO, Grids, Menus, Data.DB, Data.Win.ADODB, dHeristo;

type
  TProbenVorabfrage = class(TForm)
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    InfoLabel: TLabel;
    Label1a: TLabel;
    Label1b: TLabel;
    AnzahlPis: TEdit;
    Label2: TLabel;
    KundeNr: TEdit;
    EingangAm: TEdit;
    Label6a: TLabel;
    Label7a: TLabel;
    Verpackung: TComboBox;
    Label8a: TLabel;
    Label9a: TLabel;
    Anzahl: TEdit;
    Label13a: TLabel;
    Sichtpruefung: TEdit;
    IntTerminZeit: TEdit;
    IntTerminDatum: TEdit;
    Label5a: TLabel;
    Label30a: TLabel;
    Label19a: TLabel;
    Label10a: TLabel;
    Label24a: TLabel;
    Label25a: TLabel;
    Label26a: TLabel;
    Label11a: TLabel;
    Label28a: TLabel;
    EingangPer: TComboBox;
    Herkunftsland: TComboBox;
    Sicherung: TComboBox;
    Lagerraum: TComboBox;
    IntFirma: TEdit;
    IntLand: TComboBox;
    Probenentnahme: TEdit;
    Temperatur: TEdit;
    Label1: TLabel;
    Struktur: TEdit;
    PiDatLabel: TLabel;
    Produkt: TEdit;
    Label3: TLabel;
    Label15: TLabel;
    Label4: TLabel;
    KundenauftragNr: TEdit;
    InfoMemo: TMemo;
    Label5: TLabel;
    PVKennzeichen: TCheckBox;
    PopupMenu1: TPopupMenu;
    AlphabetischeSucheF7: TMenuItem;
    StrukturelleSucheF8: TMenuItem;
    ErfassKuerzel: TEdit;
    Siegelnummer: TEdit;
    Label12: TLabel;
    Label6: TLabel;
    ProbLagerZeit: TEdit;                                                       //MD 01.12.2011
    Label7: TLabel;                                                             //MD 08.04.2014
    cbVersenderLandKz: TComboBox;                                               //MD 08.04.2014
    procedure SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MatchClick(Sender: TObject);
    procedure Einpacken;
    //procedure SchwermetalleFragen(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:PruefType);
    procedure Fertig(Sender: TObject);
    procedure CsmFertig;
    procedure Abbruch(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Run;
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure IntTerminDatumExit(Sender: TObject);
    procedure EingangAmExit(Sender: TObject);
    procedure Vereinbarungen1Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HerkunftslandExit(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn: integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    LagerraumStl : TStringlist;
    PruefArr : array [1..MaxPruefAuftrag] of ^PruefType;
    FApi : String; //MS 22.12.2017 -> Unilab-Import: Proben ohne Auftrag (API) erfassen
    FprpUniLab: TfAuftragOhnePi;
    FUniLabSql: TdUniLabSql;
    function getUniLabModus:Boolean;
    procedure SetUniLab(const Value: TfAuftragOhnePi);
    procedure getAPI(var Msg : TMessage);message cDataSend;
    procedure doUniLabRefresh(var Msg : TMessage);message cUniLabRefresh;
  public
    { Public-Deklarationen }
    Ergebnis : integer;
    Data : ProbenType;
    PiDat : TTag;
    PiLfd : integer;
    PiAnzahl : integer;
    KuSatz : KundenType;
    MerkVereinbarungHwnd : Hwnd;
    MitNebenfenster : boolean;
    ApiFlag : boolean;
    // MS 02.05.2018 Beginn
    FLagerraumCSM : string;
    // MS 02.05.2018 Ende
    procedure NeuEingabeUniLab(aKundenNr : Integer;
                               aUniLab: TfAuftragOhnePi;
                               //MS 22.12.2017 -> Unilab-Import: Proben ohne Auftrag (API) erfassen
                               out aAPI : String);
    property prpUniLab : TfAuftragOhnePi read FprpUniLab write SetUniLab;
//    TfAuftragOhnePi
    property prpUniLabModus : Boolean read getUniLabModus;

  end;


implementation

{$R *.DFM}

uses Funktion, Druck1, Match, Memotext, InfoText, GridAusw, GridEin, SelEin,
     Probe2, Probe6, Probe2a, MVz, ImpExp, Variants, System.TypInfo, uUniLabCSV,
     dKalender, dPerformanceInfo, uPrognose, uEvalDB, uProbe, uKunde ,
  uProbenTermin, uProbeManager, uProbenAnalyse, uConvertDatum;

procedure TProbenVorabfrage.getAPI(var Msg: TMessage);
begin
  FApi := String(Pointer(Msg.WParam));
end;

function TProbenVorabfrage.getUniLabModus:Boolean;
begin
  result := Assigned(prpUniLab);
end;

// MS 27.11.2017
// Delegate-Methode für Unilab-Import
procedure TProbenVorabfrage.NeuEingabeUniLab;
begin
  ApiFlag := true;
  prpUniLab := aUniLab;
  if aKundenNr > 0 then
    KundeNr.Text:=Stri(aKundenNr);
  Run;  // erstes Vorbelegen und komplette Eingabe ausführen
//  Produkt.Text := aUniLab.getProdukt;
//  Herkunftsland.Text := aUniLab.getHerkunftsland;
//  Herkunftsland.OnExit(Herkunftsland);
//  cbVersenderLandKz.Text := aUniLab.getVersenderland;
//  Herkunftsland.OnExit(cbVersenderLandKz);
//  Temperatur.Text := aUniLab.getTemperatur;
//  Anzahl.Text := aUniLab.getAnzahlVerpackungen;
//  AnzahlPis.Text := aUniLab.getAnzahlProben;
//  Struktur.Text := aUniLab.getStruktur;
  OkButton.Click;
  aApi := FApi;
end;


procedure TProbenVorabfrage.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TProbenVorabfrage.SetUniLab(const Value: TfAuftragOhnePi);
begin
  FprpUniLab := Value;
  FprpUniLab.prpProbVor1MsgHandle := Handle;
  AnzahlPis.Enabled := false;
  if not Assigned(FUniLabSql) then
    FUniLabSql := TdUniLabSql.Create(self);
end;

procedure TProbenVorabfrage.doUniLabRefresh(var Msg : TMessage);
begin
  AnzahlPis.Text := IntToStr(Msg.WParam);
end;

procedure TProbenVorabfrage.Checkinput(Sender: TObject; Control:integer);
var AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  if (control=13) and (Sender=KundeNr) and (ValNr(KundeNr.Text)=0) then control:=208;
  if (control=13) and (Sender=Struktur) and (Length(Struktur.Text)=0) then control:=208;
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1;
    1 : if OkButton.Enabled then AktIn:=MaxIn-1 else AktIn:=MaxIn;
    7 : AktIn:=1;
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
    208 : begin
            if Sender=KundeNr
              then MatchClick(KundeNr);
            if Sender=Struktur
              then MatchClick(Struktur);
          end;
    207 : if Sender=Struktur
            then MatchClick(AlphabetischeSucheF7);
  end;
  if AktIn=0 then exit;
  try
    while (InArr[AktIn].Sender as TWinControl).Enabled=false do AktIn:=AktIn+1;
    ActiveControl:=InArr[AktIn].Sender;
  except
  end;
end;

procedure TProbenVorabfrage.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TProbenVorabfrage.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TProbenVorabfrage.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
begin
  if Sender=KundeNr
    then
      begin
        Application.CreateForm(TMatchAuswahl,Prg);
        Prg.Init(2,0);
        Prg.ShowModal;
        KundeNr.Text:=Prg.SuchStr;
        Prg.Free;
      end;
  if (Sender=Struktur) or (Sender=StrukturelleSucheF8)
    then
      begin
        Application.CreateForm(TMatchAuswahl,Prg);
        Prg.Init(14,0);
        Prg.ShowModal;
        Struktur.Text:=Prg.SuchStr;
        Prg.Free;
      end;
  if Sender=AlphabetischeSucheF7
    then
      begin
        Application.CreateForm(TMatchAuswahl,Prg);
        Prg.Init(18,0);
        Prg.ShowModal;
        Struktur.Text:=Prg.SuchStr;
        Prg.Free;
      end;
end;

procedure TProbenVorabfrage.FormCreate(Sender: TObject);
var i : integer;
    PrSatz : PruefType;
begin
//  {$I *.txt}
  ApiFlag:=false;  // ES 09.01.2016 legt statt PI eine API an
  MerkVereinbarungHwnd:=0;
  LagerraumStl:=nil;
  NetJobNr:=AddJob(self,gx('3139:Vorabfrage vor Probeneingang'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Probe2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('3140:Job ')+stri(NetJobNr);
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Visible:=false;   // wird per showmodal angezeigt...
  Ergebnis:=0;
  MitNebenfenster:= true;
  PiDat:=DatumVali(KurzDatumStr(Date));
  PiLfd:=0;
  for i:=1 to MaxPruefAuftrag do New(PruefArr[i]);
  Clear(PrSatz,Sizeof(PrSatz));
  for i:=1 to MaxPruefAuftrag do PruefArr[i]^:=PrSatz;
end;

procedure TProbenVorabfrage.Einpacken;
var i,j : integer;
    st : string;
    Stl : TStringlist;
    StrukturSatz : StrukturType;
    Kusatz: KundenType;                                                         //MD 27.02.2013
begin
  Data.KundenNummer0:=ValNr(KundeNr.Text);
  loadKunde(data.KundenNummer0, KuSatz);                                        //MD 27.02.2013
  Data.PBSprache:= 2; //Kusatz.Sprache; //als Vorbelegung                            //MD 27.02.2013
  Data.PiDat:=PiDat;
  Data.PiLfd:=0;
  PiAnzahl:=ValNr(AnzahlPis.Text);
  calls.SetStrukturString(Struktur.Text,StrukturSatz);
  Data.StrukturKey:=StrukturSatz.Kennung;
  Data.ProbenEingang:=DatumVali(FormDatum(EingangAm.Text));
  Data.ErfassKz:=Zugriff.Nummer;
  if Zugriff.Nummer=-1 then Data.ErfassKz:=1; // ich
  SetStr(Produkt.Text,Data.Produkt,Sizeof(Data.Produkt));
  Data.EingangPer:=ValNr(EingangPer.Text);
  Data.Verpackung:=ValNr(Verpackung.Text);
  SetStr(Anzahl.Text,Data.Anzahl,Sizeof(Data.Anzahl));
  SetStr(Probenentnahme.Text,Data.Probenentnahme,Sizeof(Data.Probenentnahme));
  SetStr(Temperatur.Text,Data.Temperatur,Sizeof(Data.Temperatur));
  Data.Sicherung:=ValNr(Sicherung.Text);
  SetStr(SichtPruefung.Text,Data.SichtPruefung,Sizeof(Data.SichtPruefung));
  Data.LagerraumKz:=ValNr(Lagerraum.Text);
  SetStr(Siegelnummer.Text,Data.Siegelnummer,Sizeof(Data.Siegelnummer));        //MD 10.11.2011
  Data.ProbLagerZeit := Vali(ProbLagerZeit.Text);                               //MD 01.12.2011

  Data.SPB_Dat:=0;                                                              //MD 15.04.2013
  Data.SPBVers:=0;                                                              //MD 15.04.2013
  Clear(Data.SPB_PAs,SizeOf(Data.SPB_PAs));                                     //MD 15.04.2013
  Clear(Data.SPB_Beurteilung,SizeOf(Data.SPB_Beurteilung));                     //MD 15.04.2013

  //Data.Herkunftsland:=ValNr(Herkunftsland.Text);
  st:=Strip(Herkunftsland.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if st='*'
    then  // ungültig, noch nicht ausgewählt
    else
      if Copy(st,1,1)='_'
      then st:='_'  // siehe Kunde
      else
        if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  SetStr(st,Data.HerkunftslandKz,Sizeof(Data.HerkunftslandKz));
//MD 08.04.2014 Beginn
  st:=Strip(cbVersenderlandKz.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if st='*'
    then  // ungültig, noch nicht ausgewählt
    else
      if Copy(st,1,1)='_'
      then st:='_'  // siehe Kunde
      else
        if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  SetStr(st,Data.VersenderlandKz,Sizeof(Data.VersenderlandKz));
//MD 08.04.2014 Ende
  st:=Strip(IntLand.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if st='-'
    then st:='' // ungültig, noch nicht ausgewählt
    else
      if Copy(st,1,1)='_'
      then st:='_'  // siehe Kunde
      else
        if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  SetStr(st,Data.IntLandKz,Sizeof(Data.IntLandKz));
  SetStr(IntFirma.Text,Data.IntFirma,Sizeof(Data.IntFirma));

  Data.TerminDat:=DatumVali(IntTerminDatum.Text);
  Data.TerminZeit:=ZeitVali(IntTerminZeit.Text);
  if (Data.TerminDat=0)
    then
      begin
        if Assigned(prpUniLab)and(prpUniLab.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger > 0) then
          j := prpUniLab.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger
        else
          j:= cStandardTerminTage;
        Data.TerminDat:= TKalenderData.KalkTermin(0,DatumValI(DateToStr(now)),Data.PIDat,j);
      end;
  Stl:=TStringlist.Create;
  Stl.AddStrings(InfoMemo.Lines);
  SetStlToBuffer(Data.Infos,Sizeof(Data.Infos),Stl);
  Stl.Free;
end;

{procedure TProbenVorabfrage.SchwermetalleFragen(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:PruefType);
var i,j,h,z,m,zz : integer;
    b : boolean;
    st : string;
    SelEin : TSelEingabe;
    ParaFix : ParaFixType;
    fs : TFilestream;
begin
  Application.CreateForm(TSelEingabe,SelEin);
  //SelEin.Add(true,'test');
  OpenParaFix(WerteDatei,fs);
  LoadParaFix(0,ParaFix,fs);
  st:=Strip(ParaFix.TextD);
  zz:=0;
  for i:=1 to MaxPruefItems do
    if AnSatz.Teil[i].FixListeNr=WerteDatei then zz:=zz+1;
  SelEin.InfoLabel.Caption:='Markieren Sie in dieser Tabelle die Auswahl '+st+' (max.'+Stri(zz)+').';
  for j:=1 to (fs.Size div Sizeof(ParaFix))-1 do
    begin
      fs.Position:=j*Sizeof(ParaFix);
      fs.Read(ParaFix,Sizeof(ParaFix));
      h:=ParaFix.Nummer;
      if h>0
        then
          begin
            b:=false;
            for i:=1 to MaxPruefItems do
              if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
                 (PSatz.Messwert[i].FixListItem=h)            // dieser Wert ist bereits eingetragen
                then b:=true;
            st:=GetStringAbschnitt(Strip(ParaFix.TextD),0);
            st:=Stri(ParaFix.Nummer)+' '+Strip(st);
            if b or (ParaFix.deaktiviert=0)  // deaktivierte nur zeigen, wenn bereits ausgewählt
              then SelEin.Add(b,st);
          end;
    end;
  SelEin.ShowModal;
  if SelEin.Ergebnis=1
    then
      begin
        for i:=1 to MaxPruefItems do
         if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
            (PSatz.Messwert[i].FixListItem>0)            // dieser Wert ist bereits eingetragen
          then
            begin
              z:=0;
              for j:=0 to SelEin.CheckBox.Items.Count-1 do
                if (ValNr(SelEin.CheckBox.Items[j])=PSatz.Messwert[i].FixListItem) and
                   SelEin.CheckBox.Checked[j]
                  then begin z:=i; break; end;
              if z=0
                then Clear(PSatz.Messwert[i],Sizeof(PSatz.Messwert[i])); // nicht mehr gewünschte löschen
            end;
        for j:=0 to SelEin.CheckBox.Items.Count-1 do
          if SelEin.CheckBox.Checked[j]
            then
              begin
                m:=ValNr(SelEin.CheckBox.Items[j]);
                z:=0;
                for i:=1 to MaxPruefItems do
                  if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
                     (PSatz.Messwert[i].FixListItem=m)            // suchen, ob schon vorhanden
                  then begin z:=i; break; end;                    // ja, gefunden
                if z=0
                  then   // nicht vorhanden
                    for i:=1 to MaxPruefItems do
                      if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
                         (PSatz.Messwert[i].FixListItem=0)  // leeren Satz gefunden
                        then begin PSatz.Messwert[i].FixListItem:=m; z:=i; break; end; // eingetragen
                if z=0
                  then
                    begin
                      ZurInfo(sx1('Die Auswahl %1 kann nicht gespeichert werden.',SelEin.CheckBox.Items[j]));
                    end;
              end;
      end;
  SelEin.Free;
end;}

procedure TProbenVorabfrage.CsmFertig;
var snr,zz,NeuPnr,NeuSnr,LfdNr,control,j1,j2,i,j,k,sn,zi,zb,fl : integer;
    d,NeuDat : TTag;
    b,pvkz,avkz : boolean;
    Kundenauftrag : astring;
    st : string;
    KuSatz : KundenType;
    Probe : ProbenType;
    mSatzListe : TStringlist;
    AnSatz : AnalyseType;
    PrSatz : PruefType;
    GridAus : TGridAuswahl;
    GridEin : TGridEingabe;
    vz : ^TMVerz; // wahlweise einstellbar
    Stl : TStringlist;
    ms : TMemorystream;
    Rec : record lfd,snr : integer; end;
    Prg : TProbeEin;
    PvPrg : TPvProbeEin;
    AvPrg : TAvProbeEin;
    Info: TInfoTextanzeige;
    zsmSort: boolean;                                                           //XF 16.06.2014
    pZusmn: integer;                                                            //XF 16.06.2014
    mProbeKey : string;
    mAnalyseSatz : AnalyseType;
    mCsmPara : TStringlist;
    mAnalysenNrListe : TStringlist;
    mNeuPI_List: TStringList;
begin
  mNeuPI_List:= TStringList.Create;
  mCsmPara := TStringlist.Create;
  mSatzListe := TStringlist.Create;
  mAnalysenNrListe := TStringlist.Create;
  try
    Einpacken;
    pvkz:=PvKennzeichen.Checked;
    avkz:=ApiFlag;  // ES 09.01.2016
    if avkz then pvkz:=false;
    Main.NeueProbe:= True;                                                        //MD 15.11.2011

    // Jetzt Template belegen
    Probe:=Data;
    Kundenauftrag:=Strip(KundenauftragNr.Text);
    Main.gKundenauftrag := Kundenauftrag;                                         //MD 24.11.2011
    NeuPnr:=Probe.KundenNummer0;
    snr:=KundenNrVz.ReadInt(NeuPnr);
    if snr>0
      then
        begin
          LoadKunde(snr,KuSatz);
          if KuSatz.Sperrflag=2
            then
              begin
                WinClr(gx('3141:Kunde ist noch "Vorläufig"'));
                WinSet(gx('3142:Achtung !'));
                WinSet(gx('3143:Bei diesem Kunden ist noch der Vorläufigkeitsvermerk im Kundensatz angehakt.'));
                WinSet(gx('3144:Dieser muss zunächst verändert werden, damit die erste Probe eingegeben werden kann.'));
                WinShowIcon(0,4,control);
                exit;
              end;
          if KuSatz.Sperrflag=1
            then
              begin
                WinClr(gx('3145:Achtung: Kunde mit Sperrkennzeichen'));
                WinSet(gx('3146:Achtung !'));
                WinSet(gx('3147:Bei diesem Kunden ist der Sperrvermerk im Stammsatz gesetzt !'));
                WinSet(gx('3148:Soll die neue Probe dennoch angelegt werden ?'));
                WinShowIcon(3,3,control);
                if control<>0 then exit;
              end;
        end;

    begin
      if Length(produkt.Text) = 0
        then
          begin
            WinClr(gx('5477:Produkt fehlt'));
            WinSet(gx('5478:Sie haben noch keine Produktbezeichnung eingegeben!'));
            WinShowIcon(0,2,control);
            exit;
          end;
// MS 04.10.2018 Beginn
// Speicherung auch ohne Herkunftsland zulassen.
//      if Herkunftsland.ItemIndex=0
//        then
//          begin
//            WinClr(gx('5455:Herkunftsland fehlt'));
//            WinSet(gx('5456:Sie haben noch kein Herkunftsland ausgewählt!'));
//            WinShowIcon(0,2,control);
//            exit;
//          end;
// MS 04.10.2018 Ende
    //MD 08.04.2014 Beginn
      if cbVersenderLandKz.ItemIndex=0
        then
          begin
            WinClr(gx('5724:Versenderland fehlt'));
            WinSet(gx('5725:Sie haben noch kein Versenderland ausgewählt!'));
            WinShowIcon(0,2,control);
            exit;
          end;

      if Herkunftsland.ItemIndex=0
        then
          begin
            WinClr('Herkunftsland fehlt');
            WinSet('Sie haben noch kein Herkunftsland ausgewählt!');
            WinShowIcon(0,2,control);
            exit;
          end;

    //MD 08.04.2014 Ende
      if Length(Strip(Temperatur.Text)) = 0
        then
          begin
            WinClr(gx('5658:Eingangstemperatur fehlt'));
            WinSet(gx('5659:Sie haben die Eingebabe der Eingangstemperatur vergessen!'));
            WinShowIcon(0,2,control);
            exit;
          end;
      if (Strip(Temperatur.Text) = 'RT')
        // MS 14.02.2018 - Keine Abfrage bei automatisierten Import
        and not prpUniLabModus
        then
          begin
            WinClr(gx('5660:Eingangstemperatur RT i.O.'));
            WinSet(gx('5661:Ist die Eingangstemperatur "RT" i.O.?'));
            WinShowIcon(3,2,control);
            if control = 1 then exit;
          end;
     if (Probe.KundenNummer0=0) or (Valr(Probe.StrukturKey)=0) or (PiAnzahl=0)
        then
          begin
              // Nein -- Es handelt es sich hier um einen UniLab-Import.
              WinClr(gx('3149:Proben-Vorabfrage'));
              WinSet(gx('3150:Die Eingaben lassen keine Anlage von Probenerfassungen zu.'));
              WinSet(gx('3151:Möchten Sie den Eingabevorgang abbrechen ?'));
              WinShowIcon(3,3,control);
              if control=0 then Close;  // dieses Fenster schließen
              exit;
          end
      else
      begin
        if (pvkz=false) and (avkz=false) then
        begin
          // jetzt die Analysenarten abfragen
          Application.CreateForm(TGridAuswahl,GridAus);
          try
            GridAus.Init(Calls.GetStrukturStringAusKey(Probe.StrukturKey));
            if prpUniLabModus then
            begin
              // Aus den Import-Daten die Analyse-Nr. sammeln.
              FUniLabSql.holeAnalysenNummern(prpUniLab.srcMaster.DataSet.FieldByName('ID').AsInteger, mAnalysenNrListe);
              // Wenn keine Analyse-Nr. vorhanden ist, liegt ein Fehler vor.
              if mAnalysenNrListe.Count = 0 then
                raise Exception.CreateFmt('1-CSM -- In den ImportDaten mit der Master-ID: %d gibt es keine Analysen-Nummer!',
                                          [prpUniLab.srcMaster.DataSet.FieldByName('ID').AsInteger]);
            end;

            for i:=1 to MaxPruefAuftrag do
            begin
              Probe.PruefAuftrag[i].Art:=PruefArr[i]^.Analyseart;
              // MS 14.02.2018 >>>
              if prpUniLabModus then
              begin
                // MS 14.02.2018
                { DONE : CSM-Import Probe.PruefAuftrag[i].Art bestimmen }
                // Die gesammelten Analyse-Nr. in die Prüfaufträge übernehmen.
                if mAnalysenNrListe.Count >= i then
                  Probe.PruefAuftrag[i].Art := ValI(mAnalysenNrListe[i-1]);
              end;
              // <<< MS 14.02.2018
            end;

            GridAus.Vorbelegen(Probe,Probe);
            // MS 14.02.2018
            // Wird bei CSM-Import automatisch belegt.
            if not prpUniLabModus then
              GridAus.ShowModal;
            GridAus.Auslesen(Probe);// alle gewünschten Analysenarten sind eingetragen
//            if not isMengeOk(ValR(Data.Anzahl), getBenoetigeMenge(Data)) then
//              exit;
          finally
            if prpUniLabModus then
              GridAus.Close;
            GridAus.Free;
          end;
       end;
          j:=0;
          for i:=1 to MaxPruefAuftrag do
            if Probe.PruefAuftrag[i].Art>0 then j:=j+1;
          if j>1 then
          begin
            // jetzt die Analysenarten als Wenn/Dann einstufen per Tabelle
            Application.CreateForm(TGridEingabe,GridEin);
            GridEin.Grid.ColCount:=2;
            GridEin.Grid.FixedCols:=1;
            GridEin.Grid.ColWidths[0]:=237;
            GridEin.Grid.ColWidths[1]:=60;
            GridEin.SetAnzahl(j);
            GridEin.Grid.Cells[0,0]:=gx('3152:Analyse');
            GridEin.Grid.Cells[1,0]:=gx('3153:WD-Stufe');
            for i:=1 to j do
              begin
                GetAnalyseart(Probe.PruefAuftrag[i].Art,AnSatz);
  //                  GridEin.Grid.Cells[0,i]:=Strip(AnSatz.Kurztext);            //MD 04.03.2013
                GridEin.Grid.Cells[0,i]:=Strip(AnSatz.Oberbegriff);           //MD 04.03.2013
                GridEin.Grid.Cells[1,i]:='';
              end;
            GridEin.ShowModal;
            if GridEin.Ergebnis=1
              then
                begin
                  zsmSort := true;                                            //XF 16.06.2014
                  Stl:=TStringlist.Create;
                  for i:=1 to j do
                  begin
                    Stl.Add(Rights('0'+Stri(ValNr(GridEin.Grid.Cells[1,i])),2)+
                            Stri(Probe.PruefAuftrag[i].Art));
                    //XF 16.06.2014 Beginnn
                    pZusmn := Probe.PruefAuftrag[i].Art div 10; // Test Nr. ohne version
                    if (pZusmn=1101997) or (pZusmn=1102999)
                      or  (pZusmn=1103016) or (pZusmn=1107579)                //XF 04.03.2015
                      or ( pZusmn=1108037) or (pZusmn=1303716) then
                      zsmSort := false;
                    //XF 16.06.2014 Ende
                  end;
                  //Stl.Sort;                                                 //XF 16.06.2014 (+1)
                  if zsmSort then                                             //XF 16.06.2014 (+1)
                    Stl.Sort;                                                 //XF 16.06.2014 (+1)
                  Clear(Probe.Pruefauftrag,Sizeof(Probe.PruefAuftrag));
                  Clear(Probe.WennDannTab,Sizeof(Probe.WennDannTab));
                  j1:=0; j2:=0;
                  for i:=0 to Stl.Count-1 do
                    if Vali(Copy(Stl[i],1,2))=0
                      then
                        begin
                          j1:=j1+1;
                          Probe.PruefAuftrag[j1].Art:=Vali(Copy(Stl[i],3,8));
                        end
                      else
                        begin
                          j2:=j2+1;
                          Probe.WennDannTab[j2].Art:=Vali(Copy(Stl[i],3,8));
                          Probe.WennDannTab[j2].WdWer:=Probe.ErfassKz;
                          Probe.WennDannTab[j2].WdGrp:=Vali(Copy(Stl[i],1,2));
                          Probe.WennDannTab[j2].WdDat:=Probe.PIDat;
                        end;
                  Stl.Free;
                end;
            GridEin.Free;
          end;

          // jetzt Templates für PB anlegen und Schwermetalle abfragen
          for j1:=1 to MaxPruefAuftrag do
            if Probe.PruefAuftrag[j1].Art>0
              then      // jede Analysenart einzeln nacheinander abfragen
                begin
                  PrSatz:=PruefArr[j1]^;
                  PrSatz.PiDat:=Probe.PIDat;
                  PrSatz.PiLfd:=Probe.PILfd;
                  PrSatz.ULfd:=j1;   // hier evtl. eine interne Zählnummer einsetzen
                  PrSatz.Analyseart:=Probe.PruefAuftrag[j1].Art;
                  SetStr(KundenAuftrag,PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
                  GetAnalyseart(Probe.PruefAuftrag[j1].Art,AnSatz);
                  PrSatz.Unterauftrag:=AnSatz.Unterauftrag;
                  PrSatz.UnterauftragWer:=0;
  //MD 04.11.2011 Beginn
                  if (PrSatz.Unterauftrag = 1)
                    then
                      begin
                        Unterauftragnehmer_ermitteln(PrSatz, Data.KundenNummer0, AnSatz.Nummer);
                      end;
  //MD 04.11.2011 Ende
                  PrSatz.Akkreditiert:=AnSatz.Akkreditiert; // ergänzt 20.06.11

                  if (AnSatz.DauerTage>0)or(AnSatz.DauerTageMin > 0)
                    then
                      begin
                        d:=DatumVali(Datum);
                        i:=AnSatz.DauerTage;
                        repeat
                          d:=d+1;
                          if DatumTest(DatumStri(d)) in [1..5] then i:=i-1;
                        until i=0;
                        Probe.PruefAuftrag[j1].TerminDat:=d;
   //                     Probe.PruefAuftrag[j1].TerminZeit:=0;                   //MD 10.02.2012
                      end;

                  Stl:=TStringlist.Create;
                  for i:=1 to AnSatz.AnzahlWerte do
                    if AnSatz.Teil[i].FixListeNr>0
                      then
                        begin
                          st:=Stri(AnSatz.Teil[i].FixListeNr);
                          if Stl.IndexOf(st)=-1 then Stl.Add(st);
                        end;
                  if Stl.Count>0
                    then   // prüfen, ob Schwermetalle zunächst ausgewählt werden müssen
                      begin
                        { DONE -cCSM : FUniLabSql.loadSaetze }
                        // MS 14.02.2018
                        // Bei CSM-Import werden die Parameter vorbelegt.
                        // Eine manuelle Auswahl ist nicht nötig.

                        if prpUniLabModus then
                        begin
                          mSatzListe.Clear;
                          // Die Satz-Nummern der relevanten Parameter aus den Import-Daten laden.
                          FUniLabSql.loadSaetze(prpUniLab.grdMaster.DataSource.DataSet.FieldByName('ID').AsInteger, mSatzListe);
                          // Probenvorbereitung Mibi.
                          mSatzListe.Add('4');
                        end;

                        for k:=0 to Stl.Count-1 do
                          begin
                            zz:=0;
                            fl:=ValNr(Stl[k]);    // jetzt Liste fl prüfen, ob bereits belegt
                            for i:=1 to AnSatz.AnzahlWerte do
                              if AnSatz.Teil[i].FixListeNr=fl then zz:=zz+1;
                            if zz>0 then
                            begin
                              // MS 14.02.2018
                              // Bei CSM-Import werden die Parameter vorbelegt.
                              if prpUniLabModus and (zz = 9)then
                              begin
                                mSatzListe.Clear;
                                // Ende des Auftrags
                                mSatzListe.Add('6');
                              end;
                              // MS 14.02.2018
                              // Wenn "prpUniLabModus" "true" ist, ist in "mSatzListe" die Vorbelegung
                              // der Auswahl-Parameter. PrSatz wird dementsprechend gefüllt.
                              SchwermetalleFragen(fl,AnSatz,PrSatz, mSatzListe, prpUniLabModus);  // in PrSatz merken
                            end;
                          end;
                      end;
                  Stl.Free;
                  PruefArr[j1]^:=PrSatz;
                end;
        end; // Ende der Analysenarten-Abfrage

          // jetzt eine endgültige OK-Abfrage
          WinClr(gx('3154:Probeneingang Kontrolle'));
          WinSet(gx('3155:Kontrolle: ')+Stri(PiAnzahl)+gx('3156: Proben anlegen'));
          if pvkz then WinSet(gx('3157:PV: Es handelt sich um vorläufige Proben ohne Analysenarten.'));
          if avkz then WinSet('API: Es handelt sich um vorläufige Proben ohne Prüfauftrag.');  // ES 09.01.2016
          WinSet('');
          WinSet(gx('3158:Mit JA wird das Anlegen der Datensätze gestartet.'));
          WinSet(gx('3159:Mit NEIN gelangen Sie noch einmal zur Eingabe zurück.'));
          WinSet(gx('3160:Sollen die ')+Stri(PIAnzahl)+gx('3161: Proben jetzt wirklich angelegt werden ?'));
          WinShowIcon(1,3,control);
          if (control=0) and (PiAnzahl>=50)
            then
              begin
                WinClr(gx('3162:Probeneingang 2.Kontrolle'));
                WinSet(gx('3163:Achtung!'));
                WinSet('');
                WinSet(gx('3164:Es sollen sehr viele Probendatensätze angelegt werden: ')+Stri(PiAnzahl));
                WinSet(gx('3165:Ist das so gewollt ?'));
                WinShowIcon(3,3,control);
              end;
          if control<>0 then exit;  // nochmal überlegen
        end;
    // hier ist die Entscheidung getroffen, alles so anzulegen, wie es im Speicher steht

  //trace('#1-ok: Anz='+Stri(PiAnzahl));
    if PiAnzahl>5
      then
        begin
          Application.CreateForm(TInfoTextanzeige,Info);
          Info.SetMax(6,sx1(gx('3166:Die %1 Proben werden jetzt angelegt.'),Stri(PiAnzahl)));
        end
      else Info:=nil;
    NeuDat:=Probe.PIDat;
    ms:=TMemorystream.Create;
    for k:=0 to PiAnzahl-1 do
      begin
        if avkz
          then InsertIntegerSatz(fAvProben,NeuPnr,NeuSnr)
          else
        if pvkz
          then InsertIntegerSatz(fPvProben,NeuPnr,NeuSnr)
          else InsertIntegerSatz(fProben,NeuPnr,NeuSnr);  // belegt neuen Speicher
        Clear(Rec,Sizeof(Rec));
        Rec.snr:=NeuSnr;
        ms.Write(Rec,Sizeof(Rec));
      end;
    if Assigned(Info) then Info.Up;
  //trace('#2: MJ='+GiveMonatStr(GetMjAusDat(NeuDat)));

    OpenArchiv(GetMjAusDat(NeuDat));
    if avkz then vz:=@AvProbPiVz else     // ES 09.01.2016
    if pvkz then vz:=@PvProbPiVz else vz:=@ProbPiVz;
  //trace('#3: vz='+stri(Integer(Pointer(vz)))+' pvvz='+Stri(Integer(@PvProbPiVz))+' pivz='+Stri(Integer(@ProbPiVz)));
    Vz.SetQuickFlag(true);
    Vz.Lock;
  //trace('#4: lock');
    LfdNr:=0;
    if PiAnzahl>0
      then
        begin
          j1:=0; b:=false;
          for k:=1 to 9999 do   // oder 9999, s.u.
            begin
  //trace('#4a: vor read');
              i:=Vz.ReadStr(GetPiKey(NeuDat,k));   // im offenen Teil suchen
  //trace('#4b: nach read');
              if (pvkz=false) and (avkz=false) and (i=0)
                then i:=ArProbPiVz.ReadStr(GetPiKey(NeuDat,k)); // im Archiv weitersuchen
  //trace('#4c: nach read-arprobpivz');
              if i=0
               then
                begin
                  if j1=0 then LfdNr:=k;
                  j1:=j1+1;
                  if j1>=PiAnzahl then begin b:=true; break; end;// fertig, ausreichende Anzahl vorhanden
                end
               else begin j1:=0; LfdNr:=0; end; // rücksetzen, neuen Anfang suchen, ungültig
            end;
  //trace('#5: lfdnr='+stri(lfdnr));
          if LfdNr+PiAnzahl-1>9999
            then
              begin
  //trace('#5b: max');
                Vz.UnLock;
                Vz.SetQuickFlag(false);
                ms.Free;
                ZurInfo(gx('3167:Tagesmaximum erreicht!'));
                exit;
              end;
          if b=false
            then
              begin
  //trace('#5c: imposs');
                Vz.UnLock;
                Vz.SetQuickFlag(false);
                ms.Free;
                ZurInfo(gx('3168:Kein ausreichend großer Nummernbereich vorhanden!'));
                exit;
              end;
        end;
    if Assigned(Info) then Info.Up;
  //trace('#6: lfdnr='+stri(lfdnr));

    for k:=0 to PiAnzahl-1 do
      begin
        ms.Position:=k*Sizeof(Rec);
        ms.Read(Rec,Sizeof(Rec));
        NeuSnr:=Rec.snr;
        Rec.lfd:=LfdNr;
        ms.Position:=k*Sizeof(Rec);
        ms.Write(Rec,Sizeof(Rec));
  //trace('#7a: vor neusnr');
        Vz.InsertStrTemp(GetPiKey(NeuDat,LfdNr),NeuSnr);
  //trace('#7b: nach neusnr='+stri(neusnr));
        LfdNr:=LfdNr+1;
      end;
    Vz.Save;
    Vz.UnLock;
    Vz.SetQuickFlag(false);
  //trace('#8: ProbPiVz ok');
    if Assigned(Info) then Info.Up;

    if avkz then vz:=@AvProbenVz else  // ES 09.01.2016
    if pvkz then vz:=@PvProbenVz else vz:=@ProbenVz;
  //trace('#9: vz='+stri(Integer(Pointer(vz)))+' pvvz='+Stri(Integer(@PvProbenVz))+' pivz='+Stri(Integer(@ProbenVz)));
    Vz.Lock;
    for k:=0 to PiAnzahl-1 do
      begin
        ms.Position:=k*Sizeof(Rec);
        ms.Read(Rec,Sizeof(Rec));
        Vz.InsertStrTemp(GetProbenKey(NeuPnr,NeuDat,Rec.lfd),Rec.snr);
      end;
    Vz.Save;
    Vz.UnLock;
  //trace('#10: ProbenVz ok');
    if Assigned(Info) then Info.Up;
    zi:=0; zb:=0;

    if (pvkz=false) and (avkz=false)
      then PruefVz.Lock;
    for k:=0 to PiAnzahl-1 do
      begin
        zi:=zi+1;
        ms.Position:=k*Sizeof(Rec);
        ms.Read(Rec,Sizeof(Rec));

  //MD 29.07.2011 Beginn
        if Strip(Probe.HerkunftslandKz)='_' // Kennzeichen s. Kunde
          then
            Begin
              GetKunde(Probe.KundenNummer0,KuSatz);
              Probe.HerkunftslandKz := KuSatz.LandKz;
            End;
  //MD 29.07.2011 Ende

        Data:=Probe;
        Data.PILfd:=Rec.lfd;
        Data.PiDat:=NeuDat;
        SetStr('#'+Stri(k+1),Data.Charge1,Sizeof(Data.Charge1)); // eine Kennung einsetzen
        mNeuPI_List.Add(TProbe.Static_GetPI(Data));

  //trace('#11a: vor Proben schreiben');
        if avkz
          then
            begin
              fSeek(fAvProben,Rec.snr);
              fWrite(fAvProben,Data);
            end
          else
        if pvkz
          then
            begin
              fSeek(fPvProben,Rec.snr);
              fWrite(fPvProben,Data);
            end
          else
            begin
              fSeek(fProben,Rec.snr);
              // MS 15.02.2018 >>>
              // Nur für CSM-Import
              if prpUniLabModus then
              begin
                // Daten werden auf Wunsch von Frau Badenhoop vorbelegt.
                Produkt.Text := Trim(prpUniLab.srcMaster.DataSet.FieldByName('Artikelnummer').AsString + ' ' +
                                     prpUniLab.srcMaster.DataSet.FieldByName('ArtikelBez').AsString);
                SetStr(Produkt.Text,Data.Produkt,Sizeof(Data.Produkt));
                SetStr(Format('Probencode: %s - Artikelnummer: %s',
                              [prpUniLab.srcMaster.DataSet.FieldByName('SampleCode').AsString,
                              prpUniLab.srcMaster.DataSet.FieldByName('Artikelnummer').AsString] ),
                       Data.Charge1,Sizeof(Data.Charge1));
                SetStr('Artikelbezeichnung: ' + prpUniLab.srcMaster.DataSet.FieldByName('ArtikelBez').AsString,
                       Data.Charge2,Sizeof(Data.Charge2));
              end;
              // <<< MS 15.02.2018

              fWrite(fProben,Data);
              if prpUniLabModus then
              begin
                mProbeKey := GetPiKey(Data.PIDat,Data.PILfd);
                FUniLabSql.UpdateProbe(prpUniLab.grdMaster.DataSource.DataSet.FieldByName('ID').AsInteger,
                                       mProbeKey,
                                       TUniLabCSV.TStatus.Fertig);
              end;
              for i:=1 to MaxPruefAuftrag do
                if Data.PruefAuftrag[i].Art>0
                  then
                    begin
                      zb:=zb+1;
                      PrSatz:=PruefArr[i]^;
                      PrSatz.PiDat:=Data.PIDat;
                      PrSatz.PiLfd:=Data.PILfd;
                      PrSatz.ULfd:=i;   // hier evtl. eine interne Zählnummer einsetzen
                      PrSatz.Analyseart:=Data.PruefAuftrag[i].Art;
                      SetStr(KundenAuftrag,PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
                      InsertIntegerSatz(fPruef,i,sn);
                      // MS 13.02.2018 >>>
                      // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
//                      if prpUniLabModus then
//                        self.FUniLabSql.BestimmeGrenzen(prpUniLab.grdMaster.DataSource.DataSet.FieldByName('ID').AsInteger,14,Ansatz.Nummer,PrSatz,True)
//                      else
                      // <<< MS 13.02.2018
                      GetBestGrenzen(Data.PruefAuftrag[i].Art,PrSatz,True);      //MD 23.05.2012
                      fSeek(fPruef,sn);
                      // MS 22.03.2018 Beginn
                      PrSatz.StandardTextVerwenden := Byte(true);
                      // MS 22.03.2018 Ende
                      fWrite(fPruef,PrSatz);
                      PruefVz.InsertStrTemp(GetPruefKey(PrSatz.PiDat,PrSatz.PiLfd,PrSatz.ULfd),sn);
                      if prpUniLabModus then
                      begin
                        GetAnalyseart(PrSatz.Analyseart,mAnalyseSatz);
                        mCsmPara.Clear;
                        mCsmPara.Values['AnalyseArt'] := IntToStr(mAnalyseSatz.Nummer);
                        FUniLabSql.setPruefMasterData(prpUniLab.srcMaster.DataSet.FieldByName('ID').AsInteger,mCsmPara);
                      end;
                    end;
            end;
  //trace('#11b: nach Proben schreiben');
      end;
    if (pvkz=false) and (avkz=false)
      then
        begin
          PruefVz.Save;
          PruefVz.UnLock;
        end;
    if Assigned(Info) then Info.Up;
  //trace('#12: Pruefvz ok');

    ms.Position:=0*Sizeof(Rec);
    ms.Read(Rec,Sizeof(Rec));
    NeuSnr:=Rec.snr;
    LfdNr:=Rec.lfd;

    ms.Free;
    if Assigned(Info) then Info.Up;
    if Assigned(Info) then Info.Free;

    if zi>1
      then
        begin
          WinClr(gx('3169:Proben angelegt'));
          WinSet(gx('3170:Fertig.'));
          WinSet(sx2(gx('3171:Es wurden %1 Probensätze und %2 Prüfaufträge angelegt.'),Stri(zi),Stri(zb)));
          WinShowIcon(0,1,control);
        end;
    if avkz
      then
        begin

          //trace('#13: vor run AvProbeEinPrg');
          Application.CreateForm(TAvProbeEin,AvPrg);
          //PvPrg.MerkVereinbarungHwnd:=MerkVereinbarungHwnd;  // mitgeben, Fenster ist evtl. geöffnet
          AvPrg.Run(NeuPnr,NeuDat,LfdNr);
        end
      else
    if pvkz
      then
        begin
          //trace('#13: vor run PvProbeEinPrg');
          Application.CreateForm(TPvProbeEin,PvPrg);
          //PvPrg.MerkVereinbarungHwnd:=MerkVereinbarungHwnd;  // mitgeben, Fenster ist evtl. geöffnet
          PvPrg.Run(NeuPnr,NeuDat,LfdNr);
        end
      else
        begin
          //trace('#14: vor run ProbeEinPrg');
          Application.CreateForm(TProbeEin,Prg);
          // Neue PI-Nummer in die Liste eintragen
          TProbeEin.StaticNeuPI_List.AddStrings(mNeuPI_List);
          // Prg.MerkVereinbarungHwnd:=MerkVereinbarungHwnd;  // mitgeben, Fenster ist evtl. geöffnet
          Prg.Run(NeuPnr,
                  NeuDat,
                  LfdNr,
                  0,
                  false // aProbenBegleitscheinScanned1
                  )
        end;
  //trace('#15: gestartet');
    if prpUniLabModus then
    begin
      MessageAllForms(cUniLabRefresh,[]);
    end;
    Close;
  finally
    mNeuPI_List.Free;
    mAnalysenNrListe.Free;
    mSatzListe.Free;
    mCsmPara.Free;
  end;
end;

procedure TProbenVorabfrage.Fertig(Sender: TObject);
var snr,zz,NeuPnr,NeuSnr,LfdNr,control,j1,j2,i,j,k,sn,zi,zb,fl : integer;
    d,NeuDat : TTag;
    b,pvkz,avkz : boolean;
    Kundenauftrag : astring;
    st : string;
    KuSatz : KundenType;
    Probe : ProbenType;
    mSatzListe : TStringlist;
    AnSatz : AnalyseType;
    PrSatz : PruefType;
    GridAus : TGridAuswahl;
    GridEin : TGridEingabe;
    vz : ^TMVerz; // wahlweise einstellbar
    Stl : TStringlist;
    ms : TMemorystream;
    Rec : record lfd,snr : integer; end;
    Prg : TProbeEin;
    PvPrg : TPvProbeEin;
    AvPrg : TAvProbeEin;
    Info: TInfoTextanzeige;
    zsmSort: boolean;                                                           //XF 16.06.2014
    pZusmn: integer;                                                            //XF 16.06.2014
    mProbeKey : string;
    mAnalyseSatz : AnalyseType;
    mCsmPara,
    mAnalysenNrListe : TStringlist;
    mProbenArray : array of ProbenType;
    mEvalData : TEvalData;
    mKuSatz : KundenType;
    mProbe : TProbe;
    mProbenListe : TProbenListe;
    mProbeManager: TProbeManager;
    mProbenAnalysenListe: TProbenAnalysenListe;
    mNeuPI_List: TStringlist;
begin
  mCsmPara := TStringlist.Create;
  mSatzListe := TStringlist.Create;
  mAnalysenNrListe := TStringlist.Create;
  mEvalData := TEvalData.Create;
  Enabled := false;
  mProbeManager := TProbeManager.Create;
  mProbenAnalysenListe:= TProbenAnalysenListe.Create;
  mNeuPI_List:= TStringlist.Create;
  try
    mProbenListe := TProbenListe.Create();
    try
  //    if prpUniLabModus then
  //    begin
  //      CsmFertig;
  //      exit;
  //    end;
      SetLength(mProbenArray,1);
      Einpacken;
      pvkz:=PvKennzeichen.Checked;
      avkz:=ApiFlag;  // ES 09.01.2016
      if avkz then pvkz:=false;
      Main.NeueProbe:= True;                                                        //MD 15.11.2011

      // Jetzt Template belegen
      Probe:=Data;
      Kundenauftrag:=Strip(KundenauftragNr.Text);
      Main.gKundenauftrag := Kundenauftrag;                                         //MD 24.11.2011
      NeuPnr:=Probe.KundenNummer0;
      snr:=KundenNrVz.ReadInt(NeuPnr);
      if snr>0
        then
          begin
            LoadKunde(snr,KuSatz);
            if KuSatz.Sperrflag=2
              then
                begin
                  WinClr(gx('3141:Kunde ist noch "Vorläufig"'));
                  WinSet(gx('3142:Achtung !'));
                  WinSet(gx('3143:Bei diesem Kunden ist noch der Vorläufigkeitsvermerk im Kundensatz angehakt.'));
                  WinSet(gx('3144:Dieser muss zunächst verändert werden, damit die erste Probe eingegeben werden kann.'));
                  WinShowIcon(0,4,control);
                  exit;
                end;
            if KuSatz.Sperrflag=1
              then
                begin
                  WinClr(gx('3145:Achtung: Kunde mit Sperrkennzeichen'));
                  WinSet(gx('3146:Achtung !'));
                  WinSet(gx('3147:Bei diesem Kunden ist der Sperrvermerk im Stammsatz gesetzt !'));
                  WinSet(gx('3148:Soll die neue Probe dennoch angelegt werden ?'));
                  WinShowIcon(3,3,control);
                  if control<>0 then exit;
                end;
          end;

      begin
        if Length(produkt.Text) = 0
          then
            begin
              WinClr(gx('5477:Produkt fehlt'));
              WinSet(gx('5478:Sie haben noch keine Produktbezeichnung eingegeben!'));
              WinShowIcon(0,2,control);
              exit;
            end;
  // MS 04.10.2018 Beginn
  // Speicherung auch ohne Herkunftsland zulassen.
  //      if Herkunftsland.ItemIndex=0
  //        then
  //          begin
  //            WinClr(gx('5455:Herkunftsland fehlt'));
  //            WinSet(gx('5456:Sie haben noch kein Herkunftsland ausgewählt!'));
  //            WinShowIcon(0,2,control);
  //            exit;
  //          end;
  // MS 04.10.2018 Start
      //MD 08.04.2014 Beginn
        if cbVersenderLandKz.ItemIndex=0
          then
            begin
              WinClr(gx('5724:Versenderland fehlt'));
              WinSet(gx('5725:Sie haben noch kein Versenderland ausgewählt!'));
              WinShowIcon(0,2,control);
              exit;
            end;

      if Herkunftsland.ItemIndex=0
        then
          begin
            WinClr('Herkunftsland fehlt');
            WinSet('Sie haben noch kein Herkunftsland ausgewählt!');
            WinShowIcon(0,2,control);
            exit;
          end;
      //MD 08.04.2014 Ende
        if Length(Strip(Temperatur.Text)) = 0
          then
            begin
              WinClr(gx('5658:Eingangstemperatur fehlt'));
              WinSet(gx('5659:Sie haben die Eingabe der Eingangstemperatur vergessen!'));
              WinShowIcon(0,2,control);
              exit;
            end;
        if (Strip(Temperatur.Text) = 'RT') and not prpUniLabModus
          then
            begin
              WinClr(gx('5660:Eingangstemperatur RT i.O.'));
              WinSet(gx('5661:Ist die Eingangstemperatur "RT" i.O.?'));
              WinShowIcon(3,2,control);
              if control = 1 then exit;
            end;
       if (Probe.KundenNummer0=0) or (Valr(Probe.StrukturKey)=0) or (PiAnzahl=0)
          then
            begin
                // Nein -- Es handelt es sich hier um einen UniLab-Import.
                WinClr(gx('3149:Proben-Vorabfrage'));
                WinSet(gx('3150:Die Eingaben lassen keine Anlage von Probenerfassungen zu.'));
                WinSet(gx('3151:Möchten Sie den Eingabevorgang abbrechen ?'));
                WinShowIcon(3,3,control);
                if control=0 then Close;  // dieses Fenster schließen
                exit;
            end
        else
        begin
          if (pvkz=false) and (avkz=false) then
          begin
            // jetzt die Analysenarten abfragen
            if prpUniLabModus then
            begin
              // Aus den Import-Daten die Analyse-Nr. sammeln.
              FUniLabSql.holeAnalysenNummern(prpUniLab.srcMaster.DataSet.FieldByName('ID').AsInteger, mAnalysenNrListe);
              // Wenn keine Analyse-Nr. vorhanden ist, liegt ein Fehler vor.
              if mAnalysenNrListe.Count = 0 then
                raise Exception.CreateFmt('2-CSM -- In den ImportDaten mit der Master-ID: %d gibt es keine Analysen-Nummer!',
                                          [prpUniLab.srcMaster.DataSet.FieldByName('ID').AsInteger]);
            end;

            Application.CreateForm(TGridAuswahl,GridAus);
            try
              GridAus.Init(Calls.GetStrukturStringAusKey(Probe.StrukturKey));
              for i:=1 to MaxPruefAuftrag do
              begin
                Probe.PruefAuftrag[i].Art:=PruefArr[i]^.Analyseart;
                if prpUniLabModus then
                begin
                  { DONE : CSM-Import Probe.PruefAuftrag[i].Art bestimmen }
                  // Die gesammelten Analyse-Nr. in die Prüfaufträge übernehmen.
                  if mAnalysenNrListe.Count >= i then
                    Probe.PruefAuftrag[i].Art := ValI(mAnalysenNrListe[i-1]);
                end;
              end;

              GridAus.Vorbelegen(Probe,Probe);
              { DONE : prpUniLabModus aktivieren }
              if not prpUniLabModus then
                GridAus.ShowModal;
              GridAus.Auslesen(Probe);// alle gewünschten Analysenarten sind eingetragen
  //            if not isMengeOk(ValR(Data.Anzahl), getBenoetigeMenge(Data)) then
  //              exit;
            finally
              if prpUniLabModus then
                GridAus.Close;
              GridAus.Free;
            end;
         end;

         if KuSatz.Heristo then
         begin
           if not THeristoData.PruefeHeristoParameter(Probe)then
           begin
             LadisMessage(Format('Kunde "%s" benötigt die PB-Daten im Heristo-Format.'+#13#10+'Vorgang wird abgebrochen!',[Strip(KuSatz.Firma)]));
             exit;
           end;
         end;


            j:=0;
            for i:=1 to MaxPruefAuftrag do
              if Probe.PruefAuftrag[i].Art>0 then j:=j+1;
            if j>1 then
            begin
              // jetzt die Analysenarten als Wenn/Dann einstufen per Tabelle
              Application.CreateForm(TGridEingabe,GridEin);
              GridEin.Grid.ColCount:=2;
              GridEin.Grid.FixedCols:=1;
              GridEin.Grid.ColWidths[0]:=237;
              GridEin.Grid.ColWidths[1]:=60;
              GridEin.SetAnzahl(j);
              GridEin.Grid.Cells[0,0]:=gx('3152:Analyse');
              GridEin.Grid.Cells[1,0]:=gx('3153:WD-Stufe');
              for i:=1 to j do
                begin
                  GetAnalyseart(Probe.PruefAuftrag[i].Art,AnSatz);
    //                  GridEin.Grid.Cells[0,i]:=Strip(AnSatz.Kurztext);            //MD 04.03.2013
                  GridEin.Grid.Cells[0,i]:=Strip(AnSatz.Oberbegriff);           //MD 04.03.2013
                  GridEin.Grid.Cells[1,i]:='';
                end;
              GridEin.ShowModal;
              if GridEin.Ergebnis=1
                then
                  begin
                    zsmSort := true;                                            //XF 16.06.2014
                    Stl:=TStringlist.Create;
                    for i:=1 to j do
                    begin
                      Stl.Add(Rights('0'+Stri(ValNr(GridEin.Grid.Cells[1,i])),2)+
                              Stri(Probe.PruefAuftrag[i].Art));
                      //XF 16.06.2014 Beginnn
                      pZusmn := Probe.PruefAuftrag[i].Art div 10; // Test Nr. ohne version
                      if (pZusmn=1101997) or (pZusmn=1102999)
                        or  (pZusmn=1103016) or (pZusmn=1107579)                //XF 04.03.2015
                        or ( pZusmn=1108037) or (pZusmn=1303716) then
                        zsmSort := false;
                      //XF 16.06.2014 Ende
                    end;
                    //Stl.Sort;                                                 //XF 16.06.2014 (+1)
                    if zsmSort then                                             //XF 16.06.2014 (+1)
                      Stl.Sort;                                                 //XF 16.06.2014 (+1)
                    Clear(Probe.Pruefauftrag,Sizeof(Probe.PruefAuftrag));
                    Clear(Probe.WennDannTab,Sizeof(Probe.WennDannTab));
                    j1:=0; j2:=0;
                    for i:=0 to Stl.Count-1 do
                      if Vali(Copy(Stl[i],1,2))=0
                        then
                          begin
                            j1:=j1+1;
                            Probe.PruefAuftrag[j1].Art:=Vali(Copy(Stl[i],3,8));
                          end
                        else
                          begin
                            j2:=j2+1;
                            Probe.WennDannTab[j2].Art:=Vali(Copy(Stl[i],3,8));
                            Probe.WennDannTab[j2].WdWer:=Probe.ErfassKz;
                            Probe.WennDannTab[j2].WdGrp:=Vali(Copy(Stl[i],1,2));
                            Probe.WennDannTab[j2].WdDat:=Probe.PIDat;
                          end;
                    Stl.Free;
                  end;
              GridEin.Free;
            end;

            // jetzt Templates für PB anlegen und Schwermetalle abfragen
            for j1:=1 to MaxPruefAuftrag do
              if Probe.PruefAuftrag[j1].Art>0
                then      // jede Analysenart einzeln nacheinander abfragen
                  begin
                    PrSatz:=PruefArr[j1]^;
                    PrSatz.PiDat:=Probe.PIDat;
                    PrSatz.PiLfd:=Probe.PILfd;
                    PrSatz.ULfd:=j1;   // hier evtl. eine interne Zählnummer einsetzen
                    PrSatz.Analyseart:=Probe.PruefAuftrag[j1].Art;
                    SetStr(KundenAuftrag,PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
                    GetAnalyseart(Probe.PruefAuftrag[j1].Art,AnSatz);
                    PrSatz.Unterauftrag:=AnSatz.Unterauftrag;
                    PrSatz.UnterauftragWer:=0;
    //MD 04.11.2011 Beginn
                    if (PrSatz.Unterauftrag = 1)
                      then
                        begin
                          Unterauftragnehmer_ermitteln(PrSatz, Data.KundenNummer0, AnSatz.Nummer);
                        end;
    //MD 04.11.2011 Ende
                    PrSatz.Akkreditiert:=AnSatz.Akkreditiert; // ergänzt 20.06.11

                    d:=DatumVali(Datum);
                    if prpUniLabModus then
                      i := self.prpUniLab.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger
                    else
                      i := cStandardTerminTage;

                    // Vorläufiger Wert
                    // Wird weiter unten nochmal geprüft und evtl. geändert.
                    // Siehe "TProbe.StaticEvalLetztenTermin"
                    Probe.PruefAuftrag[j1].TerminDat:= TKalenderData.KalkTermin(AnSatz.Nummer,d,DatumVali(IntTerminDatum.Text),i);

                    Stl:=TStringlist.Create;
                    for i:=1 to AnSatz.AnzahlWerte do
                      if AnSatz.Teil[i].FixListeNr>0
                        then
                          begin
                            st:=Stri(AnSatz.Teil[i].FixListeNr);
                            if Stl.IndexOf(st)=-1 then Stl.Add(st);
                          end;
                    if Stl.Count>0
                      then   // prüfen, ob Schwermetalle zunächst ausgewählt werden müssen
                        begin
                          { DONE -cCSM : FUniLabSql.loadSaetze }
                          if prpUniLabModus then
                          begin
                            mSatzListe.Clear;
                            FUniLabSql.loadSaetze(prpUniLab.grdMaster.DataSource.DataSet.FieldByName('ID').AsInteger, mSatzListe);
                            mSatzListe.Add('4');    // Probenvorbereitung Mikrobiologie
                          end;

                          for k:=0 to Stl.Count-1 do
                            begin
                              zz:=0;
                              fl:=ValNr(Stl[k]);    // jetzt Liste fl prüfen, ob bereits belegt
                              for i:=1 to AnSatz.AnzahlWerte do
                                if AnSatz.Teil[i].FixListeNr=fl then zz:=zz+1;
                              if zz>0 then
                              begin
                                if prpUniLabModus and (zz = 9)then
                                begin
                                  mSatzListe.Clear;
                                  mSatzListe.Add('6'); // Ende des Auftrages
                                end;
                                SchwermetalleFragen(fl,AnSatz,PrSatz, mSatzListe, prpUniLabModus);  // in PrSatz merken
                              end;
                            end;
                        end;
                    Stl.Free;
                    PruefArr[j1]^:=PrSatz;
                  end;
          end; // Ende der Analysenarten-Abfrage

          TProbenTermin.StaticSetzeAlleTermine( Probe,
                                                d,
                                                cStandardTerminTage);

            if not prpUniLabModus then
            begin
              // jetzt eine endgültige OK-Abfrage
              WinClr(gx('3154:Probeneingang Kontrolle'));
              WinSet(gx('3155:Kontrolle: ')+Stri(PiAnzahl)+gx('3156: Proben anlegen'));
              if pvkz then WinSet(gx('3157:PV: Es handelt sich um vorläufige Proben ohne Analysenarten.'));
              if avkz then WinSet('API: Es handelt sich um vorläufige Proben ohne Prüfauftrag.');  // ES 09.01.2016
              WinSet('');
              WinSet(gx('3158:Mit JA wird das Anlegen der Datensätze gestartet.'));
              WinSet(gx('3159:Mit NEIN gelangen Sie noch einmal zur Eingabe zurück.'));
              WinSet(gx('3160:Sollen die ')+Stri(PIAnzahl)+gx('3161: Proben jetzt wirklich angelegt werden ?'));
              WinShowIcon(1,3,control);
              if (control=0) and (PiAnzahl>=50)
                then
                  begin
                    WinClr(gx('3162:Probeneingang 2.Kontrolle'));
                    WinSet(gx('3163:Achtung!'));
                    WinSet('');
                    WinSet(gx('3164:Es sollen sehr viele Probendatensätze angelegt werden: ')+Stri(PiAnzahl));
                    WinSet(gx('3165:Ist das so gewollt ?'));
                    WinShowIcon(3,3,control);
                  end;
              if control<>0 then exit;  // nochmal überlegen
            end;
          end;
      // hier ist die Entscheidung getroffen, alles so anzulegen, wie es im Speicher steht

    //trace('#1-ok: Anz='+Stri(PiAnzahl));
      if PiAnzahl>5
        then
          begin
            Application.CreateForm(TInfoTextanzeige,Info);
            Info.SetMax(6,sx1(gx('3166:Die %1 Proben werden jetzt angelegt.'),Stri(PiAnzahl)));
          end
        else Info:=nil;
      NeuDat:=Probe.PIDat;
      ms:=TMemorystream.Create;
      for k:=0 to PiAnzahl-1 do
        begin
          if avkz
            then InsertIntegerSatz(fAvProben,NeuPnr,NeuSnr)
            else
          if pvkz
            then InsertIntegerSatz(fPvProben,NeuPnr,NeuSnr)
            else InsertIntegerSatz(fProben,NeuPnr,NeuSnr);  // belegt neuen Speicher
          Clear(Rec,Sizeof(Rec));
          Rec.snr:=NeuSnr;
          ms.Write(Rec,Sizeof(Rec));
        end;
      if Assigned(Info) then Info.Up;
    //trace('#2: MJ='+GiveMonatStr(GetMjAusDat(NeuDat)));

      OpenArchiv(GetMjAusDat(NeuDat));
      if avkz then
        vz:=@AvProbPiVz
      else     // ES 09.01.2016
        if pvkz then
          vz:=@PvProbPiVz
        else
          vz:=@ProbPiVz;
    //trace('#3: vz='+stri(Integer(Pointer(vz)))+' pvvz='+Stri(Integer(@PvProbPiVz))+' pivz='+Stri(Integer(@ProbPiVz)));
//      Vz.SetQuickFlag(true);
      Vz.Lock(true);
      try
      //trace('#4: lock');
        LfdNr:=0;
        if PiAnzahl>0
          then
            begin
              j1:=0; b:=false;
              for k:=1 to 9999 do   // oder 9999, s.u.
                begin
      //trace('#4a: vor read');
                  i:=Vz.ReadStr(GetPiKey(NeuDat,k));   // im offenen Teil suchen
      //trace('#4b: nach read');
                  if (pvkz=false) and (avkz=false) and (i=0)
                    then i:=ArProbPiVz.ReadStr(GetPiKey(NeuDat,k)); // im Archiv weitersuchen
      //trace('#4c: nach read-arprobpivz');
                  if i=0
                   then
                    begin
                      if j1=0 then LfdNr:=k;
                      j1:=j1+1;
                      if j1>=PiAnzahl then begin b:=true; break; end;// fertig, ausreichende Anzahl vorhanden
                    end
                   else begin j1:=0; LfdNr:=0; end; // rücksetzen, neuen Anfang suchen, ungültig
                end;
      //trace('#5: lfdnr='+stri(lfdnr));
              if LfdNr+PiAnzahl-1>9999
                then
                  begin
      //trace('#5b: max');
                    ms.Free;
                    ZurInfo(gx('3167:Tagesmaximum erreicht!'));
                    exit;
                  end;
              if b=false
                then
                  begin
      //trace('#5c: imposs');
                    ms.Free;
                    ZurInfo(gx('3168:Kein ausreichend großer Nummernbereich vorhanden!'));
                    exit;
                  end;
            end;
        if Assigned(Info) then Info.Up;
      //trace('#6: lfdnr='+stri(lfdnr));

        for k:=0 to PiAnzahl-1 do
          begin
            ms.Position:=k*Sizeof(Rec);
            ms.Read(Rec,Sizeof(Rec));
            NeuSnr:=Rec.snr;
            Rec.lfd:=LfdNr;
            ms.Position:=k*Sizeof(Rec);
            ms.Write(Rec,Sizeof(Rec));
      //trace('#7a: vor neusnr');
            Vz.InsertStrTemp(GetPiKey(NeuDat,LfdNr),NeuSnr);
      //trace('#7b: nach neusnr='+stri(neusnr));
            LfdNr:=LfdNr+1;
          end;
        Vz.Save;
      finally
        Vz.UnLock(false);
      end;
    //trace('#8: ProbPiVz ok');
      if Assigned(Info) then Info.Up;

      if avkz then vz:=@AvProbenVz else  // ES 09.01.2016
      if pvkz then vz:=@PvProbenVz else vz:=@ProbenVz;
    //trace('#9: vz='+stri(Integer(Pointer(vz)))+' pvvz='+Stri(Integer(@PvProbenVz))+' pivz='+Stri(Integer(@ProbenVz)));
      Vz.Lock;
      try
        for k:=0 to PiAnzahl-1 do
          begin
            ms.Position:=k*Sizeof(Rec);
            ms.Read(Rec,Sizeof(Rec));
            Vz.InsertStrTemp(GetProbenKey(NeuPnr,NeuDat,Rec.lfd),Rec.snr);
          end;
        Vz.Save;
      finally
        Vz.UnLock;
      end;
    //trace('#10: ProbenVz ok');
      if Assigned(Info) then Info.Up;
      zi:=0; zb:=0;

      if (pvkz=false) and (avkz=false)
        then PruefVz.Lock;

      for k:=0 to PiAnzahl-1 do
      begin
        zi:=zi+1;
        ms.Position:=k*Sizeof(Rec);
        ms.Read(Rec,Sizeof(Rec));

  //MD 29.07.2011 Beginn
        if Strip(Probe.HerkunftslandKz)='_' // Kennzeichen s. Kunde
          then
            Begin
              GetKunde(Probe.KundenNummer0,KuSatz);
              Probe.HerkunftslandKz := KuSatz.LandKz;
            End;
  //MD 29.07.2011 Ende

        Data:=Probe;
        Data.PILfd:=Rec.lfd;
        Data.PiDat:=NeuDat;
        Data.PBSpracheEx := KuSatz.PBSprache;
        SetStr('#'+Stri(k+1),Data.Charge1,Sizeof(Data.Charge1)); // eine Kennung einsetzen
  //trace('#11a: vor Proben schreiben');
        if avkz then
        begin
          fSeek(fAvProben,Rec.snr);
          fWrite(fAvProben,Data);
        end
        else if pvkz then
        begin
          fSeek(fPvProben,Rec.snr);
          fWrite(fPvProben,Data);
        end
        else
        begin
          fSeek(fProben,Rec.snr);
          if prpUniLabModus
          then begin
            Produkt.Text := Trim(prpUniLab.srcMaster.DataSet.FieldByName('Artikelnummer').AsString + ' ' +
                                 prpUniLab.srcMaster.DataSet.FieldByName('ArtikelBez').AsString);
            SetStr(Produkt.Text,Data.Produkt,Sizeof(Data.Produkt));
            SetStr(Format('Probencode: %s - Artikelnummer: %s',
                          [prpUniLab.srcMaster.DataSet.FieldByName('SampleCode').AsString,
                           prpUniLab.srcMaster.DataSet.FieldByName('Artikelnummer').AsString] ),
                   Data.Charge1,Sizeof(Data.Charge1));
            SetStr('Artikelbezeichnung: ' + prpUniLab.srcMaster.DataSet.FieldByName('ArtikelBez').AsString,
                   Data.Charge2,Sizeof(Data.Charge2));
          end;//if

          fWrite(fProben,Data);
          mNeuPI_List.Add(TProbe.Static_GetPI(Data));

          if prpUniLabModus
          then begin
            mProbeKey := GetPiKey(Data.PIDat,Data.PILfd);
            FUniLabSql.UpdateProbe(prpUniLab.grdMaster.DataSource.DataSet.FieldByName('ID').AsInteger,
                                   mProbeKey,
                                   TUniLabCSV.TStatus.Fertig);
          end;
          mProbe := TProbe.Create;
          mProbe.KundenListe.Add(TKunde.Create(KuSatz));
          mProbenListe.Add(mProbe);

          for i:=1 to MaxPruefAuftrag do
          begin
            if Data.PruefAuftrag[i].Art>0 then
            begin
              zb:=zb+1;
              PrSatz:=PruefArr[i]^;
              PrSatz.PiDat:=Data.PIDat;
              PrSatz.PiLfd:=Data.PILfd;
              PrSatz.ULfd:=i;   // hier evtl. eine interne Zählnummer einsetzen
              PrSatz.Analyseart:=Data.PruefAuftrag[i].Art;
              SetStr(KundenAuftrag,PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
              InsertIntegerSatz(fPruef,i,sn);
              // MS 13.02.2018 >>>
              // Laut Frau Kuhnert sollen doch unsere Grenzen verwendet werden.
  //                      if prpUniLabModus then
  //                        self.FUniLabSql.BestimmeGrenzen(prpUniLab.grdMaster.DataSource.DataSet.FieldByName('ID').AsInteger,14,Ansatz.Nummer,PrSatz,True)
  //                      else
              // <<< MS 13.02.2018
              GetBestGrenzen(Data.PruefAuftrag[i].Art,PrSatz,True);      //MD 23.05.2012
              fSeek(fPruef,sn);
              // MS 22.03.2018 Beginn
              PrSatz.StandardTextVerwenden := Byte(true);
              // MS 22.03.2018 Ende
              fWrite(fPruef,PrSatz);
              PruefVz.InsertStrTemp(GetPruefKey(PrSatz.PiDat,PrSatz.PiLfd,PrSatz.ULfd),sn);

              TEvalDB.StaticAddPruefsatz(PrSatz, mEvalData.PruefListe, TAktion.akKeine, Trim(Strip(Zugriff.Vorname)+' '+Strip(Zugriff.Nachname)));
              mProbenAnalysenListe.AddProbenAnalyse(GetPIKey(Data.PIDat,Data.PILfd),
                                                    i, // ulfd
                                                    KuSatz.Nummer,
                                                    Data.PruefAuftrag[i]
                                                   );

              if prpUniLabModus then
              begin
                GetAnalyseart(PrSatz.Analyseart,mAnalyseSatz);
                mCsmPara.Clear;
                mCsmPara.Values['AnalyseArt'] := IntToStr(mAnalyseSatz.Nummer);
                FUniLabSql.setPruefMasterData(prpUniLab.srcMaster.DataSet.FieldByName('ID').AsInteger,mCsmPara);
              end;//if
            end;//if
          end; //for
          mProbe.LadisProbe := Data;
        end;//else
    //trace('#11b: nach Proben schreiben');
      end;//for

      mProbeManager.SpeicherProbenAnalyse(mProbenAnalysenListe);

      if (pvkz=false) and (avkz=false)
        then
          begin
            PruefVz.Save;
            PruefVz.UnLock;
          end;

      if Assigned(Info) then Info.Up;
    //trace('#12: Pruefvz ok');

      ms.Position:=0*Sizeof(Rec);
      ms.Read(Rec,Sizeof(Rec));
      NeuSnr:=Rec.snr;
      LfdNr:=Rec.lfd;
      ms.Free;

      for I := 0 to mProbenListe.Count-1 do
      begin
        mProbeManager.SpeicherProbeEx(  mProbenListe[i].GetPI
                                       ,now
                                       ,ZugriffKomplettName
                                       ,Strip(Data.Charge3) //aProduktbezeichnung3
                                       ,'' // aHoneytraceBatch
                                       ,0 // aPruefauftragGedrucktAm
                                       ,TConvertDatum.StaticIntDateToDateTime(mProbenListe[i].LadisProbe.PIDat)
                                       ,mProbenListe[i].LadisProbe.PILfd
                                       ,mProbenListe[i].LadisProbe.KundenNummer0
                                       ,mProbenListe[i].LadisProbe.KundenNummer1
                                       ,mProbenListe[i].LadisProbe.KundenNummer2
                                       ,mProbenListe[i].LadisProbe.KopieNr
                                       ,Strip(mProbenListe[i].LadisProbe.StrukturKey)
                                       ,mProbenListe[i].LadisProbe.Abgeschlossen
                                       ,mProbenListe[i].LadisProbe.Gesamtergebnis
                                       ,mProbenListe[i].LadisProbe.VorlaeufigKz
                                       ,TConvertDatum.StaticIntDateToDateTime(mProbenListe[i].LadisProbe.PVDat)
                                       ,TConvertDatum.StaticIntDateToDateTime(mProbenListe[i].LadisProbe.TerminDat)
                                       ,ZeitStri(mProbenListe[i].LadisProbe.TerminZeit)
                                       ,mProbenListe[i].LadisProbe.PVLfd
                                       ,mProbenListe[i].LadisProbe.ErfassKz
                                       ,TConvertDatum.StaticIntDateToDateTime(mProbenListe[i].LadisProbe.ProbenEingang)
                                       ,TConvertDatum.StaticIntDateToDateTime(mProbenListe[i].LadisProbe.VerfallDat)
                                       ,mProbenListe[i].LadisProbe.EingangPer
                                       ,mProbenListe[i].LadisProbe.Verpackung
                                       ,Strip(mProbenListe[i].LadisProbe.Anzahl)
                                       ,Strip(mProbenListe[i].LadisProbe.Temperatur)
                                       ,Strip(mProbenListe[i].LadisProbe.Sichtpruefung)
                                       ,mProbenListe[i].GetInfo
                                       ,Strip(mProbenListe[i].LadisProbe.Produkt)
                                       ,Strip(mProbenListe[i].LadisProbe.Charge1)
                                       ,Strip(mProbenListe[i].LadisProbe.Charge2)
                                       ,Strip(mProbenListe[i].LadisProbe.Charge3)
                                       ,Strip(mProbenListe[i].LadisProbe.Probenentnahme)
                                       ,Strip(mProbenListe[i].LadisProbe.IntFirma)
                                       ,Strip(mProbenListe[i].LadisProbe.IntLandKz)
                                       ,mProbenListe[i].LadisProbe.LagerraumKz
                                       ,Strip(mProbenListe[i].LadisProbe.HerkunftslandKz)
                                       ,Strip(mProbenListe[i].LadisProbe.IntKopierGrund)
                                       ,mProbenListe[i].GetPA_Bemerkung
                                       ,mProbenListe[i].GetHistorie
                                       ,Strip(mProbenListe[i].LadisProbe.VersenderLandKz)
                                       ,mProbenListe[i].LadisProbe.Sicherung
                                       ,Strip(mProbenListe[i].LadisProbe.Siegelnummer)
                                       ,mProbenListe[i].LadisProbe.ProbLagerZeit);
      end;//for

      for I := 0 to mProbenListe.Count-1 do
      begin
        TPrognose.StaticDoPrognose(mProbenListe[i],
                                   Zugriff.Nummer,
                                   false // false ->  // Ohne Prognose-Protokoll
                                   );

        mEvalData.Probe.LadisProbe := mProbenListe[i].LadisProbe;
        // Hier werden jetzt nur noch die Proben versendet.
        SendMessage(Application.MainFormHandle,
                    cOnEvalDB_Call,
                    Integer(mEvalData),
                    0);
        // Prüfsätze nicht nochmal versenden
        mEvalData.PruefListe.Clear;
      end;//for

      if Assigned(Info) then Info.Up;
      if Assigned(Info) then Info.Free;

      if zi>1
        then
          begin
            WinClr(gx('3169:Proben angelegt'));
            WinSet(gx('3170:Fertig.'));
            WinSet(sx2(gx('3171:Es wurden %1 Probensätze und %2 Prüfaufträge angelegt.'),Stri(zi),Stri(zb)));
            WinShowIcon(0,1,control);
          end;
      if avkz
        then
          begin

            //trace('#13: vor run AvProbeEinPrg');
            Application.CreateForm(TAvProbeEin,AvPrg);
            //PvPrg.MerkVereinbarungHwnd:=MerkVereinbarungHwnd;  // mitgeben, Fenster ist evtl. geöffnet
            AvPrg.Run(NeuPnr,NeuDat,LfdNr);
          end
        else
      if pvkz
        then
          begin
            //trace('#13: vor run PvProbeEinPrg');
            Application.CreateForm(TPvProbeEin,PvPrg);
            //PvPrg.MerkVereinbarungHwnd:=MerkVereinbarungHwnd;  // mitgeben, Fenster ist evtl. geöffnet
            PvPrg.Run(NeuPnr,NeuDat,LfdNr);
          end
        else if not prpUniLabModus then
          begin
            //trace('#14: vor run ProbeEinPrg');
            Application.CreateForm(TProbeEin,Prg);
            // Neue PI-Nummer in die Liste eintragen
            TProbeEin.StaticNeuPI_List.AddStrings(mNeuPI_List);
            Prg.Run(NeuPnr,
                    NeuDat,
                    LfdNr,
                    0,
                    false // aProbenBegleitscheinScanned1
                    );
          end;
    //trace('#15: gestartet');
      if prpUniLabModus then
      begin
        MessageAllForms(cUniLabRefresh,[]);
      end;

      Close;
    finally
      FreeAndNil(mProbenListe);
    end;
  finally
    if Assigned(mNeuPI_List)then
      FreeAndNil(mNeuPI_List);

    if Assigned(mProbenAnalysenListe)then
      FreeAndNil(mProbenAnalysenListe);

    if Assigned(mProbeManager)then
      FreeAndNil(mProbeManager);

    if Assigned(mEvalData)then
      FreeAndNil(mEvalData);

    if Assigned(mAnalysenNrListe)then
      FreeAndNil(mAnalysenNrListe);

    if Assigned(mSatzListe)then
      FreeAndNil(mSatzListe);

    if Assigned(mCsmPara)then
      FreeAndNil(mCsmPara);

    Enabled := true;
  end;
end;

procedure TProbenVorabfrage.Abbruch(Sender: TObject);
begin
  Close;
end;

procedure TProbenVorabfrage.FormClose(Sender: TObject;
                                 var Action: TCloseAction);
begin
  if Assigned(FprpUniLab) then
    FprpUniLab.prpProbVor1MsgHandle := 0;
  MerkScreenPosition(self,WFix.Probe2Koord);
  Application.OnHint:=nil; //MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TProbenVorabfrage.Run;
var i,j : integer;
    Pnr:integer;
    st : string;
    //StrukturSatz : StrukturType;
    Stl : TStringlist;
    mMatchAuswahl : TMatchAuswahl;
begin
  Pnr:=ValNr(KundeNr.Text);
  GetKunde(Pnr,KuSatz);
  if KuSatz.Sperrflag=1         // 1=gesperrter 2=vorläufiger Kunde wird nicht erfasst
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
  if KuSatz.Sperrflag=2         // 1=gesperrter 2=vorläufiger Kunde wird nicht erfasst
    then
      begin
        WinClr(gx('5378:Probe für vorläufigen Kunden'));
        WinSet(sx1(gx('5379:Der Kunde %1 ist noch vorläufig.'),Strip(KuSatz.KKuerzel)));
        WinShowIcon(0,2,i);
        Close;
        exit;
      end;

  if KuSatz.Deaktiviert=1         // erweitert am 2.9.06
    then
      begin
        WinClr(gx('3172:Probe für deaktivierten Kunden'));
        WinSet(gx('3173:Der Kunde ')+Strip(KuSatz.KKuerzel)+gx('3174: ist z.Zt. deaktiviert.'));
        WinSet(gx('3175:Soll er wieder aktiviert werden?'));
        WinShowIcon(1,3,i);
        if i=0
          then
            begin
              i:=KundenNrVz.ReadInt(Pnr);
              LoadKunde(i,KuSatz);
              KuSatz.Deaktiviert:=0;
              SaveKunde(i,KuSatz);
            end
          else begin Close; exit; end;
      end;
  if Pnr>0
    then
//MD 01.12.2011 Beginn
      begin
         KundeNr.Text:=Stri(Pnr)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
         if KuSatz.ProbLagerZeit > 0 then ProbLagerZeit.Text := stri(KuSatz.ProbLagerZeit);
      end
//MD 01.12.2011 Ende
    else KundeNr.Text:='';
  PiDatLabel.Caption:=gx('3176:Datum : ')+DatumStri(PiDat);

  Stl:=TStringList.Create;
  GetStlFromBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
  if Stl.Count=0
    then
      begin
        //Vereinbarungen1.Enabled:=false;
        //Vereinbarungen2.Enabled:=false;
      end
    else
      if (Data.PruefAuftrag[1].Art=0) and MitNebenfenster then
        Vereinbarungen1Click(nil);

  Stl.Clear;

  calls.GetZusatzStl(5,Stl, True);  // Land
  Herkunftsland.Items.Clear;
  Herkunftsland.Items.Add(gx('3177:- undefiniert -'));
//  Herkunftsland.Items.Add('unbekannt');
  Herkunftsland.Items.Add('_ '+gx('3178:siehe Kunde'));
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
  Herkunftsland.ItemIndex:=0;
//MD 08.04.2014
  cbVersenderLandKz.Items.Clear;
  cbVersenderLandKz.Items.Add(gx('3177:- undefiniert -'));
//  cbVersenderLandKz.Items.Add('unbekannt');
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
            cbVersenderLandKz.Items.Add(st);
          end;
    end;
  cbVersenderLandKz.ItemIndex:=0;
//MD 08.04.2014
  IntLand.Items.Clear;
  IntLand.Items.AddStrings(Herkunftsland.Items);
  IntLand.ItemIndex:=0;
  LagerraumStl:=TStringlist.Create;
  GetZusatzStl(1,LagerraumStl, True);
  FLagerraumCSM := '';
  for i:=0 to LagerraumStl.Count-1 do
    begin
      st:=LagerraumStl[i];
      st:=GetStringAbschnitt(st,0);
      if (Length(st)>0) and pruefLagerraum(st) then
      begin
        if Pos('gekühlt',lowercase(st)) > 0 then
          FLagerraumCSM := st;
        Lagerraum.Items.Add(st);
      end;
    end;
  Lagerraum.ItemIndex:=0;

  GetZusatzStl(6,Stl, True); // Verpackung
  Verpackung.Items.Clear;
  Verpackung.Items.Add('');
  Verpackung.Items.AddStrings(Stl);
  Verpackung.ItemIndex:=0;
  GetZusatzStl(7,Stl, True); // VerschlussSicherung
  Sicherung.Items.Clear;
  Sicherung.Items.Add('');
  Sicherung.Items.AddStrings(Stl);
  Sicherung.ItemIndex:=0;
  GetZusatzStl(8,Stl, True); // Transporteure
  EingangPer.Items.Clear;
  EingangPer.Items.Add('');
  EingangPer.Items.AddStrings(Stl);
  EingangPer.ItemIndex:=0;
  if Fix.FixData.VorgabeSicherung>0
    then SuchIndexOfBoxInt(Sicherung,Fix.FixData.VorgabeSicherung);
  if Fix.FixData.VorgabeLagerort>0
    then SuchIndexOfBoxInt(Lagerraum,Fix.FixData.VorgabeLagerort);
  Sichtpruefung.Text:=Strip(Fix.FixData.VorgabeSicht);
  Temperatur.Text:=Strip(Fix.FixData.VorgabeTemp);

  i:=Zugriff.Nummer;
  if (i<=0) and (ValNr(LizPrgNummer)=9999) then i:=1; // meine Nummer
  ErfassKuerzel.Text:=Stri(i)+' '+GetMitarbeiterKuerzel(i);

  Stl.Free;
  EingangAmExit(nil);
  IntTerminDatumExit(nil);

  MaxIn:=0;
  SetFeld(KundeNr,-1,0);
  SetFeld(Struktur,-1,0);
  SetFeld(KundenauftragNr,-1,0);
  SetFeld(Produkt,-1,0);
  SetFeld(EingangAm,1,0);
  SetFeld(EingangPer,1,0);
  SetFeld(IntTerminDatum,2,4);
  SetFeld(IntTerminZeit,2,6);
  SetFeld(Herkunftsland,1,0);
  SetFeld(cbVersenderLandKz,1,0);  // ES 09.01.2016
  SetFeld(Verpackung,1,0);
  SetFeld(Anzahl,1,0);
  SetFeld(Sicherung,1,0);
  SetFeld(Sichtpruefung,1,0);
  SetFeld(IntFirma,1,0);
  SetFeld(IntLand,1,0);
  SetFeld(Probenentnahme,1,0);
  SetFeld(Lagerraum,1,0);
  SetFeld(Temperatur,1,0);
  SetFeld(AnzahlPis,-1,3);
  SetFeld(ProbLagerZeit,1,0);                                                   //MD 01.12.2011

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  if prpUniLabModus then
  begin
    KundeNr.Text:=Stri(prpUniLab.srcMaster.DataSet.FieldByName('KundenNr').AsInteger);
    Produkt.Text := Trim(prpUniLab.srcMaster.DataSet.FieldByName('Artikelnummer').AsString + ' ' +
                         prpUniLab.srcMaster.DataSet.FieldByName('ArtikelBez').AsString);
    Herkunftsland.Text := 'DE';
    HerkunftslandExit(Herkunftsland);
    cbVersenderLandKz.Text := 'DE';
    HerkunftslandExit(cbVersenderLandKz);
    Temperatur.Text := 'RT';
    Lagerraum.ItemIndex := Max(0,Lagerraum.Items.IndexOf(FLagerraumCSM));
    EingangPer.ItemIndex := 8;
    Application.CreateForm(TMatchAuswahl,mMatchAuswahl);
    try
      mMatchAuswahl.Init(14,0);
      mMatchAuswahl.SuchGrid.Row := 13;
      mMatchAuswahl.SuchGrid.OnDblClick(mMatchAuswahl.SuchGrid);
      Struktur.Text:= mMatchAuswahl.SuchStr;
    finally
      mMatchAuswahl.Free;
    end;
  end;

  if ValNr(KundeNr.Text)=0
    then ActiveControl:=KundeNr
    else ActiveControl:=Struktur;

  StatusZeile.Panels.Items[1].Text:='';
  if not prpUniLabModus then
    Show;
end;

procedure TProbenVorabfrage.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TProbenVorabfrage.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('3179:Werte eingeben'));
end;

procedure TProbenVorabfrage.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
  Application.OnHint:=nil;
end;

procedure TProbenVorabfrage.IntTerminDatumExit(Sender: TObject);
var j, mFeiertage : integer;
    d : TTag;
    mVonStr, mBisStr : string;
begin
  d:=DatumVali(FormDatum(IntTerminDatum.Text));
  if (d=0)
    then
      begin
        if Assigned(prpUniLab)
        and(prpUniLab.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger > 0)
        then j := prpUniLab.srcKonfig.DataSet.FieldByName('Fertig_Tage').AsInteger
        else j:= cStandardTerminTage;

        IntTerminDatum.Text:= DatumStri(TKalenderData.KalkTermin(0,DatumValI(DateToStr(now)),d,j));
      end;
end;


procedure TProbenVorabfrage.EingangAmExit(Sender: TObject);
begin
  EingangAm.Text:=FormDatum(EingangAm.Text);
  if DatumVali(EingangAm.Text)=0 then EingangAm.Text:=Datum;
  if DatumTest(EingangAm.Text)=0 then EingangAm.Text:=Datum;
end;

procedure TProbenVorabfrage.FormDestroy(Sender: TObject);
var i : integer;
begin
  FreeAndNil(LagerraumStl);
  for i:=1 to MaxPruefAuftrag do Dispose(PruefArr[i]);
  //if MerkVereinbarungHwnd<>0                stehen lassen, Wi 25.05.11
  //  then PostMessage(MerkVereinbarungHwnd,WM_USER+1,11,0);
end;

procedure TProbenVorabfrage.Vereinbarungen1Click(Sender: TObject);
var Stl : TStringlist;
    Memo : TMemotext;
begin
  Application.CreateForm(TMemotext,Memo);
  Memo.InfoLabel.Caption:=gx('3180:Folgende Vereinbarungen bestehen mit diesem Kunden:');
  Memo.Caption:=gx('3181:Vereinbarungen');
  Memo.TextFeld.Color:=$80FFFF; //clYellow;
  Stl:=TStringlist.Create;
  GetStlFromBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
  Memo.Textfeld.Lines.Clear;
  Memo.Textfeld.Lines.AddStrings(Stl);
  Stl.Free;
  Memo.Init;  // muss später selbst geschlossen werden
  MerkVereinbarungHwnd:=Memo.Handle;
  self.BringToFront; // das aktuelle Fenster bleibt aktiv!
end;

procedure TProbenVorabfrage.HerkunftslandExit(Sender: TObject);
var i : integer;
    st : string;
    mCombo : TComboBox;
begin
  // MS 27.11.2017 Beginn
//  VORHER:
//  st:=Strip(Herkunftsland.Text);                 // BR  Brasilien
//  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
//  st:=Ups(st);
//  if Copy(st,1,1)='_'
//    then st:='_'  // siehe Kunde
//    else
//      if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
//  Herkunftsland.ItemIndex:=0;
//  if Length(st)>0
//    then
//      begin
//        for i:=1 to Herkunftsland.Items.Count-1 do
//          if st=Ups(Copy(Herkunftsland.Items[i],1,Length(st)))
//            then begin Herkunftsland.ItemIndex:=i; break; end;
//      end;
//  NACHHER:
  mCombo := TComboBox(Sender);
  st:=Strip(mCombo.Text);                 // BR  Brasilien
  i:=Pos(' ',st); if i>0 then Delete(st,i,255);
  st:=Ups(st);
  if Copy(st,1,1)='_'
    then st:='_'  // siehe Kunde
    else
      if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  mCombo.ItemIndex:=0;
  if Length(st)>0
    then
      begin
        for i:=1 to mCombo.Items.Count-1 do
          if st=Ups(Copy(mCombo.Items[i],1,Length(st)))
            then begin mCombo.ItemIndex:=i; break; end;
      end;

  // MS 27.11.2017 Ende
end;

{s.d.g.}
end.

