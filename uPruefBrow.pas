unit uPruefBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  JvDBUltimGrid, Data.DB, JvDataSource, uLadisDB, uProbeManager, Typen,
  Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs,
  Vcl.Bind.Editors, Data.Bind.Components;

type
  TPruefBrow = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    grdPruef: TJvDBUltimGrid;
    srcPruef: TJvDataSource;
    procedure FormShow(Sender: TObject);
    procedure grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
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

uses uDBGridExtras;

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
end;

destructor TPruefBrow.Destroy;
begin
  FreeAndNil(fProbeManager);
  inherited Destroy;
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
begin
  grdPruef.DataSource.DataSet.EnableControls;
  Application.ProcessMessages;
  grdPruef.DataSource.DataSet.DisableControls;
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


