unit uLarborArbeitsListeForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Data.DB, uLarborArbeitsListeData,
  Vcl.Grids, Vcl.DBGrids, Vcl.StdCtrls, frxClass, frxDBSet, frxPreview,Typen,
  Data.Win.ADODB, Vcl.ComCtrls, Vcl.ToolWin, Vcl.DBCtrls, Sonstig, Calls ;

type
  TLarborArbeitsListeForm = class(TForm)
    Panel1: TPanel;
    Panel3: TPanel;
    srcListe: TDataSource;
    grdList: TDBGrid;
    Report: TfrxReport;
    frxPreview1: TfrxPreview;
    frxDBDataset1: TfrxDBDataset;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    tabDrucken: TTabSheet;
    DBNavigator2: TDBNavigator;
    Panel2: TPanel;
    chkSalmonella: TCheckBox;
    chkListeriaMonocytogenes: TCheckBox;
    chkEHEC: TCheckBox;
    chkClostridiumPerfringens: TCheckBox;
    btnListeGenerieren: TButton;
    Panel5: TPanel;
    btnDrucken: TButton;
    srcLastDate: TDataSource;
    chkListeria24H: TCheckBox;
    chkListeriaSpp: TCheckBox;
    tbDruck: TTabSheet;
    DBGrid1: TDBGrid;
    TabSheet2: TTabSheet;
    Panel4: TPanel;
    grdParaList: TDBGrid;
    srcParaListe: TDataSource;
    DBNavigator1: TDBNavigator;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure PageControl1Change(Sender: TObject);
    procedure btnListeGenerierenClick(Sender: TObject);
    procedure btnDruckenClick(Sender: TObject);
    procedure ReportAfterPrintReport(Sender: TObject);
    procedure srcParaListeDataChange(Sender: TObject; Field: TField);
  private
    { Private-Deklarationen }
    FLarborArbeitsListeData : TLarborArbeitsListeData;
    function genListe:Boolean;
    procedure Drucken(aVorschau : Boolean);
  public
    { Public-Deklarationen }
    class procedure Execute;
  end;

var
  LarborArbeitsListeForm : TLarborArbeitsListeForm;

implementation

{$R *.dfm}

uses
  TypInfo, dAnalyseArt;

procedure TLarborArbeitsListeForm.btnDruckenClick(Sender: TObject);
begin
  if not srcListe.DataSet.Active then
    if not genListe then
      exit;

  if srcListe.DataSet.IsEmpty then
    raise Exception.Create('Keine Daten zum Drucken!');

  Drucken(false);
end;

procedure TLarborArbeitsListeForm.btnListeGenerierenClick(Sender: TObject);
begin
  genListe;
end;

procedure TLarborArbeitsListeForm.Drucken(aVorschau: Boolean);
var
  i : Integer;
begin
  srcListe.DataSet.DisableControls;
  try
    i := srcListe.DataSet.FieldByName('ID').AsInteger;
    Report.PrepareReport(true);
    srcListe.DataSet.Locate('ID',i,[]);
    if aVorschau then
      Report.ShowPreparedReport
    else
      Report.Print;
  finally
    srcListe.DataSet.EnableControls;
  end;
end;

class procedure TLarborArbeitsListeForm.Execute;
begin
  if not Assigned(LarborArbeitsListeForm) then
  begin
    LarborArbeitsListeForm := TLarborArbeitsListeForm.Create(Application);
    LarborArbeitsListeForm.Show;
  end
  else
    LarborArbeitsListeForm.BringToFront;
end;

procedure TLarborArbeitsListeForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caFree;
  LarborArbeitsListeForm := nil;
end;

procedure TLarborArbeitsListeForm.FormCreate(Sender: TObject);
var
  I : Integer;
  g : TLarborArbeitsListeData.TGruppe;
