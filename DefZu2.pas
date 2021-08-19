{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.11.2002
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

unit DefZu2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TZusatzTextEingabe = class(TForm)
    TextD: TEdit;
    TextDLabel: TLabel;
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    TextE: TEdit;
    Deaktiviert: TCheckBox;
    Fixiert: TCheckBox;
    InfoLabel: TLabel;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode;
    procedure Encode;
    procedure Run(aListNr,LaNr:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    snr   : integer;  // als Such- und Blätter-Merker
    Merk  : ZusatztextType;
    ListNr : integer;
  public
    { Public-Deklarationen }
    Data  : ZusatztextType;
    fs : TFilestream;
  end;


implementation

uses Druck1, Funktion;

{$R *.DFM}

procedure TZusatzTextEingabe.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TZusatzTextEingabe.Load(nr:integer);
begin
  LoadZusatz(nr,Data,fs);
  Decode;
end;

procedure TZusatzTextEingabe.Save(nr:integer);
begin
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  if CheckZugriffT(97)=false then exit;
  Encode;
  SaveZusatz(nr,Data,fs);
end;

procedure TZusatzTextEingabe.Decode;
begin
  TextD.Text:=Strip(Data.TextD);
  TextE.Text:=Strip(Data.TextE);
  Deaktiviert.Checked:=Data.deaktiviert=1;
  Fixiert.Checked:=Data.rwFlag=1;
end;

procedure TZusatzTextEingabe.Encode;
begin
  Data.Nummer:=snr;
  SetStr(TextD.Text,Data.TextD,Sizeof(Data.TextD));
  SetStr(TextE.Text,Data.TextE,Sizeof(Data.TextE));
  Data.deaktiviert:=0;
  if Deaktiviert.Checked then Data.deaktiviert:=1;
  Data.rwFlag:=0;
  if Fixiert.Checked then Data.rwFlag:=1;
end;

procedure TZusatzTextEingabe.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fs:=nil;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1418:Zusatztexte'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Liefer2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1419:Job ')+stri(NetJobNr);
end;

procedure TZusatzTextEingabe.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  FreeAndNil(fs);
  MerkScreenPosition(self,WFix.Liefer2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  if snr=0
    then Action:=caHide    // nur Auswahl durchführen
    else Action:=caFree;
end;

procedure TZusatzTextEingabe.SaveButtonClick(Sender: TObject);
begin
  Encode;
  SaveZusatz(snr,Data,fs);     // aktuelle Lohnart abspeichern
end;

procedure TZusatzTextEingabe.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TZusatzTextEingabe.Fertig(Sender: TObject);
begin
  Encode;
  if snr>0
   then
    if (StrCmp(Merk,Data,SizeOf(Data))<>0) and CheckZugriff(97)
      then SaveZusatz(snr,Data,fs);     // aktuellen Wert abspeichern
  Close;
end;

procedure TZusatzTextEingabe.Run(aListNr,LaNr:integer);
begin
  ListNr:=aListNr;
  if LaNr=0
    then snr:=0       // im Daten-Auswahlfeld für Suchfunktionen
    else snr:=LaNr;    // ohne Übersetzungstabelle
  OpenZusatz(ListNr,fs);
  LoadZusatz(0,Data,fs);
  Caption:=Stri(ListNr)+': '+Strip(Data.TextD);  // Art der Liste
  LoadZusatz(snr,Data,fs);
  Data.Nummer:=LaNr;
  InfoLabel.Caption:=gx('1420:Satznummer: ')+Stri(snr);
  Decode;

  MaxIn:=0;
  SetFeld(TextD,-1,0);
  SetFeld(TextE,-1,0);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  ActiveControl:=TextD;
  StatusZeile.Panels.Items[1].Text:='';

  Merk:=Data;
  if snr>0
    then Show;  // Anzeigen und Eingeben, falls echte Eingabe
end;

procedure TZusatzTextEingabe.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else begin Abbruch(Sender); exit; end;
    3 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn+1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn>MaxIn);
          if AktIn>MaxIn then AktIn:=1;
        end;
    9 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn-1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn<=1);
          if AktIn=1 then AktIn:=MaxIn-1;
        end;
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
  end;
  if AktIn=0 then exit;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TZusatzTextEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TZusatzTextEingabe.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TZusatzTextEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TZusatzTextEingabe.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1421:Zusatztexte - Eingabe'));
end;

procedure TZusatzTextEingabe.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;


end.
