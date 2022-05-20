unit uGlimsImportForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls,
  Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, dPerformanceInfo,
  JvTimer, Typen, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, Data.Bind.EngExt,
  Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs, Data.Bind.Components,
  Data.Bind.DBScope, Vcl.Bind.Editors, Vcl.ComCtrls, JvExComCtrls, JvStatusBar,
  Vcl.Menus, JvMenus, Data.Win.ADODB;

type
  TGlimsImportForm = class(TForm)
      JvPanel1: TJvPanel;
      JvPanel2: TJvPanel;
      JvPanel4: TJvPanel;
      grdPruef: TJvDBUltimGrid;
      JvDBNavigator1: TJvDBNavigator;
      srcPruef: TJvDataSource;
      JvTimer1: TJvTimer;
      cmbPI: TJvComboBox;
      Label1: TLabel;
    JvStatusBar1: TJvStatusBar;
    JvPopupMenu1: TJvPopupMenu;
    mnPIoeffnen: TMenuItem;
    mnKundeOeffnen: TMenuItem;
    mnAnalyseoeffnen: TMenuItem;
    Label2: TLabel;
    procedure FormShow(Sender: TObject);
    procedure cmbPIChange(Sender: TObject);
    procedure grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure JvTimer1Timer(Sender: TObject);
    procedure srcPruefDataSetScrolled(Sender: TObject);
    procedure mnPIoeffnenClick(Sender: TObject);
    procedure mnKundeOeffnenClick(Sender: TObject);
    procedure mnAnalyseoeffnenClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure cmbPIDropDown(Sender: TObject);
    procedure cmbPICloseUp(Sender: TObject);
  private
    type
      TFilter = (fltPI,
                 fltPBG_Druck);
  private
      fPerformanceInfoData: TPerformanceInfoData;
      fFilterListe: TStringList;
    const
      cOhne = 'Ohne';
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    function PruefNull(const aText: string; const aNullWert: string = '0'): string;
  public
    constructor Create(aOwner: TComponent; const aConnectionString: string);
    destructor Destroy; override;
    procedure DoRefresh;
    class procedure StaticShow(aOwner: TComponent; const aConnectionString: string); static;
    procedure DoFilter;
    property PerformanceInfoData: TPerformanceInfoData read fPerformanceInfoData;
  end;


implementation


uses uNummernliste, uDBGridExtras;
{
************************************************************************************************************************************************************************************************************************************************* TGlimsImportForm *************************************************************************************************************************************************************************************************************************************************
}
procedure TGlimsImportForm.cmbPICloseUp(Sender: TObject);
begin
  JvTimer1.Enabled := true;
end;

procedure TGlimsImportForm.cmbPIDropDown(Sender: TObject);
begin
  JvTimer1.Enabled := false;
end;

constructor TGlimsImportForm.Create(aOwner: TComponent; const aConnectionString: string);
var
  f: TFilter;
begin
  inherited Create(aOwner);
  grdPruef.AlternateRowColor := Typen.cAlternateRowColor;
  fPerformanceInfoData := TPerformanceInfoData.Create(aConnectionString);

  fFilterListe := TStringList.Create();
  for f := Low(TFilter)  to High(TFilter)
  do fFilterListe.Add('');
end;

destructor TGlimsImportForm.Destroy;
begin
  FreeAndNil(fFilterListe);
  FreeAndNil(fPerformanceInfoData);
  inherited Destroy;
end;

procedure TGlimsImportForm.cmbPIChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TGlimsImportForm.DoFilter;
var
  s : string;
  I: integer;
begin
  if not Assigned(grdPruef.DataSource.Dataset)
  or not grdPruef.DataSource.Dataset.Active
  then exit;

  s := '';
  grdPruef.DataSource.DataSet.DisableControls;
  try
    grdPruef.DataSource.DataSet.Filter := '';

    for I := 0 to fFilterListe.Count - 1
    do fFilterListe[i] := '';

    if(Trim(cmbPI.Text)<> '')
    then begin
      s := '(PI = ' + PruefNull(cmbPI.Text) + ')';
      fFilterListe[Integer(TFilter.fltPI)] := s;
    end;

