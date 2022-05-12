unit uProbenBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids,
  JvExDBGrids, JvDBGrid, JvDBUltimGrid, uProbeManager, Typen, Vcl.ComCtrls,
  JvExComCtrls, JvComCtrls, JvStringHolder, JvSplitter, JvRollOut, JvExStdCtrls,
  JvEdit, Vcl.StdCtrls, Vcl.DBCtrls, JvGroupBox;

type
  TProbenBrow = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    grdProbe: TJvDBUltimGrid;
    srcProbe: TJvDataSource;
    JvPanel3: TJvPanel;
    JvSplitter1: TJvSplitter;
    JvPageControl1: TJvPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    DBMemo1: TDBMemo;
    JvEdit2: TJvEdit;
    JvPanel4: TJvPanel;
    roKunden: TJvRollOut;
    JvEdit1: TJvEdit;
    JvEdit3: TJvEdit;
    JvGroupBox1: TJvGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    JvGroupBox2: TJvGroupBox;
    Label3: TLabel;
    Label4: TLabel;
    JvEdit4: TJvEdit;
    JvEdit5: TJvEdit;
    JvGroupBox3: TJvGroupBox;
    Label5: TLabel;
    Label6: TLabel;
    JvEdit6: TJvEdit;
    JvEdit7: TJvEdit;
    Label7: TLabel;
    JvEdit8: TJvEdit;
    Label8: TLabel;
    JvEdit9: TJvEdit;
    Label9: TLabel;
    JvEdit10: TJvEdit;
    Label10: TLabel;
    Label11: TLabel;
    DBMemo2: TDBMemo;
    Label12: TLabel;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure grdProbeDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormShow(Sender: TObject);
  private
    fProbeManager: TProbeManager;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    constructor Create; overload;
    destructor Destroy; override;
    class procedure StaticShow; static;
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
  end;


implementation


uses uDBGridExtras;

{
*************************************************************************************************************************************************************************************************************************************************** TProbenBrow ****************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenBrow.Create;
begin
  inherited Create(Application);
  fProbeManager := TProbeManager.Create();
  grdProbe.AlternateRowColor := Typen.cAlternateRowColor;
  srcProbe.DataSet := fProbeManager.LadisDB.mtProbe;
  srcProbe.DataSet.Open;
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

procedure TProbenBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TProbenBrow.grdProbeDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Application.ProcessMessages;
  TDBGridExtras.StaticDrawRow(grdProbe,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

procedure TProbenBrow.OnAftershow(var Msg : TMessage);
begin
  fProbeManager.LadeProben(2022, srcProbe);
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
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TProbenBrow.Create().Show();
end;

{$R *.dfm}

end.




