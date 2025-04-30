{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 09.01.2016
  Stand  : 09.01.2016
  Die Proben-Eingangserfassung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//ES 09.01.2016 Kopie aus Probe1 übernommen und auf API angepasst
//MS 28.03.2018
//Die Routine "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.
//Wenn dieser nil ist, werden die Sprachen in der Unit "Auswert.pas" in der Routine "DruckePruefBerichtSub3" bestimmt.
//MS 17.01.2019
//Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für den ZielTyp aufgerufen.
//Ist nur relevant, wenn eine Pollenanalyse im Spiel ist.

unit Probe1a;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, uPDF,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus,
  OleServer;

type
  TAvProbeAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueProbe: TMenuItem;
    Aendern: TMenuItem;
    N2: TMenuItem;
    N1: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
    PiSort: TMenuItem;
    Panel1: TPanel;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    N3: TMenuItem;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    PiSortButton: TButton;
    Prfberichtezusammenfassen1: TMenuItem;
    PopPruefberichteBrief: TMenuItem;
    PopPruefberichteFax: TMenuItem;
    AlphaKundePINummerPBNummer1: TMenuItem;
    PiScanButton: TButton;
    AlphaButton: TButton;
    Pruefauftragdrucken1: TMenuItem;
    erweiterteSuchfunktionen1: TMenuItem;
    Schnellsuche1: TMenuItem;
    FreiTextSuche: TMenuItem;
    InfoZeigen: TMenuItem;
    Status1: TMenuItem;
    weitereFunktionen1: TMenuItem;
    Loeschen: TMenuItem;
    KuMatch: TMenuItem;
    Pruefauftraege1: TMenuItem;
    PopPruefberichtePdf: TMenuItem;
    Sortierung1: TMenuItem;
    PIperScannersuchen1: TMenuItem;
    doppeltePisuchen1: TMenuItem;
    ListederoffenenPVerstellen1: TMenuItem;
    nfosfreinenKundenoffengeradefertig1: TMenuItem;
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure Run;
    procedure Beenden(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    function  SuchSelected (Sender: TObject) : integer;
    procedure SchnellSuch(Such:string);
    procedure KundenEingabe(KuNr : integer);
    procedure NeuPruefbericht(PiDat:TTag; PiLfd:integer);
    procedure NeuEingabe(Pnr: Integer);
    procedure NeuButtonClick(Sender: TObject);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure LoadSatz(sn:integer; var Satz:ProbenType);
    procedure SaveSatz(sn:integer; var Satz:ProbenType);
    procedure DelPi(snr:integer);
    procedure DelButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Pnr,Dat,Lfd:integer);
    procedure HierarchieSub(SortArt:integer);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure PiSortClick(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure InfoZeigenClick(Sender: TObject);
    procedure TreeViewExpanding(Sender: TObject; Node: TTreeNode;
      var AllowExpansion: Boolean);
    procedure PiSortButtonClick(Sender: TObject);
    procedure TreeViewCollapsing(Sender: TObject; Node: TTreeNode;
      var AllowCollapse: Boolean);
    procedure PopPruefberichteOffenClick(Sender: TObject);
    procedure HierarchieNum(Sender: TObject);
    procedure HierarchieSuch(Sender: TObject);
    procedure DruButtonClick(Sender: TObject);
    procedure Pruefauftragdrucken1Click(Sender: TObject);
    procedure FreiTextSucheClick(Sender: TObject);
    procedure Schnellsuche1Click(Sender: TObject);
    procedure Status1Click(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure PIperScannersuchen1Click(Sender: TObject);
    procedure doppeltePisuchen1Click(Sender: TObject);
    procedure TreeViewCustomDrawItem(Sender: TCustomTreeView;
      Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure ListederoffenenAPIerstellen1Click(Sender: TObject);
    procedure nfosfreinenKundenoffengeradefertig1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    MerkSelected : integer;
    MerkNode   : TTreeNode;
    ErneutAnzeigen: boolean;
    Anzeigeart : integer;
    Data : ProbenType;
    AutoScan : boolean;
  public
    { Public-Deklarationen }
  end;


implementation

uses Druck1, Funktion, Film, Combo, InfoText, Probe2a, ProbVor1,
     Kunden2, Kunden3, Auswert, LegFrage,uEvalDB,
     Match, AusFrage, GridAusw, GridEin, MVz, uProbeManager;

{$R *.DFM}

procedure TAvProbeAuswahl.WMSteuerung(var iMessage: TWMChar);
var n,n1 : TTreeNode;
    KuNr : integer;
begin
  if iMessage.CharCode = 20  // Schließen dieses Zweiges, da der Inhalt der Verweise nicht mehr stimmt
    then
      begin
        if Anzeigeart>1 then exit; // nur bei hierarchischer Darstellung möglich
        KuNr:=iMessage.KeyData;
        n:=MerkNode;
        if n<>nil
          then
            begin
              if Copy(n.Text,1,cxPBl)=cxPB then n:=n.Parent;
              if Copy(n.Text,1,cxAPIl)=cxAPI then n:=n.Parent;
              if Copy(n.Text,1,1)='-'
                then
                  begin
                    n1:=n;
                    n:=n.Parent;
                    n:=n.Parent; // auf KuNr
                    if ValNr(n.Text)=KuNr
                      then begin n1.Collapse(true); exit; end;
                  end;
              if ValNr(n.Text)=KuNr
                then begin n.Collapse(true); exit; end;
              n:=TreeView.Items.GetFirstNode;
              if n<>nil then n:=n.getFirstChild;
              while (n<>nil) and (ValNr(n.Text)<>KuNr) do n:=n.getNextSibling;
              if n=nil then exit; // nichts gefunden
              if ValNr(n.Text)=KuNr
                then n.Collapse(true); // das wollte ich haben
            end;
      end
    else
  if iMessage.CharCode = 21  // Entfernen eines Knotens, da der Inhalt der Verweise nicht mehr stimmt
    then
      begin
        //if Anzeigeart>1 then exit; // nur bei hierarchischer Darstellung möglich
        snr:=iMessage.KeyData; // der Zeiger in die Probendatei
        n:=Treeview.Items.GetFirstNode;
        if snr<=0 then n:=nil; // keien Unsinn versuchen
        while n<>nil do
            begin
              if Integer(n.Data)=snr
                then begin n.Delete; n:=nil; end
                else n:=n.GetNext;  // bis hinten durchlaufen, alle Knoten durchsuchen
            end;
      end
    else
  if iMessage.CharCode = 22 // frei
    then
      begin
        //if iMessage.KeyData in [1..MaxPruefauftrag]
        //  then ErgebnisGrid.Row:=iMessage.KeyData;
      end
    else
      inherited;   // sucht in der Behandlungsroutine weiter nach oben durch
end;

procedure TAvProbeAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('5800:API Probeneingang erfassen'),0);
  PiScanButton.Caption:=cxAPI+'-Scan';
  PiSortButton.Caption:=cxAPI;
  ErneutAnzeigen:=false;
  AutoScan:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Probe1aKoord,WFix.Probe1aKoGross,NetJobNr);
end;

procedure TAvProbeAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.Probe1aKoord,WFix.Probe1aKoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TAvProbeAuswahl.LoadSatz(sn:integer; var Satz:ProbenType);
begin
  Clear(Satz,Sizeof(Satz));
  if fAvProben=0 then exit;
  fSeek(fAvProben,sn);
  fRead(fAvProben,Satz);
end;

procedure TAvProbeAuswahl.SaveSatz(sn:integer; var Satz:ProbenType);
begin
  if fAvProben=0 then exit;
  fSeek(fAvProben,sn);
  fWrite(fAvProben,Satz);
end;

procedure TAvProbeAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

procedure TAvProbeAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : begin
           if Sender=TreeView then TreeViewClick(Aendern);
         end;
    208 : MatchClick(KuMatch);
    27,
    210 : Close;
    311 : Print;
    216 : CheckJobChange(NetJobNr);
  end;
end;

procedure TAvProbeAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                                     Shift: TShiftState);
var Art,control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  Art:=0;
  if Sender=TreeView then Art:=9;
  KeyinControl(Art,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TAvProbeAuswahl.LInput(Sender: TObject; var Key: Char);
begin
  if Sender=TreeView then KeyInput(9,Key) else KeyInput(0,Key);
end;

function TAvProbeAuswahl.SuchSelected (Sender:TObject) : integer;
begin
  MerkNode:=TreeView.Selected;
  Result:=integer(MerkNode.Data);
end;

procedure TAvProbeAuswahl.Run;
begin
  Anzeigeart:=1;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TAvProbeAuswahl.SchnellSuch(Such:string);
var snr,KuNr,control : integer;
    st : string;
    PiSatz : ProbenType;
    KuSatz : KundenType;
begin
  if CheckZugriffT(61)=false then exit;
  st:=Ups(NoBlank(Such));
  if (Lefts(st,cxAPIl)=cxAPI) and (CharInSet(st[cxAPIl+1], ['0'..'9']))
    then
      begin
        calls.SuchAPiEintrag(st,snr);
        if snr=0
          then begin ZurInfo(Such+gx('2425: ist nicht vorhanden.')); exit; end;
        LoadAvProbe(snr,PiSatz);
        SatzEingabe(PiSatz.Kundennummer0,PiSatz.PiDat,PiSatz.PiLfd);
        exit;
      end;
  if CharInSet(st[1], ['0'..'9'])
    then
      begin
        KuNr:=ValNr(st);
        snr:=KundenNrVz.ReadInt(KuNr);
        if snr>0   // Korrektur, Kunde ist vorhanden
          then
            begin
              LoadKunde(snr,KuSatz);
              KundenEingabe(KuNr);
            end
          else
            begin
              WinClr(gx('2427:Kunde neu anlegen'));
              WinSet(gx('2428:Kunden-Nr. ')+Stri(KuNr)+gx('2429: exisitert noch nicht.'));
              WinSet(gx('2430:Neu anlegen ?'));
              WinShowIcon(3,3,control);
              if control=0 then KundenEingabe(KuNr);
            end;
        exit;
      end;

end;

procedure TAvProbeAuswahl.KundenEingabe(KuNr : integer);
var snr : integer;
    Prg : TKundenStamm;
    KuSatz : KundenType;
begin
  if KuNr<=0 then exit;
  snr:=KundenNrVz.ReadInt(KuNr);
  if snr=0
    then
      begin
        if CheckZugriffT(23)=false then exit;
        InsertIntegerSatz(fKunden,KuNr,snr);
        KundenNrVz.InsertInt(KuNr,snr);
        Clear(KuSatz,Sizeof(KuSatz));
        SetStr(gx('2431:unbekannt'),KuSatz.KKuerzel,Sizeof(KuSatz.KKuerzel));
        KuSatz.Nummer:=KuNr;
        SaveKunde(snr,KuSatz);
      end;
  if snr>0
    then
      begin
        if CheckZugriffT(21)=false then exit;
        Application.CreateForm(TKundenStamm,Prg);
        Prg.Run(KuNr);
      end;

end;

procedure TAvProbeAuswahl.NeuPruefbericht(PiDat:TTag; PiLfd:integer);
var snr : integer;
    st : string;
    ProbenSatz : ProbenType;
begin
  st:=Ups(InputBox(sx1(gx('2432:%1-Nummer eingeben'),cxAPI),sx1(gx('2433:Geben Sie die %1-Nummer ein:'),cxAPI),''));
  if Length(Strip(st))=0 then exit;
  if Lefts(st,cxAPIl)=cxAPI then Delete(st,1,2);
  snr:=AvProbPiVz.ReadStr(st);
  if snr=0 then exit;
  if CheckZugriffT(61)=false then exit;
  LoadAvProbe(snr,ProbenSatz);
  SatzEingabe(ProbenSatz.KundenNummer0,Probensatz.PiDat,Probensatz.PiLfd);
end;

procedure TAvProbeAuswahl.NeuButtonClick(Sender: TObject);
var KuNr : integer;
    PiSatz : ProbenType;
begin
  if not(Assigned(MerkNode)) then if SuchSelected(nil)=0 then;
  if (Integer(MerkNode.Data)=-4) or (Integer(MerkNode.Data)=-5)
    then NeuEingabe(ValNr(MerkNode.Text))
    else
      begin
        KuNr:=0;
        if (Copy(MerkNode.Text,1,cxAPIl)=cxAPI) and (Integer(MerkNode.Data)>0)
          then
            begin
              LoadAvProbe(Integer(MerkNode.Data),PiSatz);
              KuNr:=PiSatz.KundenNummer0;
            end;
        NeuEingabe(KuNr);
      end;
end;

procedure TAvProbeAuswahl.NeuEingabe(Pnr: Integer);
var ProbVor : TProbenVorabfrage;
begin
  if CheckZugriffT(62)=false then exit;
  Application.CreateForm(TProbenVorabfrage,ProbVor);
  if Pnr>0 then ProbVor.KundeNr.Text:=Stri(Pnr);
  ProbVor.ApiFlag:=true;
  ProbVor.PVKennzeichen.Visible:=false;
  ProbVor.Color := clWebGold;                                // XF 18.01.2016
  ProbVor.Caption := '(API) ' + ProbVor.Caption;             // XF 18.01.2016
  ProbVor.Run;  // erstes Vorbelegen und komplette Eingabe ausführen
  ErneutAnzeigen:=true;
end;

procedure TAvProbeAuswahl.nfosfreinenKundenoffengeradefertig1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
  Application.CreateForm(TAuswertFrage,Prg);
  if (ValNr(MerkNode.Text)>0) and (Integer(MerkNode.Data)<0)
    then Prg.KuNr.Text:=MerkNode.Text;
  Prg.Init(11);
end;

procedure TAvProbeAuswahl.SatzEingabe(Pnr,Dat,Lfd:integer);
var Prg : TAvProbeEin;
begin
  if CheckZugriffT(61)=false then exit;
  Application.CreateForm(TAvProbeEin,Prg);
  Prg.ParentHandle:=self.Handle;

  Prg.Run(Pnr,Dat,Lfd);
end;

procedure TAvProbeAuswahl.DelPi(snr:integer);
var i,k,sn,KuNr : integer;
    sh : string;
    n1 : TTreeNode;
begin
  if NetLock(fAvProben,snr,NetJobNr)=false then exit;
  LoadSatz(snr,Data);
  for i:=1 to MaxPruefAuftrag do
    with Data.PruefAuftrag[i] do
      if Art>0
        then
          begin
            if (PbDat>0) and (PbLfd>0)
              then ProbPbVz.DeleteStr(GetPiKey(PbDat,PbLfd),snr);
            sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
            if sn>0
              then
                begin
                  DeleteDatenSatz(fPruef,sn);
                  PruefVz.DeleteStr(GetPruefKey(Data.PiDat,Data.PiLfd,i),sn);
                end;
          end;
  AvProbPiVz.DeleteStr(GetPiKey(Data.PiDat,Data.PiLfd),snr);
  AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd),snr);
  if Data.KundenNummer1>0
    then AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1,Data.PiDat,Data.PiLfd),snr);
  if Data.KundenNummer2>0
    then AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2,Data.PiDat,Data.PiLfd),snr);
  DeleteDatenSatz(fAvProben,snr);
  for k:=0 to 2 do
    begin
      KuNr:=Data.KundenNummer0;
      if k=1 then KuNr:=Data.KundenNummer1;
      if k=2 then KuNr:=Data.KundenNummer2;
      if KuNr>0
        then
          begin
            n1:=nil;
            for i:=1 to TreeView.Items.Count-1 do
              if (TreeView.Items[i].Data=Ptr(-4)) and
                 (ValNr(TreeView.Items[i].Text)=KuNr)
                then n1:=TreeView.Items[i];
            if n1<>nil
              then
                begin
                  n1:=n1.getFirstChild;
                  sh:=cxAPI+GetPiKey(Data.PiDat,Data.PiLfd);
                  while n1<>nil do
                    if Copy(n1.Text,1,Length(sh))<>sh then n1:=n1.GetNext else break;
                  if n1<>nil
                    then
                      begin
                        while n1.getFirstChild<>nil do
                          n1.getFirstChild.Delete;   // alle Unterknoten löschen
                        n1.Delete;                   // nun diesen Knoten löschen
                      end;
                end;
          end;
    end;
  NetUnlock(fAvProben,snr,NetJobNr);
