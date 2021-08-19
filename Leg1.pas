{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 10.02.2002
  Stand  : 10.02.2002
  Die Personal-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 10.01.2012 Zugriffsrechte kopieren

unit Leg1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TLegAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueLohnart1: TMenuItem;
    Aendern: TMenuItem;
    Loeschen: TMenuItem;
    N2: TMenuItem;
    Listedrucken1: TMenuItem;
    N1: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
    NumSort: TMenuItem;
    AlphaSort: TMenuItem;
    Panel1: TPanel;
    NeuButton: TSpeedButton;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    DelButton: TSpeedButton;
    N3: TMenuItem;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    procedure Run;
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Beenden(Sender: TObject);
    function  SuchSelected : integer;
    procedure NeuButtonClick(Sender: TObject);
    procedure NeuEintrag(var NeuNr,AltNr:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DelButtonClick(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(LaNr:integer);
    procedure Hierarchie(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure NumSortClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure AlphaSortClick(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure Schnellanwahl1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
    SchnellAnwahlFlag : boolean;
  public
    { Public-Deklarationen }
    Data : ZugriffType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, Leg2, Match, GridEin;

{$R *.DFM}

procedure TLegAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : if Sender=TreeView then TreeViewClick(Sender);
    27,
    210 : Close;
    208 : MatchClick(Sender);
    216 : CheckJobChange(NetJobNr);
    311 : Print;
  end;
end;

procedure TLegAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TLegAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1835:Mitarbeiterverwaltung'),0);
  ErneutAnzeigen:=false;
  SchnellAnwahlFlag:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Leg1Koord,WFix.Leg1KoGross,NetJobNr);
end;

procedure TLegAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.Leg1Koord,WFix.Leg1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TLegAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TLegAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TLegAuswahl.Run;
begin
  Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TLegAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(7,NeuNr);      // neue Nr als Vorgabe und 7=Zugriff
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  snr:=ZugriffNrVz.ReadInt(NeuNr);
  LoadZugriff(snr,Data);
  if (Data.Nummer>0) and (Length(Strip(Data.Kuerzel))>0)
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
  if AltNr=0 then AltNr:=NeuNr;
end;

procedure TLegAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
    st : string;
begin
  if CheckZugriffT(6)=false then exit;
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  NeuSnr:=ZugriffNrVz.ReadInt(NeuNr);
  if NeuNr=0 then exit;
  if NeuSnr>0 then exit;
  Data.Nummer:=NeuNr;
  InsertIntegerSatz(fZugriff,NeuNr,NeuSnr);  // belegt neuen Speicher

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=ZugriffNrVz.ReadInt(AltNr);
  LoadZugriff(AltSnr,Data);
  if AltSnr=0 then SetStr(gx('1836:unbekannt'),Data.KurzName,SizeOf(Data.KurzName));

  ZugriffNrVz.InsertInt(NeuNr,NeuSnr);
  Data.Nummer:=NeuNr;
  Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
  st:=Space(Sizeof(Data.Kennwort));
  st:=Passmuxs(st);
  Move(st[1],Data.Kennwort,Sizeof(Data.Kennwort));
  //MD 10.01.2012 Beginn
  with data do
      Begin
        Clear(Kuerzel,SizeOf(Kuerzel));
        Clear(Kurzname,SizeOf(Kurzname));
        Clear(Vorname,SizeOf(Vorname));
        Clear(Nachname,SizeOf(Nachname));
        Clear(Strasse,SizeOf(Strasse));
        Clear(Plz,SizeOf(Plz));
        Clear(Ort,SizeOf(Ort));
        Clear(Telefon,SizeOf(Telefon));
        Clear(Telefax,SizeOf(Telefax));
        Clear(Handy,SizeOf(Handy));
        Clear(Email,SizeOf(Email));
        Clear(Eintritt,SizeOf(Eintritt));
        Clear(Selektion,SizeOf(Selektion));
        Clear(PersonalFoto,SizeOf(PersonalFoto));
        Clear(UnterschriftDatei,SizeOf(UnterschriftDatei));;
        PersonalNummer  := 0;
        Clear(Funktion,SizeOf(Funktion));
        Clear(FunktionE,SizeOf(FunktionE));
      End;
//MD 10.01.2012 Ende
  SaveZugriff(NeuSnr,Data);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TLegAuswahl.SatzEingabe(LaNr:integer);
var Prg : TLegEin;
begin
  if CheckZugriffT(4)=false then exit;
  Application.CreateForm(TLegEin,Prg);
  Prg.Run(LaNr);
end;

procedure TLegAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
begin
  if CheckZugriffT(7)=false then exit;
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;

  if LaNr<=0 then exit;
  snr:=ZugriffNrVz.ReadInt(LaNr);
  if snr=0 then exit;
  if NetLock(fZugriff,snr,NetJobNr)=false then exit;
  LoadZugriff(snr,Data);
  WinClr(gx('1837:Mitarbeiter löschen'));
  WinSet(gx('1838:Den Mitarbeiter ')+stri(Data.Nummer)+' = '+Strip(Data.Kuerzel)+gx('1839: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        ZugriffNrVz.DeleteInt(Data.Nummer,snr);
        ZugriffSuVz.DeleteStr(Data.Kuerzel,snr);
        DeleteDatenSatz(fZugriff,snr);
      end;
  NetUnlock(fZugriff,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TLegAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    vonnr,bisnr : integer;
    SortFlag : integer;
    Sofortdruck : boolean;
    Selekt : string;
    function CheckSelekt(SelStr:string) : boolean;
    var i : integer;
    begin
      Result:=False;
      for i:=1 to Length(Selekt) do
        if CharInSet(Selekt[i], [#0,' ','?'])
          then
          else if Selekt[i]<>SelStr[i] then exit;
      Result:=True;
    end;
    procedure Vorsortieren(ms:TMemorystream);
    var i,sn,nr,lnr : integer;
        b : boolean;
        st : string;
        Satz : ZugriffType;
        Stl : TStringlist;
    begin
      ms.Size:=0;
      case Sortflag of
        0 : ZugriffNrVz.GetSatznrListe(ms);
        1 : ZugriffSuVz.GetSatznrListe(ms);
        2 : begin
              Stl:=TStringlist.Create;
              ZugriffNrVz.FirstInt(lnr,nr,b);
              while b do
                begin
                  fSeek(fZugriff,nr);
                  fRead(fZugriff,Satz);
                  if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr)
                    then
                      if CheckSelekt(Satz.Selektion)
                        then
                          begin
                            st:=Satz.Selektion;
                            for i:=1 to Length(Selekt) do
                              if Selekt[i]='?' then st[i]:=' ';
                            Stl.Add(st+Stri(nr));
                          end;
                  ZugriffNrVz.NextInt(lnr,nr,b);
                end;
              Stl.Sort;
              for i:=0 to Stl.Count-1 do
                begin
                  sn:=Vali(Copy(Stl[i],21,6));
                  ms.Write(sn,4);
                end;
              Stl.Free;
            end;
        3,
        4,
        5 : begin
              Stl:=TStringlist.Create;
              ZugriffNrVz.FirstInt(lnr,nr,b);
              while b do
                begin
                  fSeek(fZugriff,nr);
                  fRead(fZugriff,Satz);
                  if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr)
                    then
                      if CheckSelekt(Satz.Selektion)
                        then
                          begin
                            st:='';
                            if Sortflag=3
                              then st:=Lefts(Strip(Satz.Plz)+'            ',10);
                            Stl.Add(st+Stri(nr));
                          end;
                  ZugriffNrVz.NextInt(lnr,nr,b);
                end;
              Stl.Sort;
              for i:=0 to Stl.Count-1 do
                begin
                  sn:=Vali(Copy(Stl[i],11,6));
                  ms.Write(sn,4);
                end;
              Stl.Free;
            end;
      end;
    end;
    procedure Einzelliste;
        var nr : integer;
            st : string;
            Drucker : TDru;
            Satz : ZugriffType;
            Film : TFilmanzeige;
            ms : TMemorystream;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemorystream.Create;
          Vorsortieren(ms);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1840:Mitarbeiter');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  ReadDatenSatz(fZugriff,nr,Satz);
                  if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr)
                   then
                    if CheckSelekt(Satz.Selektion)
                     then
                      begin
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('1841:Mitarbeiter - Stammsatz'));
                        PrintWord(gx('1842:Mitarbeiter-Nr. ')+Stri(Satz.Nummer)+' ');
                        SetStyle(1,0,0);
                        PrintWord(Satz.Kuerzel);
                        SetStyle(-1,0,0);
                        PrintNewline;
                        PrintNewline;
                        SetSchrift(30,0,0,''); // verkleinert
                        PrintXYR(80,-1,gx('1843:letzte Änderung : ')+DateTimeToStr(Satz.Aenderungsdat));
                        SetSchrift(40,0,0,''); // wieder normal
                        PrintTab(1);
                        PrintLine(gx('1844:Mitarbeiternummer  : ')+Stri(Satz.Nummer));
                        PrintLine(gx('1845:Kürzel             : ')+Strip(Satz.Kuerzel));
                        PrintLine(gx('1846:Name               : ')+Strip(Satz.NachName)+','+Strip(Satz.Vorname));
                        PrintLine(gx('1847:Straße             : ')+Strip(Satz.Strasse));
                        PrintLine(gx('1848:PLZ Ort            : ')+Strip(Satz.Plz)+' '+Strip(Satz.Ort));
                        PrintLine(gx('1849:Telefon            : ')+Strip(Satz.Telefon));
                        PrintLine(gx('1850:Handy              : ')+Strip(Satz.Handy));
                        PrintLine(gx('1851:Telefax            : ')+Strip(Satz.Telefax));
                        PrintLine(gx('1852:EMail-Adresse      : ')+Strip(Satz.Email));
                        if Satz.Austritt>0 then st:=' - '+DatumStri(Satz.Austritt) else st:='';
                        PrintLine(gx('1853:Eintritt / Austritt: ')+DatumStri(Satz.Eintritt)+st);
                        PrintLine(gx('1854:Personalnummer     : ')+Stri(Satz.PersonalNummer));
                        if Satz.Laborleiter=1 then st:=gx('1855:ja') else st:=gx('1856:nein');
                        PrintLine(gx('1857:Unterschriftberechtigung : ')+st);
                        PrintNewline;
                        RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
                        PrintNewPage;
                      end;
                  if Film.Abbruch then break;
                end;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
    procedure Nummernliste;
        var nr : integer;
            st : string;
            Drucker : TDru;
            Satz : ZugriffType;
            Film : TFilmanzeige;
            ms : TMemorystream;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1858:Mitarbeiter - Nummernliste'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1859:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  if Length(Strip(Selekt))>0
                    then PrintLine(gx('1860:Selektion >')+Selekt+'<');
                  SetSchrift(38,0,0,'');
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY(1,-1,gx('1861:Zugriff-Nr.'));
                  PrintNewline;
                  PrintXY(1,-1,gx('1862:Kürzel'));
                  PrintXY(20,-1,gx('1863:Name und Anschrift'));
                  PrintXY(62,-1,gx('1864:Telefon und Fax'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemorystream.Create;
          Vorsortieren(ms);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1865:Mitarbeiter-Nummernliste');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  ReadDatenSatz(fZugriff,nr,Satz);
                  if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr)
                   then
                    if CheckSelekt(Satz.Selektion)
                     then
                      begin
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
                        RahmenXY(1,PrintNr,80,PrintNr+4,1,0,0);
                        PrintXY(1,-1,Stri(Satz.Nummer));
                        PrintXY(20,-1,Strip(Satz.NachName)+','+Strip(Satz.Vorname));
                        PrintXY(62,-1,Strip(Satz.Telefon));
                        PrintNewline;
                        PrintXY(1,-1,Strip(Satz.Kuerzel));
                        PrintXY(20,-1,Strip(Satz.Strasse));
                        PrintXY(62,-1,Strip(Satz.Handy));
                        PrintNewline;
                        PrintXY(1,-1,Strip(Satz.Kurzname));
                        st:=Strip(Satz.Plz)+' '+Strip(Satz.Ort);
                        PrintXY(20,-1,st);
                        PrintXY(62,-1,Strip(Satz.Telefax));
                        PrintNewline;
                        PrintXY(20,-1,Strip(Satz.EMail));
                        PrintXY(62,-1,Satz.Selektion);
                        PrintNewline;
                        PrintNewline;
                        PrintNewline;
                      end;
                  if Film.Abbruch then break;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
    procedure EinzeilerListe;
        var nr : integer;
            st : string;
            Drucker : TDru;
            Satz : ZugriffType;
            Film : TFilmanzeige;
            ms : TMemorystream;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1866:Mitarbeiter - Kurzliste'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1867:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  if Length(Strip(Selekt))>0
                    then PrintLine(gx('1868:Selektion >')+Selekt+'<');
                  SetSchrift(32,0,0,'');
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  PrintXY(1,-1,gx('1869:Ku-Nr.'));
                  PrintXY(8,-1,gx('1870:Kürzel'));
                  PrintXY(29,-1,gx('1871:Name'));
                  PrintXY(59,-1,gx('1872:Ort'));
                  PrintXY(70,-1,gx('1873:Selektion'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemorystream.Create;
          Vorsortieren(ms);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1874:Mitarbeiter-Kurzliste');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  ReadDatenSatz(fZugriff,nr,Satz);
                  if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr)
                   then
                    if CheckSelekt(Satz.Selektion)
                     then
                      begin
                        if (PrintNr=0) or (PrintNr+1>MaxPageLines)
                          then NewKopf;
                        PrintXY(1,-1,Stri(Satz.Nummer));
                        PrintXY(8,-1,Strip(Satz.Kuerzel));
                        st:=Strip(Satz.NachName)+','+Strip(Satz.Vorname);
                        PrintXY(29,-1,Lefts(st,35));
                        PrintXY(59,-1,Lefts(Strip(Satz.Ort),13));
                        SetSchrift(30,0,0,'');
                        PrintXY(70,-1,Lefts(Satz.Selektion,15));
                        SetSchrift(32,0,0,'');
                        PrintNewline;
                      end;
                  if Film.Abbruch then break;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.Init(0);
  //DruFrag.TabSheet1.Visible:=false;
  //DruFrag.TabSheet3.Visible:=true;
  DruFrag.LabelVon.Caption:=gx('1875:Von Nr :');
  DruFrag.LabelBis.Caption:=gx('1876:Bis Nr :');
  //DruFrag.SortFlag.Columns:=2;
  //DruFrag.SortFlag.Items.Add('Selektion');
  //DruFrag.SortFlag.Items.Add('PLZ');
  DruFrag.Caption:=gx('1877:Mitarbeiterliste drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('1878:Kompletter Stammsatz'));
  DruFrag.ListNr.Items.Add(gx('1879:Kurzliste, 4-zeilig'));
  DruFrag.ListNr.Items.Add(gx('1880:Übersicht, 1-zeilig'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SortFlag:=DruFrag.SortFlag.ItemIndex;
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Einzelliste;
    1 : Nummernliste;
    2 : EinzeilerListe;
  end;
  DruFrag.Free;  {}
end;

procedure TLegAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TLegAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1881:Mitarbeiter - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TLegAuswahl.Hierarchie(Sender: TObject);
var i,snr,mx : integer;
    Satz : ZugriffType;
    n,n1,n3 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1882:Mitarbeiter'),Ptr(0)); // 0. Stufe = Anker
  n3:=TreeView.Items.AddChildObject(n1,gx('1883:<deaktivierte Mitarbeiter>'),Ptr(-2)); // 1. Unterstufe
  ms:=TMemorystream.Create;
  ZugriffNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  Info.SetMax(mx div 16,gx('1884:Es sind ')+Stri(mx)+gx('1885: Datensätze gespeichert'));
  ms.Position:=0;
  for i:=mx-1 downto 0 do
    begin
      ms.Position:=i*4;
      ms.Read(snr,4);
      if (i and 15)=15 then Info.Up;
      LoadZugriff(snr,Satz);
      n:=n1;
      TreeView.Items.AddChildObjectFirst(n,Stri(Satz.Nummer)+' '+
                                         Strip(Satz.NachName)+','+Strip(Satz.VorName),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1886:<Neuer Mitarbeiter>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  if n3.Count=0 then n3.Delete else n3.Collapse(false);
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TLegAuswahl.TreeViewClick(Sender: TObject);
var j : integer;
begin
  if Sender=Aendern
    then
      begin
        if MerkSelected=0
          then j:=SuchSelected
          else j:=MerkSelected;      // in Popup gemerkten Wert holen
      end
    else j:=SuchSelected;
  MerkSelected:=0;
  if j>0
    then SatzEingabe(j)
    else
      if j=-1 then NeuButtonClick(Sender);  // "Neuen Datensatz" ausgewählt
end;

procedure TLegAuswahl.AlphaSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : ZugriffType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1887:Mitarbeiter (alphabetisch)'),Ptr(0));

  TreeView.Items.AddChildObject(n1,gx('1888:<Neuer Mitarbeiter>'),Ptr(-1)); // 1. Unterstufe
  ms:=TMemorystream.Create;
  ZugriffSuVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  Info.SetMax(mx div 16,gx('1889:Es sind ')+Stri(mx)+gx('1890: Datensätze gespeichert'));
  ms.Position:=0;
  for i:=1 to mx do
    begin
      ms.Read(snr,4);
      if (i and 15)=15 then Info.Up;
      LoadZugriff(snr,Satz);
      TreeView.Items.AddChildObject(n1,Stri(Satz.Nummer)+' '+Strip(Satz.NachName)+','+
                                       Strip(Satz.VorName),Ptr(Satz.Nummer));
    end;
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  ms.Free;
  TreeView.Items.EndUpdate;
end;

procedure TLegAuswahl.NumSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : ZugriffType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1891:Mitarbeiter'),Ptr(0));

  ms:=TMemorystream.Create;
  ZugriffNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  Info.SetMax(mx div 32,gx('1892:Es sind ')+Stri(mx)+gx('1893: Datensätze gespeichert'));
  ms.Position:=0;
  for i:=mx-1 downto 0 do
    begin
      ms.Position:=i*4;
      ms.Read(snr,4);
      if (i and 31)=31 then Info.Up;
      LoadZugriff(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+
               ' '+Strip(Satz.NachName)+','+Strip(Satz.VorName),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1894:<Neuer Mitarbeiter>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  ms.Free;
  TreeView.Items.EndUpdate;
end;

procedure TLegAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : NumSortClick(Sender);
   2 : AlphaSortClick(Sender);
  end;
end;

procedure TLegAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TLegAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TLegAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    i : integer;
    st : string;
    ZuSatz : ZugriffType;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  MerkSelected:=SuchSelected;
  if MerkSelected>0
    then
      begin
        GetZugriff(MerkSelected,ZuSatz);
        Prg.SuchStr:=Strip(ZuSatz.Kuerzel);
      end;
  Prg.Init(5,0);
  Prg.ShowModal;
  if Prg.SuchNummer>0
    then
      begin
        GetZugriff(Prg.SuchNummer,ZuSatz);
        st:=Strip(ZuSatz.Kuerzel);
        for i:=1 to Treeview.Items.Count-1 do
          case Anzeigeart of
           0,1 : if ValNr(Treeview.Items[i].Text)=ZuSatz.Nummer
                   then Treeview.Items[i].Selected:=true;
           2 : if Treeview.Items[i].Text=st
                 then Treeview.Items[i].Selected:=true;
          end;
        MerkSelected:=0;
      end;
  Prg.Free;
end;

procedure TLegAuswahl.Schnellanwahl1Click(Sender: TObject);
var pnr : integer;
    n1 : TTreeNode;
begin
  SchnellAnwahlFlag:=false;
  Pnr:=ValNr(Inputbox(gx('1895:Mitarbeiter-Schnellanwahl'),gx('1896:Mitarbeiternummer:'),''));
  if Pnr=0 then exit;
  if ZugriffNrVz.ReadInt(Pnr)=0
    then
      begin
        ZurInfo(gx('1897:Mitarbeiternummer ')+Stri(Pnr)+gx('1898: existiert nicht.'));
        exit;
      end;
  TreeView.Items.BeginUpdate;
  n1:=TreeView.Items.GetFirstNode;
  while n1<>nil do
    begin
      if (Integer(n1.Data)=Pnr)
      //if ValNr(n1.Text)=Pnr
        then
          begin
            n1.Expand(true);
            n1.MakeVisible;
            n1.Selected:=true;
            break;
          end
        else n1:=n1.GetNext;
    end;
  TreeView.Items.EndUpdate;
  if n1=nil
    then
      begin
        ZurInfo(gx('1899:Mitarbeiternummer ')+Stri(Pnr)+gx('1900: steht nicht in der Liste.'));
        //exit;
      end;
  SchnellAnwahlFlag:=true;
  Satzeingabe(pnr); // Integer(n1.Data));
end;

{s. d. g.}
end.
