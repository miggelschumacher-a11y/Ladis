unit uPbVersandForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uDBGridExtras,uInfoTextManager,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Data.DB, JvDataSource, Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors, Data.Bind.Components, Typen, JvSplitter, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, Vcl.Menus, JvMenus,
  uPbVersandManager, JvDBCombobox, Vcl.DBCGrids, JvEdit, Vcl.Buttons, JvExButtons, JvBitBtn, JvSplit, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, JvGroupBox, JvBaseDlg, JvSelectDirectory, JvRollOut,
  JvDBCheckBox, JvDBImage;

type
  TPbVersandForm = class(TForm)
      srcVersandDtl: TJvDataSource;
      popDatei: TJvPopupMenu;
      PBansehen1: TMenuItem;
      JvPanel1: TJvPanel;
      pnHeader: TJvPanel;
      pnMain: TJvPanel;
      JvDBNavigator1: TJvDBNavigator;
      PI: TLabel;
      btnOrdnerDurchSuchen: TButton;
      Label3: TLabel;
      btnVersenden: TJvBitBtn;
      JvPanel5: TJvPanel;
      grdDatei: TJvDBGrid;
      srcVersandMst: TJvDataSource;
      grdAnalyse: TDBCtrlGrid;
      Label5: TLabel;
      Label6: TLabel;
      Label7: TLabel;
      Label11: TLabel;
      DBText2: TDBText;
      DBText3: TDBText;
      DBText4: TDBText;
      DBText5: TDBText;
      Label1: TLabel;
      pnPB: TJvPanel;
      lbStatus: TLabel;
      Splitter: TJvSplitter;
      Label4: TLabel;
      edScanPI: TJvEdit;
      JvGroupBox2: TJvGroupBox;
      JvGroupBox3: TJvGroupBox;
      edOutOrdner: TJvEdit;
      Label2: TLabel;
      btnOutOrdner: TJvBitBtn;
      selOutOrdner: TJvSelectDirectory;
      JvBitBtn2: TJvBitBtn;
      JvBitBtn3: TJvBitBtn;
      JvBitBtn4: TJvBitBtn;
      JvBitBtn5: TJvBitBtn;
      btnAbschliessen: TJvBitBtn;
      JvPanel3: TJvPanel;
      DBMemo1: TDBMemo;
      DBText6: TDBText;
      DBMemo2: TDBMemo;
      DBText7: TDBText;
      JvPanel4: TJvPanel;
      Label8: TLabel;
      edArchiv: TJvEdit;
      btnArchiv: TJvBitBtn;
      selArchivOrdner: TJvSelectDirectory;
      edTemplateDE: TJvEdit;
      Label9: TLabel;
      btnTemplateDE: TJvBitBtn;
      OpenTemplateDialog: TFileOpenDialog;
      Label10: TLabel;
      edTemplateEN: TJvEdit;
      btnTemplateEN: TJvBitBtn;
      stbGrid: TJvStatusBar;
      btnAuswahlOk: TJvBitBtn;
      btnAuswahlNichtOk: TJvBitBtn;
      btnAuswahlEigeneMail: TJvBitBtn;
      btnAuswahlInEineMailProKunde: TJvBitBtn;
      cmbPI: TJvComboBox;
      cmbKunde: TJvComboBox;
      cmbDatei: TJvComboBox;
      cmbPB: TJvComboBox;
      btnZeigeFehler: TJvBitBtn;
      mnPI_Loeschen: TMenuItem;
      imgGenehmigt: TJvDBImage;
      btnGenehmigt: TJvBitBtn;
      PopupMenu1: TPopupMenu;
      PIffnen1: TMenuItem;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnOrdnerDurchSuchenClick(Sender: TObject);
    function grdAnalyseCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure btnVersendenClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure grdDateiDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure foMoved(Sender: TObject);
    procedure edPIxExit(Sender: TObject);
    procedure edDateiChange(Sender: TObject);
    procedure edDateiKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edPBExit(Sender: TObject);
    procedure PBansehen1Click(Sender: TObject);
    procedure edScanPIEnter(Sender: TObject);
    procedure edScanPIExit(Sender: TObject);
    procedure btnOutOrdnerClick(Sender: TObject);
    procedure JvBitBtn2Click(Sender: TObject);
    procedure JvBitBtn3Click(Sender: TObject);
    procedure JvBitBtn4Click(Sender: TObject);
    procedure JvBitBtn5Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnAbschliessenClick(Sender: TObject);
    procedure btnArchivClick(Sender: TObject);
    procedure btnTemplateDEClick(Sender: TObject);
    procedure edTemplateDEExit(Sender: TObject);
    procedure edArchivExit(Sender: TObject);
    procedure edScanPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edTemplateENExit(Sender: TObject);
    procedure btnTemplateENClick(Sender: TObject);
    procedure edOutOrdnerExit(Sender: TObject);
    procedure srcVersandMstUpdateData(Sender: TObject);
    procedure srcVersandDtlDataSetScrolled(Sender: TObject);
    procedure srcVersandMstDataChange(Sender: TObject; Field: TField);
    procedure grdDateiKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure grdDateiKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnAuswahlOkClick(Sender: TObject);
    procedure btnAuswahlNichtOkClick(Sender: TObject);
    procedure btnAuswahlEigeneMailClick(Sender: TObject);
    procedure btnAuswahlInEineMailProKundeClick(Sender: TObject);
    procedure grdDateiGetCellProps(Sender: TObject; Field: TField; AFont: TFont; var Background: TColor);
    procedure cmbKundeEnter(Sender: TObject);
    procedure cmbKundeChange(Sender: TObject);
    procedure btnZeigeFehlerClick(Sender: TObject);
    procedure grdAnalyseDblClick(Sender: TObject);
    procedure mnPI_LoeschenClick(Sender: TObject);
    procedure imgGenehmigtGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
    procedure grdDateiMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure imgGenehmigtMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure btnGenehmigtClick(Sender: TObject);
  private
    type
      TVersandFormOrdnerTyp = ( vsoOut, vsoArchiv, vsoTemplateDE, vsoTemplateEN);
  private
    const
      cGridDateiCol_Genehmigt = 7;
    var
      fPbVersandManager: TPbVersandManager;
      fMitarbeiterNr: Integer;
      fFrageOrdnerDurchsuchen: Boolean;
      fProgressbarData: TProgressbarHelper;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure OnShowPbVersandFehler(var Msg : TMessage); message cOnShowPbVersandFehler;
    procedure DoFilterAnalyse;
    procedure DoFilterDatei;
    procedure KalkGridPanel(aGrid: TDbCtrlGrid; aBreite, aHoehe: Integer);
    procedure CheckOutOrdner;
    procedure PruefeOutOrdner;
    procedure PruefeArchivOrdner;
    procedure PruefeOrdner(aEingabeFeld: TJvEdit; const aOrdnerDB: string; aOrdnerTyp: TVersandFormOrdnerTyp);
    procedure CheckData;
    procedure OrdnerDurchSuchen;
    procedure SetBooleanField(const aFieldName: string; aStatus: Boolean);
  protected
    procedure OnCheckVersandFormData(var Message: TMessage); message cOnCheckVersandFormData;
    procedure OnPruefePB(var Message: TMessage); message cOnPruefePB;
  public
    constructor Create(aOwner: TComponent; aPbVersandManager: TPbVersandManager); reintroduce;
    destructor Destroy; override;
    class procedure StaticShow(const aConnectionString: string; aPbVersandMananger: TPbVersandManager); static;
    class function StaticInstanceIsActive: Boolean; static;
    procedure PruefeGenehmigungen(aShowFehlerForm: Boolean);
  end;

