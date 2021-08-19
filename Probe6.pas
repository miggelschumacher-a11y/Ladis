{i i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 24.06.2003
  Die Erfassung einer Probe.}

//Historie:
//MD 16.12.2011 Int. Länderkennzeichen bei PV- Probe initialisieren
//MD 10.02.2012 TerminZeit nicht auf Null setzen
//MD 05.10.2012 Doppelte Analysenarten bei Nachuntersuchungen möglich

unit Probe6;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Menus,
  Typen, Sonstig,Calls,NeuFrage,NetzIO,DruFrage, CheckLst;

type
  TPvProbeEin = class(TForm)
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
    PageControl1: TPageControl;
    TabEingang: TTabSheet;
    TabBemerkung: TTabSheet;
    InfoMemo: TMemo;
    Label5: TLabel;
    EingangAm: TEdit;
    Label6: TLabel;
    EingangPer: TComboBox;
    Label7: TLabel;
    Verpackung: TComboBox;
    Label8: TLabel;
    Label9: TLabel;
    Anzahl: TEdit;
    Label1: TLabel;
    LagerInfo1: TLabel;
    Label13: TLabel;
    Sichtpruefung: TEdit;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Charge2: TEdit;
    Label11: TLabel;
    Probenentnahme: TEdit;
    TabErgebnis: TTabSheet;
    ErgebnisGrid: TStringGrid;
    ErgebnisPopup: TPopupMenu;
    Infoanzeigen1: TMenuItem;
    Aktualisieren1: TMenuItem;
    Label29: TLabel;
    IntAenderGrund: TEdit;
    Vereinbarungen1: TButton;
    NameLabel1: TLabel;
    NameLabel2: TLabel;
    KundePopup: TPopupMenu;
    KundeAendern1: TMenuItem;
    Kundenstammdaten1: TMenuItem;
    Sicherung: TComboBox;
    KundenAuftragsnummer1: TMenuItem;
    Herkunftsland: TComboBox;
    Label30: TLabel;
    TabNachuntersuchung: TTabSheet;
    TabWennDann: TTabSheet;
    Label21: TLabel;
    WdAktivierenButton: TButton;
    Label28: TLabel;
    Lagerraum: TComboBox;
    Temperatur: TEdit;
    EtikettDruckenButton: TButton;
    WeitereSerieButton: TButton;
    Vereinbarungen2: TButton;
    weitereAenderungen1: TMenuItem;
    WdGrid: TStringGrid;
    Label24: TLabel;
    IntFirma: TEdit;
    Label25: TLabel;
    Label26: TLabel;
    IntLand: TComboBox;
    LeftButton: TSpeedButton;
    RightButton: TSpeedButton;
    StrukturLabel: TLabel;
    IntTerminDatum: TEdit;
    Label19: TLabel;
    IntTerminZeit: TEdit;
    Label10: TLabel;
    NuGrid: TStringGrid;
    Label4: TLabel;
    LagerInfo2: TLabel;
    Label27: TLabel;
    Label35: TLabel;
    Button1: TButton;
    Label12: TLabel;
    ErfassKuerzel: TEdit;
    procedure UnterauftragTeminBelegen(j:integer; AnSatz:AnalyseType);
    procedure Load;
    procedure Einpacken(MitAnlegen:boolean);
    function  StrukturAuswahl : integer;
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
    procedure WeitereProbeButtonClick(Sender: TObject);
    procedure NameLabel0DblClick(Sender: TObject);
    procedure KundenEingabe(KuNr : integer);
    procedure EingangAmExit(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure Infoanzeigen1Click(Sender: TObject);
    procedure Aktualisieren1Click(Sender: TObject);
    procedure Vereinbarungen1Click(Sender: TObject);
    procedure KundeAendern1Click(Sender: TObject);
    procedure Kundenstammdaten1Click(Sender: TObject);
    procedure NameLabel0ContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure NuAm1DblClick(Sender: TObject);
    procedure WdAktivierenButtonClick(Sender: TObject);
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure LagerraumChange(Sender: TObject);
    procedure EtikettDruckenButtonClick(Sender: TObject);
    procedure IntTerminDatumExit(Sender: TObject);
    procedure RightButtonClick(Sender: TObject);
    procedure NuGridSelectCell(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure Button1Click(Sender: TObject);
    procedure HerkunftslandExit(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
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
    MitNebenfenster : boolean;
    PopUpKunr : integer;
    BelegeSorteNeu : boolean;
  public
    { Public-Deklarationen }
    MerkVereinbarungHwnd : Hwnd;
    ParentHandle : Hwnd;
  end;


implementation

uses Druck1, Funktion, Kunden2, Auswert, Combo, Match, MemoText, GridEin, SelEin, TextEin;

{$R *.DFM}

procedure TPvProbeEin.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TPvProbeEin.UnterauftragTeminBelegen(j:integer; AnSatz:AnalyseType);
var d,k : integer;
    st : string;
    Stl : TStringlist;
begin
  if Data.PruefAuftrag[j].TerminDat=0
    then
            begin
              Stl:=TStringlist.Create;
              GetStlFromBuffer(AnSatz.Unterauftragnehmer,Sizeof(AnSatz.Unterauftragnehmer),Stl);
              if Stl.Count>0
                then st:=GetStringAbschnitt(Stl[0],1)
                else st:='';
              Stl.Free;
              k:=Vali(st);
              d:=DatumVali(Datum); // heute eingetragen
              if Data.PIDat>d then d:=Data.PIDat; // für morgen eingetragen
              if k=0
                then d:=Data.TerminDat
                else
              if Pos(gx('3049:WT'),Ups(st))>0
                then
                  begin
                    while k>0 do
                      begin
                        d:=d+1; if DatumTest(DatumStri(d)) in [1..5] then k:=k-1;
                      end;
                  end
                else
                  begin
                    while k>0 do
                      begin
                        d:=d+1; if DatumTest(DatumStri(d)) in [1..7] then k:=k-1;
                      end;
                  end;
              Data.PruefAuftrag[j].TerminDat:=d;
//              Data.PruefAuftrag[j].TerminZeit:=0;                             //MD 10.02.2012
            end;

end;

procedure TPvProbeEin.Load;
var i : integer;
    st : string;
    Stl : TStringlist;
    Struktur : StrukturType;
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
  LoadPvProbe(snr,Data);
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

  Sichtpruefung.Text:=Strip(Data.Sichtpruefung);
  if Length(Sichtpruefung.Text)=0 then Sichtpruefung.Text:=Strip(Fix.FixData.VorgabeSicht);
  IntTerminDatum.Text:=DatumStri(Data.TerminDat);
  IntTerminZeit.Text:=ZeitStri(Data.TerminZeit);
  IntFirma.Text:=Strip(Data.IntFirma);
//  SuchIndexOfBoxStr(IntLand,Strip(Data.IntLandKz));                           //MD 16.12.2011
//MD 16.12.2011 Beginn
  st:=Strip(Data.IntLandKz);
  if Length(st)=0
    then IntLand.ItemIndex:=0
    else SuchIndexOfBoxStr(Intland,st);
  if Intland.ItemIndex<0
    then Intland.ItemIndex:=0;
//MD 16.12.2011 Ende

  for i:=1 to 10 do
    begin
      NuGrid.Cells[0,i]:=Stri(i)+'.';
      NuGrid.Cells[1,i]:=GiveNuLab(i);
      GetZusatz(izuNuAngefordert,Data.NachuntersuchTab[i].NachPer,ZuSatz);
      if Data.NachuntersuchTab[i].NachPer=0
        then st:=''
        else st:=Stri(Data.NachuntersuchTab[i].NachPer)+' '+Strip(ZuSatz.TextD);
      NuGrid.Cells[2,i]:=st;
      if Data.NachuntersuchTab[i].NachAm=0
        then st:=''
        else st:=DatumStri(Data.NachuntersuchTab[i].NachAm);
      NuGrid.Cells[3,i]:=st;
      if Data.NachuntersuchTab[i].NachWer=0
        then st:=''
        else st:=Stri(Data.NachuntersuchTab[i].NachWer)+' '+
                 calls.GetMitarbeiterKuerzel(Data.NachuntersuchTab[i].NachWer);
      NuGrid.Cells[4,i]:=st;
      if Data.NachuntersuchTab[i].TerminDat=0
        then st:=''
        else st:=DatumStri(Data.NachuntersuchTab[i].TerminDat);
      NuGrid.Cells[5,i]:=st;
      if Data.NachuntersuchTab[i].TerminZeit>0
        then st:=ZeitStri(Data.NachuntersuchTab[i].TerminZeit)
        else st:='';
      NuGrid.Cells[6,i]:=st;
    end;

  for i:=1 to 20 do
    begin
      WdGrid.Rows[i].Clear;
      WdGrid.Cells[0,i]:=Stri(i)+'.';
      if Data.WennDannTab[i].Art>0
        then
          begin
            GetAnalyseart(Data.WennDannTab[i].Art,AnSatz);
            WDGrid.Cells[1,i]:=Stri(Data.WennDannTab[i].WdGrp);
            WDGrid.Cells[2,i]:=Stri(Data.WennDannTab[i].Art)+' '+Strip(AnSatz.Oberbegriff);
            WDGrid.Cells[3,i]:=DatumStri(Data.WennDannTab[i].WdDat);
            WDGrid.Cells[4,i]:=Stri(Data.WennDannTab[i].WdWer)+' '+GetMitarbeiterKuerzel(Data.WennDannTab[i].WdWer);
            if Data.WennDannTab[i].TerminDat>0
              then WDGrid.Cells[5,i]:=DatumStri(Data.WennDannTab[i].TerminDat);
            if Data.WennDannTab[i].TerminZeit>0
              then WDGrid.Cells[6,i]:=ZeitStri(Data.WennDannTab[i].TerminZeit);
          end;
    end;

  IntAenderGrund.Text:=Strip(Data.IntKopierGrund);

  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.Infos,Sizeof(Data.Infos),Stl);
  InfoMemo.Lines.Clear;
  InfoMemo.Lines.AddStrings(Stl);
  Stl.Free;

  Data.Gesamtergebnis:=0;
  Data.Abgeschlossen:=0;   // kann niemals abgeschlossen sein ohne Ergebnis

  LoadStruktur(StrukturVz.ReadStr(Data.StrukturKey),Struktur);
  st:=Strip(Struktur.Kuerzel);
  StrukturLabel.Caption:=gx('3050:Bereich: ')+calls.GetStrukturString(Struktur)+' '+st;
end;

procedure TPvProbeEin.Einpacken(MitAnlegen:boolean);
var i,j : integer;
    st : string;
    Stl : TStringlist;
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
      Stl.Sort;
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
              if Vali(Copy(Stl[j],4,2))=Data.PruefAuftrag[i].WennDannTabNr
                then Data.PruefAuftrag[i].WennDannTabNr:=j+1;  // neue Zuordnung an j.Stelle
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
  SetStr(Temperatur.Text,Data.Temperatur,Sizeof(Data.Temperatur));
  Data.Sicherung:=ValNr(Sicherung.Text);
  SetStr(SichtPruefung.Text,Data.SichtPruefung,Sizeof(Data.SichtPruefung));
  Data.LagerraumKz:=ValNr(Lagerraum.Text);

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
  Data.TerminDat:=DatumVali(IntTerminDatum.Text);
  Data.TerminZeit:=ZeitVali(IntTerminZeit.Text);
  if (Data.TerminDat=0)
    then
      begin
        j:=5;  // 5 Werktage als Standard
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
    then  // ungültig, noch nicht ausgewählt
    else
      if Copy(st,1,1)='_'
      then st:='_'  // siehe Kunde
      else
        if (Copy(st,1,1)<'A') or (Copy(st,1,1)>'Z') then st:='';  // kein gültiges Kennzeichen
  SetStr(st,Data.IntLandKz,Sizeof(Data.IntLandKz)); // nur die Kennung speichern
  SetStr(IntAenderGrund.Text,Data.IntKopierGrund,Sizeof(Data.IntKopierGrund));
  for i:=1 to 10 do
    SetNU(i,NuGrid.Cells[2,i],NuGrid.Cells[3,i],NuGrid.Cells[4,i],NuGrid.Cells[5,i],NuGrid.Cells[6,i]);

  for i:=1 to 20 do
    begin
      Data.WennDannTab[i].WdGrp:=ValNr(WDGrid.Cells[1,i]);
      Data.WennDannTab[i].Art:=ValNr(WDGrid.Cells[2,i]);
      Data.WennDannTab[i].WdDat:=DatumVali(FormDatum(WDGrid.Cells[3,i]));
      SetStr(WDGrid.Cells[4,i],Data.WennDannTab[i].WdWer,Sizeof(Data.WennDannTab[i].WdWer));
      Data.WennDannTab[i].TerminDat:=DatumVali(FormDatum(WDGrid.Cells[5,i]));
      Data.WennDannTab[i].TerminZeit:=ZeitVali(WDGrid.Cells[6,i]);
    end;

  Stl:=TStringlist.Create;
  Stl.AddStrings(InfoMemo.Lines);
  SetStlToBuffer(Data.Infos,Sizeof(Data.Infos),Stl);
  Stl.Free;
end;

procedure TPvProbeEin.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  MerkListboxNummern:=nil;
  MerkListboxUnterauftrag:=nil;
  LagerraumStl:=nil;
  MerkVereinbarungHwnd:=0;
  ParentHandle:=0;
  MitNebenfenster:=true;
  BelegeSorteNeu:=true;
  NetJobNr:=AddJob(self,gx('3051:Erfassung eines Probeneingangs'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Probe2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('3052:Job ')+stri(NetJobNr);
end;

procedure TPvProbeEin.JobAustragen(Sender: TObject; var Action: TCloseAction);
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
end;

procedure TPvProbeEin.SaveButtonClick(Sender: TObject);
var i,j,k : integer;
begin
  //if TabErgebnis.Visible   evtl. doch möglich
  //  then begin ZurInfo('Sie haben nichts eingegeben, deshalb ist nichts zu speichern.'); exit; end;
  if Sender=nil
    then Einpacken(false)
    else Einpacken(true);
  if CheckZugriff(69)=false
    then
      begin
        if StrCmp(Data,Merk,Sizeof(Merk))<>0
          then ZurInfo(gx('3053:Zum Speichern der Probendaten haben Sie keine Berechtigung.'));
        Load;
        Merk:=Data;
        exit;
      end;
  k:=0;
  for i:=1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art>0
      then
        for j:=i+1 to MaxPruefAuftrag do
          if (Data.PruefAuftrag[j].Art=Data.PruefAuftrag[i].Art) and (Data.PruefAuftrag[j].NachuntersuchNr = Data.PruefAuftrag[i].NachuntersuchNr) then k:=j; //MD 05.10.2012
  if k>0
    then
      begin
        ZurInfo(gx('3054:Die Analyse in Zeile ')+Stri(k)+gx('3055: ist doppelt vorhanden !'));
      end;

  SavePvProbe(snr,Data);
  Merk:=Data;       // gespeicherten Zustand merken
  Load;
end;

procedure TPvProbeEin.Abbruch(Sender: TObject);
var control : integer;
begin
  if Sender<>nil
   then
   begin
    if CheckZugriff(69)=false
      then Load
      else Einpacken(false);

    if StrCmp(Data,Merk,Sizeof(Merk))<>0
     then
      begin
        WinClr(gx('3056:Änderungen verwerfen ?'));
        WinSet(gx('3057:Sie haben Änderungen im Datensatz vorgenommen.'));
        WinSet(gx('3058:Sollen diese verworfen werden ?'));
        WinShowIcon(3,3,control);
        if control<>0 then exit;
      end;
   end;
  if Length(Strip(Merk.Produkt))=0
    then
      begin
        WinClr(gx('3059:Leeren Datensatz entfernen?'));
        WinSet(sx1(gx('3060:Der Datensatz %1 ist leer.'),cxPV+GetPiKey(Merk.PiDat,Merk.PiLfd)));
        WinSet(gx('3062:Soll er wieder gelöscht werden ?'));
        WinShowIcon(1,3,control);
        if control=0
          then
            begin
              PvProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer0,Merk.PiDat,Merk.PiLfd),snr);
              if Merk.KundenNummer1>0
                then PvProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer1,Merk.PiDat,Merk.PiLfd),snr);
              if Merk.KundenNummer2>0
                then PvProbenVz.DeleteStr(GetProbenKey(Merk.KundenNummer2,Merk.PiDat,Merk.PiLfd),snr);
              PvProbPiVz.DeleteStr(GetPiKey(Merk.PiDat,Merk.PiLfd),snr);
              DeleteDatenSatz(fPvProben,snr);
              Produkt.Text:='';
            end;
      end;
  StatusZeile.Panels.Items[0].Text:='';
  NetUnLock(fPvProben,snr,NetJobNr);
  Close;
