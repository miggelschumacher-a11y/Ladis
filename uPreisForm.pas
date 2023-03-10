unit uPreisForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls,Typen,
  Vcl.Buttons, JvExButtons, JvBitBtn, uPreisData, Data.DB, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Vcl.DBCtrls, JvDBCheckBox, JvExStdCtrls, JvHtControls, JvDBHTLabel, Vcl.DBCGrids, Vcl.Mask, JvEdit, JvDBControls, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, JvExMask, JvToolEdit, JvMaskEdit, JvExControls, JvLabel, JvComCtrls, JvComponentBase, Vcl.Menus, JvDialogs, Vcl.ExtDlgs;

type
  TPreisForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    btnPreiseLaden: TJvBitBtn;
    srcAnalysenPreise: TDataSource;
    JvPanel4: TJvPanel;
    grdPaketPreis: TDBCtrlGrid;
    JvDBHTLabel1: TJvDBHTLabel;
    JvDBCheckBox1: TJvDBCheckBox;
    JvDBCheckBox2: TJvDBCheckBox;
    JvDBCheckBox3: TJvDBCheckBox;
    DBText1: TDBText;
    DBText2: TDBText;
    DBEdit1: TDBEdit;
    DBEdit2: TDBEdit;
    DBEdit3: TDBEdit;
    DBEdit4: TDBEdit;
    DBEdit5: TDBEdit;
    DBEdit6: TDBEdit;
    Label1: TLabel;
    Label2: TLabel;
    JvPanel5: TJvPanel;
    edPaketBez: TJvEdit;
    btnAllePaketVkPreisAn: TJvBitBtn;
    btnAlleVkPreisAus: TJvBitBtn;
    btnAllePaketSonderpreisAn: TJvBitBtn;
    btnAlleSonderpreisAus: TJvBitBtn;
    btnAllePaketPreisKat2An: TJvBitBtn;
    btnAllePreisKat2Aus: TJvBitBtn;
    Label4: TLabel;
    JvDBNavigator1: TJvDBNavigator;
    edFaktor: TJvMaskEdit;
    JvLabel1: TJvLabel;
    btnPreiseBerechnen: TJvBitBtn;
    btnPreisePreiseUebernehmen: TJvBitBtn;
    srcPaketPreis: TDataSource;
    JvPanel3: TJvPanel;
    grdAnalysePreis: TDBCtrlGrid;
    JvDBHTLabel2: TJvDBHTLabel;
    DBText3: TDBText;
    DBText4: TDBText;
    Label5: TLabel;
    Label6: TLabel;
    JvDBCheckBox4: TJvDBCheckBox;
    JvDBCheckBox5: TJvDBCheckBox;
    JvDBCheckBox6: TJvDBCheckBox;
    DBEdit7: TDBEdit;
    DBEdit8: TDBEdit;
    DBEdit9: TDBEdit;
    DBEdit10: TDBEdit;
    DBEdit11: TDBEdit;
    DBEdit12: TDBEdit;
    JvPanel6: TJvPanel;
    Label8: TLabel;
    edAnalysenBez: TJvEdit;
    btnAlleAnalyseVkPreisAn: TJvBitBtn;
    btnAlleAnalyseVkPreisAus: TJvBitBtn;
    btnAlleAnalyseSonderpreisAn: TJvBitBtn;
    btnAlleAnalyseSonderpreisAus: TJvBitBtn;
    btnAlleAnalysePreisKat2An: TJvBitBtn;
    btnAlleAnalysePreisKat2Aus: TJvBitBtn;
    JvDBNavigator2: TJvDBNavigator;
    JvPageControl1: TJvPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    JvTabDefaultPainter1: TJvTabDefaultPainter;
    srcFixParaPreise: TDataSource;
    JvPanel7: TJvPanel;
    JvPanel8: TJvPanel;
    JvPanel9: TJvPanel;
    grdFixParaPreise: TDBCtrlGrid;
    JvDBNavigator3: TJvDBNavigator;
    DBText5: TDBText;
    DBText6: TDBText;
    DBCheckBox1: TDBCheckBox;
    DBEdit13: TDBEdit;
    DBEdit14: TDBEdit;
    Label3: TLabel;
    edFixParaGruppe: TJvEdit;
    btnFixParaPreisAllAn: TJvBitBtn;
    btnFixParaPreisAllAus: TJvBitBtn;
    Label7: TLabel;
    edFixParaBez: TJvEdit;
    JvBitBtn1: TJvBitBtn;
    DBEdit15: TDBEdit;
    DBEdit16: TDBEdit;
    DBEdit17: TDBEdit;
    DBEdit18: TDBEdit;
    DBEdit19: TDBEdit;
    DBEdit20: TDBEdit;
    DBCheckBox2: TDBCheckBox;
    JvDBCheckBox7: TJvDBCheckBox;
    JvDBCheckBox8: TJvDBCheckBox;
    JvBitBtn2: TJvBitBtn;
    JvBitBtn3: TJvBitBtn;
    JvBitBtn4: TJvBitBtn;
    JvBitBtn5: TJvBitBtn;
    JvBitBtn6: TJvBitBtn;
    JvBitBtn7: TJvBitBtn;
    edAnalysenNr: TJvEdit;
    Label9: TLabel;
    Button1: TButton;
    OpenTextFileDialog1: TOpenTextFileDialog;
    JvOpenDialog1: TJvOpenDialog;
    procedure btnPreiseLadenClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure edAnalysenBezChange(Sender: TObject);
    procedure grdPaketPreisDblClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnPreiseBerechnenClick(Sender: TObject);
    procedure btnPreisePreiseUebernehmenClick(Sender: TObject);
    procedure edPaketBezChange(Sender: TObject);
    procedure btnAlleAnalyseVkPreisAnClick(Sender: TObject);
    procedure btnAlleAnalyseSonderpreisAnClick(Sender: TObject);
    procedure btnAlleAnalysePreisKat2AnClick(Sender: TObject);
    procedure btnAlleAnalyseVkPreisAusClick(Sender: TObject);
    procedure btnAlleAnalyseSonderpreisAusClick(Sender: TObject);
    procedure btnAlleAnalysePreisKat2AusClick(Sender: TObject);
    procedure btnAllePaketVkPreisAnClick(Sender: TObject);
    procedure btnAlleVkPreisAusClick(Sender: TObject);
    procedure btnAllePaketSonderpreisAnClick(Sender: TObject);
    procedure btnAlleSonderpreisAusClick(Sender: TObject);
    procedure btnAllePaketPreisKat2AnClick(Sender: TObject);
    procedure btnAllePreisKat2AusClick(Sender: TObject);
    procedure grdAnalysePreisDblClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnFixParaPreisAllAnClick(Sender: TObject);
    procedure btnFixParaPreisAllAusClick(Sender: TObject);
    procedure edFixParaBezChange(Sender: TObject);
    procedure JvPageControl1Change(Sender: TObject);
    procedure grdFixParaPreiseDblClick(Sender: TObject);
    procedure edFaktorChange(Sender: TObject);
    procedure JvBitBtn1Click(Sender: TObject);
    procedure JvBitBtn2Click(Sender: TObject);
    procedure JvBitBtn3Click(Sender: TObject);
    procedure JvBitBtn5Click(Sender: TObject);
    procedure JvBitBtn4Click(Sender: TObject);
    procedure JvBitBtn6Click(Sender: TObject);
    procedure JvBitBtn7Click(Sender: TObject);
    procedure edAnalysenNrChange(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    fPreisData: TPreisData;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure KalkGridPanel(aGrid: TDbCtrlGrid; aBreite, aHoehe: Integer);
    procedure SetFixParaFilter(const aFixParaGruppe, aFixParaBez: string);
    procedure SetAnalyseFilter(aAnalyseNr : integer; const aAnalyseBez: string);
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    class procedure StaticShowPreise(const aConnectionString: string); static;
  end;


implementation

uses Calls, uStringListEx, Math,  JclAnsiStrings, Sonstig;

const
  cAlleAn = true;
  cAlleAus = false;

type
  TPreisTab = ( prtbAnalysePreise, prtbPaketPreis, prtbFixPreis );
{
**************************************************************************************************************************************************************************************************************************************************** TPreisForm ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisForm.Create(const aConnectionString: string);
begin
  inherited Create(Application);
  fPreisData := TPreisData.Create(Self, aConnectionString);
  JvPageControl1.TabIndex := 0;
  JvOpenDialog1.InitialDir := fPreisData.PreisOrdnerDASI ;
end;

destructor TPreisForm.Destroy;
begin
  inherited Destroy;
end;

procedure TPreisForm.btnAlleAnalysePreisKat2AnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat2(cAlleAn, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.btnAlleAnalysePreisKat2AusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat2(cAlleAus, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.btnAlleAnalyseSonderpreisAnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusSonderPreis(cAlleAn, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.btnAlleAnalyseSonderpreisAusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusSonderPreis(cAlleAus, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.btnAlleAnalyseVkPreisAnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis(cAlleAn, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.btnAlleAnalyseVkPreisAusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis(cAlleAus, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.btnAllePaketPreisKat2AnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat2(cAlleAn, srcPaketPreis.DataSet);
end;

procedure TPreisForm.btnAllePaketSonderpreisAnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusSonderPreis(cAlleAn, srcPaketPreis.DataSet);
end;

procedure TPreisForm.btnAllePaketVkPreisAnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis(cAlleAn, srcPaketPreis.DataSet);
end;

procedure TPreisForm.btnAllePreisKat2AusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat2(cAlleAus, srcPaketPreis.DataSet);
end;

procedure TPreisForm.btnAlleSonderpreisAusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusSonderPreis(cAlleAus, srcPaketPreis.DataSet);
end;

procedure TPreisForm.btnAlleVkPreisAusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis(cAlleAus, srcPaketPreis.DataSet);
end;

procedure TPreisForm.btnFixParaPreisAllAnClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis(cAlleAn, srcFixParaPreise.DataSet);
end;

procedure TPreisForm.btnFixParaPreisAllAusClick(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis(cAlleAus, srcFixParaPreise.DataSet);
end;

procedure TPreisForm.btnPreiseBerechnenClick(Sender: TObject);
var
  mFaktor : Extended;
begin
  if not TryStrToFloatEx(Trim(edFaktor.Text),mFaktor) then begin
    LadisMessage('%-Wert für Preisänderung ist ungültig!');
    exit;
  end;

  if MessageDlg('Berechnung starten?', mtConfirmation, [mbYes, mbNo],0) =  mrNo  then
    exit;

  Enabled := false;
  try
    mFaktor := mFaktor / 100;
    fPreisData.PreiseBerechnen(mFaktor, srcAnalysenPreise.DataSet);
    fPreisData.PreiseBerechnen(mFaktor, srcPaketPreis.DataSet);
    fPreisData.PreiseBerechnen(mFaktor, srcFixParaPreise.DataSet);
    btnPreisePreiseUebernehmen.Enabled := true;
  finally
    Enabled := true;
  end;
end;

procedure TPreisForm.btnPreiseLadenClick(Sender: TObject);
begin
  Enabled := false;
  try
    fPreisData.FuellePreisListen(srcAnalysenPreise,srcPaketPreis,srcFixParaPreise);
    btnPreisePreiseUebernehmen.Enabled := false;
  finally
    Enabled := true;
    BringToFront;
  end;
end;

procedure TPreisForm.btnPreisePreiseUebernehmenClick(Sender: TObject);
var
  mInfo : TStringListEx;
begin
  if MessageDlg('Neue Preise übernehmen?', mtConfirmation, [mbYes, mbNo],0) =  mrNo  then
    exit;

  Enabled := false;
  mInfo := TStringListEx.Create;
  try
    fPreisData.PreiseUebernehmen(mInfo);
    btnPreiseLaden.Click;
    Application.ProcessMessages;
    BringToFront;
    LadisMessage(mInfo.Text, mtInformation);
  finally
    mInfo.Free;
    Enabled := true;
  end;
end;

procedure TPreisForm.Button1Click(Sender: TObject);
var
  s : string;
begin
  if(OpenTextFileDialog1.Execute(0))then begin
    s := fPreisData.ErzeugeDASI(OpenTextFileDialog1.FileName);
    if (Trim(s) <> '') then
      LadisMessage(Format('CSV-Datei "%s" erzeugt!',[s]));
  end;
end;

procedure TPreisForm.edAnalysenBezChange(Sender: TObject);
begin
  SetAnalyseFilter(ValI(edAnalysenNr.Text), edAnalysenBez.Text);
end;

procedure TPreisForm.edAnalysenNrChange(Sender: TObject);
begin
  edAnalysenBez.Clear;
  grdAnalysePreis.DataSource.DataSet.DisableControls;
  try
    grdAnalysePreis.DataSource.DataSet.Filtered := false;
    grdAnalysePreis.DataSource.DataSet.Filter := 'AnalyseBez = ' +  QuotedStr(Trim(edAnalysenBez.Text) + '*');
    grdAnalysePreis.DataSource.DataSet.Filtered := Trim(edAnalysenBez.Text) <> '';
  finally
    grdAnalysePreis.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPreisForm.edFaktorChange(Sender: TObject);
begin
  btnPreisePreiseUebernehmen.Enabled := false;
end;

procedure TPreisForm.edFixParaBezChange(Sender: TObject);
begin
  SetFixParaFilter(edFixParaGruppe.Text,edFixParaBez.Text);
end;

procedure TPreisForm.edPaketBezChange(Sender: TObject);
begin
  grdPaketPreis.DataSource.DataSet.DisableControls;
  try
    grdPaketPreis.DataSource.DataSet.Filtered := false;
    grdPaketPreis.DataSource.DataSet.Filter := 'PaketBez = ' +  QuotedStr(Trim(edPaketBez.Text) + '*');
    grdPaketPreis.DataSource.DataSet.Filtered := Trim(edPaketBez.Text) <> '';
  finally
    grdPaketPreis.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPreisForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TPreisForm.FormResize(Sender: TObject);
begin
  KalkGridPanel(grdAnalysePreis,239,128);
  KalkGridPanel(grdPaketPreis,239,128);
  KalkGridPanel(grdFixParaPreise,224,88);
end;

procedure TPreisForm.FormShow(Sender: TObject);
begin
  PostMessage( Handle, cOnAfterShow, 0, 0);
end;

procedure TPreisForm.grdAnalysePreisDblClick(Sender: TObject);
begin
  PostMessage( Application.MainFormHandle , cOnShowAnalyse, grdAnalysePreis.DataSource.DataSet.FieldByName('AnalyseNr').AsInteger , 0);
  Application.ProcessMessages;
end;

procedure TPreisForm.grdFixParaPreiseDblClick(Sender: TObject);
begin
  PostMessage( Application.MainFormHandle,
               cOnShowFixPara,
               grdFixParaPreise.DataSource.DataSet.FieldByName('ListenNr').AsInteger,
               grdFixParaPreise.DataSource.DataSet.FieldByName('SatzNr').AsInteger
                );
  Application.ProcessMessages;
end;

procedure TPreisForm.grdPaketPreisDblClick(Sender: TObject);
begin
  PostMessage( Application.MainFormHandle,
               cOnShowPaket,
               grdPaketPreis.DataSource.DataSet.FieldByName('PaketNr').AsInteger, 0);
  Application.ProcessMessages;
end;

procedure TPreisForm.JvBitBtn1Click(Sender: TObject);
var
  mInfo : TStringlistEx;
begin
  if JvOpenDialog1.Execute(Handle)
  and LadisJaNein(Format('Preise aus "%s" übernehmen.'+#13+#10'Aktuelle Preise werden vorher gesichert!'+#13#10+'Weitermachen?',[JvOpenDialog1.FileName])) then begin
    mInfo := TStringlistEx.Create;
    try
      fPreisData.ErzeugeDASI;
      fPreisData.SetzePreisAusDASI(JvOpenDialog1.FileName, mInfo);
      btnPreiseLaden.Click;
      if (mInfo.Count > 0)
      then LadisMessage(mInfo.Text,TMsgDlgType.mtInformation);
    finally
      mInfo.Free;
    end;
  end;
end;

procedure TPreisForm.JvBitBtn2Click(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat4(cAlleAn, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.JvBitBtn3Click(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat4(cAlleAus, srcAnalysenPreise.DataSet);
end;

procedure TPreisForm.JvBitBtn4Click(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat4(cAlleAn, srcPaketPreis.DataSet);
end;

procedure TPreisForm.JvBitBtn5Click(Sender: TObject);
begin
  fPreisData.SetAlleStatusPreisKat4(cAlleAus, srcPaketPreis.DataSet);
end;

procedure TPreisForm.JvBitBtn6Click(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis2(cAlleAn, srcFixParaPreise.DataSet);
end;

procedure TPreisForm.JvBitBtn7Click(Sender: TObject);
begin
  fPreisData.SetAlleStatusVkPreis2(cAlleAus, srcFixParaPreise.DataSet);
end;

procedure TPreisForm.JvPageControl1Change(Sender: TObject);
begin
  FormResize(nil);
end;

procedure TPreisForm.KalkGridPanel(aGrid: TDbCtrlGrid; aBreite, aHoehe: Integer);
begin
  aGrid.RowCount := (aGrid.Height div aHoehe);
  aGrid.ColCount := (aGrid.Width div aBreite);
end;

procedure TPreisForm.OnAftershow(var Msg : TMessage);
begin
  btnPreiseLaden.Click;
end;

procedure TPreisForm.SetAnalyseFilter(aAnalyseNr : integer; const aAnalyseBez: string);
var
  s : string;
  mCmpAnalyseNr : integer;
begin
  grdAnalysePreis.DataSource.DataSet.DisableControls;
  try
    grdAnalysePreis.DataSource.DataSet.Filtered := false;
    grdAnalysePreis.DataSource.DataSet.Filter := '';
    if((aAnalyseNr <= 0)and (Trim(aAnalyseBez) = '')) then
      exit;

    s := StrPadRight(IntToStr(aAnalyseNr), 8, '0');
    mCmpAnalyseNr := StrToInt(s);

    s := '';
    if(aAnalyseNr > 0) then
      s := '(AnalyseNr > ' + IntToStr(mCmpAnalyseNr-1) + ')';

    if(Trim(aAnalyseBez) <> '') then begin
      if (Trim(s) <> '') then
        s := s + ' and (AnalyseBez = ' +  QuotedStr(Trim(aAnalyseBez) + '*') + ')'
      else
        s := '(AnalyseBez = ' +  QuotedStr(Trim(aAnalyseBez) + '*') + ')';
    end;

    grdAnalysePreis.DataSource.DataSet.Filter := s;
    grdAnalysePreis.DataSource.DataSet.Filtered := Trim(grdAnalysePreis.DataSource.DataSet.Filter) <> '';
  finally
    grdAnalysePreis.DataSource.DataSet.EnableControls;
  end;
end;


procedure TPreisForm.SetFixParaFilter(const aFixParaGruppe, aFixParaBez: string);
var
  s : string;
begin
  grdFixParaPreise.DataSource.DataSet.DisableControls;
  try
    grdFixParaPreise.DataSource.DataSet.Filtered := false;
    grdFixParaPreise.DataSource.DataSet.Filter := '';
    s := '';

    if(Trim(aFixParaGruppe) = '')and (Trim(aFixParaBez) = '') then
      exit;

    if(Trim(aFixParaGruppe) <> '') then
      s := '(ParaFixGruppe = ' +  QuotedStr(Trim(aFixParaGruppe) + '*') + ')';

    if(Trim(aFixParaBez) <> '') then begin
      if (Trim(s) <> '') then
        s := s + ' and (ParaFixBez = ' +  QuotedStr(Trim(aFixParaBez) + '*') + ')'
      else
        s := '(ParaFixBez = ' +  QuotedStr(Trim(aFixParaBez) + '*') + ')';
    end;

    grdFixParaPreise.DataSource.DataSet.Filter := s;
    grdFixParaPreise.DataSource.DataSet.Filtered := Trim(grdFixParaPreise.DataSource.DataSet.Filter) <> '';
    grdFixParaPreise.Refresh;
  finally
    grdFixParaPreise.DataSource.DataSet.EnableControls;
  end;
end;

class procedure TPreisForm.StaticShowPreise(const aConnectionString: string);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TPreisForm) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TPreisForm.Create(aConnectionString).Show;
end;

{$R *.dfm}

end.
