unit uPA_Info;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uProbeManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Data.DB, JvDataSource, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, JvEdit, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, Vcl.Menus;

type
  TPA_InfoForm = class(TForm)
    JvPanel1: TJvPanel;
    pnTop: TJvPanel;
    pnMitte: TJvPanel;
    pnPA: TJvPanel;
    grdPA: TJvDBUltimGrid;
    JvPanel2: TJvPanel;
    grdPI: TJvDBUltimGrid;
    srcProbenAnalyse: TJvDataSource;
    srcPA: TJvDataSource;
    cmbExist: TJvComboBox;
    Label1: TLabel;
    edVonPI: TJvEdit;
    edBisPI: TJvEdit;
    Label2: TLabel;
    Label3: TLabel;
    btnStart: TButton;
    JvStatusBar2: TJvStatusBar;
    pnPI: TJvPanel;
    srcPI: TJvDataSource;
    pnProbe: TJvPanel;
    JvStatusBar3: TJvStatusBar;
    grdAnalyse: TJvDBUltimGrid;
    PopupMenu1: TPopupMenu;
    mnShowProbe: TMenuItem;
    JvStatusBar4: TJvStatusBar;
    PopupMenu2: TPopupMenu;
    OeffnePI: TMenuItem;
    PopupMenu3: TPopupMenu;
    mnPAkopieren: TMenuItem;
    PAprfen1: TMenuItem;
    AlleselektiertenPAprfen1: TMenuItem;
    Alleauswhlen1: TMenuItem;
    N1: TMenuItem;
    Allenichtauswhlen1: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure cmbExistChange(Sender: TObject);
    procedure btnStartClick(Sender: TObject);
    procedure mnShowProbeClick(Sender: TObject);
    procedure OeffnePIClick(Sender: TObject);
    procedure mnPAkopierenClick(Sender: TObject);
    procedure PAprfen1Click(Sender: TObject);
    function grdPACheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure grdPADrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure AlleselektiertenPAprfen1Click(Sender: TObject);
    procedure srcPARecordChanged(Sender: TObject);
    procedure srcPIDataSetScrolled(Sender: TObject);
    procedure Alleauswhlen1Click(Sender: TObject);
    procedure Allenichtauswhlen1Click(Sender: TObject);
  private
    type
      TDoPAfn = reference to procedure;
  private
    fProbeManager: TProbeManager;
  protected
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    procedure DoStatusBar;
    procedure EinenPApruefen;
    procedure PApruefen;
    procedure DoAllePA(aDoPAfn: TDoPAfn);
  end;

implementation

uses
  uDBGridExtras,Vcl.Clipbrd,sonstig;

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************** TPA_InfoForm ***************************************************************************************************************************************************************************************************************************************************
}
procedure TPA_InfoForm.Alleauswhlen1Click(Sender: TObject);
begin
  DoAllePA(
    procedure
    begin
      srcPA.DataSet.Edit;
      srcPA.DataSet.FieldByName('Select').AsInteger := 1;
      srcPA.DataSet.Post;
    end
    );
end;

procedure TPA_InfoForm.Allenichtauswhlen1Click(Sender: TObject);
begin
  DoAllePA(
    procedure
    begin
      srcPA.DataSet.Edit;
      srcPA.DataSet.FieldByName('Select').AsInteger := 0;
      srcPA.DataSet.Post;
    end
    );
end;

procedure TPA_InfoForm.AlleselektiertenPAprfen1Click(Sender: TObject);
begin
  PApruefen;
end;

procedure TPA_InfoForm.btnStartClick(Sender: TObject);
var
  mVon,mBis: Int64;
begin
  srcPA.DataSet := nil;
  srcProbenAnalyse.DataSet := nil;
  TryStrToInt64(edVonPI.Text,mVon);
  TryStrToInt64(edBisPI.Text,mBis);
  fProbeManager.LadePIausLadis(mVon,mBis);
  srcPA.DataSet := fProbeManager.ProbeData.mtPa;
  srcPI.DataSet := fProbeManager.ProbeData.mtPI;
  srcProbenAnalyse.DataSet := fProbeManager.ProbeData.mtProbenAnalyse;
  srcPA.First;
  DoStatusBar;
end;