end;

procedure TPvProbeEin.Fertig(Sender: TObject);
var i,j,k : integer;
    st : string;
begin
  SaveButtonClick(Sender);   // speichert und legt Prüfdatensätze an
  Merk:=Data;
  st:=Herkunftsland.Text;
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  if (Copy(st,1,1)<>'_') or (Length(st)=0)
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
  Abbruch(nil);
  //NetUnlock(fPvProben,snr,NetJobNr);
  //Close;
end;

function TPvProbeEin.StrukturAuswahl : integer;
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

procedure TPvProbeEin.Run(Pnr:integer; Dat:TTag; LfdNr:integer);
var i,j : integer;
    st : string;
    //AnSatz : AnalyseType;
    Struktur : StrukturType;
    Stl : TStringlist;
begin
  AktPnr:=Pnr;
  AktDat:=Dat;
  AktLfd:=LfdNr;
  LoadKunde(KundenNrVz.ReadInt(AktPnr),KuSatz);
  if KuSatz.Deaktiviert=1         // erweitert am 2.9.06
    then
      begin
        WinClr(gx('3063:Probe für deaktivierten Kunden'));
        WinSet(sx1(gx('3064:Der Kunde %1 ist z.Zt. deaktiviert.'),Strip(KuSatz.KKuerzel)));
        WinSet(gx('3066:Soll er wieder aktiviert werden?'));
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
  Caption:=cxPV+GetPiKey(AktDat,AktLfd)+gx('3068: von ')+Strip(KuSatz.KKuerzel);
  NameLabel0.Caption:=gx('3069:Kunde: ')+Stri(AktPnr)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
  DatumLabel.Caption:=gx('3070:Datum : ')+DatumStri(AktDat);
  snr:=PvProbenVz.ReadStr(GetProbenKey(AktPnr,AktDat,AktLfd));
  if snr=0
    then
      begin
        if CheckZugriff(69)=false then begin Close; exit; end;
        InsertDatenSatz(fPvProben,AktPnr,snr);
        PvProbenVz.InsertStr(GetProbenKey(AktPnr,AktDat,AktLfd),snr);  // hier nur 1.Kunde
        PvProbPiVz.InsertStr(GetPiKey(AktDat,AktLfd),snr);
        Clear(Data,Sizeof(Data));
        Data.KundenNummer0:=AktPnr;
        Data.PIDat:=AktDat;
        Data.PILfd:=AktLfd;
        SavePvProbe(snr,Data);
      end;

  //snr:=ProbenVz.ReadStr(GetProbenKey(AktPnr,AktDat,AktLfd)); nicht nochmal neu
  if snr=0 then begin Close; exit; end; // Zugriff geht nicht oder sonstwas
  if NetLock(fPvProben,snr,NetJobNr)=false
    then   // nur bei offenen PIs sperren
      begin
        Close;
        exit;      // keine Korrektur möglich wegen Netzwerksperre
      end;

  LoadPvProbe(snr,Data);
  if Valr(Data.StrukturKey)=0
    then
      begin
        i:=StrukturAuswahl;
        LoadStruktur(i,Struktur);
        Data.StrukturKey:=Struktur.Kennung;
        SavePvProbe(snr,Data);

        if Valr(Data.StrukturKey)=0  // ohne Struktur wird der Datensatz gelöscht
          then
            begin
              PvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd),snr);
              if Data.KundenNummer1>0
                then PvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1,Data.PiDat,Data.PiLfd),snr);
              if Data.KundenNummer2>0
                then PvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2,Data.PiDat,Data.PiLfd),snr);
              PvProbPiVz.DeleteStr(GetPiKey(Data.PiDat,Data.PiLfd),snr);
              DeleteDatenSatz(fPvProben,snr);
              StatusZeile.Panels.Items[0].Text:='';
              NetUnLock(fPvProben,snr,NetJobNr);
              Close;
              exit;
            end;
      end;

  MerkListboxNummern:=TStringlist.Create;
  MerkListboxUnterauftrag:=TStringlist.Create;
  Stl:=TStringList.Create;
  calls.GetZusatzStl(izuHerkunftsland,Stl, True);  // Land
  Herkunftsland.Items.Clear;
  Herkunftsland.Items.Add(gx('3071:- undefiniert -'));
  Herkunftsland.Items.Add('_ '+gx('3072:siehe Kunde'));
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
  GetZusatzStl(izuLagerraum,LagerraumStl, True);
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
  NuGrid.ColCount:=7;
  NuGrid.ColWidths[0]:=19;
  NuGrid.ColWidths[1]:=162;
  NuGrid.ColWidths[2]:=60;
  NuGrid.ColWidths[3]:=90;
  NuGrid.ColWidths[4]:=98;
  NuGrid.ColWidths[5]:=61;
  NuGrid.ColWidths[6]:=42;
  NuGrid.Cells[0,0]:=gx('3073:lfd.');
  NuGrid.Cells[1,0]:=gx('3074:Analyse');
  NuGrid.Cells[2,0]:=gx('3075:angefordert');
  NuGrid.Cells[3,0]:=gx('3076:aufgenommen am');
  NuGrid.Cells[4,0]:=gx('3077:aufgenommen von');
  NuGrid.Cells[5,0]:=gx('3078:Termin');
  NuGrid.Cells[6,0]:=gx('3079:Zeit');

  WdGrid.RowCount:=21;
  WdGrid.ColCount:=7;
  WdGrid.ColWidths[0]:=19;
  WdGrid.ColWidths[1]:=40;
  WdGrid.ColWidths[2]:=182;
  WdGrid.ColWidths[3]:=90;
  WdGrid.ColWidths[4]:=98;
  WdGrid.ColWidths[5]:=61;
  WdGrid.ColWidths[6]:=42;
  WdGrid.Cells[0,0]:=gx('3080:lfd.');
  WdGrid.Cells[1,0]:=gx('3081:Gruppe');
  WdGrid.Cells[2,0]:=gx('3082:Analysenart');
  WdGrid.Cells[3,0]:=gx('3083:aufgenommen am');
  WdGrid.Cells[4,0]:=gx('3084:aufgenommen von');
  WdGrid.Cells[5,0]:=gx('3085:Termin');
  WdGrid.Cells[6,0]:=gx('3086:Zeit');

  ErgebnisGrid.ColCount:=12;                                                    //MD 30.08.2012
  ErgebnisGrid.ColWidths[0]:=18;
  ErgebnisGrid.ColWidths[1]:=120;
  ErgebnisGrid.ColWidths[2]:=40;
  ErgebnisGrid.ColWidths[3]:=40;
  ErgebnisGrid.ColWidths[4]:=78;
  ErgebnisGrid.ColWidths[5]:=42;
  ErgebnisGrid.ColWidths[6]:=23;                                                //MD 30.08.2012
  ErgebnisGrid.ColWidths[7]:=20;
  ErgebnisGrid.ColWidths[8]:=67+20+30;
  ErgebnisGrid.ColWidths[9]:=29;
  ErgebnisGrid.ColWidths[10]:=21;
  ErgebnisGrid.ColWidths[11]:=23;

  ErgebnisGrid.Cells[1,0]:=gx('3087:Analyse');
  ErgebnisGrid.Cells[2,0]:=gx('3088:Status');
  ErgebnisGrid.Cells[3,0]:=gx('3089:Ergebnis');
  ErgebnisGrid.Cells[4,0]:=gx('3090:Termin');
  ErgebnisGrid.Cells[5,0]:=cxPA+gx('3091:-Nr.');
  ErgebnisGrid.Cells[6,0]:=gx('5664:AB');                                       //MD 30.08.2012
  ErgebnisGrid.Cells[7,0]:=gx('3092:Ku');
  ErgebnisGrid.Cells[8,0]:=gx('3093:Ku-Auftr.-Nr');
  ErgebnisGrid.Cells[9,0]:=gx('3094:Korr.');
  ErgebnisGrid.Cells[10,0]:=gx('3095:NU');
  ErgebnisGrid.Cells[11,0]:=gx('3096:WD');

  Stl.Clear;
  GetStlFromBuffer(KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen),Stl);
  if Stl.Count=0
    then
      begin
        Vereinbarungen1.Enabled:=false;
        Vereinbarungen2.Enabled:=false;
      end
    else
      if (Data.PruefAuftrag[1].Art=0) and MitNebenfenster
        then Vereinbarungen1Click(nil);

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
  SetFeld(NuGrid   ,1,9);
  SetFeld(WdGrid   ,2,9);

  SetFeld(IntAenderGrund,3,0);
  SetFeld(ErgebnisGrid,4,9);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=Produkt;
  PageControl1.ActivePageIndex:=0;

  StatusZeile.Panels.Items[1].Text:='';

  Load;
  Merk:=Data;
  KundeAendern1Click(nil);
  if Data.PruefAuftrag[1].Art>0
    then
      begin
        PageControl1.ActivePage:=TabErgebnis;  // es gibt ein Ergebnis
        ActiveControl:=ErgebnisGrid;
        ErgebnisGrid.Row:=1;
        for i:=1 to MaxPruefAuftrag do
          if Data.PruefAuftrag[i].Art>0 then ErgebnisGrid.Row:=i;
      end;
  Show;
