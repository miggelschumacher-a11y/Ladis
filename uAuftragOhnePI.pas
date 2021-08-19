unit uAuftragOhnePI;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Data.DB, Vcl.Grids, System.TypInfo,
  Vcl.DBGrids, Vcl.StdCtrls, Vcl.ComCtrls, uUniLabCSV, Vcl.Menus, uUniLabSql, Typen,
  Data.Win.ADODB, Vcl.DBCtrls, uEMailForm, csvReader, NetzIO, Sonstig, Vcl.Mask;

type
  TfAuftragOhnePi = class;
  TOeffnePI_Fn = procedure(Sender: TObject) of object;
  TPIbernehmenFn = procedure(Pnr: Integer; aAuftragOhnePi : TfAuftragOhnePi ) of object;

  TfAuftragOhnePi = class(TForm)
    Panel1: TPanel;
    srcMaster: TDataSource;
    srcDetail: TDataSource;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    grdMaster: TDBGrid;
    grdDetail: TDBGrid;
    Splitter1: TSplitter;
    edVonDatum: TDateTimePicker;
    edBisDatum: TDateTimePicker;
    Label1: TLabel;
    Label2: TLabel;
    Status: TLabel;
    Button1: TButton;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    Panel5: TPanel;
    Label3: TLabel;
    Label4: TLabel;
    edVonVersandDatum: TDateTimePicker;
    edBisVersandDatum: TDateTimePicker;
    btnLadeVersandHist: TButton;
    Panel6: TPanel;
    Panel7: TPanel;
    Splitter2: TSplitter;
    DBGrid1: TDBGrid;
    srcHistMaster: TDataSource;
    grdCSV: TStringGrid;
    btnVersand: TButton;
    lbInhaltVersandDatei: TLabel;
    PopupMenu1: TPopupMenu;
    PIsfrAuswahlanlegen1: TMenuItem;
    PageControl2: TPageControl;
    TabSheet3: TTabSheet;
    TabSheet4: TTabSheet;
    Panel8: TPanel;
    grdEmail: TDBGrid;
    srcEmail: TDataSource;
    DBMemo1: TDBMemo;
    Panel9: TPanel;
    lbEmpfaengerEmail: TLabel;
    TabSheet5: TTabSheet;
    Panel10: TPanel;
    grdParameter: TDBGrid;
    srcParameter: TDataSource;
    DBNavigator1: TDBNavigator;
    DBNavigator2: TDBNavigator;
    DBNavigator3: TDBNavigator;
    btnImport: TButton;
    AlleohnePIauswhlen1: TMenuItem;
    Label5: TLabel;
    edSuche: TEdit;
    srcKonfig: TDataSource;
    Panel11: TPanel;
    TabSheet6: TTabSheet;
    Label6: TLabel;
    edFertigTage: TMaskEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure grdMasterDblClick(Sender: TObject);
    procedure btnVersandClick(Sender: TObject);
    procedure btnLadeVersandHistClick(Sender: TObject);
    procedure srcHistMasterDataChange(Sender: TObject; Field: TField);
    procedure PIsfrAuswahlanlegen1Click(Sender: TObject);
    procedure grdMasterCellClick(Column: TColumn);
    procedure grdMasterKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure btnImportClick(Sender: TObject);
    procedure AlleohnePIauswhlen1Click(Sender: TObject);
    procedure edSucheChange(Sender: TObject);
    procedure grdMasterDrawDataCell(Sender: TObject; const Rect: TRect;
      Field: TField; State: TGridDrawState);
    procedure srcParameterDataChange(Sender: TObject; Field: TField);
    procedure edFertigTageExit(Sender: TObject);
    procedure srcKonfigStateChange(Sender: TObject);
  private
    { Private-Deklarationen }
    FSqlPara : TStringlist;
    FprpAPIalsPIbernehmen : TPIbernehmenFn;
    FetColumnSizeFn : TSetColumnSizeFn;
    FprprTOeffnePI : TOeffnePI_Fn;
    FUniLabSql : TdUniLabSql;
    FprpProbVor1MsgHandle : THandle;
    FCsvReader : TCsvReader;
    function Load():Boolean;
    function LadeVersandHistorie():Boolean;
    procedure setInhaltVersandDateiLabel;
    function LoadEmail():Boolean;
    procedure SetColumnSize(sender : TObject; aGrid : TStringGrid);
    procedure OnAftershow(var Msg : TMessage);message cOnAfterShow;
  public
    { Public-Deklarationen }
    class procedure ShowAuftragOhnePi(aAPIalsPIbernehmenFn : TPIbernehmenFn;
                                      aOeffnePI_Fn : TOeffnePI_Fn);
    procedure MsgUniLabRefresh(var aMsg : TMessage);message cUniLabRefresh;
    // MS 14.02.2018
    // Delegate: TProbeAuswahl.NeuEingabe,
    property prpAPIalsPIbernehmen : TPIbernehmenFn read FprpAPIalsPIbernehmen write FprpAPIalsPIbernehmen;
    // MS 14.02.2018
    // Delegate: TProbeAuswahl.PIperScannersuchen1Click
    property prprTOeffnePI : TOeffnePI_Fn read FprprTOeffnePI write FprprTOeffnePI;
    property prpProbVor1MsgHandle : THandle read FprpProbVor1MsgHandle write FprpProbVor1MsgHandle;
  end;

