unit DruFrage;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, StdCtrls, ExtCtrls, ComCtrls,
  Typen, Sonstig,Calls;

type
  TDruckFrage = class(TForm)
    Label1: TLabel;
    TabPage: TPageControl;
    TabSheet1: TTabSheet;
    BereichBox: TGroupBox;
    LabelVon: TLabel;
    LabelBis: TLabel;
    Von: TEdit;
    Bis: TEdit;
    ListNr: TRadioGroup;
    SortFlag: TRadioGroup;
    AllesFlag: TCheckBox;
    StatusZeile: TStatusBar;
    CheckDrucker: TCheckBox;
    TabSheet2: TTabSheet;
    OkButton: TButton;
    ErrButton: TButton;
    TabSheet3: TTabSheet;
    VonDat2: TEdit;
    Label4: TLabel;
    BisDat2: TEdit;
    TabSheet4: TTabSheet;
    ZePiVonDat: TEdit;
    Label7: TLabel;
    ZePiBisDat: TEdit;
    Label8: TLabel;
    Label9: TLabel;
    ZeListart: TRadioGroup;
    Label12: TLabel;
    Label5: TLabel;
    Analyseart2: TComboBox;
    Label6: TLabel;
    AnalyseTeil2: TComboBox;
    Label10: TLabel;
    ZePbVonDat: TEdit;
    ZePbBisDat: TEdit;
    Label11: TLabel;
    DruckBox2: TCheckBox;
    ExcelBox2: TCheckBox;
    GrenzwertListe: TEdit;
    Label13: TLabel;
    ExcelName2: TEdit;
    ZeKuNr: TEdit;
    Label14: TLabel;
    Label15: TLabel;
    KuNr2: TEdit;
    Label2: TLabel;
    VonDat1: TEdit;
    BisDat1: TEdit;
    Label3: TLabel;
    Label16: TLabel;
    KuNr1: TEdit;
    ExcelName1: TEdit;
    Label17: TLabel;
    DruckBox1: TCheckBox;
    ExcelBox1: TCheckBox;
    Label18: TLabel;
    Herkunftsland2: TEdit;
    TabSheet5: TTabSheet;
    Von331: TEdit;
    Label19: TLabel;
    Label22: TLabel;
    Herkunftsland3: TComboBox;
    Label23: TLabel;
    GrenzwertListe3: TEdit;
    Label24: TLabel;
    Label25: TLabel;
    Analysearten3: TMemo;
    Bis331: TEdit;
    Label20: TLabel;
    Label21: TLabel;
    Label26: TLabel;
    Von332: TEdit;
    Von333: TEdit;
    Label27: TLabel;
    Label28: TLabel;
    Bis332: TEdit;
    Bis333: TEdit;
    KuNr3: TMemo;
    CheckBox1: TCheckBox;
    Sorte2: TComboBox;
    Label29: TLabel;
    SorteBestaetigt2: TCheckBox;
    SorteUnBestaetigt2: TCheckBox;
    TabSheet6: TTabSheet;
    Label30: TLabel;
    VonDat6: TEdit;
    BisDat6: TEdit;
    Label31: TLabel;
    AnalyseNr6: TEdit;
    Label32: TLabel;
    Excelname6: TEdit;
    DruckBox6: TCheckBox;
    ExcelBox6: TCheckBox;
    Label33: TLabel;
    KuNr6: TMemo;
    Label34: TLabel;
    cbTagesstatistik: TCheckBox;
    procedure Merke;
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure SetSingleNr(Nr:integer);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Init(Mode:integer);
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ErrButtonClick(Sender: TObject);
    procedure AllesFlagClick(Sender: TObject);
    procedure CheckDruckerClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDeactivate(Sender: TObject);
    procedure Analyseart2Change(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : integer;
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
  public
    { Public-Deklarationen }
    VonNr,BisNr : integer;
    SortEnable  : boolean;
    Alphasort   : integer;
  end;

implementation

{$R *.DFM}

uses Funktion;

procedure TDruckFrage.Merke;
begin
  LoadWFix;
  WFix.DruckFrageKoord.X:=Left;
  WFix.DruckFrageKoord.Y:=Top;
  WFix.PrintSofort:=not(CheckDrucker.Checked);
  SaveWFix;
  Alphasort:=Sortflag.Itemindex;  // normal 0=nummern, 1=alpha
end;

procedure TDruckFrage.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TDruckFrage.Init(Mode:integer);
var i,j,nr,sn : integer;
    found : boolean;
    st : string;
    AnSatz : AnalyseType;
    Stl : TStringlist;
begin
  MaxIn:=0;
  TabSheet1.TabVisible:=false; // zunächst alle auf unsichtbar schalten
  TabSheet2.TabVisible:=false;
  TabSheet3.TabVisible:=false;
  TabSheet4.TabVisible:=false;
  TabSheet5.TabVisible:=false;
  TabSheet6.TabVisible:=false;
  case Mode of
    0 : begin                             // für normalen Listenabruf
          TabSheet1.TabVisible:=true;
          SetFeld(AllesFlag,0,0);
          SetFeld(Von,0,3);
          SetFeld(Bis,0,3);
          SetFeld(CheckDrucker,-1,0);
        end;
    1 : begin                             // Analysen mit Teiluntersuchung auflisten
          TabSheet3.TabVisible:=true;
          SetFeld(VonDat2,0,4);
          SetFeld(BisDat2,0,4);
          SetFeld(KuNr2,0,3);
          SetFeld(Herkunftsland2,0,0);
          SetFeld(Sorte2,0,0);
          Stl:=TStringlist.Create;
          st:=NormDirvz+'SORTEN.TXT';  //##
          if FileExists(st)
            then Stl.LoadFromFile(st);
          Sorte2.Items.Clear;
          Sorte2.Items.Add(gx('1456:- alle Sorten -'));
          for i:=0 to Stl.Count-1 do
            begin
              st:=Stl[i];
              j:=ValNr(st);
              if j>0
                then Sorte2.Items.Add(st);
            end;
          Stl.Free;{}
          SorteBestaetigt2.Checked:=true;
          SorteUnBestaetigt2.Checked:=true;

          {Stl:=TStringlist.Create;
          st:=NormDirvz+'LAND.TXT';
          if FileExists(st)
            then Stl.LoadFromFile(st);
          Herkunftsland2.Items.Clear;
          Herkunftsland2.Items.Add('- alle Länder -');
          for i:=0 to Stl.Count-1 do
            begin
              st:=Stl[i];
              j:=Pos('|',st);
              if j>0
                then
                  begin
                    st:=Strip(Copy(st,j+1,5))+'  '+Strip(Copy(st,1,j-1));
                    Herkunftsland2.Items.Add(st);
                  end;
            end;
          Stl.Free;{}

          SetFeld(Analyseart2,0,3);
          SetFeld(Analyseteil2,0,3);
          SetFeld(CheckDrucker,-1,0);
          VonDat2.Text:='';
          BisDat2.Text:=Datum;
          Analyseart2.Items.Clear;
          AnalyseVz.FirstInt(nr,sn,found);
          while found do
            begin
              LoadAnalyseart(sn,AnSatz);
              Analyseart2.Items.Add(Stri(nr)+'='+Strip(AnSatz.Oberbegriff));
              AnalyseVz.NextInt(nr,sn,found);
            end;
          AnalyseTeil2.Items.Clear;
          AnalyseTeil2.Text:='';
        end;
    2 : begin                             // Analysen mit Teiluntersuchung auflisten
          TabSheet2.TabVisible:=true;
          SetFeld(VonDat1,0,4);
          SetFeld(BisDat1,0,4);
          SetFeld(KuNr1,0,3);
          SetFeld(ExcelName1,0,0);
          VonDat1.Text:='';
          BisDat1.Text:=Datum;
        end;
    3 : begin                             // Proben/Analysen Listenauswertung
          TabSheet4.TabVisible:=true;
          SetFeld(ZePiVonDat,0,4);
          SetFeld(ZePiBisDat,0,4);
          SetFeld(ZePbVonDat,0,4);
          SetFeld(ZePbBisDat,0,4);
          SetFeld(ZeKuNr,0,3);
          SetFeld(CheckDrucker,-1,0);
        end;
    4 : begin                             // mehrere Analysen gleichzeitig
          TabSheet5.TabVisible:=true;
          SetFeld(Von331,0,4);
          SetFeld(Bis331,0,4);
          SetFeld(Von332,0,4);
          SetFeld(Bis332,0,4);
          SetFeld(Von333,0,4);
          SetFeld(Bis333,0,4);
          SetFeld(KuNr3,0,8);
          SetFeld(Herkunftsland3,0,0);

          Stl:=TStringlist.Create;
          st:=NormDirvz+'LAND.TXT';     //##
          if FileExists(st)
            then Stl.LoadFromFile(st);
          Herkunftsland3.Items.Clear;
          Herkunftsland3.Items.Add(gx('1457:- alle Länder -'));
          for i:=0 to Stl.Count-1 do
            begin
              st:=Stl[i];
              j:=Pos('|',st);
              if j>0
                then
                  begin
                    st:=Strip(Copy(st,j+1,5))+'  '+Strip(Copy(st,1,j-1));
                    Herkunftsland3.Items.Add(st);
                  end;
            end;
          Stl.Free;
          Von331.Text:='01.01.'+Rights(Datum,4);
          Bis331.Text:=Datum;
          SetFeld(CheckDrucker,-1,0);
        end;
    5 : begin                             // Welche Kunde hat eine Analyse beauftragt
          TabSheet2.TabVisible:=true;
          Label16.Caption:=gx('1458:Analyseart (z.B. 102???)');
          SetFeld(VonDat1,0,4);
          SetFeld(BisDat1,0,4);
          SetFeld(KuNr1,0,0);
          SetFeld(ExcelName1,0,0);
          VonDat1.Text:='';
          BisDat1.Text:=Datum;
        end;
    6 : begin                             // Welche PIs mit Sel auf Kunde hat eine Analyse rot/gelb/grün
          TabSheet6.TabVisible:=true;
          TabSheet6.Caption:=gx('1459:Analysen mit PI nach rot/gelb/grün');
          SetFeld(VonDat6,0,4);
          SetFeld(BisDat6,0,4);
          SetFeld(Analysenr6,0,0);
          SetFeld(KuNr6,0,0);
          SetFeld(ExcelName1,0,0);
          VonDat6.Text:='';
          BisDat6.Text:=Datum;
        end;
  end;

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  ActiveControl:=OkButton;
end;

procedure TDruckFrage.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  NetJobNr:=AddJob(self,gx('1460:Drucklisten-Abfrage'),0);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.DruckFrageKoord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1461:Job ')+stri(NetJobNr);

  CheckDrucker.Checked:=not(WFix.PrintSofort);
  SortFlag.Visible:=true;
  SortFlag.ItemIndex:=0;
  AllesFlag.Checked:=true;
  BereichBox.Enabled:=false;
  Von.Text:='';
  Bis.Text:='';
  Von.Color:=cl3DLight;
  Bis.Color:=cl3DLight;
  ListNr.Items.Clear;
  TabPage.ActivePage:=TabSheet1;

  Init(0);
//  Show;  nicht anzeigen, soll modal erstellt werden
end;

procedure TDruckFrage.SetSingleNr(Nr:integer);
begin
  AllesFlag.Checked:=false;
  BereichBox.Enabled:=true;
  SortFlag.Visible:=false;
  Von.Text:=Stri(Nr);
  Bis.Text:=Stri(Nr);
  ListNr.ItemIndex:=0;      // einzelnen Stammsatz ausdrucken
  ListNr.Enabled:=false;    // nicht veränderbar
end;


procedure TDruckFrage.Checkinput(Sender: TObject; Control:integer);
var AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Merke; exit; end;
          if Sender=ErrButton then begin exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
    210 : begin Merke; ModalResult:=mrOk; exit; end;
     27,
    220 : begin ModalResult:=mrAbort; exit; end;
  end;
  if AktIn>0
    then ActiveControl:=InArr[AktIn].Sender;
end;

procedure TDruckFrage.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TDruckFrage.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TDruckFrage.OkButtonClick(Sender: TObject);
begin
  Merke;
  if AllesFlag.Checked
    then
      begin
        VonNr:=1; BisNr:=MaxInt;
        ActiveControl:=ErrButton;
        ErrButton.Caption:=gx('1462:Fertig');
      end
    else
      begin
        VonNr:=ValNr(Von.Text);
        BisNr:=ValNr(Bis.Text);
        ErrButton.Caption:=gx('1463:Beenden');
      end;
  ModalResult:=mrOK;
  StatusZeile.Panels.Items[1].Text:=gx('1464:Der Druckvorgang läuft...');
end;

procedure TDruckFrage.ErrButtonClick(Sender: TObject);
begin
  ModalResult:=mrAbort;
end;

procedure TDruckFrage.AllesFlagClick(Sender: TObject);
begin
  BereichBox.Enabled:=not(AllesFlag.Checked);
  if BereichBox.Enabled
    then
      begin
        Von.Color:=clWindow;
        Bis.Color:=clWindow;
        Von.SetFocus;
      end
    else
      begin
        Von.Text:='';
        Bis.Text:='';
        Von.Color:=cl3DLight;
        Bis.Color:=cl3DLight;
      end;
end;

procedure TDruckFrage.CheckDruckerClick(Sender: TObject);
begin
  if OkButton.Showing then OkButton.SetFocus;
end;

procedure TDruckFrage.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TDruckFrage.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1465:Druckbereich-Abfrage'));
end;

procedure TDruckFrage.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
end;

procedure TDruckFrage.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
end;

procedure TDruckFrage.Analyseart2Change(Sender: TObject);
var i,Nr : integer;
    AnSatz : AnalyseType;
begin
  AnalyseTeil2.Text:='';
  AnalyseTeil2.Items.Clear;
  Nr:=ValNr(Analyseart2.Text);
  if Nr>0
    then
      begin
        Nr:=AnalyseVz.ReadInt(Nr);
        if Nr=0 then exit;
        LoadAnalyseart(Nr,AnSatz);
        for i:=1 to AnSatz.AnzahlWerte do
          AnalyseTeil2.Items.Add(Stri(i)+'='+Strip(AnSatz.Teil[i].BezeichnungD));
        AnalyseTeil2.Text:=AnalyseTeil2.Items[0];
      end;
end;

end.

