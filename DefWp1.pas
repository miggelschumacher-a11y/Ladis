{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 02.12.2002
  Stand  : 02.12.2002
  Die Fix-Parameter-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie
//MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen

unit DefWp1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus, JvExExtCtrls, JvRadioGroup, uParaWerEx, JvExComCtrls, JvListView, JvExStdCtrls, JvListBox, JvExGrids, JvStringGrid;

type
  TWertParameterAuswahl = class(TForm)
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
    SpeedButton1: TSpeedButton;
    rdgStatus: TJvRadioGroup;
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
    procedure FormDestroy(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure rdgStatusClick(Sender: TObject);
  protected
    procedure OnRefreshWerPara(var Msg : TMessage);message cRefreshWerPara;
  private
    type
      TStatus = ( aktiv, inaktiv);
  private
    NetJobNr: Byte;
    MerkHint: TNotifyEvent;
    Anzeigeart: Integer;
    ErneutAnzeigen: Boolean;
    ListNr: Integer;
    ListName: string;
    MerkSelected: Integer;
    fs: TFilestream;
    fAktiveListe: TWerParaListe;
    fInAktiveListe: TWerParaListe;
    procedure BuildTreeView(aWerParaListe: TWerParaListe);
    procedure AddPara(aWerPara: ParaWerType; aSatzNr: Integer);
  public
    Data: ParaWerType;
    procedure Lade;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, DefWP2, Match, JclStrings;

{$R *.DFM}

{
********************************************************************************************************************************************************************************************************************************************** TWertParameterAuswahl ***********************************************************************************************************************************************************************************************************************************************
}
procedure TWertParameterAuswahl.AddPara(aWerPara: ParaWerType; aSatzNr: Integer);
var
  mWerParaEx : TWerParaEx;
begin
  mWerParaEx := TWerParaEx.Create();
  mWerParaEx.SatzNr := aSatzNr;
  mWerParaEx.LadisWerPara := aWerPara;

  if(aWerPara.deaktiviert = 0)
  then fAktiveListe.Add(mWerParaEx)
  else fInAktiveListe.Add(mWerParaEx);
end;

procedure TWertParameterAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  Lade();
  case Anzeigeart of
   1 : NumSortClick(Sender);
   //: AlphaSortClick(Sender);
   else Hierarchie(Sender);
  end;
end;

procedure TWertParameterAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

procedure TWertParameterAuswahl.BuildTreeView(aWerParaListe: TWerParaListe);
var
  i: Integer;
  mTreeNode : TTreeNode;
  mWerParaPtr : TWerParaEx;
begin
  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  mTreeNode := TreeView.Items.AddObjectFirst(nil,ListName,Ptr(0)); // 0. Stufe = Anker

  for i := aWerParaListe.Count - 1 downto 0
  do begin
    mWerParaPtr := aWerParaListe[i] as TWerParaEx;
    Data := mWerParaPtr.LadisWerPara;
    TreeView.Items.AddChildObjectFirst(mTreeNode
                                      ,Stri(mWerParaPtr.Nummer)+ ' '+ Trim(mWerParaPtr.TextD)
                                      ,Ptr(mWerParaPtr.Nummer));
  end;//for
  TreeView.Items.AddChildObjectFirst(mTreeNode,gx('1383:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
  mTreeNode.Expand(true);  // vollständig aufblättern
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;

//          Stl:=TStringlist.Create;
//          StlD:=TStringlist.Create;                                             //MD 12.10.2012
//          StlE:=TStringlist.Create;                                             //MD 12.10.2012
//          xf_abc:=Sizeof(Data);
//    LoadParaWer(sn,Data,fs);
//              if Data.Nummer>0
//                then
//                  begin
//                    GetStlFromBuffer(Data.TextD,SizeOf(Data.TextD),StlD);       //MD 12.10.2012
//                    GetStlFromBuffer(Data.TextE,SizeOf(Data.TextE),StlE);       //MD 12.10.2012
//
//                    try
//                      if (sn>470) then
//                        xf_abc:=xf_abc*-1;
//                      case Namesort of
//                        1 : xf_abc:=length(StlD[0]);
//                        2 : xf_abc:=length(StlE[0]);
//                        else xf_abc:=10;
//                      end;
//                    except
//                      xf_abc:=0;
//                    end;
//
//                    if (xf_abc>0) then
//                    begin
//                      case Namesort of
//                        1 : Stl.Add(Copy(NoUmlaute(StlD[0])+Space(10),1,10)+Stri(sn));
//                        2 : Stl.Add(Copy(NoUmlaute(StlE[0])+Space(10),1,10)+Stri(sn));
//                        else Stl.Add(Rights('            '+Stri(sn),10)+Stri(sn));
//                      end;
//                    end
//                    else
//                    begin
//                      Stl.Add(Copy(NoUmlaute('* Change ME! *')+Space(10),1,10)+Stri(sn));
//                    end;
//
//                    StlD.Clear;                                                 //MD 12.10.2012
//                    StlE.Clear;                                                 //MD 12.10.2012
//                  end;
//            end;
//          Stl.Sort;

//  mx:=fs.Size div Sizeof(Data);
//  n1:=TreeView.Items.AddObjectFirst(nil,ListName,Ptr(0)); // 0. Stufe = Anker
//  Info.SetMax(mx div 4,gx('1381:Es sind ')+Stri(mx-1)+gx('1382: Parameter gespeichert'));
//  for sn:=Stl.Count-1 downto 0 do
//    begin
//      nr:=ValNr(Copy(Stl[sn],11,8));
//      LoadParaWer(nr,Data,fs);
//      if (sn and $03)=$03 then Info.Up;
//      if Data.Nummer>0
//        then
//          Begin
//            xf_abc:=length(strip(Data.TextD));
//            if (xf_abc>0) then
//            begin
//              GetStlFromBuffer(Data.TextD,SizeOf(Data.TextD),StlD);
//              TreeView.Items.AddChildObjectFirst(n1
//                                                ,Stri(Data.Nummer)+' '+
//                                                 Strip(StlD[0])
//                                                ,Ptr(Data.Nummer));
//            end
//            else
//            begin
//              TreeView.Items.AddChildObjectFirst(n1
//                                                ,Stri(Data.Nummer)+' * Change ME! *'
//                                                ,Ptr(Data.Nummer));
//            end;
//            StlD.Clear;
//          End;
//    end;
//  TreeView.Items.AddChildObjectFirst(n1,gx('1383:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
//  n1.Expand(true);  // vollständig aufblättern
//  Stl.Free;
//  StlD.Free;                                                                    //MD 12.10.2012
//  StlE.Free;                                                                    //MD 12.10.2012
//  Info.Close;
//  TreeView.Items.Item[0].Selected:=true;
//  TreeView.TopItem:=TreeView.Items.GetFirstNode;
//  TreeView.Items.EndUpdate;
//  Delay(0);




//    TreeView.Items.AddChildObjectFirst( mTreeNode
//                                       ,IntToStr(mWerParaPtr.Nummer) +
//                                        ' ' + Trim(mWerParaPtr.TextD)
//                                       ,Ptr(mWerParaPtr.Nummer));
//  end;//for
//
//  TreeView.Items.AddChildObjectFirst(mTreeNode,gx('1268:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
end;

procedure TWertParameterAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TWertParameterAuswahl.DelButtonClick(Sender: TObject);
var i,LaNr : integer;
    Stl: TStringList;                                                           //MD 12.10.2012
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  if CheckZugriffT(95)=false then exit;

  LoadParaWer(LaNr,Data,fs);
  Stl:= TStringList.Create;                                                     //MD 12.10.2012
  if Data.Nummer=0
    then begin ZurInfo(gx('1369:Den Parameter ')+Stri(LaNr)+gx('1370: gibt es nicht.')); exit; end;
  if Data.rwFlag=1
    then begin ZurInfo(gx('1371:Der Parameter ')+Stri(LaNr)+gx('1372: wurde bereits verwendet und ist nicht mehr löschbar.')); exit; end;

  WinClr(gx('1373:Parameter löschen'));
  GetStlfromBuffer(Data.TextD,Sizeof(Data.TextD),Stl);                          //MD 12.10.2012
  WinSet(gx('1374:Den Parameter ')+stri(Data.Nummer)+' = '+Strip(Stl[0])+gx('1375: löschen ?')); //MD 12.10.2012
  Stl.Free;                                                                     //MD 12.10.2012
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        Clear(Data,Sizeof(Data));
        SaveParaWer(LaNr,Data,fs);
      end;
  AnzeigeRefresh(nil);
end;

procedure TWertParameterAuswahl.DrButtonClick(Sender: TObject);
var Namesort : integer;
    Stl, StlD, StlE : TStringlist;                                              //MD 12.10.2012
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
          StlD:=TStringlist.Create;                                             //MD 12.10.2012
          StlE:=TStringlist.Create;                                             //MD 12.10.2012
          for sn:=1 to (fs.Size div Sizeof(Data))-1 do
            begin
              LoadParaWer(sn,Data,fs);
              if Data.Nummer>0
                then
                  begin
                    GetStlFromBuffer(Data.TextD,SizeOf(Data.TextD),StlD);       //MD 12.10.2012
                    GetStlFromBuffer(Data.TextE,SizeOf(Data.TextE),StlE);       //MD 12.10.2012
                    case Namesort of
                      1 : Stl.Add(Copy(NoUmlaute(StlD[0])+Space(10),1,10)+Stri(sn));    //MD 12.10.2012
                      2 : Stl.Add(Copy(NoUmlaute(StlE[0])+Space(10),1,10)+Stri(sn));    //MD 12.10.2012
                      else Stl.Add(Rights('            '+Stri(sn),10)+Stri(sn));
                    end;
                    StlD.Clear;                                                 //MD 12.10.2012
                    StlE.Clear;                                                 //MD 12.10.2012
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
                  LoadParaWer(nr,Data,fs);
                  if (PrintNr=0) or (PrintNr>68)
                    then
                      begin
                        if PrintNr>0 then PrintNewpage;
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('1376:Werte in Textform'));
                        SetStyle(1,0,0);
                        PrintXY(1,4,Stri(ListNr)+': '+Strip(ListName));
                        SetStyle(-1,0,0);
                        SetSchrift(36,0,0,'');
                        PrintNewline;
                        PrintNewline;
                        PrintXY(1,-1,gx('1377:Nr.'));
                        PrintXY(5,-1,gx('1378:Text Deutsch'));
                        PrintXY(35,-1,gx('1379:Text Englisch'));
                        PrintNewline;
                        RahmenXY(1,PrintNr-1,80,PrintNr-1,1,0,0);   // Rahmen um die Überschrift
                      end;
                  PrintXY(1,-1,Stri(Data.Nummer));
                  PrintXY(5,-1,Copy(Strip(Data.TextD),1,34));                   //MD 12.10.2012
                  PrintXY(35,-1,Copy(Strip(Data.TextE),1,34));                  //MD 12.10.2012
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
          StlD.Free;                                                            //MD 12.10.2012
          StlE.Free;                                                            //MD 12.10.2012
          Film.Free;
          Drucker.Free;
        end;
begin
  NameSort:=1;
  Einzelliste;
end;

procedure TWertParameterAuswahl.DruButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TWertParameterAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1380:Feste Parameter - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TWertParameterAuswahl.FormDestroy(Sender: TObject);
begin
  fAktiveListe.Free;
  fInAktiveListe.Free;
end;

procedure TWertParameterAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TWertParameterAuswahl.Hierarchie(Sender: TObject);
var mx,sn,nr,NameSort : integer;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    Stl, StlD, StlE : TStringlist;                                              //MD 12.10.2012
    xf_abc: integer;
begin
  AnzeigeArt:=0;
  Namesort:=1;

  fAktiveListe.SortHierarchie;
  fInAktiveListe.SortHierarchie;

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveListe)
  else BuildTreeView(fInAktiveListe);
end;

procedure TWertParameterAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  FreeAndNil(fs);
  MerkScreenPosSize(self,WFix.DefFp1Koord,WFix.DefFp1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TWertParameterAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fAktiveListe:= TWerParaListe.Create;
  fInAktiveListe:= TWerParaListe.Create;
  fs:=nil;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1365:Definition Werte in Textform - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.DefFp1Koord,WFix.DefFp1KoGross,NetJobNr);
end;

procedure TWertParameterAuswahl.Lade;
var mx,sn : integer;
    Info : TInfoTextanzeige;
begin
  TreeView.ReadOnly:=true;
  TreeView.Items.Clear;

  fAktiveListe.Clear;
  fInAktiveListe.Clear;
  Application.CreateForm(TInfoTextanzeige,Info);
  try
    mx:=fs.Size div Sizeof(Data);
    Info.SetMax(100,'');
    Info.SetMax(mx div 4,gx('1269:Es sind ')+Stri(mx-1)+gx('1270: Parameter gespeichert'));

    for sn:=(fs.Size div Sizeof(Data))-1 downto 1 do
    begin
      LoadParaWer(sn,Data,fs);
      if (sn and $03)=$03
      then Info.Up;

      if (Data.Nummer>0)
      then AddPara(Data,sn);
    end;
  finally
    Info.Close;
  end;

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveListe)
  else BuildTreeView(fInAktiveListe)
end;

procedure TWertParameterAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  try
    if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
    then begin
      fAktiveListe.SortHierarchie;
      Prg.Init(12,ListNr,fAktiveListe)
    end else
    begin
      fInAktiveListe.SortHierarchie;
      Prg.Init(12,ListNr,fInAktiveListe);
    end;//if

    Prg.ShowModal;
    n1:=TreeView.TopItem.getFirstChild;
    while n1<>nil
    do begin
      if (Integer(n1.Data)=Prg.SuchNummer)
      then begin
        n1.Expand(true);
        n1.Selected:=true;
        n1.MakeVisible;
        break;
      end
      else n1:=n1.GetNext;
    end;
  finally
    Prg.Free;
  end;
end;

procedure TWertParameterAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TWertParameterAuswahl.NeuButtonClick(Sender: TObject);
var sn,NeuNr : integer;
    Stl: TStringList;                                                           //MD 12.10.2012
begin
  if CheckZugriffT(95)=false then exit;
  NeuNr:=0;
  Stl:= TStringList.Create;                                                     //MD 12.10.2012
  for sn:=1 to (fs.Size div Sizeof(Data))-1 do
    begin
      LoadParaWer(sn,Data,fs);
      if Data.Nummer=0
        then begin NeuNr:=sn; break; end;
    end;
  if NeuNr=0
    then NeuNr:=fs.Size div Sizeof(Data);  // hinten anfügen
  Clear(Data,Sizeof(Data));
  Stl.Clear;                                                                    //MD 12.10.2012
  Data.Nummer:=NeuNr;
  Stl.Add('?');                                                                 //MD 12.10.2012
  SetStlToBuffer(Data.TextD,Sizeof(Data.TextD),Stl);                            //MD 12.10.2012
  SetStlToBuffer(Data.TextE,Sizeof(Data.TextE),Stl);                            //MD 12.10.2012
  SaveParaWer(NeuNr,Data,fs);
  SatzEingabe(NeuNr);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
  Stl.Free;
end;

procedure TWertParameterAuswahl.NumSortClick(Sender: TObject);
var mx,sn : integer;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    StlD : TStringList;                                                         //MD 12.10.2012
    xf_abc : integer;
begin
  AnzeigeArt:=1;
  fAktiveListe.SortNummer;
  fInAktiveListe.SortNummer;

  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveListe)
  else BuildTreeView(fInAktiveListe);


