unit uAuftragPosten;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, dAuftrag, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.ComCtrls, Data.DB, Vcl.Grids, Vcl.DBGrids, Typen, dProbenTyp,
  Vcl.DBCtrls;

type
  TAuftragposten = class(TForm)
    Panel1: TPanel;
    Panel4: TPanel;
    DBGrid1: TDBGrid;
    srcPos: TDataSource;
    Panel2: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    dtpVon: TDateTimePicker;
    dtpBis: TDateTimePicker;
    Button1: TButton;
    Label4: TLabel;
    edKundenFilter: TEdit;
    edRgNrFilter: TEdit;
    Label3: TLabel;
    Panel3: TPanel;
    Panel5: TPanel;
    Splitter1: TSplitter;
    Panel6: TPanel;
    Panel7: TPanel;
    Label5: TLabel;
    Label6: TLabel;
    DBGrid2: TDBGrid;
    srcPosEx: TDataSource;
    GroupBox1: TGroupBox;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    Panel9: TPanel;
    Panel10: TPanel;
    Panel12: TPanel;
    srcProbenTyp: TDataSource;
    srcProbePruefauftrag: TDataSource;
    srcPruefTyp: TDataSource;
    srcNU: TDataSource;
    srcWD: TDataSource;
    srcBestGrenzen: TDataSource;
    srcMesswert: TDataSource;
    Panel11: TPanel;
    Splitter2: TSplitter;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    edPI: TEdit;
    Panel13: TPanel;
    Panel14: TPanel;
    Panel15: TPanel;
    DBGrid3: TDBGrid;
    DBGrid4: TDBGrid;
    DBGrid5: TDBGrid;
    Label11: TLabel;
    Label12: TLabel;
    Panel16: TPanel;
    Label14: TLabel;
    DBGrid6: TDBGrid;
    Panel17: TPanel;
    DBGrid7: TDBGrid;
    Panel18: TPanel;
    Label15: TLabel;
    DBGrid8: TDBGrid;
    Panel19: TPanel;
    Label13: TLabel;
    DBGrid9: TDBGrid;
    btnLadeProbenTyp: TButton;
    PageControl2: TPageControl;
    TabSheet3: TTabSheet;
    TabSheet4: TTabSheet;
    DBMemo1: TDBMemo;
    Panel8: TPanel;
    Label16: TLabel;
    Panel20: TPanel;
    Label17: TLabel;
    DBMemo2: TDBMemo;
    Panel21: TPanel;
    Label18: TLabel;
    DBMemo3: TDBMemo;
    Panel22: TPanel;
    Label19: TLabel;
    DBMemo4: TDBMemo;
    DBNavigator1: TDBNavigator;
    Splitter3: TSplitter;
    Splitter4: TSplitter;
    Splitter5: TSplitter;
    Splitter6: TSplitter;
    Splitter7: TSplitter;
    btnClear: TButton;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure edKundenFilterChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure edRgNrFilterChange(Sender: TObject);
    procedure btnLadeProbenTypClick(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
    procedure edPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
  private
    { Private-Deklarationen }
    fAuftragData : TAuftragData;
    fProbenTypData : TProbenTypData;
  public
    { Public-Deklarationen }
    class procedure ShowAuftragPostenEx;
  end;

implementation

{$R *.dfm}

{ TAuftragposten }

uses
  DateUtils,Calls;


procedure TAuftragposten.btnClearClick(Sender: TObject);
begin
  if(srcProbenTyp.DataSet.RecordCount > 0)
  and (MessageDlg('Alle Daten aus Formular entfernen?',mtConfirmation,[mbYes,mbNo],0) = mrYes)then
    fProbenTypData.Clear;
end;

procedure TAuftragposten.btnLadeProbenTypClick(Sender: TObject);
var
  mPI : integer;
begin
  TryStrToInt(edPI.Text,mPi);
  if(Length(Trim(edPI.Text)) <> 10)or (mPi = 0)then
  begin
    LadisMessage('PI ist ungültig!', mtWarning);
    Exit;
  end;

  fProbenTypData.Lade(mPI);
end;

procedure TAuftragposten.Button1Click(Sender: TObject);
begin
  fAuftragData.Von := dtpVon.Date;
  fAuftragData.Bis := dtpBis.Date;
  fAuftragData.Execute;
end;


procedure TAuftragposten.DBNavigator1BeforeAction(Sender: TObject;
  Button: TNavigateBtn);
var
  mPI : integer;
begin
  if Button = TNavigateBtn.nbRefresh then
  begin
    if fProbenTypData.cdsProbe.IsEmpty then
      Abort;
    mPI := fProbenTypData.cdsProbe.FieldByName('PI').AsInteger;
    fProbenTypData.cdsProbe.Delete;
    fProbenTypData.Lade(mPI);
    Abort;
  end;
end;

procedure TAuftragposten.edKundenFilterChange(Sender: TObject);
var
  mNummer : integer;
begin
  srcPos.DataSet.Filtered := false;
  if TryStrToInt(Trim(edKundenFilter.Text),mNummer)then
  begin
    srcPos.DataSet.Filter := 'KuNummer like ' + QuotedStr('%'+Trim(edKundenFilter.Text));
  end;
  srcPos.DataSet.Filtered := Trim(edKundenFilter.Text) <> '';
  srcPosEx.DataSet.Filtered := false;
  srcPosEx.DataSet.Filter := srcPos.DataSet.Filter;
  srcPosEx.DataSet.Filtered := srcPos.DataSet.Filtered;
end;

procedure TAuftragposten.edPIKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
    btnLadeProbenTyp.Click;
end;

procedure TAuftragposten.edRgNrFilterChange(Sender: TObject);
begin
  srcPos.DataSet.Filtered := false;
  srcPos.DataSet.Filter := 'RechnungNummer like ' + QuotedStr('%'+Trim(edRgNrFilter.Text));
  srcPos.DataSet.Filtered := Trim(edRgNrFilter.Text) <> '';
  srcPosEx.DataSet.Filtered := false;
  srcPosEx.DataSet.Filter := srcPos.DataSet.Filter;
  srcPosEx.DataSet.Filtered := srcPos.DataSet.Filtered;
end;

procedure TAuftragposten.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TAuftragposten.FormCreate(Sender: TObject);
begin
  fAuftragData := TAuftragData.Create(self);
  srcPos.DataSet := fAuftragData.cdsPos;
  srcPosEx.DataSet := fAuftragData.cdsPosEx;
  fProbenTypData := TProbenTypData.Create(self);
  srcProbenTyp.DataSet := fProbenTypData.cdsProbe;
  srcProbePruefauftrag.DataSet := fProbenTypData.cdsProbePruefauftrag;
  srcNU.DataSet := fProbenTypData.cdsNU;
  srcWD.DataSet := fProbenTypData.cdsWD;
  srcPruefTyp.DataSet := fProbenTypData.cdsPruef;
  srcMesswert.DataSet := fProbenTypData.cdsMesswert;
  srcBestGrenzen.DataSet := fProbenTypData.cdsBestGrenze;
  PageControl1.ActivePageIndex := 0;
  PageControl2.ActivePageIndex := 0;
end;

class procedure TAuftragposten.ShowAuftragPostenEx;
begin
  TAuftragposten.Create(Application).Show;
end;

end.
