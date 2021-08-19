{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 12.01.2001
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit Kunden3;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TKundenInfo = class(TForm)
    LabNummer: TLabel;
    StatusZeile: TStatusBar;
    HelpButton: TSpeedButton;
    DrButton: TSpeedButton;
    OkButton: TButton;
    NameLabel: TLabel;
    StammButton: TButton;
    AktualButton: TButton;
    NeuInfoButton: TButton;
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    PopKundenstamm: TMenuItem;
    PopInfo: TMenuItem;
    PopNeuInfo: TMenuItem;
    InfoButton: TButton;
    procedure Decode(var Data:KundenType);
    procedure Run(LaNr:integer);
    procedure Fertig(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DrButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure ButtonMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure StammButtonClick(Sender: TObject);
    procedure InfoEingabe(snr:integer);
    procedure AktualButtonClick(Sender: TObject);
    procedure NeuInfoButtonClick(Sender: TObject);
    procedure InfoButtonClick(Sender: TObject);
    procedure PopupMenu1Popup(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    MerkSelected : integer;
  public
    { Public-Deklarationen }
    Data  : KundenType;
  end;


implementation

uses Druck1, Funktion, Kunden2, NeuFrage, Info2;

{$R *.DFM}

procedure TKundenInfo.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TKundenInfo.Decode(var Data:KundenType);
var i,snr : integer;
    found : boolean;
    st : astring;
    Stl : TStringlist;
    Infosatz : InfoBlockType;
    n,n1,n2 : TTreeNode;
begin
  LabNummer.Caption:=gx('1794:Kunde Nr. ')+Stri(Data.Nummer);
  NameLabel.Caption:=Strip(Data.Firma);

  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  n1:=TreeView.Items.AddObjectFirst(nil,gx('1795:Kunde Nr. ')+Stri(Data.Nummer)+' ('+Strip(Data.KKuerzel)+')',Ptr(0));

  n:=TreeView.Items.AddChildObject(n1,gx('1796:Stammdaten'),Ptr(-1));
  TreeView.Items.AddChildObject(n,Strip(Data.Firma),Ptr(0));
  if Length(Strip(Data.Zusatz1))>0
    then TreeView.Items.AddChildObject(n,Strip(Data.Zusatz1),Ptr(0));
  if Length(Strip(Data.Zusatz2))>0
    then TreeView.Items.AddChildObject(n,Strip(Data.Zusatz2),Ptr(0));
  TreeView.Items.AddChildObject(n,Strip(Data.KStrasse),Ptr(0));
  TreeView.Items.AddChildObject(n,Strip(Data.Ort),Ptr(0));
  st:=Strip(Data.Telefon); if Length(st)=0 then st:=gx('1797:--fehlt--');
  TreeView.Items.AddChildObject(n,gx('1798:Tel.: ')+st,Ptr(0));
  st:=Strip(Data.Telefax); if Length(st)=0 then st:=gx('1799:--fehlt--');
  TreeView.Items.AddChildObject(n,gx('1800:Fax : ')+st,Ptr(0));
  st:=Strip(Data.eMail); if Length(st)=0 then st:=gx('1801:--fehlt--');
  TreeView.Items.AddChildObject(n,gx('1802:eMail: ')+st,Ptr(0));
  n.Expand(true);

  n:=TreeView.Items.AddChildObject(n1,gx('1803:Bankverbindung'),Ptr(0));
  TreeView.Items.AddChildObject(n,gx('1804:Konto: ')+Strip(Data.Konto),Ptr(0));
  TreeView.Items.AddChildObject(n,gx('1805:BLZ: ')+Strip(Data.BLZ),Ptr(0));
  TreeView.Items.AddChildObject(n,gx('1806:Institut: ')+Strip(Data.Bankname),Ptr(0));
  if Data.Formular<>0 then st:=gx('1807:ja') else st:=gx('1808:nein');
  TreeView.Items.AddChildObject(n,gx('1809:Lastschrift erlaubt : ')+st,Ptr(0));
  n.Collapse(true);

  {if Data.Kategorie_=0
    then st:='-nicht zugewiesen-'
    else st:=Stri(Data.Kategorie_)+' '+Strip(Fix.Fixdata.Kategorie_[Data.Kategorie_]);
  TreeView.Items.AddChildObject(n1,'Kategorie : '+st,Ptr(0)); }

  Stl:=TStringlist.Create;
  n2:=TreeView.Items.AddChildObject(n1,gx('1810:Informationen sind gespeichert:'),Ptr(0));
  st:=GetInfoKey(Data.Nummer,0);
  InfoVz.SearchStr(st,snr,found);
  if ValNr(Copy(st,1,8))<>Data.Nummer then found:=false;
  if found=false
    then TreeView.Items.AddChildObject(n2,gx('1811:-keine-'),Ptr(0));
  while found do
    begin
      LoadInfoblock(snr,InfoSatz);
      n:=TreeView.Items.AddChildObjectFirst(n2,gx('1812:vom ')+DatumStri(InfoSatz.Dat),Ptr(snr));
      GetStlFromBuffer(InfoSatz.e,Sizeof(Infosatz.e),Stl);
      repeat
        i:=Stl.Count;
        if i>0 then if Length(Stl[i-1])=0 then begin Stl.Delete(i-1); Continue; end else break;
      until i=0;
      for i:=0 to Stl.Count-1 do
        TreeView.Items.AddChildObject(n,Stl[i],Ptr(snr));
      n.Collapse(true);
      InfoVz.NextStr(st,snr,found);
      if ValNr(Copy(st,1,8))<>Data.Nummer
        then begin found:=false; n.Expand(true); end;
    end;
  Stl.Free;
  n1.Expand(false);
  n2.Expand(false);
  TreeView.Items.Item[0].Expand(false);
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Selected:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
end;

procedure TKundenInfo.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1813:Kundeninfo nach Telefonanruf'),0);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.IsdnInfoKoord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1814:Job ')+stri(NetJobNr);
end;

procedure TKundenInfo.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosition(self,WFix.IsdnInfoKoord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TKundenInfo.Fertig(Sender: TObject);
begin
  Close;
end;

procedure TKundenInfo.Run(LaNr:integer);
begin
  MaxIn:=0;
  SetFeld(TreeView,-1,8);
  SetFeld(OkButton,-1,0);

  ActiveControl:=TreeView;
  StatusZeile.Panels.Items[1].Text:='';
  if LaNr>0
    then LoadKunde(KundenNrVz.ReadInt(LaNr),Data);
  Decode(Data);                   // bereits im Speicher, vorbelegt
  Show;
end;

procedure TKundenInfo.Checkinput(Sender: TObject; Control:integer);
var AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=TreeView then exit;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
        end;
     27,
    210 : begin Fertig(Sender);  exit; end;
    216 : CheckJobChange(NetJobNr);
  end;
  if AktIn=0 then exit;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TKundenInfo.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TKundenInfo.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TKundenInfo.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TKundenInfo.DrButtonClick(Sender: TObject);
var control : integer;
    Sofortdruck : boolean;
    procedure Einzelliste;
        var Drucker : TDru;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          with Drucker,Data do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('1815:Kunden - Stammsatz'));
              PrintWord(gx('1816:Kunde ')+Stri(Nummer)+' ');
              SetStyle(1,0,0);
              PrintWord(Strip(Data.KKuerzel));
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
//            RahmenXY(1,PrintNr,80,PrintNr+30,1,0,0);  // je nach Größe einstellen
              SetSchrift(30,0,0,''); // verkleinert
              PrintXYR(80,-1,gx('1817:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
              SetSchrift(40,0,0,''); // wieder normal
              PrintTab(1);
              PrintLine(gx('1818:Kundennummer       : ')+Stri(Nummer));
              PrintLine(gx('1819:Kuerzel            : ')+Strip(KKuerzel));
              PrintLine(gx('1820:Name               : ')+Strip(Name));
              PrintLine(gx('1821:Zusatz 1           : ')+Strip(Zusatz1));
              PrintLine(gx('1822:Zusatz 2           : ')+Strip(Zusatz2));
              PrintLine(gx('1823:Straße             : ')+Strip(KStrasse));
              PrintLine(gx('1824:PLZ Ort            : ')+Strip(Ort));
              PrintLine(gx('1825:Telefon            : ')+Strip(Telefon));
              PrintLine(gx('1826:Telefax            : ')+Strip(Telefax));
              PrintNewline;
              RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
              PrintNewPage;
            end;
          if Sofortdruck
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;
begin
  SofortDruck:=true;
  if Sender=OkButton
    then
      begin
        WinClr(gx('1827:Datensatz dokumentieren'));
        WinSet(gx('1828:Dieser Datensatz sollte nun zur Dokumentation'));
        WinSet(gx('1829:ausgedruckt werden. Klicken Sie auf OK, um den'));
        WinSet(gx('1830:soeben eingegebenen Datensatz auf dem Standarddrucker'));
        WinSet(gx('1831:auszugeben.'));
        WinShowIcon(2,3,control);
        if control<>0 then exit;
      end;
  Einzelliste;
end;

procedure TKundenInfo.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TKundenInfo.ButtonMouseDown(Sender: TObject;
                   Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DrButton
                 then
                   begin
                     StatusZeile.Panels.Items[1].Text:='';
                     Delay(0);
                     Print;
                   end;
             end;
   mbLeft  : begin
             end;
  end;
end;

procedure TKundenInfo.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1832:Zweite Seite vom Hilfesystem'));
end;

procedure TKundenInfo.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1833:Kundeninfo nach Telefonanruf'));
end;

procedure TKundenInfo.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TKundenInfo.StammButtonClick(Sender: TObject);
var Prg : TKundenStamm;
begin
  Application.CreateForm(TKundenStamm,Prg);
  Prg.Run(Data.Nummer);
end;

procedure TKundenInfo.InfoEingabe(snr:integer);
var Prg : TInfoEin;
    InfoSatz : InfoblockType;
begin
  Application.CreateForm(TInfoEin,Prg);
  LoadInfoblock(snr,InfoSatz);
  Prg.Run(InfoSatz.KuNr,InfoSatz.dat);
end;

procedure TKundenInfo.AktualButtonClick(Sender: TObject);
begin
  Run(Data.Nummer);  // neu laden und anzeigen
end;

procedure TKundenInfo.NeuInfoButtonClick(Sender: TObject);
var NeuPnr,NeuSnr : integer;
    NeuDat : TTag;
    NeuNrFragen: TNeuNrFragen;
    Infosatz : InfoblockType;
    Prg : TInfoEin;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(8,0);      // neue Nr als Vorgabe und 8=Infoblock
  if Data.Nummer>0
    then begin NeuNrFragen.AltNummer.Text:=Stri(Data.Nummer); end;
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
        Clear(Infosatz,Sizeof(Infosatz));
        Infosatz.KuNr:=NeuPnr;
        Infosatz.Dat:=NeuDat;
        SaveInfoblock(NeuSnr,Infosatz);
      end;
  ActJob(NetJobNr,self);
  Application.CreateForm(TInfoEin,Prg);
  Prg.Run(NeuPnr,NeuDat);
end;

procedure TKundenInfo.InfoButtonClick(Sender: TObject);
begin
  if Sender<>PopInfo
    then MerkSelected:=Integer(TreeView.Selected.Data);
  if MerkSelected>0
    then InfoEingabe(MerkSelected);
end;

procedure TKundenInfo.PopupMenu1Popup(Sender: TObject);
begin
  MerkSelected:=Integer(TreeView.Selected.Data);
  PopInfo.Enabled:=MerkSelected>0;
end;

end.