//  AnzeigeArt:=1;
//  TreeView.Items.BeginUpdate;
//  Application.CreateForm(TInfoTextanzeige,Info);
//  Info.SetMax(100,'');
//  TreeView.ReadOnly:=true;
//  TreeView.Indent:=12;
//  TreeView.RightClickSelect:=true;
//  TreeView.Items.Clear;
//  StlD:= TStringList.Create;                                                    //MD 12.10.2012
//  mx:=fs.Size div Sizeof(Data);
//  n1:=TreeView.Items.AddObjectFirst(nil,ListName,Ptr(0)); // 0. Stufe = Anker
//  Info.SetMax(mx div 4,gx('1384:Es sind ')+Stri(mx-1)+gx('1385: Parameter gespeichert'));
//  for sn:=(fs.Size div Sizeof(Data))-1 downto 1 do
//    begin
//      LoadParaWer(sn,Data,fs);
//      if (sn and $03)=$03 then Info.Up;
//      if Data.Nummer>0
//        then
//          Begin                                                                 //MD 12.10.2012
//            GetStlFromBuffer(Data.TextD,SizeOf(Data.TextD),StlD);               //MD 12.10.2012
//
//            try
//              xf_abc:=length(StlD[0]);
//            except
//              xf_abc:=0;
//            end;
//            if (xf_abc > 0) then
//            begin
//              TreeView.Items.AddChildObjectFirst(n1
//                                                ,Stri(Data.Nummer)+' '+Strip(StlD[0])
//                                                ,Ptr(Data.Nummer));             //MD 12.10.2012
//            end
//            else
//            begin
//              TreeView.Items.AddChildObjectFirst(n1
//                                                ,Stri(Data.Nummer)+' * Change ME! *'
//                                                ,Ptr(Data.Nummer));             //MD 12.10.2012
//            end;
//            StlD.Clear;
//          End;
//    end;
//  TreeView.Items.AddChildObjectFirst(n1,gx('1386:<Neuer Parameter>'),Ptr(-1)); // 1. Unterstufe
//  n1.Expand(true);  // vollständig aufblättern
//  TreeView.TopItem:=TreeView.Items.GetFirstNode;
//  Info.Close;
//  TreeView.Items.EndUpdate;
//  Delay(0);
//  StlD.Free;                                                                    //MD 12.10.2012
end;