var
  fAuftragOhnePi: TfAuftragOhnePi;

implementation

{$R *.dfm}

uses
  uImpExpCSV,calls, uUniLabInfo, dAnalyseArt, uEmail;

class procedure TfAuftragOhnePi.ShowAuftragOhnePi(aAPIalsPIbernehmenFn : TPIbernehmenFn;
                                                  aOeffnePI_Fn : TOeffnePI_Fn);
begin
  if Assigned(fAuftragOhnePi) then
  begin
    fAuftragOhnePi.BringToFront;
    exit;
  end;
  fAuftragOhnePi := TfAuftragOhnePi.Create(Application);
  // MS 14.02.2018
  // aAPIalsPIbernehmenFn ist Delegate und zeigt auf "TProbeAuswahl.NeuEingabe"
  fAuftragOhnePi.prpAPIalsPIbernehmen := aAPIalsPIbernehmenFn;
  // MS 14.02.2018
  // aOeffnePI_Fn ist Delegate und zeigt auf "TProbeAuswahl.PIperScannersuchen1Click"
  fAuftragOhnePi.prprTOeffnePI := aOeffnePI_Fn;
  fAuftragOhnePi.Show;
end;

procedure TfAuftragOhnePi.srcHistMasterDataChange(Sender: TObject;
  Field: TField);
var
  mDaten : TStringlist;
  I: Integer;
  j: Integer;
  mPara : TStringlist;
begin
  grdCSV.ColCount := 0;
  grdCSV.RowCount := 0;
  lbInhaltVersandDatei.Caption := '';
  lbEmpfaengerEmail.Caption := 'Empfänger-Adressen';
  if not Assigned(Field) and not srcHistMaster.DataSet.IsEmpty then
  begin
    lbEmpfaengerEmail.Caption := Format('Versand-ID: %d --- Empfänger-Adressen',[srcHistMaster.DataSet.FieldByName('ID').AsInteger]);
    setInhaltVersandDateiLabel();
    mDaten := TStringlist.Create;
    mPara := TStringlist.Create;
    try
      mDaten.Text := srcHistMaster.DataSet.FieldByName('Daten').AsString;
      if mDaten.Count = 0 then
        exit;
      mDaten[0] := mDaten[0] + ';';
      FCsvReader.LoadFromString(mDaten.Text);
      FCsvReader.CopytoGrid(grdCsv);
      SetColumnSize(mPara, self.grdCSV);
    finally
      mPara.Free;
      mDaten.Free;
    end;
  end;
end;

