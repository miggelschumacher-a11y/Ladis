unit uMesswertInfoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uMesswertInfoDB, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent,
  JvPanel, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  Typen, JvTimer, Vcl.StdCtrls, JvExStdCtrls, JvEdit ;

type
  TMesswertInfoForm = class(TForm)
    JvPanel1: TJvPanel;
    grdMesswerte: TJvDBGrid;
    JvDBNavigator1: TJvDBNavigator;
    srcMesswerte: TJvDataSource;
    TimerMesswerte: TJvTimer;
    JvPanel2: TJvPanel;
    Label1: TLabel;
    edPiFilter: TJvEdit;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TimerMesswerteTimer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
    procedure grdMesswerteDblClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure grdMesswerteKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edPiFilterChange(Sender: TObject);
  private
    fPI: Integer;
    fUlfd: Integer;
    fMesswertInfoDB: TMesswertInfoDB;
    procedure LadeMesswerte;
    procedure SaveRowKey;
  protected
    procedure OnAfterShow(var Message: TMessage); message cOnAfterShow;
    procedure RefreshMesswertInfo(var Message: TMessage); message cOnRefreshMesswertInfo;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    class procedure StaticShowMesswertInfo(const aConnectionString: string); static;
  end;


implementation

{$R *.dfm}

uses
  uProbe, uPruefSatz, Calls, Probe2, Probe4;

{
************************************************************************************************************************************************************************************************************************************************ TMesswertInfoForm *************************************************************************************************************************************************************************************************************************************************
}
constructor TMesswertInfoForm.Create(const aConnectionString: string);
begin
  inherited Create(Application);
  fMesswertInfoDB := TMesswertInfoDB.Create(aConnectionString);
//  TimerMesswerte.Interval := 1000 * 5;
end;

destructor TMesswertInfoForm.Destroy;
begin
  FreeAndNil(fMesswertInfoDB);
  inherited Destroy;
end;

procedure TMesswertInfoForm.edPiFilterChange(Sender: TObject);
begin
  if not Assigned(grdMesswerte.DataSource.Dataset) or not grdMesswerte.DataSource.Dataset.Active then
    exit;

  grdMesswerte.DataSource.DataSet.Filtered := false;
  grdMesswerte.DataSource.DataSet.Filter := 'PIStr like ' +  QuotedStr('%' + edPiFilter.Text + '%');
  grdMesswerte.DataSource.DataSet.Filtered := Trim(edPiFilter.Text) <> '';
  grdMesswerte.Refresh;
end;

procedure TMesswertInfoForm.FormActivate(Sender: TObject);
begin
  LadeMesswerte;
end;

procedure TMesswertInfoForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TMesswertInfoForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TMesswertInfoForm.grdMesswerteDblClick(Sender: TObject);
var
  mProbe : TProbe;
  mProbeEin : TProbeEin;
  mPruefSatz : TPruefSatz;
  mPruefEinzel :  TPruefEinzel;
  I: Integer;