end;

procedure TAvProbeAuswahl.DelButtonClick(Sender: TObject);
var control : integer;
    KuSatz : KundenType;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then snr:=MerkSelected
    else snr:=SuchSelected(Sender);
  if snr<=0 then exit;

  if CheckZugriffT(67)=false then exit;
  if NetLock(fAvProben,snr,NetJobNr)=false then exit;
  LoadSatz(snr,Data);
  WinClr(gx('2455:Probeneingang löschen'));
  WinSet(sx2(gx('2456:Den Probeneingang %1 vom %2'),cxAPI+GetPiKey(Data.PiDat,Data.PiLfd),DatumStri(Data.PiDat)));
  GetKunde(Data.KundenNummer0,KuSatz);
  WinSet(gx('2457:für Kunde Nr. ')+stri(Data.KundenNummer0)+' = '+Strip(KuSatz.KKuerzel));
  if Data.KundenNummer1>0
    then
      begin
        GetKunde(Data.KundenNummer1,KuSatz);
        WinSet(gx('2458:und für Kunde Nr. ')+stri(Data.KundenNummer1)+' = '+Strip(KuSatz.KKuerzel));
      end;
  if Data.KundenNummer2>0
    then
      begin
        GetKunde(Data.KundenNummer2,KuSatz);
        WinSet(gx('2459:und für Kunde Nr. ')+stri(Data.KundenNummer2)+' = '+Strip(KuSatz.KKuerzel));
      end;
  WinSet(gx('2460:löschen ?'));
  WinShowIcon(1,3,control);
  NetUnlock(fAvProben,snr,NetJobNr);  // zuerst entsperren und gleich wieder sperren
  if (control=0)
    then DelPI(snr);
  //AnzeigeRefresh(nil);