//    if(chbDruck_PBGoffen.Checked)
//    then begin
//      s := '(DruckZeitpunktPBS > ' + QuotedStr('30.12.1899') + ')';
//      fFilterListe[Integer(TFilter.fltPBG_Druck)] := s;
//    end;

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
    grdPruef.DataSource.DataSet.Filtered := (Trim(s) <> '');
  finally
    grdPruef.DataSource.DataSet.EnableControls;
  end;
//PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TGlimsImportForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TGlimsImportForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TGlimsImportForm.grdPruefDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdPruef,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

procedure TGlimsImportForm.JvTimer1Timer(Sender: TObject);
var
  mOrgID: Integer;
begin
  if(Assigned(srcPruef.DataSet))
  then begin
    mOrgID := srcPruef.DataSet.FieldByName('ID').AsInteger;
    srcPruef.DataSet.DisableControls;
  end;

  try
    // PerformanceInfoData.LadeNichtGedrucktePBG(srcPruef);
    DoRefresh;
  finally
    if(Assigned(srcPruef.DataSet))
    then begin
      srcPruef.DataSet.EnableControls;
      srcPruef.DataSet.Locate('ID',mOrgID,[]);
    end;
  end;
end;

procedure TGlimsImportForm.mnAnalyseoeffnenClick(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  or (srcPruef.DataSet.FieldByName('AnalyseNr').AsInteger = 0)
  then exit;

  PostMessage( Application.MainFormHandle , cOnShowAnalyse, grdPruef.DataSource.DataSet.FieldByName('AnalyseNr').AsInteger , 0);
  Application.ProcessMessages;
end;

procedure TGlimsImportForm.mnKundeOeffnenClick(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  or (srcPruef.DataSet.FieldByName('KundeNr').AsInteger = 0)
  then exit;

  PostMessage(Application.MainFormHandle,
              cOnShowKunde,
              srcPruef.DataSet.FieldByName('KundeNr').AsInteger, 0);
end;

procedure TGlimsImportForm.mnPIoeffnenClick(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  then exit;

  PostMessage(Application.MainFormHandle,
              cOnShowProbe,
              srcPruef.DataSet.FieldByName('PI').AsInteger,
              srcPruef.DataSet.FieldByName('ULfdNr').AsInteger);
end;

procedure TGlimsImportForm.OnAftershow(var Msg : TMessage);
begin
  DoRefresh;
  JvTimer1.Enabled := true;
end;

function TGlimsImportForm.PruefNull(const aText: string; const aNullWert: string = '0'): string;
begin
  if(SameText(aText,cOhne))
  then result := aNullWert
  else result := Trim(aText);
end;

procedure TGlimsImportForm.DoRefresh;
var
  mTmpPI_List: TNummernliste;
  I: Integer;
  mPI64: Int64;
  mPI_Text: string;
begin
  mTmpPI_List:= TNummernliste.Create();
  try
    PerformanceInfoData.LadeNichtGedrucktePBG(srcPruef);

    srcPruef.DataSet.DisableControls;
    srcPruef.DataSet.First;
    while not srcPruef.DataSet.Eof
    do begin
      mTmpPI_List.Add(srcPruef.DataSet.FieldByName('PI').AsLargeInt);
      srcPruef.DataSet.Next;
    end;//while
    srcPruef.DataSet.First;
    srcPruef.DataSet.EnableControls;

    mTmpPI_List.Sort();

    cmbPI.Items.Clear;
    for I := 0 to mTmpPI_List.Count - 1
    do begin
      mPI_Text := IntToStr(mTmpPI_List[i]);
      if(cmbPI.Items.IndexOf(mPI_Text) = -1)
      and (Trim(mPI_Text) <> '')
      then cmbPI.Items.Add(mPI_Text);
    end;//for

    cmbPI.Items.Insert(0,'');
  finally
    mTmpPI_List.Free;
  end;

end;

procedure TGlimsImportForm.srcPruefDataSetScrolled(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  then JvStatusBar1.SimpleText := ''
  else JvStatusBar1.SimpleText := Format('%d/%d',[TAdoQuery(srcPruef.DataSet).RecNo,TAdoQuery(srcPruef.DataSet).RecordCount]);

end;

class procedure TGlimsImportForm.StaticShow(aOwner: TComponent; const aConnectionString: string);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TGlimsImportForm) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TGlimsImportForm.Create(aOwner,aConnectionString).Show();
end;

{$R *.dfm}

end.











