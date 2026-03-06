{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 23.05.2001
  Die Definition der Strukturen wird hier ausgewählt}

unit Strukt1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus, dStruktur;

type
  TStrukturAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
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
    HierarchischeDarstellung1: TMenuItem;
    NumerischeDarstellung1: TMenuItem;
    AlphabetischeDarstellung1: TMenuItem;
    N3: TMenuItem;
    Unterpunkt1: TMenuItem;
    procedure Run;
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Beenden(Sender: TObject);
    function  SuchSelected : integer;
    procedure NeuButtonClick(Sender: TObject);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DelButtonClick(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Nr:integer; NeuFlag:boolean);
    procedure Hierarchie(Sender: TObject);
    procedure NumSort(Sender: TObject);
    procedure AlphaSort(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
  public
    { Public-Deklarationen }
    Data : StrukturType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, Strukt2, Match, Mvz, dStruktur;

{$R *.DFM}

procedure TStrukturAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TStrukturAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TStrukturAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('3246:Auswahl der Struktur-Definition'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Struk1Koord,WFix.Struk1KoGross,NetJobNr);
end;

procedure TStrukturAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  //WFix.AnalyseAnzeigeArt:=AnzeigeArt;
  MerkScreenPosSize(self,WFix.Struk1Koord,WFix.Struk1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TStrukturAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TStrukturAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TStrukturAuswahl.Run;
begin
  Anzeigeart:=0; // Hierarchisch
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TStrukturAuswahl.NeuButtonClick(Sender: TObject);
var i,sn,NeuNr,Stufe : integer;
    found : boolean;
    st,MerkSh : astring;
    hSatz,vSatz : StrukturType;
    n : TTreeNode;
    //IP : array [1..5] of byte;
    procedure SetIp(b0,b1,b2,b3,b4:byte);
    begin
      //IP[0]:=b0; IP[1]:=b1; IP[2]:=b2; IP[3]:=b3; IP[4]:=b4;
    end;
    function GetIpStr(var Satz:StrukturType; Stufe:integer) : string;
    var i : integer;
    begin
      Result:='';
      for i:=1 to Stufe do Result:=Result+Rights('000'+Stri(Satz.IP[i]),3);
    end;
begin
  if CheckZugriffT(18)=false then exit;
  NeuNr:=0;
  for sn:=1 to fFilesize(fStruktur)-1 do
    begin
      LoadStruktur(sn,Data);
      if Data.Nummer=0
        then begin NeuNr:=sn; break; end;
    end;
  if NeuNr=0
    then NeuNr:=fFilesize(fStruktur);  // hinten anfügen
  Clear(Data,Sizeof(Data));
  Data.Nummer:=NeuNr;
  SetStr('?',Data.Kuerzel,Sizeof(Data.Kuerzel));
  Blank(Data.Kennung,Sizeof(Data.Kennung));
  if Sender=Unterpunkt1
    then
      begin
        n:=TreeView.Selected;
        if n=nil then exit;
        st:=n.Text;
        if Length(st)=0 then; // zu trace-zwecken
        LoadStruktur(Integer(n.Data),hSatz);
        Stufe:=hSatz.Stufe;
        if Stufe>=5
          then begin ZurInfo(gx('3247:Eine weitere Unterteilung ist nicht möglich!')); exit; end;
        st:=GetIpStr(hSatz,Stufe);
        MerkSh:='';
        for i:=1 to fFilesize(fStruktur)-1 do
          begin
            LoadStruktur(i,vSatz);
            if GetIpStr(vSatz,Stufe)=st
              then
                if GetIpStr(vSatz,Stufe+1)>MerkSh
                  then MerkSh:=GetIpStr(vSatz,Stufe+1);
          end;
        if Length(MerkSh)>0
          then
            begin
              for i:=1 to Stufe do MerkSh:=Copy(MerkSh,4,255); // pro Stufe ein Template wegnehmen
              i:=ValNr(Copy(MerkSh,1,3));
              i:=i+1;
              Data.IP:=hSatz.IP;
              Data.IP[Stufe+1]:=i;  // hier die nächste Stufe eintragen, evtl auch 1 beim Endknoten
              SetStrukturString(GetStrukturString(Data),Data); // einmal richtig belegen
            end
          else
            begin
              MerkSh:='';
              StrukturVz.FirstStr(st,sn,found);
              while found do
                begin
                  if Copy(st,1,1)='1' then MerkSh:=st;
                  StrukturVz.NextStr(st,sn,found);
                end;
              if Length(MerkSh)=0
                then st:='1'
                else st:=Stri(ValNr(Copy(MerkSh,2,1))+1);
              calls.SetStrukturString(st,Data);
            end;
        if StrukturVz.ReadStr(Data.Kennung)=0
          then StrukturVz.InsertStr(Data.Kennung,NeuNr);
      end;
  SaveStruktur(NeuNr,Data);
  SatzEingabe(NeuNr,true);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TStrukturAuswahl.SatzEingabe(Nr:integer; NeuFlag:boolean);
var Prg : TStrukturEingabe;
begin
  if CheckZugriffT(17)=false then exit; 
  Application.CreateForm(TStrukturEingabe,Prg);
  Prg.Run(Nr,Neuflag);
end;

procedure TStrukturAuswahl.DelButtonClick(Sender: TObject);
var i,Nr,snr : integer;
begin
  if CheckZugriffT(18)=false then exit;
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then Nr:=MerkSelected
    else Nr:=SuchSelected;
  if Nr<=0 then exit;
  snr:=Nr;
  if snr=0 then exit;
  if NetLock(fStruktur,snr,NetJobNr)=false then exit;
  LoadStruktur(snr,Data);
  WinClr(gx('3249:Struktur löschen'));
  WinSet(gx('3250:Die Struktur ')+Stri(Data.Nummer)+' = '+Strip(Data.Kuerzel)+gx('3251: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        StrukturVz.DeleteStr(Data.Kennung,snr);
        TStrukturData.StaticLoescheStruktur(Data.Nummer);
        DeleteDatenSatz(fStruktur,snr);
      end;
  NetUnlock(fStruktur,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TStrukturAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    VonKey,NurString : string;
    Sofortdruck : boolean;
    procedure Nummernliste(SortFlag:integer);
        var sn,nr,Stufe : integer;
            st : string;
            Drucker : TDru;
            ms : TMemorystream;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('3252:Liste der Produkt-Strukturen'));
                  if Length(NurString)>0
                    then PrintLine(gx('3253:Struktur-Zweig ')+NurString);
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  SetSchrift(36,0,0,'');
                  PrintXY(1,-1,gx('3254:Struktur'));
                  PrintXY(18,-1,gx('3255:Beschreibung'));
                  PrintXY(50,-1,gx('3256:Konto Inland'));
                  PrintXY(64,-1,gx('3257:Kto.EU'));
                  PrintXY(71,-1,gx('3258:Kto.Ausland'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemorystream.Create;
          StrukturVz.GetSatznrListe(ms);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('3259:Struktur-Liste');
              Stufe:=0;
              for sn:=0 to (ms.Size div 4)-1 do
                begin
                  ms.Position:=sn*4;
                  ms.Read(nr,4);
                  LoadStruktur(nr,Data);
                  st:=GetStrukturStringAusKey(Data.Kennung);
                  if Copy(st,1,Length(NurString))=NurString
                  then
                  begin
                    if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                      then begin NewKopf; Stufe:=Data.Stufe; end;
                    //RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                    if Stufe<>Data.Stufe
                      then
                        begin
                          RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
                          PrintNewline;
                          Stufe:=Data.Stufe;
                        end;
                    PrintXY(1,-1,calls.GetStrukturString(Data));
                    PrintXY(18,-1,Strip(Data.Kuerzel));
                    PrintXYR(58,-1,Stri(Data.KontoInland));
                    PrintXYR(68,-1,Stri(Data.KontoEgAusland));
                    PrintXYR(78,-1,Stri(Data.KontoSoAusland));
                    //if Data.AutoAuswert=1
                    //  then PrintXY(79,-1,'X');
                    PrintNewline;
                    PrintNewline;
                    if Film.Abbruch then break;
                  end;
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
  DruFrag.LabelVon.Caption:=gx('3260:Nur Struktur :');
  DruFrag.LabelBis.Caption:=gx('3261:Bis Struktur :');
  DruFrag.LabelBis.Visible:=false;
  DruFrag.Caption:=gx('3262:Struktur-Liste drucken');
  DruFrag.SortFlag.Visible:=false;
  DruFrag.Von.Text:='';
  DruFrag.Bis.Text:='9.99.99.99.999';
  DruFrag.Bis.Visible:=false;
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('3263:Kurzliste, 1-zeilig'));
  DruFrag.ListNr.ItemIndex:=0;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonKey:=calls.GetStrukturKeyAusString(DruFrag.Von.Text);
  NurString:=calls.GetStrukturStringAusKey(VonKey);
  //BisKey:=calls.GetStrukturKeyAusString(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Nummernliste(DruFrag.Sortflag.ItemIndex);
  end;
  DruFrag.Free;
end;

procedure TStrukturAuswahl.HelpButtonClick(Sender: TObject);
var control : integer;
begin
  WinClr(gx('3264:Struktur auswählen'));
  WinSet(gx('3265:Eine Struktur versucht eine gewisse Logik in die Analysearten und die zu untersuchenden Produkte'));
  WinSet(gx('3266:zu bringen. Dabei wird eine hierarchische Baumstruktur verwendet, wie sie auch bei Netzwerkadressen'));
  WinSet(gx('3267:oder Internet-Identifikationen anzutreffen ist.'));
  WinSet(gx('3268:Die Schreibweise ist z.B. 1.1.2.4.15 und wird jeweils mit einem Punkt getrennt.'));
  WinSet('');
  WinSet(gx('3269:Die erste Ziffer entscheidet an oberster Stelle zwischen Food / NonFood'));
  WinSet(gx('3270:Die weiteren Stellen nehmen für jeden Zweig weitere Einschränkungen vor.'));
  WinSet(gx('3271:Diese Zuordnung in einer Analysenart entscheidet, in welchem Bereich diese Analysenart'));
  WinSet(gx('3272:verwendet werden kann. Nur im zugelassenen Bereich ist diese Analysenart dann einsetzbar.'));
  WinSet(gx('3273:In einer Analysenart lassen sich bis zu 5 Strukturen zuordnen.'));
  WinShowIcon(0,1,control);
end;

procedure TStrukturAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('3274:Analysearten - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TStrukturAuswahl.Hierarchie(Sender: TObject);
var mx,pn : integer;
    pfound : boolean;
    ps : astring;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    procedure ZeigePunktUndUnterpunkte(pn,Stufe:integer; n:TTreeNode);
    var sn,l : integer;
        found : boolean;
        st,sh : astring;
        Satz : StrukturType;
    const le : array [1..5] of byte = (2,4,6,8,0); // Längen, die im Schlüssel gelten
    begin
      Info.Up;
      LoadStruktur(pn,Satz);
      n:=TreeView.Items.AddChildObject(n,GetStrukturString(Satz)+'  '+
                                         Strip(Satz.Kuerzel),Ptr(Satz.Nummer));
      if not(Stufe in [1..4]) then exit; // es kann keine Unterpunkte mehr geben
      if Satz.Stufe<>Stufe then exit; // Fehler in den Daten, nicht weiter suchen
      l:=le[Stufe];

      Stufe:=Stufe+1;  // auf nächste Stufe schalten
      st:=Stri(Stufe)+Copy(Satz.Kennung,2,10);  // auf nächste Stufe schalten
      st:=Copy(st,1,l);
      sh:=st;  // auf diese Zeichen prüfen
      StrukturVz.SearchStr(st,sn,found);
      while found do
        begin
          if Copy(st,1,l)=sh
            then ZeigePunktUndUnterpunkte(sn,Stufe,n);
          StrukturVz.NextStr(st,sn,found);
          if Copy(st,1,l)<>sh
            then found:=false;
        end;
    end;
begin
  AnzeigeArt:=0;
  Application.CreateForm(TInfoTextanzeige,Info);
  mx:=StrukturVz.Anzahl;
  Info.SetMax(mx,sx1(gx('3275:Es sind %1 Datensätze gespeichert'),Stri(mx)));
  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('3276:Strukturen'),Ptr(0)); // 0. Stufe = Anker
  StrukturVz.FirstStr(ps,pn,pfound);
  while pfound do
    begin
      if Copy(ps,1,1)='1'
        then
          begin
            ZeigePunktUndUnterpunkte(pn,1,n1);
            StrukturVz.NextStr(ps,pn,pfound);
          end
        else pfound:=false;
    end;
  n1.Expand(true);  // vollständig aufblättern
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TStrukturAuswahl.NumSort(Sender: TObject);
var h,snr : integer;
    Satz : StrukturType;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
    n1 : TTreeNode;
begin
  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fStruktur)-1,'');

  n1:=TreeView.Items.AddObjectFirst(nil,gx('3277:Methoden (numerisch)'),Ptr(0)); // 0. Stufe = Anker
  ms:=TMemorystream.Create;
  StrukturVz.GetSatznrListe(ms);
  Info.SetMax(StrukturVz.Anzahl,gx('3278:Es sind ')+Stri(fFilesize(fStruktur)-1)+gx('3279: Datensätze gespeichert'));
  for h:=(ms.Size div 4)-1 downto 0 do
    begin
      Info.Up;
      ms.Position:=h*4;
      ms.Read(snr,4);
      LoadStruktur(snr,Satz);
      if Satz.Nummer>0
        then
          begin
            TreeView.Items.AddChildObjectFirst(n1,GetStrukturString(Satz)+'  '+
                                             Strip(Satz.Kuerzel),Ptr(Satz.Nummer));
          end;
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('3280:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  ms.Free;
  Info.Free;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TStrukturAuswahl.AlphaSort(Sender: TObject);
var h,snr : integer;
    Satz : StrukturType;
    Info : TInfoTextanzeige;
    Stl : TStringlist;
    n1 : TTreeNode;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fStruktur)-1,'');

  n1:=TreeView.Items.AddObjectFirst(nil,gx('3281:Methoden (alphabetisch)'),Ptr(0)); // 0. Stufe = Anker
  Stl:=TStringlist.Create;
  for h:=1 to fFilesize(fStruktur)-1 do
    begin
      LoadStruktur(h,Satz);
      if Satz.Nummer>0
        then Stl.Add(Copy(NoBlank(Satz.Kuerzel)+Space(10),1,10)+Stri(h));
    end;
  Stl.Sort;
  Info.SetMax(Stl.Count,gx('3282:Es sind ')+Stri(Stl.Count)+gx('3283: Datensätze gespeichert'));
  for h:=Stl.Count-1 downto 0 do
    begin
      Info.Up;
      snr:=ValNr(Copy(Stl[h],11,6));
      LoadStruktur(snr,Satz);
      TreeView.Items.AddChildObjectFirst(n1,GetStrukturString(Satz)+'  '+
                                         Strip(Satz.Kuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('3284:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  Stl.Free;
  Info.Free;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TStrukturAuswahl.TreeViewClick(Sender: TObject);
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
    then SatzEingabe(j,false)
    else
      if j<0
        then                      // "Neuen Datensatz" ausgewählt
          begin
            NeuButtonClick(nil);
          end;
end;

procedure TStrukturAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  if Sender=HierarchischeDarstellung1 then Anzeigeart:=0;
  if Sender=NumerischeDarstellung1 then Anzeigeart:=1;
  if Sender=AlphabetischeDarstellung1 then Anzeigeart:=2;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : NumSort(Sender);
   2 : AlphaSort(Sender);
  end;
end;

procedure TStrukturAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
  TreeView.Selected:=TreeView.GetNodeAt(MousePos.x,MousePos.y);
end;

procedure TStrukturAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TStrukturAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(14,0);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;


end.
