{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 02.12.2002
  Stand  : 02.12.2002
  Die Adressen-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit Adress1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TAdressAuswahl = class(TForm)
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

uses Druck1, Funktion, Film, InfoText, Adress2, Match;

{$R *.DFM}

procedure TAdressAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TAdressAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TAdressAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('423:Adressen - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Adress1Koord,WFix.Adress1KoGross,NetJobNr);
end;

procedure TAdressAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  WFix.AdressAnzeigeArt:=Anzeigeart;
  MerkScreenPosSize(self,WFix.Adress1Koord,WFix.Adress1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TAdressAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TAdressAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TAdressAuswahl.Run;
begin
  Anzeigeart:=WFix.AdressAnzeigeArt;
  if Anzeigeart>2 then Anzeigeart:=2;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TAdressAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(1,NeuNr);      // neue Nr als Vorgabe und 3=Betrieb
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;               // und das Formular wieder frei geben
  snr:=AdressNrVz.ReadInt(NeuNr);
  LoadAdress(snr,Data);
  if (Data.Nummer>0) and (Length(Strip(Data.LKuerzel))>0)
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
  if AltNr=0 then AltNr:=NeuNr;
end;

procedure TAdressAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
begin
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  NeuSnr:=AdressNrVz.ReadInt(NeuNr);
  if NeuNr=0 then exit;
  if NeuSnr>0 then exit;
  Data.Nummer:=NeuNr;
  InsertIntegerSatz(fAdress,NeuNr,NeuSnr);  // belegt neuen Speicher

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=AdressNrVz.ReadInt(AltNr);
  LoadAdress(AltSnr,Data);
  if AltSnr=0 then SetStr(gx('424:unbekannt'),Data.LKuerzel,SizeOf(Data.LKuerzel));

  AdressNrVz.InsertInt(NeuNr,NeuSnr);
  Data.Nummer:=NeuNr;
  Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
  SaveAdress(NeuSnr,Data);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TAdressAuswahl.SatzEingabe(Nr:integer);
var Prg : TAdressStamm;
begin
  Application.CreateForm(TAdressStamm,Prg);
  Prg.Run(Nr);
end;

procedure TAdressAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  snr:=AdressNrVz.ReadInt(LaNr);
  if snr=0 then exit;
  if NetLock(fAdress,snr,NetJobNr)=false then exit;
  LoadAdress(snr,Data);
  WinClr(gx('425:Adressen löschen'));
  WinSet(gx('426:Die Adresse ')+stri(Data.Nummer)+' = '+Strip(Data.LKuerzel)+gx('427: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        AdressNrVz.DeleteInt(Data.Nummer,snr);
        AdressSuVz.DeleteStr(Data.LKuerzel,snr);
        DeleteDatenSatz(fAdress,snr);
      end;
  NetUnlock(fAdress,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TAdressAuswahl.DrButtonClick(Sender: TObject);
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
            0 : AdressNrVz.GetSatznrListe(ms);
            1 : AdressSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=AdressNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('428:Adressstammsätze');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadAdress(nr,Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr)
                    then
                      begin
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('429:Adressen - Stammsatz'));
                        PrintWord(gx('430:Adresse-Nr. ')+Stri(Nummer)+' ');
                        SetStyle(1,0,0);
                        PrintWord(Strip(LKuerzel));
                        SetStyle(-1,0,0);
                        PrintNewline;
                        PrintNewline;
                        SetSchrift(30,0,0,''); // verkleinert
                        PrintXYR(80,-1,gx('431:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
                        SetSchrift(40,0,0,''); // wieder normal
                        PrintTab(1);
                        PrintLine(gx('432:Adressnummer       : ')+Stri(Nummer));
                        PrintLine(gx('433:Kürzel             : ')+Strip(LKuerzel));
                        PrintLine(gx('434:Name               : ')+Strip(Name));
                        PrintLine(gx('435:Zusatz             : ')+Strip(Zusatz1));
                        PrintLine(gx('436:Straße             : ')+Strip(LStrasse));
                        PrintLine(gx('437:PLZ Ort            : ')+Strip(Ort));
                        PrintLine(gx('438:Telefon            : ')+Strip(Telefon));
                        PrintLine(gx('439:Telefax            : ')+Strip(Telefax));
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
                  PrintStand(gx('440:Adressen - Nummernliste'));
                  if (Vonnr>1) or (Bisnr<9999)
                    then PrintLine(gx('441:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
              //  PrintRahmen(5);
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('442:Adress-'));
                  PrintXY(10,-1,gx('443:Kürzel'));
                  PrintXY(60,-1,gx('444:Telefon'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('445:Nummer '));
                  PrintXY(10,-1,gx('446:Name und Anschrift'));
                  PrintXY(60,-1,gx('447:Fax/eMail'));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : AdressNrVz.GetSatznrListe(ms);
            1 : AdressSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=AdressNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('448:Adressen-Kurzliste');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadAdress(nr,Satz);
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
  DruFrag.LabelVon.Caption:=gx('449:Von Adresse :');
  DruFrag.LabelBis.Caption:=gx('450:Bis Adresse :');
  DruFrag.Caption:=gx('451:Adressenliste drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('452:Kompletter Stammsatz'));
  DruFrag.ListNr.Items.Add(gx('453:Kurzliste, 4-zeilig'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  DruFrag.SortFlag.Items.Add(gx('454:lt. Auswahl'));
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

procedure TAdressAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TAdressAuswahl.HelpButtonClick(Sender: TObject);
begin
  //HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TAdressAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('455:Betriebsadressen - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TAdressAuswahl.Hierarchie(Sender: TObject);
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

  n1:=TreeView.Items.AddObjectFirst(nil,gx('456:Adressen-Stammdaten'),Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(AdressNrVz.Anzahl div 16,gx('457:Es sind ')+Stri(AdressNrVz.Anzahl)+gx('458: Adressen gespeichert'));
  ms:=TMemorystream.Create;
  AdressNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadAdress(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+' '+
                                             Strip(Satz.LKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('459:<Neue Adresse>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TAdressAuswahl.TreeViewClick(Sender: TObject);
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

procedure TAdressAuswahl.AlphaSortClick(Sender: TObject);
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

  n1:=TreeView.Items.AddObjectFirst(nil,gx('460:Adressen (alphabetisch)'),Ptr(0));

  Info.SetMax(AdressSuVz.Anzahl div 16,gx('461:Es sind ')+Stri(AdressNrVz.Anzahl)+gx('462: Adressen gespeichert'));
  ms:=TMemorystream.Create;
  AdressSuVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadAdress(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Strip(Satz.LKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('463:<Neue Adresse>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TAdressAuswahl.NumSortClick(Sender: TObject);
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

  n1:=TreeView.Items.AddObjectFirst(nil,gx('464:Adressen'),Ptr(0));

  Info.SetMax(AdressNrVz.Anzahl div 16,gx('465:Es sind ')+Stri(AdressNrVz.Anzahl)+gx('466: Adressen gespeichert'));
  ms:=TMemorystream.Create;
  AdressNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadAdress(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+
               ' '+Strip(Satz.LKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('467:<Neue Adresse>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TAdressAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : NumSortClick(Sender);
   2 : AlphaSortClick(Sender);
  end;
end;

procedure TAdressAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TAdressAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TAdressAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TAdressAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(4,0);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;

procedure TAdressAuswahl.AuswahlWord1Click(Sender: TObject);
var i,j,sn,mx,z : integer;
    ok : boolean;
    fn : string;
    Prg : TAdressStamm;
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
    procedure CheckFeld(Org,Ausw:string);
    begin
      Ausw:=Strip(Ausw);
      if Length(Ausw)=0 then exit;
      if Pos(Ups(Ausw),Ups(Org))=0 then ok:=false;
    end;
    procedure WriteFeld(st:string; mehr:boolean);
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
      WriteFeld(Strip(KuSatz.BinKuLiNr),true);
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
      WriteFeld(gx('468:KuNr'),true);
      WriteFeld(gx('469:Kürzel'),true);
      WriteFeld(gx('470:Firma'),true);
      WriteFeld(gx('471:Zusatz'),true);
      WriteFeld(gx('472:Strasse'),true);
      WriteFeld(gx('473:LandKZ'),true);
      WriteFeld(gx('474:PLZ'),true);
      WriteFeld(gx('475:Ort'),true);
      WriteFeld(gx('476:Postfach'),true);
      WriteFeld(gx('477:PostfachPlz'),true);
      WriteFeld(gx('478:Telefon'),true);
      WriteFeld(gx('479:Telefax'),true);
      WriteFeld(gx('480:eMail'),true);
      WriteFeld(gx('481:Internet'),true);
      WriteFeld(gx('482:RgAdrFirma'),true);
      WriteFeld(gx('483:RgAdrZusatz'),true);
      WriteFeld(gx('484:RgAdrStrasse'),true);
      WriteFeld(gx('485:RgAdrLandKz'),true);
      WriteFeld(gx('486:RgAdrPlz'),true);
      WriteFeld(gx('487:RgAdrOrt'),true);
      WriteFeld(gx('488:BinKuNr'),true);
      WriteFeld(gx('489:Katalog'),true);
      WriteFeld(gx('490:Brief'),true);
      WriteFeld(gx('491:Valoo'),true);
      WriteFeld(gx('492:NeuKz'),true);
      WriteFeld(gx('493:Mailing1'),true);
      WriteFeld(gx('494:MailDat1'),true);
      WriteFeld(gx('495:Mailing2'),true);
      WriteFeld(gx('496:MailDat2'),true);
      WriteFeld(gx('497:Aktion'),false);
    end;
begin
  Application.CreateForm(TAdressStamm,Prg);
  Prg.Run(0);
  Prg.ShowModal;
  Auswahl:=Prg.Data;
  Prg.Free;
  fn:=Strip(InputBox(gx('498:Name der WORD-Adressendatei'),gx('499:Dateiname für die WORD-Adressen ?'),gx('500:WordAdr.txt')));
  if Length(fn)=0 then exit;
  try
    fs:=TFileStream.Create(fn,fmCreate or fmShareExclusive);
  except
    ZurInfo(gx('501:Die Datei ')+fn+gx('502: kann nicht beschrieben werden.'));
    exit;
  end;
  WriteWordKopf;
  ms:=TMemorystream.Create;
  AdressNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(mx div 16,'');
  z:=0;
  for j:=0 to mx-1 do
    begin
      if (j and $0f)=$0f then Info.Up;
      ms.Position:=j*4;
      ms.Read(sn,4);
      LoadAdress(sn,KuSatz);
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
  WinClr(gx('503:WORD-Serienbrief vorbereitet'));
  WinSet(gx('504:Es wurden ')+stri(z)+gx('505: Adressen in die Import-Datei ')+fn+gx('506: geschrieben.'));
  WinShowIcon(0,1,i);
end;

procedure TAdressAuswahl.Auswahltreffen1Click(Sender: TObject);
var ok : boolean;
    n1,n2 : TTreenode;
    Prg : TAdressStamm;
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
  Application.CreateForm(TAdressStamm,Prg);
  Prg.Run(0);
  Prg.ShowModal;
  Auswahl:=Prg.Data;
  Prg.Free;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(TreeView.Items.Count,'');
  n1:=TreeView.TopItem;
  n1.Text:=gx('507:Adressen (mit Einschränkungen)');
  while n1<>nil do
    begin
      Info.Up;
      if Integer(n1.Data)>0
        then
          begin
            GetAdress(Integer(n1.Data),KuSatz);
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

end.
