{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 02.12.2002
  Stand  : 02.12.2002
  Die Fix-Parameter-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 19.02.2013 Einheit bei Auswahl von fixen Parametern als Kriterium hinzugefügt
// XF 07.04.2016 -- Beginn - Neue Funktion procedure TFixParameterAuswahl.ListeUmbenennenClick(Sender: TObject);

unit DefFp1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,    uFixPara,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus, JvExExtCtrls, JvRadioGroup, dParameter;

type
  TFixParameterAuswahl = class(TForm)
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
    N4: TMenuItem;
    Listeumbenennen: TMenuItem;
    rdgStatus: TJvRadioGroup;
    SpeedButton1: TSpeedButton;
    procedure Run(aListNr:integer);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Beenden(Sender: TObject);
    function SuchSelected: Integer;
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
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure ListeUmbenennenClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure rdgStatusClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
  private
    type
      TStatus = ( aktiv, inaktiv);
  private
    fAktiveFixParaList: TFixParaList;
    fInAktiveFixParaList: TFixParaList;
    NetJobNr: Byte;
    MerkHint: TNotifyEvent;
    Anzeigeart: Integer;
    ErneutAnzeigen: Boolean;
    ListNr: Integer;
    ListName: string;
    MerkSelected: Integer;
    fs: TFilestream;
    fParameterData: TParameterData;
    procedure AddPara(aLadisParaFix: ParaFixType; aSatzNr: Integer);
    procedure BuildTreeView(aFixParaList: TFixParaList);
  protected
    procedure OnRefreshFixPara(var Msg : TMessage);message cRefreshFixPara;
  public
    Data: ParaFixType;
    procedure Lade;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, DefFP2, Match;

{$R *.DFM}

{
*********************************************************************************************************************************************************************************************************************************************** TFixParameterAuswahl ***********************************************************************************************************************************************************************************************************************************************
}
procedure TFixParameterAuswahl.AddPara(aLadisParaFix: ParaFixType; aSatzNr: Integer);
var
  mFixPara : TFixPara;
begin
  mFixPara := TFixPara.Create(aLadisParaFix);
  mFixPara.SatzNr := aSatzNr;

  if fParameterData.qrFixParaEx.Locate('Nummer',aLadisParaFix.Nummer,[])
  then mFixPara.InterneBezeichnung := fParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString
  else mFixPara.InterneBezeichnung := Strip(aLadisParaFix.TextD);

  if(aLadisParaFix.deaktiviert = 0)
  then fAktiveFixParaList.Add(mFixPara)
  else fInAktiveFixParaList.Add(mFixPara);
end;

procedure TFixParameterAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  Lade();
  case Anzeigeart of
   1 : NumSortClick(Sender);
   //: AlphaSortClick(Sender);
   else Hierarchie(Sender);
  end;
end;

procedure TFixParameterAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

procedure TFixParameterAuswahl.BuildTreeView(aFixParaList: TFixParaList);
var
  i: Integer;
  mTreeNode : TTreeNode;
  mFixParaPtr : TFixPara;
  s: string;
begin
  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  mTreeNode := TreeView.Items.AddObjectFirst(nil,ListName,Ptr(0)); // 0. Stufe = Anker

  for I := aFixParaList.Count - 1 downto 0
  do begin
    mFixParaPtr := aFixParaList[i] as TFixPara;

    s := '';
    if fParameterData.qrFixParaEx.Locate('Nummer',mFixParaPtr.Nummer,[])
    then s := TParameterData.StaticFormatInterneBezeichnung(fParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString);

    // Gibt es eine interne Bezeichnung?
    if (s = '')
    // Es gibt keine interne Bezeichnung, daher die
    then s := Trim(mFixParaPtr.TextD);

    TreeView.Items.AddChildObjectFirst( mTreeNode
                                       ,IntToStr(mFixParaPtr.Nummer) +
                                        ' ' + s +
                                        '   '+ Trim(Strip(mFixParaPtr.LadisParaFix.Vorgaben.Einheit))
                                       ,Ptr(mFixParaPtr.LadisParaFix.Nummer));
  end;//for

  TreeView.Items.AddChildObjectFirst(mTreeNode,gx('1268:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
  mTreeNode.Expand(true);  // vollständig aufblättern
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
end;

procedure TFixParameterAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TFixParameterAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  if CheckZugriffT(56)=false then exit;

  LoadParaFix(LaNr,Data,fs);
  if Data.Nummer=0
    then begin ZurInfo(gx('1252:Den Parameter ')+Stri(LaNr)+gx('1253: gibt es nicht.')); exit; end;
  if Data.rwFlag=1
    then begin ZurInfo(gx('1254:Der Parameter ')+Stri(LaNr)+gx('1255: wurde bereits verwendet und ist nicht mehr löschbar.')); exit; end;

  WinClr(gx('1256:Parameter löschen'));
  WinSet(gx('1257:Den Parameter ')+stri(Data.Nummer)+' = '+Strip(Data.TextD)+gx('1258: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        if fParameterData.qrFixParaEx.Locate('Nummer',Data.Nummer,[])
        then fParameterData.qrFixParaEx.Delete;

        Clear(Data,Sizeof(Data));
        SaveParaFix(LaNr,Data,fs);
      end;
  AnzeigeRefresh(nil);
end;

procedure TFixParameterAuswahl.DrButtonClick(Sender: TObject);
var Namesort : integer;
    Stl : TStringlist;
    procedure Einzelliste;
        var sn,nr : integer;
            st : string;
            Drucker : TDru;
            Film : TFilmanzeige;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          Stl:=TStringlist.Create;
          for sn:=1 to (fs.Size div Sizeof(Data))-1 do
            begin
              LoadParaFix(sn,Data,fs);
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
                  LoadParaFix(nr,Data,fs);
                  if (PrintNr=0) or (PrintNr>48)
                    then
                      begin
                        if PrintNr>0 then PrintNewpage;
                        StartPage(34,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('1259:Feste Parameterliste'));
                        SetStyle(1,0,0);
                        PrintXY(1,4,Stri(ListNr)+': '+Strip(ListName));
                        SetStyle(-1,0,0);
                        SetSchrift(36,0,0,'');
                        PrintNewline;
                        PrintNewline;
                        PrintXY(1,-1,gx('1260:Nr.'));
                        PrintXY(5,-1,gx('1261:Text Deutsch'));
                        PrintXY(35,-1,gx('1262:Text Englisch'));
                        // MS 01.02.2021
//                        PrintXY(75,-1,gx('1263:Preis 1'));
                        PrintXY(75,-1,'Preis 1');
                        PrintXY(85,-1,'Preis 2');
                        //
                        PrintXY(95,-1,gx('1264:Einstellungen'));
                        PrintNewline;
                        RahmenXY(1,PrintNr-1,120,PrintNr-1,1,0,0);   // Rahmen um die Überschrift
                      end;
                  PrintXY(1,-1,Stri(Data.Nummer));
                  PrintXY(5,-1,Strip(Data.TextD));
                  PrintXY(35,-1,Strip(Data.TextE));
                  PrintXY(75,-1,Rdm64(Data.Preis));
                  // MS 01.02.2021
                  PrintXY(85,-1,Rdm64(Data.Preis2));
                  //
                  PrintXY(95,-1,Stri(Data.Methode));
                  PrintXY(100,-1,Strr(Data.Vorgaben.MinWertGruen)+'/'+
                                Strr(Data.Vorgaben.MaxWertGruen)+'/'+
                                Strr(Data.Vorgaben.MinWertGelb)+'/'+
                                Strr(Data.Vorgaben.MaxWertGelb)+'/'+
                                Strr(Data.Vorgaben.MaxWertNn)+'/'+
                                Strr(Data.Vorgaben.MaxWertNb));
                  PrintXY(115,-1,Stri(Data.Vorgaben.dp));
                  if Data.deaktiviert=1 then st:='-' else st:='';
                  if Data.rwFlag=1 then st:=st+'f' else st:=st+' ';
                  PrintXYR(120,-1,st);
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

procedure TFixParameterAuswahl.DruButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TFixParameterAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1265:Feste Parameter - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TFixParameterAuswahl.FormDestroy(Sender: TObject);
begin
  fAktiveFixParaList.Free;
  fInaktiveFixParaList.Free;
end;

procedure TFixParameterAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TFixParameterAuswahl.Hierarchie(Sender: TObject);
begin
  Anzeigeart := 0;
  fAktiveFixParaList.SortHierarchie;
  fInAktiveFixParaList.SortHierarchie;

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveFixParaList)
  else BuildTreeView(fInAktiveFixParaList)
end;

procedure TFixParameterAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  fParameterData.Free;
  FreeAndNil(fs);
  MerkScreenPosSize(self,WFix.DefFp1Koord,WFix.DefFp1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TFixParameterAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fParameterData:= TParameterData.Create(nil);
//  fParameterData.LadeFixParaEx;
  fAktiveFixParaList:= TFixParaList.Create;
  fInaktiveFixParaList:= TFixParaList.Create;
  fs:=nil;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1248:Definition Feste Parameter - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.DefFp1Koord,WFix.DefFp1KoGross,NetJobNr);
end;

procedure TFixParameterAuswahl.Lade;
var mx,sn : integer;
    Info : TInfoTextanzeige;
begin
  TreeView.ReadOnly:=true;
  TreeView.Items.Clear;

  fAktiveFixParaList.Clear;
  fInAktiveFixParaList.Clear;
  fParameterData.qrFixParaEx.Close;
  fParameterData.LadeFixParaEx(ListNr);
  Application.CreateForm(TInfoTextanzeige,Info);
  try
    mx:=fs.Size div Sizeof(Data);
    Info.SetMax(100,'');
    Info.SetMax(mx div 4,gx('1269:Es sind ')+Stri(mx-1)+gx('1270: Parameter gespeichert'));

    for sn:=(fs.Size div Sizeof(Data))-1 downto 1 do
    begin
      LoadParaFix(sn,Data,fs);
      if (sn and $03)=$03
      then Info.Up;

      if (Data.Nummer>0)
      then AddPara(Data,sn);
    end;
  finally
    Info.Close;
  end;

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveFixParaList)
  else BuildTreeView(fInAktiveFixParaList)
end;

procedure TFixParameterAuswahl.ListeUmbenennenClick(Sender: TObject);
var sn : integer;
    altName, neueName :string;
begin
  if CheckZugriffT(56)=false then exit;
  LoadParaFix(0,Data,fs);
  altName := strip(Data.TextD);
  neueName:=InputBox('Liste umbenennen','Neue Name für «'+altName+'»',altName);
  neueName:=Strip(neueName);
  if length(neueName)=0 then exit;
  if neueName=altName then exit;
  Clear(Data,Sizeof(Data));
  SetStr(neueName,Data.TextD,Sizeof(Data.TextD));
  SaveParaFix(0,Data,fs);
  Caption:=Stri(ListNr)+': '+neueName;

  WinClr('Änderungen aktualisieren');
  WinSet('Um die Änderungen zu sehen, verlaßen und starten Sie LaDIS');
  WinShowIcon(0,1,sn);
end;

procedure TFixParameterAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then begin
    fAktiveFixParaList.SortTextD;
    Prg.Init(10,ListNr,fAktiveFixParaList);
  end
  else begin
    fInAktiveFixParaList.SortTextD;
    Prg.Init(10,ListNr,fInAktiveFixParaList);
  end;//if

  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
    then begin
      n1.Expand(true);
      n1.Selected:=true;
      n1.MakeVisible;
      break;
    end
    else n1:=n1.GetNext;
  Prg.Free;
end;

procedure TFixParameterAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TFixParameterAuswahl.NeuButtonClick(Sender: TObject);
var sn,NeuNr : integer;
begin
  if CheckZugriffT(56)=false then exit;
  NeuNr:=0;
  for sn:=1 to (fs.Size div Sizeof(Data))-1 do
    begin
      LoadParaFix(sn,Data,fs);
      if Data.Nummer=0
        then begin NeuNr:=sn; break; end;
    end;
  if NeuNr=0
    then NeuNr:=fs.Size div Sizeof(Data);  // hinten anfügen
  Clear(Data,Sizeof(Data));
  Data.Nummer:=NeuNr;
  SetStr('?',Data.TextD,Sizeof(Data.TextD));
  SetStr('?',Data.TextE,Sizeof(Data.TextE));
  SaveParaFix(NeuNr,Data,fs);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TFixParameterAuswahl.NumSortClick(Sender: TObject);
begin
  AnzeigeArt:=1;
  fAktiveFixParaList.SortNummer;
  fInAktiveFixParaList.SortNummer;

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveFixParaList)
  else BuildTreeView(fInAktiveFixParaList)
end;

procedure TFixParameterAuswahl.OnRefreshFixPara(var Msg: TMessage);
begin
  AnzeigeRefresh(nil);
end;

procedure TFixParameterAuswahl.rdgStatusClick(Sender: TObject);
begin
  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveFixParaList)
  else BuildTreeView(fInAktiveFixParaList);
end;

procedure TFixParameterAuswahl.Run(aListNr:integer);
begin
  ListNr:=aListNr;
  OpenParaFix(ListNr,fs);
  LoadParaFix(0,Data,fs);
  ListName:=Strip(Data.TextD);
  Caption:=Stri(ListNr)+': '+ListName;
  Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;

end;

procedure TFixParameterAuswahl.SatzEingabe(Nr:integer);
var Prg : TParaFixEingabe;
begin
  try
    Application.CreateForm(TParaFixEingabe,Prg);
    Prg.Run(ListNr,Nr);
  except
    ZurInfo(gx('1249:Die Parametereingabe ist z.Zt. nicht möglich. Nicht genügend Speicher vorhanden.')+#13+
            gx('1250:Schließen Sie einige Fenster und versuchen es danach erneut.'));
  end;
end;

procedure TFixParameterAuswahl.SpeedButton1Click(Sender: TObject);
begin
  AnzeigeRefresh(nil);
end;

function TFixParameterAuswahl.SuchSelected: Integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TFixParameterAuswahl.TreeViewClick(Sender: TObject);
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

procedure TFixParameterAuswahl.TreeViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  if MerkSelected=0
    then Listeumbenennen.Enabled:=CheckZugriff(56)
    else Listeumbenennen.Enabled:=false;
  Handled:=false;
end;

// XF 07.04.2016 -- Beginn - Neue Funktion
// XF 07.04.2016 -- Ende - Neue Funktion

{s.d.g.}
end.