begin
  FLarborArbeitsListeData := TLarborArbeitsListeData.Create(self);
  FLarborArbeitsListeData.qrList.Open;
  FLarborArbeitsListeData.qrParaListe.Open;
  srcListe.DataSet := FLarborArbeitsListeData.cdListe;
  srcLastDate.DataSet := FLarborArbeitsListeData.qrLastPrintDate;
  srcParaListe.DataSet := FLarborArbeitsListeData.qrParaListe;
  FLarborArbeitsListeData.qrLastPrintDate.Open;
  PageControl1.ActivePageIndex := 0;
  AnalyseArtData.LoadAnalyseArten;

  for I := 0 to grdParaList.Columns.Count-1 do
  begin
    if grdParaList.Columns[i].FieldName = 'SatzNr' then
    begin
      AnalyseArtData.AnalyseArtenToList(grdParaList.Columns[i].PickList);
      grdParaList.Columns[i].Width := 120;
      grdParaList.Columns[i].DropDownRows := 20;
    end
    else if grdParaList.Columns[i].FieldName = 'Gruppe' then
    begin
      grdParaList.Columns[i].PickList.Clear;
      for g := Low(TLarborArbeitsListeData.TGruppe) to High(TLarborArbeitsListeData.TGruppe) do
        grdParaList.Columns[i].PickList.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe),ord(g)));
      grdParaList.Columns[i].Width := 200;
      grdParaList.Columns[i].DropDownRows := Integer(High(TLarborArbeitsListeData.TGruppe));
    end;
  end;//for
end;

function TLarborArbeitsListeForm.genListe:Boolean;
var
  mParaListe : TStringlist;
begin
  result := false;
  mParaListe := TStringlist.Create;
  try
    if chkSalmonella.Checked then
      mParaListe.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe),ord(TLarborArbeitsListeData.TGruppe.Salmonella)));

    if chkListeriaMonocytogenes.Checked then
      mParaListe.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe),ord(TLarborArbeitsListeData.TGruppe.ListeriaMonocytogenes)));

    if chkListeria24H.Checked then
      mParaListe.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe),ord(TLarborArbeitsListeData.TGruppe.Listeria24H)));

    if chkListeriaSpp.Checked then
      mParaListe.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe),ord(TLarborArbeitsListeData.TGruppe.ListeriaSpp)));

    if chkEHEC.Checked then
      mParaListe.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe),ord(TLarborArbeitsListeData.TGruppe.EHEC)));

    if chkClostridiumPerfringens.Checked then
      mParaListe.Add(GetEnumName(TypeInfo(TLarborArbeitsListeData.TGruppe), ord(TLarborArbeitsListeData.TGruppe.ClostridiumPerfringens)));

    result := FLarborArbeitsListeData.genListe(mParaListe);
  finally
    mParaListe.Free;
  end;
end;

procedure TLarborArbeitsListeForm.PageControl1Change(Sender: TObject);
begin
  if PageControl1.ActivePage = tabDrucken then
  begin
    Drucken(true);
  end;
end;

procedure TLarborArbeitsListeForm.ReportAfterPrintReport(Sender: TObject);
begin
  if LadisJaNein('Ist der Druck in Ordnung?') then
  begin
    FLarborArbeitsListeData.speicherListe;
    srcLastDate.DataSet.Close;
    srcLastDate.DataSet.Open;
  end;
end;

procedure TLarborArbeitsListeForm.srcParaListeDataChange(Sender: TObject;
  Field: TField);
var
  i: Integer;
begin
  if not Assigned(Field) then
  begin
    for i := 0 to grdParaList.Columns.Count-1 do
    begin
      if (grdParaList.Columns[i].FieldName = 'FixListeNr')
      and (grdParaList.DataSource.DataSet.FieldByName('SatzNr').AsInteger <> 0)then
      begin
        AnalyseArtData.AnalyseParaToList(grdParaList.DataSource.DataSet.FieldByName('SatzNr').AsString,
                                         grdParaList.Columns[i].PickList);
        grdParaList.Columns[i].DropDownRows := 20;
        break;
      end;
    end;
  end;
end;

end.
