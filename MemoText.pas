{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Texten in einfacher Form für Zwischenbilanz, G+V und EA.
  Für alle Verwaltungen gemeinsam.}

unit MemoText;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,
  Sonstig, Calls, NetzIO;

type
  TMemoText = class(TForm)
    OkButton: TButton;
    InfoLabel: TLabel;
    TextFeld: TMemo;
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure Fertig(Sender: TObject);
    procedure SetFeld(Sender: TWinControl; PageInd: integer; InpArt : byte);
    procedure JobEintragen(Sender: TObject);
    procedure Init;
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure FormResize(Sender: TObject);
  private
    { Private-Deklarationen }
    MaxIn : integer;  // Zähler für Eingabe-Felder
    AktIn : integer;  // aktueller EingabeZeiger
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    NetJobNr : integer;
  public
    { Public-Deklarationen }
  end;


implementation

{$R *.DFM}

uses Funktion, Combo;

procedure TMemoText.SetFeld(Sender : TWinControl;
                              PageInd: integer;
                              InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TMemoText.MerkeKeyDown(Sender: TObject; var Key: Word;
                         Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TMemoText.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TMemoText.Checkinput(Sender: TObject; Control:integer);
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Close; Aktin:=0; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
    210 : begin Close; Aktin:=0; end;
  end;
  if Aktin>0
    then ActiveControl:=InArr[AktIn].Sender;
end;

procedure TMemoText.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  NetJobNr:=AddJob(self,gx('2195:Textanzeige'),0);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  Sonstig.SetScreenPosSize(self,WFix.MemoTextKoord,WFix.MemoTextKoGross,NetJobNr);
  if Height<260 then Height:=260;
  if Height>Screen.Height-30 then Height:=Screen.Height-30;
  if Width<320 then Width:=320;
  if Width>Screen.Width div 2 then Width:=Screen.Width div 2;
end;

procedure TMemoText.JobAustragen(Sender: TObject;
                                 var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.MemoTextKoord,WFix.MemoTextKoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TMemoText.Init;
begin
  MaxIn:=0;
  SetFeld(OkButton,-1,0);
  Show;
end;

procedure TMemoText.Fertig(Sender: TObject);
begin
  Close;
end;

procedure TMemoText.FormActivate(Sender: TObject);
begin
  Application.OnHint:=nil;
end;

procedure TMemoText.WMSteuerung(var iMessage: TWMChar);
begin
  if iMessage.CharCode = 11
    then Close;
end;

procedure TMemoText.FormResize(Sender: TObject);
begin
  OkButton.Top:=ClientHeight-OkButton.Height-6;
  OkButton.Left:=(ClientWidth-OkButton.Width) div 2;
  TextFeld.Height:=OkButton.Top-TextFeld.Top-6;
  TextFeld.Width:=ClientWidth-TextFeld.Left*2;
end;

end.

