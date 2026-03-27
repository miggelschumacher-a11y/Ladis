{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.11.2002
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 06.09.2011 Das Länderkennzeichen muss bei jeden Kunden gefüllt sein
//MD 07.09.2011 Erkennung eines neu angelegten Kunden für das automatische Setzen des MwStKz bei deutschen Kunden
//MD 18.10.2011 Unterauftragsnehmer
//MD 16.08.2012 Neue eMail-Adressen- Felder für AB und RG
//MD 06.09.2012 Eine Дnderung der neuen eMail-Adressen- Felder sollen nicht zu einer FiBu- übergabe führen
//MD 20.09.2012 Neue Rechte für Felder im Kundenstamm
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen dafür Infofeld
//KAF 27.05.2015 Added fields (CreateUser, CreateDate, UpdateUser, UpdateDate) to KundenType: who and when created or updated.
//ES 20.06.2016 Data.FibuKuNr

unit Kunden2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,dAnalyse,
  Typen, Calls,Sonstig, NetzIO, DateUtils, Vcl.CheckLst, JvExExtCtrls, JvRadioGroup, uKundeEx, Data.DB, JvDataSource,
  Vcl.DBCtrls, JvDBCheckBox, JvExtComponent, JvPanel, JvExStdCtrls, JvCombobox, JvDBCombobox, JvComponentBase, JvDataProvider,
  JvContextProvider, Data.Win.ADODB, JvMemoryDataset, Datasnap.DBClient, uChangeLogKunde, uChangeLogManager, JvDBControls, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, JvButton, JvCtrls, Datasnap.Provider, JvExComCtrls, JvStatusBar;

type
  TKundenStamm = class(TForm)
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
    TabPage: TPageControl;
    TabAdresse: TTabSheet;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label6: TLabel;
    Label28: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Bevel3: TBevel;
    Label36: TLabel;
    Label37: TLabel;
    Label63: TLabel;
    lABeMail: TLabel;
    Strasse: TEdit;
    Ort: TEdit;
    Telefon: TEdit;
    Telefax: TEdit;
    Zusatz1: TEdit;
    eMail: TEdit;
    PLZ: TEdit;
    HauptNotiz: TMemo;
    PlzPostfach: TEdit;
    Postfach: TEdit;
    Internet: TEdit;
    LandKz: TEdit;
    Land: TComboBox;
    Zusatz2: TEdit;
    tABeMail: TEdit;
    TabAnsprech: TTabSheet;
    Label12: TLabel;
    Label13: TLabel;
    AnsprechWahl: TListBox;
    Ansprechbox: TGroupBox;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    AnAnredeBox: TComboBox;
    AnTitel: TEdit;
    AnVorname: TEdit;
    AnName: TEdit;
    AnTelefon: TEdit;
    AnTelefax: TEdit;
    AnHandy: TEdit;
    AnNotiz: TMemo;
    AnEmail: TEdit;
    AnBriefanredeBox: TComboBox;
    TabAbsender: TTabSheet;
    Label9: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label5: TLabel;
    Bevel5: TBevel;
    BankName: TEdit;
    KontoNr: TEdit;
    BLZ: TEdit;
    Lastschrift: TCheckBox;
    IsdnNummern: TMemo;
    TabSonstiges: TTabSheet;
    Label24: TLabel;
    Label25: TLabel;
    Label26: TLabel;
    Label27: TLabel;
    Bevel1: TBevel;
    Bevel2: TBevel;
    Label51: TLabel;
    Label52: TLabel;
    Label53: TLabel;
    Label64: TLabel;
    Label67: TLabel;
    Label76: TLabel;
    BinKuLiNr: TEdit;
    CheckKatalog: TCheckBox;
    Version: TEdit;
    CheckValoo: TCheckBox;
    CheckBrief: TCheckBox;
    CheckMail1: TCheckBox;
    CheckMail2: TCheckBox;
    Mail1Dat: TEdit;
    Mail2Dat: TEdit;
    CheckPharma: TCheckBox;
    Sprache: TRadioGroup;
    SonderKz1: TComboBox;
    SonderKz2: TComboBox;
    SperrFlag: TCheckBox;
    Deaktiviert: TCheckBox;
    PollenInfoDatum: TEdit;
    CheckPbstempeln: TCheckBox;
    VorlaeufigKz: TCheckBox;
    SageDat: TEdit;
    KeinAi: TCheckBox;
    ProbLagerZeit: TEdit;
    TabLieferadresse: TTabSheet;
    LieferBox: TGroupBox;
    Label31: TLabel;
    Label34: TLabel;
    Label32: TLabel;
    Label33: TLabel;
    Label35: TLabel;
    Label48: TLabel;
    LiZusatz: TEdit;
    LiStrasse: TEdit;
    LiAusland: TEdit;
    LiOrt: TEdit;
    LiPlz: TEdit;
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
    Label61: TLabel;
    Label65: TLabel;
    GroupBox1: TGroupBox;
    Label45: TLabel;
    Label46: TLabel;
    Label47: TLabel;
    Label49: TLabel;
    Label50: TLabel;
    Label44: TLabel;
    BeZusatz: TEdit;
    BeStrasse: TEdit;
    BeAusland: TEdit;
    BeOrt: TEdit;
    BePlz: TEdit;
    BeFirma: TEdit;
    PruefberichtNotizen: TMemo;
    BerichtPdfEmail: TMemo;
    PbPdfStattPi: TCheckBox;
    TabNotiz: TTabSheet;
    Label62: TLabel;
    Label69: TLabel;
    ProbeneingangNotizen: TMemo;
    VereinbarungNotizen2: TMemo;
    TabFaktu: TTabSheet;
    Label54: TLabel;
    Label55: TLabel;
    Label56: TLabel;
    Label57: TLabel;
    Label58: TLabel;
    Label59: TLabel;
    Label60: TLabel;
    Label66: TLabel;
    Label68: TLabel;
    Label70: TLabel;
    lRGeMail: TLabel;
    PreisKategorie: TEdit;
    Rabatt: TEdit;
    MwstKz: TCheckBox;
    SkontoTage: TEdit;
    SkontoProzent: TEdit;
    NettoTage: TEdit;
    UstIdNr: TEdit;
    FaktuNotizen: TMemo;
    UstIdNrAltern: TEdit;
    Vermittler: TEdit;
    FaktuNotizen2: TMemo;
    tRGeMail: TEdit;
    TabUAuf: TTabSheet;
    Label72: TLabel;
    Label73: TLabel;
    Label74: TLabel;
    Label75: TLabel;
    ComboBox1: TComboBox;
    ComboBox2: TComboBox;
    ComboBox3: TComboBox;
    ComboBox4: TComboBox;
    ComboBox5: TComboBox;
    ComboBox6: TComboBox;
    ComboBox7: TComboBox;
    ComboBox8: TComboBox;
    ComboBox9: TComboBox;
    ComboBox10: TComboBox;
    ComboBox11: TComboBox;
    ComboBox12: TComboBox;
    ComboBox13: TComboBox;
    ComboBox14: TComboBox;
    ComboBox15: TComboBox;
    ComboBox16: TComboBox;
    ComboBox17: TComboBox;
    ComboBox18: TComboBox;
    ComboBox19: TComboBox;
    ComboBox20: TComboBox;
    InfoExtraKostenPB: TCheckBox;
    txtWerWann: TEdit;
    InterCompany1: TCheckBox;
    gbBenutzerDatum: TGroupBox;
    lblErfassKuerzel: TLabel;
    lblUpdateKuerzel: TLabel;
    ErfassKuerzel: TEdit;
    ErfassKuerzelUpdate: TEdit;                                                 //MD 03.12.2013
    lblCheckEUVAT: TLabel;
    Label71: TLabel;
    FibuKuNr: TEdit;
    chkGedruckPBNotig: TCheckBox;
    cmbRechnungszeit: TComboBox;
    Label77: TLabel;
    chbSprache: TCheckListBox;
    Label79: TLabel;
    chbRechnungUSD: TCheckBox;
    chbEinXML: TCheckBox;
    chbPB_perFTP: TCheckBox;
    Label80: TLabel;
    txtFTP: TEdit;
    chbAutoXML: TCheckBox;
    chbHeristo: TCheckBox;
    chbExportExcel: TCheckBox;
    chbEigeneParameter: TCheckBox;
    chbKeineGedruckteRg: TCheckBox;
    grpFixparaPreis: TJvRadioGroup;
    chbAutoUnterschriftPB: TJvDBCheckBox;
    srcKunde: TJvDataSource;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    chbWirkstoff: TJvDBCheckBox;
    JvDBCheckBox2: TJvDBCheckBox;
    chbAnalysenameInPbDateiname: TJvDBCheckBox;
    chbProbenbezeichnungInPbName: TCheckBox;
    cmbCsvExport: TJvDBComboBox;
    Label78: TLabel;
    JvContextProvider1: TJvContextProvider;
    cmbReportRequest: TJvDBComboBox;
    Label81: TLabel;
    JvDBCheckBox4: TJvDBCheckBox;
    cmbHoneytrace: TJvDBComboBox;
    Label82: TLabel;
    qrCmp: TADOQuery;
    srcCmp: TJvDataSource;
    TabSheet1: TTabSheet;
    JvPanel3: TJvPanel;
    pnAI: TJvPanel;
    pnAnalysen: TJvPanel;
    JvDBNavigator1: TJvDBNavigator;
    pnProbe: TJvPanel;
    Label83: TLabel;
    JvPanel4: TJvPanel;
    JvImgBtn1: TJvImgBtn;
    JvPanel5: TJvPanel;
    JvPanel6: TJvPanel;
    JvDBNavigator2: TJvDBNavigator;
    JvPanel7: TJvPanel;
    Label84: TLabel;
    srcAnalysenAI: TJvDataSource;
    srcAnalysenWeglassen: TJvDataSource;
    grdAnalyseAI: TJvDBUltimGrid;
    grdAnalyseWeglassen: TJvDBUltimGrid;
    JvImgBtn2: TJvImgBtn;
    cdsAnalyseAI: TClientDataSet;
    cdsAnalysenWeglassen: TClientDataSet;
    provAnalyseAI: TDataSetProvider;
    stbAnalyseAI: TJvStatusBar;
    provAnalysenWeglassen: TDataSetProvider;
    stbAnalysenWeglassen: TJvStatusBar;
    DBCheckBox1: TDBCheckBox;
//MD 16.08.2012 Ende
//MD 18.10.2011 Ende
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
    procedure ButtonMouseDown(Sender: TObject;Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure AnsprechWahlDblClick(Sender: TObject);
    procedure AnsprechExitClick(Sender: TObject);
    procedure AnsprechWahlEnter(Sender: TObject);
    procedure AnsprechWahlClick(Sender: TObject);
    procedure LandExit(Sender: TObject);
    procedure InfoExtraKostenPBClick(Sender: TObject);
    procedure Benutzer(Data : KundenType);
    procedure PreisKategorieChange(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure rdgPbDateinameClick(Sender: TObject);
    procedure JvDBCheckBox2Changing(Sender: TObject; var Allow: Boolean);
    procedure KeinAiEnter(Sender: TObject);
    procedure KeinAiClick(Sender: TObject);
    procedure JvImgBtn1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure JvImgBtn2Click(Sender: TObject);
    procedure cdsAnalyseAIAfterOpen(DataSet: TDataSet);
    procedure cdsAnalysenWeglassenAfterOpen(DataSet: TDataSet);
    procedure FormShow(Sender: TObject);
    procedure grdAnalyseAIDblClick(Sender: TObject);
    procedure grdAnalyseWeglassenDblClick(Sender: TObject);

  private
    type
      TPbDateiname = ( NichtsAuswaehlen, AnalysenameInPbDateiname, ProbenbezeichnungInPbPDF);
    { Private-Deklarationen }
    // MS 21.01.2021
    var
      fKundeEx : TKundeEx;
      NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
      MaxIn : integer;  // Zдhler für Eingabe-Felder
      InArr : InArrType;
      MerkHint : TNotifyEvent;
      NeuKunde : boolean;
      LastAnsprech : integer;
      snr   : integer;  // als Such- und Blдtter-Merker
      Merk  : KundenType;
      Laenderliste : TStringlist;
      Eingabe : array[1..10000-9988] of byte;
      SWerEingabe : String;
      fKeinAiOrg: Boolean;
      fChangeLogKunde: IChangeLog;
      fAnalyseDaten: TAnalyseDaten;
      fWegAnalysenList: TStringList;
    // MS 21.01.2021
    procedure FuelleWegAnalysenCmp(aList: TStringlist);
    function WegAnalysenChanged():Boolean;
    procedure OnNewRecord(aDataset: TDataset);
    procedure DoRadioGroupPbDateiname(aInit:Boolean = true);
    procedure SendHoneytraceMessage();
    procedure DoKundeDB();
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    { Public-Deklarationen }
    Data  : KundenType;
    property AnalyseDaten: TAnalyseDaten read fAnalyseDaten;
  end;


implementation

uses Druck1, Funktion, uException, uExport, uHoneytrace, uHoneytraceManager, dChangeLog, Variants, uEMail, uKundeManager;

{$R *.DFM}

procedure TKundenStamm.SendHoneytraceMessage;
var
  mMessage: TMessage;
begin
// Erstmal nicht versenden
exit;
  FillChar(mMessage, Sizeof(mMessage),0);
  mMessage.Msg := cCheckHoneytrace;
  mMessage.wParam := Integer(THoneytraceMessage.Create(THoneytraceModus(srcKunde.Dataset.FieldByName('Honeytrace').AsInteger),
                                                       true, // Force
                                                       Data.Nummer));
  MessageAllForms(mMessage, [] (*aExcludeForms*) );
end;

procedure TKundenStamm.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
  //trace('maxin='+stri(maxin)); ca. bis 74
end;




procedure TKundenStamm.ZeigeAnsprech(lnr:integer);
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
          AnsprechBox.Caption:=gx('1734:Nr. ')+Stri(lnr);
          AnAnredeBox.ItemIndex:=0;
          if Ups(Strip(Anrede))=gx('1735:FRAU') then AnAnredeBox.ItemIndex:=1;
          AnTitel.Text:=Strip(Titel);
          AnVorname.Text:=Strip(Vorname);
          AnName.Text:=Strip(Name);
          AnTelefon.Text:=Strip(Telefon);
          AnTelefax.Text:=Strip(Telefax);
          AnHandy.Text:=Strip(Handy);
          AnEmail.Text:=Strip(Email);
          AnBriefanredeBox.Text:=Strip(Briefanrede);
          Stl:=TStringlist.Create;
          try
            GetStlFromBuffer(Notiz,Sizeof(Notiz),Stl);
            AnNotiz.Lines.Clear;
            AnNotiz.Lines.AddStrings(Stl);
          finally
            Stl.Free;
          end;
        end;
  AnsprechWahl.ItemIndex:=lnr-1;
  LastAnsprech:=lnr;
end;

procedure TKundenStamm.MerkeAnsprech;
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
      try
        Stl.AddStrings(AnNotiz.Lines);
        SetStlToBuffer(Notiz,Sizeof(Notiz),Stl);
      finally
        Stl.Free;
      end;
      ZeigeAnsprechListe;
    end;
end;

procedure TKundenStamm.ZeigeAnsprechListe;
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

procedure TKundenStamm.Load(nr:integer);
begin
  LoadKunde(nr,Data);
  Decode(Data);
end;

procedure TKundenStamm.Save(nr:integer);
begin
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  if CheckZugriffT(22)=false then exit;
  Encode(Data);
  SaveKunde(nr,Data);
  Benutzer(Data); //KAF 27.05.2015
  DoKundeDB();
  SendHoneytraceMessage();
end;

procedure TKundenStamm.Decode(var Data:KundenType);
var i : integer;
    Stl : TStringlist;
begin

  Benutzer(Data); //KAF 27.05.2015
  Kuerzel.Text:=Strip(Data.KKuerzel);
  Name.Text:=Strip(Data.Firma);
  // MS:25.02.2019
  chbEinXML.Checked := Data.EinXML;
  chbAutoXML.Checked := Data.AutoXML;
  chbExportExcel.Checked := Data.ExportToExcel;
  chbEigeneParameter.Checked := Data.EigeneParameter;
  chbPB_perFTP.Checked := Data.PB_PerFTP;
  chbHeristo.Checked := Data.Heristo;
  Zusatz1.Text:=Strip(Data.Zusatz1);
  Zusatz2.Text:=Strip(Data.Zusatz2);
  Strasse.Text:=Strip(Data.KStrasse);
  Plz.Text:=Strip(Data.Plz);
  Land.Text:=Strip(landausLandKz(Data.Landkz, true));                                 //MD 03.12.2013
  {if Length(Strip(Data.Land))=0          für feste Liste und nur-Liste-mцglich
    then Land.ItemIndex:=0
    else SuchIndexOfBoxStr(Land,Strip(Data.Land));}
  chbProbenbezeichnungInPbName.Checked := Data.Probenbezeichnung1_In_PB_PDF;
  LandKz.Text:=Strip(Data.LandKz);
  Ort.Text:=Strip(Data.Ort);
  Telefon.Text:=Strip(Data.Telefon);
  Telefax.Text:=Strip(Data.Telefax);
  eMail.Text:=Strip(Data.eMail);
  tABeMail.Text:=Strip(Data.ABeMail);                                           //MD 16.08.2012
  tRGeMail.Text:=Strip(Data.RGeMail);                                           //MD 16.08.2012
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
  LiAusland.Text:=Strip(Data.LiLand);
  LiOrt.Text:=Strip(Data.Lieferadresse.Ort);
  ReFirma.Text:=Strip(Data.Rechnungadresse.Firma);
  ReZusatz.Text:=Strip(Data.Rechnungadresse.Zusatz);
  ReStrasse.Text:=Strip(Data.Rechnungadresse.Strasse);
  RePlz.Text:=Strip(Data.Rechnungadresse.Plz);
  ReAusland.Text:=Strip(Data.RgLand);
  ReOrt.Text:=Strip(Data.Rechnungadresse.Ort);
  BeFirma.Text:=Strip(Data.Berichtadresse.Firma);
  BeZusatz.Text:=Strip(Data.Berichtadresse.Zusatz);
  BeStrasse.Text:=Strip(Data.Berichtadresse.Strasse);
  BePlz.Text:=Strip(Data.Berichtadresse.Plz);
  BeAusland.Text:=Strip(Data.BeLand);
  BeOrt.Text:=Strip(Data.Berichtadresse.Ort);

  CheckKatalog.Checked:=Data.Katalog>0;
  CheckValoo.Checked:=Data.Valoo>0;
  Version.Text:=Strip(Data.Version);
  FibuKuNr.Text:=Stri(Data.FibuKuNr);
  if Data.PollenInfoDatum>0
    then PollenInfoDatum.Text:=DatumStri(Data.PollenInfoDatum);
  CheckBrief.Checked:=Data.Brief>0;
  CheckPharma.Checked:=Data.PharmaFlag>0;
  CheckPbStempeln.Checked:=Data.PbStempeln>0;
  KeinAI.Checked:=Data.KeinAi>0;
  CheckMail1.Checked:=Data.Mailing1>0;
  CheckMail2.Checked:=Data.Mailing2>0;
  SageDat.Text:=DatumStri(Data.LetztesAusgabeDatum);
  Mail1Dat.Text:=DatumStri(Data.MailDat1);
  Mail2Dat.Text:=DatumStri(Data.MailDat2);
  BinKuLiNr.Text:=Strip(Data.BinKuLiNr);
  if Data.PreisKategorie=0 then Data.PreisKategorie:=1; // Standard setzen ab 10.07.06
  PreisKategorie.Text:=Stri(Data.PreisKategorie);
  // MS 17.12.2020
  grpFixparaPreis.ItemIndex := Data.FixParaPreisNr - 1;
  // MS 14.01.2021
  chbKeineGedruckteRg.Checked := Data.KeineGedruckteRg;
  Vermittler.Text:=Stri(Data.Vermittler);
  // MS 13.03.2018 Beginn
//  if (Data.RechnungUSD > 0) and (data.RabattProzent_Neu = 0)
//    then
//      begin
//        Rabatt.Text:=Stri(Data.RechnungUSD);
//      end
//    else

      begin
        if data.RabattProzent_Neu <> 0 then Rabatt.Text:= Strr(Data.RabattProzent_Neu)
                                       Else Rabatt.Text:= Strr(0.00);
      end;
      (*
  if (Data.RabattProzent_alt > 0) and (data.RabattProzent_Neu = 0)
    then
      begin
        Rabatt.Text:=Stri(Data.RabattProzent_alt);
      end
    else
      begin
        if data.RabattProzent_Neu <> 0 then Rabatt.Text:= Strr(Data.RabattProzent_Neu)
                                       Else Rabatt.Text:= Strr(0.00);
      end;
      *)
  // MS 13.03.2018 Ende

  chbRechnungUSD.Checked := (Data.RechnungUSD = 1);
  SkontoTage.Text:=Stri(Data.SkontoTage);
  SkontoProzent.Text:=Stri(Data.SkontoProzent);
  NettoTage.Text:=Stri(Data.NettoTage);
  Sperrflag.Checked:=Data.Sperrflag=1;
  VorlaeufigKz.Checked:=Data.Sperrflag=2;
  Deaktiviert.Checked:=Data.Deaktiviert=1;
  MwstKz.Checked:=Data.MwstKz=1;
  Intercompany1.Checked:=Data.InterCompanyKz=1;  // 13.12.2013
  SonderKz1.Text:=Stri(Data.SonderKz1);
  for i:=0 to SonderKz1.Items.Count-1 do
    if ValNr(SonderKz1.Items[i])=Data.SonderKz1
      then SonderKz1.Text:=SonderKz1.Items[i];
  SonderKz2.Text:=Stri(Data.SonderKz2);
  for i:=0 to SonderKz2.Items.Count-1 do
    if ValNr(SonderKz2.Items[i])=Data.SonderKz2
      then SonderKz2.Text:=SonderKz2.Items[i];
  if Data.Sprache<=1 then Sprache.ItemIndex:=Data.Sprache;
  // MS 15.03.2018 Beginn
  chbSprache.Checked[Integer(TSprache.Deutsch)] := istSpracheGesetzt(Data.PBSprache, TSprache.Deutsch);
  chbSprache.Checked[Integer(TSprache.Englisch)] := istSpracheGesetzt(Data.PBSprache, TSprache.Englisch);
  // MS 15.03.2018 Ende
  UstIdNr.Text:=Strip(Data.UmstId);
  UstIdNrAltern.Text:=Strip(Data.UmstIdAltern);
  Internet.Text:=Strip(Data.Internet);
  Stl:=TStringlist.Create;
  try
    GetStlFromBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
    HauptNotiz.Lines.Clear;
    HauptNotiz.Lines.AddStrings(Stl);
    GetStlFromBuffer(Data.FaktuNotizen,Sizeof(Data.FaktuNotizen),Stl);
    FaktuNotizen.Lines.Clear;
    FaktuNotizen.Lines.AddStrings(Stl);
    GetStlFromBuffer(Data.FaktuNotizen2,Sizeof(Data.FaktuNotizen2),Stl);
    FaktuNotizen2.Lines.Clear;
    FaktuNotizen2.Lines.AddStrings(Stl);
    GetStlFromBuffer(Data.PaNotizen,Sizeof(Data.PaNotizen),Stl);
    VereinbarungNotizen2.Lines.Clear;
    VereinbarungNotizen2.Lines.AddStrings(Stl);
    GetStlFromBuffer(Data.ProbeneingangNotizen,Sizeof(Data.ProbeneingangNotizen),Stl);
    ProbeneingangNotizen.Lines.Clear;
    ProbeneingangNotizen.Lines.AddStrings(Stl);
    GetStlFromBuffer(Data.PruefberichtNotizen,Sizeof(Data.PruefberichtNotizen),Stl);
    PruefberichtNotizen.Lines.Clear;
    PruefberichtNotizen.Lines.AddStrings(Stl);
    GetStlFromBuffer(Data.BerichtPdfEmail,Sizeof(Data.BerichtPdfEmail),Stl);
    BerichtPdfEmail.Lines.Clear;
    BerichtPdfEmail.Lines.AddStrings(Stl);
  finally
    Stl.Free;
  end;
  PbPdfStattPi.Checked:=Data.PbPdfStattPi=1;
  IsdnNummern.Lines.CLear;
  txtFTP.Text:=strip(Data.FTPVerz);                                             //MD 11.09.2013
  txtWerWann.Text:= Strip(Data.KundeInformiert);                                //MD 04.12.2013
  if Length(txtWerWann.Text) > 2  then InfoExtraKostenPB.Checked:= True         //MD 04.12.2013
                                  else InfoExtraKostenPB.Checked:= False;       //MD 04.12.2013

//MD 24.09.2012 Beginn

{  for i:=1 to 10 do
    if Length(Strip(Data.IsdnZugriff[i].IsdnNummer))>0
      then IsdnNummern.Lines.Add(Strip(Data.IsdnZugriff[i].IsdnNummer));
}
//MD 24.09.2012 Ende
  ZeigeAnsprechListe;
  LastAnsprech:=0;
  ZeigeAnsprech(1);
//MD 18.10.2011 beginn
  Stl:=TStringList.Create;
  Calls.GetAnaLyseArtStl(Stl);
  Stl.Sort;
  Combobox1.Items.clear;
  Combobox1.Items.Add('');
  Combobox1.Items.AddStrings(Stl);
  Combobox3.Items.clear;
  Combobox3.Items.Add('');
  Combobox3.Items.AddStrings(Stl);
  Combobox5.Items.clear;
  Combobox5.Items.Add('');
  Combobox5.Items.AddStrings(Stl);
  Combobox7.Items.clear;
  Combobox7.Items.Add('');
  Combobox7.Items.AddStrings(Stl);
  Combobox9.Items.clear;
  Combobox9.Items.Add('');
  Combobox9.Items.AddStrings(Stl);
  Combobox12.Items.clear;
  Combobox12.Items.Add('');
  Combobox12.Items.AddStrings(Stl);
  Combobox14.Items.clear;
  Combobox14.Items.Add('');
  Combobox14.Items.AddStrings(Stl);
  Combobox16.Items.clear;
  Combobox16.Items.Add('');
  Combobox16.Items.AddStrings(Stl);
  Combobox18.Items.clear;
  Combobox18.Items.Add('');
  Combobox18.Items.AddStrings(Stl);
  Combobox20.Items.clear;
  Combobox20.Items.Add('');
  Combobox20.Items.AddStrings(Stl);
  Stl.Clear;
  Stl:=TStringList.Create;
  Calls.GetUauftrNehmerStl(Stl);
  Stl.Sort;
  Combobox2.Items.clear;
  Combobox2.Items.Add('');
  Combobox2.Items.AddStrings(Stl);
  Combobox4.Items.clear;
  Combobox4.Items.Add('');
  Combobox4.Items.AddStrings(Stl);
  Combobox6.Items.clear;
  Combobox6.Items.Add('');
  Combobox6.Items.AddStrings(Stl);
  Combobox8.Items.clear;
  Combobox8.Items.Add('');
  Combobox8.Items.AddStrings(Stl);
  Combobox10.Items.clear;
  Combobox10.Items.Add('');
  Combobox10.Items.AddStrings(Stl);
  Combobox11.Items.clear;
  Combobox11.Items.Add('');
  Combobox11.Items.AddStrings(Stl);
  Combobox13.Items.clear;
  Combobox13.Items.Add('');
  Combobox13.Items.AddStrings(Stl);
  Combobox15.Items.clear;
  Combobox15.Items.Add('');
  Combobox15.Items.AddStrings(Stl);
  Combobox17.Items.clear;
  Combobox17.Items.Add('');
  Combobox17.Items.AddStrings(Stl);
  Combobox19.Items.clear;
  Combobox19.Items.Add('');
  Combobox19.Items.AddStrings(Stl);
  Stl.Clear;
  if data.AnaUnterAuftr[1].ANummer > 0 then Combobox1.text:= strip(stri(data.AnaUnterAuftr[1].ANummer)) else combobox1.Text:='';
  if data.AnaUnterAuftr[2].ANummer > 0 then Combobox3.text:= Strip(stri(data.AnaUnterAuftr[2].ANummer)) else combobox3.Text:='';
  if data.AnaUnterAuftr[3].ANummer > 0 then Combobox5.text:= Strip(stri(data.AnaUnterAuftr[3].ANummer)) else combobox5.Text:='';
  if data.AnaUnterAuftr[4].ANummer > 0 then Combobox7.text:= Strip(stri(data.AnaUnterAuftr[4].ANummer)) else combobox7.Text:='';
  if data.AnaUnterAuftr[5].ANummer > 0 then Combobox9.text:= Strip(stri(data.AnaUnterAuftr[5].ANummer)) else combobox9.Text:='';
  if data.AnaUnterAuftr[6].ANummer > 0 then Combobox12.text:= Strip(stri(data.AnaUnterAuftr[6].ANummer)) else combobox12.Text:='';
  if data.AnaUnterAuftr[7].ANummer > 0 then Combobox14.text:= Strip(stri(data.AnaUnterAuftr[7].ANummer)) else combobox14.Text:='';
  if data.AnaUnterAuftr[8].ANummer > 0 then Combobox16.text:= Strip(stri(data.AnaUnterAuftr[8].ANummer)) else combobox16.Text:='';
  if data.AnaUnterAuftr[9].ANummer > 0 then Combobox18.text:= Strip(stri(data.AnaUnterAuftr[9].ANummer)) else combobox18.Text:='';
  if data.AnaUnterAuftr[10].ANummer > 0 then Combobox20.text:= Strip(stri(data.AnaUnterAuftr[10].ANummer)) else combobox20.Text:='';
  if data.AnaUnterAuftr[1].LNummer > 0 then Combobox2.text:= Strip(stri(data.AnaUnterAuftr[1].LNummer)) else combobox2.Text:='';
  if data.AnaUnterAuftr[2].LNummer > 0 then Combobox4.text:= Strip(stri(data.AnaUnterAuftr[2].LNummer)) else combobox4.Text:='';
  if data.AnaUnterAuftr[3].LNummer > 0 then Combobox6.text:= Strip(stri(data.AnaUnterAuftr[3].LNummer)) else combobox6.Text:='';
  if data.AnaUnterAuftr[4].LNummer > 0 then Combobox8.text:= Strip(stri(data.AnaUnterAuftr[4].LNummer)) else combobox8.Text:='';
  if data.AnaUnterAuftr[5].LNummer > 0 then Combobox10.text:= Strip(stri(data.AnaUnterAuftr[5].LNummer)) else combobox10.Text:='';
  if data.AnaUnterAuftr[6].LNummer > 0 then Combobox11.text:= Strip(stri(data.AnaUnterAuftr[6].LNummer)) else combobox11.Text:='';
  if data.AnaUnterAuftr[7].LNummer > 0 then Combobox13.text:= Strip(stri(data.AnaUnterAuftr[7].LNummer)) else combobox13.Text:='';
  if data.AnaUnterAuftr[8].LNummer > 0 then Combobox15.text:= Strip(stri(data.AnaUnterAuftr[8].LNummer)) else combobox15.Text:='';
  if data.AnaUnterAuftr[9].LNummer > 0 then Combobox17.text:= Strip(stri(data.AnaUnterAuftr[9].LNummer)) else combobox17.Text:='';
  if data.AnaUnterAuftr[10].LNummer > 0 then Combobox19.text:= Strip(stri(data.AnaUnterAuftr[10].LNummer)) else combobox19.Text:='';
//MD 18.10.2011 Ende
//MD 01.12.2011 Beginn
  ProbLagerZeit.Text:= Stri(Data.ProbLagerZeit);
//MD 01.12.2011 Ende

  //
  //XF 20.01.2016 Beginn
  // Kein VAT und EU Länder...
  if (length(trim(Data.UmstId))=0) and
     isEULand(Strip(Data.LandKz)) and
     (AnsiUpperCase(Trim(Data.LandKz))<>'DE') and
     (AnsiUpperCase(Trim(Data.LandKz))<>'UK') and
     (AnsiUpperCase(Trim(Data.LandKz))<>'GB') then
    lblCheckEUVAT.Visible := true
  else
    lblCheckEUVAT.Visible := false;
  //XF 20.01.2016 Ende
  //
  //XF 23.01.2017 Beginn
  cmbRechnungszeit.ItemIndex := 0;
  if ((Data.RechZeit_u_koPBn = 1)
  or (Data.RechZeit_u_koPBn = 6))
  then cmbRechnungszeit.ItemIndex := 1;

  if ((Data.RechZeit_u_koPBn = 2)
  or (Data.RechZeit_u_koPBn = 7))
  then cmbRechnungszeit.ItemIndex := 2;
  //
  chkGedruckPBNotig.Checked := (Data.RechZeit_u_koPBn > 4);
  //XF 23.01.2017 Ende
end;

procedure TKundenStamm.Encode(var Data:KundenType);
var
    Stl : TStringlist;
    st : string;
    Y, M, D : integer;
    CurrDate : TTag;
    MitSatz : ZugriffType;
begin

  Y:=YearOf(Now);
  M:=MonthOf(Now);
  D:=DayOf(Now);

  CurrDate:=DatumGeti(D,M,Y);

  {
  if Data.CreateUser = 0 then
  begin
    Data.CreateUser:=Zugriff.Nummer;
    Data.CreateDate:=CurrDate;
  end;
  }
  //else
  begin
    Data.UpdateUser:=Zugriff.Nummer;
    Data.UpdateDate:=CurrDate;
  end;

  Benutzer(Data); //KAF 27.05.2015

  // MS 14.03.2018 Beginn
  // Vorbelegen der Sprachen für die Prüfberichte.
  // Mindestens eine muss ausgewählt sein.
  Data.PBSprache := 0;
  if chbSprache.Checked[Integer(TSprache.Deutsch)] then
    Data.PBSprache := (Data.PBSprache or cSprachenBitMasks[TSprache.Deutsch]);
  if chbSprache.Checked[Integer(TSprache.Englisch)] then
    Data.PBSprache := (Data.PBSprache or cSprachenBitMasks[TSprache.Englisch]);

  if Data.PBSprache = 0 then
    raise Exception.Create('Speichern abgebrochen!'+#13#10+'Keine Sprache für Prüfbericht ausgewählt!');
  // MS 14.03.2018 Ende

  // MS:25.02.2019
  Data.EinXML := chbEinXML.Checked;
  Data.AutoXML := chbAutoXML.Checked;
  Data.Probenbezeichnung1_In_PB_PDF := chbProbenbezeichnungInPbName.Checked;
  Data.ExportToExcel := chbExportExcel.Checked;
  Data.EigeneParameter := chbEigeneParameter.Checked;
  Data.PB_PerFTP := chbPB_perFTP.Checked;
  Data.Heristo := chbHeristo.Checked;
  SetStr(Kuerzel.Text,Data.KKuerzel,Sizeof(Data.KKuerzel));
  SetStr(Name.Text,Data.Firma,Sizeof(Data.Firma));
  SetStr(Zusatz1.Text,Data.Zusatz1,Sizeof(Data.Zusatz1));
  SetStr(Zusatz2.Text,Data.Zusatz2,Sizeof(Data.Zusatz2));
  SetStr(Strasse.Text,Data.KStrasse,Sizeof(Data.KStrasse));
  SetStr(Plz.Text,Data.Plz,sizeof(Data.Plz));
  //SetStr(Land.Text,Data.Land,Sizeof(Data.Land));                              //MD 03.12.2013
  SetStr(LandKz.Text,Data.LandKz,Sizeof(Data.LandKz));
  SetStr(Ort.Text,Data.Ort,Sizeof(Data.Ort));
  SetStr(Telefon.Text,Data.Telefon,Sizeof(Data.Telefon));
  SetStr(Telefax.Text,Data.Telefax,Sizeof(Data.Telefax));
  SetStr(eMail.Text,Data.eMail,Sizeof(Data.eMail));
  SetStr(tABeMail.Text,Data.ABeMail,Sizeof(Data.ABeMail));                      //MD 16.08.2012
  SetStr(Internet.Text,Data.Internet,Sizeof(Data.Internet));
  SetStr(PlzPostfach.Text,Data.PostfachPlz,Sizeof(Data.PostfachPlz));
  SetStr(Postfach.Text,Data.Postfach,Sizeof(Data.Postfach));
  SetStr(LiFirma.Text,Data.Lieferadresse.Firma,Sizeof(Data.Lieferadresse.Firma));
  SetStr(LiZusatz.Text,Data.Lieferadresse.Zusatz,Sizeof(Data.Lieferadresse.Zusatz));
  SetStr(LiStrasse.Text,Data.Lieferadresse.Strasse,Sizeof(Data.Lieferadresse.Strasse));
  SetStr(LiPlz.Text,Data.Lieferadresse.Plz,Sizeof(Data.Lieferadresse.Plz));
  SetStr(LiAusland.Text,Data.LiLand,Sizeof(Data.LiLand));
  SetStr(LiOrt.Text,Data.Lieferadresse.Ort,Sizeof(Data.Lieferadresse.Ort));
  SetStr(ReFirma.Text,Data.Rechnungadresse.Firma,Sizeof(Data.Rechnungadresse.Firma));
  SetStr(ReZusatz.Text,Data.Rechnungadresse.Zusatz,Sizeof(Data.Rechnungadresse.Zusatz));
  SetStr(ReStrasse.Text,Data.Rechnungadresse.Strasse,Sizeof(Data.Rechnungadresse.Strasse));
  SetStr(RePlz.Text,Data.Rechnungadresse.Plz,Sizeof(Data.Rechnungadresse.Plz));
  SetStr(ReAusland.Text,Data.RgLand,Sizeof(Data.RgLand));
  SetStr(ReOrt.Text,Data.Rechnungadresse.Ort,Sizeof(Data.Rechnungadresse.Ort));
  SetStr(BeFirma.Text,Data.Berichtadresse.Firma,Sizeof(Data.Berichtadresse.Firma));
  SetStr(BeZusatz.Text,Data.Berichtadresse.Zusatz,Sizeof(Data.Berichtadresse.Zusatz));
  SetStr(BeStrasse.Text,Data.Berichtadresse.Strasse,Sizeof(Data.Berichtadresse.Strasse));
  SetStr(BePlz.Text,Data.Berichtadresse.Plz,Sizeof(Data.Berichtadresse.Plz));
  SetStr(BeAusland.Text,Data.BeLand,Sizeof(Data.BeLand));
  SetStr(BeOrt.Text,Data.Berichtadresse.Ort,Sizeof(Data.Berichtadresse.Ort));

  Stl:=TStringlist.Create;
  try
    Stl.AddStrings(HauptNotiz.Lines);
    SetStlToBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
    Stl.Clear;
    Stl.AddStrings(FaktuNotizen.Lines);
    SetStlToBuffer(Data.FaktuNotizen,Sizeof(Data.FaktuNotizen),Stl);
    Stl.Clear;
    Stl.AddStrings(FaktuNotizen2.Lines);
    SetStlToBuffer(Data.FaktuNotizen2,Sizeof(Data.FaktuNotizen2),Stl);
    Stl.Clear;
    Stl.AddStrings(VereinbarungNotizen2.Lines);
    SetStlToBuffer(Data.PaNotizen,Sizeof(Data.PaNotizen),Stl);
    Stl.Clear;
    Stl.AddStrings(ProbeneingangNotizen.Lines);
    SetStlToBuffer(Data.ProbeneingangNotizen,Sizeof(Data.ProbeneingangNotizen),Stl);
    Stl.Clear;
    Stl.AddStrings(PruefberichtNotizen.Lines);
    SetStlToBuffer(Data.PruefberichtNotizen,Sizeof(Data.PruefberichtNotizen),Stl);
    Stl.Clear;
    Stl.AddStrings(BerichtPdfEmail.Lines);
    SetStlToBuffer(Data.BerichtPdfEmail,Sizeof(Data.BerichtPdfEmail),Stl);
  finally
    Stl.Free;
  end;
  Data.PbPdfStattPi:=0;
  if PbPdfStattPi.Checked then Data.PbPdfStattPi:=1;
  {j:=0;  24.05.07
  for i:=0 to IsdnNummern.Lines.Count-1 do
    begin
      st:=Strip(IsdnNummern.Lines[i]);
      if (Length(st)>0) and (j<10)
        then
          begin
            j:=j+1; SetStr(st,Data.IsdnZugriff[j],Sizeof(Data.IsdnZugriff[j]));
          end;
    end;
  for i:=j+1 to 10 do SetStr('',Data.IsdnZugriff[i],Sizeof(Data.IsdnZugriff[i]));  }

  SetStr(BankName.Text,Data.BankName,sizeof(Data.BankName));
  SetStr(KontoNr.Text,Data.Konto,sizeof(Data.Konto));
  SetStr(BLZ.Text,Data.BLZ,sizeof(Data.BLZ));
  if Lastschrift.Checked then Data.Formular:=1 else Data.Formular:=0;
  Data.Kategorie_:=0;

  Data.Katalog:=0; if CheckKatalog.Checked then Data.Katalog:=1;
  Data.Valoo:=0; if CheckValoo.Checked then Data.Valoo:=1;
  Data.Brief:=0; if CheckBrief.Checked then Data.Brief:=1;
  Data.PharmaFlag:=0; if CheckPharma.Checked then Data.PharmaFlag:=1;
  Data.Pbstempeln:=0; if CheckPbstempeln.Checked then Data.Pbstempeln:=1;
  Data.KeinAi:=0; if KeinAi.Checked then Data.KeinAi:=1;
  Data.Mailing1:=0; if CheckMail1.Checked then Data.Mailing1:=1;
  Data.Mailing2:=0; if CheckMail2.Checked then Data.Mailing2:=1;
  SetStr(Version.Text,Data.Version,Sizeof(Data.Version));
  Data.PollenInfoDatum:=DatumVali(FormDatum(PollenInfoDatum.Text));
  Data.LetztesAusgabeDatum:=DatumVali(FormDatum(SageDat.Text));
  Data.MailDat1:=DatumVali(FormDatum(Mail1Dat.Text));
  Data.MailDat2:=DatumVali(FormDatum(Mail2Dat.Text));
  //Data.BinKuLiNr:=ValNr(BinKuLiNr.Text);
  SetStr(BinKuLiNr.Text,Data.BinKuLiNr,Sizeof(Data.BinKuLiNr));
  Data.SonderKz1:=ValNr(SonderKz1.Text);
  Data.SonderKz2:=ValNr(SonderKz2.Text);
  Data.Sprache:=Sprache.ItemIndex; if Data.Sprache>1 then Data.Sprache:=0;
  Data.Sperrflag:=0; if SperrFlag.Checked then Data.Sperrflag:=1;
  if VorlaeufigKz.Checked then Data.Sperrflag:=2;
  Data.Deaktiviert:=0; if Deaktiviert.Checked then Data.Deaktiviert:=1;
  Data.FibuKuNr:=ValNr(FibuKuNr.Text); //ES 20.06.2016

  Data.AnaUnterAuftr[1].ANummer := Vali(Rights(combobox1.Text,8));
  Data.AnaUnterAuftr[2].ANummer := Vali(Rights(combobox3.Text,8));
  Data.AnaUnterAuftr[3].ANummer := Vali(Rights(combobox5.Text,8));
  Data.AnaUnterAuftr[4].ANummer := Vali(Rights(combobox7.Text,8));
  Data.AnaUnterAuftr[5].ANummer := Vali(Rights(combobox9.Text,8));
  Data.AnaUnterAuftr[6].ANummer := Vali(Rights(combobox12.Text,8));
  Data.AnaUnterAuftr[7].ANummer := Vali(Rights(combobox14.Text,8));
  Data.AnaUnterAuftr[8].ANummer := Vali(Rights(combobox16.Text,8));
  Data.AnaUnterAuftr[9].ANummer := Vali(Rights(combobox18.Text,8));
  Data.AnaUnterAuftr[10].ANummer := Vali(Rights(combobox20.Text,8));
  Data.AnaUnterAuftr[1].LNummer := Vali(Rights(combobox2.Text,5));
  Data.AnaUnterAuftr[2].LNummer := Vali(Rights(combobox4.Text,5));
  Data.AnaUnterAuftr[3].LNummer := Vali(Rights(combobox6.Text,5));
  Data.AnaUnterAuftr[4].LNummer := Vali(Rights(combobox8.Text,5));
  Data.AnaUnterAuftr[5].LNummer := Vali(Rights(combobox10.Text,5));
  Data.AnaUnterAuftr[6].LNummer := Vali(Rights(combobox11.Text,5));
  Data.AnaUnterAuftr[7].LNummer := Vali(Rights(combobox13.Text,5));
  Data.AnaUnterAuftr[8].LNummer := Vali(Rights(combobox15.Text,5));
  Data.AnaUnterAuftr[9].LNummer := Vali(Rights(combobox17.Text,5));
  Data.AnaUnterAuftr[10].LNummer := Vali(Rights(combobox19.Text,5));
//MD 01.12.2011 Beginn
  Data.ProbLagerZeit := vali(ProblagerZeit.Text);
//MD 01.12.2011 Ende
  //SetStr(txtWerWann.Text,Data.KundeInformiert,Sizeof(Data.KundeInformiert));    //MD 04.12.2013, raus 04.03.2014 ES

  //XF 23.01.2017 Beginn
  Data.RechZeit_u_koPBn := cmbRechnungszeit.ItemIndex;
  if (chkGedruckPBNotig.Checked) then
    Data.RechZeit_u_koPBn := Data.RechZeit_u_koPBn + 5;
  //XF 23.01.2017 Ende

  if CheckZugriff(29)
    then
      begin
        Data.Vermittler:=ValNr(Vermittler.Text);
        Data.PreisKategorie:=ValNr(PreisKategorie.Text);
        if (Data.PreisKategorie<1) or (Data.PreisKategorie>10) then Data.PreisKategorie:=1;
        Data.FixParaPreisNr := grpFixparaPreis.ItemIndex + 1;
        // MS 14.01.2021
        Data.KeineGedruckteRg := chbKeineGedruckteRg.Checked;

        Data.Mwstkz:=0; if MwstKz.Checked then Data.Mwstkz:=1;
        Data.InterCompanyKz:=0; if InterCompany1.Checked then Data.InterCompanyKz:=1; // 13.12.2013
        if NeuKunde and    // 04.10.2010 bei Neukunden einmal automatisch setzen für Inlandskunden
           ((Strip(Data.LandKz)='D') or (Strip(Data.LandKz)=gx('1737:DE')))     //MD 01.09.2011 Abprüfung LandKz- Lдnge auf 0 raus
          then begin Data.Mwstkz:=1; MwstKz.Checked:=true; NeuKunde:=false; end;
        Data.RabattProzent_Neu:=Valr(Rabatt.Text);                              //MD 29.08.2012
        // MS 13.03.2018 Beginn
        //Data.RabattProzent_alt:=0;                                              //MD 29.08.2012
        // MS 13.03.2018 Ende
        // MS 20.03.2018 Beginn
        //if chbRechnungUSD.Checked then Data.Mwstkz:=1
        Data.RechnungUSD := Integer(chbRechnungUSD.Checked);
        // MS 20.03.2018 Ende
        Data.SkontoTage:=Vali(SkontoTage.Text);
        Data.SkontoProzent:=Vali(SkontoProzent.Text);
        Data.NettoTage:=Vali(NettoTage.Text);
        SetStr(UstIdNr.Text,Data.UmstId,sizeof(Data.UmstId));
        SetStr(UstIdNrAltern.Text,Data.UmstIdAltern,sizeof(Data.UmstIdAltern));
        SetStr(tRGeMail.Text,Data.RGeMail,Sizeof(Data.RGeMail));                //MD 16.08.2012
        SetStr(txtFTP.Text,Data.FTPVerz,Sizeof(Data.FTPVerz));                  //MD 11.09.2013
      end;
  MerkeAnsprech;
end;

procedure TKundenStamm.OnAftershow(var Msg: TMessage);
begin
  fKundeEx.LadeBrowKunde(Data.Nummer, TAdoLockType.ltBatchOptimistic);
  fChangeLogKunde:= nil;
  srcKunde.DataSet := fKundeEx.KundeSelectQuery;
  srcKunde.Dataset.OnNewRecord := OnNewRecord;

  if srcKunde.Dataset.IsEmpty
  then begin
    srcKunde.Dataset.Insert;
    srcKunde.Dataset['WirkstoffeInPB'] := 0;
    srcKunde.Dataset.Post;
  end
  else fChangeLogKunde:= TChangeLogKunde.CreateChangeLogKunde(Data,fKundeEx.KundeSelectQuery);

  // Lade alle Analysen, bei denen der Kunde auf keinen Fall AI haben möchte.
  fKundeEx.LadeKundeAnalyseAI_KundeNr(Data.Nummer);
  provAnalysenWeglassen.DataSet := fKundeEx.Kunde_AnalyseAI_Query;
  cdsAnalysenWeglassen.Open;
  // Lade alle Analysen, bei denen das Flag "AdditionalInfo" auf 1 gesetzt ist.
  fAnalyseDaten.LadeAnalyseAI(TAnalyseAI.aaiMit);
  provAnalyseAI.DataSet := fAnalyseDaten.qrAnalyse;
  cdsAnalyseAI.Open;

  // Die Daten aus cdsAnalyseAI löschen, wenn sie in cdsAnalysenWeglassen enthalten sind.
  cdsAnalysenWeglassen.DisableControls;
  cdsAnalyseAI.DisableControls;
  cdsAnalysenWeglassen.First;
  while not cdsAnalysenWeglassen.Eof
  do begin
    if cdsAnalyseAI.Locate('Nummer',cdsAnalysenWeglassen.FieldByName('AnalyseNr').AsInteger,[] )
    then cdsAnalyseAI.Delete;

    cdsAnalysenWeglassen.Next;
  end;//while
  cdsAnalysenWeglassen.First;
  cdsAnalysenWeglassen.EnableControls;
  cdsAnalyseAI.First;
  cdsAnalyseAI.EnableControls;

  FuelleWegAnalysenCmp(fWegAnalysenList);
end;

procedure TKundenStamm.OnNewRecord(aDataset: TDataset);
begin
  aDataset['Nummer'] := Data.Nummer;
  aDataset['AutoUnterschriftPB'] := Integer(False);
  aDataset['ZusatzInfoWeglassen'] := Integer(False);
  aDataset['KompletterAuftragInPB'] := Integer(TKundeEx.TReportErstellung.ZumTermin);
  aDataset['AnalyseNameInPbDateiname'] := Integer(False);
  aDataset['CsvExport'] := Integer(TExportKategorie.Kein);
  aDataset['Honeytrace'] := Integer(THoneytraceModus.htmNoCreate);
end;

procedure TKundenStamm.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fWegAnalysenList := TStringList.Create;;
  fWegAnalysenList.Duplicates := TDuplicates.dupIgnore;
  fWegAnalysenList.Sorted := true;//
  fKundeEx := TKundeEx.Create(Main.CurrentConString);
  grdAnalyseAI.AlternateRowColor := Typen.cAlternateRowColor;
  grdAnalyseWeglassen.AlternateRowColor := Typen.cAlternateRowColor;
  fAnalyseDaten := TAnalyseDaten.Create(Self);
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1738:Kundenstamm - Eingabe'),1);
  if NetJobNr=0
  then begin Close; exit; end;    // kein weiterer Platz für neue Jobs

  SetScreenPosition(self,WFix.Kunden2Koord,NetJobNr);

  if Fix.FixData.Technisch
  then StatusZeile.Panels[2].Text:=gx('1739:Job ')+stri(NetJobNr);

  NeuKunde:=false;
  Laenderliste:=TStringlist.Create;
  //trace('Mem='+Stri(AllocMemSize)+' belegt (Kunden2-#1)');
end;

procedure TKundenStamm.JvDBCheckBox2Changing(Sender: TObject; var Allow: Boolean);
begin
   Allow := CheckZugriffT(284);
end;


procedure TKundenStamm.JvImgBtn1Click(Sender: TObject);
var
  I,mIndex: Integer;
begin
  Cursor := crHourglass;
  Enabled := false;
  Application.ProcessMessages;
  grdAnalyseAI.DataSource.DataSet.DisableControls;
  grdAnalyseWeglassen.DataSource.DataSet.DisableControls;
  for I := 0 to grdAnalyseAI.SelectedRows.Count- 1
  do begin
    try
      if not grdAnalyseAI.DataSource.DataSet.BookmarkValid(grdAnalyseAI.SelectedRows[i])
      then continue;

      grdAnalyseAI.DataSource.DataSet.GotoBookmark(grdAnalyseAI.SelectedRows[i]);

      //  Die Daten nur in Ziel aufnehmen, wenn sie noch nicht enthalten sind.
      if grdAnalyseWeglassen.DataSource.DataSet.Locate('AnalyseNr',grdAnalyseAI.DataSource.DataSet.FieldByName('Nummer').AsInteger,[])
      then continue;

      grdAnalyseWeglassen.DataSource.DataSet.Append();
      grdAnalyseWeglassen.DataSource.DataSet['Oberbegriff'] := grdAnalyseAI.DataSource.DataSet.FieldByName('Oberbegriff').AsString;
      grdAnalyseWeglassen.DataSource.DataSet['AnalyseNr'] := grdAnalyseAI.DataSource.DataSet.FieldByName('Nummer').AsInteger;
      grdAnalyseWeglassen.DataSource.DataSet['KundeNr'] := Data.Nummer;
      grdAnalyseWeglassen.DataSource.DataSet['AngelegtVon'] := Calls.ZugriffKomplettName;
      grdAnalyseWeglassen.DataSource.DataSet.Post;
    finally
      //  Daten aus Quelle löschen.
      grdAnalyseAI.DataSource.DataSet.Delete;
    end;
  end;//for
  grdAnalyseAI.UnselectAll;
  grdAnalyseAI.DataSource.DataSet.EnableControls;
  grdAnalyseWeglassen.DataSource.DataSet.EnableControls;
  Enabled := true;
  Cursor := crDefault;
end;

procedure TKundenStamm.JvImgBtn2Click(Sender: TObject);
var
  i: integer;
begin
  grdAnalyseWeglassen.DataSource.DataSet.DisableControls;
  for i := 0 to grdAnalyseWeglassen.SelectedRows.Count -1
  do begin
    try
      if not grdAnalyseWeglassen.DataSource.DataSet.BookmarkValid(grdAnalyseWeglassen.SelectedRows[i])
      then Continue;

      grdAnalyseWeglassen.DataSource.DataSet.GotoBookmark(grdAnalyseWeglassen.SelectedRows[i]);

      //  Die Daten nur in Ziel aufnehmen, wenn sie noch nicht enthalten sind.
      if grdAnalyseAI.DataSource.DataSet.Locate('Nummer',grdAnalyseWeglassen.DataSource.DataSet.FieldByName('AnalyseNr').AsInteger,[])
      then continue;

      grdAnalyseAI.DataSource.DataSet.Append();
      grdAnalyseAI.DataSource.DataSet['Oberbegriff'] := grdAnalyseWeglassen.DataSource.DataSet.FieldByName('Oberbegriff').AsString;
      grdAnalyseAI.DataSource.DataSet['Nummer'] := grdAnalyseWeglassen.DataSource.DataSet.FieldByName('AnalyseNr').AsInteger;
      grdAnalyseAI.DataSource.DataSet.Post;
    finally
      // Daten aus Quelle löschen.
      grdAnalyseWeglassen.DataSource.DataSet.Delete;
    end;
  end;//for
  grdAnalyseWeglassen.UnselectAll;
  grdAnalyseWeglassen.DataSource.DataSet.EnableControls;
end;

procedure TKundenStamm.KeinAiClick(Sender: TObject);
begin
  if not CheckZugriffT(284)
  then begin
    KeinAi.OnClick := nil;
    KeinAi.Checked := fKeinAiOrg;
    KeinAi.OnClick := KeinAiClick;
  end;//if
end;

procedure TKundenStamm.KeinAiEnter(Sender: TObject);
begin
  fKeinAiOrg := KeinAi.Checked;
end;

procedure TKundenStamm.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  StatusZeile.Panels.Items[0].Text:='';
  if snr>0
  then NetUnLock(fKunden,snr,NetJobNr);

  Laenderliste.Free;
  MerkScreenPosition(self,WFix.Kunden2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  if snr=0
    then Action:=caHide    // nur Auswahl durchführen
    else Action:=caFree;
  //trace('Mem='+Stri(AllocMemSize)+' belegt (Kunden2-#3)');
  //trace('Kundeneingabe wird geschlossen');
end;

procedure TKundenStamm.SaveButtonClick(Sender: TObject);
begin
//trace('save snr='+Stri(snr));
  Save(snr);
  fKundeEx.LadeKundeAnalyseAI_KundeNr(Data.Nummer);
  cdsAnalysenWeglassen.Close;
  cdsAnalysenWeglassen.Open;
end;

procedure TKundenStamm.Abbruch(Sender: TObject);
begin
  Close
//  if (TAdoDataset(srcKunde.Dataset).UpdateStatus <> TUpdateStatus.usModified)
//  or (TAdoDataset(srcAnalysenWeglassen.Dataset).UpdateStatus <> TUpdateStatus.usModified)
//  then begin
//    if not LadisJaNein('Änderungen verwerfen?', TMsgDlgBtn.mbNo)
//    then exit;
//  end;
//
//  StatusZeile.Panels.Items[0].Text:='';
//  if snr>0
//  then NetUnLock(fKunden,snr,NetJobNr);
//  Close;
end;

procedure TKundenStamm.Fertig(Sender: TObject);
var i : integer;
    //st : string;
    Stl : TStringlist;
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
//      if Data.ABeMail<>Merk.ABeMail then exit;                                //MD 06.09.2012
//      if Data.RGeMail<>Merk.RGeMail then exit;                                //MD 06.09.2012
      if Data.KKuerzel<>Merk.KKuerzel then exit;
      if Data.KStrasse<>Merk.KStrasse then exit;
      if Data.UmstIdAltern<>Merk.UmstIdAltern then exit;
      if Data.UmstId<>Merk.UmstId then exit;
      if Data.Zusatz2<>Merk.Zusatz2 then exit;
      if Data.Konto<>Merk.Konto then exit;
      if Data.BLZ<>Merk.BLZ then exit;
      if Data.Bankname<>Merk.Bankname then exit;
      if Data.Mwstkz<>Merk.Mwstkz then exit;
      //if Data.InterCompanyKz<>Merk.InterCompanyKz then exit;  wahrscheinlich unwichtig
      Result:=false;
    end;
    function CheckAenderung(var Stl: TStringList) : boolean;
    var AltCount : integer;
        I : Integer;
    begin
      AltCount:= Stl.Count;
      if Data.Firma<>Merk.Firma then stl.add('Firma');
      if Data.Zusatz1<>Merk.Zusatz1 then stl.add('AdressZusatz1');
      if Data.Zusatz2<>Merk.Zusatz2 then stl.add('AdressZusatz2');
      if Data.Plz  <>Merk.Plz   then stl.add('PLZ');
      if Data.Ort  <>Merk.Ort   then stl.add('Ort');
      if Data.Postfach<>Merk.Postfach then stl.add('Postfach');
      if Data.PostfachPlz<>Merk.PostfachPlz then stl.add('PostfachPLZ');
      if Data.Telefon<>Merk.Telefon then stl.add('Telefon');
      if Data.Telefax<>Merk.Telefax then stl.add('Telefax');
      if Data.eMail<>Merk.eMail then stl.add('Email');
      if Data.ABeMail<>Merk.ABeMail then stl.add('AB-EMail');                                //MD 06.09.2012
      if Data.RGeMail<>Merk.RGeMail then stl.add('RG-Email');                                //MD 06.09.2012
      if Data.KKuerzel<>Merk.KKuerzel then stl.add('Kunden-Kürzel');
      if Data.Notizen<>Merk.Notizen then stl.add('Notizel');
      if Data.KStrasse<>Merk.KStrasse then stl.add('Strasse');
      for I := 1 to 10 do
        begin
          if Data.Ansprechpartner[i].Anrede <>Merk.Ansprechpartner[i].Anrede then stl.add('Ansp('+Stri(i)+').Anrede');
          if Data.Ansprechpartner[i].Titel <>Merk.Ansprechpartner[i].Titel then stl.add('Ansp('+Stri(i)+').Titel');
          if Data.Ansprechpartner[i].Vorname <>Merk.Ansprechpartner[i].Vorname then stl.add('Ansp('+Stri(i)+').Vorname');
          if Data.Ansprechpartner[i].Name <>Merk.Ansprechpartner[i].Name then stl.add('Ansp('+Stri(i)+').Name');
          if Data.Ansprechpartner[i].Telefon <>Merk.Ansprechpartner[i].Telefon then stl.add('Ansp('+Stri(i)+').Telefon');
          if Data.Ansprechpartner[i].Telefax <>Merk.Ansprechpartner[i].Telefax then stl.add('Ansp('+Stri(i)+').Telefax');
          if Data.Ansprechpartner[i].Handy <>Merk.Ansprechpartner[i].Handy then stl.add('Ansp('+Stri(i)+').Handy');
          if Data.Ansprechpartner[i].eMail <>Merk.Ansprechpartner[i].eMail then stl.add('Ansp('+Stri(i)+').eMail');
          if Data.Ansprechpartner[i].Notiz <>Merk.Ansprechpartner[i].Notiz then stl.add('Ansp('+Stri(i)+').Notiz');
        end;

      if Data.BinKuLiNr<>Merk.BinKuLiNr then stl.add('Nummer beim Kunden');

      if Data.Sprache<>Merk.Sprache then stl.add('Sprache');
      if Data.Sperrflag<>Merk.Sperrflag then stl.add('gesperrt/vorlauefig');
      if Data.Deaktiviert<>Merk.Deaktiviert then stl.add('deaktiviert');
      if Data.PruefberichtNotizen<>Merk.PruefberichtNotizen then stl.add('PB-Notizen');
      if Data.BerichtPdfEmail<>Merk.BerichtPdfEmail then stl.add('PB-eMail');

      if stl.Count > AltCount then Result := True
                              else Result := false;
    end;
begin
//trace('fertig snr='+Stri(snr));
  Encode(Data);
  if snr>0 then
  begin
    try
      if (StrCmp(Merk,Data,SizeOf(Data))<>0) and CheckZugriffT(22)
        then
          if length(strip(Data.LandKz)) > 0
             then
                begin
                  Data.Aenderungsdat:=Now;   // neue Datum+Zeit merken
                  if CheckSageAusgabenotwendig
                    then Data.LetztesAusgabeDatum:=0;
                  //trace('fertig save snr='+Stri(snr));
                  STl:= TStringList.Create;
                  try
                    GetStlfromBuffer(Data.Felder_geaendert,SizeOf(Data.Felder_geaendert),Stl);
                    if (Stl.Count>0) and (Length(Strip(Stl[0]))=0) then Stl.Delete(0);

                    If CheckAenderung(Stl)
                      then SetStlTobuffer(Data.Felder_geaendert,SizeOf(Data.Felder_geaendert),Stl);
                  finally
                    Stl.Free;
                  end;
                  SaveKunde(snr,Data);     // aktuellen Datensatz abspeichern
                  //trace('fertig vor unlock '+Stri(snr));
                  //NetUnlock(fKunden,snr,NetJobNr);
                  if Merk.KKuerzel<>Data.KKuerzel
                    then
                      begin
                        if Length(Strip(Merk.KKuerzel))>0
                          then KundenSuVz.DeleteStr(Merk.KKuerzel,snr);
                        if Length(Strip(Data.KKuerzel))>0
                          then KundenSuVz.InsertStr(Data.KKuerzel,snr);
                      end;
                  if Merk.Firma<>Data.Firma
                    then
                      begin
                        if Length(Strip(Merk.Firma))>0
                          then KundenFiVz.DeleteStr(Merk.Firma,snr);
                        if Length(Strip(Data.Firma))>0
                          then KundenFiVz.InsertStr(Data.Firma,snr);
                      end;
                  for i:=1 to 10 do
                    if Strip(Merk.Ansprechpartner[i].Name)<>Strip(Data.Ansprechpartner[i].Name)
                      then
                        begin
                          if Length(Strip(Merk.Ansprechpartner[i].Name))>0
                            then KundenNaVz.DeleteStr(Merk.Ansprechpartner[i].Name,snr);
                          if Length(Strip(Data.Ansprechpartner[i].Name))>0
                            then KundenNaVz.InsertStr(Data.Ansprechpartner[i].Name,snr);
                        end;
                  {st:=TelStringAufbereiten(Merk.Telefon);   24.05.07 raus
                  if Length(st)>0
                    then KundenIsVz.DeleteStr(st,snr);
                  for i:=1 to 10 do
                    begin
                      st:=TelStringAufbereiten(Merk.IsdnZugriff[i].IsdnNummer);
                      if Length(st)>0
                        then KundenIsVz.DeleteStr(st,snr);
                    end;
                  for i:=1 to 10 do
                    begin
                      st:=TelStringAufbereiten(Merk.Ansprechpartner[i].Telefon);
                      if Length(st)>0
                        then KundenIsVz.DeleteStr(st,snr);
                    end;
                  Stl:=TStringlist.Create;
                  st:=TelStringAufbereiten(Data.Telefon);
                  if Length(st)>0
                    then Stl.Add(st);
                  for i:=1 to 10 do
                    begin
                      st:=TelStringAufbereiten(Data.IsdnZugriff[i].IsdnNummer);
                      if (Length(st)>0) and (Stl.IndexOf(st)<0)
                        then Stl.Add(st);
                    end;
                  for i:=1 to 10 do
                    begin
                      st:=TelStringAufbereiten(Data.Ansprechpartner[i].Telefon);
                      if (Length(st)>0) and (Stl.IndexOf(st)<0)
                        then Stl.Add(st);
                    end;
                  for i:=0 to Stl.Count-1 do
                    KundenIsVz.InsertStr(Stl[i],snr);
                  Stl.Free; }
                  Merk:=Data;
                end
    //MD 06.09.2011 Beginn
              else
                begin
                  Application.MessageBox(PChar(gx('5523:Das Lдnderkennzeichen muss gesetzt sein !')),
                                         PChar(gx('5524:Lдnderkennzeichen fehlt')+#0),
                                                     mb_Ok or mb_IconWarning);
                  exit;
                end
    //MD 06.09.2011 Ende
    finally
      NetUnlock(fKunden,snr,NetJobNr);
    end;
  end;//if
 //trace('fertig vor close');
  DoKundeDB();
  SendHoneytraceMessage();
  Close;
end;

procedure TKundenStamm.Run(LaNr:integer);
var i,j : integer;
    st : string;
    fs : TFilestream;
begin
  if LaNr=0
    then snr:=0       // im Daten-Auswahlfeld für Suchfunktionen
    else
      begin
        snr:=KundenNrVz.ReadInt(LaNr);
        if NetLock(fKunden,snr,NetJobNr)=false
          then
            begin
              Close;
              exit;      // keine Korrektur möglich
            end;
      end;
  OpenZusatz(5,fs);     // Herkunftsland
  GetZusatzStl(5,Laenderliste, True);
  fs.Free;
  Land.Items.Clear;
  Land.Items.Add('');
  for i:=0 to Laenderliste.Count-1 do
    begin
      st:=Laenderliste[i];
      j:=Pos('=',st);
      if j>1 then Delete(st,1,j);
      j:=Pos('|',st);
      if j>1 then Land.Items.Add(Copy(st,1,j-1));
    end;

  SonderKz1.Items.Clear;
  SonderKz1.Items.Add(gx('1740:0=normal'));
  SonderKz1.Items.Add(gx('1741:1=k.B. statt n.n.'));

  SonderKz2.Items.Clear;
  SonderKz2.Items.Add(gx('1742:0=normal'));
  SonderKz2.Items.Add(gx('1743:1=ohne Bewertung'));
  SonderKz2.Items.Add(gx('1744:2=Alternativ-Ergebnis'));

  MaxIn:=0;
  SetFeld(Kuerzel ,-1,0);
  SetFeld(Name    ,-1,0);
  SetFeld(Zusatz1 ,0,0);
  SetFeld(Zusatz2 ,0,0);
  SetFeld(Strasse ,0,0);
  SetFeld(Plz     ,0,3);
  SetFeld(Ort     ,0,0);
  SetFeld(Land    ,0,0);
  LandKz.ReadOnly:=true;
  SetFeld(Telefon ,0,0);
  SetFeld(Telefax ,0,0);
  SetFeld(PlzPostfach ,0,0);
  SetFeld(Postfach    ,0,0);
  SetFeld(Internet,0,0);
  SetFeld(eMail   ,0,0);
  SetFeld(tABeMail  ,0,0);                                                      //MD 16.08.2012
  SetFeld(tRGeMail  ,0,0);                                                      //MD 16.08.2012
  SetFeld(HauptNotiz,0,8);
  SetFeld(AnsprechWahl,1,9);
  SetFeld(AnAnredeBox ,1,0);
  SetFeld(AnTitel  ,1,0);
  SetFeld(AnName   ,1,0);
  SetFeld(AnVorname,1,0);
  SetFeld(AnTelefon,1,0);
  SetFeld(AnTelefax,1,0);
  SetFeld(AnHandy  ,1,0);
  SetFeld(AnNotiz  ,1,8);
  SetFeld(AnBriefanredeBox,1,0);
  SetFeld(AnEmail  ,1,0);
  SetFeld(AnsprechWahl,1,9);

  SetFeld(BankName   ,2,0);
  SetFeld(KontoNr    ,2,0);
  SetFeld(BLZ        ,2,0);
  SetFeld(Lastschrift,2,9);
  //SetFeld(IsdnNummern,2,8);

  SetFeld(CheckKatalog,3,9);
  SetFeld(Version,3,0);
  SetFeld(CheckValoo  ,3,9);
  SetFeld(PollenInfoDatum,3,0);
  SetFeld(CheckBrief  ,3,9);
  SetFeld(CheckPharma ,3,9);
  SetFeld(CheckPbstempeln,3,9);
  SetFeld(KeinAi      ,3,9);
  SetFeld(CheckMail1  ,3,9);
  SetFeld(CheckMail2  ,3,9);
  SetFeld(SageDat     ,3,0);
  SetFeld(Mail1Dat    ,3,0);
  SetFeld(Mail2Dat    ,3,0);
  SetFeld(BinKuLiNr   ,3,0);
  SetFeld(Sperrflag   ,3,9);
  SetFeld(Deaktiviert ,3,9);
  SetFeld(VorlaeufigKz,3,9);
  SetFeld(SonderKz1   ,3,3);
  SetFeld(SonderKz2   ,3,3);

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
  SetFeld(PruefberichtNotizen,5,8);
  SetFeld(BerichtPdfEmail,5,8);
  SetFeld(ProbeneingangNotizen,6,8);
  SetFeld(VereinbarungNotizen2,6,8);
//MD 20.09.2012 Beginn
  if CheckZugriff(260)=false
    then  // sonst nur ansehen
      begin
        kuerzel.ReadOnly:= true;
        Name.ReadOnly:= true;
        Zusatz1.ReadOnly:= true;
        Zusatz2.ReadOnly:= true;
        Strasse.ReadOnly:= true;
        PLZ.ReadOnly:= true;
        Ort.ReadOnly:= true;
        Land.enabled:= false;
        LandKz.ReadOnly:= true;
        Telefon.ReadOnly:= true;
        Telefax.ReadOnly:= true;
        PLZPostfach.ReadOnly:= true;
        Postfach.ReadOnly:= true;
        Internet.ReadOnly:= true;
        email.ReadOnly:= true;
        tABemail.ReadOnly;
        Hauptnotiz.ReadOnly:= true;
        //AnsprechWahl.Enabled:=false;
        AnAnredeBox.Enabled:=false;
        AnTitel.ReadOnly:= true;
        AnName.ReadOnly:= true;
        AnVorname.ReadOnly:= true;
        AnTelefon.ReadOnly:= true;
        AnTelefax.ReadOnly:= true;
        AnHandy.ReadOnly:= true;
        AnNotiz.ReadOnly:= true;
        AnBriefanredeBox.Enabled:= false;
        AnEmail.ReadOnly:= true;
      end;
  if CheckZugriff(261)=false
    then  // sonst nur ansehen
      begin
        Sperrflag.Enabled:= false;
        Deaktiviert.Enabled:= False;
        VorlaeufigKz.Enabled:= False;
        txtFTP.Enabled:=False;                                                  //MD 11.09.2013
      end;
  if CheckZugriff(262)=false
    then  // sonst nur ansehen
      begin
        Sprache.Enabled:=false;
      end;
  if CheckZugriff(263)=false
    then  // sonst nur ansehen
      begin
        BeFirma.ReadOnly:= true;
        BeZusatz.ReadOnly:= true;
        BeStrasse.ReadOnly:= true;
        BePLZ.ReadOnly:= true;
        BeOrt.ReadOnly:= true;
        BEAusland.ReadOnly:= true;
        PbPDFstattPI.Enabled:= false;
        PruefberichtNotizen.ReadOnly:=true;
        BerichtPDFemail.ReadOnly:=true;
      end;
//MD 20.09.2012 Ende
  if CheckZugriff(25)=false
    then  // sonst nur ansehen
      begin
        ProbeneingangNotizen.ReadOnly:=true;
        PruefberichtNotizen.ReadOnly:=true;
        VereinbarungNotizen2.ReadOnly:=true;
      end;
  if CheckZugriff(28) // zumindest ansehen
    then
      begin
        TabFaktu.TabVisible:=true;
        SetFeld(Vermittler  ,7,3);
        SetFeld(PreisKategorie,7,3);
        SetFeld(Rabatt      ,7,1);
        SetFeld(MWStKz      ,7,9);
        SetFeld(chbRechnungUSD ,7,9);
        SetFeld(chbKeineGedruckteRg,7,9);
        SetFeld(Intercompany1,7,9);
        SetFeld(SkontoTage  ,7,3);
        SetFeld(SkontoProzent,7,3);
        SetFeld(NettoTage   ,7,3);
        SetFeld(UstIdNr     ,7,0);
        SetFeld(UstIdNrAltern,7,0);
        SetFeld(FaktuNotizen2,7,8);
        SetFeld(FaktuNotizen,7,8);
        if CheckZugriff(29)=false
          then  // mit 13 nur ansehen
            begin
              Vermittler.ReadOnly:=true;
              PreisKategorie.ReadOnly:=true;
              grpFixparaPreis.Enabled := true;
              chbKeineGedruckteRg.Enabled := true;
              Rabatt.ReadOnly:=true;
              MWStKz.Enabled:=false;
              chbRechnungUSD.Enabled:=false;
              Intercompany1.Enabled:=false; // 13.12.2013
              SkontoTage.ReadOnly:=true;
              SkontoProzent.ReadOnly:=true;
              NettoTage.ReadOnly:=true;
              UstIdNr.ReadOnly:=true;
              UstIdNrAltern.ReadOnly:=true;
              FaktuNotizen.ReadOnly:=true;
              FaktuNotizen2.ReadOnly:=true;                                     //MD 16.08.2012
              tRGeMail.ReadOnly:=true;                                          //MD 16.08.2012
              BinKuLiNr.ReadOnly:=true                                          //MD 20.09.2012
            end;
      end
    else
      begin
        TabFaktu.TabVisible:=false;
      end;
  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  TabPage.ActivePage:=TabAdresse;
  ActiveControl:=Kuerzel;
  StatusZeile.Panels.Items[1].Text:='';
  Load(snr);
  Merk:=Data;
  TKundeEx.StaticFuellReportRequestList(cmbReportRequest.Items,cmbReportRequest.Values);
  TExportPB.StaticExportKatgorieToStringlist(cmbCsvExport.Items, cmbCsvExport.Values);
  THoneytraceManager.StaticHoneytraceModusToStringlist(cmbHoneytrace.Items, cmbHoneytrace.Values);
  // Init Radiogroup
  DoRadioGroupPbDateiname();
//  NeuKunde:=(Length(Strip(Data.LandKz))=0) and (Length(Strip(Data.Plz))=0);
  NeuKunde:= (Length(Strip(Name.text)) = 0);     //MD 07.09.2011
  if snr=0
  then Caption:=gx('1745:Eingabe von Kunden-Auswahlfeldern')
  else Caption:=gx('1746:Eingabe/Korrektur des Kunden ')+Stri(Data.Nummer)+' '+
                  Strip(Kuerzel.Text);
  if snr>0
    then Show;  // Anzeigen und Eingeben, falls echte Kundeneingabe
  //trace('Mem='+Stri(AllocMemSize)+' belegt (Kunden2-#2)');
end;

procedure TKundenStamm.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
   AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=PruefberichtNotizen then exit;
          if Sender=ProbeneingangNotizen then exit;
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


function TKundenStamm.WegAnalysenChanged():Boolean;
var
  mCmpList: TStringList;
  I: Integer;
begin
  result := false;
  mCmpList:= TStringList.Create;
  try
    mCmpList.Duplicates := TDuplicates.dupIgnore;
    mCmpList.Sorted := true;
    FuelleWegAnalysenCmp(mCmpList);

    if (mCmpList.Count <> fWegAnalysenList.Count)
    then begin
      result := true;
      exit;
    end;//if

    for I := 0 to mCmpList.Count - 1
    do begin
      if (mCmpList[i] <> fWegAnalysenList[i])
      then begin
        result := true;
        exit;
      end;
    end;//for
  finally
    mCmpList.Free;
  end;
end;

procedure TKundenStamm.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TKundenStamm.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TKundenStamm.PreisKategorieChange(Sender: TObject);
begin
  if (ValNr(PreisKategorie.Text) in [1,3])then
    grpFixparaPreis.ItemIndex := 0
  else
    grpFixparaPreis.ItemIndex := 1
end;

procedure TKundenStamm.rdgPbDateinameClick(Sender: TObject);
begin
  // Kein Init.
  // Es wird festgelegt, ob beim Druck von einzelnen PB die Probenbezeichnung
  // oder der Analyse-Name in den PB-Dateinamen einegebaut werden.
  DoRadioGroupPbDateiname(false); // Kein Init
end;

procedure TKundenStamm.DoKundeDB;
var
  mRowID: integer;
begin
  Cursor := crHourGlass;
  try
    srcKunde.DataSetEdit;
    srcKunde.Dataset['PB_XML'] := integer(Data.EinXML);
    srcKunde.Dataset['PB_AUTO_XML'] := integer(Data.AutoXML);
    srcKunde.Dataset['Probenbezeichnung1_In_PB_PDF'] := integer(Data.Probenbezeichnung1_In_PB_PDF);
    srcKunde.Dataset['ExportToExcel'] := Integer(Data.ExportToExcel);
    srcKunde.Dataset['PB_PerFTP'] := Integer(Data.PB_PerFTP);
    srcKunde.Dataset['EigeneParameter'] := Integer(Data.EigeneParameter);
    TAdoDataset(srcKunde.Dataset).UpdateBatch();

    if not (Assigned(cdsAnalysenWeglassen.FindField('ID')))
    then exit;

    // Die Daten aus cdsAnalysenWeglassen kommen aus einer View, die das Speichern in die Datenbank nicht mit ApplyUpdates zulässt.
    // Deswegen muss dieser Vorgang hier extra programmiert werden.
    cdsAnalysenWeglassen.DisableControls;
    mRowID := cdsAnalysenWeglassen.FieldByName('ID').AsInteger;
    cdsAnalysenWeglassen.First;
    while not cdsAnalysenWeglassen.Eof
    do begin
      // Nur neue Datensätze berücksichtigen.
      if (cdsAnalysenWeglassen.FieldByName('ID').AsInteger <= 0)
      then fKundeEx.SpeicherKunde_AnalyseAI(cdsAnalysenWeglassen.FieldByName('ID').AsInteger,
                                            cdsAnalysenWeglassen.FieldByName('KundeNr').AsInteger,
                                            cdsAnalysenWeglassen.FieldByName('AnalyseNr').AsInteger,
                                            Calls.ZugriffKomplettName,
                                            now);
      cdsAnalysenWeglassen.Next;
    end;//while
    cdsAnalysenWeglassen.Locate('ID',mRowID,[]);

    // Die Daten aus cdsAnalysenWeglassen kommen aus einer View, die das Löschen in die Datenbank nicht mit ApplyUpdates zulässt.
    // Deswegen muss dieser Vorgang hier extra programmiert werden.
    // Der ClientDatset cdsAnalysenWeglassen wird anfangs aus Kunde_AnalyseAI_Query gefüllt.
    // Während sich die Daten in cdsAnalysenWeglassen während der Bearbeitung ändern können, bleiben Sie in Kunde_AnalyseAI_Query unverändert.
    // Daher jetzt prüfen, ob die Datensätze aus Kunde_AnalyseAI_Query noch in cdsAnalysenWeglassen vorhanden sind.
    // Wenn nicht, werden sie aus der Datenbank gelöscht.
    fKundeEx.Kunde_AnalyseAI_Query.First;
    while not fKundeEx.Kunde_AnalyseAI_Query.Eof
    do begin
      if not cdsAnalysenWeglassen.Locate('Oberbegriff;AnalyseNr',
                                         VarArrayOf([fKundeEx.Kunde_AnalyseAI_Query.FieldByName('Oberbegriff').AsString,
                                                     fKundeEx.Kunde_AnalyseAI_Query.FieldByName('AnalyseNr').AsInteger]),[])
      // Datensatz ist nicht in cdsAnalysenWeglassen vorhanden.
      // Deshalb aus Datenbank löschen.
      then fKundeEx.Loesche_Kunde_AnalyseAI(fKundeEx.Kunde_AnalyseAI_Query.FieldByName('ID').AsInteger);

      fKundeEx.Kunde_AnalyseAI_Query.Next;
    end;//while

    TKundeManager.StaticSpeicherKunde(Data);
    FuelleWegAnalysenCmp(fWegAnalysenList);
  finally
    cdsAnalysenWeglassen.EnableControls;
    Cursor := crDefault;
  end;//finally
end;

procedure TKundenStamm.DoRadioGroupPbDateiname(aInit:Boolean = true);
begin
//  if(aInit)
//  then begin
//    rdgPbDateiname.OnClick := nil;
//    if(Data.Probenbezeichnung1_In_PB_PDF)
//    then rdgPbDateiname.ItemIndex := Integer(ProbenbezeichnungInPbPDF)
//    else if(Boolean(srcKunde.Dataset.FieldByName('AnalyseNameInPbDateiname').AsInteger))
//    then rdgPbDateiname.ItemIndex := Integer(AnalysenameInPbDateiname)
//    else rdgPbDateiname.ItemIndex := 0;
//    rdgPbDateiname.OnClick := rdgPbDateinameClick;
//  end else
//  begin
//    if not (srcKunde.Dataset.State in [dsInsert,dsEdit])
//    then srcKunde.Dataset.Edit;
//
////   TPbDateiname = ( NichtsAuswaehlen, AnalysenameInPbDateiname, ProbenbezeichnungInPbPDF);
//    case TPbDateiname(rdgPbDateiname.ItemIndex) of
//      NichtsAuswaehlen:
//      begin
//        srcKunde.Dataset.FieldByName('AnalyseNameInPbDateiname').AsInteger := 0;
//        Data.Probenbezeichnung1_In_PB_PDF := false;
//      end;//NichtsAuswaehlen
//
//      AnalysenameInPbDateiname:
//      begin
//        srcKunde.Dataset.FieldByName('AnalyseNameInPbDateiname').AsInteger := 1;
//        Data.Probenbezeichnung1_In_PB_PDF := false;
//      end;//AnalysenameInPbDateiname
//
//      ProbenbezeichnungInPbPDF:
//      begin
//        srcKunde.Dataset.FieldByName('AnalyseNameInPbDateiname').AsInteger := 0;
//        Data.Probenbezeichnung1_In_PB_PDF := true;
//      end; //ProbenbezeichnungInPbPDF
//    end;//case
//  end;
//  ;//if
  //rdgPbDateiname
  //chbProbenbezeichnung1_In_PB_PDF.Checked := Data.Probenbezeichnung1_In_PB_PDF;

end;

procedure TKundenStamm.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TKundenStamm.DrButtonClick(Sender: TObject);
var control : integer;
    procedure Einzelliste;
        var i : integer;
            st : string;
            Stl : TStringlist;
            Drucker : TDru;
        begin
          Drucker:=TDru.Create();
          try
            with Drucker,Data do
              begin
                Reset(0);
                StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                PrintStand(gx('1747:Kunden - Stammsatz'));
                PrintWord(gx('1748:Kunde ')+Stri(Nummer)+' ');
                SetStyle(1,0,0);
                PrintWord(Strip(Data.KKuerzel));
                SetStyle(-1,0,0);
                PrintNewline;
                //
                //XF 20.01.2016 Beginn
                // Kein VAT und EU Länder...
                if (length(trim(Data.UmstId))=0) and
                   isEULand(LandKz) and
                   (AnsiUpperCase(Trim(Data.LandKz))<>'DE')and
                   (AnsiUpperCase(Trim(Data.LandKz))<>'UK')and
                   (AnsiUpperCase(Trim(Data.LandKz))<>'GB')
                   then
                begin
                  SetStyle(1,0,0);
                  PrintXYR(80,-1,gx('5806:ACHTUNG: VAT No. fehlt'));
                  SetStyle(-1,0,0);
                  PrintTab(1);
                end;
                //XF 20.01.2016 Ende
                //
                PrintNewline;
                SetSchrift(30,0,0,''); // verkleinert
                PrintXYR(80,-1,gx('1749:letzte Дnderung : ')+DateTimeToStr(Aenderungsdat));
                SetSchrift(40,0,0,''); // wieder normal
                PrintTab(1);
                PrintLine(gx('1750:Kundennummer       : ')+Stri(Nummer));
                PrintLine(gx('1751:Kuerzel            : ')+Strip(KKuerzel));
                PrintLine(gx('1752:Name               : ')+Strip(Firma));
                PrintLine(gx('1753:Zusatz 1           : ')+Strip(Zusatz1));
                PrintLine(gx('1754:Zusatz 2           : ')+Strip(Zusatz2));
                PrintLine(gx('1755:StraЯe             : ')+Strip(KStrasse));
                PrintLine(gx('1756:PLZ Ort            : ')+Strip(Plz)+' '+Strip(Ort));
                PrintLine(gx('1757:Land               : ')+Strip(LandausLandKz(LandKz, True)));            //MD 03.12.2013
                PrintLine(gx('1758:Telefon            : ')+Strip(Telefon));
                PrintLine(gx('1759:Telefax            : ')+Strip(Telefax));
                PrintLine(gx('1760:EMail-Adresse      : ')+Strip(EMail));
                PrintLine(gx('1761:Internet           : ')+Strip(Internet));
                PrintNewline;
                PrintLine(gx('1762:Postfach           : ')+Strip(Data.Postfach));
                PrintLine(gx('1763:Postfach-PLZ       : ')+Strip(Data.PostfachPlz));
                PrintNewline;
                {PrintLine('Lieferanschrift:');
                PrintLine(Strip(Data.Lieferadresse.Firma));
                PrintLine(Strip(Data.Lieferadresse.Zusatz));
                PrintLine(Strip(Data.Lieferadresse.Strasse));
                PrintLine(Strip(Data.Lieferadresse.Plz)+' '+Strip(Data.Lieferadresse.Ort));
                PrintLine(Strip(Data.LiLand));}
                PrintLine(gx('1764:Rechnungsanschrift:'));
                PrintLine(Strip(Data.Rechnungadresse.Firma));
                PrintLine(Strip(Data.Rechnungadresse.Zusatz));
                PrintLine(Strip(Data.Rechnungadresse.Strasse));
                PrintLine(Strip(Data.Rechnungadresse.Plz)+' '+Strip(Data.Rechnungadresse.Ort));
                PrintLine(Strip(Data.RgLand));
                PrintLine(gx('1765:Berichtanschrift:'));
                PrintLine(Strip(Data.Berichtadresse.Firma));
                PrintLine(Strip(Data.Berichtadresse.Zusatz));
                PrintLine(Strip(Data.Berichtadresse.Strasse));
                PrintLine(Strip(Data.Berichtadresse.Plz)+' '+Strip(Data.Berichtadresse.Ort));
                PrintLine(Strip(Data.BeLand));
                PrintNewline;
                PrintLine(gx('1766:Ansprechpartner:'));
                for i:=1 to 10 do
                  if Length(Strip(Data.Ansprechpartner[i].Name))>0
                    then
                      begin
                        st:=Strip(Data.Ansprechpartner[i].Vorname);
                        if Length(st)>0 then st:=st+' ';
                        st:=st+Strip(Data.Ansprechpartner[i].Name)+gx('1767:, Tel.')+
                               Strip(Data.Ansprechpartner[i].Telefon);
                        if Length(Strip(Data.Ansprechpartner[i].Telefax))>0
                          then st:=st+gx('1768:, Fax ')+Strip(Data.Ansprechpartner[i].Telefax);
                        PrintLine(st);
                      end;
                if Length(Strip(Data.Konto))+Length(Strip(Data.Blz))>0
                  then
                    begin
                      PrintLine(gx('1769:Bankverbindung:'));
                      PrintLine(gx('1770:Konto ')+Strip(Data.Konto)+gx('1771:, BLZ ')+Strip(Data.BLZ)+', '+Strip(Data.Bankname));
                    end;
                if Data.Sprache=0 then PrintWord(gx('1772:Sprache: deutsch')) else PrintWord(gx('1773:Sprache: englisch'));
                if Data.Sperrflag=1 then begin SetStyle(1,0,0); PrintWord(gx('1774:   -gesperrt-')); SetStyle(-1,0,0); end;
                if Data.Sperrflag=2 then begin SetStyle(1,0,0); PrintWord(gx('1775:   -vorlдufig-')); SetStyle(-1,0,0); end;
                st:=Strip(Data.UmstId);
                if Length(st)=0 then st:=gx('1776:keine');
                if Data.Mwstkz=1
                  then Printword(gx('1777:  MWSt: ja'))
                  else PrintWord(gx('1778:  MWSt: nein, UStID-Nr: ')+st);
                PrintNewline;
                Stl:=TStringlist.Create;
                try
                  GetStlFromBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
                  if Stl.Count>0 then PrintLine(gx('1779:Notizen:'));
                  for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);
                  if CheckZugriff(28)
                    then
                      begin
                        GetStlFromBuffer(Data.FaktuNotizen,Sizeof(Data.FaktuNotizen),Stl);
                        if Stl.Count>0 then PrintLine(gx('1780:Faktu-Notizen:'));
                        for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);
                        GetStlFromBuffer(Data.FaktuNotizen2,Sizeof(Data.FaktuNotizen2),Stl);
                        if Stl.Count>0 then PrintLine(gx('5444:Bemerkung für Rechnungsstellung:'));
                        for i:=0 to Stl.Count-1 do PrintLine(Stl[i]);
                        PrintWord(gx('1781:Preiskategorie: ')+Stri(Data.PreisKategorie));
                        if Data.RabattProzent_neu>0 then PrintWord('  '+Strr(Data.RabattProzent_neu)+gx('1782:% Rabatt'));
                        PrintNewline;
                        if Data.Vermittler>0 then PrintLine(gx('1783:Vermittler : ')+Stri(Vermittler));
                      end;
                finally
                  Stl.Free;
                end;

                RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
                PrintNewPage;
              end;
            DokumentFormPerHardcopy(Drucker,self,TabPage,
                                    gx('1784:Bildschirm-Ausdrucke des Kunden'),
                                    gx('1785:Nr. ')+Stri(Data.Nummer)+' '+Strip(Data.KKuerzel));
            Drucker.Preview;
          finally
            Drucker.Free;
          end;
        end;
begin
  if Sender=OkButton
    then
      begin
        WinClr(gx('1786:Datensatz dokumentieren'));
        WinSet(gx('1787:Dieser Datensatz sollte nun zur Dokumentation'));
        WinSet(gx('1788:ausgedruckt werden. Klicken Sie auf OK, um den'));
        WinSet(gx('1789:soeben eingegebenen Datensatz auf dem Standarddrucker'));
        WinSet(gx('1790:auszugeben.'));
        WinShowIcon(2,3,control);
        if control<>0 then exit;
      end;
  Einzelliste;
end;

procedure TKundenStamm.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TKundenStamm.ButtonMouseDown(Sender: TObject;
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

procedure TKundenStamm.cdsAnalyseAIAfterOpen(DataSet: TDataSet);
begin
  stbAnalyseAI.SimpleText := Format('%d Datensätze',[Dataset.RecordCount]);
end;

procedure TKundenStamm.cdsAnalysenWeglassenAfterOpen(DataSet: TDataSet);
begin
  stbAnalysenWeglassen.SimpleText := Format('%d Datensätze',[Dataset.RecordCount]);
end;

procedure TKundenStamm.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1791:Zweite Seite vom Hilfesystem'));
end;

procedure TKundenStamm.InfoExtraKostenPBClick(Sender: TObject);
begin
  {alt ohne Abprüfung von MD, umgeschrieben von ES am 04.03.2014 lt. Peix
  if InfoExtraKostenPB.Checked
    then TxtWerWann.Text:= Strip(Datum) + ' ' + Strip(Zugriff.Kuerzel)
    else TxtWerWann.Text:='';}
  if InfoExtraKostenPB.Checked   // setzen des Hдkchens
    then
      begin
        if Length(Strip(Data.KundeInformiert))=0   // nicht überschreiben, immer stehen lassen
          then
            begin
              TxtWerWann.Text:= Strip(Datum) + ' ' + Strip(Zugriff.Kuerzel);
              SetStr(txtWerWann.Text,Data.KundeInformiert,Sizeof(Data.KundeInformiert));    //MD 04.12.2013
            end;
      end
    else
      if Checkzugriff(75)
        then            // nur Prüfleiter haben diese Berechtigung
          begin
            Blank(Data.KundeInformiert,Sizeof(Data.KundeInformiert));
            TxtWerWann.Text:='';
          end
        else InfoExtraKostenPB.Checked:=true;
end;

procedure TKundenStamm.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1792:Kundenstammdaten - Eingabe'));
end;

procedure TKundenStamm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if WegAnalysenChanged()
  then CanClose := LadisJaNein('Änderungen verwerfen?',TMsgDlgBtn.mbNo)
end;

procedure TKundenStamm.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TKundenStamm.FormDestroy(Sender: TObject);
begin
  { TODO : ChangeLogManager.CheckLadisKunden }
//  ChangeLogManager.CheckLadisKunden(srcKunde.DataSet,memData,Data,CmpData);
  if Assigned(fChangeLogKunde)
  then fChangeLogKunde.CheckChanges(fKundeEx.KundeSelectQuery,Data);

  fWegAnalysenList.Free;
  fKundeEx.Free;
end;

procedure TKundenStamm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TKundenStamm.FuelleWegAnalysenCmp(aList: TStringlist);
var
  mID: Integer;
begin
  mID := grdAnalyseWeglassen.DataSource.DataSet.FieldByName('ID').AsInteger;
  aList.Clear;
  grdAnalyseWeglassen.DataSource.DataSet.DisableControls;
  grdAnalyseWeglassen.DataSource.DataSet.First;
  while not grdAnalyseWeglassen.DataSource.DataSet.Eof
  do begin
    aList.Add(  grdAnalyseWeglassen.DataSource.DataSet.FieldByName('Oberbegriff').AsString
              + grdAnalyseWeglassen.DataSource.DataSet.FieldByName('AnalyseNr').AsString);
    grdAnalyseWeglassen.DataSource.DataSet.Next;
  end;//while
  grdAnalyseWeglassen.DataSource.DataSet.Locate('ID',mID,[]);
  grdAnalyseWeglassen.DataSource.DataSet.EnableControls;
end;

procedure TKundenStamm.grdAnalyseAIDblClick(Sender: TObject);
begin
  PostMessage(Application.MainFormHandle,cOnShowAnalyse,cdsAnalyseAI.FieldByName('Nummer').AsInteger,0);
end;

procedure TKundenStamm.grdAnalyseWeglassenDblClick(Sender: TObject);
begin
  PostMessage(Application.MainFormHandle,cOnShowAnalyse,cdsAnalysenWeglassen.FieldByName('AnalyseNr').AsInteger,0);
end;

procedure TKundenStamm.AnsprechWahlDblClick(Sender: TObject);
begin
  if AnsprechWahl.ItemIndex+1 in [1..10] then ActiveControl:=AnName;
end;

procedure TKundenStamm.AnsprechExitClick(Sender: TObject);
var i : integer;
begin
  i:=AnsprechWahl.ItemIndex+1;
  if (i<1) or (i>10) then exit;
  ZeigeAnsprech(i);
end;

procedure TKundenStamm.AnsprechWahlEnter(Sender: TObject);
begin
  MerkeAnsprech;
  ZeigeAnsprechListe;
end;

procedure TKundenStamm.AnsprechWahlClick(Sender: TObject);
begin
  MerkeAnsprech;
  AnsprechExitClick(Sender);
end;

procedure TKundenStamm.LandExit(Sender: TObject);
var i,j : integer;
    st,sh : string;
begin
  st:=Strip(Land.Text);
  if Length(st)=0
    then begin LandKz.Text:=''; exit; end;
  for i:=0 to Laenderliste.Count-1 do
    begin
      sh:=Laenderliste[i];      // Aufbau: 1=Afganistan|AF
      j:=Pos('=',sh);
      if j>0 then Delete(sh,1,j);
      j:=Pos('|',sh);
      if j>1 then if st=Strip(Copy(sh,1,j-1))
        then begin LandKz.Text:=Strip(Copy(sh,j+1,5)); break; end;
    end;

end;

//KAF 27.05.2015 Display info about date and creator of form.
procedure TKundenStamm.Benutzer(Data : KundenType);
var
  MitSatz : ZugriffType;
begin

  if Data.CreateUser <> 0 then
  begin
    GetZugriff(Data.CreateUser,MitSatz);
    ErfassKuerzel.Text:= Stri(Data.CreateUser) + ' ' +Strip(MitSatz.Kuerzel) + ' / ' + DatumStri(Data.CreateDate);
  end;

  if Data.UpdateUser <> 0 then
  begin
    GetZugriff(Data.UpdateUser,MitSatz);
    ErfassKuerzelUpdate.Text:= Stri(Data.UpdateUser) + ' ' +Strip(MitSatz.Kuerzel) + ' / ' + DatumStri(Data.UpdateDate);
  end;

end;


{s.d.g.}
end.


