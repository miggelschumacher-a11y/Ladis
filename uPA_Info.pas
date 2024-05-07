unit uPA_Info;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Data.DB, JvDataSource;

type
  TPA_InfoForm = class(TForm)
    JvPanel1: TJvPanel;
    pnTop: TJvPanel;
    pnMitte: TJvPanel;
    pnBottom: TJvPanel;
    pnProbe: TJvPanel;
    JvDBUltimGrid1: TJvDBUltimGrid;
    JvPanel2: TJvPanel;
    JvDBUltimGrid2: TJvDBUltimGrid;
    srcPI: TJvDataSource;
    srcPA: TJvDataSource;
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

implementation

{$R *.dfm}

end.