procedure TfAuftragOhnePi.srcKonfigStateChange(Sender: TObject);
begin
  if srcKonfig.State = dsBrowse then
    edFertigTage.EditText := srcKonfig.DataSet.FieldByName('Fertig_Tage').AsString;
end;

procedure TfAuftragOhnePi.srcParameterDataChange(Sender: TObject;
  Field: TField);
var
  i: Integer;
begin
  if not Assigned(Field) then
  begin
    for i := 0 to grdParameter.Columns.Count-1 do
    begin
      if (grdParameter.Columns[i].FieldName = 'LadisSatz')
      and (grdParameter.DataSource.DataSet.FieldByName('LadisAnalyseNr').AsString <> '')then
      begin
        AnalyseArtData.AnalyseParaToList(grdParameter.DataSource.DataSet.FieldByName('LadisAnalyseNr').AsString,
                                         grdParameter.Columns[i].PickList);
        grdParameter.Columns[i].DropDownRows := 20;
        break;
      end;
    end;
  end;
end;

procedure TfAuftragOhnePi.AlleohnePIauswhlen1Click(Sender: TObject);
var
  i : integer;
  s : string;
  mOrgAfterScroll : TDataSetNotifyEvent;
begin
  i := srcMaster.DataSet.FieldByName('ID').AsInteger;
  srcMaster.DataSet.DisableControls;
  try
    mOrgAfterScroll := srcMaster.DataSet.AfterScroll;
    srcMaster.DataSet.AfterScroll := nil;
    srcMaster.DataSet.First;
    while not srcMaster.DataSet.Eof do
    begin
      grdMaster.SelectedRows.CurrentRowSelected := Trim(srcMaster.DataSet.FieldByName('LadisPI').AsString) = '';
      srcMaster.DataSet.Next;
    end;
  finally
    srcMaster.DataSet.AfterScroll := mOrgAfterScroll;
    srcMaster.DataSet.Locate('ID',i,[]);
    srcMaster.DataSet.EnableControls;
  end;

  if grdMaster.SelectedRows.Count = 0 then
    s := 'Alle Datensätze haben eine PI!'
  else if grdMaster.SelectedRows.Count = 1 then
    s := 'Einen Datensatz ausgewählt!'
  else
    s := IntToStr(grdMaster.SelectedRows.Count) + ' Datensätze ausgewählt!';
  LadisMessage(s,mtInformation);
end;

function TfAuftragOhnePi.LoadEmail():Boolean;
var
  I: Integer;
begin
  result := false;
  try
    FUniLabSql.qrEmail.Close;
    FUniLabSql.qrEmail.Open;
    result := true;
  except
    on E : Exception do
    begin
      FUniLabSql.ShowFehlerInfo(E);
      Exit;
    end;
  end;

  srcEmail.DataSet := FUniLabSql.qrEmail;
  for I := 0 to grdEmail.FieldCount-1 do
  begin
    if grdEmail.Fields[i].FieldName = 'Status' then
    begin
      grdEmail.Columns[i].PickList.Add(GetEnumName(TypeInfo(TEmail.TEmailStatus), ord(TEmail.TEmailStatus.Aktiv)));
      grdEmail.Columns[i].PickList.Add(GetEnumName(TypeInfo(TEmail.TEmailStatus), ord(TEmail.TEmailStatus.Inaktiv)));
    end
    else if grdEmail.Fields[i].FieldName = 'Klassifikation01' then
      grdEmail.Fields[i].DisplayLabel := 'Gruppe'
    else if grdEmail.Fields[i].FieldName = 'Klassifikation02' then
    begin
      grdEmail.Fields[i].DisplayLabel := 'Versand-Typ';
      grdEmail.Columns[i].PickList.Add(TEmail.cEmailTyp[TEmail.TEmailTyp.VersandAnKunde]);
      grdEmail.Columns[i].PickList.Add(TEmail.cEmailTyp[TEmail.TEmailTyp.VersandIntern]);
    end;
  end;
end;

