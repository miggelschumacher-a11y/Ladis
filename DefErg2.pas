{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 19.10.2001
  Die Eingabe der Analysenarten für Standardzugriffe.}


//Historie:
//MD 14.01.2013 Liste "Verwendung in Analyseart" eingeführt

unit DefErg2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TErgebnisDef = class(TForm)
    StatusZeile: TStatusBar;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Kuerzel: TEdit;
    GroupBox1: TGroupBox;
    Erg1dText: TEdit;
    GroupBox2: TGroupBox;
    Erg2dText: TEdit;
    GroupBox3: TGroupBox;
    Erg3dText: TEdit;
    Label15: TLabel;
    Alternativ1: TEdit;
    GroupBox4: TGroupBox;
    Erg0dText: TEdit;
    Shape1: TShape;
    Shape2: TShape;
    Shape3: TShape;
    Erg0eText: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Erg1eText: TEdit;
    Label7: TLabel;
    Erg2eText: TEdit;
    Label8: TLabel;
    Label9: TLabel;
    Erg3eText: TEdit;
    Label11: TLabel;
    Label12: TLabel;
    PopupMenu1: TPopupMenu;
    ZeilenweiseEingabeimTextmodus1: TMenuItem;
    lVerwendetin: TLabel;                                                       //MD 14.01.2013
    mVerwendetin: TMemo;                                                        //MD 14.01.2013
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode(var Data:ErgebnisType);
    procedure Encode(var Data:ErgebnisType);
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
    procedure ZeilenweiseEingabeimTextmodus1Click(Sender: TObject);
    procedure ErgContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure GetAnalyseartfuerMethode(Erg:Integer; var Stl:Tstringlist);       //MD 14.01.2013
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    snr   : integer;  // als Such- und Blätter-Merker
    Merk  : ErgebnisType;
  public
    { Public-Deklarationen }
    Data  : ErgebnisType;
  end;


implementation

uses Druck1, Funktion, InFeld;

{$R *.DFM}

procedure TErgebnisDef.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TErgebnisDef.Load(nr:integer);
var Stl: TStringList;
begin
  Stl:= TStringList.Create;                                                     //MD 14.01.2013
  try
    if nr<fFilesize(fErgebnis)
      then
        begin
          fSeek(fErgebnis,nr);
          fRead(fErgebnis,Data);
        end
      else Clear(Data,Sizeof(Data));
    Data.Nummer:=nr;
    Decode(Data);
  except
    Clear(Data,Sizeof(Data));
  end;
  GetAnalyseartfuerMethode(Data.Nummer, Stl);                                   //MD 14.01.2013
  mVerwendetin.Lines.Clear;                                                     //MD 14.01.2013
  mVerwendetin.Lines.AddStrings(Stl);                                           //MD 14.01.2013
  Stl.Free;                                                                     //MD 14.01.2013
end;

procedure TErgebnisDef.Save(nr:integer);
begin
  if nr=0 then exit;
  Encode(Data);
  if CheckZugriff(38)=false then exit;
  fSeek(fErgebnis,nr);
  fWrite(fErgebnis,Data);
end;

procedure TErgebnisDef.Decode(var Data:ErgebnisType);
var Stl : TStringList;
begin
  Kuerzel.Text:=Strip(Data.Kuerzel);
  Alternativ1.Text:=Stri(Data.Alternativen[2]);  // zunächst nur 2, evtl. mehr
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.TextDE,Sizeof(Data.TextDE),Stl);
  while Stl.Count<8 do Stl.Add('');

  Erg0dText.Text:=Stl[0];
  Erg1dText.Text:=Stl[1];
  Erg2dText.Text:=Stl[2];
  Erg3dText.Text:=Stl[3];
  Erg0eText.Text:=Stl[4];
  Erg1eText.Text:=Stl[5];
  Erg2eText.Text:=Stl[6];
  Erg3eText.Text:=Stl[7];
  Stl.Free;
end;

