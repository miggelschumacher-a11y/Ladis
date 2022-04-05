unit uPruefBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  JvDBUltimGrid, Data.DB, JvDataSource, uLadisDB, uProbeManager, Typen,
  Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs,
  Vcl.Bind.Editors, Data.Bind.Components, Vcl.StdCtrls, JvExStdCtrls,
  JvCombobox, JvDBCombobox, Data.Bind.DBScope;

type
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
    JvComboBox1: TJvComboBox;
    Label4: TLabel;
    Label5: TLabel;
    JvComboBox3: TJvComboBox;
    cmbKundeNr: TJvComboBox;
    Label6: TLabel;
    Label7: TLabel;
    cmbKundeName: TJvComboBox;
    procedure FormShow(Sender: TObject);
    procedure grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fProbeManager: TProbeManager;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure OnPruefsatzInMemTable(var Msg : TMessage); message cOnPruefsatzInMemTable;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticShow; static;
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
  end;


implementation

{$R *.dfm}

uses uDBGridExtras, uInfoTextManager;

{ TPruefBrow }

{
**************************************************************************************************************************************************************************************************************************************************** TPruefBrow ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefBrow.Create;
begin
  inherited Create(Application);
  fProbeManager := TProbeManager.Create();
  fProbeManager.MsgWin := Handle;
  grdPruef.AlternateRowColor := Typen.cAlternateRowColor;
  fProbeManager.LadisDB.mtPruef.MasterSource := nil;
  fProbeManager.LadisDB.mtPruef.MasterFields := '';
  srcPruef.DataSet := fProbeManager.LadisDB.mtPruef;
  srcPruef.DataSet.Open;
  grdPruef.SortedField := 'PI';
end;

destructor TPruefBrow.Destroy;
begin
  FreeAndNil(fProbeManager);
  inherited Destroy;
end;

procedure TPruefBrow.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:= caFree;
end;

procedure TPruefBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Application.ProcessMessages;
  TDBGridExtras.StaticDrawRow(grdPruef,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

procedure TPruefBrow.OnAftershow(var Msg : TMessage);
begin
  fProbeManager.LadePruef(2020);
end;

procedure TPruefBrow.OnPruefsatzInMemTable(var Msg: TMessage);
var
  mTmp: TStringList;
begin
  grdPruef.DataSource.DataSet.EnableControls;
  Application.ProcessMessages;
  if(Msg.WParam = Integer(TProgressbarAction.pbaEnd))
  then begin
    mTmp := TStringList.Create;
    try
      mTmp.Duplicates := TDuplicates.dupIgnore;
      mTmp.Sorted := true;

      cmbPI_Bind.FillList;
      cmbPI.Items.Insert(0,'');
      mTmp.Assign(cmbPI.Items);
      cmbPI.Items.Clear;
      cmbPI.Items.Assign(mTmp);

      cmbPB_Bind.FillList;
      cmbPB.Items.Insert(0,'');
      mTmp.Assign(cmbPB.Items);
      cmbPB.Items.Clear;
      cmbPB.Items.Assign(mTmp);

      cmbAnalyseNr_Bind.FillList;
      cmbAnalyseNr.Items.Insert(0,'');
      mTmp.Assign(cmbPB.Items);
      cmbAnalyseNr.Items.Clear;
      cmbAnalyseNr.Items.Assign(mTmp);
    finally
      mTmp.Free;
    end;
  end
  else grdPruef.DataSource.DataSet.DisableControls;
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


