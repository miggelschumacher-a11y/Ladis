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
    grdCSV: TJvStringGrid;
    JvPanel4: TJvPanel;
    JvPanel5: TJvPanel;
    JvPanel2: TJvPanel;
    JvSplitter1: TJvSplitter;
    DataGeneratorAdapter1: TDataGeneratorAdapter;
    AdapterBindSource2: TAdapterBindSource;
    NavigatorBindSourceDB1: TBindNavigator;
    BindingsList1: TBindingsList;
    lbDateiCSV: TLabel;
    JvOpenDialog1: TJvOpenDialog;
    Label1: TLabel;
    edCSV: TJvEdit;
    JvBitBtn1: TJvBitBtn;
    grdWIP_DB: TJvDBGrid;
    srcWIP: TJvDataSource;
    JvDBNavigator1: TJvDBNavigator;
    lbProtDatei: TLabel;
    Button2: TButton;
    JvPanel6: TJvPanel;
    lbGridCSV: TLabel;
    JvRollOut1: TJvRollOut;
    chbNurNichtInDBgefunden: TCheckBox;
    Label3: TLabel;
    cmbPI: TJvComboBox;
    cmbPA: TJvComboBox;
    Label4: TLabel;
    LinkGridToDataSourceAdapterBindSource2: TLinkGridToDataSource;
    JvPanel3: TJvPanel;
    lbGridDB: TLabel;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure AdapterBindSource2CreateAdapter(Sender: TObject;
      var ABindSourceAdapter: TBindSourceAdapter);
    procedure FormDestroy(Sender: TObject);
    function CustomDateToStr(const aDateText: string): string;
    procedure grdCSVDrawCell(Sender: TObject; ACol, ARow: LongInt; Rect: TRect;
      State: TGridDrawState);
    procedure JvBitBtn1Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure edCSVExit(Sender: TObject);
    procedure srcWIPDataSetScrolled(Sender: TObject);
    procedure btnCheckClick(Sender: TObject);
    procedure chbNurNichtInDBgefundenClick(Sender: TObject);
    procedure cmbPIChange(Sender: TObject);
    procedure cmbPAChange(Sender: TObject);
  private
    fWIPdataWorkList,
    fWIPdataList: TWIPdataList;
    fWIP_Manager: TWIP_Manager;
    fBindSourceAdapter: TBindSourceAdapter;
    procedure OnPruefeDBgegenCVS(var Msg: TMessage); message cPruefeDBgegenCVS;
    procedure DoFilter();
    procedure LadeCSV();
    function ActiveRowColor: Cardinal;
    function RowNotFoundColor: Cardinal;
    function CellErrorColor: Cardinal;
    function CellOkColor: Cardinal;
    procedure FuelleCombos;
  protected
  public
    property WIP_Manager: TWIP_Manager read fWIP_Manager write fWIP_Manager;
  end;

var
  WIP_CSVgegenDB_Form: TWIP_CSVgegenDB_Form;

implementation

uses Calls, JclStrings;

{$R *.dfm}

