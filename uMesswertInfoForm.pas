unit uMesswertInfoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uMesswertInfoDB, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent,
  JvPanel, Data.DB, JvDataSource, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  Typen, JvTimer, Vcl.StdCtrls, JvExStdCtrls, JvEdit, Data.Bind.EngExt,
  Vcl.Bind.DBEngExt, Data.Bind.Components, Data.Bind.DBScope, JvCombobox,
  System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors ;

type
  TMesswertInfoForm = class(TForm)
      JvPanel1: TJvPanel;
      grdImport: TJvDBGrid;
      JvDBNavigator1: TJvDBNavigator;
      srcImport: TJvDataSource;
      TimerMesswerte: TJvTimer;
      JvPanel2: TJvPanel;
      Label1: TLabel;
      chbDruck_PBGoffen: TCheckBox;
      cmbPI: TJvComboBox;
      BindingsList1: TBindingsList;
      BindScopeDB1: TBindScopeDB;
    cmbPI_Bind: TBindList;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TimerMesswerteTimer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure JvDBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
    procedure grdImportDblClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure grdImportKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edPiFilterChange(Sender: TObject);
  private
    type
      TFilter = (fltPI,
                 fltPBG_Druck);
  private
    const
      cOhne = 'Ohne';
    var
      fPI: Int64;
      fUlfd: Integer;
      fMesswertInfoDB: TMesswertInfoDB;
      fFilterListe: TStringList;
    procedure LadeMesswerte;
    procedure SaveRowKey;
    function PruefNull(const aText: string; const aNullWert: string = '0'): string;
  protected
    procedure OnAfterShow(var Message: TMessage); message cOnAfterShow;
    procedure RefreshMesswertInfo(var Message: TMessage); message cOnRefreshMesswertInfo;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    class procedure StaticShowMesswertInfo(const aConnectionString: string); static;
    procedure DoFilter;
  end;


implementation

{$R *.dfm}

uses
  uProbe, uPruefSatz, Calls, Probe2, Probe4, uNummernliste;

{
************************************************************************************************************************************************************************************************************************************************ TMesswertInfoForm *************************************************************************************************************************************************************************************************************************************************
}
constructor TMesswertInfoForm.Create(const aConnectionString: string);
var
  f : TFilter;
begin
  inherited Create(Application);
  fMesswertInfoDB := TMesswertInfoDB.Create(aConnectionString);
  fFilterListe := TStringList.Create();
  for f := Low(TFilter)  to High(TFilter)
  do fFilterListe.Add('');
end;

destructor TMesswertInfoForm.Destroy;
begin
  FreeAndNil(fFilterListe);
  FreeAndNil(fMesswertInfoDB);
  inherited Destroy;
end;

procedure TMesswertInfoForm.DoFilter;
var
  s : string;
  I: integer;
  mPruefStatus: TPruefStatus;
begin
  if not Assigned(grdImport.DataSource.Dataset)
  or not grdImport.DataSource.Dataset.Active
  then exit;

  s := '';
  grdImport.DataSource.DataSet.DisableControls;
  try
    grdImport.DataSource.DataSet.Filter := '';

    for I := 0 to fFilterListe.Count - 1
    do fFilterListe[i] := '';

    if(Trim(cmbPI.Text)<> '')
    then begin
      s := '(PIStr like ' + QuotedStr('%' + PruefNull(cmbPI.Text + '%'))+')';
      fFilterListe[Integer(TFilter.fltPI)] := s;
    end;

    if(chbDruck_PBGoffen.Checked)
    then begin
      s := '(DruckZeitpunktPBS > ' + QuotedStr('30.12.1899') + ')';
      fFilterListe[Integer(TFilter.fltPBG_Druck)] := s;
    end;

    s := '';
    for I := 0 to fFilterListe.Count - 1
    do begin
      if(Trim(fFilterListe[i]) = '')
      then Continue;

      if(Trim(s) <> '')
      then s := s + ' and ';

      s := s + fFilterListe[i];
    end;

    grdImport.DataSource.DataSet.Filter := s;
    grdImport.DataSource.DataSet.Filtered := (Trim(s) <> '');
  finally
    grdImport.DataSource.DataSet.EnableControls;
  end;
//PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TMesswertInfoForm.edPiFilterChange(Sender: TObject);
begin
  DoFilter;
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

procedure TMesswertInfoForm.grdImportDblClick(Sender: TObject);
var
  mProbe : TProbe;
  mProbeEin : TProbeEin;
  mPruefSatz : TPruefSatz;
  mPruefEinzel :  TPruefEinzel;
  I: Integer;