end;

procedure TPvProbeEin.Checkinput(Sender: TObject; Control:integer);
var i,j,k,d,AktIn : integer;
    st : string;
    AnSatz : AnalyseType;
    ZuSatz : ZusatztextType;
    MitSatz : ZugriffType;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if Sender=NuGrid
            then
              begin
                st:=NuGrid.Cells[NuGrid.Col,NuGrid.Row];
                case NuGrid.Col of
                 1 : begin
                       GetAnalyseart(ValNr(st),AnSatz);
                       st:=Stri(AnSatz.Nummer)+' '+Strip(AnSatz.Oberbegriff);
                     end;
                 2 : begin
                       calls.GetZusatz(izuNuAngefordert,ValNr(st),Zusatz);
                       st:=Stri(ZuSatz.Nummer)+' '+Strip(ZuSatz.TextD);
                     end;
                 3 : begin
                       st:=FormDatum(st);
                       if DatumTest(st)=0 then st:='';
                       if DatumVali(st)=0 then st:='';
                     end;
                 4 : begin
                       k:=ValNr(st);
                       if k=0 then k:=Zugriff.Nummer;
                       if k=-1 then k:=1; // das bin ich
                       GetZugriff(k,MitSatz);
                       if MitSatz.Nummer>0 then st:=Stri(MitSatz.Nummer)+' '+Strip(MitSatz.Kuerzel) else st:='';
                     end;
                 5 : begin
                       if (Pos('T',Ups(st))>0) or (Pos('D',Ups(st))>0) then j:=ValNr(st) else j:=0;
                       if j=0
                         then
                           begin
                             st:=FormDatum(st);
                             if DatumTest(st)=0 then st:='';
                             if DatumVali(st)=0 then st:='';
                           end;
                       if (DatumVali(st)=0) and (j=0) then j:=5; // 5 Tage vorgeben
                       if j>0
                         then
                           begin
                             st:=NuGrid.Cells[3,NuGrid.Row];
                             d:=DatumVali(FormDatum(st));
                             repeat
                               d:=d+1;
                               if DatumTest(DatumStri(d)) in [1..5] then j:=j-1;
                             until j=0;
                             st:=DatumStri(d);
                           end;
                     end;
                 6 : begin
                       i:=ZeitVali(st);
                       if i>0
                         then st:=ZeitStri(i)
                         else st:='';
                     end;
                end;
                NuGrid.Cells[NuGrid.Col,NuGrid.Row]:=st;
                if NuGrid.Col<6
                  then NuGrid.Col:=NuGrid.Col+1
                  else begin NuGrid.Col:=1; if NuGrid.Row<11 then NuGrid.Row:=NuGrid.Row+1; end;
                exit;
              end;
          if Sender=WdGrid
            then
              begin
                st:=WdGrid.Cells[WdGrid.Col,WdGrid.Row];
                case WdGrid.Col of
                 2 : begin
                       GetAnalyseart(ValNr(st),AnSatz);
                       st:=Stri(AnSatz.Nummer)+' '+Strip(AnSatz.Oberbegriff);
                     end;
                 3,5 : begin
                         st:=FormDatum(st);
                         if DatumTest(st)=0 then st:='';
                         if DatumVali(st)=0 then st:='';
                       end;
                 4 : begin
                       k:=ValNr(st);
                       if k=0 then k:=Zugriff.Nummer;
                       if k=-1 then k:=1; // das bin ich
                       GetZugriff(k,MitSatz);
                       if MitSatz.Nummer>0 then st:=Stri(MitSatz.Nummer)+' '+Strip(MitSatz.Kuerzel) else st:='';
                     end;
                 6 : begin
                       i:=ZeitVali(st);
                       if i>0
                         then st:=ZeitStri(i)
                         else st:='';
                     end;
                end;
                WdGrid.Cells[WdGrid.Col,WdGrid.Row]:=st;
                if WdGrid.Col<6
                  then WdGrid.Col:=WdGrid.Col+1
                  else begin WdGrid.Col:=1; if WdGrid.Row<21 then WdGrid.Row:=WdGrid.Row+1; end;
                exit;
              end;
          if Sender=InfoMemo then exit;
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