{
  ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_CSVgegenDB_Form *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TWIP_CSVgegenDB_Form.AdapterBindSource2CreateAdapter(Sender: TObject;
  var ABindSourceAdapter: TBindSourceAdapter);
begin
  if (Trim(edCSV.Text) = '') then
  begin
    LadisMessage('Keine CSV-Datei ausgewählt!');
    exit;
  end;

  ABindSourceAdapter := TListBindSourceAdapter<TWIPdata>.Create(Self, fWIPdataWorkList, True);
  fWIPdataWorkList.SortPIundPB;
  fWIPdataList.Clear;
  fWIPdataList.AddRange(fWIPdataWorkList);
  fWIPdataList.SortPIundPB;
end;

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

  for I := 1 to fWIPdataWorkList.Count - 1
  do grdCSV.Cells[0, I] := IntToStr(i);

  grdCSV.Refresh;
end;

function TWIP_CSVgegenDB_Form.CustomDateToStr(const aDateText: string): string;
begin
  result := 'test';
end;

procedure TWIP_CSVgegenDB_Form.DoFilter();
var
  mPA: integer;
  mFilterList: TWIPdataList;
  i: integer;
  //--------------
  procedure ListToList(aQuelle,aZiel: TWIPdataList);
  var
    i, mIndex: integer;
  begin
    for I := 0 to aQuelle.Count-1 do
    begin
      if (aZiel.IndexOfItem(aQuelle[i], TList.TDirection.FromBeginning) < 0)
      then aZiel.Add(aQuelle[i]);
    end;
  end;
  //--------------
begin
  mFilterList := TWIPdataList.Create;
  try
    chbNurNichtInDBgefunden.OnClick := nil;
    grdCSV.OnDrawCell := nil;
    cmbPA.OnChange := nil;
    cmbPI.OnChange := nil;
    fWIPdataWorkList.Clear;
    fWIPdataWorkList.AddRange(fWIPdataList);

    if chbNurNichtInDBgefunden.Checked
    or (Trim(cmbPI.Text) <> '')
    or (Trim(cmbPA.Text) <> '')
    then begin
//      if(fWIPdataWorkList.Count <= 0)
//      then fWIPdataWorkList.AddRange(fWIPdataList);

      if chbNurNichtInDBgefunden.Checked
      then begin
        fWIPdataWorkList.FindNichtInDB(mFilterList);
        ListToList(mFilterList,fWIPdataWorkList);
      end;

      if (Trim(cmbPI.Text) <> '')
      then begin
        mFilterList.Clear;
        fWIPdataWorkList.FindPI(cmbPI.Text, mFilterList);
        fWIPdataWorkList.Clear;
        ListToList(mFilterList,fWIPdataWorkList);
      end;

      if(fWIPdataWorkList.Count <= 0)
      then fWIPdataWorkList.AddRange(fWIPdataList);

      if (Trim(cmbPA.Text) <> '')
      then begin
        mFilterList.Clear;
        TryStrToInt(cmbPA.Text, mPA);
        fWIPdataWorkList.FindPA(mPA, mFilterList);
        fWIPdataWorkList.Clear;
        ListToList(mFilterList,fWIPdataWorkList);
      end;
    end;

    fWIPdataWorkList.SortPIundPB;
    grdCSV.Refresh;
    AdapterBindSource2.Adapter.Refresh;
    grdCSV.OnDrawCell := grdCSVDrawCell;
    chbNurNichtInDBgefunden.OnClick := chbNurNichtInDBgefundenClick;
    cmbPA.OnChange := cmbPAChange;
    cmbPI.OnChange := cmbPIChange;
  finally
    mFilterList.Clear;
  end;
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

procedure TWIP_CSVgegenDB_Form.FormCreate(Sender: TObject);
begin
  fWIPdataList := TWIPdataList.Create;
  fWIPdataWorkList := TWIPdataList.Create;
  fWIP_Manager := TWIP_Manager.Create;

  if not fWIP_Manager.WorkInProgressData.cdsWIP_Protokoll.Active
  then fWIP_Manager.WorkInProgressData.cdsWIP_Protokoll.CreateDataSet;

  srcWIP.DataSet := fWIP_Manager.WorkInProgressData.cdsWIP_Protokoll;
  fBindSourceAdapter := TListBindSourceAdapter<TWIPdata>.Create(Self,fWIPdataWorkList, True);
  AdapterBindSource2.Adapter := fBindSourceAdapter;
  AdapterBindSource2.Active := True;
end;

procedure TWIP_CSVgegenDB_Form.FormDestroy(Sender: TObject);
begin
  if Assigned(fWIP_Manager)
  then FreeAndNil(fWIP_Manager);

  fWIPdataList.Free;
end;

procedure TWIP_CSVgegenDB_Form.FuelleCombos;
var
  I: Integer;
  mOldValPI,
  mOldValPA: string;
  mComboValues: TStringlist;
begin
  mComboValues:= TStringlist.Create;
  try
    mComboValues.Sorted := true;
    mComboValues.Duplicates := TDuplicates.dupIgnore;

    for I := 0 to fWIPdataList.Count-1
    do mComboValues.Add(fWIPdataList[i].PI_Nr);

    mOldValPI := cmbPI.Text;
    cmbPI.Items.Clear;
    cmbPI.Items.Assign(mComboValues);
    cmbPI.Items.Insert(0,'');
    i := cmbPI.Items.IndexOf(mOldValPI);

    if(i > -1)
    then cmbPI.ItemIndex := i
    else cmbPI.ItemIndex := 0;

    mComboValues.Clear;

    for I := 0 to fWIPdataList.Count-1
    do mComboValues.Add(IntToStr(fWIPdataList[i].PA_Nr));

    mOldValPA := cmbPA.Text;
    cmbPA.Items.Clear;
    cmbPA.Items.Assign(mComboValues);
    cmbPA.Items.Insert(0,'');
    i := cmbPA.Items.IndexOf(mOldValPA);

    if(i > -1)
    then cmbPA.ItemIndex := i
    else cmbPA.ItemIndex := 0;
  finally
    mComboValues.Free;
  end;
end;

procedure TWIP_CSVgegenDB_Form.grdCSVDrawCell(Sender: TObject;
  ACol, ARow: LongInt; Rect: TRect; State: TGridDrawState);
begin
  // TGridDrawStateItem = (gdSelected, gdFocused, gdFixed, gdRowSelected,
  // gdHotTrack, gdPressed);
  // TGridDrawState = set of TGridDrawStateItem;

  if (not(TGridDrawStateItem.gdFixed in State)
  and (fWIPdataWorkList.Count > 0)
  and (fWIPdataWorkList[ARow-1].CheckStatus = TWIP_Fehler.wipNichtInDBgefunden))
  then grdCSV.Canvas.Brush.Color := RowNotFoundColor
  else grdCSV.Canvas.Brush.Color := clWhite;

  if (TGridDrawStateItem.gdFixed in State)
  then grdCSV.Canvas.Brush.Color := clBtnFace;

  if (ARow = grdCSV.Row)
  then grdCSV.Canvas.Brush.Color := ActiveRowColor;

   grdCSV.Canvas.FillRect(Rect);

  if (not(TGridDrawStateItem.gdFixed in State))
  then begin
    if((aCol = 0)and(aRow > 0))
    then grdCSV.Canvas.TextOut(Rect.Left + 2, Rect.Top + 2, IntToStr(aRow))
    else grdCSV.Canvas.TextOut(Rect.Left + 2, Rect.Top + 2, grdCSV.Cells[ACol, ARow]);
  end
  else begin
    if(aRow = 0)
    then grdCSV.Canvas.TextOut(Rect.Left + 2, Rect.Top + 2, grdCSV.Cells[aCol, aRow]);
  end;

  if((aCol = 0)
  and(aRow > 0)
  and (Trim(grdCSV.Cells[1, aRow + 1]) <> ''))
  then begin
    fWIP_Manager.WorkInProgressData.cdsWIP_Protokoll.Filtered := false;
    fWIP_Manager.WorkInProgressData.cdsWIP_Protokoll.Filter := 'PI = ' + grdCSV.Cells[1, aRow + 1];
    fWIP_Manager.WorkInProgressData.cdsWIP_Protokoll.Filtered := true;
  end;

  if(fWIPdataWorkList.Count = 0)
  then lbGridCSV.Caption := 'CSV-Grid 0/0'
  else lbGridCSV.Caption := Format('CSV-Grid %d/%d',[grdCSV.Row, grdCSV.RowCount - 1]);
end;

function TWIP_CSVgegenDB_Form.ActiveRowColor: Cardinal;
begin
  result := RGB(255, 255, 204);
end;

function TWIP_CSVgegenDB_Form.CellOkColor: Cardinal;
begin
  result := RGB(155, 255, 153);
end;

procedure TWIP_CSVgegenDB_Form.chbNurNichtInDBgefundenClick(Sender: TObject);
begin
  DoFilter;
end;

procedure TWIP_CSVgegenDB_Form.cmbPAChange(Sender: TObject);
begin
  DoFilter();
end;

procedure TWIP_CSVgegenDB_Form.cmbPIChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TWIP_CSVgegenDB_Form.LadeCSV;
begin
  Cursor := crHourGlass;
  try
//    if fWIP_Manager.WIP_PruefeDBgegenCVS.Execute(edCSV.Text, fWIPdataWorkList, Handle)
//    then begin
//      fWIPdataList.Clear;
//      fWIPdataWorkList.SortPIundPB;
//      fWIPdataList.AddRange(fWIPdataWorkList);
//      AdapterBindSource2.Adapter.Refresh;
//      FuelleCombos;
//      lbDateiCSV.Caption := edCSV.Text;
//    end;

    fWIPdataWorkList.Clear;
    fWIP_Manager.WIP_PruefeDBgegenCVS.Execute(edCSV.Text, fWIPdataWorkList, Handle);
    fWIPdataList.Clear;
    fWIPdataWorkList.SortPIundPB;
    fWIPdataList.AddRange(fWIPdataWorkList);
    AdapterBindSource2.Adapter.Refresh;
    FuelleCombos;
    lbDateiCSV.Caption := edCSV.Text;
  finally
    Cursor := crDefault;
  end;

  btnCheckClick(nil);
end;

procedure TWIP_CSVgegenDB_Form.OnPruefeDBgegenCVS(var Msg: TMessage);
begin
  AdapterBindSource2.Adapter.Refresh;
end;

function TWIP_CSVgegenDB_Form.CellErrorColor: Cardinal;
begin
  result := RGB(255, 204, 153);
end;

procedure TWIP_CSVgegenDB_Form.JvBitBtn1Click(Sender: TObject);
begin
  if JvOpenDialog1.Execute
  then begin
    edCSV.Text := JvOpenDialog1.FileName;
    LadeCSV();
  end;
end;

function TWIP_CSVgegenDB_Form.RowNotFoundColor: Cardinal;
begin
  result := RGB(255, 204, 204);
end;

procedure TWIP_CSVgegenDB_Form.srcWIPDataSetScrolled(Sender: TObject);
begin
  lbGridDB.Caption := Format('Protokoll-Grid %d/%d',[grdWIP_DB.DataSource.DataSet.RecNo, grdWIP_DB.DataSource.DataSet.RecordCount]);
end;

end.
