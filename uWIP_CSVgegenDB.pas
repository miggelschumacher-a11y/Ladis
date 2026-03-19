unit uWIP_CSVgegenDB;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, dWorkInProgress, uWorkInProgress, Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Data.Bind.ObjectScope, Data.Bind.Components, Data.DB,
  JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  Data.Bind.GenData, Data.Bind.EngExt, Vcl.Bind.DBEngExt, Vcl.Bind.Grid,
  Vcl.Bind.ControlList, System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors,
  Vcl.ControlList, Data.Bind.Grid, Data.FMTBcd, DataSnap.DBClient,
  DataSnap.Provider, Data.Bind.DBScope, Data.Bind.DBXScope, JvExGrids,
  JvStringGrid, JvSplitter,
  System.Generics.Collections, System.Generics.Defaults, Data.Bind.Controls,
  Vcl.Buttons, Vcl.Bind.Navigator, uWIP_PruefeDBgegenCVS, Vcl.ComCtrls,
  JvExComCtrls, JvStatusBar, Vcl.StdCtrls, JvExButtons, JvBitBtn, JvExStdCtrls,
  JvEdit, JvDialogs, Vcl.DBCtrls, JvDBControls, JvRollOut, JvCombobox;

type
  TWIP_CSVgegenDB_Form = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel4: TJvPanel;
    pnProt: TJvPanel;
    JvPanel2: TJvPanel;
    JvSplitter1: TJvSplitter;
    lbDateiCSV: TLabel;
    JvOpenDialog1: TJvOpenDialog;
    Label1: TLabel;
    edCSV: TJvEdit;
    JvBitBtn1: TJvBitBtn;
    grdWIP_DB: TJvDBGrid;
    srcWIP: TJvDataSource;
    JvDBNavigator1: TJvDBNavigator;
    JvPanel3: TJvPanel;
    lbGridDB: TLabel;
    DBMemo1: TDBMemo;
    lbDB_ProtText: TDBText;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    function CustomDateToStr(const aDateText: string): string;
    procedure JvBitBtn1Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure edCSVExit(Sender: TObject);
    procedure srcWIPDataSetScrolled(Sender: TObject);
    procedure btnCheckClick(Sender: TObject);
    procedure grdWIP_DBDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    fWIP_Manager: TWIP_Manager;
    procedure OnPruefeDBgegenCVS(var Msg: TMessage); message cPruefeDBgegenCVS;
    procedure LadeCSV();
  protected
  public
    property WIP_Manager: TWIP_Manager read fWIP_Manager write fWIP_Manager;
  end;

var
  WIP_CSVgegenDB_Form: TWIP_CSVgegenDB_Form;

implementation

uses Calls, uDBGridExtras;

{$R *.dfm}

{
  ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_CSVgegenDB_Form *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TWIP_CSVgegenDB_Form.Button1Click(Sender: TObject);
begin
  // AdapterBindSource2.OnCreateAdapter := AdapterBindSource2CreateAdapter;
  if (Trim(edCSV.Text) = '') then
  begin
    LadisMessage('Keine CSV-Datei ausgewählt!');
    exit;
  end;
end;

procedure TWIP_CSVgegenDB_Form.btnCheckClick(Sender: TObject);
var
  I: Integer;
begin
//  fWIP_Manager.CheckCSVvsDB(fWIPdataWorkList);
//  fWIPdataWorkList.SortPIundPB;

end;

function TWIP_CSVgegenDB_Form.CustomDateToStr(const aDateText: string): string;
begin
  result := 'test';
end;

procedure TWIP_CSVgegenDB_Form.edCSVExit(Sender: TObject);
begin
  if (Trim(edCSV.Text) = '')
  then exit;

  if (not FileExists(edCSV.Text))
  then LadisMessage(Format('"%s" existiert nicht!', [edCSV.Text]))
  else LadeCSV();
end;

procedure TWIP_CSVgegenDB_Form.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caFree;
  WIP_CSVgegenDB_Form := nil;
end;

procedure TWIP_CSVgegenDB_Form.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if Assigned(fWIP_Manager.WIP_PruefeDBgegenCVS.LadisProgressForm)
  and fWIP_Manager.WIP_PruefeDBgegenCVS.LadisProgressForm.InProgress
  then begin
    CanClose := LadisJaNein('Laden der CSV-Daten abbrechen?', TMsgDlgBtn.mbNo);
    fWIP_Manager.WIP_PruefeDBgegenCVS.LadisProgressForm.BringToFront;
  end;
end;

procedure TWIP_CSVgegenDB_Form.FormCreate(Sender: TObject);
begin
  fWIP_Manager := TWIP_Manager.Create;
  grdWIP_DB.AlternateRowColor := Typen.cAlternateRowColor;
  if not fWIP_Manager.WorkInProgressData.cdsWIP.Active
  then fWIP_Manager.WorkInProgressData.cdsWIP.CreateDataSet;

  srcWIP.DataSet := fWIP_Manager.WorkInProgressData.cdsWIP;
end;

procedure TWIP_CSVgegenDB_Form.FormDestroy(Sender: TObject);
begin
  if Assigned(fWIP_Manager)
  then FreeAndNil(fWIP_Manager);
end;

procedure TWIP_CSVgegenDB_Form.grdWIP_DBDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  if grdWIP_DB.DataSource.DataSet.IsEmpty then
    exit;

  TDBGridExtras.StaticDrawRow(grdWIP_DB, Rect, Column.Field, cActiveRowBk, State, []);
end;

procedure TWIP_CSVgegenDB_Form.LadeCSV;
begin
  Cursor := crHourGlass;
  try
    lbGridDB.Visible := false;
    lbDB_ProtText.Visible := false;
    fWIP_Manager.WIP_PruefeDBgegenCVS.Execute(edCSV.Text, Handle);
    lbDateiCSV.Caption := edCSV.Text;
    lbDB_ProtText.Visible := true;
    lbGridDB.Visible := true;
    srcWIPDataSetScrolled(nil);

    if(grdWIP_DB.DataSource.DataSet.IsEmpty)
    then LadisMessage('Laden der CSV-Daten ist fertig!'+#13#10+'Konnte keine Fehler finden!')
    else LadisMessage('Laden der CSV-Daten ist fertig!'+#13#10+Format('%d Fehler gefunden!',[grdWIP_DB.DataSource.DataSet.RecordCount]))
  finally
    Cursor := crDefault;
  end;

  btnCheckClick(nil);
end;

procedure TWIP_CSVgegenDB_Form.OnPruefeDBgegenCVS(var Msg: TMessage);
begin
end;

procedure TWIP_CSVgegenDB_Form.JvBitBtn1Click(Sender: TObject);
begin
  if JvOpenDialog1.Execute
  then begin
    edCSV.Text := JvOpenDialog1.FileName;
    LadeCSV();
  end;
end;

procedure TWIP_CSVgegenDB_Form.srcWIPDataSetScrolled(Sender: TObject);
begin
  if lbGridDB.Visible
  then lbGridDB.Caption := Format('%d/%d',[grdWIP_DB.DataSource.DataSet.RecNo, grdWIP_DB.DataSource.DataSet.RecordCount]);
end;

end.
