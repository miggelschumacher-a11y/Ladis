{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 02.12.2002
  Stand  : 02.12.2002
  Die Parameter-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit DefZu1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TZusatzTextAuswahl = class(TForm)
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
    procedure Run(aListNr:integer);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Beenden(Sender: TObject);
    function  SuchSelected : integer;
    procedure NeuButtonClick(Sender: TObject);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DelButtonClick(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Nr:integer);
    procedure Hierarchie(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure NumSortClick(Sender: TObject);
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
    ListNr : integer;
    ListName : string;
    MerkSelected : integer;
    fs : TFilestream;
  public
    { Public-Deklarationen }
    Data : ZusatztextType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, DefZu2, Match;

{$R *.DFM}

procedure TZusatzTextAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TZusatzTextAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TZusatzTextAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fs:=nil;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1394:Definition sonstiger Hilfslisten - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.DefFp1Koord,WFix.DefFp1KoGross,NetJobNr);
end;

procedure TZusatzTextAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  FreeAndNil(fs);
  MerkScreenPosSize(self,WFix.DefFp1Koord,WFix.DefFp1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TZusatzTextAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TZusatzTextAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TZusatzTextAuswahl.Run(aListNr:integer);
begin
  ListNr:=aListNr;
  OpenZusatz(ListNr,fs);
  LoadZusatz(0,Data,fs);
  ListName:=Strip(Data.TextD);
  Caption:=Stri(ListNr)+': '+ListName;
  Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TZusatzTextAuswahl.NeuButtonClick(Sender: TObject);
var sn,NeuNr : integer;
begin
  if CheckZugriffT(97)=false then exit;
  NeuNr:=0;
  for sn:=1 to (fs.Size div Sizeof(Data))-1 do
    begin
      LoadZusatz(sn,Data,fs);
      if Data.Nummer=0
        then begin NeuNr:=sn; break; end;
    end;
  if NeuNr=0
    then NeuNr:=fs.Size div Sizeof(Data);  // hinten anfügen
  Clear(Data,Sizeof(Data));
  Data.Nummer:=NeuNr;
  SetStr('?',Data.TextD,Sizeof(Data.TextD));
  SetStr('?',Data.TextE,Sizeof(Data.TextE));
  SaveZusatz(NeuNr,Data,fs);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TZusatzTextAuswahl.SatzEingabe(Nr:integer);
var Prg : TZusatztextEingabe;
begin
  try
    Application.CreateForm(TZusatztextEingabe,Prg);
    Prg.Run(ListNr,Nr);
  except
    ZurInfo(gx('1395:Die Parametereingabe ist z.Zt. nicht möglich. Nicht genügend Speicher vorhanden.')+#13+
            gx('1396:Schließen Sie einige Fenster und versuchen es danach erneut.'));
  end;
end;

procedure TZusatzTextAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  if CheckZugriffT(97)=false then exit;

  LoadZusatz(LaNr,Data,fs);
  if Data.Nummer=0
    then begin ZurInfo(gx('1398:Den Parameter ')+Stri(LaNr)+gx('1399: gibt es nicht.')); exit; end;
  if Data.rwFlag=1
    then begin ZurInfo(gx('1400:Der Parameter ')+Stri(LaNr)+gx('1401: wurde bereits verwendet und ist nicht mehr löschbar.')); exit; end;

  WinClr(gx('1402:Parameter löschen'));
  WinSet(gx('1403:Den Parameter ')+stri(Data.Nummer)+' = '+Strip(Data.TextD)+gx('1404: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        Clear(Data,Sizeof(Data));
        SaveZusatz(LaNr,Data,fs);
      end;
  AnzeigeRefresh(nil);
end;

procedure TZusatzTextAuswahl.DrButtonClick(Sender: TObject);
var Namesort : integer;
    Stl : TStringlist;
    procedure Einzelliste;
        var sn,nr : integer;
            st : string;
            Drucker : TDru;
            Film : TFilmanzeige;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          Stl:=TStringlist.Create;
          for sn:=1 to (fs.Size div Sizeof(Data))-1 do
            begin
              LoadZusatz(sn,Data,fs);
              if Data.Nummer>0
                then
                  case Namesort of
                    1 : Stl.Add(Copy(NoUmlaute(Data.TextD)+Space(10),1,10)+Stri(sn));
                    2 : Stl.Add(Copy(NoUmlaute(Data.TextE)+Space(10),1,10)+Stri(sn));
                    else Stl.Add(Rights('            '+Stri(sn),10)+Stri(sn));
                  end;
            end;
          Stl.Sort;
          with Drucker do
            begin
              Reset(0);
              Titel:=ListName;
              for sn:=0 to Stl.Count-1 do
                begin
                  nr:=ValNr(Copy(Stl[sn],11,8));
                  LoadZusatz(nr,Data,fs);
                  if (PrintNr=0) or (PrintNr>68)
                    then
                      begin
                        if PrintNr>0 then PrintNewpage;
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('1405:Zusatztexte'));
                        SetStyle(1,0,0);
                        PrintXY(1,4,Stri(ListNr)+': '+Strip(ListName));
                        SetStyle(-1,0,0);
                        SetSchrift(36,0,0,'');
                        PrintNewline;
                        PrintNewline;
                        PrintXY(1,-1,gx('1406:Nr.'));
                        PrintXY(5,-1,gx('1407:Text Deutsch'));
                        PrintXY(35,-1,gx('1408:Text Englisch'));
                        PrintNewline;
                        RahmenXY(1,PrintNr-1,80,PrintNr-1,1,0,0);   // Rahmen um die Überschrift
                      end;
                  PrintXY(1,-1,Stri(Data.Nummer));
                  PrintXY(5,-1,Strip(Data.TextD));
                  PrintXY(35,-1,Strip(Data.TextE));
                  if Data.deaktiviert=1 then st:='-' else st:='';
                  if Data.rwFlag=1 then st:=st+'f' else st:=st+' ';
                  PrintXYR(80,-1,st);
                  PrintNewline;
                  if Film.Abbruch then break;
                end;
              if Film.Abbruch=false
                then
                  begin
                    if PrintNr>0 then PrintNewpage;
                    Preview;
                  end;
            end;
          Stl.Free;
          Film.Free;
          Drucker.Free;
        end;
begin
  NameSort:=1;
  Einzelliste;
end;

procedure TZusatzTextAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1409:Zusatztexte - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TZusatzTextAuswahl.Hierarchie(Sender: TObject);
var mx,sn,nr,NameSort : integer;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    Stl : TStringlist;
begin
  AnzeigeArt:=0; Namesort:=1;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
          Stl:=TStringlist.Create;
          for sn:=1 to (fs.Size div Sizeof(Data))-1 do
            begin
              LoadZusatz(sn,Data,fs);
              if Data.Nummer>0
                then
                  case Namesort of
                    1 : Stl.Add(Copy(NoUmlaute(Data.TextD)+Space(10),1,10)+Stri(sn));
                    2 : Stl.Add(Copy(NoUmlaute(Data.TextE)+Space(10),1,10)+Stri(sn));
                    else Stl.Add(Rights('            '+Stri(sn),10)+Stri(sn));
                  end;
            end;
          Stl.Sort;
  mx:=fs.Size div Sizeof(Data);
  n1:=TreeView.Items.AddObjectFirst(nil,ListName,Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(mx div 4,gx('1410:Es sind ')+Stri(mx-1)+gx('1411: Parameter gespeichert'));
  for sn:=Stl.Count-1 downto 0 do
    begin
      nr:=ValNr(Copy(Stl[sn],11,8));
      LoadZusatz(nr,Data,fs);
      if (sn and $03)=$03 then Info.Up;
      if Data.Nummer>0
        then
          TreeView.Items.AddChildObjectFirst(n1,Stri(Data.Nummer)+' '+
                                             Strip(Data.TextD),Ptr(Data.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1412:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  Stl.Free;
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TZusatzTextAuswahl.TreeViewClick(Sender: TObject);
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

procedure TZusatzTextAuswahl.NumSortClick(Sender: TObject);
var mx,sn : integer;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
  //  mCSV_Daten : TStringlist;
//   s : string;
begin
  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  mx:=fs.Size div Sizeof(Data);
  n1:=TreeView.Items.AddObjectFirst(nil,ListName,Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(mx div 4,gx('1413:Es sind ')+Stri(mx-1)+gx('1414: Parameter gespeichert'));
//  mCSV_Daten := TStringlist.Create;
  try
    for sn:=(fs.Size div Sizeof(Data))-1 downto 1 do
      begin
        LoadZusatz(sn,Data,fs);
//        s := Data.TextD;
//        s := StringReplace(s,'|',';',[rfReplaceAll]);
//        mCSV_Daten.Add(s);
        if (sn and $03)=$03 then Info.Up;
        if Data.Nummer>0
          then
            TreeView.Items.AddChildObjectFirst(n1,Stri(Data.Nummer)+' '+
                                               Strip(Data.TextD),Ptr(Data.Nummer));
      end;
//      mCSV_Daten.SaveToFile('LaenderListe.csv');
  finally
//    mCSV_Daten.Free;
  end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1415:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TZusatzTextAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   1 : NumSortClick(Sender);
   //: AlphaSortClick(Sender);
   else Hierarchie(Sender);
  end;
end;

procedure TZusatzTextAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TZusatzTextAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TZusatzTextAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(13,ListNr);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;


end.
