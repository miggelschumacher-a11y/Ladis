{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.11.2002
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 01.11.2011 Unterauftragnehmer ist Partnerlabor

unit Liefer2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  Typen, Calls,Sonstig,NetzIO;

type
  TLieferStamm = class(TForm)
    TabPage: TPageControl;
    TabAdresse: TTabSheet;
    Kuerzel: TEdit;
    LabBez1: TLabel;
    StatusZeile: TStatusBar;
    Name: TEdit;
    LabBez2: TLabel;
    HelpButton: TSpeedButton;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Strasse: TEdit;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Ort: TEdit;
    Telefon: TEdit;
    Telefax: TEdit;
    Zusatz: TEdit;
    Label7: TLabel;
    TabAbsender: TTabSheet;
    BankName: TEdit;
    Label9: TLabel;
    Label10: TLabel;
    KontoNr: TEdit;
    BLZ: TEdit;
    Label11: TLabel;
    Lastschrift: TCheckBox;
    Label8: TLabel;
    TabAnsprech: TTabSheet;
    AnsprechWahl: TListBox;
    Label12: TLabel;
    Ansprechbox: TGroupBox;
    Label13: TLabel;
    Label14: TLabel;
    AnAnredeBox: TComboBox;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    AnTitel: TEdit;
    AnVorname: TEdit;
    AnName: TEdit;
    AnTelefon: TEdit;
    AnTelefax: TEdit;
    AnHandy: TEdit;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    AnNotiz: TMemo;
    AnEmail: TEdit;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    AnBriefanredeBox: TComboBox;
    TabSonstiges: TTabSheet;
    Label24: TLabel;
    Label25: TLabel;
    BinKuLiNr: TEdit;
    CheckKatalog: TCheckBox;
    Label26: TLabel;
    Version: TEdit;
    CheckValoo: TCheckBox;
    CheckBrief: TCheckBox;
    CheckMail1: TCheckBox;
    CheckMail2: TCheckBox;
    Label27: TLabel;
    Mail1Dat: TEdit;
    Mail2Dat: TEdit;
    CheckNeu: TCheckBox;
    Bevel1: TBevel;
    Bevel2: TBevel;
    eMail: TEdit;
    Label6: TLabel;
    Label28: TLabel;
    Label29: TLabel;
    PLZ: TEdit;
    AuslandKZ: TEdit;
    Notiz: TMemo;
    Label30: TLabel;
    Bevel3: TBevel;
    TabLieferadresse: TTabSheet;
    PlzPostfach: TEdit;
    Label36: TLabel;
    Label37: TLabel;
    Postfach: TEdit;
    Label5: TLabel;
    IsdnNummern: TMemo;
    LieferBox: TGroupBox;
    LiZusatz: TEdit;
    Label31: TLabel;
    LiStrasse: TEdit;
    LiAusland: TEdit;
    LiOrt: TEdit;
    LiPlz: TEdit;
    Label34: TLabel;
    Label32: TLabel;
    Label33: TLabel;
    Label35: TLabel;
    Label48: TLabel;
    LiFirma: TEdit;
    RechnungBox: TGroupBox;
    Label38: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    Label41: TLabel;
    Label42: TLabel;
    Label43: TLabel;
    ReZusatz: TEdit;
    ReStrasse: TEdit;
    ReAusland: TEdit;
    ReOrt: TEdit;
    RePlz: TEdit;
    ReFirma: TEdit;
    TabBerichtsadresse: TTabSheet;
    GroupBox1: TGroupBox;
    Label45: TLabel;
    Label46: TLabel;
    Label47: TLabel;
    Label49: TLabel;
    Label50: TLabel;
    BeZusatz: TEdit;
    BeStrasse: TEdit;
    BeAusland: TEdit;
    BeOrt: TEdit;
    BePlz: TEdit;
    BeFirma: TEdit;
    Bevel5: TBevel;
    Label44: TLabel;
    Label51: TLabel;
    Label52: TLabel;
    Label53: TLabel;
    Sprache: TRadioGroup;
    SonderKz1: TComboBox;
    SonderKz2: TComboBox;
    Internet: TEdit;
    Label54: TLabel;
    MwstKz: TEdit;
    Label67: TLabel;
    SageDat: TEdit;
    CheckPartner: TCheckBox;                                                    //MD 01.11.2011
    procedure ZeigeAnsprech(lnr:integer);
    procedure MerkeAnsprech;
    procedure ZeigeAnsprechListe;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode(var Data:KundenType);
    procedure Encode(var Data:KundenType);
    procedure Run(LaNr:integer);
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
    procedure AnsprechWahlDblClick(Sender: TObject);
    procedure AnsprechExitClick(Sender: TObject);
    procedure AnsprechWahlEnter(Sender: TObject);
    procedure AnsprechWahlClick(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    LastAnsprech : integer;
    snr   : integer;  // als Such- und Blätter-Merker
    Merk  : KundenType;
  public
    { Public-Deklarationen }
    Data  : KundenType;
  end;


implementation

uses Druck1, Funktion;

{$R *.DFM}

procedure TLieferStamm.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TLieferStamm.ZeigeAnsprech(lnr:integer);
var Stl : TStringlist;
begin
  if lnr=0
    then
      begin
          AnsprechBox.Caption:='';
          AnAnredeBox.ItemIndex:=0;
          AnTitel.Text:='';
          AnVorname.Text:='';
          AnName.Text:='';
          AnTelefon.Text:='';
          AnTelefax.Text:='';
          AnHandy.Text:='';
          AnEmail.Text:='';
          AnBriefanredeBox.Text:='';
          AnNotiz.Lines.Clear;
      end
    else
      with Data.Ansprechpartner[lnr] do
        begin
          AnsprechBox.Caption:=gx('2141:Nr. ')+Stri(lnr);
          AnAnredeBox.ItemIndex:=0;
          if Ups(Strip(Anrede))=gx('2142:FRAU') then AnAnredeBox.ItemIndex:=1;
          AnTitel.Text:=Strip(Titel);
          AnVorname.Text:=Strip(Vorname);
          AnName.Text:=Strip(Name);
          AnTelefon.Text:=Strip(Telefon);
          AnTelefax.Text:=Strip(Telefax);
          AnHandy.Text:=Strip(Handy);
          AnEmail.Text:=Strip(Email);
          AnBriefanredeBox.Text:=Strip(Briefanrede);
          Stl:=TStringlist.Create;
          GetStlFromBuffer(Notiz,Sizeof(Notiz),Stl);
          AnNotiz.Lines.Clear;
          AnNotiz.Lines.AddStrings(Stl);
          Stl.Free;
        end;
  AnsprechWahl.ItemIndex:=lnr-1;
  LastAnsprech:=lnr;
end;

procedure TLieferStamm.MerkeAnsprech;
var Stl : TStringlist;
begin
  if LastAnsprech=0 then exit;
  with Data.Ansprechpartner[LastAnsprech] do
    begin
      SetStr(AnAnredeBox.Text,Anrede,sizeof(Anrede));
      SetStr(AnTitel.Text,Titel,Sizeof(Titel));
      SetStr(AnVorname.Text,Vorname,Sizeof(Vorname));
      SetStr(AnName.Text,Name,Sizeof(Name));
      SetStr(AnTelefon.Text,Telefon,Sizeof(Telefon));
      SetStr(AnTelefax.Text,Telefax,Sizeof(Telefax));
      SetStr(AnHandy.Text,Handy,Sizeof(Handy));
      SetStr(AnEmail.Text,Email,Sizeof(Email));
      if (Length(Strip(Name))>0) and
         (Length(AnBriefanredeBox.Text)=0)
          then AnBriefanredeBox.ItemIndex:=AnAnredeBox.ItemIndex;
      SetStr(AnBriefanredeBox.Text,Briefanrede,Sizeof(Briefanrede));
      Stl:=TStringlist.Create;
      Stl.AddStrings(AnNotiz.Lines);
      SetStlToBuffer(Notiz,Sizeof(Notiz),Stl);
      Stl.Free;
      ZeigeAnsprechListe;
    end;
end;

procedure TLieferStamm.ZeigeAnsprechListe;
var i,j : integer;
    st : string;
begin
  AnsprechWahl.Items.BeginUpdate;
  j:=AnsprechWahl.ItemIndex; if j<0 then j:=0;
  AnsprechWahl.Items.Clear;
  for i:=1 to 10 do
    with Data.Ansprechpartner[i] do
      begin
        st:='-         ';
        if Length(Strip(Name))>0
          then st:=Strip({Strip(Titel)+' '+}Strip(Vorname)+' '+Strip(Name));
        AnsprechWahl.Items.Add(st);
      end;
  AnsprechWahl.ItemIndex:=j;
  AnsprechWahl.Items.EndUpdate;
end;

procedure TLieferStamm.Load(nr:integer);
begin
  LoadLiefer(nr,Data);
  Decode(Data);
end;

procedure TLieferStamm.Save(nr:integer);
begin
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  if CheckZugriffT(32)=false then exit;
  Encode(Data);
  SaveLiefer(nr,Data);
end;

procedure TLieferStamm.Decode(var Data:KundenType);
var i : integer;
    Stl : TStringlist;
begin
  Kuerzel.Text:=Strip(Data.LKuerzel);
  Name.Text:=Strip(Data.Firma);
  Zusatz.Text:=Strip(Data.Zusatz1);
  Strasse.Text:=Strip(Data.LStrasse);
  Plz.Text:=Strip(Data.Plz);
  AuslandKz.Text:=Strip(Data.LandKz);
  Ort.Text:=Strip(Data.Ort);
  Telefon.Text:=Strip(Data.Telefon);
  Telefax.Text:=Strip(Data.Telefax);
  eMail.Text:=Strip(Data.eMail);
  PlzPostfach.Text:=Strip(Data.PostfachPlz);
  Postfach.Text:=Strip(Data.Postfach);
  BankName.Text:=Strip(Data.Bankname);
  KontoNr.Text:=Strip(Data.Konto);
  BLZ.Text:=Strip(Data.BLZ);
  Lastschrift.Checked:=Data.Formular<>0;
  LiFirma.Text:=Strip(Data.Lieferadresse.Firma);
  LiZusatz.Text:=Strip(Data.Lieferadresse.Zusatz);
  LiStrasse.Text:=Strip(Data.Lieferadresse.Strasse);
  LiPlz.Text:=Strip(Data.Lieferadresse.Plz);
  LiAusland.Text:=Strip(Data.Lieferadresse.LandKz);
  LiOrt.Text:=Strip(Data.Lieferadresse.Ort);
  ReFirma.Text:=Strip(Data.Rechnungadresse.Firma);
  ReZusatz.Text:=Strip(Data.Rechnungadresse.Zusatz);
  ReStrasse.Text:=Strip(Data.Rechnungadresse.Strasse);
  RePlz.Text:=Strip(Data.Rechnungadresse.Plz);
  ReAusland.Text:=Strip(Data.Rechnungadresse.LandKz);
  ReOrt.Text:=Strip(Data.Rechnungadresse.Ort);
  BeFirma.Text:=Strip(Data.Berichtadresse.Firma);
  BeZusatz.Text:=Strip(Data.Berichtadresse.Zusatz);
  BeStrasse.Text:=Strip(Data.Berichtadresse.Strasse);
  BePlz.Text:=Strip(Data.Berichtadresse.Plz);
  BeAusland.Text:=Strip(Data.Berichtadresse.LandKz);
  BeOrt.Text:=Strip(Data.Berichtadresse.Ort);

  CheckKatalog.Checked:=Data.Katalog>0;
  CheckValoo.Checked:=Data.Valoo>0;
  Version.Text:=Strip(Data.Version);
  CheckBrief.Checked:=Data.Brief>0;
  CheckNeu.Checked:=Data.PharmaFlag>0;
  CheckMail1.Checked:=Data.Mailing1>0;
  CheckMail2.Checked:=Data.Mailing2>0;
  SageDat.Text:=DatumStri(Data.LetztesAusgabeDatum);
  Mail1Dat.Text:=DatumStri(Data.MailDat1);
  Mail2Dat.Text:=DatumStri(Data.MailDat2);
  BinKuLiNr.Text:=Strip(Data.BinKuLiNr);
  Mwstkz.Text:=Stri(Data.MwstKz);
  SonderKz1.Text:=Stri(Data.SonderKz1);
  CheckPartner.checked := (Data.Partner = 1);                                   //MD 01.11.2011
  for i:=0 to SonderKz1.Items.Count-1 do
    if ValNr(SonderKz1.Items[i])=Data.SonderKz1
      then SonderKz1.Text:=SonderKz1.Items[i];
  SonderKz2.Text:=Stri(Data.SonderKz2);
  for i:=0 to SonderKz2.Items.Count-1 do
    if ValNr(SonderKz2.Items[i])=Data.SonderKz2
      then SonderKz2.Text:=SonderKz2.Items[i];
  if Data.Sprache<=1 then Sprache.ItemIndex:=Data.Sprache;
  Internet.Text:=Strip(Data.Internet);
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.ProbeneingangNotizen,Sizeof(Data.ProbeneingangNotizen),Stl);
  Notiz.Lines.Clear;
  Notiz.Lines.AddStrings(Stl);
  Stl.Free;
//MD 24.09.2012 Beginn

{  IsdnNummern.Lines.CLear;
  for i:=1 to 10 do
    if Length(Strip(Data.IsdnZugriff[i].IsdnNummer))>0
      then IsdnNummern.Lines.Add(Strip(Data.IsdnZugriff[i].IsdnNummer));
}
//MD 24.09.2012 Ende
  ZeigeAnsprechListe;
  LastAnsprech:=0;
  ZeigeAnsprech(1);
end;

procedure TLieferStamm.Encode(var Data:KundenType);
var {i,j : integer;}
//    st : string;
    Stl : TStringlist;
begin
  SetStr(Kuerzel.Text,Data.LKuerzel,Sizeof(Data.LKuerzel));
  SetStr(Name.Text,Data.Firma,Sizeof(Data.Firma));
  SetStr(Zusatz.Text,Data.Zusatz1,Sizeof(Data.Zusatz1));
  SetStr(Strasse.Text,Data.LStrasse,Sizeof(Data.LStrasse));
  SetStr(Plz.Text,Data.Plz,sizeof(Data.Plz));
  SetStr(AuslandKz.Text,Data.LandKz,Sizeof(Data.LandKz));
  SetStr(Ort.Text,Data.Ort,Sizeof(Data.Ort));
  SetStr(Telefon.Text,Data.Telefon,Sizeof(Data.Telefon));
  SetStr(Telefax.Text,Data.Telefax,Sizeof(Data.Telefax));
  SetStr(eMail.Text,Data.eMail,Sizeof(Data.eMail));
  SetStr(Internet.Text,Data.Internet,Sizeof(Data.Internet));
  SetStr(PlzPostfach.Text,Data.PostfachPlz,Sizeof(Data.PostfachPlz));
  SetStr(Postfach.Text,Data.Postfach,Sizeof(Data.Postfach));
  SetStr(LiFirma.Text,Data.Lieferadresse.Firma,Sizeof(Data.Lieferadresse.Firma));
  SetStr(LiZusatz.Text,Data.Lieferadresse.Zusatz,Sizeof(Data.Lieferadresse.Zusatz));
  SetStr(LiStrasse.Text,Data.Lieferadresse.Strasse,Sizeof(Data.Lieferadresse.Strasse));
  SetStr(LiPlz.Text,Data.Lieferadresse.Plz,Sizeof(Data.Lieferadresse.Plz));
  SetStr(LiAusland.Text,Data.Lieferadresse.LandKz,Sizeof(Data.Lieferadresse.LandKz));
  SetStr(LiOrt.Text,Data.Lieferadresse.Ort,Sizeof(Data.Lieferadresse.Ort));
  SetStr(ReFirma.Text,Data.Rechnungadresse.Firma,Sizeof(Data.Rechnungadresse.Firma));
  SetStr(ReZusatz.Text,Data.Rechnungadresse.Zusatz,Sizeof(Data.Rechnungadresse.Zusatz));
  SetStr(ReStrasse.Text,Data.Rechnungadresse.Strasse,Sizeof(Data.Rechnungadresse.Strasse));
  SetStr(RePlz.Text,Data.Rechnungadresse.Plz,Sizeof(Data.Rechnungadresse.Plz));
  SetStr(ReAusland.Text,Data.Rechnungadresse.LandKz,Sizeof(Data.Rechnungadresse.LandKz));
  SetStr(ReOrt.Text,Data.Rechnungadresse.Ort,Sizeof(Data.Rechnungadresse.Ort));
  SetStr(BeFirma.Text,Data.Berichtadresse.Firma,Sizeof(Data.Berichtadresse.Firma));
  SetStr(BeZusatz.Text,Data.Berichtadresse.Zusatz,Sizeof(Data.Berichtadresse.Zusatz));
  SetStr(BeStrasse.Text,Data.Berichtadresse.Strasse,Sizeof(Data.Berichtadresse.Strasse));
  SetStr(BePlz.Text,Data.Berichtadresse.Plz,Sizeof(Data.Berichtadresse.Plz));
  SetStr(BeAusland.Text,Data.Berichtadresse.LandKz,Sizeof(Data.Berichtadresse.LandKz));
  SetStr(BeOrt.Text,Data.Berichtadresse.Ort,Sizeof(Data.Berichtadresse.Ort));
  Stl:=TStringlist.Create;
  Stl.AddStrings(Notiz.Lines);
  SetStlToBuffer(Data.ProbeneingangNotizen,Sizeof(Data.ProbeneingangNotizen),Stl);
  Stl.Free;
//MD 24.09.2012 Beginn
{ j:=0;
  for i:=0 to IsdnNummern.Lines.Count-1 do
    begin
      st:=Strip(IsdnNummern.Lines[i]);
      if (Length(st)>0) and (j<10)
        then
          begin
            j:=j+1; SetStr(st,Data.IsdnZugriff[j],Sizeof(Data.IsdnZugriff[j]));
          end;
    end;
  for i:=j+1 to 10 do SetStr('',Data.IsdnZugriff[i],Sizeof(Data.IsdnZugriff[i]));
}
//MD 24.09.2012 Ende
  SetStr(BankName.Text,Data.BankName,sizeof(Data.BankName));
  SetStr(KontoNr.Text,Data.Konto,sizeof(Data.Konto));
  SetStr(BLZ.Text,Data.BLZ,sizeof(Data.BLZ));
  if Lastschrift.Checked then Data.Formular:=1 else Data.Formular:=0;
  Data.Kategorie_:=0;

  Data.Katalog:=0; if CheckKatalog.Checked then Data.Katalog:=1;
  Data.Valoo:=0; if CheckValoo.Checked then Data.Valoo:=1;
  Data.Brief:=0; if CheckBrief.Checked then Data.Brief:=1;
  Data.PharmaFlag:=0; if CheckNeu.Checked then Data.PharmaFlag:=1;
  Data.Mailing1:=0; if CheckMail1.Checked then Data.Mailing1:=1;
  Data.Mailing2:=0; if CheckMail2.Checked then Data.Mailing2:=1;
  SetStr(Version.Text,Data.Version,Sizeof(Data.Version));
  Data.LetztesAusgabeDatum:=DatumVali(SageDat.Text);
  Data.MailDat1:=DatumVali(Mail1Dat.Text);
  Data.MailDat2:=DatumVali(Mail2Dat.Text);
  //Data.BinKuLiNr:=ValNr(BinKuLiNr.Text);
  SetStr(BinKuLiNr.Text,Data.BinKuLiNr,Sizeof(Data.BinKuLiNr));
  Data.Mwstkz:=Vali(Mwstkz.Text);
  Data.SonderKz1:=ValNr(SonderKz1.Text);
  Data.SonderKz2:=ValNr(SonderKz2.Text);
  Data.Sprache:=Sprache.ItemIndex; if Data.Sprache>1 then Data.Sprache:=0;
//MD 01.11.2011 Beginn
  if CheckPartner.Checked
    then
      Data.Partner:= 1
    else
      Data.Partner:= 0;
//MD 01.11.2011 Ende

  MerkeAnsprech;
end;

procedure TLieferStamm.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('2144:Lieferanten - Eingabe'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Liefer2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('2145:Job ')+stri(NetJobNr);
  //trace('Mem='+Stri(AllocMemSize)+' belegt (Liefer2-#1)');
end;

procedure TLieferStamm.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  //trace('Mem='+Stri(AllocMemSize)+' belegt (Liefer2-#3)');
  MerkScreenPosition(self,WFix.Liefer2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  if snr=0
    then Action:=caHide    // nur Auswahl durchführen
    else Action:=caFree;
end;

procedure TLieferStamm.SaveButtonClick(Sender: TObject);
begin
  Save(snr);
end;

procedure TLieferStamm.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  if snr>0
    then NetUnLock(fLiefer,snr,NetJobNr);
  Close;
end;

procedure TLieferStamm.Fertig(Sender: TObject);
    function CheckSageAusgabenotwendig : boolean;
    begin
      Result:=true;
      if Data.Firma<>Merk.Firma then exit;
      if Data.Zusatz1<>Merk.Zusatz1 then exit;
      if Data.Plz  <>Merk.Plz   then exit;
      if Data.Ort  <>Merk.Ort   then exit;
      if Data.Postfach<>Merk.Postfach then exit;
      if Data.PostfachPlz<>Merk.PostfachPlz then exit;
      if Data.Telefon<>Merk.Telefon then exit;
      if Data.Telefax<>Merk.Telefax then exit;
      if Data.eMail<>Merk.eMail then exit;
      if Data.LKuerzel<>Merk.LKuerzel then exit;
      if Data.LStrasse<>Merk.LStrasse then exit;
      if Data.UmstIdAltern<>Merk.UmstIdAltern then exit;
      if Data.Zusatz2<>Merk.Zusatz2 then exit;
      if Data.Konto<>Merk.Konto then exit;
      if Data.BLZ<>Merk.BLZ then exit;
      if Data.Bankname<>Merk.Bankname then exit;
      if Data.Mwstkz<>Merk.Mwstkz then exit;
      Result:=false;
    end;
begin
  Encode(Data);
  if snr>0
  then
  if (StrCmp(Merk,Data,SizeOf(Data))<>0) and CheckZugriff(32)
    then
      begin
        Data.Aenderungsdat:=Now;   // neue Datum+Zeit merken
        if CheckSageAusgabenotwendig
          then Data.LetztesAusgabeDatum:=0;
        SaveLiefer(snr,Data);     // aktuelle Lohnart abspeichern
        NetUnlock(fLiefer,snr,NetJobNr);
        if Merk.LKuerzel<>Data.LKuerzel
          then
            begin
              if Length(Strip(Merk.LKuerzel))>0
                then LieferSuVz.DeleteStr(Merk.LKuerzel,snr);
              if Length(Strip(Data.LKuerzel))>0
                then LieferSuVz.InsertStr(Data.LKuerzel,snr);
            end;
        //DrButtonClick(Sender);
      end
    else NetUnlock(fLiefer,snr,NetJobNr);
  Close;
end;

procedure TLieferStamm.Run(LaNr:integer);
begin
  if LaNr=0
    then snr:=0       // im Daten-Auswahlfeld für Suchfunktionen
    else
      begin
        snr:=LieferNrVz.ReadInt(LaNr);
        if NetLock(fLiefer,snr,NetJobNr)=false
          then
            begin
              Close;
              exit;      // keine Korrektur möglich
            end;
      end;
  SonderKz1.Items.Clear;
  SonderKz1.Items.Add(gx('2146:0=normal'));
  SonderKz1.Items.Add(gx('2147:1=k.B. statt n.n.'));

  SonderKz2.Items.Clear;
  SonderKz2.Items.Add(gx('2148:0=normal'));
  SonderKz2.Items.Add(gx('2149:1=ohne Bewertung'));
  SonderKz2.Items.Add(gx('2150:2=Alternativ-Ergebnis'));

  MaxIn:=0;
  SetFeld(Kuerzel ,-1,0);
  SetFeld(Name    ,-1,0);
  SetFeld(Zusatz  ,0,0);
  SetFeld(Strasse ,0,0);
  SetFeld(Plz     ,0,3);
  SetFeld(Ort     ,0,0);
  SetFeld(Telefon ,0,0);
  SetFeld(Telefax ,0,0);
  SetFeld(eMail   ,0,0);
  SetFeld(PlzPostfach ,0,0);
  SetFeld(Postfach    ,0,0);
  SetFeld(Internet,0,0);
  SetFeld(Notiz,0,8);          // eingefügt 28.10.06
  SetFeld(AnsprechWahl,1,9);
  SetFeld(AnAnredeBox ,1,0);
  SetFeld(AnTitel  ,1,0);
  SetFeld(AnName   ,1,0);
  SetFeld(AnVorname,1,0);
  SetFeld(AnTelefon,1,0);
  SetFeld(AnTelefax,1,0);
  SetFeld(AnHandy  ,1,0);
  SetFeld(AnBriefanredeBox,1,0);
  SetFeld(AnEmail  ,1,0);
  SetFeld(AnsprechWahl,1,9);

  SetFeld(BankName   ,2,0);
  SetFeld(KontoNr    ,2,0);
  SetFeld(BLZ        ,2,0);
  SetFeld(Lastschrift,2,9);
  SetFeld(IsdnNummern,2,8);

  SetFeld(CheckKatalog,3,9);
  SetFeld(Version,3,0);
  SetFeld(CheckValoo  ,3,9);
  SetFeld(CheckBrief  ,3,9);
  SetFeld(CheckNeu    ,3,9);
  SetFeld(CheckMail1  ,3,9);
  SetFeld(CheckMail2  ,3,9);
  SetFeld(SageDat     ,3,0);
  SetFeld(Mail1Dat    ,3,0);
  SetFeld(Mail2Dat    ,3,0);
  SetFeld(BinKuLiNr  ,3,0);
  SetFeld(Mwstkz     ,3,3);
  SetFeld(SonderKz1  ,3,3);
  SetFeld(SonderKz2  ,3,3);

  SetFeld(LiFirma  ,4,0);
  SetFeld(LiZusatz ,4,0);
  SetFeld(LiStrasse,4,0);
  SetFeld(LiPlz    ,4,3);
  SetFeld(LiOrt    ,4,0);
  SetFeld(ReFirma  ,4,0);
  SetFeld(ReZusatz ,4,0);
  SetFeld(ReStrasse,4,0);
  SetFeld(RePlz    ,4,3);
  SetFeld(ReOrt    ,4,0);
  SetFeld(BeFirma  ,5,0);
  SetFeld(BeZusatz ,5,0);
  SetFeld(BeStrasse,5,0);
  SetFeld(BePlz    ,5,3);
  SetFeld(BeOrt    ,5,0);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  TabPage.ActivePage:=TabAdresse;
  ActiveControl:=Kuerzel;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  if snr=0
  then Caption:=gx('2151:Eingabe von Lieferanten-Auswahlfeldern')
  else Caption:=gx('2152:Eingabe/Korrektur des Lieferanten ')+Stri(Data.Nummer)+' '+
                  Strip(Kuerzel.Text);
  if snr>0
    then Show;  // Anzeigen und Eingeben, falls echte Eingabe
end;

procedure TLieferStamm.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=AnsprechWahl then begin ActiveControl:=AnName; exit; end;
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
  if InArr[AktIn].PageIndex>=0
    then TabPage.ActivePageIndex:=InArr[AktIn].PageIndex;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TLieferStamm.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TLieferStamm.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TLieferStamm.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TLieferStamm.DrButtonClick(Sender: TObject);
var control : integer;
    Sofortdruck : boolean;
    procedure Einzelliste;
        var Drucker : TDru;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          with Drucker,Data do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('2153:Lieferanten - Stammsatz'));
              PrintWord(gx('2154:Lieferant ')+Stri(Nummer)+' ');
              SetStyle(1,0,0);
              PrintWord(Strip(LKuerzel));
              SetStyle(-1,0,0);
              PrintNewline;
              PrintNewline;
//            RahmenXY(1,PrintNr,80,PrintNr+30,1,0,0);  // je nach Größe einstellen
              SetSchrift(30,0,0,''); // verkleinert
              PrintXYR(80,-1,gx('2155:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
              SetSchrift(40,0,0,''); // wieder normal
              PrintTab(1);
              PrintLine(gx('2156:Lieferantennummer  : ')+Stri(Nummer));
              PrintLine(gx('2157:Kuerzel            : ')+Strip(LKuerzel));
              PrintLine(gx('2158:Name               : ')+Strip(Firma));
              PrintLine(gx('2159:Zusatz             : ')+Strip(Zusatz1));
              PrintLine(gx('2160:Straße             : ')+Strip(LStrasse));
              PrintLine(gx('2161:PLZ Ort            : ')+Strip(Ort));
              PrintLine(gx('2162:Telefon            : ')+Strip(Telefon));
              PrintLine(gx('2163:Telefax            : ')+Strip(Telefax));
              PrintNewline;
              RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
              PrintNewPage;
            end;
          if Sofortdruck
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;
begin
  SofortDruck:=true;
  if Sender=OkButton
    then
      begin
        WinClr(gx('2164:Datensatz dokumentieren'));
        WinSet(gx('2165:Dieser Datensatz sollte nun zur Dokumentation'));
        WinSet(gx('2166:ausgedruckt werden. Klicken Sie auf OK, um den'));
        WinSet(gx('2167:soeben eingegebenen Datensatz auf dem Standarddrucker'));
        WinSet(gx('2168:auszugeben.'));
        WinShowIcon(2,3,control);
        if control<>0 then exit;
      end;
  Einzelliste;
end;

procedure TLieferStamm.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TLieferStamm.ButtonMouseDown(Sender: TObject;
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

procedure TLieferStamm.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('2169:Zweite Seite vom Hilfesystem'));
end;

procedure TLieferStamm.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('2170:Lieferanten - Eingabe'));
end;

procedure TLieferStamm.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TLieferStamm.AnsprechWahlDblClick(Sender: TObject);
begin
  if AnsprechWahl.ItemIndex+1 in [1..10] then ActiveControl:=AnName;
end;

procedure TLieferStamm.AnsprechExitClick(Sender: TObject);
var i : integer;
begin
  i:=AnsprechWahl.ItemIndex+1;
  if (i<1) or (i>10) then exit;
  ZeigeAnsprech(i);
end;

procedure TLieferStamm.AnsprechWahlEnter(Sender: TObject);
begin
  MerkeAnsprech;
  ZeigeAnsprechListe;
end;

procedure TLieferStamm.AnsprechWahlClick(Sender: TObject);
begin
  MerkeAnsprech;
  AnsprechExitClick(Sender);
end;

{s. d. g.}
end.