implementation

uses
  TypInfo, uPruefsatz, Calls, uPbVersand, uMitarbeiterOrdner, Funktion, Sonstig, uPbAbschlussForm, uPbVersandMitarbeiterForm,
  System.IOUtils, uKonfig, uScan, uBasisAutoAction, uBasisThreads,  dSyncDB, Bemerkung,
  Vcl.Imaging.pngimage, uProbe, uFehler, uFehlerMemData, uProbenAnalyse, uException;

const
  cKachelHoehe = 95;
  cKachelBreite = 260;

{
************************************************************************************************************************************************************************************************************************************************** TPbVersandForm **************************************************************************************************************************************************************************************************************************************************
}
constructor TPbVersandForm.Create(aOwner: TComponent; aPbVersandManager: TPbVersandManager);
var
  mOrdner : string;
begin
  inherited Create(aOwner);
  fPbVersandManager := aPbVersandManager;
  fFrageOrdnerDurchsuchen := true;
  // Suche den OUT-Ordner mit der Mitarbeiter-Nummer des angemeldeten Ladis-Benutzers.
  if(Zugriff.Nummer = -1)and Main.prpDevMode then
    fMitarbeiterNr := 995
  else
    fMitarbeiterNr := Zugriff.Nummer;

  TMitarbeiterOrdnerData.StaticSucheOrdner(fMitarbeiterNr, TOrdnerTyp.otPruefbericht, mOrdner);
  edOutOrdner.Text := ExpandUNCFileName(Trim(mOrdner));

  grdDatei.AlternateRowColor := Typen.cAlternateRowColor;
  grdAnalyse.SelectedColor := Typen.cActiveRowBk;
  grdAnalyse.RowCount := 1;
  grdAnalyse.ColCount := 1;
  edScanPI.Height := 30;
  fPbVersandManager.MsgWin := Handle;
  edArchiv.Text := ExpandUNCFileName(Trim(TKonfig.StaticHoleArchivOrdner(Main.CurrentConString)));
  edTemplateDE.Text := TKonfig.StaticHoleTemplateFile(Main.CurrentConString,TSprache.Deutsch);
  edTemplateEN.Text := TKonfig.StaticHoleTemplateFile(Main.CurrentConString,TSprache.Englisch);

  srcVersandMst.DataSet := fPbVersandManager.VersandMst;
  srcVersandDtl.DataSet := fPbVersandManager.VersandDtl;
  fProgressbarData := TProgressbarHelper.Create(Handle);
end;

destructor TPbVersandForm.Destroy;
begin
  if Assigned(fProgressbarData)
  then begin
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
    FreeAndNil(fProgressbarData);
  end;

  srcVersandDtl.DataSet := nil;
  srcVersandMst.DataSet := nil;
  inherited Destroy;
end;

procedure TPbVersandForm.btnAbschliessenClick(Sender: TObject);
begin
//  if not Main.prpDevMode then
//    raise Exception.Create('Noch nicht fertig!');
  if (Trim(edArchiv.Text) = '') then
    raise EPbVersandManager.Create('Archiv-Ordner ist nicht gesetzt!');

  if not DirectoryExists(edArchiv.Text) then
    raise EPbVersandManager.CreateFmt('Archiv-Ordner "%s" exsitiert nicht!',[edArchiv.Text]);

  CheckOutOrdner;
  fPbVersandManager.ArchivOrdner := edArchiv.Text;
  fPbVersandManager.EmailTemplateDE := edTemplateDE.Text;
  fPbVersandManager.EmailTemplateEN := edTemplateEN.Text;
  TPbVersandMitarbeiterForm.StaticShow(self,fPbVersandManager);
  CheckData;
end;

procedure TPbVersandForm.btnArchivClick(Sender: TObject);
begin
  if selArchivOrdner.Execute(0) then begin
    edArchiv.Text := ExpandUNCFileName(Trim(selArchivOrdner.Directory));
    PruefeArchivOrdner;
  end;
end;

procedure TPbVersandForm.btnAuswahlEigeneMailClick(Sender: TObject);
begin
  SetBooleanField('EigeneEmail', true);
end;

procedure TPbVersandForm.btnAuswahlInEineMailProKundeClick(Sender: TObject);
begin
  SetBooleanField('EigeneEmail', false);
end;

procedure TPbVersandForm.btnAuswahlNichtOkClick(Sender: TObject);
begin
  SetBooleanField('Ok', false);
end;

procedure TPbVersandForm.btnAuswahlOkClick(Sender: TObject);
begin
  SetBooleanField('Ok', true);
end;

procedure TPbVersandForm.btnGenehmigtClick(Sender: TObject);
begin
  PruefeGenehmigungen(true (*ShowFehlerForm*) );
end;

procedure TPbVersandForm.btnOrdnerDurchSuchenClick(Sender: TObject);
begin
  OrdnerDurchSuchen;
  PruefeGenehmigungen(true (*ShowFehlerForm*) );
end;

procedure TPbVersandForm.btnOutOrdnerClick(Sender: TObject);
begin
  if selOutOrdner.Execute(0) then begin
    edOutOrdner.Text := ExpandUNCFileName(Trim(selOutOrdner.Directory));
    PruefeOutOrdner;
  end;
end;

procedure TPbVersandForm.btnTemplateDEClick(Sender: TObject);
begin
  if OpenTemplateDialog.Execute then begin
    edTemplateDE.Text := OpenTemplateDialog.FileName;
    PruefeOrdner(edTemplateDE, ExpandUNCFileName(TKonfig.StaticHoleTemplateFile(Main.CurrentConString, TSprache.Deutsch)), vsoTemplateDE);
  end;
end;

