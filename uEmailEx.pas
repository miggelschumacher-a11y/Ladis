unit uEmailEx;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid;

type
  TEmailExForm = class(TForm)
    JvPanel1: TJvPanel;
    pnTop: TJvPanel;
    pnMiddle: TJvPanel;
    pnBottom: TJvPanel;
    grdEmail: TJvDBUltimGrid;
    JvDBNavigator1: TJvDBNavigator;
    srcEmail: TJvDataSource;
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  EmailExForm: TEmailExForm;

implementation

{$R *.dfm}

end.
