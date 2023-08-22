{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 04.05.2001
  Kennwort abfragen in einem extra Formular}

unit Password;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls,
  Typen, Sonstig;

type
  TPasswort = class(TForm)
    Label1: TLabel;
    Edit1: TEdit;
    StartLogo: TLabel;
    VersLab: TLabel;
    LizenzFirmenBox: TGroupBox;
    LizenzFirmeneintrag: TLabel;
    LizLabel1: TLabel;
    LizLabel2: TLabel;
    Memo1: TMemo;
    OkButton: TButton;
    ErrButton: TButton;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Edit2: TEdit;
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure EditHigh(Sender: TObject);
    procedure EditLow(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure Memo1Click(Sender: TObject);
    procedure LizLabel2DblClick(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ErrButtonClick(Sender: TObject);
  private
    { Private-Deklarationen }
    MerkCodeWord : word;
    LegNr : integer;
    LegStr : string;
  public
    { Public-Deklarationen }
    LegitimAusgabe : integer;
    Zugriff : ZugriffType;
  end;

implementation

uses Calls,NetzIO;

{$R *.DFM}

procedure TPasswort.Checkinput(Sender: TObject; Control:integer);
begin
  case control of
     8  : begin
            if Sender=Edit1 then ActiveControl:=OkButton;
            if Sender=Edit2 then ActiveControl:=Edit1;
            if Sender=OkButton then ActiveControl:=Edit2;
          end;
     13 : begin
            if Sender=Edit1 then ActiveControl:=Edit2;
            if Sender=Edit2 then ActiveControl:=OkButton;
            if Sender=OkButton then Close;
          end;
    210 : begin Close; end;
    220 : begin Close; end;
  end;
end;

procedure TPasswort.MerkeKeyDown(Sender: TObject; var Key: Word;
                                 Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TPasswort.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(0,key);
end;

procedure TPasswort.EditHigh(Sender: TObject);
begin
  //if Sender=Edit1 then Edit1.Color:=clRed;
end;

procedure TPasswort.EditLow(Sender: TObject);
begin
  //if Sender=Edit1 then Edit1.Color:=clWindow;
  if Sender=Edit1 then LegNr:=ValNr(Edit1.Text);
  if Sender=Edit2 then LegStr:=Edit2.Text;

end;

procedure TPasswort.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var i,j : integer;
    jahr,m,t : word;
    r1,r2,r3 : real48;
    st : string;
    procedure HoleGeschlossenenZugriff(LegNr:integer; var Zugriff:ZugriffType);
    var sn : integer;
        fn : string;
        fs : TFilestream;
    begin
      fn:=NormDirVz+'PERSON.DES';  //##
      if FileExists(fn)
        then
          begin
            fs:=TFilestream.Create(fn,fmOpenRead or fmShareDenyNone);
            for sn:=1 to (fs.Size div Sizeof(Zugriff))-1 do
              begin
                fs.Position:=sn*Sizeof(Zugriff);
                fs.Read(Zugriff,Sizeof(Zugriff));
                EntschluesselnBuf(Zugriff,Sizeof(Zugriff));
                if Zugriff.Nummer=LegNr
                  then
                    begin
                      fs.Free;
                      exit; // mit korrekt belegtem Datensatz
                    end;
              end;
            fs.Free;
          end;
      Clear(Zugriff,Sizeof(Zugriff));
    end;
begin
  CanClose:=false;  //false im Echt-Betrieb, hier Legitimation einstellen.
  LegitimAusgabe:=0;  //entspricht der Legitimation, 0=nichts
  if Length(Edit1.Text)=0
    then
      begin
        CanClose:=true;
        i:=Vali(LizPrgNummer);
        if i=9999
          then
            begin
              //LegitimAusgabe:=-1;
              Clear(Zugriff,Sizeof(Zugriff));
              for j:=1 to ParamCount do if Ups(ParamStr(j))='/ISEB' then Zugriff.Nummer:=-1; //## alles
              for j:=1 to Sizeof(Zugriff.Erlaubt) do Zugriff.Erlaubt[j]:=255; // alles setzen
              clrflag(77,Zugriff.Erlaubt);                                    //Recht 77 ausschalten wg. positiver Rechtelogik
              SetStr('***',Zugriff.Kuerzel,Sizeof(Zugriff.Kuerzel));
            end;
        exit;
      end;

  LegNr:=ValNr(Edit1.Text);
  LegStr:=Strip(Edit2.Text);
  HoleGeschlossenenZugriff(LegNr,Zugriff);  // öffnet Datei und liest sequentiell durch
  st:=Strip(PassMuxs(Zugriff.Kennwort));
  if st=LegStr
    then
      begin
        CanClose:=true;
        LegitimAusgabe:=Zugriff.Nummer;
        exit;
      end;
  if (LegNr=0) and (MerkCodeWord>0)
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
        if Rights(st,5)=Rights(Edit2.Text,5)
          then
            begin
              CanClose:=true;
              LegitimAusgabe:=-1;
              Clear(Zugriff,Sizeof(Zugriff));
              Zugriff.Nummer:=-1;
              for j:=1 to Sizeof(Zugriff.Erlaubt) do Zugriff.Erlaubt[j]:=255; // alles setzen
              clrflag(77,Zugriff.Erlaubt);                                    //Recht 77 ausschalten wg. positiver Rechtelogik
              SetStr('*P*',Zugriff.Kuerzel,Sizeof(Zugriff.Kuerzel)); //##
              exit;
            end;
      end;
  Edit1.Text:='';
  Edit2.Text:='';
  ActiveControl:=Edit1;
end;

procedure TPasswort.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Visible:=false;
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  VersLab.Caption:=gx('2408:Version ')+LizVersion;
  LizenzFirmeneintrag.Caption:=gx('2409:Labor-Informationssystem für Chemische Analytik');
  LizLabel1.Caption:=gx('2410:Demo-Version')+#13+
                     'ISEB E. Suhling, Ritterhude';  //##
  if Length(LizEintrag1)>0
    then
      begin
        LizenzFirmeneintrag.Caption:=LizEintrag1;
        LizLabel1.Caption:=LizEintrag2+#13+LizEintrag3;
      end;
  {LizLabel1.Caption:='Programm-Nummer: '+strip(LizPrgNummer)
                     +#13+'Betriebs-Nummer: '+strip(LizBetriebNr);}
  LizLabel2.Caption:=gx('2411:Programm-Nummer: ')+strip(LizPrgNummer)+#13+
                     gx('2412:Erstell-Datum: ')+ErstellDatum;
  if (Sprachenarray^[0]<>'DE') and (Sprachenarray^[0]<>'')               {##}
    then Memo1.Text:='This program is protected by copyright.'+#13#10+
                     'The creation of copies is only permitted for data backup.'+#13#10+
                     'The copying of code is prohibited and can be prosecuted.'+#13#10+
                     'Please make sure that you only use a version '+
                     'that wears the licence note connected to your company.'; {##}

  MerkCodeWord:=0;   // zur L10-Bestimmung
  LegitimAusgabe:=0;
  Clear(Zugriff,Sizeof(Zugriff));
end;

procedure TPasswort.Memo1Click(Sender: TObject);
begin
  ActiveControl:=Edit1;
end;

procedure TPasswort.LizLabel2DblClick(Sender: TObject);
var h,m,s,ms : word;
begin
  if MerkCodeWord>0 then exit;
  DecodeTime(Time,h,m,s,ms);
  MerkCodeWord:=((s+ms) and $1FFF)+100;
  LizLabel2.Caption:=gx('2413:Programm-Nummer: ')+strip(LizPrgNummer)+#13+
                     //'Programm-Umfang: '+strip(Config)+#13+
                     gx('2414:Kontrollzahl: ')+Datum+'-'+Stri(MerkCodeWord);
end;

procedure TPasswort.OkButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TPasswort.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

procedure TPasswort.ErrButtonClick(Sender: TObject);
begin
  LegitimAusgabe:=-2;
  OnCloseQuery:=nil;
  Close;
end;

end.