procedure TPA_InfoForm.cmbExistChange(Sender: TObject);
begin
  case (cmbExist.ItemIndex) of
    0: srcPA.DataSet.Filter := '';
    1: srcPA.DataSet.Filter := 'Exists = 1';
    else srcPA.DataSet.Filter := 'Exists = 0';
  end;//if

  srcPA.DataSet.Filtered := Trim(srcPA.DataSet.Filter) <> '';
  DoStatusBar;
end;

procedure TPA_InfoForm.DoAllePA(aDoPAfn: TDoPAfn);
var
  mMerkPA: integer;
begin
  mMerkPA := srcPA.DataSet.FieldByName('PA').AsInteger;
  srcPA.DataSet.DisableControls;
  srcPA.DataSet.First;
  while not srcPA.DataSet.Eof
  do begin
    aDoPAfn;
    srcPA.DataSet.Next;
  end;//while
  srcPA.DataSet.Locate('PA',mMerkPA,[]);
  srcPA.DataSet.EnableControls;
end;


procedure TPA_InfoForm.DoStatusBar;
begin
  JvStatusBar2.SimpleText := Format('%d PI',[fProbeManager.ProbeData.mtPI.RecordCount]);
  JvStatusBar3.SimpleText := Format('%d Analysen',[fProbeManager.ProbeData.mtProbenAnalyse.RecordCount]);
  JvStatusBar4.SimpleText := Format('%d PA',[fProbeManager.ProbeData.mtPA.RecordCount]);
end;

procedure TPA_InfoForm.EinenPApruefen;
begin
  if(FaktuVz.ReadInt(srcPA.DataSet.FieldByName('PA').AsInteger) > 0)
  then srcPA.DataSet.FieldByName('Exists').AsInteger := 1
  else srcPA.DataSet.FieldByName('Exists').AsInteger := 0;
end;

procedure TPA_InfoForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TPA_InfoForm.FormCreate(Sender: TObject);
begin
  fProbeManager:= TProbeManager.Create;
  grdPA.AlternateRowColor := cAlternateRowColor;
  grdPI.AlternateRowColor := cAlternateRowColor;
  grdAnalyse.AlternateRowColor := cAlternateRowColor;
end;

procedure TPA_InfoForm.FormDestroy(Sender: TObject);
begin
  fProbeManager.Free;
end;

procedure TPA_InfoForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

function TPA_InfoForm.grdPACheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  if(Field.FieldName = 'Select')
  then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TPA_InfoForm.grdPADrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdPA,Rect,Column.Field, Typen.cActiveRowBk,State,['Select']);
end;

procedure TPA_InfoForm.mnPAkopierenClick(Sender: TObject);
begin
  Clipboard.AsText := srcPA.DataSet.FieldByName('PA').AsString;
end;

procedure TPA_InfoForm.mnShowProbeClick(Sender: TObject);
begin
  PostMessage(Application.MainFormHandle, cOnShowProbe,
    srcProbenAnalyse.DataSet.FieldByName('PI').AsInteger,
    srcProbenAnalyse.DataSet.FieldByName('ULfd').AsInteger);

end;

procedure TPA_InfoForm.OeffnePIClick(Sender: TObject);
begin
  PostMessage(Application.MainFormHandle, cOnShowProbe,
    srcProbenAnalyse.DataSet.FieldByName('PI').AsInteger,
    0 // Keine bestimmte Analyse öffnen
    )
end;

procedure TPA_InfoForm.OnAftershow(var Msg : TMessage);
begin
  srcPA.DataSet := fProbeManager.ProbeData.mtPa;
  srcProbenAnalyse.DataSet := fProbeManager.ProbeData.mtProbenAnalyse;
end;

procedure TPA_InfoForm.PAprfen1Click(Sender: TObject);
begin
  srcPA.DataSet.Edit;
  EinenPApruefen();
  srcPA.DataSet.Post;
end;

procedure TPA_InfoForm.PApruefen;
begin
  DoAllePA(
    procedure
    begin
      if(srcPA.DataSet.FieldByName('Select').AsInteger = 1)
      then begin
        srcPA.DataSet.Edit;
        EinenPApruefen();
        srcPA.DataSet.Post;
      end;
    end
    );
end;

procedure TPA_InfoForm.srcPARecordChanged(Sender: TObject);
begin
  DoStatusBar;
end;

procedure TPA_InfoForm.srcPIDataSetScrolled(Sender: TObject);
begin
  DoStatusBar;
end;

end.