procedure TPvProbeEin.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TPvProbeEin.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TPvProbeEin.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TPvProbeEin.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TPvProbeEin.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('3097:Erfassung der vorläufigen Probe ')+cxPV+GetPiKey(AktDat,AktLfd));
  if PageControl1.ActivePage=TabErgebnis then Load;
end;

procedure TPvProbeEin.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
end;

procedure TPvProbeEin.WeitereProbeButtonClick(Sender: TObject);
var LfdNr,NeuSnr : integer;
    Prg : TPvProbeEin;
    nData : ProbenType;
begin
  if CheckZugriffT(68)=false
    then
      begin
        Load;
        Merk:=Data;
        exit;
      end;

  SaveButtonClick(Sender);
  LfdNr:=Data.PILfd;
  repeat
    LfdNr:=LfdNr+1;
    NeuSnr:=PvProbPiVz.ReadStr(GetPiKey(Data.PIDat,LfdNr));
  until (NeuSnr=0) or (LfdNr=9999);
  nData:=Data;
  nData.PiLfd:=LfdNr;
  InsertIntegerSatz(fPvProben,nData.KundenNummer0,NeuSnr);  // belegt neuen Speicher
  PvProbenVz.InsertStr(GetProbenKey(nData.KundenNummer0,nData.PIDat,LfdNr),NeuSnr);
  if nData.KundenNummer1>0
    then PvProbenVz.InsertStr(GetProbenKey(nData.KundenNummer1,nData.PIDat,LfdNr),NeuSnr);
  if nData.KundenNummer2>0
    then PvProbenVz.InsertStr(GetProbenKey(nData.KundenNummer2,nData.PIDat,LfdNr),NeuSnr);
  PvProbPiVz.InsertStr(GetPiKey(nData.PIDat,LfdNr),NeuSnr);
  Blank(nData.Charge1,Sizeof(nData.Charge1));
  Blank(nData.Charge2,Sizeof(nData.Charge2));
  Clear(nData.Pruefauftrag,Sizeof(nData.Pruefauftrag));
  SavePvProbe(NeuSnr,nData);
  PbAnlegen(nData.PiDat,nData.PiLfd);
  ActJob(NetJobNr,self);

  Application.CreateForm(TPvProbeEin,Prg);
  Prg.MitNebenfenster:=false;
  Prg.Run(nData.KundenNummer0,nData.PiDat,nData.PILfd); // mit Hauptkunde aufrufen
