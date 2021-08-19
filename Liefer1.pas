 {i.i.}
 { ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 02.12.2002
  Stand  : 02.12.2002
  Die Lieferanten-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 19.12.2011 Umsetzung string -> astring bei dem Export von Lieferantenadressen

unit Liefer1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TLieferAuswahl = class(TForm)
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
    AuswahlWord1: TMenuItem;
    Auswahltreffen1: TMenuItem;
    LieferantendatenSageausgeben1: TMenuItem;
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
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Nr:integer);
    procedure Hierarchie(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure NumSortClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure AlphaSortClick(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure AuswahlWord1Click(Sender: TObject);
    procedure Auswahltreffen1Click(Sender: TObject);
    procedure LieferantendatenSageausgeben1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
  public
    { Public-Deklarationen }
    Data : KundenType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, Liefer2, Match;

{$R *.DFM}

procedure TLieferAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : if Sender=TreeView then TreeViewClick(Sender);
    27,
    210 : Close;
    208 : MatchClick(nil);
    216 : CheckJobChange(NetJobNr);
    311 : Print;
  end;
end;

procedure TLieferAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TLieferAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('2040:Lieferanten - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Liefer1Koord,WFix.Liefer1KoGross,NetJobNr);
end;

procedure TLieferAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  WFix.LieferAnzeigeArt:=Anzeigeart;
  MerkScreenPosSize(self,WFix.Liefer1Koord,WFix.Liefer1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TLieferAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TLieferAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TLieferAuswahl.Run;
begin
  Anzeigeart:=WFix.LieferAnzeigeArt;
  if Anzeigeart>2 then Anzeigeart:=2;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TLieferAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(2,NeuNr);      // neue Nr als Vorgabe und 3=Betrieb
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  snr:=LieferNrVz.ReadInt(NeuNr);
  LoadLiefer(snr,Data);
  if (Data.Nummer>0) and (Length(Strip(Data.LKuerzel))>0)
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
  if AltNr=0 then AltNr:=NeuNr;
end;

procedure TLieferAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
begin
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  NeuSnr:=LieferNrVz.ReadInt(NeuNr);
  if NeuNr=0 then exit;
  if NeuSnr>0 then exit;
  Data.Nummer:=NeuNr;
  InsertIntegerSatz(fLiefer,NeuNr,NeuSnr);  // belegt neuen Speicher

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=LieferNrVz.ReadInt(AltNr);
  LoadLiefer(AltSnr,Data);
  if AltSnr=0 then SetStr(gx('2041:unbekannt'),Data.LKuerzel,SizeOf(Data.LKuerzel));

  LieferNrVz.InsertInt(NeuNr,NeuSnr);
  Data.Nummer:=NeuNr;
  Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
  SaveLiefer(NeuSnr,Data);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TLieferAuswahl.SatzEingabe(Nr:integer);
var Prg : TLieferStamm;
begin
  try
    Application.CreateForm(TLieferStamm,Prg);
    Prg.Run(Nr);
  except
    ZurInfo(gx('2042:Die Lieferanteneingabe ist z.Zt. nicht möglich. Nicht genügend Speicher vorhanden.')+#13+
            gx('2043:Schließen Sie einige Fenster und versuchen es danach erneut.'));
  end;
end;

procedure TLieferAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  snr:=LieferNrVz.ReadInt(LaNr);
  if snr=0 then exit;
  if CheckZugriff(34)=false
    then begin ZurInfo(gx('2044:Zum Löschen haben Sie keine Berechtigung.')); exit; end;

  if NetLock(fLiefer,snr,NetJobNr)=false then exit;
  LoadLiefer(snr,Data);
  WinClr(gx('2045:Lieferanten löschen'));
  WinSet(gx('2046:Den Lieferanten ')+stri(Data.Nummer)+' = '+Strip(Data.LKuerzel)+gx('2047: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        LieferNrVz.DeleteInt(Data.Nummer,snr);
        LieferSuVz.DeleteStr(Data.LKuerzel,snr);
        DeleteDatenSatz(fLiefer,snr);
      end;
  NetUnlock(fLiefer,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TLieferAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    Namesort,vonnr,bisnr : integer;
    Sofortdruck : boolean;
    procedure Einzelliste;
        var nr : integer;
            n1 : TTreeNode;
            ms : TMemorystream;
            Drucker : TDru;
            Satz : KundenType;
            Film : TFilmanzeige;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : LieferNrVz.GetSatznrListe(ms);
            1 : LieferSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=LieferNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('2048:Lieferanten-Stammsätze');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadLiefer(nr,Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr)
                    then
                      begin
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('2049:Lieferanten - Stammsatz'));
                        PrintWord(gx('2050:Lieferant ')+Stri(Nummer)+' ');
                        SetStyle(1,0,0);
                        PrintWord(Strip(LKuerzel));
                        SetStyle(-1,0,0);
                        PrintNewline;
                        PrintNewline;
                        SetSchrift(30,0,0,''); // verkleinert
                        PrintXYR(80,-1,gx('2051:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
                        SetSchrift(40,0,0,''); // wieder normal
                        PrintTab(1);
                        PrintLine(gx('2052:Lieferant-Nr.      : ')+Stri(Nummer));
                        PrintLine(gx('2053:Kürzel             : ')+Strip(LKuerzel));
                        PrintLine(gx('2054:Name               : ')+Strip(Name));
                        PrintLine(gx('2055:Zusatz             : ')+Strip(Zusatz1));
                        PrintLine(gx('2056:Straße             : ')+Strip(LStrasse));
                        PrintLine(gx('2057:PLZ Ort            : ')+Strip(Ort));
                        PrintLine(gx('2058:Telefon            : ')+Strip(Telefon));
                        PrintLine(gx('2059:Telefax            : ')+Strip(Telefax));
                        PrintNewline;
                        RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
                        PrintNewPage;
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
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
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('2060:Lieferanten - Nummernliste'));
                  if (Vonnr>1) or (Bisnr<9999)
                    then PrintLine(gx('2061:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
              //  PrintRahmen(5);
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('2062:Liefer-'));
                  PrintXY(10,-1,gx('2063:Kürzel'));
                  PrintXY(60,-1,gx('2064:Telefon'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('2065:Nummer '));
                  PrintXY(10,-1,gx('2066:Name und Anschrift'));
                  PrintXY(60,-1,gx('2067:Fax/eMail'));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : LieferNrVz.GetSatznrListe(ms);
            1 : LieferSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=LieferNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('2068:Lieferanten-Kurzliste');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadLiefer(nr,Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
                        RahmenXY(1,PrintNr,80,PrintNr+4,1,0,0);
                        PrintWord(Stri(Nummer));
                        PrintTab(10); PrintWord(Strip(LKuerzel));
                        PrintNewline;
                        PrintTab(10); PrintWord(Strip(Firma));
                        PrintTab(60); PrintLine(Strip(Telefon));
                        PrintTab(10); PrintWord(Strip(Zusatz1));
                        PrintTab(60); PrintLine(Strip(Telefax));
                        PrintTab(10); PrintLine(Strip(LStrasse));
                        PrintTab(10); PrintWord(Strip(Ort));
                        PrintTab(60); PrintLine(Strip(eMail));
                        PrintNewline;
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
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
  DruFrag.LabelVon.Caption:=gx('2069:Von Lieferant :');
  DruFrag.LabelBis.Caption:=gx('2070:Bis Lieferant :');
  DruFrag.Caption:=gx('2071:Lieferanten-Liste drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('2072:Kompletter Stammsatz'));
  DruFrag.ListNr.Items.Add(gx('2073:Kurzliste, 4-zeilig'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  DruFrag.SortFlag.Items.Add(gx('2074:lt. Auswahl'));
  DruFrag.SortFlag.ItemIndex:=2;
  DruFrag.SortFlag.Columns:=2;

  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  NameSort:=DruFrag.SortFlag.ItemIndex;
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Einzelliste;
    1 : Nummernliste;
  end;
  DruFrag.Free;
end;

procedure TLieferAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TLieferAuswahl.HelpButtonClick(Sender: TObject);
begin
  //HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TLieferAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('2075:Betriebsadressen - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TLieferAuswahl.Hierarchie(Sender: TObject);
var i,mx,snr : integer;
    Satz : KundenType;
    n1 : TTreeNode;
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

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2076:Lieferanten-Stammdaten'),Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(LieferNrVz.Anzahl div 16,sx1(gx('2077:Es sind %1 Lieferanten gespeichert'),Stri(LieferNrVz.Anzahl)));
  ms:=TMemorystream.Create;
  LieferNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadLiefer(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+' '+
                                             Strip(Satz.LKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('2078:<Neuer Lieferant>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TLieferAuswahl.TreeViewClick(Sender: TObject);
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

procedure TLieferAuswahl.AlphaSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : KundenType;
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

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2079:Lieferanten (alphabetisch)'),Ptr(0));

  Info.SetMax(LieferSuVz.Anzahl div 16,sx1(gx('2080:Es sind %1 Lieferanten gespeichert'),Stri(LieferNrVz.Anzahl)));
  ms:=TMemorystream.Create;
  LieferSuVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadLiefer(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+' '+Strip(Satz.LKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('2081:<Neuer Lieferant>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TLieferAuswahl.NumSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : KundenType;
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

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2082:Lieferanten'),Ptr(0));

  Info.SetMax(LieferNrVz.Anzahl div 16,sx1(gx('2083:Es sind %1 Lieferanten gespeichert'),Stri(LieferNrVz.Anzahl)));
  ms:=TMemorystream.Create;
  LieferNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadLiefer(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+
               ' '+Strip(Satz.LKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('2084:<Neuer Lieferant>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TLieferAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : NumSortClick(Sender);
   2 : AlphaSortClick(Sender);
  end;
end;

procedure TLieferAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TLieferAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TLieferAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TLieferAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(3,0);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;

procedure TLieferAuswahl.AuswahlWord1Click(Sender: TObject);
var i,j,sn,mx,z : integer;
    ok : boolean;
    fn : string;
    Prg : TLieferStamm;
    Auswahl : KundenType;
    ms : TMemorystream;
    fs : TFilestream;
    Info : TInfoTextanzeige;
    KuSatz : KundenType;
    procedure CheckFeldInt(Org,Ausw:integer);
    begin
      if Ausw=0 then exit;
      if Org<>Ausw then ok:=false;
    end;
    procedure CheckFeld(Org,Ausw:astring);                                      //MD 19.12.2011
    begin
      Ausw:=Strip(Ausw);
      if Length(Ausw)=0 then exit;
      if Pos(Ups(Ausw),Ups(Org))=0 then ok:=false;
    end;
    procedure WriteFeld(st:astring; mehr:boolean);                              //MD 19.12.2011
    begin
      st:=Strip(st);
      while Pos(';',st)>0 do Delete(st,Pos(';',st),1);
      if mehr then st:=st+';' else st:=st+#$0d#$0a;
      fs.Write(st[1],Length(st));
    end;
    procedure WriteWord;
    begin
      WriteFeld(Stri(KuSatz.Nummer),true);
      WriteFeld(KuSatz.LKuerzel,true);
      WriteFeld(KuSatz.Firma,true);
      WriteFeld(KuSatz.Zusatz1,true);
      WriteFeld(KuSatz.LStrasse,true);
      WriteFeld(KuSatz.LandKz,true);
      WriteFeld(KuSatz.Plz,true);
      WriteFeld(KuSatz.Ort,true);
      WriteFeld(KuSatz.Postfach,true);
      WriteFeld(KuSatz.PostfachPlz,true);
      WriteFeld(KuSatz.Telefon,true);
      WriteFeld(KuSatz.Telefax,true);
      WriteFeld(KuSatz.eMail,true);
      WriteFeld(KuSatz.Internet,true);
      WriteFeld(KuSatz.Rechnungadresse.Firma,true);
      WriteFeld(KuSatz.Rechnungadresse.Zusatz,true);
      WriteFeld(KuSatz.Rechnungadresse.Strasse,true);
      WriteFeld(KuSatz.Rechnungadresse.LandKz,true);
      WriteFeld(KuSatz.Rechnungadresse.Plz,true);
      WriteFeld(KuSatz.Rechnungadresse.Ort,true);
      WriteFeld(KuSatz.BinKuLiNr,true);
      WriteFeld(Stri(KuSatz.Katalog),true);
      WriteFeld(Stri(KuSatz.Brief),true);
      WriteFeld(Stri(KuSatz.Valoo),true);
      WriteFeld(Stri(KuSatz.PharmaFlag),true);
      WriteFeld(Stri(KuSatz.Mailing1),true);
      WriteFeld(DatumStri(KuSatz.MailDat1),true);
      WriteFeld(Stri(KuSatz.Mailing2),true);
      WriteFeld(DatumStri(KuSatz.MailDat2),true);
      WriteFeld(Stri(KuSatz.Aktion),false);
    end;
    procedure WriteWordKopf;
    begin
      WriteFeld(gx('2085:KuNr'),true);
      WriteFeld(gx('2086:Kürzel'),true);
      WriteFeld(gx('2087:Firma'),true);
      WriteFeld(gx('2088:Zusatz'),true);
      WriteFeld(gx('2089:Strasse'),true);
      WriteFeld(gx('2090:LandKZ'),true);
      WriteFeld(gx('2091:PLZ'),true);
      WriteFeld(gx('2092:Ort'),true);
      WriteFeld(gx('2093:Postfach'),true);
      WriteFeld(gx('2094:PostfachPlz'),true);
      WriteFeld(gx('2095:Telefon'),true);
      WriteFeld(gx('2096:Telefax'),true);
      WriteFeld(gx('2097:eMail'),true);
      WriteFeld(gx('2098:Internet'),true);
      WriteFeld(gx('2099:RgAdrFirma'),true);
      WriteFeld(gx('2100:RgAdrZusatz'),true);
      WriteFeld(gx('2101:RgAdrStrasse'),true);
      WriteFeld(gx('2102:RgAdrLandKz'),true);
      WriteFeld(gx('2103:RgAdrPlz'),true);
      WriteFeld(gx('2104:RgAdrOrt'),true);
      WriteFeld(gx('2105:BinKuNr'),true);
      WriteFeld(gx('2106:Katalog'),true);
      WriteFeld(gx('2107:Brief'),true);
      WriteFeld(gx('2108:Valoo'),true);
      WriteFeld(gx('2109:NeuKz'),true);
      WriteFeld(gx('2110:Mailing1'),true);
      WriteFeld(gx('2111:MailDat1'),true);
      WriteFeld(gx('2112:Mailing2'),true);
      WriteFeld(gx('2113:MailDat2'),true);
      WriteFeld(gx('2114:Aktion'),false);
    end;
begin
  Application.CreateForm(TLieferStamm,Prg);
  Prg.Run(0);
  Prg.ShowModal;
  Auswahl:=Prg.Data;
  Prg.Free;
  fn:=Strip(InputBox(gx('2115:Name der WORD-Adressendatei'),gx('2116:Dateiname für die WORD-Adressen ?'),gx('2117:WordAdr.txt')));
  if Length(fn)=0 then exit;
  try
    fs:=TFileStream.Create(fn,fmCreate or fmShareExclusive);
  except
    ZurInfo(gx('2118:Die Datei ')+fn+gx('2119: kann nicht beschrieben werden.'));
    exit;
  end;
  WriteWordKopf;
  ms:=TMemorystream.Create;
  LieferNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(mx div 16,'');
  z:=0;
  for j:=0 to mx-1 do
    begin
      if (j and $0f)=$0f then Info.Up;
      ms.Position:=j*4;
      ms.Read(sn,4);
      LoadLiefer(sn,KuSatz);
      ok:=true;
      CheckFeld(KuSatz.LKuerzel,Auswahl.LKuerzel);
      CheckFeld(KuSatz.Firma,Auswahl.Firma);
      CheckFeld(KuSatz.Zusatz1,Auswahl.Zusatz1);
      CheckFeld(KuSatz.LStrasse,Auswahl.LStrasse);
      CheckFeld(KuSatz.LandKz,Auswahl.LandKz);
      CheckFeld(KuSatz.Plz,Auswahl.Plz);
      CheckFeld(KuSatz.Ort,Auswahl.Ort);
      CheckFeld(KuSatz.Postfach,Auswahl.Postfach);
      CheckFeld(KuSatz.PostfachPlz,Auswahl.PostfachPlz);
      CheckFeld(KuSatz.Telefon,Auswahl.Telefon);
      CheckFeld(KuSatz.Telefax,Auswahl.Telefax);
      CheckFeld(KuSatz.eMail,Auswahl.eMail);
      CheckFeld(KuSatz.Internet,Auswahl.Internet);
      CheckFeld(KuSatz.Konto,Auswahl.Konto);
      CheckFeld(KuSatz.BLZ,Auswahl.BLZ);
      CheckFeld(KuSatz.BankName,Auswahl.Bankname);
      CheckFeld(KuSatz.Version,Auswahl.Version);

      CheckFeldInt(KuSatz.Nummer,Auswahl.Nummer);
      CheckFeldInt(KuSatz.Katalog,Auswahl.Katalog);
      CheckFeldInt(KuSatz.Brief,Auswahl.Brief);
      CheckFeldInt(KuSatz.Valoo,Auswahl.Valoo);
      CheckFeld(KuSatz.BinKuLiNr,Auswahl.BinKuLiNr);
      CheckFeldInt(KuSatz.PharmaFlag,Auswahl.PharmaFlag);
      CheckFeldInt(KuSatz.Mailing1,Auswahl.Mailing1);
      CheckFeldInt(KuSatz.Mailing2,Auswahl.Mailing2);
      CheckFeldInt(KuSatz.MailDat1,Auswahl.MailDat1);
      CheckFeldInt(KuSatz.MailDat2,Auswahl.MailDat2);
      CheckFeldInt(KuSatz.Aktion,Auswahl.Aktion);
      CheckFeldInt(KuSatz.Sonderkz1,Auswahl.Sonderkz1);
      CheckFeldInt(KuSatz.Sonderkz2,Auswahl.Sonderkz2);
      CheckFeldInt(KuSatz.Sprache,Auswahl.Sprache);

      if ok
        then begin z:=z+1; WriteWord; end;
    end;
  fs.Free;
  ms.Free;
  Info.Free;
  WinClr(gx('2120:WORD-Serienbrief vorbereitet'));
  WinSet(sx2(gx('2121:Es wurden %1 Adressen in die Import-Datei %2 geschrieben.'),Stri(z),fn));
  WinShowIcon(0,1,i);
end;

procedure TLieferAuswahl.Auswahltreffen1Click(Sender: TObject);
var ok : boolean;
    n1,n2 : TTreenode;
    Prg : TLieferStamm;
    Auswahl : KundenType;
    Info : TInfoTextanzeige;
    KuSatz : KundenType;
    procedure CheckFeldInt(Org,Ausw:integer);
    begin
      if Ausw=0 then exit;
      if Org<>Ausw then ok:=false;
    end;
    procedure CheckFeld(Org,Ausw:string);
    begin
      Ausw:=Strip(Ausw);
      if Length(Ausw)=0 then exit;
      if Pos(Ups(Ausw),Ups(Org))=0 then ok:=false;
    end;
begin
  Application.CreateForm(TLieferStamm,Prg);
  Prg.Run(0);
  Prg.ShowModal;
  Auswahl:=Prg.Data;
  Prg.Free;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(TreeView.Items.Count,'');
  n1:=TreeView.TopItem;
  n1.Text:=gx('2122:Lieferanten (mit Einschränkungen)');
  while n1<>nil do
    begin
      Info.Up;
      if Integer(n1.Data)>0
        then
          begin
            GetLiefer(Integer(n1.Data),KuSatz);
            ok:=true;
            CheckFeld(KuSatz.LKuerzel,Auswahl.LKuerzel);
            CheckFeld(KuSatz.Firma,Auswahl.Firma);
            CheckFeld(KuSatz.Zusatz1,Auswahl.Zusatz1);
            CheckFeld(KuSatz.LStrasse,Auswahl.LStrasse);
            CheckFeld(KuSatz.LandKz,Auswahl.LandKz);
            CheckFeld(KuSatz.Plz,Auswahl.Plz);
            CheckFeld(KuSatz.Ort,Auswahl.Ort);
            CheckFeld(KuSatz.Postfach,Auswahl.Postfach);
            CheckFeld(KuSatz.PostfachPlz,Auswahl.PostfachPlz);
            CheckFeld(KuSatz.Telefon,Auswahl.Telefon);
            CheckFeld(KuSatz.Telefax,Auswahl.Telefax);
            CheckFeld(KuSatz.eMail,Auswahl.eMail);
            CheckFeld(KuSatz.Internet,Auswahl.Internet);
            CheckFeld(KuSatz.Konto,Auswahl.Konto);
            CheckFeld(KuSatz.BLZ,Auswahl.BLZ);
            CheckFeld(KuSatz.BankName,Auswahl.Bankname);
            CheckFeld(KuSatz.Version,Auswahl.Version);

            CheckFeldInt(KuSatz.Nummer,Auswahl.Nummer);
            CheckFeldInt(KuSatz.Katalog,Auswahl.Katalog);
            CheckFeldInt(KuSatz.Brief,Auswahl.Brief);
            CheckFeldInt(KuSatz.Valoo,Auswahl.Valoo);
            CheckFeld(KuSatz.BinKuLiNr,Auswahl.BinKuLiNr);
            CheckFeldInt(KuSatz.PharmaFlag,Auswahl.PharmaFlag);
            CheckFeldInt(KuSatz.Mailing1,Auswahl.Mailing1);
            CheckFeldInt(KuSatz.Mailing2,Auswahl.Mailing2);
            CheckFeldInt(KuSatz.MailDat1,Auswahl.MailDat1);
            CheckFeldInt(KuSatz.MailDat2,Auswahl.MailDat2);
            CheckFeldInt(KuSatz.Aktion,Auswahl.Aktion);
            CheckFeldInt(KuSatz.Sonderkz1,Auswahl.Sonderkz1);
            CheckFeldInt(KuSatz.Sonderkz2,Auswahl.Sonderkz2);
            CheckFeldInt(KuSatz.Sprache,Auswahl.Sprache);

            if ok=false
              then
                begin
                  n2:=n1.GetPrev;
                  n1.Delete;
                  n1:=n2;
                end;
          end;
      n1:=n1.GetNext;
    end;
  TreeView.TopItem.Selected:=true;
  TreeView.TopItem.Expand(true);
  Info.Free;
  TreeView.Items.EndUpdate;
end;

procedure TLieferAuswahl.LieferantendatenSageausgeben1Click(Sender: TObject);
var KuNr,sn,z,control : integer;
    found : boolean;
    fn : string;
    fs : TFilestream;
    procedure cl(more:boolean; st:shortstring);
    var i : integer;
    begin
      for i:=1 to Length(st) do if st[i]='"' then st[i]:=#39;
      st:='"'+st+'"';
      if more then st:=st+',' else st:=st+#13#10;
      fs.Write(st[1],Length(st));
    end;
    procedure clm(st:shortstring); begin cl(true,st); end;
    procedure cle(st:shortstring); begin cl(false,st); end;
    procedure AusgebenEinmalDebitor;
    begin
      z:=z+1;
      clm(gx('2123:ADR41'));
      clm(Strip(Data.Firma));
      clm(Strip(Data.Zusatz1));
      clm(Strip(Data.Zusatz2));
      clm(Strip(Data.KStrasse));
      clm(Strip(Data.Plz));
      clm(Strip(Data.Ort));
      clm(Strip(Data.KKuerzel));
      clm(Strip(Data.Postfach));
      clm(Strip(Data.eMail));  // statt Ansprechpartner
      clm(Strip(Data.Telefon));
      clm(Strip(Data.Telefax));
      if Data.Sprache=1
        then clm('1')  // englisch, evtl. andere Nummer
        else clm('0');
      clm(Strip(Data.LandKz)); // 2-stelliger Code
      clm('');  // BLZ
      clm('');  // Konto
      clm(Stri(Data.Nummer)); // Kundennummer
      clm('0');  // Art des Bankkontos
      clm('');  // IBAN
      clm('');  // BIC
      clm('');  // Key1
      cle('');  // Key2
    end;
    procedure AusgebenKunde;
    var st,plz,ort : string;
        i : integer;
    begin
      z:=z+1;
      clm(gx('2124:V40'));
      clm(Stri(Data.Nummer)); // Kundennummer
      clm(Strip(Data.Firma));
      clm(Strip(Data.Zusatz1));
      clm(Strip(Data.LStrasse));
      clm(NoBlank(Data.Postfach));
      ort:=Strip(Data.Ort);
      Plz:=NoBlank(Data.Plz);
      //if Data.MwstKz=1
      //  then // Inland
      if Length(Plz)>5 then begin Ort:=Plz+' '+Ort; Plz:=''; end;  // nicht nur im Inland
      clm(Ort);
      clm(Strip(Data.Telefon));
      clm(Strip(Data.Telefax));
      clm('');  // 10=Leerfeld
      clm('');  // 11=Briefcode
     { st:=DateToStr(Data.Aenderungsdat);
      st:=FormDatum(st);
      st:=Copy(st,1,2)+Copy(st,4,2)+Copy(st,7,4);
      clm(st);  // 12=Erstanlage (Änderungsdatum)
      clm('');  // Vertreter
      clm('');  // Tour}
      clm(Strip(Data.LKuerzel));  //12=Kurzsymbol
      if Data.MwstKz=1
        then st:='1' // Inland
        else
          if Length(Strip(Data.UmstId))>0
            then st:='3'  // EU
            else st:='4'; // Ausland  ?? fraglich
      if Data.LandKz=gx('2125:USA') then st:='4';
      clm(st);     // 13=VSt-Schlüssel
      clm('0');    // 14=OP-Kennz
      clm(gx('2126:EUR'));  // 15=Währung
      clm('0');    // 16=Sammelkonto
      clm('0');    // 17=Kred.Nr
      clm('');    // 18=Liefergruppe
      clm(Strip(Data.BinKuLiNr));   // 19=KuNr bei Lieferant
      clm('');    // 20=Auswertungskennz
      clm(Strip(Data.LKuerzel));    // 21=Kurzbez
      clm('');    // 22=Leerfeld
      if Data.Sprache=1
        then clm('1')  // 23=englisch, evtl. andere Nummer
        else clm('0');
      clm('0');  // 24=Statistik
      clm('0.00'); // 25=Umsatz
      clm('');     // 26=Datum letzter Umsatz
      clm('0'); // 27=Historie
      clm('');    // Leerfeld
      clm('0');   // 29=Bruttopreise
      clm('0');   // 30=Kz Zahlung
      clm('00');  // 31=abweich.Erlöscode
      clm('0');   // 32=Formularvariante
      //st:=Strip(Data.LandKz);
      st:=Strip(Data.UmstIdAltern);
      if Length(st)=0 then st:=Strip(Data.UmstId);
      if Length(st)>2 then st:=Copy(st,1,2);
      clm(st); // 2-stelliger Code
      st:=Strip(Data.UmstIdAltern);
      if Length(st)=0 then st:=Strip(Data.UmstId);
      st:=NoBlank(st);
      if Length(st)>2 then Delete(st,1,2);
      repeat
        i:=Pos('-',st);
        if i=0 then i:=Pos(',',st);
        if i=0 then i:=Pos(':',st);
        if i=0 then i:=Pos(';',st);
        if i=0 then i:=Pos('_',st);
        if i>0 then Delete(st,i,1);
      until i=0;
      clm(st);  // 34=UstIdNr
      clm('0'); // 35=Kz Warenbewegung
      if (Length(Strip(Data.LandKz))=0) or (Strip(Data.LandKz)='D')
        then st:='1'
        else
      if (Strip(Data.LandKz)=gx('2127:CH'))
        then st:='2'
        else
      if (Strip(Data.LandKz)=gx('2128:AT'))
        then st:='3'
        else st:='';
      clm(st); // 36 Länderkz
      clm(Strip(Data.BLZ));      // 37
      clm(Strip(Data.Konto));    // 38
      clm(Strip(Data.Bankname)); // 39
      clm('');   // 40
      clm('');
      clm('');
      clm('');   // 43
      clm('');
      clm('');
      clm('');   // 45 Leerfeld
      clm(Plz);  // 46
      st:=Ups(Strip(Data.LandKz));
      if st=gx('2129:USA') then st:=gx('2130:US');
      clm(st); // 47=2-stelliger Code
      clm(Strip(Data.Zusatz2));
      clm(Strip(Data.Internet));
      clm(Strip(Data.eMail));  // 50=Email
      clm(Strip(Data.Ort));
      clm(NoBlank(Data.PostfachPlz));
      clm('');
      clm('');   // 54=IBAN
      clm('');   // 55=BIC
      clm('');   // 56=Instname1
      clm('');   // 57=Instname2
      clm('');   // 58=str
      clm('');   // 59=ort
      clm('');   // 60=Ländercode für Statistik
      clm('');   // 61
      clm('');   // 62
      cle('J');  // 63=Email-Verwendung
    end;
begin
  WinClr(gx('2131:Lieferantendaten-Ausgabe für Sage-CL'));
  WinSet(gx('2132:An dieser Stelle können die Lieferanten in eine Datei geschrieben werden,'));
  WinSet(gx('2133:die vom Programm Sage-ClassicLine eingelesen werden kann.'));
  WinSet(gx('2134:Soll die Ausgabedatei erstellt werden ?'));
  WinShowIcon(3,3,control);
  fn:=gx('2135:LIEFER.DIF');
  fn:=Strip(InputBox(gx('2136:Ausagebedatei'),gx('2137:Dateiname :'),fn));
  if Length(fn)=0 then exit;
  try
    if FileExists(fn)=false
      then begin fs:=TFileStream.Create(fn,fmCreate or fmShareExclusive); fs.Free; end;
    fs:=TFileStream.Create(fn,fmOpenReadWrite or fmShareExclusive);
  except
    fs:=nil;
  end;
  if fs=nil then begin ZurInfo(gx('2138:Fehler: Ausgabe nicht möglich.')); exit; end;
  fs.Position:=fs.Size;  // ans Ende positionieren
  z:=0;
  LieferNrVz.FirstInt(KuNr,sn,found);
  while found do
    begin
      LoadLiefer(sn,Data);
      if (Data.Deaktiviert=1) or (Data.Sperrflag=2)
        then  // nicht ausgeben deaktiviert oder vorläufig
      {  else
      if Data.Nummer=60000        // Nummer übersetzen
        then Data.Nummer:=60000
        else
      if Data.Nummer=60001
        then Data.Nummer:=60001
        else;
      if (Data.Nummer>=60000) and (Data.Nummer<=61000)
        then }  // zunächst verhindern, lt. Steinmetz
        else
         AusgebenKunde;
      LieferNrVz.NextInt(KuNr,sn,found);
    end;
  fs.Free;
  ZurInfo(Stri(z)+gx('2139: Datensätze wurden ausgegeben.'));
end;

{s. d. g.}
end.