end;

procedure TAvProbeAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TAvProbeAuswahl.HelpButtonClick(Sender: TObject);
begin
//  HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TAvProbeAuswahl.FormActivate(Sender: TObject);
var n1 : TTreenode;
  strABNode : string;
  strN1 : string;
  intVal3 : integer;
begin
  intVal3 := 3;
  n1 := Nil;
  strABNode := gx('2462:<ab');
  Application.OnHint:=Nil;
  Main.AktStat(gx('5801:API Proben - Auswahl'));
  if WFix.Probe1Neuaufbau=1   // nur bei 0 anzeigen, sonst für Archivsuche
    then if ErneutAnzeigen=false then exit;
  n1:=Treeview.Selected;
  if n1 = Nil then exit;
  if Copy(n1.Text,1,cxPBl)=cxPB then
    n1:=n1.Parent;
  if n1 = Nil then exit;
  if Copy(n1.Text,1,cxAPIl)=cxAPI then
    n1:=n1.Parent;
  if n1 = Nil then exit;
  if Copy(n1.Text,1,intVal3)=strABNode then
    n1:=n1.Parent;
  if n1 = Nil then exit;
  if WFix.Probe1Neuaufbau=0   // nur bei 0 anzeigen, sonst für Archivsuche
   then
    if Integer(n1.Data)=-4  // Kundensatz
     then
      begin
        TreeView.Items.BeginUpdate;
        n1.Collapse(true);
        n1.Expand(false);
        TreeView.Items.EndUpdate;
        ErneutAnzeigen:=false;
      end;
  if ErneutAnzeigen then AnzeigeRefresh(Sender);
end;

procedure TAvProbeAuswahl.HierarchieSub(SortArt:integer);
var i,knr,m,z : integer;
    st : string;
    KuSatz : KundenType;
    n,n1,n5 : TTreeNode;
    ms : TMemorystream;
    Stl : TStringlist;
    //mStl,Stl : TStringlist;
    Info : TInfoTextanzeige;
begin
  AnzeigeArt:=SortArt;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(0,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('5802:API Proben Kunde'),Ptr(0));
  //n4:=TreeView.Items.AddChildObject(n1,'<Adressen ohne Kundenstatus>',Ptr(0));
  //{evtl raus, viel schneller
  //n5:=TreeView.Items.AddChildObject(n1,'<Kunden ohne Proben>',Ptr(0));
  {}
  n1.Expand(true);      // alle bisherigen Stufen anzeigen
  Info.SetMax(KundenNrVz.Anzahl div 16,'');
  ms:=TMemorystream.Create;
  //mStl:=TStringlist.Create;
  {Stl:=TStringlist.Create;
  AvProbenVz.GetStlListe(Stl);
  l:=0;
  for i:=0 to Stl.Count-1 do
    if ValNr(Copy(Stl[i],1,8))<>l
      then
        begin
          l:=ValNr(Copy(Stl[i],1,8));  // nur die KuNr herausnehmen
          mStl.Add(Stri(l));
        end;
  Stl.Free;}
  //Application.ProcessMessages;  // versuchen, ob es schneller wird

  case SortArt of
    0 : KundenNrVz.GetSatznrListe(ms);
    1 : KundenSuVz.GetSatznrListe(ms);
  end;

  Stl:=TStringlist.Create;
  z:=0;
  for m:=ms.Size div 4 downto 1 do
    begin
      ms.Position:=(m-1)*4;
      ms.Read(knr,4);
      z:=z+1;
      if (z and $0f)=$0f then Info.Up;
      LoadKunde(knr,KuSatz);
      if KuSatz.Sperrflag=2
        then      // noch kein Kunde, 15.11.2007
        else
          begin
            //st:=GetProbenKey(KuSatz.Nummer,0,0);
            //AvProbenVz.SearchStr(st,snr,found);  // sucht einen Satz >= Suchschlüssel
            //if Vali(Copy(st,1,8))=KuSatz.Nummer
            if KuSatz.Deaktiviert=0
            //if true //mStl.IndexOf(Stri(KuSatz.Nummer))>=0
              then
                begin
                  if KuSatz.Sperrflag=1 then st:='  (-)' else st:='';
                  n:=TreeView.Items.AddChildObjectFirst(n1,Stri(KuSatz.Nummer)+' '+
                              Strip(KuSatz.KKuerzel)+st,Ptr(-4));  // -4=Kunde mit Proben
                  TreeView.Items.AddChildObjectFirst(n,gx('2465:<Proben durchsuchen>'),Ptr(0));
                end
              else
                Stl.Add(Stri(KuSatz.Nummer)+' '+Strip(KuSatz.KKuerzel));
          end;
    end;
  //mStl.Free;
  ms.Free;
  n5:=TreeView.Items.AddChildObjectFirst(n1,gx('2466:<deaktivierte Kunden>'),Ptr(0));
  //n5.MoveTo(n1,naAddChildFirst);
  for i:=0 to Stl.Count-1 do
    begin
      TreeView.Items.AddChildObjectFirst(n5,Stl[i],Ptr(-5));  // -5=deaktivierte Kunden, vormals Ku ohne Proben
    end;
  Stl.Free;
  TreeView.Items.AddChildObjectFirst(n1,gx('5805:<Neue Probe (API) erfassen>'),Ptr(-1));
  n1.Expand(false);
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Application.ProcessMessages;
end;