procedure TPbVersandForm.btnTemplateENClick(Sender: TObject);
begin
  if OpenTemplateDialog.Execute then begin
    edTemplateEN.Text := OpenTemplateDialog.FileName;
    PruefeOrdner(edTemplateEN, ExpandUNCFileName(TKonfig.StaticHoleTemplateFile(Main.CurrentConString, TSprache.Englisch)), vsoTemplateEN);
  end;
end;

procedure TPbVersandForm.btnVersendenClick(Sender: TObject);
begin
  fPbVersandManager.EmailTemplateDE := edTemplateDE.Text;
  fPbVersandManager.EmailTemplateEN := edTemplateEN.Text;
  TPbAbschlussForm.StaticShow(self,fPbVersandManager, TPbVersandStatus.pbvsNeu);
//  fFrageOrdnerDurchsuchen := false;
//  btnOrdnerDurchSuchen.Click;
//  fFrageOrdnerDurchsuchen := true;
end;

procedure TPbVersandForm.btnZeigeFehlerClick(Sender: TObject);
begin
 // Wenn die Checkliste leer ist, wird kein Prüfen ausgelöst.
 { TODO -ccOnShowPbVersandFehler : cOnShowPbVersandFehler }
  PostMessage(Handle,
              cOnShowPbVersandFehler,
              0,
              0);
end;

procedure TPbVersandForm.CheckData;
var
  mDateiListe : TStringlist;
  I: Integer;
  mNurDatei : string;
  mVersandList : TPbVersandListe;
  mOrgCmbDatei : string;
  mOrgCmbKunde : string;
  mOrgCmbPB : string;
  mOrgCmbPI : string;
begin
  mOrgCmbDatei := cmbDatei.Text;
  mOrgCmbKunde:= cmbKunde.Text;
  mOrgCmbPB := cmbPB.Text;
  mOrgCmbPI := cmbPI.Text;
  srcVersandMst.DataSet := nil;
  srcVersandDtl.DataSet := nil;
  mDateiListe := TStringlist.Create;
  mVersandList := TPbVersandListe.Create;
  try
    mDateiListe.Sorted := true;
    mDateiListe.Duplicates := TDuplicates.dupIgnore;
    fPbVersandManager.DbDataToDataset([pbvsNeu, pbvsVersendet,pbvsFertigFuerVersand], mDateiListe);
    fPbVersandManager.CheckFormDatasets(mDateiListe);
    cmbPI.Items.Clear;
    cmbPI.Items.Add('');
    cmbPI.ItemIndex := 0;
    cmbKunde.Items.Clear;
    cmbKunde.Items.Add('');
    cmbKunde.ItemIndex := 0;
    cmbDatei.Items.Clear;
    cmbDatei.Items.Add('');
    cmbDatei.ItemIndex := 0;
    cmbPB.Items.Clear;
    cmbPB.Items.Add('');
    cmbPB.ItemIndex := 0;
    fPbVersandManager.FuelleVersandListe([TPbVersandStatus.pbvsNeu,
                                          TPbVersandStatus.pbvsVersendet,
                                          TPbVersandStatus.pbvsFertigFuerVersand],
                                          [Zugriff.Nummer],
                                          mVersandList);

    for I := 0 to mVersandList.Count-1
    do begin
      if cmbPI.Items.IndexOf(IntToStr(mVersandList[i].PI)) = -1
      then cmbPI.Items.Add(IntToStr(mVersandList[i].PI));

      if (cmbPB.Items.IndexOf(mVersandList[i].PbMitVersion) = -1)
      and (Trim(mVersandList[i].PbMitVersion) <> '')
      then cmbPB.Items.Add(mVersandList[i].PbMitVersion);

      if (cmbKunde.Items.IndexOf(mVersandList[i].KundeName) = -1)
      and (Trim(mVersandList[i].KundeName) <> '')
      then cmbKunde.Items.Add(mVersandList[i].KundeName);

      mNurDatei := Trim(TPath.GetFileName(TPbVersand(mVersandList[i]).Datei));
      if (cmbDatei.Items.IndexOf(mNurDatei) = -1)
      and (mNurDatei <> '')
      then cmbDatei.Items.Add(mNurDatei);
    end; //for
  finally
    mVersandList.Free;
    mDateiListe.Free;
  end;
  // Datasets wieder an die Sourcen koppeln.
  srcVersandMst.DataSet := fPbVersandManager.VersandMst;
  srcVersandDtl.DataSet := fPbVersandManager.VersandDtl;
  cmbDatei.Text := mOrgCmbDatei;
  cmbKunde.Text := mOrgCmbKunde;
  cmbPB.Text := mOrgCmbPB;
  cmbPI.Text := mOrgCmbPI;
  DoFilterDatei;
  DoFilterAnalyse;
  BringToFront;
end;

procedure TPbVersandForm.CheckOutOrdner;
var
  mOrdner : string;
begin
  TMitarbeiterOrdnerData.StaticSucheOrdner(fMitarbeiterNr, TOrdnerTyp.otPruefbericht, mOrdner);
  fPbVersandManager.OutOrdner := ExpandUNCFileName(Trim(mOrdner));
  edOutOrdner.Text := fPbVersandManager.OutOrdner;

  Main.PbVersandOrdner.QuellOrdner := fPbVersandManager.OutOrdner;

  if(edOutOrdner.Text = '')then
    raise EPbVersandManager.Create('OUT-Ordner ist nicht gesetzt!');

  if not DirectoryExists(trim(edOutOrdner.Text))then
    raise EPbVersandManager.CreateFmt('OUT-Ordner "%s" nicht gefunden!',[edOutOrdner.Text]);
end;

procedure TPbVersandForm.cmbKundeChange(Sender: TObject);
begin
  DoFilterDatei;
end;

procedure TPbVersandForm.cmbKundeEnter(Sender: TObject);
begin
  DoFilterDatei;
end;

procedure TPbVersandForm.DoFilterAnalyse;
var
  s : string;
begin
  if not Assigned(grdAnalyse.DataSource.DataSet) then
    exit;

  grdAnalyse.DataSource.DataSet.DisableControls;
  try
    grdAnalyse.DataSource.DataSet.Filtered := false;
    grdAnalyse.DataSource.DataSet.Filter := '';
    if (Trim(cmbPI.Text) = '')
    and (Trim(cmbPB.Text) = '') then
//    and (TPruefStatus(grdAnalyse.DataSource.DataSet.FieldByname('Status').AsInteger) = TPruefStatus.paAll) then
      exit;

    s := '';
    if (Trim(cmbPB.Text) <> '')then
      s := s + '(PBmitVersion = ' + QuotedStr(Trim(cmbPB.Text)) + ')';

    if (Trim(cmbPI.Text) <> '')then begin
      if (s <> '') then
        s := s + ' and ';
      s := s + '(PI = ' + Trim(cmbPI.Text) + ')';
    end;

    grdAnalyse.DataSource.DataSet.Filter := s;
    grdAnalyse.DataSource.DataSet.Filtered := true;
  finally
    grdAnalyse.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPbVersandForm.DoFilterDatei;