procedure TfAuftragOhnePi.setInhaltVersandDateiLabel;
begin
  if (not srcHistMaster.DataSet.Active or srcHistMaster.DataSet.IsEmpty) then
  begin
    lbInhaltVersandDatei.Caption := '';
    exit;
  end;

  lbInhaltVersandDatei.Caption :=
    'Daten aus Ergebnis-Datei "' +
    srcHistMaster.DataSet.FieldByName('Dateiname').AsString + '" versendet am ' +
    srcHistMaster.DataSet.FieldByName('VersendetAm').AsString;
end;

procedure TfAuftragOhnePi.btnLadeVersandHistClick(Sender: TObject);
begin
  LadeVersandHistorie();
end;

procedure TfAuftragOhnePi.Button1Click(Sender: TObject);
begin
  Load;
end;


procedure TfAuftragOhnePi.btnImportClick(Sender: TObject);
var
  mUniLabImport : TUniLabImport;
begin
  mUniLabImport := TUniLabImport.Create(Application);
  mUniLabImport.prpMsgHandle := Handle;
  mUniLabImport.Show;
end;

procedure TfAuftragOhnePi.edSucheChange(Sender: TObject);
begin
  if srcMaster.DataSet.Active then
  begin
    srcMaster.DataSet.Filtered := false;
    srcMaster.DataSet.Filter := 'SampleCode like ' +  System.SysUtils.QuotedStr('%'+ edSuche.Text + '%');
    srcMaster.DataSet.Filtered := Trim(edSuche.Text) <> '';
    if srcMaster.DataSet.Filtered then
    begin
      grdMaster.Color := clAqua;
    end
    else
    begin
      grdMaster.Color := clWhite;
    end;
    grdMaster.Refresh;
  end;
end;

procedure TfAuftragOhnePi.btnVersandClick(Sender: TObject);
begin
  LadisMessage('Versand wird zurzeit nicht unterstützt!',mtInformation);
  exit;

  if not CheckZugriffT(264) then
    exit;

  try
    Enabled := false;
    TUniLabCSV.SendeErgebnis(SetColumnSize);
    LadeVersandHistorie();
  finally
    Enabled := true;
  end;
end;

procedure TfAuftragOhnePi.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  fAuftragOhnePi := nil;
  if srcParameter.Dataset.State in [dsInsert,dsEdit] then
    srcParameter.Dataset.Post;
  if srcEmail.Dataset.State in [dsInsert,dsEdit] then
    srcEmail.Dataset.Post;

end;

procedure TfAuftragOhnePi.FormCreate(Sender: TObject);
var
  i : Integer;
begin
  FUniLabSql := TdUniLabSql.Create(self);
  srcMaster.DataSet := FUniLabSql.qrMaster;
  srcDetail.DataSet := FUniLabSql.qrDetail;
  srcHistMaster.DataSet := FUniLabSql.qrHistMaster;
  srcParameter.DataSet := FUniLabSql.qrParameter;
  srcEmail.DataSet := FUniLabSql.qrEmail;
  srcKonfig.DataSet := FUniLabSql.qrKonfig;

  FUniLabSql.qrParameter.Close;
  FUniLabSql.qrParameter.Open;
  FSqlPara := TStringlist.Create;
  FCsvReader := TCSVReader.Create(self);
  FCsvReader.CommaSeparator := TUniLabCSV.Delimiter;
  FCsvReader.QuoteDelimiter := TUniLabCSV.QuotedChar;
  FCsvReader.AddNumbersColumn := true;
//  cmbStatus.Items.Clear;
//  for I := Low(TUniLabCSV.TStatus) to High(TUniLabCSV.TStatus) do
//  begin
//    cmbStatus.Items.Add(GetEnumName(TypeInfo(TUniLabCSV.TStatus),Integer(i)));
//  end;
//  cmbStatus.Items.Insert(0,'Alle');
//  cmbStatus.ItemIndex := 0;
  edBisDatum.Date := now;
  edBisDatum.checked := false;
  edVonDatum.Date := edBisDatum.Date - 28;
  edBisVersandDatum.Date := edBisDatum.Date;
  edBisVersandDatum.Checked := false;
  edVonVersandDatum.Date := edVonDatum.Date;
  PageControl1.ActivePageIndex := 0;
  PageControl2.ActivePageIndex := 0;
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TfAuftragOhnePi.FormDestroy(Sender: TObject);
begin
  FSqlPara.Free;