procedure TErgebnisDef.Encode(var Data:ErgebnisType);
var Stl : TStringList;
begin
  SetStr(Kuerzel.Text,Data.Kuerzel,Sizeof(Data.Kuerzel));
  Stl:=TStringlist.Create;
  Stl.Add(Erg0dText.Text);
  Stl.Add(Erg1dText.Text);
  Stl.Add(Erg2dText.Text);
  Stl.Add(Erg3dText.Text);
  Stl.Add(Erg0eText.Text);
  Stl.Add(Erg1eText.Text);
  Stl.Add(Erg2eText.Text);
  Stl.Add(Erg3eText.Text);
  SetStlToBuffer(Data.TextDE,Sizeof(Data.TextDE),Stl);
  Data.Alternativen[2]:=ValNr(Alternativ1.Text);  // wird beim Kunden als 2 eingetragen
  Stl.Free;
end;

procedure TErgebnisDef.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1229:Ergebnis-Definition'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.JobKoordinate[NetJobNr],NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1230:Job ')+stri(NetJobNr);
end;

procedure TErgebnisDef.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  if snr>0
    then NetUnlock(fErgebnis,snr,NetJobNr);
  MerkScreenPosition(self,WFix.JobKoordinate[NetJobNr]);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TErgebnisDef.SaveButtonClick(Sender: TObject);
begin
  if CheckZugriffT(38)=false then exit;
  Save(snr);
end;

procedure TErgebnisDef.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TErgebnisDef.Fertig(Sender: TObject);
begin
  Encode(Data);
  if (StrCmp(Merk,Data,SizeOf(Data))<>0) //and CheckLegitimation(17)
    then
      if CheckZugriffT(38)
        then
          begin
            fSeek(fErgebnis,snr);
            fWrite(fErgebnis,Data);
          end;
  Close;
end;

procedure TErgebnisDef.Run(Nr:integer);
begin
  snr:=Nr;
  if NetLock(fErgebnis,snr,NetJobNr)=false
    then
      begin
        snr:=0;
        Close;
        exit;      // keine Korrektur möglich
      end;

  MaxIn:=0;
  SetFeld(Kuerzel ,-1,0);
  SetFeld(Erg0dText,-1,0);
  SetFeld(Erg0eText,-1,0);

  SetFeld(Erg1dText,-1,0);
  SetFeld(Erg1eText,-1,0);

  SetFeld(Erg2dText,-1,0);
  SetFeld(Erg2eText,-1,0);

  SetFeld(Erg3dText,-1,0);
  SetFeld(Erg3eText,-1,0);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=Kuerzel;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  Caption:=gx('1233:Ergebnis-Darstellung Nr. ')+Stri(Nr)+' '+
           Strip(Kuerzel.Text);
  Show;
end;

procedure TErgebnisDef.Checkinput(Sender: TObject; Control:integer);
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

procedure TErgebnisDef.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TErgebnisDef.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TErgebnisDef.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TErgebnisDef.DrButtonClick(Sender: TObject);
    procedure Einzelliste;
        var Drucker : TDru;
            Stl : TStringlist;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Stl:=TStringlist.Create;
          with Drucker,Data do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('1234:Definition einer Ergebnis-Darstellung in Prüfberichten'));
              PrintWord(gx('1235:Ergebnis Nr. ')+Stri(snr)+' ');
              SetStyle(1,0,0);
              PrintWord(Kuerzel);
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
              GetStlFromBuffer(Data.TextDE,Sizeof(Data.TextDE),Stl);
              while Stl.Count<6 do Stl.Add('');
              PrintLine(gx('1236:Nummer          : ')+Stri(snr));
              PrintLine(gx('1237:Kürzel          : ')+Kuerzel);
              PrintLine(gx('1238:Kommentarzeile D: ')+Stl[0]);
              PrintLine(gx('1239:      "        E: ')+Stl[4]);
              PrintLine(gx('1240:Übereinstimm.  D: ')+Stl[1]);
              PrintLine(gx('1241:      "        E: ')+Stl[5]);
              PrintLine(gx('1242:entspricht     D: ')+Stl[2]);
              PrintLine(gx('1243:      "        E: ')+Stl[6]);
              PrintLine(gx('1244:entspr. nicht  D: ')+Stl[3]);
              PrintLine(gx('1245:      "        E: ')+Stl[7]);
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

