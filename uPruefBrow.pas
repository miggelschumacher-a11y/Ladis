unit uPruefBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  JvDBUltimGrid, Data.DB, JvDataSource, uLadisDB, uProbeManager, Typen,
  Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs,
  Vcl.Bind.Editors, Data.Bind.Components, Vcl.StdCtrls, JvExStdCtrls,
  JvCombobox, JvDBCombobox, Data.Bind.DBScope, Vcl.DBCtrls, JvDBControls,
  Vcl.ComCtrls, JvExComCtrls, JvStatusBar, JvGroupBox, JvDateTimePicker;

type
  TPruefBrowExtraSortFn = procedure (aItemListe: TStringlist) of object;
  TPruefBrow = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    grdPruef: TJvDBUltimGrid;
    srcPruef: TJvDataSource;
    BindScopeDB1: TBindScopeDB;
    BindingsList1: TBindingsList;
    cmbPI_Bind: TBindList;
    PI: TLabel;
    cmbPB: TJvComboBox;
    Label1: TLabel;
    cmbPI: TJvComboBox;
    cmbAnalyseNr: TJvComboBox;
    Label2: TLabel;
    Label3: TLabel;
    cmbAnalyseName: TJvComboBox;
    cmbAnalyseNr_Bind: TBindList;
    cmbPB_Bind: TBindList;
    cmbPbDatum: TJvComboBox;
    Label4: TLabel;
    Label5: TLabel;
    cmbPaNr: TJvComboBox;
    cmbKundeNr: TJvComboBox;
    Label6: TLabel;
    Label7: TLabel;
    cmbKundeName: TJvComboBox;
    cmbPaNr_Bind: TBindList;
    cmbAnalyseName_Bind: TBindList;
    cmbPBDatum_Bind: TBindList;
    cmbKundeNr_Bind: TBindList;
    cmbKundeName_Bind: TBindList;
    btnLoad: TButton;
    JvDBNavigator1: TJvDBNavigator;
    JvStatusBar1: TJvStatusBar;
    grpFilter: TJvGroupBox;
    cmbVonDatum: TJvDateTimePicker;
    cmbBisDatum: TJvDateTimePicker;
    Label8: TLabel;
    Label9: TLabel;
    procedure FormShow(Sender: TObject);
    procedure grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure grdPruefTitleClick(Column: TColumn);
    procedure srcPruefDataChange(Sender: TObject; Field: TField);
    procedure cmbPIChange(Sender: TObject);
    procedure btnLoadClick(Sender: TObject);
    procedure grpFilterCheckBoxClick(Sender: TObject);
  private
    type
      TFilter = (fltPI,
                 fltPB,
                 fltAnalyseNummer,
                 fltAnalyseName,
                 fltPaNr,
                 fltPbDatum,
                 fltKundeNr,
                 fltKundeName);
  private
    fProbeManager: TProbeManager;
    fFilterListe: TStringList;
    fLoading: Boolean;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure OnPruefsatzInMemTable(var Msg : TMessage); message cOnPruefsatzInMemTable;
    procedure FuelleCombo(aCombo: TJvComboBox; aBindList: TBindList; aPruefBrowExtraSortFn: TPruefBrowExtraSortFn = nil);
    procedure SortNummern(aNummerListe: TStringList);
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticShow; static;
    procedure DoFilter;
    procedure Abbruch(aObject: TObject);
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
  end;


implementation

{$R *.dfm}

uses uDBGridExtras, uInfoTextManager, DateUtils, uNummernliste, Calls;

{ TPruefBrow }