end;

procedure TfAuftragOhnePi.grdMasterCellClick(Column: TColumn);
begin
  PostMessage(prpProbVor1MsgHandle,cUniLabRefresh,grdMaster.SelectedRows.Count,0);
end;

procedure TfAuftragOhnePi.grdMasterDblClick(Sender: TObject);
begin
  // MS 14.02.2018
  // FprprTOeffnePI ist Delegate und zeigt auf "TProbeAuswahl.PIperScannersuchen1Click"
  if Trim(srcMaster.DataSet.FieldByName('LadisPI').AsString) <> '' then
    FprprTOeffnePI(self)
  else
    PIsfrAuswahlanlegen1.Click;
end;

procedure TfAuftragOhnePi.grdMasterDrawDataCell(Sender: TObject;
  const Rect: TRect; Field: TField; State: TGridDrawState);
begin
  if srcMaster.DataSet.Filtered then
  begin
    grdMaster.Canvas.Brush.Style := bsSolid;
    grdMaster.Canvas.Brush.Color := clInfoBk;
    grdMaster.Canvas.FillRect(Rect);
    grdMaster.Canvas.TextOut(Rect.Left,Rect.Top,Field.AsString);
  end;
end;

procedure TfAuftragOhnePi.grdMasterKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  case Key of
    VK_DOWN,VK_UP,VK_LEFT,VK_RIGHT,VK_PRIOR,VK_NEXT,VK_ESCAPE,VK_RETURN:
      PostMessage(prpProbVor1MsgHandle,cUniLabRefresh,grdMaster.SelectedRows.Count,0);
  end;
end;

function TfAuftragOhnePi.LadeVersandHistorie:Boolean;
var
  i : integer;
  mVersandPara : TStringlist;
begin
  i := 0;
  if srcHistMaster.DataSet.Active then
    i := srcHistMaster.DataSet.FieldByName('ID').AsInteger;
  mVersandPara := TStringlist.Create;
  try
    if edVonVersandDatum.Checked then
      mVersandPara.Values['VonDatum'] := DateToStr(edVonVersandDatum.Date);
    if edBisVersandDatum.Checked then
      mVersandPara.Values['BisDatum'] := DateToStr(edBisVersandDatum.Date);
    result := FUniLabSql.LadeVersandHistorie(mVersandPara);
  finally
    mVersandPara.Free;
  end;
  srcHistMaster.DataSet.Locate('ID',i,[]);
  setInhaltVersandDateiLabel;
end;

function TfAuftragOhnePi.Load():Boolean;
begin
  FSqlPara.Clear;
  if edVonDatum.Checked then
    FSqlPara.Add('VonDatum='+DateToStr(edVonDatum.Date));

  if edBisDatum.Checked then
    FSqlPara.Add('BisDatum='+DateToStr(edBisDatum.Date));

  result := FUniLabSql.Load(FSqlPara);
end;

procedure TfAuftragOhnePi.edFertigTageExit(Sender: TObject);
begin
  if not edFertigTage.Modified then
    exit;

  if srcKonfig.DataSet.IsEmpty then
    srcKonfig.DataSet.Insert
  else
    srcKonfig.DataSet.Edit;

  srcKonfig.DataSet['Fertig_Tage'] := ValI(edFertigTage.EditText);
  srcKonfig.DataSet.Post;
end;

procedure TfAuftragOhnePi.MsgUniLabRefresh(var aMsg: TMessage);
begin
  FUniLabSql.Refresh(srcMaster.DataSet);
end;

procedure TfAuftragOhnePi.OnAftershow(var Msg: TMessage);
var
  i : Integer;
