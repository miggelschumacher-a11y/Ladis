unit uWirkstoffForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDialogs, Vcl.Menus, JvMenus, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls, Vcl.StdCtrls, Vcl.Buttons, JvExButtons, JvBitBtn, JvExStdCtrls, JvCombobox, JvEdit,
  uWirkstoffDocManager, Typen ;

type
  TWirkstoffForm = class(TForm)
    JvPanel1: TJvPanel;
    grdDoc: TJvDBGrid;
    JvPanel2: TJvPanel;
    srcDoc: TJvDataSource;
    JvDBNavigator1: TJvDBNavigator;
    JvPopupMenu1: TJvPopupMenu;
    mnZuweisen: TMenuItem;
    mnEntfernen: TMenuItem;
    mnAnsehen: TMenuItem;
    JvOpenDialog1: TJvOpenDialog;
    Label1: TLabel;
    edName: TJvEdit;
    cmbAktiv: TJvComboBox;
    Label2: TLabel;
    InDateispeichern1: TMenuItem;
    btnAuswahl: TJvBitBtn;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    function grdDocCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure grdDocEditButtonClick(Sender: TObject);
    procedure mnZuweisenClick(Sender: TObject);
    procedure mnAnsehenClick(Sender: TObject);
    procedure mnEntfernenClick(Sender: TObject);
    procedure cmbAktivChange(Sender: TObject);
    procedure edNameChange(Sender: TObject);
    procedure InDateispeichern1Click(Sender: TObject);
    procedure srcDocDataSetScrolled(Sender: TObject);
    procedure grdDocDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
  private
    fConnectionString: string;
    fWirkstoffDocManager: TWirkstoffDocManager;
    fActivGridRow: Integer;
    fSelectMode: Boolean;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure DoFilter;
    procedure LadeDaten;
    procedure CheckWirkStoffZugriff(aDataset: TDataSet);
  protected
    procedure OnAfterWirkstoffPosted(var Message: TMessage); message cOnAfterWirkstoffPosted;
  public
    constructor Create(const aConnectionString: string; aSelectMode: Boolean = false); reintroduce;
    destructor Destroy; override;
    class function StaticSelectDoc(const aConnectionString: string; out aID: Integer; out aName: string; const aNameFilter: string = ''): Boolean; static;
    class procedure StaticShow(const aConnectionString: string); static;
    property SelectMode: Boolean read fSelectMode;
  end;


implementation


uses uDatumForm, Calls, uDBGridExtras, uException;

type
  TFilterAktiv = ( fltAlle, fltAktive, fltInAktive);

{
************************************************************************************************************************************************************************************************************************************************** TWirkstoffForm **************************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffForm.Create(const aConnectionString: string; aSelectMode: Boolean = false);
begin
  inherited Create(Application);
  fConnectionString := aConnectionString;
  fWirkstoffDocManager := TWirkstoffDocManager.Create(aConnectionString, Handle);
  grdDoc.AlternateRowColor := cAlternateRowColor;
  fSelectMode := aSelectMode;
  btnAuswahl.Visible := aSelectMode;
end;

destructor TWirkstoffForm.Destroy;
begin
  FreeAndNil(fWirkstoffDocManager);
  inherited Destroy;
end;

procedure TWirkstoffForm.CheckWirkStoffZugriff(aDataset: TDataSet);
begin
  if not Calls.CheckZugriffT(275) then
    raise EStill.Create();
end;

procedure TWirkstoffForm.cmbAktivChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TWirkstoffForm.DoFilter;
var
  s : string;
  mAktivStatus: integer;
begin
  if not Assigned(grdDoc.DataSource.DataSet) then
    exit;

  grdDoc.DataSource.DataSet.DisableControls;
  try
    grdDoc.DataSource.DataSet.Filtered := false;
    grdDoc.DataSource.DataSet.Filter := '';
    s := '';

    if(Trim(edName.Text) = '')and (TFilterAktiv(cmbAktiv.ItemIndex) = TFilterAktiv.fltAlle) then
      exit;

    if(Trim(edName.Text) <> '') then
      s := '(Name like ' +  QuotedStr( Trim(edName.Text) + '*') + ')';

    if(TFilterAktiv(cmbAktiv.ItemIndex) <> TFilterAktiv.fltAlle) then begin
      if(TFilterAktiv(cmbAktiv.ItemIndex) = TFilterAktiv.fltAktive) then
        mAktivStatus := 1
      else
        mAktivStatus := 0;

      if (Trim(s) <> '') then
        s := s + ' and (Aktiv = ' +  IntToStr(mAktivStatus) +')'
      else
        s := '(Aktiv = ' +  IntToStr(mAktivStatus) +')';
    end;

    grdDoc.DataSource.DataSet.Filter := s;
    grdDoc.DataSource.DataSet.Filtered := Trim(grdDoc.DataSource.DataSet.Filter) <> '';
  finally
    grdDoc.DataSource.DataSet.EnableControls;
  end;
end;

procedure TWirkstoffForm.edNameChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TWirkstoffForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TWirkstoffForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAftershow, 0,0);
end;

function TWirkstoffForm.grdDocCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  result := false;
  if SameText(Field.FieldName,'Aktiv') then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TWirkstoffForm.grdDocDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  if grdDoc.DataSource.DataSet.IsEmpty then
    exit;

  TDBGridExtras.StaticDrawRow(grdDoc, Rect, Column.Field, cActiveRowBk, State, ['Aktiv']);