end;

procedure TPvProbeEin.NameLabel0DblClick(Sender: TObject);
begin
  if Sender=NameLabel0 then KundenEingabe(Data.KundenNummer0);
  if Sender=NameLabel1 then KundenEingabe(Data.KundenNummer1);
  if Sender=NameLabel2 then KundenEingabe(Data.KundenNummer2);
end;

procedure TPvProbeEin.KundenEingabe(KuNr : integer);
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

  snr:=KundenNrVz.ReadInt(KuNr);
  if snr=0
    then
      begin
        InsertIntegerSatz(fKunden,KuNr,snr);
        KundenNrVz.InsertInt(KuNr,snr);
        Clear(KuSatz,Sizeof(KuSatz));
        SetStr(gx('3100:unbekannt'),KuSatz.KKuerzel,Sizeof(KuSatz.KKuerzel));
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

procedure TPvProbeEin.EingangAmExit(Sender: TObject);
begin
  EingangAm.Text:=FormDatum(EingangAm.Text);
  if DatumVali(EingangAm.Text)=0 then EingangAm.Text:=Datum;
  if DatumTest(EingangAm.Text)=0 then EingangAm.Text:=Datum;
end;

procedure TPvProbeEin.PageControl1Change(Sender: TObject);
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
        if (MerkVereinbarungHwnd=0) and MitNebenfenster and Vereinbarungen1.Enabled
          then Vereinbarungen1Click(nil);    // neu ab 06.06.06
      end;