var
  s : string;
  I: Integer;
begin
  cmbPI.Color := clWhite;
  cmbPB.Color := clWhite;
  cmbDatei.Color := clWhite;
  cmbKunde.Color := clWhite;

  if not Assigned(grdDatei.DataSource.DataSet)
  then  exit;

  s := '';
  grdDatei.DataSource.DataSet.DisableControls;
  try
    grdDatei.DataSource.DataSet.Filtered := false;
    //Der Filter für das Master Grid ist jetzt abgeschaltet.
    //Jeder Eintrag im Grid entspricht einer Datei.
    //Wenn diese Dateien versendet wurden, müssen die entsprechenden Grid Zeilen mit dem Status versehen werden.
    //Das passiert normalerweise unmittelbar, wenn der Versand für die entsprechende Datei abgeschlossen wurde.
    //Das heißt, wenn der Anwender in Outlook auf dem Sendebutton klickt, wird die entsprechende Aktion durchgeführt.
    //Da Outlook aber asynchron aufgerufen wird, also der Anwender während die Email zusammengestellt wird,
    //weiterarbeiten kann, ist es möglich, dass die Einträge im Grid für die Datenzeilen gefiltert sind.
    //Dann kann der Status für die Zeile nicht sofort gesetzt werden.
    //Deshalb wird der Dateiname, der ja einer Zeile entspricht, in die Liste „MstVersendetListe“ kopiert,
    //die hier jetzt nach dem Abschalten des Filters abgearbeitet wird.
    //Siehe TPbEmailVersand.OnMailSend(Sender: TObject; var Cancel: WordBool);

//    fPbVersandManager.DoLocked(procedure
//                               var i :integer;
//                               begin
//                                 for I := 0 to fPbVersandManager.MstVersendetListe.Count- 1
//                                 do fPbVersandManager.SetzeStatusVersandMst(fPbVersandManager.MstVersendetListe[i], TPbVersandStatus.pbvsVersendet);
//                                 fPbVersandManager.MstVersendetListe.Clear;
//
//                                 for I := 0 to fPbVersandManager.MstVerworfeneListe.Count- 1
//                                 do fPbVersandManager.SetzeStatusVersandMst(fPbVersandManager.MstVerworfeneListe[i], TPbVersandStatus.pbvsNeu);
//                                 fPbVersandManager.MstVerworfeneListe.Clear;
//                               end);

    grdDatei.DataSource.DataSet.Filter := '';

    if (Trim(cmbDatei.Text) <> '')
    then s := '(Datei like ' +  QuotedStr( '%' + Trim(cmbDatei.Text) + '%') + ')';

    if (Trim(cmbKunde.Text) <> '')
    then begin
      if(Trim(s) <> '')
      then s := s + ' and ';

      s := s + '(Kundename like ' +  QuotedStr( '%' + Trim(cmbKunde.Text) + '%') + ')';
    end;

    grdDatei.DataSource.DataSet.Filter := s;
    grdDatei.DataSource.DataSet.Filtered := (Trim(s) <> '');
  finally
    grdDatei.DataSource.DataSet.EnableControls;
    if grdDatei.DataSource.DataSet.Filtered then begin

      if (Trim(cmbDatei.Text) <> '') then
        cmbDatei.Color := Typen.cActiveRowBk;

      if (Trim(cmbKunde.Text) <> '') then
        cmbKunde.Color := Typen.cActiveRowBk;
    end;
  end;
  pnPB.Visible := not grdDatei.DataSource.DataSet.IsEmpty;
  Splitter.Visible := not grdDatei.DataSource.DataSet.IsEmpty;
end;

procedure TPbVersandForm.edArchivExit(Sender: TObject);
begin
  if edArchiv.Modified then
    PruefeArchivOrdner;
  edArchiv.Modified := false;
end;

procedure TPbVersandForm.edDateiChange(Sender: TObject);
begin
  DoFilterDatei;
end;

procedure TPbVersandForm.edDateiKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then begin
    Key := 0;
    SelectNext(Self as TWinControl, True, false);
  end;
end;

procedure TPbVersandForm.edOutOrdnerExit(Sender: TObject);
begin
  if edOutOrdner.Modified
  then PruefeOutOrdner;
  edOutOrdner.Modified := false;
end;

procedure TPbVersandForm.edPBExit(Sender: TObject);
var
  mFindList: TPbVersandListe;
  I: Integer;
  s : string;
begin
  cmbPB.Color := clWhite;

  if not Assigned(grdDatei.DataSource.DataSet)
  then exit;

  if not (Length(cmbPB.Text) in [10,11])
  then begin
    DoFilterDatei;
    DoFilterAnalyse;
    exit;
  end;

  mFindList:= TPbVersandListe.Create;
  try
    grdDatei.DataSource.DataSet.DisableControls;
    grdDatei.DataSource.DataSet.Filtered := false;
    grdDatei.DataSource.DataSet.Filter := '';

    if fPbVersandManager.VersandListe.FindPB(cmbPB.Text,mFindList)
    then begin
      grdDatei.DataSource.DataSet.Filter := '';
      s := '';

      for I := 0 to mFindList.Count-1
      do begin
        if (Trim(s) <> '')
        then s := s + Format(' or (NurDateiname = %s)',[QuotedStr(TPath.GetFileName(TPbVersand(mFindList[i]).Datei))])
        else s := s + Format('(NurDateiname = %s)',[QuotedStr(TPath.GetFileName(TPbVersand(mFindList[i]).Datei))]);
      end;

      grdDatei.DataSource.DataSet.Filter := s;
      grdDatei.DataSource.DataSet.Filtered := (Trim(grdDatei.DataSource.DataSet.Filter) <> '');
      if grdDatei.DataSource.DataSet.Filtered
      then begin
        cmbPB.Color := Typen.cActiveRowBk;
        cmbDatei.Color := clWhite;
        cmbPI.Color := clWhite;
        cmbKunde.Color := clWhite;
        DoFilterAnalyse;
      end;
    end
    else begin
      DoFilterDatei;
      LadisMessage(Format('PB %s nicht gefunden!',[cmbPB.Text]));
    end;
  finally
    mFindList.Free;
    grdDatei.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPbVersandForm.edPIxExit(Sender: TObject);
var
  mPI : Int64;
  mFindList: TPbVersandListe;
  I: Integer;
  s : string;
