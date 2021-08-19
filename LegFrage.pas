{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Texten in einfacher Form für Zwischenbilanz, G+V und EA.
  Für alle Verwaltungen gemeinsam.}

unit LegFrage;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,
  Typen, Sonstig, Calls, NetzIO;

type
  TLegitimationFrage = class(TForm)
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Kennwort: TEdit;
    Kennung: TComboBox;
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbrechen(Sender: TObject);
    procedure SetFeld(Sender: TWinControl; PageInd: integer; InpArt : byte);
    procedure FormCreate(Sender: TObject);
    procedure Save;
    procedure Init(VorgabeNr:integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure Label1DblClick(Sender: TObject);
    procedure KennungExit(Sender: TObject);
  private
    { Private-Deklarationen }
    MaxIn : integer;  // Zähler für Eingabe-Felder
    AktIn : integer;  // aktueller EingabeZeiger
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    MerkCodeWord : integer;
  public
    { Public-Deklarationen }
    NeuLegitimation : integer;
    NeuLegKuerzel : string;
    LegSatz : ZugriffType;
  end;


implementation

{$R *.DFM}

uses Funktion, Combo;

procedure TLegitimationFrage.SetFeld(Sender : TWinControl;
                              PageInd: integer;
                              InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TLegitimationFrage.MerkeKeyDown(Sender: TObject; var Key: Word;
                         Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TLegitimationFrage.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TLegitimationFrage.Checkinput(Sender: TObject; Control:integer);
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Save; Close; end;
          if Sender=ErrButton then Close;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
    210 : begin Close; end;
  end;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TLegitimationFrage.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Visible:=false;   // wird per showmodal angezeigt...
  MerkCodeWord:=0;
  NeuLegitimation:=0;
  NeuLegKuerzel:='';
  Clear(LegSatz,Sizeof(LegSatz));
end;

procedure TLegitimationFrage.Save;
var sn : integer;
    jahr,m,t : word;
    r1,r2,r3 : real48;
    st : string;
begin
  // Leg auswerten
  Clear(LegSatz,Sizeof(LegSatz));
  NeuLegKuerzel:='';
  NeuLegitimation:=ValNr(Kennung.Text);
  if (NeuLegitimation=0) and (MerkCodeWord>0)
    then
      begin
        DecodeDate(Date,jahr,m,t);
        jahr:=jahr mod 100;          // hier den umständlichen Weg über REAL48
        r1:=t*1.331;                 // gehen, damit der Wert per DOS-L5-Prg
        r2:=m*13.31;                 // ermittelt werden kann.
        r3:=jahr*133.1;
        r1:=r1+r2;
        r1:=r1+r3;
        r1:=r1/MerkCodeWord;
        str(r1:1:5,st);
        if Rights(st,5)=Lefts(Kennwort.Text,5)
          then
            begin
              //CanClose:=true;
              LegSatz.Nummer:=-1;
              NeuLegitimation:=-1;
              NeuLegKuerzel:='****';
              SetStr('****',LegSatz.Kuerzel,Sizeof(LegSatz.Kuerzel));
              for t:=1 to 100 do LegSatz.Erlaubt[t]:=$ff;  // alles erlaubt
              exit;
            end;
      end;
  sn:=ZugriffNrVz.ReadInt(NeuLegitimation);
  if sn=0
    then NeuLegitimation:=0
    else
      begin
        LoadZugriff(sn,LegSatz);
        st:=Passmuxs(LegSatz.Kennwort);
        if Strip(st)<>Strip(Kennwort.Text)
          then
            begin
              ZurInfo(gx('2035:Falsches Kennwort !'));
              Clear(LegSatz,Sizeof(LegSatz));
              NeuLegitimation:=0;
            end;
        NeuLegKuerzel:=Strip(LegSatz.Kuerzel);
      end;
end;

procedure TLegitimationFrage.Init(VorgabeNr:integer);
var i,nr,sn : integer;
    found : boolean;
    ZuSatz : ZugriffType;
begin
  Kennung.Items.Clear;
  Kennung.Items.Add('');
  ZugriffNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadZugriff(sn,ZuSatz);
      Kennung.Items.Add(Stri(nr)+' '+Strip(ZuSatz.Kurzname));
      ZugriffNrVz.NextInt(nr,sn,found);
    end;
  Kennung.ItemIndex:=0;
  if VorgabeNr>0
    then
      for i:=0 to Kennung.Items.Count-1 do
        if ValNr(Kennung.Items[i])=VorgabeNr then begin Kennung.ItemIndex:=i; break; end;
  Kennwort.Text:='';

  AktIn:=0; MaxIn:=0;
  SetFeld(Kennung,-1,0);
  SetFeld(Kennwort,-1,0);
  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  ActiveControl:=Kennung;
end;

procedure TLegitimationFrage.Fertig(Sender: TObject);
begin
  Checkinput(Sender,13);
  ModalResult:=mrOk;
end;

procedure TLegitimationFrage.Abbrechen(Sender: TObject);
begin
  Close;
  ModalResult:=mrAbort;
end;

procedure TLegitimationFrage.FormClose(Sender: TObject;
                                 var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
  Action:=caHide;
end;

procedure TLegitimationFrage.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TLegitimationFrage.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('2036:Zugriffskontrolle'));
end;

procedure TLegitimationFrage.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
  Application.OnHint:=nil;
end;

procedure TLegitimationFrage.Label1DblClick(Sender: TObject);
var h,m,s,ms : word;
begin
  if MerkCodeWord>0 then exit;
  DecodeTime(Time,h,m,s,ms);
  MerkCodeWord:=((s+ms) and $1FFF)+100;
  Label1.Caption:=gx('2037:Kontrollzahl: ')+Datum+'-'+Stri(MerkCodeWord);
  Kennung.Text:='-';
  Kennwort.Text:='';
  ActiveControl:=Kennwort;
end;

procedure TLegitimationFrage.KennungExit(Sender: TObject);
var nr : integer;
begin
  nr:=ValNr(Kennung.Text);
  if nr>0
    then
      begin
        SuchIndexOfBoxInt(Kennung,nr);
        if nr<>ValNr(Kennung.Text)
          then Kennung.Text:=Stri(nr)+gx('2038: unbekannt');
      end;
end;

end.

