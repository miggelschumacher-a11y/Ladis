unit ProbeNU;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls,
  Sonstig, Typen, Calls, ComCtrls;


type
  TProbeNuEingabe = class(TForm)
    PerLabel: TLabel;
    AngefordertPer: TComboBox;
    OkButton: TButton;
    ErrButton: TButton;
    Label1: TLabel;
    AmLabel: TLabel;
    AngefordertAm: TEdit;
    TerminDatLabel: TLabel;
    TerminDat: TEdit;
    TerminZeit: TEdit;
    TerminZeitLabel: TLabel;
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ErrButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure AngefordertAmExit(Sender: TObject);
  private
    { Private-Deklarationen }
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
  public
    { Public-Deklarationen }
    Ergebnis : integer;
  end;


implementation

{$R *.DFM}

procedure TProbeNuEingabe.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TProbeNuEingabe.Checkinput(Sender: TObject; Control:integer);
var AktIn,j : integer;
    d : TTag;
    st : string;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=TerminDat
            then
              begin
                st:=TerminDat.Text;
                if (Pos('T',Ups(st))>0) or (Pos('D',Ups(st))>0) then j:=ValNr(st) else j:=0;
                if j=0
                  then
                    begin
                      st:=FormDatum(st);
                      if DatumTest(st)=0 then st:='';
                      if DatumVali(st)=0 then st:='';
                    end;
                if (DatumVali(st)=0) and (j=0) then j:=5; // 5 Tage vorgeben
                if j>0
                  then
                    begin
                      st:=AngefordertAm.Text;
                      d:=DatumVali(FormDatum(st));
                      repeat
                        d:=d+1;
                        if DatumTest(DatumStri(d)) in [1..5] then j:=j-1;
                      until j=0;
                      st:=DatumStri(d);
                    end;
                TerminDat.Text:=st;
              end;


          if Sender=OkButton then begin OkButtonClick(Sender); exit; end;
          if Sender=ErrButton then begin ErrButtonClick(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1;
    1 : if OkButton.Enabled then AktIn:=MaxIn-1 else AktIn:=MaxIn;
    7 : AktIn:=1;
    210 : begin OkButtonClick(Sender);  exit; end;
     27,
    220 : begin ErrButtonClick(Sender); exit; end;
  end;
  if AktIn=0 then exit;
  try
    while (InArr[AktIn].Sender as TWinControl).Enabled=false do AktIn:=AktIn+1;
    ActiveControl:=InArr[AktIn].Sender;
  except
  end;
end;

procedure TProbeNuEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TProbeNuEingabe.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TProbeNuEingabe.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Ergebnis:=-1;
  MaxIn:=0;
  SetFeld(AngefordertPer,-1,3);
  SetFeld(AngefordertAm,-1,4);
  SetFeld(TerminDat,-1,0);  // darf auch 5d oder 3t sein
  SetFeld(TerminZeit,-1,6);
  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

end;

procedure TProbeNuEingabe.OkButtonClick(Sender: TObject);
begin
  Ergebnis:=ValNr(AngefordertPer.Text);
  Close;
end;

procedure TProbeNuEingabe.ErrButtonClick(Sender: TObject);
begin
  Ergebnis:=-1;
  Close;
end;

procedure TProbeNuEingabe.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

procedure TProbeNuEingabe.AngefordertAmExit(Sender: TObject);
var st : string;
begin
  st:=(Sender as TEdit).Text;
  st:=FormDatum(st);
  if DatumVali(st)=0 then st:='';
  (Sender as TEdit).Text:=st;
end;

end.