end;

procedure TWirkstoffForm.grdDocEditButtonClick(Sender: TObject);
var
  mDatum : TDateTime;
  mMausPos : TPoint;
begin
  GetCursorPos(mMausPos);
  if TDatumForm.StaticSelectDatum(mDatum, mMausPos.X, mMausPos.Y) then begin
    srcDoc.DataSet.Edit;
    srcDoc.DataSet.FieldByName('GueltigAb').AsDateTime := mDatum;
  end;
end;

procedure TWirkstoffForm.InDateispeichern1Click(Sender: TObject);
begin
  if(Boolean(srcDoc.Dataset.FieldByName('DocumentVorhanden').AsInteger) = false)then begin
    LadisMessage('Kein Dokument vorhanden!');
    exit;
  end;

  if JvOpenDialog1.Execute(0) then begin
    fWirkstoffDocManager.SaveDocToFile(srcDoc.Dataset.FieldByName('ID').AsInteger, JvOpenDialog1.FileName);
    LadisMessage(Format('Dokument "%s" gespeichert',[JvOpenDialog1.FileName]));
  end;
end;

procedure TWirkstoffForm.JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
begin
  if (Button in [nbInsert, nbEdit, nbDelete])then
    CheckWirkStoffZugriff(srcDoc.DataSet);
end;

procedure TWirkstoffForm.LadeDaten;
begin
  fWirkstoffDocManager.LadeDocuments(srcDoc);
  srcDoc.Dataset.BeforeInsert := CheckWirkStoffZugriff;
  srcDoc.Dataset.BeforeEdit := CheckWirkStoffZugriff;
  srcDoc.Dataset.BeforeDelete := CheckWirkStoffZugriff;
  DoFilter;
end;

procedure TWirkstoffForm.mnAnsehenClick(Sender: TObject);
begin
  fWirkstoffDocManager.ShowDoc(self,srcDoc.DataSet.FieldByName('ID').AsInteger);
end;

procedure TWirkstoffForm.mnEntfernenClick(Sender: TObject);
begin
  if (CheckZugriffT(275) = false)then
    exit;

  CheckWirkStoffZugriff(srcDoc.DataSet);

  if(Boolean(srcDoc.Dataset.FieldByName('DocumentVorhanden').AsInteger) = true)
  and (MessageDlg('Dokument entfernen?',mtConfirmation,[mbYes, mbNo],0,mbNo) = mrNo) then
      exit;

  fWirkstoffDocManager.DokumentEntfernen(srcDoc.Dataset.FieldByName('ID').AsInteger);
end;

procedure TWirkstoffForm.mnZuweisenClick(Sender: TObject);
var
  mDummy : string;
begin
  if (CheckZugriffT(275) = false)then
    exit;

  CheckWirkStoffZugriff(srcDoc.DataSet);

  if(Boolean(srcDoc.Dataset.FieldByName('DocumentVorhanden').AsInteger) = true)
  and (MessageDlg('Bestehendes Dokument ersetzen?',mtConfirmation,[mbYes, mbNo],0,mbNo) = mrNo) then
      exit;

  if JvOpenDialog1.Execute(0) then begin
    if not (srcDoc.Dataset.State in [dsInsert,dsEdit])  then
      srcDoc.Dataset.Edit;

    // MS 05.02.2021
    mDummy := srcDoc.Dataset.FieldByName('Name').AsString;
    // Der Name wird geaendert und sofort zurueckgesetzt.
    // Sonst wird das BeforPost-Event nicht ausgeloest!
    srcDoc.Dataset['Name'] := '';
    srcDoc.Dataset['Name'] := mDummy;
    //
    fWirkstoffDocManager.Document.Clear;
    fWirkstoffDocManager.Document.LoadFromFile(JvOpenDialog1.FileName);
  end;
end;

procedure TWirkstoffForm.OnAftershow(var Msg : TMessage);
begin
  LadeDaten;
end;

procedure TWirkstoffForm.OnAfterWirkstoffPosted(var Message: TMessage);
begin
  LadeDaten;
  srcDoc.Dataset.Locate('ID',Message.WParam,[]);
  if fWirkstoffDocManager.ShowAfterPost then
    mnAnsehen.Click;
end;

procedure TWirkstoffForm.srcDocDataSetScrolled(Sender: TObject);
begin
  fActivGridRow := srcDoc.Dataset.RecNo;
end;

class function TWirkstoffForm.StaticSelectDoc(const aConnectionString: string; out aID: Integer; out aName: string; const aNameFilter: string = ''): Boolean;
var
  mWirkstoffForm: TWirkstoffForm;
begin
  result := false;
  aID := 0;
  aName := '';
  mWirkstoffForm := TWirkstoffForm.Create(aConnectionString, true (* SelectMode *));
  try
    mWirkstoffForm.edName.Text := aNameFilter;
    if(mWirkstoffForm.ShowModal = mrOk) then begin
      aID := mWirkstoffForm.grdDoc.DataSource.DataSet.FieldByName('ID').AsInteger;
      aName := mWirkstoffForm.grdDoc.DataSource.DataSet.FieldByName('Name').AsString;
      result := true;
    end;
  finally
    mWirkstoffForm.Free;
  end;
end;

class procedure TWirkstoffForm.StaticShow(const aConnectionString: string);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TWirkstoffForm)and(TWirkstoffForm(Screen.Forms[i]).SelectMode = false) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TWirkstoffForm.Create(aConnectionString).Show;
end;

{$R *.dfm}

end.