begin
  if not Assigned(grdDatei.DataSource.DataSet) then
    exit;

  cmbPI.Color := clWhite;
  mFindList:= TPbVersandListe.Create;
  try
    if(cmbPI.ItemIndex > -1)
    then TryStrToInt64(cmbPI.Items[cmbPI.ItemIndex], mPI);

    if (mPI = 0) or (Length(cmbPI.Items[cmbPI.ItemIndex]) <> 10)
    then begin
      if (Trim(cmbPI.Text) = '')
      then begin
        DoFilterDatei;
        DoFilterAnalyse;
      end;
      exit;
    end;

    grdDatei.DataSource.DataSet.DisableControls;
    grdDatei.DataSource.DataSet.Filtered := false;
    grdDatei.DataSource.DataSet.Filter := '';

    if fPbVersandManager.VersandListe.FindPI(mPI,mFindList)
    then begin
      grdDatei.DataSource.DataSet.Filter := '';
      s := '';
      for I := 0 to mFindList.Count-1
      do begin
        if (Trim(s) <> '') then
          s := s + Format(' or (NurDateiname = %s)',[QuotedStr(TPath.GetFileName(TPbVersand(mFindList[i]).Datei))])
        else
          s := s + Format('(NurDateiname = %s)',[QuotedStr(TPath.GetFileName(TPbVersand(mFindList[i]).Datei))]);
      end;
      grdDatei.DataSource.DataSet.Filter := s;
      grdDatei.DataSource.DataSet.Filtered := (Trim(grdDatei.DataSource.DataSet.Filter) <> '');
      if grdDatei.DataSource.DataSet.Filtered
      then begin
        cmbPI.Color := Typen.cActiveRowBk;
        cmbDatei.Color := clWhite;
        cmbPB.Color := clWhite;
        cmbKunde.Color := clWhite;
      end;
    end
    else begin
      DoFilterDatei;
      LadisMessage(Format('PI %d nicht gefunden!',[mPI]));
    end;
  finally
    mFindList.Free;
    grdDatei.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPbVersandForm.edScanPIEnter(Sender: TObject);
begin
  edScanPI.Clear;
  edScanPI.Font.Color := clBlack;
  edScanPI.Color := clWhite;
end;

procedure TPbVersandForm.edScanPIExit(Sender: TObject);
var
  mPI : Int64;
  mInfoListe : TStringlist;
  s,s1 : string;
  mUlfd: integer;
begin
  s1 := Trim(Trim(edScanPi.Text));
  if (Length(s1) >= 10) then begin
    if (Length(s1) > 10) then
      TScan.StaticEvalScan(s1,s, mUlfd)
    else
      s := s1;

    CheckOutOrdner;
    TryStrToInt64(s,mPI);
    Enabled := false;
    mInfoListe := TStringlist.Create;
    try
      fPbVersandManager.ProcessScanPI(edOutOrdner.Text, mPI, mInfoListe);
      if mInfoListe.Count > 0 then
        LadisMessage(mInfoListe.Text);
    finally
      mInfoListe.Free;
      Enabled := true;
    end;

    pnPB.Visible := true;
    Splitter.Visible := true;
    KalkGridPanel(grdAnalyse, cKachelBreite, cKachelHoehe);
    Refresh;
    DoFilterAnalyse;
    edScanPI.Clear;
    if not edScanPI.Focused then
      edScanPI.SetFocus;
  end;//if
  edScanPI.Color := clMoneyGreen;
end;

procedure TPbVersandForm.edScanPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) then begin
    Key := 0;
    FindNextControl(edScanPI,True,True,True);
    edScanPIExit(sender);
  end;
end;

procedure TPbVersandForm.edTemplateDEExit(Sender: TObject);
begin
  if edTemplateDE.Modified then
    PruefeOrdner(edTemplateDE, ExpandUNCFileName(TKonfig.StaticHoleTemplateFile(Main.CurrentConString, TSprache.Deutsch)), vsoTemplateDE);
  edTemplateDE.Modified := false;
end;

procedure TPbVersandForm.edTemplateENExit(Sender: TObject);
begin
  if edTemplateEN.Modified then
    PruefeOrdner(edTemplateEN, ExpandUNCFileName(TKonfig.StaticHoleTemplateFile(Main.CurrentConString, TSprache.Englisch)), vsoTemplateEN);
  edTemplateEN.Modified := false;
end;

procedure TPbVersandForm.foMoved(Sender: TObject);
begin
  KalkGridPanel(grdAnalyse, cKachelBreite, cKachelHoehe);
end;

procedure TPbVersandForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  fPbVersandManager.MsgWin := 0;
end;

procedure TPbVersandForm.FormResize(Sender: TObject);
begin
  KalkGridPanel(grdAnalyse, cKachelBreite, cKachelHoehe);
end;

procedure TPbVersandForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

function TPbVersandForm.grdAnalyseCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  result := false;
  if SameText(Field.FieldName, 'Ok')
  or SameText(Field.FieldName, 'EigeneEmail') then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TPbVersandForm.grdAnalyseDblClick(Sender: TObject);
begin
  if (srcVersandDtl.DataSet.FieldByName('PI').AsLargeInt> 0)
  then PostMessage( Application.MainFormHandle,
                    cOnShowProbe,
                    srcVersandDtl.DataSet.FieldByName('PI').AsLargeInt,
                    srcVersandDtl.DataSet.FieldByName('Ulfd').AsInteger);
end;

procedure TPbVersandForm.grdDateiDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
var
  mImage: TPngImage;
begin
  TDBGridExtras.StaticDrawRow(grdDatei,Rect,Column.Field, Typen.cActiveRowBk,State,['Ok','EigeneEmail']);

  if(Column.Field.FieldName = 'Genehmigt')
  then begin
    mImage:= TPngImage.Create;
    try
      if(grdDatei.DataSource.DataSet.FieldByName('Genehmigt').AsInteger = 1)
      then mImage.LoadFromFile(NormDirVz + 'icons\flag_green.png')
      else mImage.LoadFromFile(NormDirVz + 'icons\flag_red.png');

      grdDatei.Canvas.Draw(Rect.Left + (Rect.Right - Rect.Left) div 2 - mImage.Width div 2, Rect.Top, mImage);
    finally
      mImage.Free;
    end;
  end;
end;

procedure TPbVersandForm.grdDateiGetCellProps(Sender: TObject; Field: TField; AFont: TFont; var Background: TColor);
begin
  if(grdDatei.SelectedRows.CurrentRowSelected)then
    aFont.Color := clblue;
end;

procedure TPbVersandForm.grdDateiKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ((Key = VK_CONTROL)or(Key = VK_SHIFT))  then
    grdDatei.Options := grdDatei.Options - [dgEditing] + [dgRowSelect,dgMultiSelect];
end;

procedure TPbVersandForm.grdDateiKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = [])then
    grdDatei.Options := grdDatei.Options + [dgEditing] - [dgRowSelect,dgMultiSelect];
end;