procedure TErgebnisDef.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1246:Ergebnis-Darstellung - Eingabe'));
end;

procedure TErgebnisDef.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TErgebnisDef.ZeilenweiseEingabeimTextmodus1Click(Sender: TObject);
var i : integer;
    lsh : ansistring;
    Stl : TStringlist;
    Info : TInfoFeld;
begin
  Stl:=TStringlist.Create;
  lsh:='';
  Sender:=ActiveControl;  // umsetzen, kommt nicht als Sender
  if Sender=Erg0dText then lsh:=Erg0dText.Text;
  if Sender=Erg1dText then lsh:=Erg1dText.Text;
  if Sender=Erg2dText then lsh:=Erg2dText.Text;
  if Sender=Erg3dText then lsh:=Erg3dText.Text;
  if Sender=Erg0eText then lsh:=Erg0eText.Text;
  if Sender=Erg1eText then lsh:=Erg1eText.Text;
  if Sender=Erg2eText then lsh:=Erg2eText.Text;
  if Sender=Erg3eText then lsh:=Erg3eText.Text;
  while Length(lsh)>0 do
    begin
      i:=Pos('|',lsh);
      if i>0
        then begin Stl.Add(Copy(lsh,1,i-1)); Delete(lsh,1,i); end
        else begin Stl.Add(lsh); lsh:=''; end;
    end;
  Application.CreateForm(TInfoFeld,Info);
  Info.Width:=640;
  Info.Memo1.Lines.AddStrings(Stl);
  Info.Memo1.Width:=Info.Width-26;
  Info.MerkButton.Visible:=false;
  Info.Button1.Visible:=false;
  Info.Button2.Visible:=false;
  Info.Button3.Visible:=false;
  Info.Button4.Visible:=false;
  Info.Button5.Visible:=false;
  Info.Button6.Visible:=false;
  Info.Button7.Visible:=false;
  Info.Button8.Visible:=false;
  Info.Button9.Visible:=false;
  Info.ShowModal;
  if Info.EndeCode=0
    then
      begin
        Stl.Clear;
        Stl.AddStrings(Info.Memo1.Lines);
      end;
  Info.Free;
  lsh:='';
  if Stl.Count>0 then lsh:=Stl[0];
  for i:=1 to Stl.Count-1 do lsh:=lsh+'|'+Stl[i];
  if Sender=Erg0dText then Erg0dText.Text:=lsh;
  if Sender=Erg1dText then Erg1dText.Text:=lsh;
  if Sender=Erg2dText then Erg2dText.Text:=lsh;
  if Sender=Erg3dText then Erg3dText.Text:=lsh;
  if Sender=Erg0eText then Erg0eText.Text:=lsh;
  if Sender=Erg1eText then Erg1eText.Text:=lsh;
  if Sender=Erg2eText then Erg2eText.Text:=lsh;
  if Sender=Erg3eText then Erg3eText.Text:=lsh;
  Stl.Free;
end;

procedure TErgebnisDef.ErgContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  ActiveControl:=Sender as TWinControl;
  Handled:=false;
end;

//MD 14.01.2013 Beginn
Procedure TErgebnisDef.GetAnalyseartfuerMethode(Erg:Integer; var Stl:Tstringlist);
var Analyse: AnalyseType;
    sn, nr: Integer;
    found: Boolean;
Begin
  //Überschrift
  Stl.Add(gx('1056:Oberbegriff')+#9+#9+gx('5505:Analyseart')+' '+gx('5689:Deakt.'));
  AnalyseVz.Firstint(nr,sn,found);
  while found do
    begin
      LoadAnalyseart(sn,Analyse);
      if analyse.ErgebnisDarstellung = Erg
         then
           begin
             stl.Add(analyse.Oberbegriff+#9+Stri(analyse.Nummer)+'   '+stri(analyse.Deaktiviert));
           end;
      AnalyseVz.NextInt(nr,sn,found);
    end;
//Stl.Sort;
end;
//MD 14.01.2013 Ende

{s.d.g.}
end.
