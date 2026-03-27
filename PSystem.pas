unit PSystem;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls, ExtCtrls, Grids, Printers,
  Calls, Sonstig, NetzIO, Typen, uKonfig, Data.DB, JvDataSource, JvExButtons, JvBitBtn, JvExStdCtrls, JvEdit, JvDialogs, JvBaseDlg, JvSelectDirectory,
  uEMail, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.DBGrids, JvExDBGrids,
  JvDBGrid, JvDBUltimGrid, Vcl.DBCtrls, JvDBControls, PDFCreator_TLB, AcroPDFLib_TLB, JvCombobox, JvDBCombobox;


type
  TSystemEinstellung = class(TForm)
    Label1: TLabel;
    StatusZeile: TStatusBar;
    TabPage: TPageControl;
    TabTechnisch: TTabSheet;
    Technisch: TCheckBox;
    Netzwerk: TCheckBox;
    NovellServer: TCheckBox;
    HelpButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    DrButton: TSpeedButton;
    TabDrucker: TTabSheet;
    Drucker1Box: TComboBox;
    Label27: TLabel;
    Label28: TLabel;
    Label29: TLabel;
    Drucker2Box: TComboBox;
    Drucker3Box: TComboBox;
    GroupBox2: TGroupBox;
    Label25: TLabel;
    Label26: TLabel;
    DruckerYOffset1: TEdit;
    DruckerXOffset1: TEdit;
    HintergrundCheckbox: TCheckBox;
    TabVorgaben: TTabSheet;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    VorSicherung: TEdit;
    Label15: TLabel;
    Label16: TLabel;
    VorTemperatur: TEdit;
    VorLagerort: TEdit;
    VorSichtpruefung: TEdit;
    DruckerYOffset2: TEdit;
    DruckerXOffset2: TEdit;
    DruckerYOffset3: TEdit;
    DruckerXOffset3: TEdit;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    eMailVerzeichnis: TEdit;
    OpenDialog1: TOpenDialog;
    SuchButton: TButton;
    Label4: TLabel;
    Drucker4Box: TComboBox;
    Label6: TLabel;
    DruckerYOffset4: TEdit;
    Label7: TLabel;
    DruckerXOffset4: TEdit;
    PiNeuaufbauen: TCheckBox;
    AkkreditLogo1: TComboBox;
    Label8: TLabel;
    BarcodePb: TCheckBox;
    AnzTerminTage: TEdit;
    Label3: TLabel;
    Label9: TLabel;
    Com1Name: TEdit;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    TabSheet1: TTabSheet;
    GroupBox1: TGroupBox;
    Label10: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    Label33: TLabel;
    Label34: TLabel;
    Label35: TLabel;
    Label36: TLabel;
    Label37: TLabel;
    Label38: TLabel;
    Label39: TLabel;
    ReSpalteArtNr: TEdit;
    ReSpalteMenge: TEdit;
    ReSpalteEinheit: TEdit;
    ReSpalteEinzel: TEdit;
    ReSpalteRabattEur: TEdit;
    ReSpalteEpverbergen: TCheckBox;
    ReSpalteRabattEinrechnen: TCheckBox;
    ReSpalteRabattProzent: TEdit;
    ReSpalteText: TEdit;
    ReSpalteAdrY: TEdit;
    ReSpalteAdrX: TEdit;
    ReAnzZ1: TEdit;
    ReAnzZ2: TEdit;
    GrafikArt1: TEdit;
    GrafikArt2: TEdit;
    TabSheet2: TTabSheet;
    FormGrid: TStringGrid;
    Label2: TLabel;
    FormButton: TButton;
    FormTestButton: TButton;
    Username: TEdit;
    PaNrButton: TButton;
    Label5: TLabel;
    Label11: TLabel;
    DruckerYOffset5: TEdit;
    DruckerXOffset5: TEdit;
    cbxEtikettenDrucker: TComboBox;
    srcKonfig: TJvDataSource;
    edArchivOrdner: TJvEdit;
    Label17: TLabel;
    btnArchivOrdner: TJvBitBtn;
    SelectDirectory: TJvSelectDirectory;
    TabSheet3: TTabSheet;
    Label18: TLabel;
    edBrukerOrdner: TJvEdit;
    btnBrukerOrdner: TJvBitBtn;
    srcMail: TJvDataSource;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvDBUltimGrid1: TJvDBUltimGrid;
    JvDBNavigator1: TJvDBNavigator;
    OpenDialog2: TOpenDialog;
    Button4: TButton;
    Label23: TLabel;
    cbxPA_Drucker: TComboBox;
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure Merke;
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure Run;
    procedure Abbruch(Sender: TObject);
    procedure Fertig(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure HardcopyClick(Sender: TObject);
    procedure ButtonMouseDown(Sender: TObject;
              Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure TabPageChange(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure SuchButtonClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormButtonClick(Sender: TObject);
    procedure FormTestButtonClick(Sender: TObject);
    procedure PaNrButtonClick(Sender: TObject);
    procedure btnArchivOrdnerClick(Sender: TObject);
    procedure edArchivOrdnerExit(Sender: TObject);
    procedure btnBrukerOrdnerClick(Sender: TObject);
    procedure edBrukerOrdnerExit(Sender: TObject);
    procedure Button4Click(Sender: TObject);
  private
    { Private-Deklarationen }
    fEmail : TEmail;
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    fKonfig : TKonfig;
    fPDFCreator : TclsPDFCreator;
    procedure OnNewBrukerMail(DataSet: TDataSet);
    procedure SetArchivOrdner(const aOrdner : string);
    procedure SetBrukerOrdner(const aOrdner : string);
  public
    { Public-Deklarationen }
  end;


implementation

uses Funktion, Druck1, TextEin, uHoneytraceManager;

{$R *.DFM}
procedure TSystemEinstellung.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TSystemEinstellung.Merke;
var i : integer;
    st  : string[128];
begin
  WFix.DruckerOffset[1].y:=Vali(DruckerYOffset1.Text);
  WFix.DruckerOffset[1].x:=Vali(DruckerXOffset1.Text);
  WFix.DruckerOffset[2].y:=Vali(DruckerYOffset2.Text);
  WFix.DruckerOffset[2].x:=Vali(DruckerXOffset2.Text);
  WFix.DruckerOffset[3].y:=Vali(DruckerYOffset3.Text);
  WFix.DruckerOffset[3].x:=Vali(DruckerXOffset3.Text);
  WFix.DruckerOffset[4].y:=Vali(DruckerYOffset4.Text);
  WFix.DruckerOffset[4].x:=Vali(DruckerXOffset4.Text);
  WFix.DruckerOffset[6].y:=Vali(DruckerYOffset5.Text);
  WFix.DruckerOffset[6].x:=Vali(DruckerXOffset5.Text);
  WFix.Hintergrund:=0;
  SetStr(eMailVerzeichnis.Text,WFix.eMailVerzeichnis,SizeOf(WFix.eMailVerzeichnis));

  //SetStr(ErfassKuerzel.Text,WFix.ErfassKuerzel,Sizeof(WFix.ErfassKuerzel));
  WFix.Probe1Neuaufbau:=0;
  if PiNeuaufbauen.Checked then WFix.Probe1Neuaufbau:=1;
  SaveWFix;

  Fix.Load;
  Fix.FixData.Technisch:=Technisch.Checked;
  Fix.FixData.Netzwerk:=Netzwerk.Checked;
  Fix.FixData.NovellServer:=NovellServer.Checked and Netzwerk.Checked;
  Fix.FixData.AkkreditLogo:=AkkreditLogo1.ItemIndex;
  Fix.FixData.BarcodePb:=0;
  if BarcodePb.Checked then Fix.FixData.BarcodePb:=1;
  Fix.FixData.AnzTerminTage:=ValNr(AnzTerminTage.Text);
  SetStr(Username.Text,WFix.Username,Sizeof(WFix.Username));

  st:=Drucker1Box.Items[Drucker1Box.ItemIndex];
  SetStr(Drucker1Box.Text,WFix.DruckerAnschluss[1],SizeOf(WFix.DruckerAnschluss[1]));
  SetStr(Drucker2Box.Text,WFix.DruckerAnschluss[2],SizeOf(WFix.DruckerAnschluss[1]));
  SetStr(Drucker3Box.Text,WFix.DruckerAnschluss[3],SizeOf(WFix.DruckerAnschluss[1]));
  SetStr(Drucker4Box.Text,WFix.DruckerAnschluss[4],SizeOf(WFix.DruckerAnschluss[1]));
  SetStr(Com1Name.Text,WFix.DruckerAnschluss[5],SizeOf(WFix.DruckerAnschluss[5]));
  SetStr(cbxEtikettenDrucker.Text,WFix.DruckerAnschluss[6],SizeOf(WFix.DruckerAnschluss[1]));
  SetStr(cbxPA_Drucker.Text,WFix.DruckerAnschluss[7],SizeOf(WFix.DruckerAnschluss[1]));
  WFix.DruckerGrafikArt[1]:=ValNr(GrafikArt1.Text);
  WFix.DruckerGrafikArt[2]:=ValNr(GrafikArt2.Text);

  //ix.LastUnterschriftNr:=UnterschriftBox.ItemIndex;

  Fix.FixData.VorgabeSicherung:=ValNr(VorSicherung.Text);
  Fix.FixData.VorgabeLagerort:=ValNr(VorLagerort.Text);
  SetStr(VorTemperatur.Text,Fix.FixData.VorgabeTemp,Sizeof(Fix.FixData.VorgabeTemp));
  SetStr(VorSichtpruefung.Text,Fix.FixData.VorgabeSicht,Sizeof(Fix.FixData.VorgabeSicht));

  Fix.FixData.RechForm1.FormularNr:=2;
  Fix.FixData.RechForm1.ReNrArt:=1; // fest
  Fix.FixData.RechForm1.ArtSpalte:=ValNr(ReSpalteArtNr.Text);
  Fix.FixData.RechForm1.TextSpalte:=ValNr(ReSpalteText.Text);
  Fix.FixData.RechForm1.MengeSpalte:=ValNr(ReSpalteMenge.Text);
  Fix.FixData.RechForm1.EinheitSpalte:=ValNr(ReSpalteEinheit.Text);
  Fix.FixData.RechForm1.EinzelSpalte:=ValNr(ReSpalteEinzel.Text);
  Fix.FixData.RechForm1.RabattEuroSpalte:=ValNr(ReSpalteRabattEur.Text);
  Fix.FixData.RechForm1.RabattProzentSpalte:=ValNr(ReSpalteRabattProzent.Text);
  Fix.FixData.RechForm1.MaxZeilen1:=ValNr(ReAnzZ1.Text);
  Fix.FixData.RechForm1.MaxZeilen2:=ValNr(ReAnzZ2.Text);
  Fix.FixData.RechForm1.RabattEinrechnen:=0;
  if ReSpalteRabattEinrechnen.Checked then Fix.FixData.RechForm1.RabattEinrechnen:=1;
  Fix.FixData.RechForm1.EinzelVerbergen:=0;
  if ReSpalteEpverbergen.Checked then Fix.FixData.RechForm1.EinzelVerbergen:=1;
  Fix.FixData.RechForm1.AdresseX:=ValNr(ReSpalteAdrX.Text);
  Fix.FixData.RechForm1.AdresseY:=ValNr(ReSpalteAdrY.Text);
  for i:=1 to 15 do
    if DatumVali(FormDatum(FormGrid.Cells[1,i]))>0
      then
        begin
          Fix.FixData.FormularVerwaltung[i].gueltigab:=DatumVali(FormDatum(FormGrid.Cells[1,i]));
          Fix.FixData.FormularVerwaltung[i].PbDru.D1:=ValNr(FormGrid.Cells[2,i]);
          Fix.FixData.FormularVerwaltung[i].PbDru.D2:=ValNr(FormGrid.Cells[3,i]);
          Fix.FixData.FormularVerwaltung[i].PbDru.E1:=ValNr(FormGrid.Cells[4,i]);
          Fix.FixData.FormularVerwaltung[i].PbDru.E2:=ValNr(FormGrid.Cells[5,i]);
          Fix.FixData.FormularVerwaltung[i].PbPdf.D1:=ValNr(FormGrid.Cells[6,i]);
          Fix.FixData.FormularVerwaltung[i].PbPdf.D2:=ValNr(FormGrid.Cells[7,i]);
          Fix.FixData.FormularVerwaltung[i].PbPdf.E1:=ValNr(FormGrid.Cells[8,i]);
          Fix.FixData.FormularVerwaltung[i].PbPdf.E2:=ValNr(FormGrid.Cells[9,i]);

          Fix.FixData.FormularVerwaltung[i].AIDru.D1:=ValNr(FormGrid.Cells[10,i]);
          Fix.FixData.FormularVerwaltung[i].AIDru.D2:=ValNr(FormGrid.Cells[11,i]);
          Fix.FixData.FormularVerwaltung[i].AIDru.E1:=ValNr(FormGrid.Cells[12,i]);
          Fix.FixData.FormularVerwaltung[i].AIDru.E2:=ValNr(FormGrid.Cells[13,i]);
          Fix.FixData.FormularVerwaltung[i].AIPdf.D1:=ValNr(FormGrid.Cells[14,i]);
          Fix.FixData.FormularVerwaltung[i].AIPdf.D2:=ValNr(FormGrid.Cells[15,i]);
          Fix.FixData.FormularVerwaltung[i].AIPdf.E1:=ValNr(FormGrid.Cells[16,i]);
          Fix.FixData.FormularVerwaltung[i].AIPdf.E2:=ValNr(FormGrid.Cells[17,i]);

          Fix.FixData.FormularVerwaltung[i].ZBDru.D1:=ValNr(FormGrid.Cells[18,i]);
          Fix.FixData.FormularVerwaltung[i].ZBDru.D2:=ValNr(FormGrid.Cells[19,i]);
          Fix.FixData.FormularVerwaltung[i].ZBDru.E1:=ValNr(FormGrid.Cells[20,i]);
          Fix.FixData.FormularVerwaltung[i].ZBDru.E2:=ValNr(FormGrid.Cells[21,i]);
          Fix.FixData.FormularVerwaltung[i].ZBPdf.D1:=ValNr(FormGrid.Cells[22,i]);
          Fix.FixData.FormularVerwaltung[i].ZBPdf.D2:=ValNr(FormGrid.Cells[23,i]);
          Fix.FixData.FormularVerwaltung[i].ZBPdf.E1:=ValNr(FormGrid.Cells[24,i]);
          Fix.FixData.FormularVerwaltung[i].ZBPdf.E2:=ValNr(FormGrid.Cells[25,i]);
        end;

  Fix.Save;

  if (Trim(edArchivOrdner.Text) <> '')
  and not DirectoryExists(edArchivOrdner.Text)
  then LadisMessage(Format('Archiv-Ordner "%s" existiert nicht!',[edArchivOrdner.Text]));

  edBrukerOrdnerExit(nil);
//  mOrdner := ExpandUNCFileName(edBrukerOrdner.Text);
//  if (Trim(edBrukerOrdner.Text) <> '')
//  and not DirectoryExists(mOrdner)
//  then LadisMessage(Format('Bruker-Ordner "%s" existiert nicht!',[edBrukerOrdner.Text]));

  if (fKonfig.SelectQuery.State in [dsInsert,dsEdit])
  then fKonfig.SelectQuery.Post;
end;

procedure TSystemEinstellung.JobEintragen(Sender: TObject);
var
  mPara: TStringlist;
  i : integer;
begin
  {$I *.txt}
  fEmail := TEmail.Create(self);
  fEmail.qrEmail.OnNewRecord := OnNewBrukerMail;

//  fPDFCreator := TclsPDFCreator.Create(self);

  mPara := TStringlist.Create;
  try
    mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.Bruker];
    fEmail.LadeEmailAdressen(mPara);
    srcMail.Dataset := fEmail.qrEmail;
  finally
    mPara.Free;
  end;

  fKonfig := TKonfig.Create();
  fKonfig.Oeffne;
  srcKonfig.DataSet := fKonfig.SelectQuery;

  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('3183:Systemdaten - Einstellung'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('3184:Job ')+stri(NetJobNr);
  SetScreenPosition(self,WFix.SysKoord,NetJobNr);
end;

procedure TSystemEinstellung.SetArchivOrdner(const aOrdner : string);
begin
  if fKonfig.SelectQuery.IsEmpty
  then fKonfig.SelectQuery.Insert;

  if not (fKonfig.SelectQuery.State in [dsInsert,dsEdit])
  then fKonfig.SelectQuery.Edit;

  edArchivOrdner.Text := aOrdner;
end;

procedure TSystemEinstellung.SetBrukerOrdner(const aOrdner : string);
begin
  if fKonfig.SelectQuery.IsEmpty
  then fKonfig.SelectQuery.Insert;

  if not (fKonfig.SelectQuery.State in [dsInsert,dsEdit])
  then fKonfig.SelectQuery.Edit;

  edBrukerOrdner.Text := ExpandUNCFileName(aOrdner);
end;


procedure TSystemEinstellung.btnArchivOrdnerClick(Sender: TObject);
begin
  if SelectDirectory.Execute(Handle)
  then SetArchivOrdner(SelectDirectory.Directory);
end;

procedure TSystemEinstellung.btnBrukerOrdnerClick(Sender: TObject);
begin
  if SelectDirectory.Execute(Handle)
  then SetBrukerOrdner(ExpandUNCFileName(SelectDirectory.Directory));
end;

procedure TSystemEinstellung.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosition(self,WFix.SysKoord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TSystemEinstellung.Abbruch(Sender: TObject);
begin
  //NetUnLock(fFix,snr,NetJobNr);
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TSystemEinstellung.Fertig(Sender: TObject);
begin
  Merke;                         // aktuelle Fenster-Einstellungen speichern
  if Sender=SaveButton then exit;
  Abbruch(Sender);               // der Rest muß identisch ausgeführt werden...
end;

procedure TSystemEinstellung.Run;
var i : integer;
    st : String[128];
    Stl : TStringList;
begin
  LoadWFix;
  DruckerYOffset1.Text:=Stri(WFix.DruckerOffset[1].y);
  DruckerXOffset1.Text:=Stri(WFix.DruckerOffset[1].x);
  DruckerYOffset2.Text:=Stri(WFix.DruckerOffset[2].y);
  DruckerXOffset2.Text:=Stri(WFix.DruckerOffset[2].x);
  DruckerYOffset3.Text:=Stri(WFix.DruckerOffset[3].y);
  DruckerXOffset3.Text:=Stri(WFix.DruckerOffset[3].x);
  DruckerYOffset4.Text:=Stri(WFix.DruckerOffset[4].y);
  DruckerXOffset4.Text:=Stri(WFix.DruckerOffset[4].x);
  DruckerYOffset5.Text := Stri(WFix.DruckerOffset[6].y);
  DruckerXOffset5.Text := Stri(WFix.DruckerOffset[6].x);

  Com1Name.Text:=Strip(WFix.Druckeranschluss[5]);
  GrafikArt1.Text:=Stri(WFix.DruckerGrafikArt[1]);
  GrafikArt2.Text:=Stri(WFix.DruckerGrafikArt[2]);
  Fix.Load;          // Bildschirm kalibrieren...
  Technisch.Checked:=Fix.FixData.Technisch;
  Netzwerk.Checked:=Fix.FixData.Netzwerk;
  NovellServer.Checked:=Fix.FixData.NovellServer;
  HintergrundCheckbox.Checked:=WFix.Hintergrund in [2,3];
  PiNeuaufbauen.Checked:=WFix.Probe1Neuaufbau=1;
  BarcodePb.Checked:=Fix.FixData.BarcodePb=1;  // neu ab 18.02.2005
  if Fix.FixData.AkkreditLogo in [0..2]
    then AkkreditLogo1.ItemIndex:=Fix.FixData.AkkreditLogo  // neu ab 25.02.04
    else AkkreditLogo1.ItemIndex:=0;
  eMailVerzeichnis.Text:=Strip(WFix.eMailVerzeichnis);
  AnzTerminTage.Text:=Stri(Fix.FixData.AnzTerminTage);
  Username.Text:=Strip(WFix.Username);

  Stl:=TStringList.Create;

  VorSicherung.Text:=Stri(Fix.FixData.VorgabeSicherung);
  VorTemperatur.Text:=Strip(Fix.FixData.VorgabeTemp);
  VorLagerort.Text:=Stri(Fix.FixData.VorgabeLagerort);
  VorSichtpruefung.Text:=Strip(Fix.FixData.VorgabeSicht);

  Stl.Clear;

  ReSpalteArtNr.Text:=Stri(Fix.FixData.RechForm1.ArtSpalte);  // Reform ab 27.04.07
  ReSpalteText.Text:=Stri(Fix.FixData.RechForm1.TextSpalte);
  ReSpalteMenge.Text:=Stri(Fix.FixData.RechForm1.MengeSpalte);
  ReSpalteEinheit.Text:=Stri(Fix.FixData.RechForm1.EinheitSpalte);
  ReSpalteEinzel.Text:=Stri(Fix.FixData.RechForm1.EinzelSpalte);
  ReSpalteRabattEur.Text:=Stri(Fix.FixData.RechForm1.RabattEuroSpalte);
  ReSpalteRabattProzent.Text:=Stri(Fix.FixData.RechForm1.RabattProzentSpalte);
  ReSpalteRabattEinrechnen.Checked:=Fix.FixData.RechForm1.RabattEinrechnen=1;
  ReSpalteEpverbergen.Checked:=Fix.FixData.RechForm1.EinzelVerbergen=1;
  ReSpalteAdrY.Text:=Stri(Fix.FixData.RechForm1.AdresseY);
  ReSpalteAdrX.Text:=Stri(Fix.FixData.RechForm1.AdresseX);
  ReAnzZ1.Text:=Stri(Fix.FixData.RechForm1.MaxZeilen1);
  ReAnzZ2.Text:=Stri(Fix.FixData.RechForm1.MaxZeilen2);

  {Stl.Clear;
  Stl.Add('0=Standard');
  for i:=1 to 99 do
    begin
      st:=Strip(Fix.FixData.Kategorie_[i]);
      if Length(st)>0
        then Stl.Add(Stri(i)+'='+st);
    end;
  Kategorien.Lines:=Stl; }
  Stl.Clear;
  Stl.Add('');
  Stl.AddStrings(Printer.Printers);
  //for i:=0 to Printer.Printers.Count-1 do
  //  Stl.Add(Strip(Printer.Printers[i]));
  Drucker1Box.Items:=Stl;
  Drucker2Box.Items:=Stl;
  Drucker3Box.Items:=Stl;
  Drucker4Box.Items:=Stl;
  cbxEtikettenDrucker.Items := Stl;
  cbxPA_Drucker.Items := Stl;
  Drucker1Box.ItemIndex:=-1;
  Drucker2Box.ItemIndex:=-1;
  Drucker3Box.ItemIndex:=-1;
  Drucker4Box.ItemIndex:=-1;
  cbxEtikettenDrucker.ItemIndex := -1;
  cbxPA_Drucker.ItemIndex := -1;
  for i:=0 to Stl.Count-1 do
    begin
      st:=Copy(Strip(Stl[i]),1,Sizeof(WFix.DruckerAnschluss[1]));

      if Strip(WFix.DruckerAnschluss[1])=st
        then Drucker1Box.ItemIndex:=i;

      if Strip(WFix.DruckerAnschluss[2])=st
        then Drucker2Box.ItemIndex:=i;

      if Strip(WFix.DruckerAnschluss[3])=st
        then Drucker3Box.ItemIndex:=i;

      if Strip(WFix.DruckerAnschluss[4])=st
        then Drucker4Box.ItemIndex:=i;

      if Strip(WFix.DruckerAnschluss[6])=st
        then cbxEtikettenDrucker.ItemIndex:=i;

      if Strip(WFix.DruckerAnschluss[7])=st
        then cbxPA_Drucker.ItemIndex:=i;
    end;


  Stl.Free;
  FormGrid.RowCount:=16;
  FormGrid.ColCount:=26;
  FormGrid.ColWidths[0]:=20;
  FormGrid.ColWidths[1]:=70;
  for i:=2 to 25 do
    FormGrid.ColWidths[i]:=65;
  FormGrid.Cells[0,0]:=gx('3186:lfd.');
  FormGrid.Cells[1,0]:=gx('3187:gültig ab');
  FormGrid.Cells[2,0]:=gx('3188:PB Dru-D1');
  FormGrid.Cells[3,0]:=gx('3189:PB Dru-D2');
  FormGrid.Cells[4,0]:=gx('3190:PB Dru-E1');
  FormGrid.Cells[5,0]:=gx('3191:PB Dru-E2');
  FormGrid.Cells[6,0]:=gx('3192:PB PDF-D1');
  FormGrid.Cells[7,0]:=gx('3193:PB PDF-D2');
  FormGrid.Cells[8,0]:=gx('3194:PB PDF-E1');
  FormGrid.Cells[9,0]:=gx('3195:PB PDF-E2');
  FormGrid.Cells[10,0]:=gx('3196:AI Dru-D1');
  FormGrid.Cells[11,0]:=gx('3197:AI Dru-D2');
  FormGrid.Cells[12,0]:=gx('3198:AI Dru-E1');
  FormGrid.Cells[13,0]:=gx('3199:AI Dru-E2');
  FormGrid.Cells[14,0]:=gx('3200:AI PDF-D1');
  FormGrid.Cells[15,0]:=gx('3201:AI PDF-D2');
  FormGrid.Cells[16,0]:=gx('3202:AI PDF-E1');
  FormGrid.Cells[17,0]:=gx('3203:AI PDF-E2');
  FormGrid.Cells[18,0]:=gx('3204:ZB Dru-D1');
  FormGrid.Cells[19,0]:=gx('3205:ZB Dru-D2');
  FormGrid.Cells[20,0]:=gx('3206:ZB Dru-E1');
  FormGrid.Cells[21,0]:=gx('3207:ZB Dru-E2');
  FormGrid.Cells[22,0]:=gx('3208:ZB PDF-D1');
  FormGrid.Cells[23,0]:=gx('3209:ZB PDF-D2');
  FormGrid.Cells[24,0]:=gx('3210:ZB PDF-E1');
  FormGrid.Cells[25,0]:=gx('3211:ZB PDF-E2');
  for i:=1 to 15 do
    begin
      FormGrid.Rows[i].Clear;
      FormGrid.Cells[0,i]:=Stri(i)+'.';
    end;
  for i:=1 to 15 do
    if Fix.FixData.FormularVerwaltung[i].gueltigab>0
      then
        begin
          FormGrid.Cells[1,i]:=DatumStri(Fix.FixData.FormularVerwaltung[i].gueltigab);
          FormGrid.Cells[2,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbDru.D1);
          FormGrid.Cells[3,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbDru.D2);
          FormGrid.Cells[4,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbDru.E1);
          FormGrid.Cells[5,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbDru.E2);
          FormGrid.Cells[6,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbPdf.D1);
          FormGrid.Cells[7,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbPdf.D2);
          FormGrid.Cells[8,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbPdf.E1);
          FormGrid.Cells[9,i]:=Stri(Fix.FixData.FormularVerwaltung[i].PbPdf.E2);
          FormGrid.Cells[10,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIDru.D1);
          FormGrid.Cells[11,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIDru.D2);
          FormGrid.Cells[12,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIDru.E1);
          FormGrid.Cells[13,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIDru.E2);
          FormGrid.Cells[14,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIPdf.D1);
          FormGrid.Cells[15,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIPdf.D2);
          FormGrid.Cells[16,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIPdf.E1);
          FormGrid.Cells[17,i]:=Stri(Fix.FixData.FormularVerwaltung[i].AIPdf.E2);
          FormGrid.Cells[18,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBDru.D1);
          FormGrid.Cells[19,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBDru.D2);
          FormGrid.Cells[20,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBDru.E1);
          FormGrid.Cells[21,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBDru.E2);
          FormGrid.Cells[22,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBPdf.D1);
          FormGrid.Cells[23,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBPdf.D2);
          FormGrid.Cells[24,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBPdf.E1);
          FormGrid.Cells[25,i]:=Stri(Fix.FixData.FormularVerwaltung[i].ZBPdf.E2);
        end;

  MaxIn:=0;
  SetFeld(Technisch,0,3);
  SetFeld(Netzwerk,0,3);
  SetFeld(NovellServer,0,3);
  SetFeld(HintergrundCheckbox,0,3);
  SetFeld(PiNeuaufbauen,0,3);
  SetFeld(BarcodePb,0,3);
  SetFeld(PaNrButton,0,3);
  SetFeld(UserName,0,0);
  SetFeld(eMailVerzeichnis,0,0);
  SetFeld(Drucker1Box,1,0);
  SetFeld(Drucker2Box,1,0);
  SetFeld(Drucker3Box,1,0);
  SetFeld(Drucker4Box,1,0);
  SetFeld(cbxEtikettenDrucker,1,0);
  SetFeld(cbxPA_Drucker,1,0);
  SetFeld(DruckerYOffset1,1,1);
  SetFeld(DruckerXOffset1,1,1);
  SetFeld(DruckerYOffset2,1,1);
  SetFeld(DruckerXOffset2,1,1);
  SetFeld(DruckerYOffset3,1,1);
  SetFeld(DruckerXOffset3,1,1);
  SetFeld(DruckerYOffset4,1,1);
  SetFeld(DruckerXOffset4,1,1);
  SetFeld(DruckerYOffset5,1,1);
  SetFeld(DruckerXOffset5,1,1);
  SetFeld(VorTemperatur,2,0);
  SetFeld(VorSichtpruefung,2,0);
  SetFeld(VorLagerort,2,3);
  SetFeld(VorSicherung,2,3);
  SetFeld(ReSpalteArtNr,3,3);
  SetFeld(ReSpalteText,3,3);
  SetFeld(ReSpalteMenge,3,3);
  SetFeld(ReSpalteEinheit,3,3);
  SetFeld(ReSpalteEinzel,3,3);
  SetFeld(ReSpalteRabattEur,3,3);
  SetFeld(ReSpalteRabattProzent,3,3);
  SetFeld(ReSpalteAdrY,3,3);
  SetFeld(ReSpalteAdrX,3,3);
  SetFeld(ReAnzZ1,3,3);
  SetFeld(ReAnzZ2,3,3);
  SetFeld(ReSpalteEpverbergen,3,3);
  SetFeld(ReSpalteRabattEinrechnen,3,3);
  SetFeld(FormGrid,4,9);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  TabPage.ActivePage:=TabTechnisch;
  ActiveControl:=OkButton;

  Show;
end;

procedure TSystemEinstellung.Checkinput(Sender: TObject; Control:integer);
var i,p,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=SaveButton then begin Fertig(Sender);  exit; end;
          if Sender=OkButton   then begin Fertig(Sender);  exit; end;
          if Sender=ErrButton  then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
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
          until (i<>InArr[AktIn].PageIndex) or (AktIn<=2);
          if AktIn=1 then AktIn:=MaxIn-1;
        end;
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
   210 : begin Fertig(Sender);  exit; end;
    27,
   220 : begin Abbruch(Sender); exit; end;
   216 : CheckJobChange(NetJobNr);
  end;
  p:=InArr[AktIn].PageIndex;
  if p>=0 then TabPage.ActivePageIndex:=p;
  if AktIn>0 then ActiveControl:=InArr[AktIn].Sender;
end;

procedure TSystemEinstellung.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);   // unerlaubte Zeichen umsetzen
end;

procedure TSystemEinstellung.MerkeKeyDown(Sender: TObject; var Key: Word;
                                     Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TSystemEinstellung.OnNewBrukerMail(DataSet: TDataSet);
begin
  Dataset['AngelegtVon'] := Calls.ZugriffKomplettName;
  Dataset['EmailTyp'] := TEmail.cEmailTyp[TEmail.TEmailTyp.Bruker];
  Dataset['Aktiv'] := 1;
end;

procedure TSystemEinstellung.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TSystemEinstellung.ButtonMouseDown(Sender: TObject;
                   Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DrButton then HardcopyClick(Sender);
             end;
   mbLeft  : begin
             end;
  end;
end;

procedure TSystemeinstellung.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TSystemeinstellung.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('3212:Systemdaten - Eingabe'));
end;

procedure TSystemeinstellung.HelpButtonClick(Sender: TObject);
begin
//  HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TSystemeinstellung.TabPageChange(Sender: TObject);
begin
  with TabPage do
    begin
      if ActivePage=TabTechnisch     then ActiveControl:=Technisch;
    end;
end;

procedure TSystemeinstellung.DrButtonClick(Sender: TObject);
var Sofortdruck : boolean;
    procedure Einzelliste;
        var Drucker : TDru;
        begin
          Drucker:=TDru.Create();
          with Drucker,Fix.FixData do
            begin
              Reset(0);
              StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
              PrintStand(gx('3213:System - Stammdaten'));
              PrintNewline;

              PrintWord(gx('3214:Technische Infos zeigen : '));
              if Technisch then PrintLine(gx('3215:ja')) else PrintLine(gx('3216:nein'));
              PrintWord(gx('3217:Netzwerk-Sperren nutzen : '));
              if Netzwerk  then PrintLine(gx('3218:ja')) else PrintLine(gx('3219:nein'));
              PrintWord(gx('3220:Novell-Netzwerkserver   : '));
              if NovellServer then PrintLine(gx('3221:ja')) else PrintLine(gx('3222:nein'));
              PrintNewline;
              RahmenXY(1,6,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
              PrintNewPage;
            end;
          if Sofortdruck
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;
begin
  Merke;
  SofortDruck:=false;  // nicht so dringend notwendig
  Einzelliste;
end;

procedure TSystemEinstellung.edArchivOrdnerExit(Sender: TObject);
begin
  if (Trim(edArchivOrdner.Text) = '')
  then exit;

  if not DirectoryExists(edArchivOrdner.Text)
  then LadisMessage(Format('"%s" existiert nicht!',[edArchivOrdner.Text]));
end;

procedure TSystemEinstellung.edBrukerOrdnerExit(Sender: TObject);
var
  mOrdner : string;
begin
  if (Trim(edBrukerOrdner.Text) = '')
  then exit;

  mOrdner := ExpandUNCFileName(edBrukerOrdner.Text);
  if not DirectoryExists(mOrdner)
  then LadisMessage(Format('"%s" existiert nicht!',[edBrukerOrdner.Text]));
end;

procedure TSystemEinstellung.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
end;

procedure TSystemEinstellung.SuchButtonClick(Sender: TObject);
begin
  OpenDialog1.InitialDir:=eMailVerzeichnis.Text;
  OpenDialog1.Title:=gx('3223:eMail-Verzeichnis suchen');
  OpenDialog1.Filter:=gx('3224:eMail-Anhänge |*.txt;*.rtf');
  OpenDialog1.FilterIndex:=0;
  OpenDialog1.FileName:=gx('3225:Anhang');
  OpenDialog1.Options:=[ofNoValidate,ofHideReadOnly];
  if OpenDialog1.Execute
    then eMailVerzeichnis.Text:=ExtractFilePath(OpenDialog1.FileName);
  ActiveControl:=eMailVerzeichnis;
end;


procedure TSystemEinstellung.Button1Click(Sender: TObject);
var fn : string;
    fRika : cardinal;
    procedure OpenComAnschluss;
    var i : integer;
        ComNr : string;
        ok : boolean;
        dc : Dcb;
        tiout : CommTimeOuts;
    begin
      ComNr:=Strip(WFix.DruckerAnschluss[5]);   // z.B. COM1
      fRika:=CreateFile(PChar(ComNr),
                     GENERIC_READ or GENERIC_WRITE,
                     FILE_SHARE_READ or FILE_SHARE_Write,
                     nil,
                     OPEN_EXISTING,
                     0, //FILE_FLAG_WRITE_THROUGH,
                     0);
      if fRika=INVALID_HANDLE_VALUE
        then
          begin
            fRika:=0;
            ZurInfo(sx1(gx('3226:Der Anschluss %1 konnte nicht geöffnet werden...'),ComNr));
            exit;
          end;
      if Copy(Ups(ComNr),1,3)='COM'
      then
      begin
       SetupComm(fRika,$6000,$100);
       repeat
        if GetCommState(fRika,dc)
          then
            begin
              dc.BaudRate:=9600;
              dc.ByteSize:=8;
              dc.Parity:=NOPARITY;
              dc.StopBits:=0; // 1 Stopbit
              dc.EvtChar:=#0;
              dc.XonLim:=$100;
              dc.XoffLim:=$5800;
              dc.Flags:=$01; // $01=binary, ohne $04=CTS-flow-control

              //BuildCommDCB(PChar('baud=115200 parity=N data=8 stop=1'#0),dc); Routine ist defekt
              dc.DCBlength:=Sizeof(dc);
              ok:=SetCommState(fRika,dc);
            end
          else ok:=false;
        if ok=false
          then
            begin
              WinClr(gx('3227:COM-Einstellung fehlgeschlagen'));
              WinSet(gx('3228:Die Einstellung des ')+ComNr+gx('3229:-Anschlusses ist fehlgeschlagen.'));
              WinSet(gx('3230:Erneut versuchen ? '));
              WinShowIcon(1,3,i);
              ok:=i<>0;
              if ok then begin CloseHandle(fRika); exit; end; // Aussprung
            end;
       until ok;
      end;

      tiout.ReadIntervalTimeout:=MAXDWORD; // speziell: ohne warten aus read zurück
      tiout.ReadTotalTimeoutMultiplier:=0;
      tiout.ReadTotalTimeoutConstant:=0;
      SetCommTimeouts(fRika,tiout);
      Delay(0);
    end;
    procedure CloseComAnschluss;
    begin
      if fRika<>0
        then CloseHandle(fRika);
    end;
    procedure SchreibeCom(st:astring);
    var i : integer;
        z : cardinal;
    begin
      if fRika=0 then exit;
      i:=Length(st);
      if i>0 then WriteFile(fRika,st[1],i,z,nil);
    end;
begin                         {##}
  fn:=Strip(WFix.DruckerAnschluss[5]);
  if Length(fn)=0 then exit;
  OpenComAnschluss;
  if Sender=Button1 then SchreibeCom('xa'#10);
  if Sender=Button2 then SchreibeCom('U'#10);
  if Sender=Button3
    then
      begin
        SchreibeCom('D14'#10);
        SchreibeCom('q290'#10);
        SchreibeCom('ZB'#10);
        SchreibeCom(#10'N'#10);
      end;
  CloseComAnschluss;
end;

procedure TSystemEinstellung.Button4Click(Sender: TObject);
var
  mFilename: string;
begin
  try
    mFilename := 'PDFCreator_Test.pdf';
//    fPDFCreator.Connect;
//    fPDFCreator.cShowOptionsDialog(false);
//    fPDFCreator.cShowLogfileDialog(false);
//    fPDFCreator.Disconnect;

  except
    on E: Exception do
      raise;
  end;
end;

{##}

procedure TSystemEinstellung.FormButtonClick(Sender: TObject);
var nr : integer;
    Prg : TTextEingabe;
begin
  Nr:=ValNr(InputBox(gx('3231:Formular bearbeiten'),gx('3232:Welches Formular möchten Sie bearbeiten (1-99)?'),''));
  if Nr in [1..99]
    then
      begin
        Application.CreateForm(TTextEingabe,Prg);
        Prg.Init(100+Nr);
      end;
end;

procedure TSystemEinstellung.FormTestButtonClick(Sender: TObject);
var Nr : integer;
    Drucker : TDru;
    Stl : TStringlist;
    procedure LoadKopfText_alt(var Stl:TStringlist; KopfNr:integer);
    var fn : string;
        fs : TFileStream;
    begin
      Stl.Clear;
      fn:=NormDirVz+'FORM'+Stri(KopfNr)+'.DES';   //##
      //if FileExists(fn)=false then fn:=NormDirVz+'LAFAKTU\KOPF'+Stri(KopfNr)+'.DES';
      if FileExists(fn)=false then exit;
      try
        fs:=TFileStream.Create(fn,fmShareDenyNone or fmOpenRead);
      except
        exit;
      end;
      Stl.LoadFromStream(fs);
      fs.Free;
    end;
    procedure BriefkopfInterpreter(var Stl:TStringlist; var Drucker:TDru); {##}
    var i,z : integer;
        LeftFlag,b1,b2 : boolean;
        x,y,dy,Stretchfaktor : real;
        Color,Gross,Style,Dick,Art,x1,x2,y1,y2 : integer;
        st,sh,Schrift,ImageName : string;
        Bitmap : TBitmap;
    begin
      LeftFlag:=true; Color:=0; Gross:=40; Style:=0; x:=1; y:=1; dy:=1;
      StretchFaktor:=4;
      Schrift:='COURIER NEW';
      Drucker.SetSchrift(40,0,0,'COURIER NEW');
      Drucker.SetStyle(-1,-1,-1);
      for z:=0 to Stl.Count-1 do
      begin
       st:=Stl[z];
       if Lefts(st,1)='#'
        then
        if Ups(Copy(st,1,5))='#REM '
         then  // nix machen
         else
          begin
            Delete(st,1,1);
            sh:=Strip(Ups(st));
            b1:=false; b2:=false;
            ImageName:='';
            while Length(sh)>0 do
             begin
              sh:=Strip(sh);
              i:=Pos(';',sh); if i=0 then i:=Length(sh)+1;
              st:=Copy(sh,1,i-1);
              Delete(sh,1,i);
              if Lefts(st,3)='XR='    then begin LeftFlag:=false; x:=Valr(Copy(st,4,15)); end;
              if Lefts(st,2)='X='     then begin LeftFlag:=true; x:=Valr(Copy(st,3,15)); end;
              if Lefts(st,2)='Y='     then y:=Valr(Copy(st,3,15));
              if Lefts(st,3)='DY='    then dy:=Valr(Copy(st,4,15));
              if Lefts(st,6)='COLOR=' then begin b1:=true; Color:=Vali(Copy(st,7,8)); end;
              if Lefts(st,2)='G='     then begin b1:=true; Gross:=Vali(Copy(st,3,3)); end;
              if Lefts(st,5)='TYPE='  then begin b1:=true; Schrift:=Copy(st,6,40); end;
              if Lefts(st,8)='STRETCH=' then StretchFaktor:=Valr(Copy(st,9,10));
              if Lefts(st,5)='BILD='  then ImageName:=Strip(Copy(st,6,50));
              if Lefts(st,6)='STYLE='
                then
                  begin
                    Style:=0; b2:=true;
                    if Pos('B',Copy(st,7,3))>0 then Style:=Style or 1;
                    if Pos('U',Copy(st,7,3))>0 then Style:=Style or 2;
                    if Pos('I',Copy(st,7,3))>0 then Style:=Style or 4;
                  end;
              if Lefts(st,7)='RAHMEN='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.RahmenXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,6)='LINIE='
                then
                  begin
                    Delete(st,1,6);
                    i:=Pos(',',st); x1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); x2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.DrawXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,7)='FLÄCHE='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Drucker.RechteckXY(x1,y1,x2,y2,Color);
                  end;
             end;
            if b1 then Drucker.SetSchrift(Gross,Color,0,Schrift);
            if b2
              then
                begin
                  Drucker.SetStyle(-1,-1,-1);
                  if (Style and 1)>0 then Drucker.SetStyle(1,0,0);
                  if (Style and 2)>0 then Drucker.SetStyle(0,1,0);
                  if (Style and 4)>0 then Drucker.SetStyle(0,0,1);
                end;
            if Length(ImageName)>0
              then
                begin
                  try
                    if Ups(Rights(ImageName,4))='.JPG'
                      then
                        try
                          Bitmap:=GetJpegBitmap(NormDirVz+ImageName,0,0) // Grafik in Originalgröße aus JPG laden
                        except
                          Bitmap:=nil;  // es gibt kein Bild
                        end
                      else
                        begin
                          Bitmap:=nil;
                          if FileExists(NormDirVz+ImageName)
                            then
                              try
                                Bitmap:=TBitmap.Create;
                                Bitmap.LoadFromFile(NormDirVz+ImageName)
                              except
                                FreeAndNil(Bitmap);
                              end;
                        end;
                    if Assigned(Bitmap)
                      then Drucker.BildXY(x,y,Bitmap,StretchFaktor);
                  finally
                    if Assigned(Bitmap) then Bitmap.Free;
                  end;
                end;
          end
        else
          begin
            if LeftFlag
              then Drucker.PrintXYreal(x,y,st)
              else
                begin
                  Drucker.PrintXYreal(x+1,y,'');
                  Drucker.PrintXYR(-1,-2,st);
                end;
            y:=y+dy;
          end;
      end;
    end;                                                                   {##}

begin
  Nr:=ValNr(InputBox(gx('3233:Formular drucken'),gx('3234:Welches Formular möchten Sie drucken (1-99)?'),''));
  if Nr in [1..99]
    then
      begin
        Stl:=TStringlist.Create;
        LoadKopfText(Stl,Nr);
        Drucker:=TDru.Create();
        Drucker.Reset(0);
        with Drucker do
          begin
            StartPage(2,0,0);
            BriefkopfInterpreter(Stl,Drucker);


            PrintNewPage;
            Preview;
          end;
        Drucker.Free;
        Stl.Free;
      end;
end;

procedure TSystemEinstellung.PaNrButtonClick(Sender: TObject);
var z : integer;
    PaNrFs : TFileStream;
    st : string;
begin
  if CheckZugriffT(29)=false then exit;
  st:=NormDirVz+'PANR.DES'; //##
  if FileExists(st)=false
    then
      begin
        PaNrFs:=TFileStream.Create(st,fmCreate or fmShareExclusive);
        z:=0;
        PaNrFs.Write(z,4);
        PaNrFs.Free;
      end;
  try
    PaNrFs:=TFileStream.Create(st,fmOpenReadWrite or fmShareExclusive);
    z:=0;
    PaNrFs.Read(z,4);
    st:=Stri(z);
  except
    ZurInfo(gx('3185:Auf die Prüfauftrag-Nr. für die Fakturierung kann nicht zugegriffen werden, weil sie gesperrt ist.'));
    Close;
    exit;
  end;
  st:=InputBoxE(gx('5423:Prüfauftrag-Nr. einstellen'),gx('5203:Letzte Prüfauftrag-Nr für die Faktu :'),st);
  z:=Vali(st);
  PaNrFs.Position:=0;
  PaNrFs.Write(z,4);
  PaNrFs.Free;
end;

end.
