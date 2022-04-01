unit uProbenBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids,
  JvExDBGrids, JvDBGrid, JvDBUltimGrid, uProbeManager;

type
  TProbenBrow = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    grdProbe: TJvDBUltimGrid;
    srcProbe: TJvDataSource;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure grdProbeDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    fProbeManager: TProbeManager;
  public
    constructor Create; overload;
    destructor Destroy; override;
    class procedure StaticShow; static;
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TProbenBrow ****************************************************************************************************************************************************************************************************************************************************
}

uses Typen, uDBGridExtras;
constructor TProbenBrow.Create;
begin
  inherited Create(Application);
  fProbeManager := TProbeManager.Create();
  fProbeManager.LadeProben(2022, srcProbe);
  grdProbe.AlternateRowColor := Typen.cAlternateRowColor;
//  srcProbe
end;

destructor TProbenBrow.Destroy;
begin
  FreeAndNil(fProbeManager);
  inherited Destroy;
end;

procedure TProbenBrow.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TProbenBrow.grdProbeDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdProbe,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

class procedure TProbenBrow.StaticShow;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TProbenBrow) then
    begin
      Screen.Forms[i].BringToFront;
      exit;
    end;
  end;

  TProbenBrow.Create().Show();
end;

{$R *.dfm}

end.