begin
  if srcMesswerte.DataSet.IsEmpty then
    exit;

  mProbe := TProbe.Create;
  try
    if not mProbe.LoadProbe(srcMesswerte.DataSet.FieldByName('PI').AsString) then
      raise Exception.CreateFmt('TMesswertInfoForm.grdMesswerteDblClick'+#13#10+
                                'Konnte PI%s nicht laden!',[srcMesswerte.DataSet.FieldByName('PI').AsString]);

    if(mProbe.GetPI <> srcMesswerte.DataSet.FieldByName('PI').AsString)then
      raise Exception.CreateFmt('TMesswertInfoForm.grdMesswerteDblClick'+#13#10+
                                'Gefundene PI%s stimmt nicht mit Such-PI%s überein!'+#13#10+
                                'Daten sind wahrscheinlich defekt!',
                                [mProbe.GetPI,srcMesswerte.DataSet.FieldByName('PI').AsString]);

    for I := 0 to Screen.FormCount-1 do
    begin
      mProbeEin := nil;
      if (Screen.Forms[i] is TProbeEin) then
      begin
        mProbeEin := TProbeEin(Screen.Forms[i]);
        if(mProbeEin.prpPI_Nr = mProbe.GetPI)then
        begin
          mProbeEin.WindowState := TWindowState.wsNormal;
          mProbeEin.BringToFront;
          mProbeEin.SelectAnalyseZeile(srcMesswerte.DataSet.FieldByName('Ulfd').AsInteger);
          break;
        end;
      end;
    end;

    if not Assigned(mProbeEin) then
    begin
      Application.CreateForm(TProbeEin,mProbeEin);
      mProbeEin.prpAuftragOhnePi := nil;
      mProbeEin.prpMsgWin := self.Handle;
      mProbeEin.Visible := false;
      mProbeEin.ParentHandle := self.Handle;
      mProbeEin.Run(mProbe.LadisProbe.KundenNummer0,
                    mProbe.LadisProbe.PIDat,
                    mProbe.LadisProbe.PILfd,
                    mProbe.MonatJahr,
                    false);
      mProbeEin.SelectAnalyseZeile(srcMesswerte.DataSet.FieldByName('Ulfd').AsInteger);
    end;

    mPruefSatz := TPruefSatz.CreateSimple;
    try
      if not mPruefSatz.LoadPruefsatz(TPruefSatz.StaticGetPruefKey(mProbe.LadisProbe.PIDat,
                                                                   mProbe.LadisProbe.PILfd,
                                                                   srcMesswerte.DataSet.FieldByName('Ulfd').AsInteger)) then
        raise Exception.CreateFmt('TMesswertInfoForm.grdMesswerteDblClick'+#13#10+
                                  'PI%s -- Prüfsatz (%d) nicht gefunden!',[mProbe.GetPI,srcMesswerte.DataSet.FieldByName('Ulfd').AsInteger]);

      for I := 0 to Screen.FormCount-1 do
      begin
        mPruefEinzel := nil;
        if (Screen.Forms[i] is TPruefEinzel) then
        begin
          mPruefEinzel := TPruefEinzel(Screen.Forms[i]);
          if((mPruefEinzel.prpPI_Nr = mProbe.GetPI)and(mPruefEinzel.Ulfd = mPruefSatz.LadisPruefsatz.ULfd))then
          begin
            mPruefEinzel.WindowState := TWindowState.wsNormal;
            mPruefEinzel.BringToFront;
            break;
          end;
        end;
      end;

      if not Assigned(mPruefEinzel) then
      begin
        Application.CreateForm(TPruefEinzel,mPruefEinzel);
        mPruefEinzel.Ulfd := srcMesswerte.DataSet.FieldByName('Ulfd').AsInteger;
        mPruefEinzel.Data := mProbe.LadisProbe;
        mPruefEinzel.PSatz := mPruefSatz.LadisPruefsatz;
        mPruefEinzel.ArchivMj := mPruefSatz.MonatJahr ;
        mPruefEinzel.ParentHandle:=Self.Handle;
        mPruefEinzel.Run(false);
      end;
    finally
      FreeAndNil(mPruefSatz)
    end;
  finally
    FreeAndNil(mProbe);
  end;
end;

procedure TMesswertInfoForm.grdMesswerteKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if(Key = VK_RETURN)then
    grdMesswerteDblClick(nil);
end;

procedure TMesswertInfoForm.JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
begin
  if( Button = TNavigateBtn.nbRefresh)then
  begin
    // Timer ab- und zurueck-stellen
    TimerMesswerte.Enabled := false;
    // Timer starten und dadurch Daten neu laden.
    TimerMesswerte.Enabled := true;
    abort;
  end;
end;

procedure TMesswertInfoForm.LadeMesswerte;
begin
  SaveRowKey;
  fMesswertInfoDB.LadeMesswerte(TMesswertInfoStatus.misInLadisEingetragen,[TMesswertInfoOrderBy.mioAngelegtAm], srcMesswerte);
  if ((fPI > 0)and(fUlfd > 0)) then
    srcMesswerte.Dataset.Locate('PI;Ulfd',VarArrayOf([fPI,fUlfd]),[]);
end;

procedure TMesswertInfoForm.OnAfterShow(var Message: TMessage);
begin
  TimerMesswerte.Enabled := true;
end;

procedure TMesswertInfoForm.RefreshMesswertInfo(var Message: TMessage);
begin
  LadeMesswerte;
end;

procedure TMesswertInfoForm.SaveRowKey;
begin
  if Assigned(srcMesswerte.Dataset) then
  begin
    fPI := srcMesswerte.Dataset.FieldByName('PI').AsInteger;
    fUlfd := srcMesswerte.Dataset.FieldByName('Ulfd').AsInteger;
  end;
end;

class procedure TMesswertInfoForm.StaticShowMesswertInfo(const aConnectionString: string);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TMesswertInfoForm) then
    begin
      Screen.Forms[i].BringToFront;
      exit;
    end;
  end;

  TMesswertInfoForm.Create(aConnectionString).Show;
end;

procedure TMesswertInfoForm.TimerMesswerteTimer(Sender: TObject);
begin
  LadeMesswerte;
end;

end.
