{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 02.12.2002
  Stand  : 02.12.2002
  Die Paketpreis-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit Paket1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus, uPaket,
  JvExExtCtrls, JvRadioGroup, JvExtComponent, JvPanel;

type
  TPaketAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueLohnart1: TMenuItem;
    Aendern: TMenuItem;
    Loeschen: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    Listedrucken1: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
    NumSort: TMenuItem;
    Panel1: TPanel;
    NeuButton: TSpeedButton;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    DelButton: TSpeedButton;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    mnAlphaSort: TMenuItem;
    JvPanel1: TJvPanel;
    rdgStatus: TJvRadioGroup;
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
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure mnAlphaSortClick(Sender: TObject);
    procedure rdgStatusClick(Sender: TObject);
  private
    { Private-Deklarationen }
    type
      TStatus = ( aktiv, inaktiv);
    var
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
    fPaketList : TPaketList;
    fAktivPaketList : TPaketList;
    fInAktivPaketList : TPaketList;
  public
    { Public-Deklarationen }
    Data : PaketType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, Paket2, Match;

{$R *.DFM}

procedure TPaketAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TPaketAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TPaketAuswahl.mnAlphaSortClick(Sender: TObject);
var
  I: Integer;
  n1 : TTreeNode;
  Info : TInfoTextanzeige;
  mPaket : PaketType;
begin
  fPaketList.SortByPaketKuerzel;
  fAktivPaketList.SortByPaketKuerzel;
  fInAktivPaketList.SortByPaketKuerzel;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2369:Paketpreise für Analysen'),Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(fPaketList.Count ,sx1(gx('2370:Es sind %1 Paketpreise gespeichert'),Stri(fPaketList.Count)));
  for I := fPaketList.Count-1 downto 0 do begin
    mPaket := fPaketList.Items[i].LadisPaket;
    TreeView.Items.AddChildObjectFirst(n1,Stri(mPaket.Nummer)+' '+Strip(mPaket.Kuerzel),Ptr(mPaket.Nummer));
  end;//for

  TreeView.Items.AddChildObjectFirst(n1,gx('2371:<Neuer Paketpreis>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TPaketAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fAktivPaketList := TPaketList.Create;
  fInAktivPaketList := TPaketList.Create;
  fPaketList := fAktivPaketList;

  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('2347:Paketpreis - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Liefer1Koord,WFix.Liefer1KoGross,NetJobNr);
end;

procedure TPaketAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  WFix.LieferAnzeigeArt:=Anzeigeart;
  MerkScreenPosSize(self,WFix.Liefer1Koord,WFix.Liefer1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TPaketAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TPaketAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TPaketAuswahl.Run;
begin
  Anzeigeart:=1;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TPaketAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(9,NeuNr);      // neue Nr als Vorgabe und 3=Betrieb
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  snr:=PaketVz.ReadInt(NeuNr);
  LoadPaket(snr,Data);
  if (Data.Nummer>0) and (Length(Strip(Data.Kuerzel))>0)
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
  if AltNr=0 then AltNr:=NeuNr;
end;

procedure TPaketAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
begin
  if CheckZugriffT(99)=false then exit;
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  NeuSnr:=PaketVz.ReadInt(NeuNr);
  if NeuNr=0 then exit;
  if NeuSnr>0 then exit;
  Data.Nummer:=NeuNr;
  InsertIntegerSatz(fPaket,NeuNr,NeuSnr);  // belegt neuen Speicher

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=PaketVz.ReadInt(AltNr);
  LoadPaket(AltSnr,Data);
  if AltSnr=0 then SetStr(gx('2348:unbekannt'),Data.Kuerzel,SizeOf(Data.Kuerzel));

  PaketVz.InsertInt(NeuNr,NeuSnr);
  Data.Nummer:=NeuNr;
  Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
  SavePaket(NeuSnr,Data);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TPaketAuswahl.SatzEingabe(Nr:integer);
var Prg : TPaketStamm;
begin
  try
    Application.CreateForm(TPaketStamm,Prg);
    Prg.Run(Nr);
  except
    ZurInfo(gx('2349:Die Paketpreiseingabe ist z.Zt. nicht möglich. Nicht genügend Speicher vorhanden.')+#13+
            gx('2350:Schließen Sie einige Fenster und versuchen es danach erneut.'));
  end;
end;

procedure TPaketAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
begin
// MS 11.08.2020
// Kein Löschen mehr zulassen, sondern nur noch deaktivieren.
exit;
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  snr:=PaketVz.ReadInt(LaNr);
  if snr=0 then exit;
  if CheckZugriffT(99)=false then exit;

  if NetLock(fPaket,snr,NetJobNr)=false then exit;
  LoadPaket(snr,Data);
  WinClr(gx('2352:Paketpreis löschen'));
  WinSet(gx('2353:Den Paketpreis ')+stri(Data.Nummer)+' = '+Strip(Data.Kuerzel)+gx('2354: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        PaketVz.DeleteInt(Data.Nummer,snr);
        DeleteDatenSatz(fPaket,snr);
      end;
  NetUnlock(fPaket,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TPaketAuswahl.DrButtonClick(Sender: TObject);
var Namesort,vonnr,bisnr : integer;
    Sofortdruck : boolean;
    DruFrag: TDruckFrage;
    Stl : TStringlist;
    procedure Einzelliste;
        var i,nr : integer;
            n1 : TTreeNode;
            ms : TMemorystream;
            Drucker : TDru;
            Satz : PaketType;
            Film : TFilmanzeige;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : PaketVz.GetSatznrListe(ms);
            1 : PaketVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=PaketVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('2355:Paketpreis-Stammsätze');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadPaket(nr,Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr)
                    then
                      begin
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('2356:Lieferanten - Stammsatz'));
                        PrintWord(gx('2357:Lieferant ')+Stri(Nummer)+' ');
                        SetStyle(1,0,0);
                        PrintWord(Strip(Kuerzel));
                        SetStyle(-1,0,0);
                        PrintNewline;
                        PrintNewline;
                        SetSchrift(30,0,0,''); // verkleinert
                        PrintXYR(80,-1,gx('2358:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
                        SetSchrift(40,0,0,''); // wieder normal
                        PrintTab(1);
                        PrintLine(gx('2359:Lieferant-Nr.      : ')+Stri(Nummer));
                        PrintLine(gx('2360:Kürzel             : ')+Strip(Kuerzel));
                        PrintLine(gx('2361:Langtext D: '));
                        Stl:=TStringlist.Create;
                        GetStlFromBuffer(Data.LangtextD,Sizeof(Data.LangtextD),Stl);
                        for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);
                        GetStlFromBuffer(Data.LangtextE,Sizeof(Data.LangtextE),Stl);
                        PrintLine(gx('2362:Langtext E: '));
                        for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);
                        Stl.Free;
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
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('2363:Von Lieferant :');
  DruFrag.LabelBis.Caption:=gx('2364:Bis Lieferant :');
  DruFrag.Caption:=gx('2365:Paketpreis-Liste drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('2366:Kompletter Stammsatz'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  DruFrag.SortFlag.Items.Add(gx('2367:lt. Auswahl'));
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
  end;
  DruFrag.Free;
end;

procedure TPaketAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TPaketAuswahl.HelpButtonClick(Sender: TObject);
begin
  //HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TPaketAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('2368:Paketpreis - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TPaketAuswahl.FormDestroy(Sender: TObject);
begin
  fAktivPaketList.Free;
  fInAktivPaketList.Free;
end;

procedure TPaketAuswahl.Hierarchie(Sender: TObject);
var i,mx,snr : integer;
    Satz : PaketType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  fAktivPaketList.Clear;
  fInAktivPaketList.Clear;;

  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2369:Paketpreise für Analysen'),Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(PaketVz.Anzahl div 16,sx1(gx('2370:Es sind %1 Paketpreise gespeichert'),Stri(PaketVz.Anzahl)));
  ms:=TMemorystream.Create;
  PaketVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadPaket(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+' '+
                                             Strip(Satz.Kuerzel),Ptr(Satz.Nummer));
      if(Satz.Aktiv)
      then fAktivPaketList.Add(TPaket.Create(Satz,snr))
      else fInAktivPaketList.Add(TPaket.Create(Satz,snr));
    end;

  if (TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then fPaketList.AddRange(fAktivPaketList)
  else fPaketList.AddRange(fInAktivPaketList);

  TreeView.Items.AddChildObjectFirst(n1,gx('2371:<Neuer Paketpreis>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TPaketAuswahl.TreeViewClick(Sender: TObject);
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

procedure TPaketAuswahl.NumSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : PaketType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  fAktivPaketList.Clear;
  fInAktivPaketList.Clear;

  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2372:Paketpreise für Analysen'),Ptr(0));

  Info.SetMax(PaketVz.Anzahl div 16,sx1(gx('2373:Es sind %1 Paketpreise gespeichert'),Stri(PaketVz.Anzahl)));
  ms:=TMemorystream.Create;
  PaketVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadPaket(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+
               ' '+Strip(Satz.Kuerzel),Ptr(Satz.Nummer));

      if(Satz.Aktiv)
      then fAktivPaketList.Add(TPaket.Create(Satz,snr))
      else fInAktivPaketList.Add(TPaket.Create(Satz,snr));
    end;

  if (TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then fPaketList := fAktivPaketList
  else fPaketList := fInAktivPaketList;

  TreeView.Items.AddChildObjectFirst(n1,gx('2374:<Neuer Paketpreis>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TPaketAuswahl.rdgStatusClick(Sender: TObject);
var
  I: Integer;
  mTreeNode: TTreeNode;
  mPaket: PaketType;
begin
  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then fPaketList := fAktivPaketList
  else fPaketList := fInAktivPaketList;

  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  mTreeNode := TreeView.Items.AddObjectFirst(nil,gx('2369:Paketpreise für Analysen'),Ptr(0)); // 0. Stufe = Anker
  for I := fPaketList.Count-1 downto 0 do begin
    mPaket := fPaketList.Items[i].LadisPaket;
    TreeView.Items.AddChildObjectFirst(mTreeNode,Stri(mPaket.Nummer)+' '+Strip(mPaket.Kuerzel),Ptr(mPaket.Nummer));
  end;//for

  TreeView.Items.AddChildObjectFirst(mTreeNode,gx('2371:<Neuer Paketpreis>'),Ptr(-1)); // 1. Unterstufe
  mTreeNode.Expand(true);  // vollständig aufblättern
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
end;

procedure TPaketAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   1 : NumSortClick(Sender);
   //: AlphaSortClick(Sender);
   else Hierarchie(Sender);
  end;
end;

procedure TPaketAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TPaketAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TPaketAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TPaketAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(2,0);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;


end.