procedure TPbVersandForm.grdDateiMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  mCol, mRow : integer;
begin
  grdDatei.MouseToCell(x,y,mCol, mRow);

  if (mCol = cGridDateiCol_Genehmigt)
  then grdDatei.Hint := 'Genehmigt'
  else grdDatei.Hint := '';

  Application.ActivateHint(Mouse.CursorPos);
end;

procedure TPbVersandForm.imgGenehmigtGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
var
  mImage: TPngImage;
  mImageStream : TMemoryStream;
begin
  GraphicClass := TPngImage;
  mImage:= TPngImage.Create;
  mImageStream := TMemoryStream.Create;
  try
//    if(grdAnalyse.DataSource.DataSet.FieldByName('Genehmigt').AsInteger = 1)
//    then mImage.LoadFromFile(NormDirVz + 'icons\flag_green.png')
//    else mImage.LoadFromFile(NormDirVz + 'icons\flag_red.png');

//    if(grdAnalyse.DataSource.DataSet.FieldByName('Genehmigt').AsInteger = 1)
//    then TJvDBImage(sender).Picture.LoadFromFile(NormDirVz + 'icons\flag_green.png')
//    else TJvDBImage(sender).Picture.LoadFromFile(NormDirVz + 'icons\flag_red.png');


//    grdAnalyse.DataSource.DataSet.Edit;
//    mImage.SaveToStream(mImageStream);
//    grdAnalyse.DataSource.DataSet.Edit;
//    TBlobField(grdAnalyse.DataSource.DataSet.FieldByName('GenehmigtImg')).LoadFromStream(mImageStream);
//    grdAnalyse.DataSource.DataSet.Post;
  finally
    mImageStream.Free;
    mImage.Free;
  end;
end;

procedure TPbVersandForm.imgGenehmigtMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  imgGenehmigt.ShowHint := false;
  if (srcVersandDtl.Dataset.FieldByName('Genehmigt').AsInteger = 1)
  then imgGenehmigt.Hint := 'Genehmigt'
  else imgGenehmigt.Hint := 'Nicht genehmigt';
  imgGenehmigt.ShowHint := true;
//  Application.ActivateHint(Mouse.CursorPos);
end;

procedure TPbVersandForm.JvBitBtn2Click(Sender: TObject);
begin
  fPbVersandManager.SetAlleOk(true);
end;

procedure TPbVersandForm.JvBitBtn3Click(Sender: TObject);
begin
  fPbVersandManager.SetAlleOk(false);
end;

procedure TPbVersandForm.JvBitBtn4Click(Sender: TObject);
begin
  fPbVersandManager.SetAlleEigeneMail(true);
end;

procedure TPbVersandForm.JvBitBtn5Click(Sender: TObject);
begin
  fPbVersandManager.SetAlleEigeneMail(false);
end;

procedure TPbVersandForm.KalkGridPanel(aGrid: TDbCtrlGrid; aBreite, aHoehe: Integer);
begin
  if not aGrid.Visible then
    exit;

  aGrid.RowCount := (aGrid.Height div aHoehe);
  aGrid.ColCount := (aGrid.Width div aBreite);
end;

procedure TPbVersandForm.mnPI_LoeschenClick(Sender: TObject);
begin
  if grdAnalyse.DataSource.DataSet.IsEmpty
  then begin
    LadisMessage('Konnte keine PI finden!');
    exit;
  end;//if

  if LadisJaNein(Format('Alle Datensätze im Grid mit der PI%s löschen?',[grdAnalyse.DataSource.DataSet.FieldByName('PI').AsString]))
  then begin
    fPbVersandManager.PI_Loeschen(grdAnalyse.DataSource.DataSet.FieldByName('PI').AsLargeInt, fMitarbeiterNr);
    CheckData;
  end;
end;

procedure TPbVersandForm.OnAftershow(var Msg : TMessage);
var
  mErster : Boolean;
begin
  mErster := true;
  try
    pnHeader.Enabled := false;
    repeat
      if (WaitForSingleObject(fPbVersandManager.DurchsuchenLaeuftEvent, 500) <> WAIT_OBJECT_0)
      then begin
        if not Assigned(fProgressbarData)
        then exit;

        if mErster
        then begin
          mErster := false;
          fProgressbarData.Info := 'Durchsuchen läuft noch im Hintergrund';
          fProgressbarData.Max := 0;
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
        end;//if
        fProgressbarData.UntenText := fPbVersandManager.KomplettTimeInfo;
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
      end
      else break;
    until false;
  finally
    pnHeader.Enabled := true;
    if Assigned(fProgressbarData)
    then SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
  end;

  fPbVersandManager.MitInfo := true;
  CheckData;
  PruefeGenehmigungen(false (* Fehlerform nicht öffnen *));

//  if (WaitForSingleObject(fPbVersandManager.DurchsuchenLaeuftEvent, 0) = WAIT_OBJECT_0)
//  then begin
//  end else
//    LadisMessage('Der Ordner wird schon in einem Hintergrund-Prozess durchsucht'+#13#10+'Bitte warten,'#13#10+'bis der Vorgang beendet ist!');
end;

procedure TPbVersandForm.OnCheckVersandFormData(var Message: TMessage);
begin
  CheckData;
end;

procedure TPbVersandForm.OnPruefePB(var Message: TMessage);
begin
  PruefeGenehmigungen( true (*ShowFehlerForm*) );
end;

procedure TPbVersandForm.OnShowPbVersandFehler(var Msg : TMessage);
begin
  fPbVersandManager.ShowFehler(self);
end;

procedure TPbVersandForm.OrdnerDurchSuchen;
const cMitInfo = true;
var
  mInfoListe: TStringList;
begin
  CheckOutOrdner;
  if fFrageOrdnerDurchsuchen and (MessageDlg('Ordner jetzt durchsuchen?',mtConfirmation,[mbYes,mbNo],0) = mrNo)
  then exit;

  Splitter.Visible := false;
  pnPB.Visible := false;
  grdDatei.DataSource.DataSet.Filtered := false;
  mInfoListe := TStringList.Create();
  Enabled := false;
  try
    // Datasets von den Sourcen lösen.
    // Läuft so schneller.
    srcVersandMst.DataSet := nil;
    srcVersandDtl.DataSet := nil;
    grdDatei.Refresh;
    Application.ProcessMessages;
    fPbVersandManager.OrdnerDurchsuchen(edOutOrdner.Text, cMitInfo);
    // Datasets wieder an die Sourcen koppeln.
    srcVersandMst.DataSet := fPbVersandManager.VersandMst;
    srcVersandDtl.DataSet := fPbVersandManager.VersandDtl;
    grdDatei.DataSource.DataSet.First;
    CheckData();

    if (mInfoListe.Count > 0)
    then LadisMessage(mInfoListe.Text);

  finally
    mInfoListe.Free;
    Splitter.Visible := true;
    KalkGridPanel(grdAnalyse, cKachelBreite, cKachelHoehe);
    Refresh;
    Enabled := true;
  end;