end;

procedure TPvProbeEin.Infoanzeigen1Click(Sender: TObject);
var Drucker : TDru;
begin
  Drucker:=TDru.Create(Main.CurrentConString);
  Drucker.Titel:=gx('3101:Info zu einer Probe');
  with Drucker do
    begin
      Reset(0);
      StartPage(2,0,0);
      PrintStand(gx('3102:Alle Infos über eine PV-Probe'));
      SetSchrift(38,0,0,'');
      PrintXY(1,5,gx('3103:Proben-Nr.   : ')+GetPiKey(Data.PIDat,Data.PiLfd));
      PrintXY(61,5,gx('3104:Satz-Nr. ')+Stri(PvProbenVz.ReadStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd))));
      PrintXY(1,7,gx('3105:Kunden-Nr.   : ')+Stri(Data.KundenNummer0));
      if Data.KundenNummer1>0 then Printword(' + '+Stri(Data.KundenNummer1));
      if Data.KundenNummer2>0 then Printword(' + '+Stri(Data.KundenNummer2));
      PrintXY(1,8,gx('3106:Struktur     : ')+calls.GetStrukturStringAusKey(Data.StrukturKey));
      Preview;
    end;
  Drucker.Free;
end;

procedure TPvProbeEin.Aktualisieren1Click(Sender: TObject);
begin
  Load; Merk:=Data;
end;

procedure TPvProbeEin.Vereinbarungen1Click(Sender: TObject);
var Stl : TStringlist;
    Memo : TMemotext;
begin
  Application.CreateForm(TMemotext,Memo);
  Memo.InfoLabel.Caption:=gx('3107:Folgende Vereinbarungen bestehen mit diesem Kunden:');
  Memo.Caption:=gx('3108:Vereinbarungen');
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

procedure TPvProbeEin.KundeAendern1Click(Sender: TObject);
var KuSatz : KundenType;
    Ku0,Ku1,Ku2 : integer;
    procedure CheckKuEintrag(AltKu,NeuKu:integer);
    begin
      if AltKu=NeuKu then exit;
      if AltKu>0
        then PvProbenVz.DeleteStr(GetProbenKey(AltKu,Data.PiDat,Data.PiLfd),snr);
      if NeuKu>0
        then PvProbenVz.InsertStr(GetProbenKey(NeuKu,Data.PiDat,Data.PiLfd),snr);
    end;
begin
  if Sender<>nil
    then
      begin
        if CheckZugriffT(96)=false   // neu ab 17.08.2004
          then
            begin
              Load;
              Merk:=Data;
              exit;
            end;
        SaveButtonClick(nil);
      end;
  Ku0:=Data.KundenNummer0;
  Ku1:=Data.KundenNummer1;
  Ku2:=Data.KundenNummer2;

  if PopupKunr=1 then Ku0:=Vali(InputBox(gx('3110:1. Kunde'),gx('3111:1. Kunde im Split-Auftrag:'),Stri(Ku0)));
  if PopupKunr=2 then Ku1:=Vali(InputBox(gx('3112:2. Kunde'),gx('3113:2. Kunde im Split-Auftrag:'),Stri(Ku1)));
  if PopupKunr=3 then Ku2:=Vali(InputBox(gx('3114:3. Kunde'),gx('3115:3. Kunde im Split-Auftrag:'),Stri(Ku2)));
  if Ku0=0 then begin ZurInfo(gx('3116:Der 1. Kunde muss immer belegt sein!')); exit; end;
  if Ku0>0
    then
      begin
        GetKunde(Ku0,KuSatz);
        NameLabel0.Caption:=gx('3117:1. Kunde: ')+Stri(Ku0)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
      end
    else NameLabel0.Caption:=gx('3118:1. Kunde: -/-');
  if Ku1>0
    then
      begin
        GetKunde(Ku1,KuSatz);
        NameLabel1.Caption:=gx('3119:2. Kunde: ')+Stri(Ku1)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
      end
    else NameLabel1.Caption:=gx('3120:2. Kunde: -/-');
  if Ku2>0
    then
      begin
        GetKunde(Ku2,KuSatz);
        NameLabel2.Caption:=gx('3121:3. Kunde: ')+Stri(Ku2)+'  '+Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
      end
    else NameLabel2.Caption:=gx('3122:3. Kunde: -/-');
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
        ZurInfo(gx('3123:Denken Sie daran, dass die PA-Nummernzuordnung nun nicht mehr richtig sein kann!'));
      end;
