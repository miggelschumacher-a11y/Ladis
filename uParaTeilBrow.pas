unit uParaTeilBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Data.DB, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  uParameterDB, Typen, Vcl.StdCtrls, JvExStdCtrls, JvEdit;

type
  TParaTeilBrow = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    grdPara: TJvDBGrid;
    srcPara: TDataSource;
    Button1: TButton;
    edBezFilter: TEdit;
    Label1: TLabel;
    edAnalyseListeFilter: TJvEdit;
    Label2: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure edBezFilterChange(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private-Deklarationen }
    fParameterDB : TParameterDB;
    procedure OnAftershow(var Msg : TMessage);message cOnAfterShow;
  public
    { Public-Deklarationen }
  end;

implementation

{$R *.dfm}

uses
  Funktion, uStringlistEx, Calls;

procedure TParaTeilBrow.OnAftershow(var Msg : TMessage);
begin
  fParameterDB.LadeLadisParaDB(srcPara);
end;

procedure TParaTeilBrow.Button1Click(Sender: TObject);
const
  cFloatFormat = '0.#####';
var
  mUebernahmeListe : TStringlistEx;
  mUebernahmeZeile : TStringlistEx;
  I: Integer;
begin
  if (grdPara.SelectedRows.Count <= 0) then
  begin
    LadisMessage('Sie haben nichts ausgewählt!');
    exit;
  end;

  mUebernahmeListe := TStringlistEx.Create;
  try
    // Speicher-Freigabe erfolgt automatisch beim Aufruf des Destruktors von "mUebernahmeListe"
    for I := 0 to grdPara.SelectedRows.Count-1 do
    begin
      grdPara.DataSource.DataSet.GotoBookmark(grdPara.SelectedRows[i]);
      mUebernahmeZeile := TStringlistEx.Create;
      mUebernahmeZeile.Values['BezeichnungD'] := grdPara.DataSource.DataSet.FieldByName('BezeichnungD').AsString;
      mUebernahmeZeile.Values['MaxWertGruen'] := FormatFloat(cFloatFormat, grdPara.DataSource.DataSet.FieldByName('MaxWertGruen').AsFloat);
      mUebernahmeZeile.Values['MaxWertGelb'] := FormatFloat(cFloatFormat, grdPara.DataSource.DataSet.FieldByName('MaxWertGelb').AsFloat);
      mUebernahmeZeile.Values['MaxWertNb'] := FormatFloat(cFloatFormat, grdPara.DataSource.DataSet.FieldByName('MaxWertNb').AsFloat);
      mUebernahmeZeile.Values['MaxWertNn'] := FormatFloat(cFloatFormat, grdPara.DataSource.DataSet.FieldByName('MaxWertNn').AsFloat);
      mUebernahmeListe.AddObject('Dummy',mUebernahmeZeile);
    end;
    PostMessage(TForm(Owner).Handle,cOnParaSenden,Integer(mUebernahmeListe),0);
    Application.ProcessMessages;
  finally
    mUebernahmeListe.Free;
  end;
end;

procedure TParaTeilBrow.edBezFilterChange(Sender: TObject);
begin
  if not grdPara.DataSource.Dataset.Active then
    exit;

  grdPara.DataSource.DataSet.Filtered := false;
  grdPara.DataSource.DataSet.Filter := '';

  if(Trim(edAnalyseListeFilter.Text) <> '')then
    grdPara.DataSource.DataSet.Filter := 'HerkunftNr like ' +  System.SysUtils.QuotedStr('*' + edAnalyseListeFilter.Text + '*');

  if(Trim(edBezFilter.Text) <> '')then
  begin
    if(Trim(grdPara.DataSource.DataSet.Filter) <> '')then
      grdPara.DataSource.DataSet.Filter :=  grdPara.DataSource.DataSet.Filter + ' and ';

    grdPara.DataSource.DataSet.Filter :=   grdPara.DataSource.DataSet.Filter
                                         + 'BezeichnungD like ' +  System.SysUtils.QuotedStr('*'+ edBezFilter.Text + '*');
  end;

  grdPara.DataSource.DataSet.Filtered := (Trim(edBezFilter.Text) <> '')or(Trim(edAnalyseListeFilter.Text) <> '');
  grdPara.Refresh;
end;

procedure TParaTeilBrow.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

procedure TParaTeilBrow.FormCreate(Sender: TObject);
begin
  if Main.prpDevMode then
    fParameterDB := TParameterDB.Create(Main.prpConnectionString02)
  else
    fParameterDB := TParameterDB.Create(Main.prpConnectionString01);
end;

procedure TParaTeilBrow.FormDestroy(Sender: TObject);
begin
  fParameterDB.Free;
end;

procedure TParaTeilBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAftershow,0,0);
end;

end.
