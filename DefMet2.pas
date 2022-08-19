{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 08.06.2001
  Die Eingabe der Analysenarten für Standardzugriffe.}


//Histaorie:
//MD 15.02.2012 "Druckbutton" wieder aktiviert
//MD 14.01.2013 Listbox für "Methode verwendet in" eingeführt

unit DefMet2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO, dMethode, Data.DB, JvDataSource, Vcl.DBCtrls;

type
  TDefMethodenEingabe = class(TForm)
    Bezeichnung: TEdit;
    LabBez1: TLabel;
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Methode: TEdit;
    Label13: TLabel;
    acc: TCheckBox;
    Label2: TLabel;
    VerfahrenD: TEdit;
    VerfahrenE: TEdit;
    Label3: TLabel;
    Fixiert: TLabel;
    DrButton: TSpeedButton;
    lVerwendetin: TLabel;
    mVerwendetin: TMemo;
    srcMethode: TJvDataSource;
    DBMemo1: TDBMemo;
    DBMemo2: TDBMemo;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode;
    procedure Encode;
    procedure Run(Nr:integer; NeuFlag:boolean);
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
    procedure GetAnalyseartfuerMethode(Met: Integer; var Stl:Tstringlist);
    procedure DBMemo1Change(Sender: TObject);
    procedure DBMemo1Enter(Sender: TObject);
  private
    NetJobNr: Byte;
    MaxIn: Integer;
    InArr: InArrType;
    MerkHint: TNotifyEvent;
    snr: Integer;
    Merk: MethodeType;
    MerkNeuflag: Boolean;
    fMethodeData: TMethodeData;
    procedure SaveEx;
  public
    Data: MethodeType;
  end;


implementation

uses Druck1, Funktion, InText;

{$R *.DFM}

{
*********************************************************************************************************************************************************************************************************************************************** TDefMethodenEingabe ************************************************************************************************************************************************************************************************************************************************
}
procedure TDefMethodenEingabe.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;

  if(srcMethode.DataSet.State in [dsInsert,dsEdit])
  then srcMethode.DataSet.Cancel;
end;

procedure TDefMethodenEingabe.Checkinput(Sender: TObject; Control:integer);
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

procedure TDefMethodenEingabe.DBMemo1Change(Sender: TObject);
begin
  if TDBMemo(Sender).Focused
  and (Length(TDBMemo(Sender).Text) >= TDBMemo(Sender).MaxLength)
  then LadisMessage(Format('Maximale Textlänge von %d erreicht!',[TDBMemo(Sender).MaxLength]));
end;

procedure TDefMethodenEingabe.DBMemo1Enter(Sender: TObject);
begin
  if (Length(TDBMemo(Sender).Text) >= TDBMemo(Sender).MaxLength)
  then LadisMessage(Format('Maximale Textlänge von %d erreicht!',[TDBMemo(Sender).MaxLength]));
end;

procedure TDefMethodenEingabe.Decode;
var Stl:Tstringlist;
begin
  Stl:=TStringlist.Create;                                                      //MD 14.01.2013
  Bezeichnung.Text:=Strip(Data.Bezeichnung);
  Methode.Text:=Strip(Data.Methode);
  VerfahrenD.Text:=Strip(Data.VerfahrenD);
  VerfahrenE.Text:=Strip(Data.VerfahrenE);
  acc.Checked:=Data.AccNac=1;
  Fixiert.Visible:=Data.fixiert=1;
  Fixiert.Caption:=gx('1319:Methode kann nicht mehr geändert werden');
  GetAnalyseartfuerMethode(Data.Nummer, Stl);                                   //MD 14.01.2013
  mVerwendetin.Lines.Clear;                                                     //MD 14.01.2013
  mVerwendetin.Lines.AddStrings(Stl);                                           //MD 14.01.2013
  Stl.Free;                                                                     //MD 14.01.2013
end;