end;

procedure TPvProbeEin.Kundenstammdaten1Click(Sender: TObject);
begin
  if PopupKunr=1 then KundenEingabe(Data.KundenNummer0);
  if PopupKunr=2 then KundenEingabe(Data.KundenNummer1);
  if PopupKunr=3 then KundenEingabe(Data.KundenNummer2);
end;

procedure TPvProbeEin.NameLabel0ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  PopupKunr:=0;
  if Sender=NameLabel0 then PopupKunr:=1;
  if Sender=NameLabel1 then PopupKunr:=2;
  if Sender=NameLabel2 then PopupKunr:=3;
  Handled:=false;
end;

procedure TPvProbeEin.NuAm1DblClick(Sender: TObject);
begin
  (Sender as TEdit).Text:=Datum;
end;

procedure TPvProbeEin.WdAktivierenButtonClick(Sender: TObject);
var i,j,k,gr,mxwd : integer;
    ar : array [1..20] of byte;
begin
  if CheckZugriffT(69)=false
    then
      begin
        Load;
        Merk:=Data;
        exit;
      end;
  SaveButtonClick(Sender);
  Clear(ar,Sizeof(ar));
  k:=0; mxwd:=0;
  for i:=1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].WennDannTabNr in [1..20]
      then
        if Data.PruefAuftrag[i].WennDannTabNr>mxwd
          then mxwd:=Data.PruefAuftrag[i].WennDannTabNr;  // höchste bisherige wd-Stufe suchen
       // begin
          //Data.WennDannTab[Data.PruefAuftrag[i].WennDannTabNr].WdAnalyse:=Data.PruefAuftrag[i].Art;
       //   ar[Data.PruefAuftrag[i].WennDannTabNr]:=1;
       // end;
  mxwd:=mxwd+1;  // nächste wd-Stufe errechnen
  for i:=1 to 20 do
    //if (Data.WennDannTab[i].WdAnalyse>0) and (Data.WennDannTab[i].WdGrp>0) and (ar[i]=0)
    if (Data.WennDannTab[i].Art>0) and (Data.WennDannTab[i].WdGrp=mxwd)
      then  // noch nicht verbucht
        begin
          k:=i;
          {for j:=1 to MaxPruefauftrag do
            if Data.PruefAuftrag[j].Art=Data.WennDannTab[i].WdAnalyse
              then begin k:=0; break; end;}
          if k>0 then break;
        end;
  if k=0
    then ZurInfo(gx('3125:Es ist keine Wenn/Dann-Analyse mehr fällig.'))
    else
      begin
        //gr:=Data.WennDannTab[k].WdGrp;  // gewünschte Gruppe übernehmen
        gr:=mxwd;  // nächste gewünschte Gruppe
        for i:=1 to 20 do
          //if (Data.WennDannTab[i].WdAnalyse>0) and (Data.WennDannTab[i].WdGrp=gr) and (ar[i]=0)
          if (Data.WennDannTab[i].Art>0) and (Data.WennDannTab[i].WdGrp=gr)
            then
              begin
                for j:=1 to MaxPruefauftrag do
                  if Data.PruefAuftrag[j].Art=0
                    then    // freie Stelle gefunden
                      begin
                        Clear(Data.PruefAuftrag[j],Sizeof(Data.PruefAuftrag[j]));
                        Data.PruefAuftrag[j].Art:=Data.WennDannTab[i].Art;
                        Data.PruefAuftrag[j].WennDannTabNr:=gr; // hier die Gruppe einspeichern
                        Data.PruefAuftrag[j].FuerKunde:=0;  // immer vorgeben
                        Data.PruefAuftrag[j].TerminDat:=Data.WennDannTab[i].TerminDat;
                        Data.PruefAuftrag[j].TerminZeit:=Data.WennDannTab[i].TerminZeit;
                        break;
                      end;
              end;
        //Einpacken(false);
        //PbAnlegen(Data.PiDat,Data.PiLfd);
        SaveButtonClick(nil);
        PbAnlegen(Data.PiDat,Data.PiLfd);  // autom. vervollständigen
      end;
end;

procedure TPvProbeEin.WMSteuerung(var iMessage: TWMChar);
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
  if iMessage.CharCode = 13                        // schließen, ins Archiv verschoben
    then
      begin
        Close;  // evtl. eine Message an Auswahlfenster diesen Kunden zu schließen
        PostMessage(ParentHandle,WM_USER+1,20,Data.KundenNummer0);  // 20=Kundenzweig schliessen
        if Data.KundenNummer1>0
         then
          PostMessage(ParentHandle,WM_USER+1,20,Data.KundenNummer1);  // 20=Kundenzweig schliessen
        if Data.KundenNummer2>0
         then
          PostMessage(ParentHandle,WM_USER+1,20,Data.KundenNummer2);  // 20=Kundenzweig schliessen
      end
    else
      inherited;   // sucht in der Behandlungsroutine weiter nach oben durch
end;

procedure TPvProbeEin.LagerraumChange(Sender: TObject);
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

procedure TPvProbeEin.EtikettDruckenButtonClick(Sender: TObject);
var i : integer;
    fRika : cardinal;
begin
  if Length(Strip(WFix.DruckerAnschluss[5]))=0 then exit;
  //fs:=TFilestream.Create(fn,fmCreate or fmOpenWrite or fmShareDenyNone);
  {von:=ErgebnisGrid.Selection.Top;
  bis:=ErgebnisGrid.Selection.Bottom;
  if von<1 then von:=1;
  if bis>MaxPruefAuftrag then bis:=MaxPruefAuftrag;}
  OpenComAnschluss( fRiKa );
  i:=1; WriteComEtikett(fRiKa,i,Data,1); // 1=PV
  {for i:=von to bis do
    if Data.PruefAuftrag[i].Art>0
      then WriteComEtikett;}
  //fs.Free;
  CloseComAnschluss( fRiKa );
  if OkButton.CanFocus
    then ActiveControl:=OkButton;
end;

procedure TPvProbeEin.IntTerminDatumExit(Sender: TObject);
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

procedure TPvProbeEin.RightButtonClick(Sender: TObject);
var nr,sn : integer;
    found : boolean;
    st,sh : astring;
    Action: TCloseAction;