procedure TAvProbeAuswahl.HierarchieNum(Sender: TObject);
begin
  HierarchieSub(0);
end;

procedure TAvProbeAuswahl.HierarchieSuch(Sender: TObject);
begin
  HierarchieSub(1);
end;

procedure TAvProbeAuswahl.TreeViewClick(Sender: TObject);
var j : integer;
    n : TTreeNode;
    sh : string;
begin
  if (Sender=Aendern)
    then
      begin
        if MerkSelected=0
          then j:=SuchSelected(nil)
          else j:=MerkSelected;      // in Popup gemerkten Wert holen
      end
    else j:=SuchSelected(nil);
  MerkSelected:=0;

  if j>0
    then
      begin
              n:=MerkNode;
              sh:=n.Text;
              sh:=Copy(sh,cxAPIl+1,10); // 10 Stellen hinter PI
              Clear(Data,Sizeof(Data));
              if Valr(sh)>0
                then
                  if SuchAPiEintrag(sh,j)  // suche aus Textbaustein (ohne cxAPI) die Satznr und Archivmonat
                    then LoadSatz(j,Data);
              if Data.PIDat>0
                then SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd)
                else ZurInfo('Der Datensatz '+cxAPI+sh+' existiert nicht mehr.');
      end
    else
      begin
        if j=-1 then NeuEingabe(0);  // "Neuer Datensatz" ausgewählt
        if (j=-4) or (j=-5)
          then
            begin
              if Sender=Aendern
                then Kundeneingabe(ValNr(MerkNode.Text)); // Ku ändern
              if Sender=NeueProbe
                then NeuEingabe(ValNr(MerkNode.Text));    // Neu für Ku...
            end;
        if j=-8
          then NeuPruefbericht(0,0);
      end;
end;

procedure TAvProbeAuswahl.PiSortClick(Sender: TObject);
var j,k,m,snr,KuNr : integer;
    VonDat : TTag;
    KuSatz : KundenType;
    n1 : TTreeNode;
    sh : string;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  VonDat:=DatumVali(KurzDatumStr(Date))-2*31;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(AvProbPiVz.Anzahl div 32,sx1(gx('2469:Es sind %1 Einträge vorhanden'),Stri(AvProbPiVz.Anzahl)));
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,sx1(gx('5804:API Proben nach %1-Nummer aufgelistet'),cxAPI),Ptr(0));
  TreeView.Items.AddChildObject(n1,gx('5805:<Neue Probe (API) erfassen>'),Ptr(-1));

  ms:=TMemorystream.Create;
  AvProbPiVz.GetSatznrListe(ms);
  KundenNrVz.SetQuickFlag(true);
  for m:=ms.Size div 4 downto 1 do
      begin
        ms.Position:=(m-1)*4;
        ms.Read(snr,4);
        if (m and $1f)=$1f then Info.Up;
        LoadSatz(snr,Data);
        if Data.PiDat>=VonDat
         then
          for k:=0 to 2 do
          begin
           KuNr:=0;
           case k of
            0 : KuNr:=Data.KundenNummer0;
            1 : if Data.KundenNummer1>0 then KuNr:=Data.KundenNummer1;
            2 : if Data.KundenNummer2>0 then KuNr:=Data.KundenNummer2;
           end;
           if KuNr>0
           then
            begin
              GetKunde(KuNr,KuSatz);
              sh:=cxAPI+GetPiKey(Data.PiDat,Data.PiLfd);
              sh:=sh+'  : '+Strip(KuSatz.KKuerzel)+' : ';
              j:=0;
              case j of
               0 : sh:=sh+gx('2472:offen');
               1 : sh:=sh+gx('2473:ok');
               2 : sh:=sh+gx('2474:k.B.');
               3 : sh:=sh+gx('2475:Beanstandung');
               4 : sh:=sh+gx('2476:deaktiviert');
               else sh:=sh+'?';
              end;
              TreeView.Items.AddChildObject(n1,sh,Ptr(snr));
            end;
          end;
      end;
  KundenNrVz.SetQuickFlag(false);
  n1.Expand(false);
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TAvProbeAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : HierarchieNum(Sender);
   1 : HierarchieSuch(Sender);
   2 : PiSortClick(Sender);
  end;
end;

procedure TAvProbeAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected(Sender);
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
  NeueProbe.Default:=ValNr(MerkNode.Text)>0;
end;

procedure TAvProbeAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TAvProbeAuswahl.FormResize(Sender: TObject);
begin
  if Width<275 then Width:=275;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TAvProbeAuswahl.InfoZeigenClick(Sender: TObject);
var j,sn : integer;
    Prg : TKundenInfo;
begin
  while (MerkNode<>nil) and (Integer(MerkNode.Data)<>-4) do   // Kundeneintrag suchen
    MerkNode:=MerkNode.Parent; // nach oben hangeln
  if MerkNode=nil then exit;
  j:=ValNr(MerkNode.Text);
  if j=0 then exit;
  sn:=KundenNrVz.ReadInt(j);
  if sn=0 then exit;
  Application.CreateForm(TKundenInfo,Prg);
  Prg.Run(j);
end;

procedure TAvProbeAuswahl.TreeViewExpanding(Sender: TObject; Node: TTreeNode;
                                          var AllowExpansion: Boolean);
var i,snr,KuNr : integer;
    found : boolean;
    st,sp : astring;
    n2 : TTreeNode;
    Data : ProbenType;
begin
  AllowExpansion:=true;
  if not(Anzeigeart in [0,1]) then exit;
  if (Integer(Node.Data)>0) and (Lefts(Node.Text,cxAPIl)=cxAPI)
    then
      begin
        n2:=Node.Parent;
        st:=n2.Text;

        i:=AvProbPiVz.ReadStr(Copy(Node.Text,cxAPIl+1,10));
        LoadAvProbe(i,Data);

        TreeView.Items.BeginUpdate;
        Node.DeleteChildren;
        //TreeView.Items.AddChildObjectFirst(node,cxPB+GetPiKey(PBDat,PBLfd)+' : '+sh,Ptr(i));
        TreeView.Items.EndUpdate;
        exit;
      end;
  case Integer(Node.Data) of
   -4 : begin   // ein Kunde wird geöffnet und partiell dargestellt, ohne PBs, ohne abgeschlossen
          KuNr:=ValNr(Node.Text);
          if KuNr=0 then exit;
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          st:=GetProbenKey(KuNr,0,0);
          AvProbenVz.SearchStr(st,snr,found);
          while found do
              begin
                if Vali(Copy(st,1,8))=KuNr
                  then
                    begin
                      LoadAvProbe(snr,Data);
                      sp:=Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),60);
                      sp:=Strip(sp);
                      TreeView.Items.AddChildObjectFirst(Node,cxAPI+GetPiKey(Data.PiDat,Data.PiLfd)+' '+sp,Ptr(snr));
                      AvProbenVz.NextStr(st,snr,found);
                    end
                  else found:=false;  // Abbruch dieser Schleife
              end;
          TreeView.Items.EndUpdate;
        end;
  end;
end;

procedure TAvProbeAuswahl.PiSortButtonClick(Sender: TObject);
begin
  Anzeigeart:=2;
  AnzeigeRefresh(Sender);
end;

procedure TAvProbeAuswahl.TreeViewCollapsing(Sender: TObject; Node: TTreeNode;
                                                   var AllowCollapse: Boolean);
begin
  AllowCollapse:=true;
  if not(Anzeigeart in [0,1]) then exit;
  case Integer(Node.Data) of
   -4 : begin                          // verringert die Zahl der Knoten
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          TreeView.Items.AddChildObjectFirst(Node,gx('2514:<abgeschlossene Proben>'),Ptr(-10));
          TreeView.Items.EndUpdate;
        end;
  end;                                                                          
end;

