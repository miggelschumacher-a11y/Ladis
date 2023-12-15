{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.11.2002
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 12.10.2012 Vergrößerung der Textfelder auf 800 Byte

unit DefWP2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TParaWerEingabe = class(TForm)
    TextDLabel: TLabel;
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Deaktiviert: TCheckBox;
    Fixiert: TCheckBox;
    InfoLabel: TLabel;
    ZusWert: TCheckBox;
    TextD: TMemo;
    TextE: TMemo;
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
    Merk  : ParaWerType;
    ListNr : integer;
  public
    { Public-Deklarationen }
    Data  : ParaWerType;
    fs : TFilestream;
  end;


implementation

uses Druck1, Funktion;

{$R *.DFM}

procedure TParaWerEingabe.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TParaWerEingabe.Load(nr:integer);
begin
  LoadParaWer(nr,Data,fs);
  Decode;
end;

procedure TParaWerEingabe.Save(nr:integer);
begin
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  if CheckZugriffT(95)=false then exit;
  Encode;
  SaveParaWer(nr,Data,fs);
end;

procedure TParaWerEingabe.Decode;
var Stl: TStringList;                                                           //MD 12.10.2012
begin
  Stl:=TStringList.Create;
  GetStlfromBuffer(Data.TextD, SizeOf(Data.TextD),Stl);                         //MD 12.10.2012
  TextD.Lines.Clear;                                                            //MD 12.10.2012
  TextD.Lines.AddStrings(Stl);                                                  //MD 12.10.2012
  Stl.Clear;                                                                    //MD 12.10.2012
  GetStlfromBuffer(Data.TextE, SizeOf(Data.TextE),Stl);                         //MD 12.10.2012
  TextE.Lines.Clear;                                                            //MD 12.10.2012
  TextE.Lines.AddStrings(Stl);                                                  //MD 12.10.2012
  Stl.Clear;                                                                    //MD 12.10.2012
  Deaktiviert.Checked:=Data.deaktiviert=1;
  Fixiert.Checked:=Data.rwFlag=1;
  ZusWert.Checked:=Data.ZusWert=1;
  Stl.Free;                                                                     //MD 12.10.2012
end;

procedure TParaWerEingabe.Encode;
var Stl: TStringList;                                                           //MD 12.10.2012
begin
  Data.Nummer:=snr;                                                             //MD 12.10.2012
  Stl:= TStringList.Create;                                                     //MD 12.10.2012
  Stl.Clear;                                                                    //MD 12.10.2012
  Stl.AddStrings(TextD.Lines);                                                  //MD 12.10.2012
  SetStlToBuffer(Data.TextD,Sizeof(Data.TextD),Stl);                            //MD 12.10.2012
  Stl.Clear;                                                                    //MD 12.10.2012
  Stl.AddStrings(TextE.Lines);                                                  //MD 12.10.2012
  SetStlToBuffer(Data.TextE,Sizeof(Data.TextE),Stl);                            //MD 12.10.2012
  Stl.Free;                                                                     //MD 12.10.2012
  Data.deaktiviert:=0;
  if Deaktiviert.Checked then Data.deaktiviert:=1;
  Data.rwFlag:=0;
  if Fixiert.Checked then Data.rwFlag:=1;
  Data.ZusWert:=0;
  if ZusWert.Checked then Data.ZusWert:=1;
end;

procedure TParaWerEingabe.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fs:=nil;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1389:Feste Parameter Eingabe'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Liefer2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1390:Job ')+stri(NetJobNr);
end;

procedure TParaWerEingabe.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  FreeAndNil(fs);
  MerkScreenPosition(self,WFix.Liefer2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  if snr=0
    then Action:=caHide    // nur Auswahl durchführen
    else Action:=caFree;
end;

procedure TParaWerEingabe.SaveButtonClick(Sender: TObject);
begin
  Encode;
  SaveParaWer(snr,Data,fs);     // aktuelle Lohnart abspeichern
  MessageAllForms(cRefreshWerPara,
                 [] // Alle offenen Formulare
                 );
end;

procedure TParaWerEingabe.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TParaWerEingabe.Fertig(Sender: TObject);
begin
  Encode;
  if snr>0
  then
    if (StrCmp(Merk,Data,SizeOf(Data))<>0)
    and CheckZugriff(95)
    then begin
      SaveParaWer(snr,Data,fs);     // aktuellen Wert abspeichern
      MessageAllForms(cRefreshWerPara,
                      [] // Alle offenen Formulare
                      );
    end;
  Close;
end;

procedure TParaWerEingabe.Run(aListNr,LaNr:integer);
var Stl: TStringList;                                                           //MD 12.10.2012
begin
  ListNr:=aListNr;
  Stl:= TStringList.Create;                                                     //MD 12.10.2012
  if LaNr=0
    then snr:=0       // im Daten-Auswahlfeld für Suchfunktionen
    else snr:=LaNr;    // ohne Übersetzungstabelle
  OpenParaWer(ListNr,fs);
  LoadParaWer(0,Data,fs);
  GetStlfromBuffer(Data.TextD,sizeOf(Data.TextD),stl);                          //MD 12.10.2012
  Caption:=Stri(ListNr)+': '+Strip(Stl[0]);  // Art der Liste                   //MD 12.10.2012
  LoadParaWer(snr,Data,fs);
  Data.Nummer:=LaNr;
  InfoLabel.Caption:=gx('1391:Satznummer: ')+Stri(snr);
  Decode;

  MaxIn:=0;
  SetFeld(TextD,-1,0);
  SetFeld(TextE,-1,0);
  SetFeld(Deaktiviert,-1,0);                                                    //MD 30.11.2011
  SetFeld(Fixiert,-1,0);                                                        //MD 30.11.2011
  SetFeld(ZusWert,-1,0);                                                        //MD 30.11.2011

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  ActiveControl:=TextD;
  StatusZeile.Panels.Items[1].Text:='';

  Merk:=Data;
  if snr>0
    then Show;  // Anzeigen und Eingeben, falls echte Eingabe
  Stl.Free;                                                                     //MD 12.10.2012
end;

procedure TParaWerEingabe.Checkinput(Sender: TObject; Control:integer);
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

procedure TParaWerEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TParaWerEingabe.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TParaWerEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TParaWerEingabe.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1392:Feste Parameter - Eingabe'));
end;

procedure TParaWerEingabe.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

{s. d. g.}
end.