procedure TWertParameterAuswahl.OnRefreshWerPara(var Msg: TMessage);
begin
  AnzeigeRefresh(nil);
end;

procedure TWertParameterAuswahl.rdgStatusClick(Sender: TObject);
begin
  if(TStatus(rdgStatus.ItemIndex) = TStatus.aktiv)
  then BuildTreeView(fAktiveListe)
  else BuildTreeView(fInAktiveListe);
end;

procedure TWertParameterAuswahl.Run(aListNr:integer);
var Stl: TStringList;                                                           //MD 12.10.2012
begin
  Stl:= TStringList.Create;                                                     //MD 12.10.2012
  Stl.Clear;                                                                    //MD 12.10.2012
  ListNr:=aListNr;
  OpenParaWer(ListNr,fs);
  LoadParaWer(0,Data,fs);
  GetStlfromBuffer(Data.TextD, SizeOf(Data.TextD),Stl);                         //MD 12.10.2012
  ListName:=Strip(Stl[0]);                                                      //MD 12.10.2012
  Stl.Free;                                                                     //MD 12.10.2012
  Caption:=Stri(ListNr)+': '+ListName;
  Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TWertParameterAuswahl.SatzEingabe(Nr:integer);
var
  Prg : TParaWerEingabe;
begin
  try
    Application.CreateForm(TParaWerEingabe,Prg);
    Prg.Run(ListNr,Nr);
  except
    ZurInfo(gx('1366:Die Parametereingabe ist z.Zt. nicht möglich. Nicht genügend Speicher vorhanden.')+#13+
            gx('1367:Schließen Sie einige Fenster und versuchen es danach erneut.'));
  end;
end;

procedure TWertParameterAuswahl.SpeedButton1Click(Sender: TObject);
begin
  AnzeigeRefresh(nil);
end;

function TWertParameterAuswahl.SuchSelected: Integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TWertParameterAuswahl.TreeViewClick(Sender: TObject);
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

procedure TWertParameterAuswahl.TreeViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

{s. d. g.}
end.