procedure TAvProbeAuswahl.PopPruefberichteOffenClick(Sender: TObject);
var st : astring;
    sn,DrNr : integer;
    found : boolean;
    Drucker : TDru;
    n : TTreeNode;
    Info : TInfoTextanzeige;
    procedure Drucksub(st:aString);
    var i,sn : integer;
        MitKopf : boolean;
        PrSatz : PruefType;
        AnSatz : AnalyseType;
    begin
      MitKopf:=false;
      if Sender=PopPruefberichtePdf then MitKopf:=true;
      if Sender=PopPruefberichteFax then MitKopf:=true;
      st:=Copy(st,cxAPIl+1,10);
      sn:=AvProbPiVz.ReadStr(st);
      if NetLock(fAvProben,sn,NetJobNr)=false then exit;
      LoadAvProbe(sn,Data);
      auswert.DruckeEingangsbestaetigung(Data,Drucker);
      SaveAvProbe(sn,Data);
      NetUnlock(fAvProben,sn,NetJobNr);
    end;
begin
  if MerkNode=nil then SuchSelected(nil);
  if MerkNode=nil then exit;
  st:=MerkNode.Text;
  DrNr:=2;
  if Sender=PopPruefberichteFax then DrNr:=3;
  if Sender=PopPruefberichtePdf then DrNr:=4;
  if DrNr>0
    then
      begin
        Drucker:=TDru.Create();
        Drucker.Reset(DrNr);
        Drucker.Titel:='Angekündigte Probeneingänge';
      end;
  if Lefts(st,cxAPIl)=cxAPI
    then DruckSub(st)
    else
  if Lefts(st,cxPBl)=cxPB
    then
      begin
        n:=MerkNode.Parent;
        if Copy(n.Text,1,cxAPIl)=cxAPI
          then DruckSub(n.Text);
      end
    else
  if Integer(MerkNode.Data)=-4
    then
      begin
        if ValNr(st)>0
          then       // tatsächlich ein Kunde
            begin
              n:=MerkNode.getFirstChild;
              while (n<>nil) do
                begin
                  if Copy(n.Text,1,cxAPIl)=cxAPI
                    then DruckSub(n.Text);
                  n:=n.GetNextSibling;
                end;
              if DrNr=4 then Drucker.Titel:=gx('2532:KU')+Stri(ValNr(st));
            end;
      end
    else
  if MerkNode.Parent=nil      // Wurzel: alle Kunden prüfen
    then
      begin
        Application.CreateForm(TInfoTextanzeige,Info);
        Info.SetMax(AvProbPiVz.Anzahl,sx1(gx('2533:Es sind %1 Einträge vorhanden'),Stri(AvProbPiVz.Anzahl)));
        AvProbPiVz.FirstStr(st,sn,found);       // durchläuft alle Proben
        while found do
          begin
            Info.Up;
            DruckSub(cxAPI+st);
            AvProbPiVz.NextStr(st,sn,found);
          end;
        Info.Close;
      end;
  if DrNr>0
    then
      begin
        if Drucker.PrintPageNr>0
          then
            if DrNr=4
              then Drucker.Print
              else Drucker.Preview;
        Drucker.Free;
      end;
end;

