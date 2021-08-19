{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.11.2002
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit Paket2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TPaketStamm = class(TForm)
    Kuerzel: TEdit;
    LabBez1: TLabel;
    StatusZeile: TStatusBar;
    LabBez2: TLabel;
    HelpButton: TSpeedButton;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Grid: TStringGrid;
    InfoLabel: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    VK1: TEdit;
    Label11: TLabel;
    Label14: TLabel;
    VK3: TEdit;
    MaxRabatt: TEdit;
    KostenGrid: TStringGrid;
    LangtextD: TMemo;
    LangtextE: TMemo;
    Label2: TLabel;
    NurKunde: TMemo;
    Label3: TLabel;
    VK2: TEdit;
    Label4: TLabel;
    chbAktiv: TCheckBox;
    Label5: TLabel;
    edVk4: TEdit;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode(var Data:PaketType);
    procedure Encode(var Data:PaketType);
    procedure Run(LaNr:integer);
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
    procedure DrButtonClick(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure GridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure GridClick(Sender: TObject);
    procedure MatchClick(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    snr   : integer;  // als Such- und Blätter-Merker
    Merk  : PaketType;
  public
    { Public-Deklarationen }
    Data  : PaketType;
  end;


implementation

uses Druck1, Funktion, Match;

{$R *.DFM}

procedure TPaketStamm.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TPaketStamm.Load(nr:integer);
begin
  LoadPaket(nr,Data);
  Decode(Data);
end;

procedure TPaketStamm.Save(nr:integer);
begin
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  if CheckZugriffT(98)=false then exit;
  Encode(Data);
  SavePaket(nr,Data);
end;

procedure TPaketStamm.Decode(var Data:PaketType);
var i,j,k : integer;
    st : string;
    Stl : TStringlist;
begin
  Kuerzel.Text:=Strip(Data.Kuerzel);
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.LangtextD,Sizeof(Data.LangtextD),Stl);
  LangTextD.Text:=Stl.Text;
  GetStlFromBuffer(Data.LangtextE,Sizeof(Data.LangtextE),Stl);
  LangTextE.Text:=Stl.Text;
  Stl.Free;
  for i:=1 to 15 do
    for j:=1 to 10 do
      begin
        k:=Data.AnalyseArr15[i].e[j];
        if k>0 then st:=Stri(k) else st:='';
        Grid.Cells[i,j]:=st;
      end;
  chbAktiv.Checked := Data.Aktiv;
  VK1.Text:=Rdms(Data.VkPreis[1]);
  VK2.Text:=Rdms(Data.VkPreis[2]);
  VK3.Text:=Rdms(Data.VkPreis[3]);
  // MS 18.12.2020
  edVK4.Text:=Rdms(Data.VkPreis[4]);
  MaxRabatt.Text:=Stri(Data.MaxRabatt);
  for i:=1 to 5 do
    begin
      KostenGrid.Cells[0,i]:=Stri(Data.Kostenstellen[i].Kostenstelle);
      KostenGrid.Cells[1,i]:=Stri(Data.Kostenstellen[i].Anteil);
    end;
  NurKunde.Lines.Clear;
  for i:=1 to cMaxPaketKunden do
    if Data.NurKunde[i]>0 then NurKunde.Lines.Add(Stri(Data.NurKunde[i]));
end;

procedure TPaketStamm.Encode(var Data:PaketType);
var i,j,k : integer;
    st : string;
    Stl: TStringlist;
begin
  SetStr(Kuerzel.Text,Data.Kuerzel,Sizeof(Data.Kuerzel));
  Stl:=TStringlist.Create;
  Stl.Text:=LangTextD.Text;
  SetStlToBuffer(Data.LangtextD,Sizeof(Data.LangtextD),Stl);
  Stl.Text:=LangTextE.Text;
  SetStlToBuffer(Data.LangtextE,Sizeof(Data.LangtextE),Stl);
  Stl.Free;
  for i:=1 to 15 do
    for j:=1 to 10 do
      begin
        st:=Grid.Cells[i,j];
        k:=ValNr(st);
        if (k>0) and (AnalyseVz.ReadInt(k)=0) then k:=0;
        Data.AnalyseArr15[i].e[j]:=k;
      end;

  Data.Aktiv := chbAktiv.Checked;
  Data.VkPreis[1]:=Valr(VK1.Text);
  Data.VkPreis[2]:=Valr(VK2.Text);
  Data.VkPreis[3]:=Valr(VK3.Text);
  // MS 18.12.2020
  Data.VkPreis[4] := Valr(edVK4.Text);

  Data.MaxRabatt:=Vali(MaxRabatt.Text);
  for i:=1 to 5 do
    begin
      Data.Kostenstellen[i].Kostenstelle:=ValNr(KostenGrid.Cells[0,i]);
      Data.Kostenstellen[i].Anteil:=ValNr(KostenGrid.Cells[1,i]);
    end;
  Clear(Data.NurKunde,Sizeof(Data.NurKunde));
  j:=0;
  for i:=0 to NurKunde.Lines.Count-1 do
  begin
    if(j > cMaxPaketKunden)then
    begin
      LadisMessage(Format('Maximal %d Kunden sind pro Paket zulässig!',[cMaxPaketKunden]));
      break;
    end;

    if (ValNr(NurKunde.Lines[i])>0) // and (j < 10)
      then
        begin
          j:=j+1;
          Data.NurKunde[j]:=ValNr(NurKunde.Lines[i]);
        end;
  end;
end;

procedure TPaketStamm.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('2377:Paketpreis - Eingabe'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Liefer2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('2378:Job ')+stri(NetJobNr);
end;

procedure TPaketStamm.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosition(self,WFix.Liefer2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  if snr=0
    then Action:=caHide    // nur Auswahl durchführen
    else Action:=caFree;
end;

procedure TPaketStamm.SaveButtonClick(Sender: TObject);
begin
  Save(snr);
end;

procedure TPaketStamm.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  if snr>0
    then NetUnLock(fLiefer,snr,NetJobNr);
  Close;
end;

procedure TPaketStamm.Fertig(Sender: TObject);
begin
  Encode(Data);
  if snr>0
  then
  if (StrCmp(Merk,Data,SizeOf(Data))<>0) and CheckZugriff(98)
    then
      begin
        Data.Aenderungsdat:=Now;   // neue Datum+Zeit merken
        SavePaket(snr,Data);     // aktuelle Lohnart abspeichern
        NetUnlock(fPaket,snr,NetJobNr);
      end
    else NetUnlock(fPaket,snr,NetJobNr);
  Close;
end;

procedure TPaketStamm.Run(LaNr:integer);
var i : integer;
begin
  if LaNr=0
    then snr:=0       // im Daten-Auswahlfeld für Suchfunktionen
    else
      begin
        snr:=PaketVz.ReadInt(LaNr);
        if NetLock(fPaket,snr,NetJobNr)=false
          then
            begin
              Close;
              exit;      // keine Korrektur möglich
            end;
      end;
  KostenGrid.ColWidths[0]:=74;
  KostenGrid.ColWidths[1]:=54;
  KostenGrid.Cells[0,0]:=gx('2379:Kostenstelle');
  KostenGrid.Cells[1,0]:=gx('2380:Anteil');
  Grid.RowCount:=11;
  Grid.ColCount:=16;
  Grid.ColWidths[0]:=40;
  Grid.Cells[0,0]:='';
  for i:=1 to 15 do Grid.Cells[i,0]:=Stri(i)+gx('2381:. Analyse');
  Grid.Cells[0,1]:=gx('2382:Nr.');
  for i:=2 to 10 do Grid.Cells[0,i]:=gx('2383:oder');
  InfoLabel.Caption:='';

  MaxIn:=0;
  SetFeld(Kuerzel ,-1,0);
  SetFeld(LangtextD,-1,8);
  SetFeld(LangtextE,-1,8);

  SetFeld(Grid,-1,9);
  SetFeld(VK1,-1,1);
  SetFeld(VK2,-1,1);
  SetFeld(VK3,-1,1);
  //MS 18.12.2020
  SetFeld(edVk4,-1,1);
  //SetFeld(KontoInland,-1,3);
  //SetFeld(KontoAusland,-1,3);
  SetFeld(MaxRabatt,-1,3);
  SetFeld(KostenGrid,-1,9);
  SetFeld(NurKunde ,-1,8);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  if CheckZugriff(98)=false
    then
      begin
        Vk1.ReadOnly:=true;
        Vk2.ReadOnly:=true;
        Vk3.ReadOnly:=true;
        edVk4.ReadOnly:=true;
        MaxRabatt.ReadOnly:=true;
        KostenGrid.Options:=KostenGrid.Options-[goEditing];
      end;


  ActiveControl:=Kuerzel;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  if snr=0
  then Caption:=gx('2384:Eingabe von Paket-Auswahlfeldern')
  else Caption:=gx('2385:Eingabe/Korrektur des Paketpreises ')+Stri(Data.Nummer)+' '+
                  Strip(Kuerzel.Text);
  if snr>0
    then Show;  // Anzeigen und Eingeben, falls echte Eingabe
end;

procedure TPaketStamm.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if Sender=Grid
            then
              begin
                if Grid.Col<Grid.ColCount-1
                  then Grid.Col:=Grid.Col+1
                  else
                    begin
                      Grid.Col:=1;
                      if Grid.Row<Grid.RowCount-1 then Grid.Row:=Grid.Row+1;
                    end;
                exit;
              end;
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else begin Abbruch(Sender); exit; end;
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
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
    208 : if Sender=NurKunde
            then MatchClick(Sender);
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
  end;
  if AktIn=0 then exit;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TPaketStamm.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
  if (Sender=Grid) and CharInSet(key,[#$21..#$2f,#$40..#$ff]) then key:=#0;
end;

procedure TPaketStamm.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TPaketStamm.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TPaketStamm.DrButtonClick(Sender: TObject);
var Sofortdruck : boolean;
    procedure Einzelliste;
        var i,j : integer;
            AnSatz : AnalyseType;
            Drucker : TDru;
            Stl : TStringlist;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          with Drucker,Data do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('2386:Paketpreis - Stammsatz'));
              PrintWord(gx('2387:Paket-Nr. ')+Stri(Nummer)+' ');
              SetStyle(1,0,0);
              PrintWord(Strip(Data.Kuerzel));
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
//            RahmenXY(1,PrintNr,80,PrintNr+30,1,0,0);  // je nach Größe einstellen
              SetSchrift(30,0,0,''); // verkleinert
              PrintXYR(80,-1,gx('2388:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
              SetSchrift(40,0,0,''); // wieder normal
              PrintTab(1);
              PrintLine(gx('2389:Paketpreisnummer   : ')+Stri(Nummer));
              PrintLine(gx('2390:Kuerzel            : ')+Strip(Kuerzel));
              PrintLine(gx('2391:Langtext D: '));
              Stl:=TStringlist.Create;
              GetStlFromBuffer(Data.LangtextD,Sizeof(LangtextD),Stl);
              for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);
              PrintLine(gx('2392:Langtext E: '));
              GetStlFromBuffer(Data.LangtextE,Sizeof(LangtextE),Stl);
              for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);

              PrintLine(gx('2393:Listenpreis        : ')+Rdms(Data.VKpreis[1]));
              PrintLine(gx('2394:Sonderpreis        : ')+Rdms(Data.VKpreis[3]));
              PrintLine(gx('2395:Max. Rabatt        : ')+Stri(Data.MaxRabatt));
              PrintLine('Preis Kategorie 2.    : '+Rdms(Data.VKpreis[2]));
              for i:=1 to 5 do
                PrintLine(gx('2396:Kostenstelle       : ')+Stri(Data.Kostenstellen[i].Kostenstelle)+' / '+
                                                  Stri(Data.Kostenstellen[i].Anteil)+'%');
              PrintLine(gx('2397:Biodata-Kostenst.  : ')+Stri(Data.BiodataKost));
              PrintLine(gx('2398:Biodata-Konto Inl. : ')+Stri(Data.BiodataKonto[1]));
              PrintLine(gx('2399:Biodata-Konto EU   : ')+Stri(Data.BiodataKonto[2]));
              PrintLine(gx('2400:Biodata-Konto Ausl.: ')+Stri(Data.BiodataKonto[3]));
              RahmenXY(1,7,80,PrintNr,1,0,0);   // Rahmen um den Datenblock
              PrintNewline;
              i:=0;
              for j:=1 to 15 do if Data.AnalyseArr15[j].e[1]>0 then i:=i+1;
              PrintXY(1,-1,gx('2401:Folgende Analysen müssen vorhanden sein:   (')+Stri(i)+gx('2402: Analysen)'));
              RahmenXY(1,7,80,PrintNr,1,0,0);   // Rahmen um den Datenblock
              PrintNewline;
              for j:=1 to 15 do
               if Data.AnalyseArr15[j].e[1]>0
               then
                begin
                  for i:=1 to 10 do
                    if Data.AnalyseArr15[j].e[i]>0
                      then
                        begin
                          if i=1 then PrintXY(1,-1,gx('2403:Nr.')) else PrintXY(1,-1,gx('2404:oder'));
                          GetAnalyseart(Data.AnalyseArr15[j].e[i],AnSatz);
                          PrintXY(10,-1,Stri(Data.AnalyseArr15[j].e[i])+' '+Strip(AnSatz.Oberbegriff));
                          PrintNewline;
                        end;
                  RahmenXY(1,7,80,PrintNr,1,0,0);   // Rahmen um den Datenblock
                  PrintNewline;
                end;
              PrintNewPage;
            end;
          if Sofortdruck
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;
begin
  SofortDruck:=false;
  Einzelliste;
end;

procedure TPaketStamm.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('2405:Zweite Seite vom Hilfesystem'));
end;

procedure TPaketStamm.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('2406:Paketpreis - Eingabe'));
end;

procedure TPaketStamm.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;


procedure TPaketStamm.GridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
var k : integer;
    AnSatz : AnalyseType;
begin
  CanSelect:=true;
  exit;
  k:=ValNr(Grid.Cells[aCol,aRow]);
  if (k>0) and (aCol>0) and (aRow>0)
    then
      begin
        GetAnalyseart(k,AnSatz);
        InfoLabel.Caption:=Strip(AnSatz.Oberbegriff);
      end;
end;

procedure TPaketStamm.GridClick(Sender: TObject);
var k,aCol,aRow : integer;
    AnSatz : AnalyseType;
    st : string;
begin
  aCol:=Grid.Col;
  aRow:=Grid.Row;
  k:=ValNr(Grid.Cells[aCol,aRow]);
  if (k>0) and (aCol>0) and (aRow>0)
    then
      begin
        GetAnalyseart(k,AnSatz);
        st:=Strip(AnSatz.Oberbegriff);
      end
    else st:='';
  InfoLabel.Caption:=st;
end;

procedure TPaketStamm.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
begin
  if Sender=NurKunde
    then
      begin
        Application.CreateForm(TMatchAuswahl,Prg);
        Prg.SuchStr:=Stri(ValNr(NurKunde.Text));
        Prg.Init(2,0);
        Prg.ShowModal;
        NurKunde.Lines.Add(Stri(Prg.SuchNummer));
        Prg.Free;
      end;
end;

end.