end;

procedure TPbVersandForm.PBansehen1Click(Sender: TObject);
begin
  try
    fPbVersandManager.ShowDoc(Self,
                              fPbVersandManager.LokalOut,
                              srcVersandMst.DataSet.FieldByName('Datei').AsString);
  except
    on E: EDateiNichtgefunden
    do fPbVersandManager.ShowDoc(Self,
                                 fPbVersandManager.OutOrdner,
                                 srcVersandMst.DataSet.FieldByName('Datei').AsString);
  end;
end;

procedure TPbVersandForm.PruefeArchivOrdner;
begin
  PruefeOrdner(edArchiv, ExpandUNCFileName(TKonfig.StaticHoleArchivOrdner(Main.CurrentConString)), vsoArchiv);
end;

procedure TPbVersandForm.PruefeGenehmigungen(aShowFehlerForm: Boolean);
var
  mOk: Boolean;
  mAlleGenehmigtInDatei: Boolean;
  mVersandCheckList: TVersandCheckList;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
begin
  mVersandCheckList := TVersandCheckList.Create();
  fPbVersandManager.PbVersandFehler.Clear;
  Enabled := false;
  mProbe := TProbe.Create();
  try
    grdDatei.DataSource.DataSet.First;
    while not grdDatei.DataSource.DataSet.Eof
    do begin
      mAlleGenehmigtInDatei := false;
      grdAnalyse.DataSource.DataSet.First;
      if not fPbVersandManager.PruefeGenehmigungen(
                                     grdAnalyse.DataSource.DataSet,
                                     // TCheckEinenVersandFn
                                     function(aProbe: TProbe; aVersandCheck: TVersandCheck; const aPbNrText:string):Boolean
                                     begin
                                       result := fPbVersandManager.CheckEinenVersand(grdAnalyse.DataSource.DataSet.FieldByname('PI').AsLargeInt,
                                                                                     aPbNrText,
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('PB').AsString,
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('AnalyseNr').AsInteger,
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('AnalyseName').AsString,
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('KundeNr').AsInteger,
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('KundeName').AsString,
                                                                                     TPath.GetFileName(grdAnalyse.DataSource.DataSet.FieldByname('Datei').AsString),
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('ID').AsInteger,
                                                                                     grdAnalyse.DataSource.DataSet.FieldByname('Ulfd').AsInteger,
                                                                                     false, //BrukerFehlt
                                                                                     aProbe,
                                                                                     aVersandCheck
                                                                                     );
                                     end,
                                     // TAddFehlerFn
                                     procedure(aVersandFehler: IFehler; aFehlerInfo: TStringlist)
                                     begin
                                        aVersandFehler.AddFehler(grdAnalyse.DataSource.DataSet.FieldByname('PI').AsLargeInt,
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('PB').AsString,
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('AnalyseNr').AsInteger,
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('AnalyseName').AsString,
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('KundeNr').AsInteger,
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('KundeName').AsString,
                                                                 aFehlerInfo.Text,
                                                                 TPath.GetFileName(grdAnalyse.DataSource.DataSet.FieldByname('Datei').AsString),
                                                                 false, // Ok
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('ID').AsInteger,
                                                                 grdAnalyse.DataSource.DataSet.FieldByname('Ulfd').AsInteger,
                                                                 aVersandFehler.FehlerMemData.LocatePB(grdAnalyse.DataSource.Dataset.FieldByname('PB').AsString),
                                                                 fhlGenehmigung
                                                                 );
                                     end,
                                     // TPruefeEineGenehmigungFn
                                     function(aProbe: TProbe):Boolean
                                     var
                                       mLadisProbe: ProbenType;
                                     begin
                                       // Prüfen, ob im die Genehmigunden im Portal geändert wurden.
                                       mLadisProbe := aProbe.LadisProbe;
                                       TSyncData.StaticSyncGenehmigungPruefAuftraege(mLadisProbe,grdAnalyse.DataSource.DataSet.FieldByname('Ulfd').AsInteger);
                                       aProbe.LadisProbe := mLadisProbe;
                                       result := aProbe.Genehmigt(grdAnalyse.DataSource.DataSet.FieldByname('Ulfd').AsInteger);
                                     end,
                                     mVersandCheckList,
                                     // TSucheVersandCheckFn
                                     function (aDataset: TDataset; aVersandCheckList: TVersandCheckList):TVersandCheck
                                     var
                                       mFindVersandCheckList: TVersandCheckList;
                                     begin
                                       mFindVersandCheckList:= TVersandCheckList.Create;
                                       try
                                         if not aVersandCheckList.FindPB(aDataset.FieldByname('PB').AsString, mFindVersandCheckList)
                                         then begin
                                           result := TVersandCheck.Create(aDataset.FieldByname('PB').AsString);
                                           aVersandCheckList.Add(result);
                                         end
                                         else result := TVersandCheck(mFindVersandCheckList[0]);
                                       finally
                                         mFindVersandCheckList.Free;
                                       end;
                                     end
                                     ) // PruefeGenehmigungen
      then mOk := false
      else mAlleGenehmigtInDatei := true;

      grdAnalyse.DataSource.DataSet.First;
      while not grdAnalyse.DataSource.DataSet.Eof
      do begin
        if mProbe.LoadProbePerPB(grdAnalyse.DataSource.DataSet.FieldByName('PB').AsString)
        then begin
          mLadisProbe := mProbe.LadisProbe;
          grdAnalyse.DataSource.DataSet.Edit;
//          grdAnalyse.DataSource.DataSet.FieldByName('Bemerkung').AsString := GetStrEx(mLadisProbe.Infos, Length(mLadisProbe.Infos));
          grdAnalyse.DataSource.DataSet.FieldByName('Bemerkung').AsString :=  BemerkungFileOpen(mLadisProbe, false);
          grdAnalyse.DataSource.DataSet.FieldByName('BemerkungPbWesen').AsString := GetStrEx(mLadisProbe.PaBemerkung, Length(mLadisProbe.PaBemerkung));
        end;//if
        grdAnalyse.DataSource.DataSet.Next;
      end;//while

      grdDatei.DataSource.DataSet.Edit;
      grdDatei.DataSource.DataSet.FieldByName('Genehmigt').AsInteger := Integer(mAlleGenehmigtInDatei);
      grdDatei.DataSource.DataSet.Next;
    end;//while
  finally
    mProbe.Free;
    mVersandCheckList.Free;
    Enabled := true;
  end;

  if not mOk
  and aShowFehlerForm
  then begin
    // Wenn die Checkliste leer ist, wird kein Prüfen ausgelöst.
    { TODO -ccOnShowPbVersandFehler : cOnShowPbVersandFehler }
    PostMessage(fPbVersandManager.MsgWin,
                cOnShowPbVersandFehler,
                0,
                0);
    Application.ProcessMessages;
  end;//if
