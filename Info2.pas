{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.04.2001
  Die Zeiterfassung eines Tageszettels.}

unit Info2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Menus,
  Typen, Sonstig,Calls,NeuFrage,NetzIO,DruFrage;

type
  TInfoEin = class(TForm)
    StatusZeile: TStatusBar;
    HelpButton: TSpeedButton;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    NameLabel: TLabel;
    DatumLabel: TLabel;
    InfoMemo: TMemo;
    procedure Load;
    procedure Save;
    procedure Run(Pnr:integer; Dat:TTag);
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
    procedure DrButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure ButtonMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    snr   : integer;  // zum Laden und speichern
    MerkHint : TNotifyEvent;
    AktPnr : integer;
    AktDat : TTag;
    InfoDef : InfoDefType;
  public
    { Public-Deklarationen }
  end;


implementation

uses Druck1, Funktion;

{$R *.DFM}

procedure TInfoEin.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TInfoEin.Load;
var hData : InfoBlockType;
    Stl : TStringlist;
begin
  GetInfoBlock(AktPnr,AktDat,hData);
  // auspacken
  Stl:=TStringlist.Create;
  GetStlFromBuffer(hData.e,Sizeof(hData.e),Stl);
  InfoMemo.Lines.AddStrings(Stl);
  Stl.Free;
end;

procedure TInfoEin.Save;
var i : integer;
    hData : InfoBlockType;
    Stl : TStringlist;
begin
  i:=InfoVz.ReadStr(GetInfoKey(AktPnr,AktDat));
  if i=0
    then
      begin
        if CheckZugriffT(202)=false then exit;
        InsertDatenSatz(fInfoblock,hData.KuNr,i);
        InfoVz.InsertStr(GetInfoKey(hData.KuNr,hData.Dat),i);
      end;
  Clear(hData,Sizeof(hData));
  hData.KuNr:=AktPnr;
  hData.Dat:=AktDat;
  Stl:=TStringlist.Create;
  Stl.AddStrings(InfoMemo.Lines);
  SetStlToBuffer(hData.e,Sizeof(hData.e),Stl);
  if CheckZugriffT(201)
    then SaveInfoblock(i,hData);
  Stl.Free;
end;

procedure TInfoEin.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1553:Info-Datensatz - Eingabe'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.JobKoordinate[NetJobNr],NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1554:Job ')+stri(NetJobNr);
end;

procedure TInfoEin.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosition(self,WFix.JobKoordinate[NetJobNr]);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TInfoEin.SaveButtonClick(Sender: TObject);
begin
  Save;
  Load;
end;

procedure TInfoEin.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  NetUnLock(fInfoblock,snr,NetJobNr);
  Close;
end;

procedure TInfoEin.Fertig(Sender: TObject);
begin
  if CheckZugriffT(201)
    then Save;
  NetUnlock(fInfoblock,snr,NetJobNr);
  Close;
end;

procedure TInfoEin.Run(Pnr:integer; Dat:TTag);
var PiSatz : KundenType;
begin
  AktPnr:=Pnr;
  AktDat:=Dat;
  LoadKunde(KundenNrVz.ReadInt(AktPnr),PiSatz);
  NameLabel.Caption:=gx('1555:Kunde: ')+Stri(AktPnr)+'  '+Strip(PiSatz.Firma)+gx('1556:  (Kürzel: ')+Strip(PiSatz.KKuerzel)+')';
  DatumLabel.Caption:=gx('1557:Datum : ')+DatumStri(AktDat);

  Clear(InfoDef,Sizeof(InfoDef));
  fSeek(fInfoDef,0);
  if fFilesize(fInfoDef)>0 then fRead(fInfoDef,InfoDef);
  snr:=InfoVz.ReadStr(GetInfoKey(AktPnr,AktDat));
  if NetLock(fInfoblock,snr,NetJobNr)=false
    then
      begin
        Close;
        exit;      // keine Korrektur möglich wegen Netzwerksperre
      end;


  MaxIn:=0;
  SetFeld(InfoMemo,-1,8);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=InfoMemo;
  StatusZeile.Panels.Items[1].Text:='';

  Load;
  Show;
end;

procedure TInfoEin.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if Sender=InfoMemo then exit;
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=SaveButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1;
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
  if AktIn>0
    then ActiveControl:=InArr[AktIn].Sender;
end;

procedure TInfoEin.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TInfoEin.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TInfoEin.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TInfoEin.DrButtonClick(Sender: TObject);
//var Sofortdruck : boolean;
    {procedure Einzelliste;
        var Drucker : TDru;
            KuSatz : KundenType;
            PiSatz : InfoBlockType;
            procedure Newkopf;
            begin
             with Drucker do
             begin
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand('Zeiterfassung - Tageszettel');
              PrintNewline;
              SetStyle(1,0,0);
              LoadInfoBlock(KundenNrVz.ReadInt(AktPnr),PiSatz);
              GetKunde(PiSatz.Kunr,KuSatz);
              PrintWord('PN '+Stri(AktPnr)+' '+Strip(KuSatz.Firma)+' '+
                        Strip(KuSatz.KKuerzel));
              PrintXYR(80,-1,'Datum : '+DatumStri(AktDat));
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
              SetSchrift(40,0,0,''); // wieder normal
              PrintNr:=8;
              PrintXY(1,-1,'Projekt');
              PrintXY(31,-1,'Kostenart');
              PrintXY(61,-1,'Stunden');
              PrintXY(71,-1,'Minuten');
              RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
              PrintNewline;
             end;
            end;
        begin
          Save;
          Load;
          Drucker:=TDru.Create;
          with Drucker do
            begin
              Reset(0);
              Titel:='Info-Datensatz';
              NewKopf;
              RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
              PrintNewline;
              PrintNewPage;
            end;
          if Sofortdruck
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;}
begin
  //SofortDruck:=false;
  //Einzelliste;
end;

procedure TInfoEin.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TInfoEin.ButtonMouseDown(Sender: TObject;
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

procedure TInfoEin.HelpButtonClick(Sender: TObject);
begin
  //HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TInfoEin.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1558:Info - Eingabe ')+DatumStri(AktDat));
end;

procedure TInfoEin.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
end;

end.
