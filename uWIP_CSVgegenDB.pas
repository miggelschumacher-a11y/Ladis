unit uWIP_CSVgegenDB;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, dWorkInProgress, uWorkInProgress,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.Bind.ObjectScope, Data.Bind.Components, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Data.Bind.GenData, Data.Bind.EngExt, Vcl.Bind.DBEngExt, Vcl.Bind.Grid, Vcl.Bind.ControlList, System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors, Vcl.ControlList, Data.Bind.Grid, Data.FMTBcd, DataSnap.DBClient, Datasnap.Provider, Data.Bind.DBScope, Data.Bind.DBXScope, JvExGrids, JvStringGrid, JvSplitter,
  System.Generics.Collections, System.Generics.Defaults, Data.Bind.Controls, Vcl.Buttons, Vcl.Bind.Navigator, uWIP_PruefeDBgegenCVS, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, Vcl.StdCtrls;

type
  TWIP_CSVgegenDB_Form = class(TForm)
    JvPanel1: TJvPanel;
    grdCSV: TJvStringGrid;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    JvPanel5: TJvPanel;
    JvPanel2: TJvPanel;
    JvSplitter1: TJvSplitter;
    DataGeneratorAdapter1: TDataGeneratorAdapter;
    AdapterBindSource2: TAdapterBindSource;
    NavigatorBindSourceDB1: TBindNavigator;
    BindingsList1: TBindingsList;
    LinkGridToDataSourceAdapterBindSource2: TLinkGridToDataSource;
    statusCSV: TJvStatusBar;
    lbDateiCSV: TLabel;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure AdapterBindSource2CreateAdapter(Sender: TObject; var ABindSourceAdapter: TBindSourceAdapter);
    procedure FormDestroy(Sender: TObject);
    function CustomDateToStr(const aDateText: string):string;
    procedure JvStringGrid1VerticalScroll(Sender: TObject);
    procedure grdCSVDrawCell(Sender: TObject; ACol, ARow: LongInt; Rect: TRect; State: TGridDrawState);
  private
    fWIPdataList: TWIPdataList;
    fWIP_Manager: TWIP_Manager;
  public
    property WIP_Manager: TWIP_Manager read fWIP_Manager write fWIP_Manager;
  end;

var
  WIP_CSVgegenDB_Form: TWIP_CSVgegenDB_Form;

implementation

{$R *.dfm}

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_CSVgegenDB_Form *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TWIP_CSVgegenDB_Form.AdapterBindSource2CreateAdapter(Sender: TObject; var ABindSourceAdapter: TBindSourceAdapter);
begin
  fWIPdataList := TWIPdataList.Create;
  fWIP_Manager:= TWIP_Manager.Create;
  fWIP_Manager.WIP_PruefeDBgegenCVS.Execute('C:\Temp\abgr.csv',fWIPdataList);
//  fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.LoadFromFilename('C:\Temp\abgr.csv');
//
//  fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.FieldNames;
//
//  for mZeile := 1 to fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.Linescount-1 do
//  begin
//    mWIPdata:= TWIPdata.Create;
//    mWIPdata.AnalyseName := fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('Analysenart',mZeile);
//    mWIPdata.PI_Nr :=  fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('PI-Nr',mZeile);
//    mWIPdata.PB_Nr :=  fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('PB-Nr',mZeile);
//    TryStrToInt(fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('PaNr',mZeile),mIntVal);
//    mWIPdata.Pa_NR := mIntVal;
//
//    TryStrToInt(fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('Analyse',mZeile),mIntVal);
//    mWIPdata.AnalyseNr := mIntVal;
//    TryStrToFloat(fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('Endpreis',mZeile),mRealVal);
//    mWIPdata.Endpreis := mRealVal;
//
//    fWIPdataList.Add(mWIPdata);
//  end;

  ABindSourceAdapter := TListBindSourceAdapter<TWIPdata>.Create(Self, fWIPdataList, True);
  JvStringGrid1VerticalScroll(nil);
end;

function TWIP_CSVgegenDB_Form.CustomDateToStr(const aDateText: string): string;
begin
  result := 'test';
end;

procedure TWIP_CSVgegenDB_Form.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  WIP_CSVgegenDB_Form := nil;
end;

procedure TWIP_CSVgegenDB_Form.FormDestroy(Sender: TObject);
begin
  if Assigned(fWIP_Manager)
  then FreeAndNil(fWIP_Manager);
end;

procedure TWIP_CSVgegenDB_Form.grdCSVDrawCell(Sender: TObject; ACol, ARow: LongInt; Rect: TRect; State: TGridDrawState);
begin

  JvStringGrid1VerticalScroll(nil);
end;

procedure TWIP_CSVgegenDB_Form.JvStringGrid1VerticalScroll(Sender: TObject);
begin
  statusCSV.Panels[0].Text := Format('%d/%d',[grdCSV.Row, grdCSV.RowCount]);
end;

end.