end;

procedure TPbVersandForm.PruefeOrdner(aEingabeFeld: TJvEdit; const aOrdnerDB: string; aOrdnerTyp: TVersandFormOrdnerTyp);
var
  mOrgText, mOrdner : string;
begin
  mOrdner := aOrdnerDB;
  aEingabeFeld.Text := Trim(aEingabeFeld.Text);
  mOrgText:= aEingabeFeld.Text;
  aEingabeFeld.Text := ExpandUNCFileName(aEingabeFeld.Text);

    // Ist Ordner in DB gesetzt aber nicht im Eingabefeld?
    if (Trim(mOrdner) <> '')
    and (mOrgText = '')then begin
      // Ordner ist in DB gesetzt aber nicht im Eingabefeld.
      // Den Anwender fragen, ob er den Eintrag in der DB ändern (loeschen) moechte.
      case aOrdnerTyp of
        vsoOut:
          if (MessageDlg('Eintrag für OUT-Ordner aus DB löschen?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then begin
            // Der Anwender will den Eintrag in der DB ändern (loeschen).
            TMitarbeiterOrdnerData.StaticSetzeOrdner(fMitarbeiternr, TOrdnerTyp.otPruefbericht, '');
            Main.PbVersandOrdner.QuellOrdner := '';
          end;//if

        vsoArchiv:
          if (MessageDlg('Eintrag für Archiv-Ordner aus DB löschen?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
            // Der Anwender will den Eintrag in der DB ändern (loeschen).
            TKonfig.StaticSetzeArchivOrdner(Main.CurrentConString, '');

        vsoTemplateDE:
          if (MessageDlg('Eintrag für Email-Template-Deutsch aus DB löschen?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
            TKonfig.StaticSetzeEmailTemplateFile(Main.CurrentConString, '', TSprache.Deutsch);

        vsoTemplateEN:
          if (MessageDlg('Eintrag für Email-Template-Englisch aus DB löschen?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
            TKonfig.StaticSetzeEmailTemplateFile(Main.CurrentConString, '', TSprache.Englisch);
      end;//case
      exit;
    end;

  // Ordner ist weder in DB noch im Eingabefeld gesetzt
  if (mOrgText = '')then
    exit;

  mOrdner := ExpandUNCFileName(mOrdner);
  // Pruefen, ob der eingebene Ordner existiert
  if not(DirectoryExists(aEingabeFeld.Text)) then begin
    LadisMessage(Format('"%s" existiert nicht!',[mOrgText]));
    exit;
  end;

  // Sind die Anwender-Eingabe und der DB-Ordner gleich?
  if SameText(aEingabeFeld.Text, mOrdner) then
    exit;

  case aOrdnerTyp of
    vsoOut:
      if (MessageDlg(Format('"%s" als OUT-Ordner speichern?',[mOrgText]), mtConfirmation, [mbYes, mbNo], 0) = mrYes) then begin
        TMitarbeiterOrdnerData.StaticSetzeOrdner(fMitarbeiternr, TOrdnerTyp.otPruefbericht, aEingabeFeld.Text);
        Main.PbVersandOrdner.QuellOrdner := aEingabeFeld.Text;
      end;//if

    vsoArchiv:
      if (MessageDlg(Format('"%s" als Archiv-Ordner speichern?',[mOrgText]), mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
        TKonfig.StaticSetzeArchivOrdner(Main.CurrentConString, aEingabeFeld.Text);

    vsoTemplateDE:
      if (MessageDlg(Format('"%s" als neues Email-Template-Deutsch speichern?',[aEingabeFeld.Text]), mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
        TKonfig.StaticSetzeEmailTemplateFile(Main.CurrentConString, aEingabeFeld.Text, TSprache.Deutsch);

    vsoTemplateEN:
      if (MessageDlg(Format('"%s" als neues Email-Template-Englisch speichern?',[aEingabeFeld.Text]), mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
        TKonfig.StaticSetzeEmailTemplateFile(Main.CurrentConString, aEingabeFeld.Text, TSprache.Englisch);
  end;//case
end;

procedure TPbVersandForm.PruefeOutOrdner;
var
  mOrdner : string;
begin
  TMitarbeiterOrdnerData.StaticSucheOrdner(fMitarbeiternr, TOrdnerTyp.otPruefbericht, mOrdner);
  PruefeOrdner(edOutOrdner, mOrdner, vsoOut);
end;

procedure TPbVersandForm.SetBooleanField(const aFieldName: string; aStatus: Boolean);
var
  I: Integer;
begin
  if (grdDatei.SelectedRows.Count <= 0) then
  begin
    LadisMessage('Nichts ausgewählt!', mtInformation);
    exit;
  end;

  for I := 0 to grdDatei.SelectedRows.Count-1 do
  begin
    grdDatei.DataSource.DataSet.GotoBookmark(grdDatei.SelectedRows.Items[i]);
    grdDatei.DataSource.DataSet.Edit;
    grdDatei.DataSource.DataSet[aFieldName] := Integer(aStatus);
    grdDatei.DataSource.DataSet.Post;
  end;
end;

procedure TPbVersandForm.srcVersandDtlDataSetScrolled(Sender: TObject);
begin
  if Assigned(srcVersandMst.DataSet)
  and Assigned(srcVersandDtl.DataSet) then
    lbStatus.Caption := Format('%s --- %d/%d',[srcVersandMst.DataSet.FieldByName('Datei').AsString, srcVersandDtl.DataSet.RecNo,srcVersandDtl.DataSet.RecordCount]);
end;

procedure TPbVersandForm.srcVersandMstDataChange(Sender: TObject; Field: TField);
begin
  if Assigned(srcVersandMst.DataSet)then
    stbGrid.SimpleText := Format('%d Datensätze',[srcVersandMst.DataSet.RecordCount]);
end;

procedure TPbVersandForm.srcVersandMstUpdateData(Sender: TObject);
begin
  DoFilterAnalyse;
end;

class function TPbVersandForm.StaticInstanceIsActive: Boolean;
var
  I: Integer;
begin
  result := false;
  for I := 0 to Screen.FormCount-1
  do begin
    if (Screen.Forms[i] is TPbVersandForm)
    then begin
      result := true;
      exit;
    end;//if
  end;//do
end;

class procedure TPbVersandForm.StaticShow(const aConnectionString: string; aPbVersandMananger: TPbVersandManager);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TPbVersandForm) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TPbVersandForm.Create(Application,aPbVersandMananger).Show;
end;


{$R *.dfm}


end.
