procedure TDefMethodenEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TDefMethodenEingabe.DrButtonClick(Sender: TObject);
    procedure Einzelliste;
        var st : string;
            Drucker : TDru;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          with Drucker,Data do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('1324:Definition einer Methode'));
              PrintXY(1,5,gx('1325:Methode Nr. ')+Stri(snr)+' ');
              SetStyle(1,0,0);
              PrintWord(Bezeichnung);
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
//            RahmenXY(1,PrintNr,80,PrintNr+30,1,0,0);  // je nach Größe einstellen
              SetSchrift(30,0,0,''); // verkleinert
              PrintXYR(80,-1,gx('1326:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
              SetSchrift(40,0,0,''); // wieder normal
              PrintTab(1);
              PrintLine(gx('1327:Nummer        : ')+Stri(snr));
              PrintLine(gx('1328:Bezeichnung   : ')+Strip(Bezeichnung));
              PrintWord(gx('1329:Methode       : ')+Strip(Methode));
              PrintNewline;
              PrintLine(gx('1330:Verfahren     : '));
              PrintLine(Strip(VerfahrenD));
              PrintLine(Strip(VerfahrenE));
              if Data.AccNac=1
                then st:=gx('1331:ja, ist für bestimmte Produkte akkredetiert')
                else st:=gx('1332:nein, ist für kein Produkt akkredetiert');

              PrintWord(gx('1333:akkredetiert  : ')+st);
              RahmenXY(1,7,80,PrintNr,1,0,0);   // Rahmen um den Datenblock
              PrintNewline;
              PrintNewPage;
            end;
          Drucker.Preview;
          Drucker.Free;
        end;
begin
  Einzelliste;
end;

procedure TDefMethodenEingabe.Encode;
begin
  SetStr(Bezeichnung.Text,Data.Bezeichnung,Sizeof(Data.Bezeichnung));
  SetStr(Methode.Text,Data.Methode,Sizeof(Data.Methode));
  Data.AccNac:=0;
  if acc.Checked then Data.AccNac:=1;
  SetStr(VerfahrenD.Text,Data.VerfahrenD,Sizeof(Data.VerfahrenD));
  SetStr(VerfahrenE.Text,Data.VerfahrenE,Sizeof(Data.VerfahrenE));
end;

procedure TDefMethodenEingabe.Fertig(Sender: TObject);
begin
  Encode;
  if (StrCmp(Merk,Data,SizeOf(Data))<>0)
    then
      begin
        if CheckZugriff(52)
          then
            begin
              Data.Aenderungsdat:=Now;   // neue Datum+Zeit merken
              SaveButtonClick(nil);
            end
          else
            begin
              ZurInfo(gx('1322:Zum Speichern dieser Methode haben Sie keine Berechtigung.'));
            end;
      end;

  SaveEx;
  Close;
end;

procedure TDefMethodenEingabe.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1334:Methoden - Eingabe'));
end;

procedure TDefMethodenEingabe.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TDefMethodenEingabe.GetAnalyseartfuerMethode(Met: Integer; var Stl:Tstringlist);
var Analyse: AnalyseType;
    ParaFix: ParaFixType;
    sn, nr, I, j, LastfixListNr: Integer;
    found: Boolean;
    st: aString;
    fsx: Tfilestream;
begin
  //Überschrift
  Stl.Add(gx('1056:Oberbegriff')+#9+#9+gx('5505:Analyseart')+' '+gx('5689:Deakt.')+'  '+'FL'+' '+gx('5690:ParaName'));
  AnalyseVz.Firstint(nr,sn,found);
  LastFixListNr:= 0;
  while found do
    begin
      LoadAnalyseart(sn,Analyse);
      for I := 1 to Analyse.AnzahlWerte do
        begin
          if analyse.Teil[I].MethodeNr = met
            then
              begin
                stl.Add(analyse.Oberbegriff+#9+Stri(analyse.Nummer)+'   '+stri(analyse.Deaktiviert)+'       '+'0'+'   '+Strip(Analyse.Teil[I].BezeichnungD));
              end;
          if analyse.Teil[I].AltMethodeNr = met
            then
              begin
                st:= analyse.Oberbegriff+#9+Stri(analyse.Nummer)+'   '+stri(analyse.Deaktiviert)+'       '+'0'+'   '+Strip(Analyse.Teil[I].BezeichnungD);
                if stl.IndexOf(st) = -1 then stl.Add(st);
              end;
          if analyse.Teil[i].FixListeNr > 0
            then
              begin
                if Assigned(fsx) and (Analyse.Teil[I].FixListeNr<>LastFixListNr)
                  then FreeAndNil(fsx);
                if fsx=nil
                  then
                    begin
                      calls.OpenParaFix(Analyse.Teil[I].FixListeNr,fsx);
                      LastFixListNr:=Analyse.Teil[I].FixListeNr;
                    end;
                    for j:=1 to (fsx.Size div Sizeof(ParaFix))-1 do
                      begin
                        fsx.Position:=j*Sizeof(ParaFix);
                        fsx.Read(ParaFix,Sizeof(ParaFix));
                        if Parafix.Methode = Met
                          then
                            begin
                              st:= analyse.Oberbegriff+#9+Stri(analyse.Nummer)+'   '+stri(analyse.Deaktiviert)+'       '+Stri(Analyse.Teil[I].FixListeNr)+'  '+Strip(paraFix.TextD);
                              if stl.IndexOf(st) = -1 then stl.Add(st);
                            end;
                        if Parafix.AltMethodeNr = Met
                          then
                            begin
                              st:= analyse.Oberbegriff+#9+Stri(analyse.Nummer)+'   '+stri(analyse.Deaktiviert)+'       '+Stri(Analyse.Teil[I].FixListeNr)+'  '+Strip(paraFix.TextD);
                              if stl.IndexOf(st) = -1 then stl.Add(st);
                            end;
                      end;
              end;
        end;
        AnalyseVz.NextInt(nr,sn,found);
    end;
//Stl.Sort;
end;

procedure TDefMethodenEingabe.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  if snr>0
    then NetUnLock(fMethode,snr,NetJobNr);
  MerkScreenPosition(self,WFix.JobKoordinate[NetJobNr]);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TDefMethodenEingabe.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fMethodeData:= TMethodeData.Create(Self);
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1320:Methoden-Definition'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.JobKoordinate[NetJobNr],NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1321:Job ')+stri(NetJobNr);

end;

procedure TDefMethodenEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TDefMethodenEingabe.Load(Nr:integer);
begin
  fSeek(fMethode,nr);
  fRead(fMethode,Data);
  Decode;
  fMethodeData.SetDatasource(Data.Nummer,srcMethode);
end;

procedure TDefMethodenEingabe.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TDefMethodenEingabe.Run(Nr:integer; NeuFlag:boolean);
begin
  MerkNeuFlag:=NeuFlag;
  snr:=MethodeNrVz.ReadInt(Nr);
  if NetLock(fMethode,snr,NetJobNr)=false
    then
      begin
        snr:=0;
        Close;
        exit;      // keine Korrektur möglich
      end;

  MaxIn:=0;
  SetFeld(Bezeichnung ,-1,0);
  SetFeld(Methode     ,-1,0);
  SetFeld(VerfahrenD  ,-1,0);
  SetFeld(VerfahrenE  ,-1,0);
  SetFeld(acc         ,-1,0);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=Bezeichnung;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  Caption:=gx('1323:Eingabe/Korrektur der Methode ')+Stri(Nr)+' '+
           Strip(Bezeichnung.Text);
  Show;
end;

procedure TDefMethodenEingabe.Save(Nr:integer);
begin
  if nr=0 then exit;
  if CheckZugriffT(52)=false then exit;
  Encode;
  fSeek(fMethode,nr);
  fWrite(fMethode,Data);
  SaveEx;
end;

procedure TDefMethodenEingabe.SaveButtonClick(Sender: TObject);
begin
  Save(snr);
  if Merk.Bezeichnung<>Data.Bezeichnung
    then
      begin
        MethodeSuVz.DeleteStr(Merk.Bezeichnung,snr);
        MethodeSuVz.InsertStr(Data.Bezeichnung,snr);
      end;
end;

procedure TDefMethodenEingabe.SaveEx;
begin
  if(srcMethode.DataSet.State in [dsInsert,dsEdit])
  then begin
    srcMethode.DataSet['Nummer'] := Data.Nummer;
    srcMethode.DataSet['Bezeichnung'] := Strip(Data.Bezeichnung);
    srcMethode.DataSet.Post;
  end;
end;

procedure TDefMethodenEingabe.SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

//MD 15.02.2012 Beginn
//MD 15.02.2012 Ende

//MD 14.01.2013 Beginn
//MD 14.01.2013 Ende

{s.d.g.}
end.