{
**************************************************************************************************************************************************************************************************************************************************** TPruefBrow ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefBrow.Create;
var
  f : TFilter;
begin
  inherited Create(Application);
  fProbeManager := TProbeManager.Create();
  fProbeManager.MsgWin := Handle;
  grdPruef.AlternateRowColor := Typen.cAlternateRowColor;
  fProbeManager.LadisDB.mtPruef.MasterSource := nil;
  fProbeManager.LadisDB.mtPruef.MasterFields := '';
  srcPruef.DataSet := fProbeManager.LadisDB.mtPruef;
  grdPruef.SortedField := 'PI';
  fProbeManager.SortPruefDataset('PI');

  cmbVonDatum.Date := now;
  cmbBisDatum.Date := cmbVonDatum.Date;

  fFilterListe := TStringList.Create();
  for f := Low(TFilter)  to High(TFilter)
  do fFilterListe.Add('');
end;

destructor TPruefBrow.Destroy;
begin
  FreeAndNil(fFilterListe);
  FreeAndNil(fProbeManager);
  inherited Destroy;
end;

procedure TPruefBrow.Abbruch(aObject: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then begin
    fProbeManager.Abbruch := true;
    fLoading := false;
  end;
end;

procedure TPruefBrow.btnLoadClick(Sender: TObject);
begin
  if not fProbeManager.Abbruch
  then begin
    fLoading := true;
    fProbeManager.LadePruef(cmbVonDatum.Date,cmbBisDatum.Date,Abbruch);
    fLoading := false;
  end;
end;

procedure TPruefBrow.cmbPIChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TPruefBrow.DoFilter;
var
  s : string;
  I: integer;
begin
  if not Assigned(grdPruef.DataSource.DataSet)
  or fLoading
  then exit;

  s := '';
  grdPruef.DataSource.DataSet.DisableControls;
  try
    grdPruef.DataSource.DataSet.Filter := '';

    for I := 0 to fFilterListe.Count - 1
    do fFilterListe[i] := '';

    if(Trim(cmbPI.Text)<> '')
    then begin
      s := '(PI = ' +  Trim(cmbPI.Text) + ')';
      fFilterListe[Integer(TFilter.fltPI)] := s;
    end;

    if(Trim(cmbPB.Text) <> '')
    then begin
      s := '(PBNr = ' +  Trim(cmbPB.Text) + ')';
      fFilterListe[Integer(TFilter.fltPB)] := s;
    end;

    if(Trim(cmbPANr.Text) <> '')
    then begin
      s := '(PaNr = ' +  Trim(cmbPANr.Text) + ')';
      fFilterListe[Integer(TFilter.fltPaNr)] := s;
    end;

    if(Trim(cmbKundeNr.Text) <> '')
    then begin
      s := '(KundeNummer = ' +  Trim(cmbKundeNr.Text) + ')';
      fFilterListe[Integer(TFilter.fltKundeNr)] := s;
    end;

    if(Trim(cmbAnalyseNr.Text) <> '')
    then begin
      s := '(Analyseart = ' +  Trim(cmbAnalyseNr.Text) + ')';
      fFilterListe[Integer(TFilter.fltAnalyseNummer)] := s;
    end;

    if(Trim(cmbAnalyseName.Text) <> '')
    then begin
      s := '(AnalyseName = ' +  QuotedStr(Trim(cmbAnalyseName.Text)) + ')';
      fFilterListe[Integer(TFilter.fltAnalyseName)] := s;
    end;

    if(Trim(cmbKundeName.Text) <> '')
    then begin
      s := '(KundeName1 = ' +  QuotedStr( Trim(cmbKundeName.Text)) + ')';
      fFilterListe[Integer(TFilter.fltKundeName)] := s;
    end;

    s := '';
    for I := 0 to fFilterListe.Count - 1
    do begin
      if(Trim(fFilterListe[i]) = '')
      then Continue;

      if(Trim(s) <> '')
      then s := s + ' and ';

      s := s + fFilterListe[i];
    end;

    grdPruef.DataSource.DataSet.Filter := s;
    grdPruef.DataSource.DataSet.Filtered := grpFilter.Checked and (Trim(s) <> '');
  finally
    grdPruef.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPruefBrow.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:= caFree;
end;

procedure TPruefBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.FuelleCombo(aCombo: TJvComboBox; aBindList: TBindList; aPruefBrowExtraSortFn: TPruefBrowExtraSortFn = nil);
var
  mTmp: TStringList;
begin
  mTmp:= TStringList.Create;
  try
    mTmp.Duplicates := TDuplicates.dupIgnore;
    mTmp.Sorted := true;

    aBindList.FillList;
    mTmp.Assign(aCombo.Items);

    if(Assigned(aPruefBrowExtraSortFn))
    then aPruefBrowExtraSortFn(mTmp);

    aCombo.Items.Clear;
    aCombo.Items.Assign(mTmp);
    aCombo.Items.Insert(0,'');
  finally
    mTmp.Free;
  end;
end;

procedure TPruefBrow.grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Application.ProcessMessages;
  TDBGridExtras.StaticDrawRow(grdPruef,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

procedure TPruefBrow.grdPruefTitleClick(Column: TColumn);
begin
  ProbeManager.SortPruefDataset(Column.FieldName);
  grdPruef.Refresh;
end;

procedure TPruefBrow.grpFilterCheckBoxClick(Sender: TObject);
begin
  grdPruef.DataSource.DataSet.Filtered := grpFilter.Checked;
end;

procedure TPruefBrow.OnAftershow(var Msg : TMessage);
begin
  self.Resize;
end;

procedure TPruefBrow.OnPruefsatzInMemTable(var Msg : TMessage);
begin
  grdPruef.DataSource.DataSet.EnableControls;
  Application.ProcessMessages;
  if(Msg.WParam = Integer(TProgressbarAction.pbaEnd))
  then begin
    FuelleCombo(cmbPI,cmbPI_Bind,SortNummern);
    FuelleCombo(cmbPB,cmbPB_Bind,SortNummern);
    FuelleCombo(cmbAnalyseNr,cmbAnalyseNr_Bind,SortNummern);
    FuelleCombo(cmbAnalyseName,cmbAnalyseName_Bind);
    FuelleCombo(cmbPaNr, cmbPaNr_Bind,SortNummern);
    FuelleCombo(cmbKundeNr, cmbKundeNr_Bind,SortNummern);
    FuelleCombo(cmbKundeName, cmbKundeName_Bind);
    FuelleCombo(cmbPbDatum, cmbPBDatum_Bind);
  end
  else grdPruef.DataSource.DataSet.DisableControls;
end;

procedure TPruefBrow.SortNummern(aNummerListe: TStringList);
var
  mTmp_NummernListe: TNummernliste;
  I: Integer;
begin
  mTmp_NummernListe:= TNummernliste.Create;
  try
    for I := 0 to aNummerListe.Count - 1
    do mTmp_NummernListe.Add(StrToInt64(aNummerListe[i]));
    mTmp_NummernListe.Sort;

    aNummerListe.Clear;
    for I := 0 to mTmp_NummernListe.Count - 1
    do aNummerListe.Add(IntToStr(mTmp_NummernListe[i]));
  finally
    mTmp_NummernListe.Free;
  end;
end;

procedure TPruefBrow.srcPruefDataChange(Sender: TObject; Field: TField);
begin
  JvStatusBar1.Panels[0].Text := Format('%d/%d',[grdPruef.DataSource.DataSet.RecNo, grdPruef.DataSource.DataSet.RecordCount]);
end;

class procedure TPruefBrow.StaticShow;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TPruefBrow) then
    begin
      Screen.Forms[i].BringToFront;
      exit;
    end;
  end;

  TPruefBrow.Create().Show();
end;



end.











