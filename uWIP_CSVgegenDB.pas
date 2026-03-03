unit uWIP_CSVgegenDB;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, dWorkInProgress, uWorkInProgress,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.Bind.ObjectScope, Data.Bind.Components, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Data.Bind.GenData, Data.Bind.EngExt, Vcl.Bind.DBEngExt, Vcl.Bind.Grid, Vcl.Bind.ControlList, System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors, Vcl.ControlList, Data.Bind.Grid, Data.FMTBcd, DataSnap.DBClient, Datasnap.Provider, Data.Bind.DBScope, Data.Bind.DBXScope, JvExGrids, JvStringGrid, JvSplitter,
  System.Generics.Collections, System.Generics.Defaults;

type
  TWIP_CSVgegenDB_Form = class(TForm)
    JvPanel1: TJvPanel;
    JvStringGrid1: TJvStringGrid;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    JvPanel5: TJvPanel;
    JvPanel2: TJvPanel;
    JvSplitter1: TJvSplitter;
    DataGeneratorAdapter1: TDataGeneratorAdapter;
    AdapterBindSource2: TAdapterBindSource;
    BindingsList1: TBindingsList;
    LinkGridToDataSourceAdapterBindSource2: TLinkGridToDataSource;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure AdapterBindSource2CreateAdapter(Sender: TObject; var ABindSourceAdapter: TBindSourceAdapter);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    fWIPdataList: TObjectList<TWIPdata>;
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
var
  mWIPdata: TWIPdata;
  mIntVal, mZeile: Integer;
  mRealVal: Double;
begin
  fWIPdataList := TObjectList<TWIPdata>.Create;

//
//  mWIPdata:= TWIPdata.Create;
//  mWIPdata.AnalyseName := 'Meier';
//  mWIPdata.AnalyseNr := 4711;
//  mWIPdata.Endpreis := 1.78;
//  fWIPdataList.Add(mWIPdata);
//
//  mWIPdata:= TWIPdata.Create;
//  mWIPdata.AnalyseName := 'Mueller';
//  mWIPdata.AnalyseNr := 4713;
//  mWIPdata.Endpreis := 1.2;
//  fWIPdataList.Add(mWIPdata);

//  fWIP_Manager.WIP_PruefeDBgegenCVS.Execute('C:\Temp\abgr.csv');
//  if not FileExists('C:\Temp\abgr.csv')
//  then begin
//    DoFehler(Format('Konnte "%s" nicht finden!',[aDateinameCSV]));
//    Exit;
//  end;

  fWIP_Manager:= TWIP_Manager.Create;
  fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.LoadFromFilename('C:\Temp\abgr.csv');

  for mZeile := 0 to fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.Linescount-1 do
  begin
    mWIPdata:= TWIPdata.Create;
    mWIPdata.AnalyseName := fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('Analyse',mZeile);
    TryStrToInt(fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('Analysenart',mZeile),mIntVal);
    mWIPdata.AnalyseNr := mIntVal;
    TryStrToFloat(fWIP_Manager.WIP_PruefeDBgegenCVS.CsvReader.GetValue('Endpreis',mZeile),mRealVal);
    mWIPdata.Endpreis := mRealVal;
    fWIPdataList.Add(mWIPdata);
  end;

  ABindSourceAdapter := TListBindSourceAdapter<TWIPdata>.Create(Self, fWIPdataList, True);
end;

procedure TWIP_CSVgegenDB_Form.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  WIP_CSVgegenDB_Form := nil;
end;

procedure TWIP_CSVgegenDB_Form.FormCreate(Sender: TObject);
var
  s: string;
begin
//  AdapterBindSource2.Active := true;

//  AdapterBindSource2<. := TListBindSourceAdapter<TWIPdata>.Create(Self, fWIPdataList, True);
//  ABindSourceAdapter := TListBindSourceAdapter<TWIPdata>.Create(Self, fWIPdataList, True);

end;

procedure TWIP_CSVgegenDB_Form.FormDestroy(Sender: TObject);
begin
  FreeAndNil(fWIP_Manager);
end;

end.