procedure TAvProbeAuswahl.DruButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    Sofortdruck : boolean;
    procedure ListeDerAPis;
    var snr : integer;
        PiSatz : ProbenType;
        Drucker : TDru;
        procedure Newkopf;
        begin
          with Drucker do
            begin
                if PrintNr>0 then PrintNewpage;
                StartPage(2,0,0);
                PrintStand('Liste der APIs');
                SetSchrift(36,0,0,'');
            end;
        end;
    begin
      Drucker:=TDru.Create();
      Drucker.Reset(1);  // 1=Brief,2=Blanko,3=Fax
      for snr:=1 to fFilesize(fAvProben)-1 do
       with Drucker do
        begin
          LoadAvProbe(snr,PiSatz);
          if (PrintNr=0) or (PrintNr>68)
            then Newkopf;
          PrintXY(1,-1,Stri(snr));
          if PiSatz.PiDat>0
            then
              begin
                PrintXY(6,-1,cxAPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd));
                PrintXY(20,-1,gx('2544:Ku')+Stri(PiSatz.Kundennummer0));
                if PiSatz.KundenNummer1>0 then PrintWord('/'+Stri(PiSatz.Kundennummer1));
                if PiSatz.KundenNummer2>0 then PrintWord('/'+Stri(PiSatz.Kundennummer2));
                PrintXY(32,-1,Lefts(Strip(PiSatz.Produkt)+' '+Strip(PiSatz.Charge1),32));
                PrintNewline;
              end;
        end;
      if Drucker.PrintPageNr>0
        then if Sofortdruck then Drucker.Print else Drucker.Preview;
      Drucker.Free;
    end;
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('2550:Von Kunde :');
  DruFrag.LabelBis.Caption:=gx('2551:Bis Kunde :');
  DruFrag.Caption:=gx('2552:Formulare und Listen drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.Sortflag.Visible:=false;
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add('aktuelle Liste der APIs');
  DruFrag.ListNr.ItemIndex:=0;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  case DruFrag.ListNr.ItemIndex of
    0 : ListeDerAPis;   // 09.01.2016, kann auch in Probe1 übernommen werden
  end;
  DruFrag.Free;
end;

procedure TAvProbeAuswahl.Pruefauftragdrucken1Click(Sender: TObject);
var i,j,sn,KuNr : integer;
    st : string;
    PrArr  : PPruefArrayType;
    ms : TMemorystream;
    Stl : TStringlist;
    FaSatz : FaktuType;
    Drucker : TDru;
    mEvalData : TEvalData;
    procedure CheckEintrag(alles:boolean);
    var i,LastPaNr,KuNrTemp : integer;
        ok : boolean;
        st : string;
    begin
      PbAnlegen(Data.PiDat,Data.PiLfd);  // vervollständigen
      LoadPruefArr(Data,PrArr);
      ok:=false; KuNrTemp:=0;

      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
          then
            if (PrArr^[i].Analyseart>0) and
               (PrArr^[i].PaNr=0) and
               ((KuNr=0) or (KuNr=GetKuNrFuerAuftrag(i,Data)))
              then begin ok:=true; KuNrTemp:=GetKuNrFuerAuftrag(i,Data); end;
      if ok
        then     // nun passende PA suchen oder neue PA vergeben
          begin
            LastPaNr:=0;
            for i:=1 to fFilesize(fFaktu)-1 do
              begin
                fSeek(fFaktu,i);
                fRead(fFaktu,FaSatz);
                if (FaSatz.KuNr=KuNrTemp) and             // dieser Kunde
                   (FaSatz.PiDat=Data.PiDat) and          // nur dieser Tag
                   (FaSatz.FaktuDat=0)          // noch nicht fakturiert oder alles
                  then LastPaNr:=FaSatz.PaNr;
              end;
            if (LastPaNr=0) and ok
              then    // kein passender, offener Tag gefunden für diesen Kunden
                begin
                  LastPaNr:=VerbrauchePaNr;
                  if LastPaNr>0
                    then FaktuAnlegen(LastPaNr,KuNrTemp,Data.PiDat)
                    else
                      begin
                        WinClr(gx('2559:kein Zugriff auf PA-Nummer'));
                        WinSet(gx('2560:Es kann z.Zt. keine PA-Nummer ermittelt werden.'));
                        WinSet(gx('2561:Wahrscheinlich befindet sich ein anderer PC in den Systemstammdaten.'));
                        WinShowIcon(0,2,i);
                      end;
                end;
            for i:=1 to MaxPruefAuftrag do
              if Data.PruefAuftrag[i].Art>0
                then
                  begin
                    if (PrArr^[i].PaNr=0) and (GetKuNrFuerAuftrag(i,Data)=KuNrTemp)
                      then
                        begin
                          sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                          if NetLock(fPruef,sn,0)
                            then
                              begin
                                fSeek(fPruef,sn);
                                fRead(fPruef,PrArr^[i]);
                                PrArr^[i].PaNr:=LastPaNr;
                                fSeek(fPruef,sn);
                                fWrite(fPruef,PrArr^[i]);
                                NetUnlock(fPruef,sn,0);
                              end;
                        end;
                    st:=Stri(PrArr^[i].PaNr);
                    if Stl.IndexOf(st)=-1 then Stl.Add(st);  // falls neu, dann merken
                  end;
          end
        else                                // es ist nichts nachzutragen, aber
          if ((Data.Abgeschlossen=0) or alles) or
             (KuNr=0) or
             (Data.PIDat>=DatumVali(Datum)-10)  // oder noch nicht zu alt (7-10 Tage)
            then                             // noch nicht dicht: prüfen
              begin
                for i:=1 to MaxPruefAuftrag do
                  if Data.PruefAuftrag[i].Art>0
                    then
                      begin
                        st:=Stri(PrArr^[i].PaNr);
                        if Stl.IndexOf(st)=-1 then Stl.Add(st);  // falls neu, dann merken
                      end;
              end;
    end;
begin
  if MerkNode=nil then exit;
  st:=MerkNode.Text;
  Drucker:=TDru.Create();
  Drucker.Titel:=gx('2562:Prüfaufträge');
  Drucker.Reset(0);
  KuNr:=ValNr(Strip(st));  // nur belegt, falls auf Kunde geklickt wurde
  if MerkNode=TreeView.TopItem
    then KuNr:=-1;
  // 1. Klick auf Kunde ergibt eine Liste aller PAs, die noch nicht fakturiert wurden
  // 2. Klick auf Auftrag ergibt eine Liste aller PAs, die im Auftrag enthalten sind
  // 3. Klick auf PB ergibt nur den PA, in dem die PB steckt
  Stl:=TStringlist.Create;
  New(PrArr);
  Clear(PrArr^,Sizeof(PrArr^));
  if KuNr<>0
    then              // allgemein: alles neue ausdrucken
      begin
        ms:=TMemorystream.Create;
        AvProbPiVz.GetSatznrListe(ms);
        ms.Position:=0;
        while ms.Position<ms.Size do
          begin
            ms.Read(sn,4);
            LoadAvProbe(sn,Data);
            if (KuNr=-1) or (Data.KundenNummer0=KuNr) or (Data.KundenNummer1=KuNr) or (Data.KundenNummer2=KuNr)
              then CheckEintrag(false);
          end;
        ms.Free;
        st:='';
      end;
  if Lefts(st,cxAPIl)=cxAPI
    then
      begin
        KuNr:=ValNr(MerkNode.Parent.Text);
        if KuNr=0 then KuNr:=ValNr(MerkNode.Parent.Parent.Text);
        sn:=AvProbPiVz.ReadStr(Copy(st,cxAPIl+1,10));
        LoadAvProbe(sn,Data);
        CheckEintrag(true);  // prüfe, ob etwas zu drucken dabei ist
        st:='';
      end;
  Dispose(PrArr);

  Stl.Sort;
  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData:= TEvalData.Create;
  try
    for i:=0 to Stl.Count-1 do
     if ValNr(Stl[i])>0
     then
      begin
        sn:=FaktuVz.ReadInt(ValNr(Stl[i]));
        if sn>0
          then
            begin
              fSeek(fFaktu,sn);
              fRead(fFaktu,FaSatz);
              if (FaSatz.FaktuDat=0) or (KuNr=0) // direkte oder allgemeine Anwahl
                then
                  begin
                    if KuNr=0 then KuNr:=FaSatz.KuNr;
                    Data.PIDat:=FaSatz.PiDat;
                    Data.KundenNummer0:=KuNr;
                    sn:=Drucker.PrintPagenr;
                    if FaSatz.FaktuDat>0
                      then DruckeProbenPruefauftrag(FaSatz.PaNr,
                                                    KuNr,
                                                    2,
                                                    Data.
                                                    PiDat,Drucker,
                                                    nil, // TDoPA_BemerkungPrc
                                                    function(const aPI: string; aPA: integer): string
                                                    begin
                                                      result := TProbeManager.StaticGetPIPA_Bemerkung(aPI,aPA);
                                                    end,
                                                    nil, // TSaveProbenAnalysenListe
                                                    nil, // TProbenAnalysenListe
                                                    nil, // THoleProbenAnalysePA_BemerkungDB
                                                    nil, // TDoPruefauftragGedrucktAm
                                                    TPruefauftragModus.pamDruck
                                                    )   // nur alte
                      else DruckeProbenPruefauftrag(FaSatz.PaNr,
                                                    KuNr,
                                                    3,
                                                    Data.PiDat,
                                                    Drucker,
                                                    nil,  // TDoPA_BemerkungPrc
                                                    function(const aPI: string; aPA: integer): string
                                                    begin
                                                      result := TProbeManager.StaticGetPIPA_Bemerkung(aPI,aPA);
                                                    end,
                                                    nil, // TSaveProbenAnalysenListe
                                                    nil, // TProbenAnalysenListe
                                                    nil, // THoleProbenAnalysePA_BemerkungDB
                                                    nil, // TDoPruefauftragGedrucktAm
                                                    TPruefauftragModus.pamDruck
                                                    );  // auch neue hinzufügen
                  end;
            end;
      end;
    if (mEvalData.PA_ProbenAnalyseListe.Count > 0)
    then PostMessage(Application.MainFormHandle,
                     cOnEvalDB_Call,
                     Integer(mEvalData),
                     Integer(cEvalDataFreeMem));
  finally
//    mEvalData.Free;
  end;

  if Drucker.PrintPageNr>0
    then Drucker.Preview;
  Drucker.Free;
end;

procedure TAvProbeAuswahl.FreiTextSucheClick(Sender: TObject);
var snr : integer;
    mj : TMonatJahr;
    st,sh, sh1 : string;                                                        //MD 18.10.2013
    KuNr : integer;
    n,n2,FirstFound : TTreeNode;
    PSatz : ProbenType;
begin
  //if Integer(MerkNode.Data)>0 then MerkNode:=MerkNode.Parent; // aus PI auf Kunde
  //if Integer(MerkNode.Data)>0 then MerkNode:=MerkNode.Parent; // oder aus PB über PI auf Kunde
  while (MerkNode<>nil) and (Integer(MerkNode.Data)<>-4) do   // Kundeneintrag suchen
    MerkNode:=MerkNode.Parent; // nach oben hangeln
  if (MerkNode=nil) or (Integer(MerkNode.Data)<>-4)
    then
      begin
        ZurInfo(gx('2569:Bitte auf einen Kunden oder eine PI eines Kunden klicken.'));
        exit;
      end;
  MerkNode.Selected:=true;
  KuNr:=ValNr(MerkNode.Text);
  st:=InputBox(gx('2570:Freie Textsuche einer Probe für ')+Stri(KuNr),gx('2571:Geben Sie ein passendes Textfragment ein:'),'');
  if Length(st)=0 then exit;
  sh:=NoBlank(Ups(st));

  TreeView.Items.BeginUpdate;
  MerkNode.Expand(true);
  Application.ProcessMessages;                                                  //MD 09.05.2012 zur Sicherheit
  FirstFound:=nil;
  n:=MerkNode.getFirstChild;
  while (n<>nil) do
    begin
      //if (Integer(n.Data)=0) or (Copy(n.Text,1,3)=gx('2572:<ab'))
      //  then if n.HasChildren then n:=n.getFirstChild;  // in Unterzweig gehen
      if Copy(n.Text,1,cxAPIl)=cxAPI
        then
          begin
            calls.SuchPiEintrag(n.Text,snr,mj);
            if mj=0
              then LoadAvProbe(snr,PSatz)
              else LoadArProbe(snr,PSatz);
              sh1:= NoBlank(Ups(PSatz.Charge1)) +  NoBlank(Ups(PSatz.Charge2)); //MD 18.10.2013
            if (Pos(sh, sh1)>0)                                                 //MD 18.10.2013
              then
                begin
                  if FirstFound=nil
                    then begin FirstFound:=n; n.Selected:=true; Treeview.Selected:=n; end;
                  n:=n.getNextSibling;
                end
              else
                begin
                  n2:=n;
                  n:=n.getNextSibling;
                  if n=nil
                    then n:=n2.Parent.GetNextSibling;  // nächstes Elternelement
                  if Copy(n2.Text,1,cxAPIl)=cxAPI then n2.Delete;
                end;
          end
        else n:=n.getNext; //Sibling;   // nur in dieser Ebene
    end;
  if FirstFound<>nil then FirstFound.MakeVisible;
  TreeView.Items.EndUpdate;
end;

procedure TAvProbeAuswahl.Schnellsuche1Click(Sender: TObject);
var st : string;
begin
  st:=InputBox(sx2(gx('2573:Schnellsuche per %1 oder %2'),cxAPI,cxPB),
               sx2(gx('2574:Geben Sie die %1- oder %2-Nummer ein:'),cxAPI,cxPB),'');
  if Length(st)>0
    then SchnellSuch(NoBlank(Ups(st)));
end;

procedure TAvProbeAuswahl.Status1Click(Sender: TObject);
var i,control,z, mSeite : integer;
    mj : TMonatJahr;
    st,sh : string;
    PSatz : ProbenType;
    PrSatz : PruefType;
    AnSatz : AnalyseType;
    Drucker : TDru;
    MerkAr : array [0..MaxPruefAuftrag] of integer;
begin
  if MerkNode=nil then SuchSelected(nil);
  if Integer(MerkNode.Data)<=0 then exit;
  if Copy(MerkNode.Text,1,cxPBl)=cxPB
    then MerkNode:=MerkNode.Parent;   // von PB auf PI gehen
  if Copy(MerkNode.Text,1,cxAPIl)<>cxAPI then exit;
  calls.SuchPiEintrag(MerkNode.Text,snr,mj);
  if mj=0
    then LoadAvProbe(snr,PSatz)    // lfd
    else LoadArProbe(snr,PSatz); // Archiv
  WinClr(gx('2575:Status der Probe ')+Copy(MerkNode.Text,1,11));
  WinSet(gx('2576:Infos zu ')+Strip(PSatz.Charge1)+' '+Strip(PSatz.Charge2));
  WinSet(gx('2577:Probeneingang : ')+DatumStri(PSatz.ProbenEingang)+gx('2578:, erfasst von "')+Stri(PSatz.ErfassKz)+'"');
  z:=0;
  mSeite := 0;
  for i:=1 to MaxPruefAuftrag do
    if PSatz.PruefAuftrag[i].Art>0
      then
        begin
          GetAnalyseart(PSatz.PruefAuftrag[i].Art,Ansatz);
          case PSatz.PruefAuftrag[i].PruefErgebnis of
            0 : sh:=gx('2579:offen');
            1 : sh:='ok';
            2 : sh:=gx('2580:k.B.');
            3 : sh:=gx('2581:Beanstandung');
            4 : sh:=gx('2582:deaktiviert');
            else sh:='?';
          end;
          WinSet(gx('2583:Analyse : ')+Strip(AnSatz.Kurztext)+' = '+sh);
          GetPruefung(PSatz.PiDat,PSatz.PiLfd,i,PrSatz);
          if PrSatz.Beginn.Dat=0
            then st:='- - -'
            else st:=DatumStri(PrSatz.Beginn.Dat)+gx('2584: um ')+ZeitStri(PrSatz.Beginn.Zeit);
          WinSet(gx('2585:  gestartet : ')+st);
          if PrSatz.Ende.Dat>0
            then st:=DatumStri(PrSatz.Ende.Dat)+gx('2586: um ')+ZeitStri(PrSatz.Ende.Zeit)
            else st:=gx('2587:läuft noch, Dauer ca. ')+ZeitStri(AnSatz.UntersuchungsDauer);
          if PrSatz.Beginn.Dat>0
            then WinSet(gx('2588:  beendet  : ')+st);
          if PSatz.PruefAuftrag[i].PBDat>0
            then
              begin
                WinSet(gx('2589:  Der Prüfbericht hat die Nummer ')+cxPB+
                       GetPiKey(PSatz.PruefAuftrag[i].PBDat,PSatz.PruefAuftrag[i].PBLfd));
                z:=z+1; MerkAr[z]:=i;
              end;
        end;
  if z>0
    then
      begin
        WinSet(gx('2590:Prüfberichte nochmals drucken ?'));
        WinShowIcon(3,3,control);
        if control=0
          then
            begin
              Drucker:=TDru.Create();
              Drucker.Titel:=gx('2591:Prüfberichte');
              for i:=1 to z do
                begin
                  GetPruefung(PSatz.PiDat,PSatz.PiLfd,MerkAr[i],PrSatz);
                  GetAnalyseart(PSatz.PruefAuftrag[MerkAr[i]].Art,AnSatz);
      			      // MS 28.03.2018 Beginn
                  //Die Routine "DruckePruefBericht" wird mit einem zusätzlichen Parameter für achen aufgerufen.(Hier nil)
                  DruckePruefbericht(true,false,0,PSatz,PrSatz,AnSatz,Drucker,false,nil,mSeite);
                end;
              Drucker.Preview;
              Drucker.Free;
            end;
      end
    else WinShowIcon(0,1,control);
end;

procedure TAvProbeAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(2,0);
  Prg.ShowModal;
  n1:= Treeview.Items.GetFirstNode;
  if n1<>nil then n1:= n1.GetNext;

  while n1<>nil do
    if ValNr(n1.Text)=Prg.SuchNummer
      then begin {n1.Expand(true)}; n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.getNextSibling;
  if n1=nil
    then
      begin
        n1:=TreeView.TopItem.getFirstChild;
        while n1<>nil do
          if Pos(gx('2606:<Kunden'),n1.Text)>0
            then begin n1:=n1.getFirstChild; break; end
            else n1:=n1.getNextSibling;
        while n1<>nil do
          if ValNr(n1.Text)=Prg.SuchNummer
            then begin {n1.Expand(true)}; n1.Selected:=true; n1.MakeVisible; break; end
            else n1:=n1.getNextSibling;
      end;
  Prg.Free;
end;

procedure TAvProbeAuswahl.PIperScannersuchen1Click(Sender: TObject);
var st : string;
    procedure StartPieingabe(st:string; Ulfd:integer);
    var i,sn : integer;
        Prsatz: Prueftype;
    begin
      if calls.CheckZugriffT(61)=false then exit;
      sn:=AvProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if sn>0
        then
          begin
            Application.ProcessMessages; // 06.05.2011
            LoadAvProbe(sn,Data);
            for i := 1 to MaxPruefAuftrag do
              begin
                if Data.PruefAuftrag[i].Art > 0
                  then
                    begin
                      getPruefung(Data.PIDat,Data.PILfd,i,PrSatz);
                      GetBestGrenzen(Data.PruefAuftrag[i].Art, PrSatz, False);
                      sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                      fSeek(fPruef,sn);
                      fWrite(fPruef,PrSatz);
                    end;
              end;

            SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd); // ab 26.05.05
          end
        else
          begin
            ZurInfo(sx1(gx('2686:Diese %1-Nummer existiert nicht!  '),cxAPI)+cxAPI+st);
          end;
    end;
