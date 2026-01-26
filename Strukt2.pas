{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 08.06.2001
  Die Eingabe der Strukturen für Analysearten/Produkte.}

unit Strukt2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO, JvExStdCtrls, JvEdit, JvGroupBox, Data.DB, JvDataSource, dStruktur;

type
  TStrukturEingabe = class(TForm)
    Bezeichnung: TEdit;
    LabBez1: TLabel;
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Kennung: TEdit;
    Label13: TLabel;
    AutoAuswert: TCheckBox;
    Label2: TLabel;
    KontoInland: TEdit;
    Label1: TLabel;
    Label3: TLabel;
    KontoEuropa: TEdit;
    KontoAusland: TEdit;
    KeyLabel: TLabel;
    DruButton: TSpeedButton;
    srcStruktur: TJvDataSource;
    JvGroupBox1: TJvGroupBox;
    edKontoInland: TJvEdit;
    edKontoEgAusland: TJvEdit;
    edKontoSoAusland: TJvEdit;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode;
    procedure Encode;
    procedure Run(Nr:integer; NeuFlag:boolean);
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
    Merk  : StrukturType;
    MerkNeuflag : boolean;
    fStrukturData: TStrukturData;
  public
    { Public-Deklarationen }
    Data  : StrukturType;
  end;


implementation

uses Druck1, Funktion, InText;

{$R *.DFM}

procedure TStrukturEingabe.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TStrukturEingabe.Load(nr:integer);
begin
  fSeek(fStruktur,nr);
  fRead(fStruktur,Data);
  Decode;
end;

procedure TStrukturEingabe.Save(nr:integer);
begin
  if nr=0 then exit;
  if CheckZugriffT(17)=false then exit;
  Encode;
  fSeek(fStruktur,nr);
  fWrite(fStruktur,Data);

  fStrukturData.SpeicherStruktur(Data.Nummer,
                                 Strip(Data.Kennung),
                                 srcStruktur.Dataset.FieldByName('KontoInland').AsInteger,
                                 srcStruktur.Dataset.FieldByName('KontoEgAusland').AsInteger,
                                 srcStruktur.Dataset.FieldByName('KontoSoAusland').AsInteger,
                                 srcStruktur.Dataset.FieldByName('Angelegtam').AsDatetime,
                                 srcStruktur.Dataset.FieldByName('ID').AsInteger);
end;

procedure TStrukturEingabe.Decode;
begin
  Bezeichnung.Text:=Strip(Data.Kuerzel);
  KeyLabel.Caption:=Strip(Data.Kennung);
  Kennung.Text:=calls.GetStrukturString(Data);
  KontoInland.Text:=Stri(Data.KontoInland);
  KontoEuropa.Text:=Stri(Data.KontoEgAusland);
  KontoAusland.Text:=Stri(Data.KontoSoAusland);
  AutoAuswert.Checked:=Data.AutoAuswert=1;
end;

procedure TStrukturEingabe.Encode;
begin
  SetStrukturString(Kennung.Text,Data);
  Kennung.Text:=calls.GetStrukturString(Data);
  KeyLabel.Caption:=Strip(Data.Kennung);
  SetStr(Bezeichnung.Text,Data.Kuerzel,Sizeof(Data.Kuerzel));
  Data.KontoInland:=ValNr(KontoInland.Text);
  Data.KontoEgAusland:=ValNr(KontoEuropa.Text);
  Data.KontoSoAusland:=ValNr(KontoAusland.Text);
  Data.AutoAuswert:=0;
  if AutoAuswert.Checked then Data.AutoAuswert:=1;
end;

