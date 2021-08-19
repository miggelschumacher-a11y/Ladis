{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 23.05.2001
  Die neuen Ergebnistexte werden hier ausgewählt}

unit ErgTxt1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TDefErgTextAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueLohnart1: TMenuItem;
    Aendern: TMenuItem;
    Loeschen: TMenuItem;
    N2: TMenuItem;
    Listedrucken1: TMenuItem;
    N1: TMenuItem;
    Panel1: TPanel;
    NeuButton: TSpeedButton;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    DelButton: TSpeedButton;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    NumerischeSortierung1: TMenuItem;
    AlphabetischeSortierung1: TMenuItem;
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
    procedure AlphaSortAnzeige(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure NumerischeSortierung1Click(Sender: TObject);
    procedure AlphabetischeSortierung1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
    MerkArt : integer;
  public
    { Public-Deklarationen }
    Data : ErgTextType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, ErgTxt2;

{$R *.DFM}

procedure TDefErgTextAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : if Sender=TreeView then TreeViewClick(Sender);
    27,
    210 : Close;
    216 : CheckJobChange(NetJobNr);
    311 : Print;
  end;
end;

procedure TDefErgTextAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TDefErgTextAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1480:Auswahl der Ergebnis-Definition'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.DefAn1Koord,WFix.DefAn1KoGross,NetJobNr);
end;

procedure TDefErgTextAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.DefAn1Koord,WFix.DefAn1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TDefErgTextAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TDefErgTextAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TDefErgTextAuswahl.Run;
begin
  Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TDefErgTextAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(6,NeuNr);      // neue Nr als Vorgabe und 3=Betrieb
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  snr:=NeuNr;
  LoadErgText(snr,Data);
  if Length(Strip(Data.Kuerzel))>0
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
end;

procedure TDefErgTextAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
    Ergebnis : ErgtextType;
begin
  if CheckZugriffT(39)=false then exit;
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  if NeuNr=0 then exit;
  NeuSnr:=NeuNr;
  Clear(Ergebnis,Sizeof(Ergebnis));
  while fFilesize(fErgebnistext)<NeuSnr do
    begin
      fSeek(fErgebnistext,fFilesize(fErgebnistext));
      fWrite(fErgebnistext,Ergebnis);
    end;
  Ergebnis.Nummer:=NeuNr;
  SaveErgText(NeuNr,Ergebnis);

  AltSnr:=AltNr;
  LoadErgText(AltSnr,Data);
  if AltSnr=0
    then
      begin
        Clear(Data,Sizeof(Data));
      end;
  Data.Nummer:=NeuNr;
  fSeek(fErgebnistext,NeuSnr);
  fWrite(fErgebnistext,Data);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TDefErgTextAuswahl.SatzEingabe(Nr:integer);
var Prg : TErgebnisText;
begin
  if CheckZugriffT(37)=false then exit;
  Application.CreateForm(TErgebnisText,Prg);
  Prg.Run(Nr);
end;

procedure TDefErgTextAuswahl.DelButtonClick(Sender: TObject);
var i,Nr,snr : integer;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then Nr:=MerkSelected
    else Nr:=SuchSelected;
  if Nr<=0 then exit;
  snr:=Nr;
  if snr=0 then exit;
  if CheckZugriffT(39)=false then exit;
  if NetLock(fErgebnistext,snr,NetJobNr)=false then exit;
  LoadErgText(snr,Data);
  WinClr(gx('1482:Ergebnistext löschen'));
  WinSet(gx('1483:Den Ergebnistext ')+Stri(Data.Nummer)+' = '+Strip(Data.Kuerzel)+gx('1484: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        Clear(Data,Sizeof(Data));
        SaveErgText(snr,Data);
      end;
  NetUnlock(fErgebnistext,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TDefErgTextAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    vonnr,bisnr : integer;
    Sofortdruck : boolean;
    procedure Nummernliste(komplett:boolean);
        var i,nr : integer;
            Drucker : TDru;
            Stl : TStringlist;
            Satz : ErgTextType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1485:Liste der Ergebnisdefinitionen'));
                  if (Vonnr>1) or (Bisnr<9999)
                    then PrintLine(gx('1486:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  PrintXY(1,-1,gx('1487:Erg-Nr.'));
                  if Komplett
                    then PrintXY(10,-1,gx('1488:Kürzel,  Text-D, Text-E'))
                    else PrintXY(10,-1,gx('1489:Kürzel'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Stl:=TStringlist.Create;
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1490:Ergebnis-Definitionen');
              for nr:=1 to fFilesize(fErgebnistext)-1 do
               with Satz do
                begin
                  fSeek(fErgebnistext,nr);
                  fRead(fErgebnistext,Satz);
                  if (nr>=Vonnr) and (nr<=Bisnr) and (Length(Strip(Satz.Kuerzel))>0)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
                        if Komplett
                          then RahmenXY(1,PrintNr,80,PrintNr+9,1,0,0)
                          else RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                        PrintXYR(4,-1,Stri(nr));
                        PrintXY(10,-1,Kuerzel);
                        PrintNewline;
                        if Komplett
                          then
                            begin
                              GetStlFromBuffer(Satz.Textblock,Sizeof(Satz.Textblock),Stl);
                              for i:=0 to Min(Stl.Count-1,7) do
                                begin
                                  // hier kann noch die Schrift eingestellt werden
                                  PrintXY(10,PrintNr+i,Stl[i]);
                                end;
                              PrintNr:=PrintNr+8;
                            end;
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
          Film.Free;
          Stl.Free;
          Drucker.Free;
        end;
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('1491:Von Ergebnistext :');
  DruFrag.LabelBis.Caption:=gx('1492:Bis Ergebnistext :');
  DruFrag.Caption:=gx('1493:Ergebnis-Def.-Liste drucken');
  DruFrag.SortFlag.Visible:=false;
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='9999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('1494:Komplette Texte'));
  DruFrag.ListNr.Items.Add(gx('1495:Kurzliste, 2-zeilig'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Nummernliste(true);
    1 : Nummernliste(false);
  end;
  DruFrag.Free;
end;

procedure TDefErgTextAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TDefErgTextAuswahl.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1496:Zweite Seite vom Hilfesystem'));
end;

procedure TDefErgTextAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1497:Ergebnistext - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TDefErgTextAuswahl.Hierarchie(Sender: TObject);
var h : integer;
    Ergebnis : ErgTextType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fErgebnistext)-1,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1498:Ergebnistexte'),Ptr(0)); // 0. Stufe = Anker
  TreeView.Items.AddChildObject(n1,gx('1499:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  Info.SetMax(fFilesize(fErgebnistext)-1,gx('1500:Es sind ')+Stri(fFilesize(fErgebnistext)-1)+gx('1501: Datensätze gespeichert'));
  for h:=1 to fFilesize(fErgebnistext)-1 do
    begin
      Info.Up;
      fSeek(fErgebnistext,h);
      fRead(fErgebnistext,Ergebnis);
      if Length(Strip(Ergebnis.Kuerzel))>0
        then
          begin
            TreeView.Items.AddChildObject(n1,Stri(Ergebnis.Nummer)+' '+
                                             Strip(Ergebnis.Kuerzel),Ptr(Ergebnis.Nummer));
          end;
    end;
  n1.Expand(true);  // vollständig aufblättern
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefErgTextAuswahl.AlphaSortAnzeige(Sender: TObject);
var h,k : integer;
    Ergebnis : ErgTextType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    Stl : TStringlist;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fErgebnistext)-1,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Stl:=TStringlist.Create;
  for h:=1 to fFilesize(fErgebnistext)-1 do
    begin
      fSeek(fErgebnistext,h);
      fRead(fErgebnistext,Ergebnis);
      if Length(Strip(Ergebnis.Kuerzel))>0
        then Stl.Add(Copy(Ups(Ergebnis.Kuerzel),1,15)+Rights('00000'+Stri(h),5));
    end;
  Stl.Sort;
  n1:=TreeView.Items.AddObjectFirst(nil,gx('1502:Ergebnistexte (alphabetisch)'),Ptr(0)); // 0. Stufe = Anker
  TreeView.Items.AddChildObject(n1,gx('1503:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  Info.SetMax(fFilesize(fErgebnistext)-1,gx('1504:Es sind ')+Stri(fFilesize(fErgebnistext)-1)+gx('1505: Datensätze gespeichert'));
  for h:=0 to Stl.Count-1 do
    begin
      Info.Up;
      k:=ValNr(Copy(Stl[h],16,5));
      fSeek(fErgebnistext,k);
      fRead(fErgebnistext,Ergebnis);
      if Length(Strip(Ergebnis.Kuerzel))>0
        then
          begin
            TreeView.Items.AddChildObject(n1,Stri(Ergebnis.Nummer)+' '+
                                             Strip(Ergebnis.Kuerzel),Ptr(Ergebnis.Nummer));
          end;
    end;
  Stl.Free;
  n1.Expand(true);  // vollständig aufblättern
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefErgTextAuswahl.TreeViewClick(Sender: TObject);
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
      if j<0
        then                      // "Neuen Datensatz" ausgewählt
          begin
            MerkArt:=-j;            // die Art/Struktur steckt in -j
            NeuButtonClick(nil);
          end;
end;

procedure TDefErgTextAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : AlphaSortAnzeige(Sender);
  end;
end;

procedure TDefErgTextAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TDefErgTextAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TDefErgTextAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TDefErgTextAuswahl.NumerischeSortierung1Click(Sender: TObject);
begin
  AnzeigeArt:=0;
  AnzeigeRefresh(nil);
end;

procedure TDefErgTextAuswahl.AlphabetischeSortierung1Click(Sender: TObject);
begin
  AnzeigeArt:=1;
  AnzeigeRefresh(nil);
end;

end.