begin
  if CheckZugriffT(61)=false then exit;
  ErneutAnzeigen:=false;
  repeat
    AutoScan:=false;
    // hier eine LED auf grün schalten, z.B. über COM1
    Panel1.Color:=clLime;
    st:=Strip(InputBox(sx1(gx('2689:%1 per Scanner aufrufen'),cxAPI),sx1(gx('2690:Bitte die %1-Nummer abscannen:'),cxAPI),''));
    Panel1.Color:=clBtnFace;
    // jetzt die LED auf rot schalten, z.B. über COM1
    if Length(st)>0
     then
     begin
      if Length(st)=13
        then Delete(st,1,1);
      if Length(st)=11
        then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
      if Length(st)=12
       then
        begin
          if Lefts(st,1)='9'  // Etikettendrucker oder Eingangsbestätigung gescannt
            then
              begin
                st:=Copy(st,2,10);
                StartPieingabe(st,0);  // PI aufrufen
                st:='';
              end
            else ZurInfo(gx('2691:falsches Label gescannt !'));
        end
      else ZurInfo(gx('2692:falsches Label gescannt !'));
     end;
  until Length(st)=0;
  ActiveControl:=TreeView;
end;

procedure TAvProbeAuswahl.doppeltePisuchen1Click(Sender: TObject);  // ab 04.12.06 lokal suchen
var i,j,sn,control : integer;
    st : string;
    b1,b2 : boolean;
    Vz : TMVerz;
    PSatz : ProbenType;
    Info : TInfoTextanzeige;