begin
  if srcImport.DataSet.IsEmpty then
    exit;

  mProbe := TProbe.Create;
  try
    if not mProbe.LoadProbe(srcImport.DataSet.FieldByName('PI').AsString) then
      raise Exception.CreateFmt('TMesswertInfoForm.grdImportDblClick'+#13#10+
                                'Konnte PI%s nicht laden!',[srcImport.DataSet.FieldByName('PI').AsString]);

    if(mProbe.GetPI <> srcImport.DataSet.FieldByName('PI').AsString)then
      raise Exception.CreateFmt('TMesswertInfoForm.grdImportDblClick'+#13#10+
                                'Gefundene PI%s stimmt nicht mit Such-PI%s überein!'+#13#10+
                                'Daten sind wahrscheinlich defekt!',
                                [mProbe.GetPI,srcImport.DataSet.FieldByName('PI').AsString]);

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
          mProbeEin.SelectAnalyseZeile(srcImport.DataSet.FieldByName('Ulfd').AsInteger);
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
      mProbeEin.SelectAnalyseZeile(srcImport.DataSet.FieldByName('Ulfd').AsInteger);
    end;

    mPruefSatz := TPruefSatz.CreateSimple;
    try
      if not mPruefSatz.LoadPruefsatz(TPruefSatz.StaticGetPruefKey(mProbe.LadisProbe.PIDat,
                                                                   mProbe.LadisProbe.PILfd,
                                                                   srcImport.DataSet.FieldByName('Ulfd').AsInteger)) then
        raise Exception.CreateFmt('TMesswertInfoForm.grdImportDblClick'+#13#10+
                                  'PI%s -- Prüfsatz (%d) nicht gefunden!',[mProbe.GetPI,srcImport.DataSet.FieldByName('Ulfd').AsInteger]);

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
        mPruefEinzel.Ulfd := srcImport.DataSet.FieldByName('Ulfd').AsInteger;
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

procedure TMesswertInfoForm.grdImportKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if(Key = VK_RETURN)
  then grdImportDblClick(nil);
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
var
  mTmpList : TStringlist;
  mTmpPI_List: TNummernliste;
  I: Integer;
  mPI64: Int64;
  mPI_Text: string;
begin
  SaveRowKey;
  fMesswertInfoDB.LadeMesswerte(TMesswertInfoStatus.misInLadisEingetragen,[TMesswertInfoOrderBy.mioAngelegtAm], srcImport);
  if ((fPI > 0)and(fUlfd > 0))
  then srcImport.Dataset.Locate('PI;Ulfd',VarArrayOf([fPI,fUlfd]),[]);

  mTmpPI_List:= TNummernliste.Create();
  mTmpList := TStringList.Create;
  try
    cmbPI.Sorted := true;
    cmbPI_Bind.FillList;

    for I := 0 to cmbPI.Items.Count - 1
    do begin
      TryStrToInt64(cmbPI.Items[i],mPi64);
      mTmpPI_List.Add(mPi64);
    end;//for

    mTmpPI_List.Sort();
    for I := 0 to mTmpPI_List.Count - 1
    do begin
      mPI_Text := IntToStr(mTmpPI_List[i]);
      if(mTmpList.IndexOf(mPI_Text) = -1)
      and (Trim(mPI_Text) <> '')
      then mTmpList.Add(mPI_Text);
    end;//for

    cmbPI.Items.Clear;
    cmbPI.Items.AddStrings(mTmpList);
    cmbPI.Items.Insert(0,'');
  finally
    mTmpPI_List.Free;
    mTmpList.Free;
  end;
end;

procedure TMesswertInfoForm.OnAfterShow(var Message: TMessage);
begin
  TimerMesswerte.Enabled := true;
end;

function TMesswertInfoForm.PruefNull(const aText: string; const aNullWert: string = '0'): string;
begin
  if(SameText(aText,cOhne))
  then result := aNullWert
  else result := Trim(aText);
end;

procedure TMesswertInfoForm.RefreshMesswertInfo(var Message: TMessage);
begin
  LadeMesswerte;
end;

procedure TMesswertInfoForm.SaveRowKey;
begin
  if Assigned(srcImport.Dataset)
  then begin
    fPI := srcImport.Dataset.FieldByName('PI').AsLargeInt;
    fUlfd := srcImport.Dataset.FieldByName('Ulfd').AsInteger;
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



