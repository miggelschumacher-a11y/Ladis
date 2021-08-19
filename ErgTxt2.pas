{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 19.10.2001
  Die Eingabe der Egebnistexte.}

unit ErgTxt2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TErgebnisText = class(TForm)
    StatusZeile: TStatusBar;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Kuerzel: TEdit;
    MemoText: TMemo;
    Label2: TLabel;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode(var Data:ErgTextType);
    procedure Encode(var Data:ErgTextType);
    procedure Run(Nr:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DrButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure ErgContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    snr   : integer;  // als Such- und Blätter-Merker
    Merk  : ErgTextType;
  public
    { Public-Deklarationen }
    Data  : ErgTextType;
  end;


implementation

uses Druck1, Funktion, InFeld;

{$R *.DFM}

procedure TErgebnisText.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TErgebnisText.Load(nr:integer);
begin
  try
    if nr<fFilesize(fErgebnistext)
      then
        begin
          fSeek(fErgebnistext,nr);
          fRead(fErgebnistext,Data);
        end
      else Clear(Data,Sizeof(Data));
    Data.Nummer:=nr;
    Decode(Data);
  except
    Clear(Data,Sizeof(Data));
  end;
end;

procedure TErgebnisText.Save(nr:integer);
begin
  if nr=0 then exit;
  Encode(Data);
  if CheckZugriff(38)=false then exit;
  fSeek(fErgebnistext,nr);
  fWrite(fErgebnistext,Data);
end;

procedure TErgebnisText.Decode(var Data:ErgTextType);
var Stl : TStringList;
begin
  Kuerzel.Text:=Strip(Data.Kuerzel);
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.Textblock,Sizeof(Data.Textblock),Stl);
  MemoText.Lines.Clear;
  MemoText.Lines.AddStrings(Stl);
  Stl.Free;
end;

procedure TErgebnisText.Encode(var Data:ErgTextType);
var Stl : TStringList;
begin
  SetStr(Kuerzel.Text,Data.Kuerzel,Sizeof(Data.Kuerzel));
  Stl:=TStringlist.Create;
  Stl.AddStrings(MemoText.Lines);
  SetStlToBuffer(Data.Textblock,Sizeof(Data.Textblock),Stl);
  Clear(Data.Kennzeichen,Sizeof(Data.Kennzeichen));
  Stl.Free;
end;

procedure TErgebnisText.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1507:Ergebnistext-Definition'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.JobKoordinate[NetJobNr],NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1508:Job ')+stri(NetJobNr);
end;

procedure TErgebnisText.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  if snr>0
    then NetUnlock(fErgebnistext,snr,NetJobNr);
  MerkScreenPosition(self,WFix.JobKoordinate[NetJobNr]);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TErgebnisText.SaveButtonClick(Sender: TObject);
begin
  if CheckZugriffT(38)=false then exit;
  Save(snr);
end;

procedure TErgebnisText.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TErgebnisText.Fertig(Sender: TObject);
begin
  Encode(Data);
  if (StrCmp(Merk,Data,SizeOf(Data))<>0) //and CheckLegitimation(17)
    then
      if CheckZugriffT(38)
        then
          begin
            fSeek(fErgebnistext,snr);
            fWrite(fErgebnistext,Data);
          end;
  Close;
end;

procedure TErgebnisText.Run(Nr:integer);
begin
  snr:=Nr;
  if NetLock(fErgebnistext,snr,NetJobNr)=false
    then
      begin
        snr:=0;
        Close;
        exit;      // keine Korrektur möglich
      end;

  MaxIn:=0;
  SetFeld(Kuerzel ,-1,0);
  SetFeld(MemoText,-1,0);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=Kuerzel;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  Caption:=gx('1511:Eingabe/Korrektur des Ergebnistextes Nr. ')+Stri(Nr)+' '+Strip(Kuerzel.Text);
  Show;
end;

procedure TErgebnisText.Checkinput(Sender: TObject; Control:integer);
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

procedure TErgebnisText.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TErgebnisText.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TErgebnisText.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TErgebnisText.DrButtonClick(Sender: TObject);
    procedure Einzelliste;
        var i : integer;
            Drucker : TDru;
            Stl : TStringlist;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Stl:=TStringlist.Create;
          with Drucker,Data do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('1512:Definition einer Ergebnis-Darstellung in Prüfberichten'));
              PrintWord(gx('1513:Ergebnis Nr. ')+Stri(snr)+' ');
              SetStyle(1,0,0);
              PrintWord(Kuerzel);
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
              GetStlFromBuffer(Data.Textblock,Sizeof(Data.Textblock),Stl);
              PrintLine(gx('1514:Nummer          : ')+Stri(snr));
              PrintLine(gx('1515:Kürzel          : ')+Kuerzel);
              for i:=0 to Stl.Count-1 do
                PrintLine(Stl[i]);
              PrintNewline;
              PrintNewPage;
            end;
          Drucker.Preview;
          Drucker.Free;
          Stl.Free;
        end;
begin
  Einzelliste;
end;

procedure TErgebnisText.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1516:Ergebnis-Darstellung - Eingabe'));
end;

procedure TErgebnisText.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TErgebnisText.ErgContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  ActiveControl:=Sender as TWinControl;
  Handled:=false;
end;

end.
