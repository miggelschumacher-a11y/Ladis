{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 11.08.1997
  Die Zeiterfassung-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit Info1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TInfoAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueLohnart1: TMenuItem;
    Aendern: TMenuItem;
    Loeschen: TMenuItem;
    N2: TMenuItem;
    Listedrucken1: TMenuItem;
    N1: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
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
    DefButton: TButton;
    Definition1: TMenuItem;
    InfoZeigen: TMenuItem;
    procedure Run;
    procedure Beenden(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function  SuchSelected (Sender: TObject) : integer;
    procedure NeuEingabe(Pnr,Dat: Integer);
    procedure NeuButtonClick(Sender: TObject);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure LoadTageszettel(sn:integer; var Tageszettel:InfoBlockType);
    procedure SaveTageszettel(sn:integer; var Tageszettel:InfoBlockType);
    procedure DelButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Pnr,Dat:integer);
    procedure Hierarchie(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure AlphaSortClick(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure InfoZeigenClick(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    MerkSelected : integer;
    ErneutAnzeigen: boolean;
    Anzeigeart : integer;
    InfoDef : InfoDefType;
    Data : InfoBlockType;
  public
    { Public-Deklarationen }
  end;


implementation

uses Druck1, Funktion, Film, InfoText, Info2, Kunden3;

{$R *.DFM}

procedure TInfoAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1537:Zeiterfassung - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Zeit1Koord,WFix.Zeit1KoGross,NetJobNr);
end;

procedure TInfoAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.Zeit1Koord,WFix.Zeit1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TInfoAuswahl.LoadTageszettel(sn:integer; var Tageszettel:InfoBlockType);
begin
  Clear(Tageszettel,Sizeof(Tageszettel));
  if fInfoblock=0 then exit;
  fSeek(fInfoblock,sn);
  fRead(fInfoblock,Tageszettel);
end;

procedure TInfoAuswahl.SaveTageszettel(sn:integer; var Tageszettel:InfoBlockType);
begin
  if fInfoblock=0 then exit;
  fSeek(fInfoblock,sn);
  fWrite(fInfoblock,Tageszettel);
end;

procedure TInfoAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

procedure TInfoAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : if Sender=TreeView then TreeViewClick(Sender);
    27,
    210 : Close;
    311 : Print;
    216 : CheckJobChange(NetJobNr);
  end;
end;

procedure TInfoAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

function TInfoAuswahl.SuchSelected (Sender:TObject) : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TInfoAuswahl.Run;
begin
  if fFilesize(fInfodef)=0
    then Clear(InfoDef,Sizeof(InfoDef))
    else begin fSeek(fInfoDef,0); fRead(fInfoDef,InfoDef); end;
  Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TInfoAuswahl.NeuButtonClick(Sender: TObject);
begin
  NeuEingabe(0,0);
end;

procedure TInfoAuswahl.NeuEingabe(Pnr,Dat: Integer);
var NeuPnr,NeuSnr : integer;
    NeuDat : TTag;
    NeuNrFragen: TNeuNrFragen;
begin
  if CheckZugriffT(202)=false then exit;
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(8,0);      // neue Nr als Vorgabe und 8=Tageszettel
  if Pnr>0
    then begin NeuNrFragen.AltNummer.Text:=Stri(Pnr); end;
  if Dat>0
    then begin NeuNrFragen.NeuNummer.Text:=DatumStri(Dat); end;
  if NeuNrFragen.ShowModal>0 then;
  NeuPnr:=NeuNrFragen.ErgAltNr;
  NeuDat:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  if (NeuPnr=0) or (NeuDat=0) then exit;
  if DatumTest(DatumStri(NeuDat))=0 then exit;
  if KundenNrVz.ReadInt(NeuPnr)=0 then exit;

  NeuSnr:=InfoVz.ReadStr(GetInfoKey(NeuPnr,NeuDat));
  if NeuSnr=0
    then
      begin
        InsertIntegerSatz(fInfoblock,NeuPnr,NeuSnr);  // belegt neuen Speicher
        InfoVz.InsertStr(GetInfoKey(NeuPnr,NeuDat),NeuSnr);
        Clear(Data,Sizeof(Data));
        Data.KuNr:=NeuPnr;
        Data.Dat:=NeuDat;
        SaveTageszettel(NeuSnr,Data);
        AnzeigeRefresh(nil);
      end;
  LoadTageszettel(NeuSnr,Data);
  //Show;
  ActJob(NetJobNr,self);

  SatzEingabe(NeuPnr,NeuDat);
  ErneutAnzeigen:=true;
end;

procedure TInfoAuswahl.SatzEingabe(Pnr,Dat:integer);
var Prg : TInfoEin;
begin
  Application.CreateForm(TInfoEin,Prg);
  Prg.Run(Pnr,Dat);
end;

procedure TInfoAuswahl.DelButtonClick(Sender: TObject);
var i : integer;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then snr:=MerkSelected
    else snr:=SuchSelected(Sender);
  if snr<=0 then exit;
  if CheckZugriffT(202)=false then exit;

  if NetLock(fInfoblock,snr,NetJobNr)=false then exit;
  LoadTageszettel(snr,Data);
  WinClr(gx('1538:Tageszettel löschen'));
  WinSet(gx('1539:Den Tageszettel vom ')+DatumStri(Data.Dat)+gx('1540: für ')+stri(Data.KuNr)+//' = '+Strip(Data.Kuerzel)+
         gx('1541: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        InfoVz.DeleteStr(GetInfoKey(Data.KuNr,Data.Dat),snr);
        DeleteDatenSatz(fInfoblock,snr);
      end;
  NetUnlock(fInfoblock,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TInfoAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TInfoAuswahl.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1542:Zweite Seite vom Hilfesystem'));
end;

procedure TInfoAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1543:Zeiterfassung - Auswahl'));
  if ErneutAnzeigen then AnzeigeRefresh(Sender);
end;

procedure TInfoAuswahl.Hierarchie(Sender: TObject);
var snr,LastPn : integer;
    found : boolean;
    st : astring;
    KuSatz : KundenType;
    n,n1 : TTreeNode;
    Info : TInfoTextanzeige;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(InfoVz.Anzahl,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
     {
      anderen Monat auswählen
      PN 1 Meyer,Hans
            01.04.2001
            02.04.2001
      PN 2 Muster,Herbert
            30.04.2001
     }

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1544:Informationen (als Kunden-Liste)'),Ptr(0));
  TreeView.Items.AddChildObject(n1,gx('1545:<Neuen Infosatz erfassen>'),Ptr(-1));
  n1.Expand(true);      // alle bisherigen Stufen anzeigen
  //n1:=TreeView.Items.AddChildObject(n1,'Tageszettel in '+GiveMonatStr(AktMJ),Ptr(0));
  //n1.Expand(true);      // alle bisherigen Stufen anzeigen
  Info.SetMax(InfoVz.Anzahl,gx('1546:Es sind ')+Stri(InfoVz.Anzahl)+gx('1547: Infosätze gespeichert'));
  LastPn:=0; n:=nil;
  InfoVz.FirstStr(st,snr,found);
  while found do
    with Data do
      begin
        Info.Up;
        if true
          then
            begin
              LoadTageszettel(snr,Data);
              if Data.KuNr<>LastPn
                then
                  begin
                    GetKunde(Data.KuNr,KuSatz);
                    n:=TreeView.Items.AddChildObject(n1,Stri(KuSatz.Nummer)+' '+
                       Strip(KuSatz.KKuerzel),Ptr(-4));
                    LastPn:=Data.KuNr;
                  end;
              TreeView.Items.AddChildObjectFirst(n,DatumStri(Data.Dat),Ptr(snr));
            end;
        InfoVz.NextStr(st,snr,found);
      end;
  n1.Expand(false);
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TInfoAuswahl.TreeViewClick(Sender: TObject);
var j : integer;
begin
  if Sender=Aendern
    then
      begin
        if MerkSelected=0
          then j:=SuchSelected(TreeView.Selected)
          else j:=MerkSelected;      // in Popup gemerkten Wert holen
      end
    else j:=SuchSelected(Sender);
  MerkSelected:=0;
  {if (Sender=InfoZeigen) and (j=-4)
    then
      begin
        Application.CreateForm(TKundenInfo,Prg);
        Prg.Run(ValNr(TreeView.Selected.Text));
        exit;
      end;}

  if j>0
    then begin LoadTageszettel(j,Data); SatzEingabe(Data.KuNr,Data.Dat); end
    else
      begin
        if j=-1 then NeuEingabe(0,0);  // "Neuer Datensatz" ausgewählt
        if j=-3
          then NeuEingabe(0,DatumVali(TreeView.Selected.Text)); // Neu am Tag...
        if j=-4
          then NeuEingabe(ValNr(TreeView.Selected.Text),0);     // Neu für PN...
      end;
end;

procedure TInfoAuswahl.AlphaSortClick(Sender: TObject);
var i,snr,mx : integer;
    found : boolean;
    KuSatz : KundenType;
    n1 : TTreeNode;
    st,sh : astring;
    Stl : TStringlist;
    Info : TInfoTextanzeige;
    dn : array [0..100] of TTreeNode;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(InfoVz.Anzahl,gx('1548:Es sind ')+Stri(InfoVz.Anzahl)+gx('1549: Einträge vorhanden'));
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1550:Informationen (tageweise)'),Ptr(0));
  TreeView.Items.AddChildObject(n1,gx('1551:<Neuen Infosatz eingeben>'),Ptr(-1));
  Stl:=TStringList.Create;
  InfoVz.FirstStr(st,snr,found);
  while found do
    begin
      if Stl.Find(Copy(st,9,8),i)=false
        then Stl.Add(Copy(st,9,8));  // nur das Datum in JJMMTT
      InfoVz.NextStr(st,snr,found);
    end;
  while Stl.Count>100 do Stl.Delete(0);
  mx:=Stl.Count;

  for i:=mx-1 downto 0 do
    begin
      st:=Stl[i];
      dn[i]:=TreeView.Items.AddChildObject(n1,Copy(st,7,2)+'.'+Copy(st,5,2)+'.'+Copy(st,1,4),Ptr(-3));
    end;

  InfoVz.FirstStr(st,snr,found);
  while found do
      begin
        Info.Up;
        if Stl.Find(Copy(st,9,8),i)  // i ist Position
          then
            begin
              LoadTageszettel(snr,Data);
              GetKunde(Data.KuNr,KuSatz);
              sh:=DatumStri(Data.Dat);
              TreeView.Items.AddChildObject(dn[i],Stri(Data.KuNr)+' '+Strip(KuSatz.Firma),
                       Ptr(snr));
            end;
        InfoVz.NextStr(st,snr,found);
      end;
  //for i:=0 to mx-1 do if dn[i].Count=0 then dn[i].Delete;
  n1.Expand(false);
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TInfoAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   2 : AlphaSortClick(Sender);
  end;
end;

procedure TInfoAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected(Sender);
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TInfoAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TInfoAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TInfoAuswahl.InfoZeigenClick(Sender: TObject);
var j,sn : integer;
    Prg : TKundenInfo;
begin
  j:=ValNr(TreeView.Selected.Text);
  if j=0 then exit;
  sn:=KundenNrVz.ReadInt(j);
  if sn=0 then exit;
  Application.CreateForm(TKundenInfo,Prg);
  Prg.Run(j);
end;

end.