begin
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.ObenText.Caption:=gx('2695:Die Datenverzeichnisse werden neu aufgebaut.');
  Info.SetMax(fFileSize(fAvProben) div 64,gx('2696:doppelte Proben suchen...'));
  b1:=false; b2:=false;
  Vz:=TMVerz.Create;
  Vz.Assign(NormDirVz+'TMP'+Stri(PcNr)+'.VES',10,1);  //##
  for sn:=1 to fFilesize(fAvProben)-1 do
    begin
      if (sn and $3f)=1 then Info.Up;
      fSeek(fAvProben,sn);
      fRead(fAvProben,PSatz);
      st:=GetPiKey(PSatz.PiDat,PSatz.PiLfd);
      i:=Vz.ReadStr(st);
      if i>0
        then
          begin
            // doppelt vorhanden
            b1:=true;
            WinClr(gx('2697:doppelte PI vorhanden'));
            WinSet(cxAPI+st+gx('2698: ist doppelt vorhanden:'));
            fSeek(fAvProben,i);
            fRead(fAvProben,PSatz);
            WinSet(gx('2699:Satznr=')+Stri(i)+gx('2700: für KuNr.')+Stri(PSatz.KundenNummer0)+gx('2701: mit Status=')+Stri(PSatz.Abgeschlossen));
            fSeek(fAvProben,sn);
            fRead(fAvProben,PSatz);
            WinSet(gx('2702:Satznr=')+Stri(sn)+gx('2703: für KuNr.')+Stri(PSatz.KundenNummer0)+gx('2704: mit Status=')+Stri(PSatz.Abgeschlossen));
            WinSet(gx('2705:Soll ein Satz gelöscht werden ?'));
            WinShowIcon(1,3,control);
            if control=0
              then
                begin
                  j:=ValNr(InputBox(gx('2706:doppelte Probennummer löschen'),gx('2707:Welchen Satz löschen (')+Stri(i)+gx('2708: oder ')+Stri(sn)+')?',''));
                  if (j=i) or (j=sn)
                    then
                      begin
                        if j=i then begin Vz.DeleteStr(st,i); Vz.InsertStr(st,sn); end;
                        fSeek(fAvProben,j);
                        fRead(fAvProben,PSatz);
                        ProbPiVz.DeleteStr(st,j);
                        st:=GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd);
                        if AvProbenVz.ReadStr(st)>0
                          then AvProbenVz.DeleteStr(GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd),j);
                        DeleteDatensatz(fAvProben,j);
                        if j=i then j:=sn else j:=i;  //auf andere Nr wechseln
                        fSeek(fAvProben,j);
                        fRead(fAvProben,PSatz);
                        st:=GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd);
                        if ProbPiVz.ReadStr(st)<>j
                          then ProbPiVz.InsertStr(st,j);
                        if AvProbenVz.ReadStr(st)<>j
                          then AvProbenVz.InsertStr(GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd),j);
                        b2:=true;
                      end;
                end;
          end
        else Vz.InsertStr(st,sn);
    end;
  vz.Free;
  DeleteFile(NormDirVz+'TMP'+Stri(PcNr)+'.VES');  //##
  Info.Free;
  if b1 and b2
    then ZurInfo(gx('2709:Es wurden Änderungen vorgenommen. Bitte alle ausloggen und Hilfsprogramme/Reorganisieren !'))
    else
      if b1
        then ZurInfo(sx1(gx('2710:Es wurden zwar %1-Doppel gefunden, diese wurden jedoch nicht geändert !!!'),cxAPI))
        else ZurInfo(sx1(gx('2711:Es wurden keine %1-Doppel gefunden.'),cxAPI));
end;

procedure TAvProbeAuswahl.TreeViewCustomDrawItem(Sender: TCustomTreeView;
  Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  DefaultDraw:=true;
end;

procedure TAvProbeAuswahl.ListederoffenenAPIerstellen1Click(Sender: TObject);
    var j,snr : integer;
        found : boolean;
        st : astring;
        KuSatz : KundenType;
        Info : TInfoTextanzeige;
        Stl : TStringlist;
        Drucker : TDru;
    begin
      Drucker:=TDru.Create();
      Drucker.Reset(0);
      Drucker.Titel:=sx1(gx('2721:Offene %1'),cxAPI);
      Application.CreateForm(TInfoTextanzeige,Info);

      Info.SetMax(AvProbPiVz.Anzahl,sx2(gx('2722:Es sind %1 %2-Proben gespeichert'),Stri(AvProbPiVz.Anzahl),cxAPI));
      Stl:=TStringlist.Create;
      Stl.BeginUpdate;
      AvProbPiVz.FirstStr(st,snr,found);
      while found do
        begin
          Info.Up;
          LoadAvProbe(snr,Data);
          if Data.KundenNummer0>0
            then
              Stl.Add(Rights('000000'+Stri(Data.PiDat),5)+
                             Rights('000'+Stri(Data.PiLfd),3)+
                             Rights('00000'+Stri(snr),6));
          AvProbPiVz.NextStr(st,snr,found);
        end;
      Stl.EndUpdate;
      Stl.Sort;

      for j:=0 to Stl.Count-1 do
            begin
              st:=Stl[j];
                with Drucker do
                  begin
                    if (PrintNr=0) or (PrintNr>66)
                      then
                        begin
                          if PrintNr>1 then PrintNewPage;
                          StartPage(2,0,0);
                          PrintStand(sx1(gx('2723:Liste der %1-Proben'),cxAPI));
                          SetSchrift(36,0,0,'');
                          PrintXY(1,6,cxAPI+gx('2724:-Nummer'));
                          PrintXY(15,6,gx('2725:Datum'));
                          PrintXYR(30,6,gx('2726:Kunden-Nr'));
                          PrintXY(32,6,gx('2727:Kunde'));
                          PrintXY(55,6,gx('2728:Probenbezeichnung'));
                          RahmenXY(1,6,80,6,1,0,0);
                          PrintNr:=7;
                        end;
                    LoadPvProbe(Vali(Copy(st,9,6)),Data);
                    GetKunde(Data.KundenNummer0,KuSatz);
                    PrintXY(1,-1,cxAPI+GetPiKey(Data.PiDat,Data.PiLfd));
                    PrintXY(15,-1,DatumStri(Data.PIDat));
                    PrintXYR(30,-1,Stri(KuSatz.Nummer));
                    PrintXY(32,-1,Strip(KuSatz.KKuerzel));
                    PrintXY(55,-1,Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),30));
                    PrintNewline;
                  end;
            end;
      Info.Close;
      Stl.Free;
      if Drucker.PrintNr>0 then Drucker.PrintNewpage;
      Drucker.Preview;
      Drucker.Free;
    end;

end.