begin
  // Zunächst das Fenster vollständig darstellen
  Application.ProcessMessages;
  // Zuweisung entfernen.
  srcHistMaster.OnDataChange := nil;
  if not Load()or not LadeVersandHistorie() or not LoadEmail()then
  begin
    close;
    exit;
  end;
  Application.ProcessMessages;

  for i := 0 to grdParameter.Columns.Count-1 do
  begin
    if grdParameter.Columns[i].FieldName = 'LadisAnalyseNr' then
    begin
      AnalyseArtData.LoadAnalyseArten;
      grdParameter.Columns[i].DropDownRows := 20;
      AnalyseArtData.AnalyseArtenToList(grdParameter.Columns[i].PickList);
      break;
    end;
  end;

  // Hier wieder zuweisen.
  srcHistMaster.OnDataChange := srcHistMasterDataChange;
  // Ruft srcHistMaster.OnDataChange auf
  srcHistMaster.Dataset.First;
end;

procedure TfAuftragOhnePi.PIsfrAuswahlanlegen1Click(Sender: TObject);
var
  I,
  mAnzEntfernteZeilen,
  mMerkeZeilen : Integer;
begin
  srcMaster.DataSet.DisableControls;
  Enabled := false;
  try
    mAnzEntfernteZeilen := 0;
    if grdMaster.SelectedRows.Count = 0 then
      grdMaster.SelectedRows.CurrentRowSelected := true;

    mMerkeZeilen := grdMaster.SelectedRows.Count;
    for I := grdMaster.SelectedRows.Count-1 downto 0 do
    begin
      srcMaster.DataSet.GotoBookmark(grdMaster.SelectedRows[i]);
      // Zeilen, für die bereits PIs bestehen aus der Auswahl entfernen
      if(Trim(srcMaster.DataSet.FieldByName('LadisPI').AsString) <> '')then
      begin
        Inc(mAnzEntfernteZeilen);
        grdMaster.SelectedRows.CurrentRowSelected := false;
      end;
    end;

    if grdMaster.SelectedRows.Count = 0 then
    begin
      if mMerkeZeilen = mAnzEntfernteZeilen then
        raise Exception.Create('Alle ausgewählten Zeilen haben bereits eine PI!')
      else
        raise Exception.Create('Die Auswahl ist leer!');
    end;

    if mAnzEntfernteZeilen >  0 then
      LadisMessage('Es wurde(n) '+IntToStr(mAnzEntfernteZeilen)+' Zeile(n) aus der Auswahl entfernt, da für diese bereits eine PI haben!',mtInformation);

    if prpProbVor1MsgHandle = 0 then
      // MS 14.02.2018
      // prpAPIalsPIbernehmen ist Delegate und zeigt auf "TProbeAuswahl.NeuEingabe"
      prpAPIalsPIbernehmen(srcMaster.DataSet.FieldByName('KundenNr').AsInteger, self)
    else
    begin
      BringToFrontHandle(prpProbVor1MsgHandle);
    end;
  finally
    Enabled := true;
    srcMaster.DataSet.EnableControls;
  end;
end;

procedure TfAuftragOhnePi.SetColumnSize(sender : TObject; aGrid : TStringGrid);
var
  j: Integer;
begin
  for j := 1 to aGrid.ColCount - 1 do
  begin
    case TUniLabFertigwareCSV.TFertigwareHeaderCols(j - 1) of
      TUniLabFertigwareCSV.TFertigwareHeaderCols.fwArtikelbezeichnung:
        aGrid.ColWidths[j] := 200;
      TUniLabFertigwareCSV.TFertigwareHeaderCols.fwArtikelnummer,
      TUniLabFertigwareCSV.TFertigwareHeaderCols.fwParameter,
      TUniLabFertigwareCSV.TFertigwareHeaderCols.fwErgebnis:
        aGrid.ColWidths[j] := 80;
      TUniLabFertigwareCSV.TFertigwareHeaderCols.fwHighLimit:
        aGrid.ColWidths[j] := 50;
    else
      aGrid.ColWidths[j] := 100;
    end;
  end;
end;

end.
