unit uLafaktuBelegForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, Typen,
  JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids,
  JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.ComCtrls, JvExComCtrls, JvComCtrls,
  uLafaktuExportManager;

type
  TLafaktuBelegForm = class(TForm)
    srcKopf: TJvDataSource;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel4: TJvPanel;
    JvTabControl1: TJvTabControl;
    grdKopf: TJvDBUltimGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fLafaktuExportManager: TLafaktuExportManager;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    property LafaktuExportManager: TLafaktuExportManager read fLafaktuExportManager write fLafaktuExportManager;
  end;

implementation

uses uLafaktuMemData, Funktion, DateUtils;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************ TLafaktuBelegForm *************************************************************************************************************************************************************************************************************************************************
}
procedure TLafaktuBelegForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TLafaktuBelegForm.FormCreate(Sender: TObject);
var
  mJahr : integer;
begin
  mJahr := YearOf(now);
  fLafaktuExportManager := TLafaktuExportManager.Create(Main.CurrentConString,mJahr, mJahr, true);
end;

procedure TLafaktuBelegForm.FormDestroy(Sender: TObject);
begin
  fLafaktuExportManager.Free;
end;

procedure TLafaktuBelegForm.OnAftershow(var Msg : TMessage);
begin
  fLafaktuExportManager.DoBrowData(true); // true => ClearBrowData
end;

end.