procedure TStrukturEingabe.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fStrukturData:= TStrukturData.Create(self);
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('3287:Struktur-Definition'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Struk2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('3288:Job ')+stri(NetJobNr);
end;

procedure TStrukturEingabe.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  if snr>0
    then NetUnLock(fStruktur,snr,NetJobNr);
  MerkScreenPosition(self,WFix.Struk2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TStrukturEingabe.SaveButtonClick(Sender: TObject);
begin
  Save(snr);
  fStrukturData.LadeStruktur_Nr_Kennung(Data.Nummer,
                                        Strip(Data.Kennung));

  if Merk.Kennung<>Data.Kennung
    then
      begin
        StrukturVz.DeleteStr(Merk.Kennung,snr);
        StrukturVz.InsertStr(Data.Kennung,snr);
        Merk.Kennung:=Data.Kennung;
      end;
end;

procedure TStrukturEingabe.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TStrukturEingabe.Fertig(Sender: TObject);
begin
  Encode;
  if (StrCmp(Merk,Data,SizeOf(Data))<>0)
  then
    begin
      if CheckZugriffT(17)
        then
          begin
            //Data.Aenderungsdat:=Now;   // neue Datum+Zeit merken
            SaveButtonClick(nil);
          end;
    end
    else
      fStrukturData.SpeicherStruktur(Data.Nummer,
                                     Strip(Data.Kennung),
                                     srcStruktur.Dataset.FieldByName('KontoInland').AsInteger,
                                     srcStruktur.Dataset.FieldByName('KontoEgAusland').AsInteger,
                                     srcStruktur.Dataset.FieldByName('KontoSoAusland').AsInteger,
                                     srcStruktur.Dataset.FieldByName('Angelegtam').AsDatetime,
                                     srcStruktur.Dataset.FieldByName('ID').AsInteger);
  Close;
end;

procedure TStrukturEingabe.Run(Nr:integer; NeuFlag:boolean);
begin
  MerkNeuFlag:=NeuFlag;
  snr:=Nr;
  if NetLock(fStruktur,snr,NetJobNr)=false
    then
      begin
        snr:=0;
        Close;
        exit;      // keine Korrektur möglich
      end;
  Load(snr);

  fStrukturData.LadeStruktur_Nr_Kennung(Data.Nummer,
                                        Strip(Data.Kennung));
  srcStruktur.DataSet := fStrukturData.qrStrukturEx;
  srcStruktur.DataSetEdit;

  MaxIn:=0;
  if (NeuFlag=false) or (Length(Strip(Data.Kennung))>0)
    then Kennung.ReadOnly:=true
    else Kennung.ReadOnly:=false;
  Kennung.Color:=clSilver;
  //SetFeld(Kennung     ,-1,1)
  SetFeld(Bezeichnung ,-1,0);
  SetFeld(KontoInland ,-1,3);
  SetFeld(KontoEuropa ,-1,3);
  SetFeld(KontoAusland ,-1,3);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  ActiveControl:=Bezeichnung;
  StatusZeile.Panels.Items[1].Text:='';
  StatusZeile.Panels.Items[0].Text:='in='+Stri(snr); //##

  Load(snr);
  Merk:=Data;
  Caption:=gx('3290:Struktur ')+calls.GetStrukturString(Data)+' '+Strip(Bezeichnung.Text);
  Show;
end;

procedure TStrukturEingabe.Checkinput(Sender: TObject; Control:integer);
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

procedure TStrukturEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TStrukturEingabe.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TStrukturEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TStrukturEingabe.DrButtonClick(Sender: TObject);
    procedure Einzelliste;
        var i,j,k : integer;
            st : string;
            Drucker : TDru;
            hSatz : StrukturType;
        begin
          Drucker:=TDru.Create();
          with Drucker do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('3291:Definition einer Struktur'));
              PrintXY(1,5,gx('3292:Struktur '));
              SetStyle(1,0,0);
              PrintWord(GetStrukturString(Data)+' '+Data.Kuerzel);
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
              //RahmenXY(1,PrintNr,80,PrintNr+30,1,0,0);  // je nach Größe einstellen
              SetSchrift(30,0,0,''); // verkleinert
              //PrintXYR(80,-1,'letzte Änderung : '+DateTimeToStr(Aenderungsdat));
              SetSchrift(40,0,0,''); // wieder normal
              PrintTab(1);
              PrintLine(gx('3293:Struktur         : ')+calls.GetStrukturString(Data));
              PrintLine(gx('3294:Interne Nummer   : ')+Stri(snr));
              PrintLine(gx('3295:Beschreibung     : ')+Strip(Data.Kuerzel));
              PrintWord(gx('3296:Kennung          : ')+Strip(Data.Kennung));
              PrintNewline;
              PrintLine(gx('3297:Konto Inland     : ')+Stri(Data.KontoInland));
              PrintLine(gx('3298:Konto Europa     : ')+Stri(Data.KontoEgAusland));
              PrintLine(gx('3299:Konto Ausland    : ')+Stri(Data.KontoSoAusland));
              if Data.AutoAuswert=1 then st:=gx('3300:ja') else st:=gx('3301:nein');
              PrintWord(gx('3302:Autom.Auswertung : ')+st);
              PrintNewline;
              PrintNewline;
              if Data.Stufe>1
                then
                  begin
                    PrintLine(gx('3303:Hierarchie:'));
                    st:=calls.GetStrukturString(Data);
                    for j:=1 to Data.Stufe do
                      begin
                        st:=calls.GetStrukturString(Data);
                        k:=0;
                        for i:=1 to Length(st) do
                          begin
                            if st[i]='.' then k:=k+1;
                            if k>=j then st[i]:=' '; // ausblenden
                          end;
                        st:=calls.GetStrukturKeyAusString(Strip(st));
                        calls.GetStruktur(st,hSatz);
                        PrintXY(7,-1,GetStrukturString(hSatz));
                        PrintXY(20,-1,Strip(hSatz.Kuerzel));
                        PrintNewline;
                      end;
                  end;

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

procedure TStrukturEingabe.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('3304:Struktur - Eingabe'));
end;

procedure TStrukturEingabe.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

end.