begin
  SaveButtonClick(Sender);   // speichert und legt Prüfdatensätze an
  st:=GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd);
  sh:=st;
  nr:=0;
  PvProbenVz.SearchStr(st,sn,found);
  if Sender=RightButton
    then
      begin
        if found then PvProbenVz.NextStr(st,sn,found);
        while found do
          begin
            if (Copy(st,1,8+6)=Copy(sh,1,8+6)) and (st>sh)
              then begin nr:=sn; found:=false; end
              else PvProbenVz.NextStr(st,sn,found);
          end;
      end
    else
      begin
        if found then PvProbenVz.BackStr(st,sn,found);
        while found do
          begin
            if (Copy(st,1,8+6)=Copy(sh,1,8+6)) and (st<sh)
              then begin nr:=sn; found:=false; end
              else PvProbenVz.BackStr(st,sn,found);
          end;

      end;
  if nr=0
    then ZurInfo(gx('3132:Es gibt keine weitere Probe vom ')+DatumStri(Data.PiDat)+gx('3133: für Kunde ')+Stri(Data.KundenNummer0))
    else
      begin
        LoadPvProbe(nr,Data);
        JobAustragen(Sender,Action);  // aber ohne Schließen!
        JobEintragen(Sender);         // ganz neu anfangen
        Run(Data.KundenNummer0,Data.PiDat,Data.PILfd);  // komplett neu anfangen, in diesem Bild
      end;
end;

procedure TPvProbeEin.NuGridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
var j,x,y,d,k : integer;
    MitSatz : ZugriffType;
begin
  CanSelect:=false;
  if (ACol>2) and (ValNr(NuGrid.Cells[2,ARow])=0) then exit; // keine Analysenart
  CanSelect:=true;
  x:=NuGrid.Col;
  y:=NuGrid.Row;
  if ValNr(NuGrid.Cells[2,y])>0
    then
      begin
        case x of
         2 : begin
               if DatumVali(FormDatum(NuGrid.Cells[3,y]))=0
                 then NuGrid.Cells[3,y]:=Datum;
               if Length(NuGrid.Cells[4,y])=0
                 then NuGrid.Cells[4,y]:=Stri(Zugriff.Nummer)+' '+Strip(Zugriff.Kuerzel);
               if DatumVali(FormDatum(NuGrid.Cells[5,y]))=0
                 then
                   begin
                     d:=DatumVali(NuGrid.Cells[3,y]);
                     j:=5;   // Vorgabe: 5 Werktage
                     repeat
                       d:=d+1;
                       if DatumTest(DatumStri(d)) in [1..5] then j:=j-1;
                     until j=0;
                     NuGrid.Cells[5,y]:=DatumStri(d);
                     if (y>1) and (NuGrid.Cells[5,y]=NuGrid.Cells[5,y-1])
                       then NuGrid.Cells[6,y]:=NuGrid.Cells[6,y-1];
                   end;
             end;
         3 : if DatumVali(FormDatum(NuGrid.Cells[3,y]))=0
               then NuGrid.Cells[3,y]:=Datum
               else NuGrid.Cells[3,y]:=FormDatum(NuGrid.Cells[3,y]);
        end;
        y:=ARow;
        case ACol of
         3 : if DatumVali(NuGrid.Cells[3,y])=0
               then NuGrid.Cells[3,y]:=Datum;
         4 : if (ValNr(NuGrid.Cells[4,y])=0)
               then NuGrid.Cells[4,y]:=Stri(Zugriff.Nummer)+' '+Strip(Zugriff.Kuerzel);
         5 : if (y>=1) and (DatumVali(NuGrid.Cells[3,y])>0) and (DatumVali(NuGrid.Cells[5,y])=0)
               then
                 begin
                   d:=DatumVali(NuGrid.Cells[3,y]);
                   j:=5;   // Vorgabe: 5 Werktage
                   repeat
                     d:=d+1;
                     if DatumTest(DatumStri(d)) in [1..5] then j:=j-1;
                   until j=0;
                   NuGrid.Cells[5,y]:=DatumStri(d);
                 end;
         6 : if (y>1) and
                (DatumVali(NuGrid.Cells[3,y])=DatumVali(NuGrid.Cells[3,y-1])) and
                (DatumVali(NuGrid.Cells[5,y])=DatumVali(NuGrid.Cells[5,y-1])) and
                (Length(NuGrid.Cells[6,y-1])>0) and
                (Length(NuGrid.Cells[6,y])=0)
               then NuGrid.Cells[6,y]:=NuGrid.Cells[6,y-1];  // aus vorheriger Zeile übernehmen
        end;
        k:=ValNr(NuGrid.Cells[4,y]);
        GetZugriff(k,MitSatz);
        if MitSatz.Nummer=0 then NuGrid.Cells[4,y]:='';
      end;
end;

procedure TPvProbeEin.Button1Click(Sender: TObject);
var sn : integer;
    SuchKunr: integer;
    found : boolean;
    st,SuchSt : astring;
    Drucker : TDru;
begin
  SaveButtonClick(nil);
  SuchSt:=GetPiKey(Data.PiDat,Data.PiLfd);
  SuchKunr:=Data.KundenNummer0;
  GetKunde(SuchKunr,KuSatz);
  Drucker:=TDru.Create(Main.CurrentConString);
  Drucker.Reset(0);
  Drucker.Titel:=gx('3134:PV-Übersicht');
  with Drucker do
    begin
      PvProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          if Copy(st,1,6)=Copy(SuchSt,1,6)
            then
              begin
                LoadPvProbe(sn,Data);
                if Data.KundenNummer0=SuchKuNr
                  then
                    begin
                      if (PrintNr=0) or (PrintNr>68)
                        then
                          begin
                            if PrintNr>0 then PrintNewpage;
                            StartPage(2,0,0);
                            PrintStand(gx('3135:PV-Übersicht für Kunde ')+Stri(SuchKunr));
                            PrintLine(Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1));
                            SetSchrift(36,0,0,'');
                            PrintNewline;
                            PrintXY(1,-1,gx('3136:PV-Nr.'));
                            PrintXY(10,-1,gx('3137:Probenbezeichnung / Charge / Kennung'));
                            RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                            PrintNewline;
                            PrintNewline;
                          end;
                      PrintXY(1,-1,GetPiKey(Data.PIDat,Data.PiLfd));
                      PrintXY(10,-1,Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),80));
                      PrintNewline;
                      PrintNewline;
                    end;
              end;
          PvProbPiVz.NextStr(st,sn,found);
        end;
      Preview;
    end;
  Drucker.Free;
end;

procedure TPvProbeEin.HerkunftslandExit(Sender: TObject);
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

{s. d. g.}
end.
