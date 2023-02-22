unit uPruefBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls,
  JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  JvDBUltimGrid, Data.DB, JvDataSource, uLadisDB, uProbeManager, Typen,
  Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs,
  Vcl.Bind.Editors, Data.Bind.Components, Vcl.StdCtrls, JvExStdCtrls,
  JvCombobox, JvDBCombobox, Data.Bind.DBScope, Vcl.DBCtrls, JvDBControls,
  Vcl.ComCtrls, JvExComCtrls, JvStatusBar, JvGroupBox, JvDateTimePicker,
  Vcl.Menus, JvMenus, JvCheckBox, Vcl.Mask, JvEdit, JvRollOut;

type
  TPruefBrowExtraSortFn = procedure (aItemListe: TStringlist) of object;
  TPruefBrowAktionFn = reference to procedure;

  TPruefBrow = class(TForm)
      pnMain: TJvPanel;
      JvPanel2: TJvPanel;
      JvPanel3: TJvPanel;
      grdPruef: TJvDBUltimGrid;
      srcPruef: TJvDataSource;
      BindScopeDB1: TBindScopeDB;
      BindingsList1: TBindingsList;
      cmbPI_Bind: TBindList;
      cmbPB: TJvComboBox;
      cmbPI: TJvComboBox;
      cmbAnalyseNr: TJvComboBox;
      cmbAnalyseName: TJvComboBox;
      cmbAnalyseNr_Bind: TBindList;
      cmbPB_Bind: TBindList;
      cmbPbDatum: TJvComboBox;
      cmbPaNr: TJvComboBox;
      cmbKundeNr: TJvComboBox;
      cmbKundeName: TJvComboBox;
      cmbPaNr_Bind: TBindList;
      cmbAnalyseName_Bind: TBindList;
      cmbPBDatum_Bind: TBindList;
      cmbKundeNr_Bind: TBindList;
      cmbKundeName_Bind: TBindList;
      btnLoad: TButton;
      JvDBNavigator1: TJvDBNavigator;
      JvStatusBar1: TJvStatusBar;
      grpFilter: TJvGroupBox;
      cmbVonDatum: TJvDateTimePicker;
      cmbBisDatum: TJvDateTimePicker;
      Label8: TLabel;
      Label9: TLabel;
      Button1: TButton;
      Button2: TButton;
      JvPopupMenu1: TJvPopupMenu;
      mnPIoeffnen: TMenuItem;
      mnAnalyseoeffnen: TMenuItem;
      mnKundeOeffnen: TMenuItem;
      chbNurLaufende: TJvCheckBox;
      cmbStatus: TJvComboBox;
      Button3: TButton;
      Button4: TButton;
      Button5: TButton;
      Button6: TButton;
      Button7: TButton;
      Button8: TButton;
      Button9: TButton;
      cmbAuswahl: TJvComboBox;
      Button10: TButton;
      MainMenu1: TMainMenu;
      Aktion1: TMenuItem;
      PBinPortal1: TMenuItem;
      Button11: TButton;
      Label1: TLabel;
      edScanPI: TJvEdit;
      Button12: TButton;
      Button13: TButton;
    Genehmigungprfen1: TMenuItem;
    procedure FormShow(Sender: TObject);
    procedure grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure grdPruefTitleClick(Column: TColumn);
    procedure srcPruefDataChange(Sender: TObject; Field: TField);
    procedure cmbPIChange(Sender: TObject);
    procedure btnLoadClick(Sender: TObject);
    procedure grpFilterCheckBoxClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure mnAnalyseoeffnenClick(Sender: TObject);
    procedure mnPIoeffnenClick(Sender: TObject);
    procedure mnKundeOeffnenClick(Sender: TObject);
    procedure cmbBisDatumExit(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button7Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Button9Click(Sender: TObject);
    function grdPruefCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure Button10Click(Sender: TObject);
    procedure PBinPortal1Click(Sender: TObject);
    procedure Button11Click(Sender: TObject);
    procedure edScanPIEnter(Sender: TObject);
    procedure edScanPIExit(Sender: TObject);
    procedure edScanPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Button12Click(Sender: TObject);
    procedure Button13Click(Sender: TObject);
    procedure Genehmigungprfen1Click(Sender: TObject);
  private
    type
      TAuswahl = (Alle,
                  Ausgewaehlte,
                  NichtAusgewaehlte);
      TFilter = (fltPI,
                 fltPB,
                 fltAnalyseNummer,
                 fltAnalyseName,
                 fltPaNr,
                 fltPbDatum,
                 fltKundeNr,
                 fltKundeName,
                 fltStatus,
                 fltAuswahl);
  private
    const
      cOhne = 'Ohne';
    var
      fProbeManager: TProbeManager;
      fFilterListe: TStringList;
      fLoading: Boolean;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure OnPruefsatzInMemTable(var Msg : TMessage); message cOnPruefsatzInMemTable;
    procedure OnAfterExit(var Msg : TMessage); message cOnAfterExit;
    procedure FuelleCombo(aCombo: TJvComboBox; aBindList: TBindList; aBufferCount: Integer; aPruefBrowExtraSortFn: TPruefBrowExtraSortFn = nil);
    procedure SortNummern(aNummerListe: TStringList);
    procedure ResetFilter(aCombo: TJvComboBox);
    procedure CheckDatum(aDatum: TDateTime);
    function PruefNull(const aText: string; const aNullWert: string = '0'): string;
    procedure AnAbWaehlen(aStatus: Boolean);
    function CheckAuswahl: Boolean;
    procedure FuelleCombos;
    procedure Aktion(AktionFn: TPruefBrowAktionFn);
    procedure AuswahlLoeschen;
    procedure ComboCheck(aCombo: TJvComboBox; aLoeschListe: TStringList);
  protected
    procedure OnProbeNichtGefunden(var Message: TMessage); message cOnProbeNichtGefunden;
    procedure OnPruefauftragGeloescht(var Message: TMessage); message cOnPruefauftragGeloescht;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticShow; static;
    procedure DoFilter;
    procedure Abbruch(aObject: TObject);
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
  end;


implementation

{$R *.dfm}

uses uDBGridExtras, uInfoTextManager, DateUtils, uNummernliste, Calls,TypInfo,
  uPruefsatz, uScan, dSyncDB, uProbe;

{ TPruefBrow }

{
**************************************************************************************************************************************************************************************************************************************************** TPruefBrow ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefBrow.Create;
var
  f : TFilter;
  i : TPruefStatus;
begin
  inherited Create(Application);
  fProbeManager := TProbeManager.Create();
  fProbeManager.MsgWin := Handle;
  grdPruef.AlternateRowColor := Typen.cAlternateRowColor;
  fProbeManager.LadisDB.mtPruef.Close;
  fProbeManager.LadisDB.mtPruef.MasterSource := nil;
  fProbeManager.LadisDB.mtPruef.MasterFields := '';
  fProbeManager.LadisDB.mtPruef.Open;
  srcPruef.DataSet := fProbeManager.LadisDB.mtPruef;
  grdPruef.SortedField := 'PI';
  fProbeManager.SortPruefDataset('PI');

  cmbStatus.Items.Clear;
  cmbStatus.Items.Add('');
  for i := Low(TPruefStatus) to High(TPruefStatus)
  do begin
    if(not(i in [TPruefStatus.psKorr,TPruefStatus.psAll]))
    then cmbStatus.Items.Add(cPruefStatus[i]);
  end;

  cmbVonDatum.Date := now;
  cmbBisDatum.Date := cmbVonDatum.Date;

  fFilterListe := TStringList.Create();
  for f := Low(TFilter)  to High(TFilter)
  do fFilterListe.Add('');
end;

destructor TPruefBrow.Destroy;
begin
  FreeAndNil(fFilterListe);
  FreeAndNil(fProbeManager);
  inherited Destroy;
end;

procedure TPruefBrow.Abbruch(aObject: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then begin
    fProbeManager.Abbruch := true;
    fLoading := false;
  end;
end;

procedure TPruefBrow.Aktion(AktionFn: TPruefBrowAktionFn);
begin
  if(grdPruef.DataSource.DataSet.IsEmpty)
  then begin
    LadisMessage('Keine Daten vorhanden!');
    exit;
  end;//if

  if not CheckAuswahl
  then begin
    LadisMessage('Keine Daten ausgewählt!');
    exit;
  end;//if

  AktionFn;
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.AnAbWaehlen(aStatus: Boolean);
var
  mID, i : integer;
begin
  if ProbeManager.LadisDB.mtPruef.IsEmpty
  then exit;

  i := 0;
  mID := ProbeManager.LadisDB.mtPruef.FieldByName('ID').AsInteger;
  ProbeManager.LadisDB.mtPruef.DisableControls;
  try
    ProbeManager.LadisDB.mtPruef.First;
    while not ProbeManager.LadisDB.mtPruef.Eof
    do begin
      ProbeManager.LadisDB.mtPruef.Edit;
      ProbeManager.LadisDB.mtPruef['Ok'] := Integer(aStatus);
//      ProbeManager.LadisDB.mtPruef.Post;
      ProbeManager.LadisDB.mtPruef.Next;
      Inc(i);
      if(i mod 50 = 0)
      then begin
        ProbeManager.LadisDB.mtPruef.EnableControls;
        Application.ProcessMessages;
        ProbeManager.LadisDB.mtPruef.DisableControls;
      end;//if
    end;//while
    ProbeManager.LadisDB.mtPruef.Locate('ID',mID,[]);
  finally
    ProbeManager.LadisDB.mtPruef.EnableControls;
  end;
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.AuswahlLoeschen;
var
  mID : integer;
begin
  if LadisJaNein(['Löschvorgang betrifft nur diese Ansicht!',
                  'Es werden alle ausgwählten Daten ungeachtet',
                  'der Filtereinstellungen gelöscht!',
                  'Die Daten werden NICHT von der Festplatte gelöscht!',
                  '',

                  'Auswahl-Daten aus Ansicht löschen?'])
  then begin
    ProbeManager.AuswahlLoeschen;
//    cmbPI.Items.Clear;
//    cmbPB.Items.Clear;
//    cmbAnalyseNr.Items.Clear;
//    cmbAnalyseName.Items.Clear;
//    cmbPaNr.Items.Clear;
//    cmbPbDatum.Items.Clear;
//    cmbKundeNr.Items.Clear;
//    cmbKundeName.Items.Clear;
//    mID := grdPruef.DataSource.DataSet.FieldByName('ID').AsInteger;
//    FuelleCombos;
//    grdPruef.DataSource.DataSet.Locate('ID',mID,[]);
    Refresh;
  end;
end;

procedure TPruefBrow.btnLoadClick(Sender: TObject);
begin
  pnMain.Enabled := false;
  fLoading := true;
  fProbeManager.LadePruef(cmbVonDatum.Date,
                          cmbBisDatum.Date,
                          chbNurLaufende.Checked,
                          Abbruch);
  fLoading := false;
  pnMain.Enabled := true;
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.Button10Click(Sender: TObject);
begin
  ResetFilter(cmbAuswahl);
end;

procedure TPruefBrow.Button11Click(Sender: TObject);
begin
  Aktion(AuswahlLoeschen);
end;

procedure TPruefBrow.Button12Click(Sender: TObject);
begin
  AnAbWaehlen(true);
end;

procedure TPruefBrow.Button13Click(Sender: TObject);
begin
  AnAbWaehlen(false);
end;

procedure TPruefBrow.Button1Click(Sender: TObject);
begin
  ResetFilter(cmbPI);
end;

procedure TPruefBrow.Button2Click(Sender: TObject);
begin
  ResetFilter(cmbPB);
end;

procedure TPruefBrow.Button3Click(Sender: TObject);
begin
  ResetFilter(cmbPaNr);
end;

procedure TPruefBrow.Button4Click(Sender: TObject);
begin
  ResetFilter(cmbPbDatum);
end;

procedure TPruefBrow.Button5Click(Sender: TObject);
begin
  ResetFilter(cmbAnalyseNr);
end;

procedure TPruefBrow.Button6Click(Sender: TObject);
begin
  ResetFilter(cmbAnalyseName);
end;

procedure TPruefBrow.Button7Click(Sender: TObject);
begin
  ResetFilter(cmbKundeNr);
end;

procedure TPruefBrow.Button8Click(Sender: TObject);
begin
  ResetFilter(cmbKundeName);
end;

procedure TPruefBrow.Button9Click(Sender: TObject);
begin
  ResetFilter(cmbStatus);
end;

function TPruefBrow.CheckAuswahl: Boolean;
var
  mID : integer;
begin
  result := False;;
  if grdPruef.DataSource.DataSet.IsEmpty
  then exit;

  mID := grdPruef.DataSource.DataSet.FieldByName('ID').AsInteger;
  grdPruef.DataSource.DataSet.DisableControls;
  try
    grdPruef.DataSource.DataSet.First;
    while not grdPruef.DataSource.DataSet.Eof
    do begin
      if (grdPruef.DataSource.DataSet.FieldByName('Ok').AsInteger = 1)
      then begin
        result := true;
        break;
      end;
      grdPruef.DataSource.DataSet.Next;
    end;//while
    grdPruef.DataSource.DataSet.Locate('ID',mID,[]);
  finally
    grdPruef.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPruefBrow.CheckDatum(aDatum: TDateTime);
begin
  if(trunc(aDatum) > trunc(now))
  then begin
    LadisMessage('Datum darf nicht in der Zukunft sein!');

    aDatum := now;
  end;
end;

procedure TPruefBrow.cmbBisDatumExit(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterExit, Integer(Sender), 0);
end;

procedure TPruefBrow.cmbPIChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TPruefBrow.ComboCheck(aCombo: TJvComboBox; aLoeschListe: TStringList);
var
  i, mIndex : integer;
begin
  for I := 0 to aLoeschListe.Count - 1
  do begin
    repeat
      mIndex := aCombo.Items.IndexOf(aLoeschListe[i]);
      if(mIndex < 0)
      then break;

      if(mIndex = aCombo.ItemIndex)
      then aCombo.ItemIndex := 0;
      aCombo.Items.Delete(mIndex);
    until (True);
  end;//for
end;

procedure TPruefBrow.DoFilter;
var
  s : string;
  I: integer;
  mPruefStatus: TPruefStatus;
begin
  if not Assigned(grdPruef.DataSource.DataSet)
  or fLoading
  then exit;

  s := '';
  grdPruef.DataSource.DataSet.DisableControls;
  try
    grdPruef.DataSource.DataSet.Filter := '';

    for I := 0 to fFilterListe.Count - 1
    do fFilterListe[i] := '';

    if(Trim(cmbPI.Text)<> '')
    then begin
      s := '(PI = ' +  PruefNull(cmbPI.Text) + ')';
      fFilterListe[Integer(TFilter.fltPI)] := s;
    end;

    if(Trim(cmbPB.Text) <> '')
    then begin
      s := '(PBNr = ' +  PruefNull(cmbPB.Text) + ')';
      fFilterListe[Integer(TFilter.fltPB)] := s;
    end;

    if(Trim(cmbPbDatum.Text) <> '')
    then begin
      s := '(PB_Datum = ' +  QuotedStr(PruefNull(cmbPbDatum.Text,'30.12.1899')) + ')';
      fFilterListe[Integer(TFilter.fltPbDatum)] := s;
    end;

    if(Trim(cmbPANr.Text) <> '')
    then begin
      s := '(PaNr = ' +  PruefNull(cmbPANr.Text) + ')';
      fFilterListe[Integer(TFilter.fltPaNr)] := s;
    end;

    if(Trim(cmbKundeNr.Text) <> '')
    then begin
      s := '(KundeNummer = ' +  PruefNull(cmbKundeNr.Text) + ')';
      fFilterListe[Integer(TFilter.fltKundeNr)] := s;
    end;

    if(Trim(cmbAnalyseNr.Text) <> '')
    then begin
      s := '(Analyseart = ' +  PruefNull(cmbAnalyseNr.Text) + ')';
      fFilterListe[Integer(TFilter.fltAnalyseNummer)] := s;
    end;

    if(Trim(cmbAnalyseName.Text) <> '')
    then begin
      s := '(AnalyseName = ' +  QuotedStr(Trim(cmbAnalyseName.Text)) + ')';
      fFilterListe[Integer(TFilter.fltAnalyseName)] := s;
    end;

    if(Trim(cmbKundeName.Text) <> '')
    then begin
      s := '(KundeName1 = ' +  QuotedStr( Trim(cmbKundeName.Text)) + ')';
      fFilterListe[Integer(TFilter.fltKundeName)] := s;
    end;

    if(Trim(cmbStatus.Text) <> '')
    then begin
      if TPruefsatz.StaticGetStatusEnum(cmbStatus.Text, mPruefStatus)
      then begin
        s := '(Status = ' +  IntToStr(Integer(mPruefStatus)) + ')';
        fFilterListe[Integer(TFilter.fltStatus)] := s;
      end;
    end;

    if(Trim(cmbAuswahl.Text) <> '')
    then begin
      case TAuswahl(cmbAuswahl.ItemIndex) of
        TAuswahl.Ausgewaehlte : s := '(Ok = 1)';
        TAuswahl.NichtAusgewaehlte : s := '(Ok = 0)';
        else s := '';
      end;//case
      fFilterListe[Integer(TFilter.fltAuswahl)] := s;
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

    grdPruef.DataSource.DataSet.Filter := s;
    grdPruef.DataSource.DataSet.Filtered := grpFilter.Checked and (Trim(s) <> '');
  finally
    grdPruef.DataSource.DataSet.EnableControls;
  end;
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.edScanPIEnter(Sender: TObject);
begin
  edScanPI.Clear;
  edScanPI.Font.Color := clBlack;
  edScanPI.Color := clWhite;
end;

procedure TPruefBrow.edScanPIExit(Sender: TObject);
var
  s,s1 : string;
  mUlfd: Integer;
begin
  mUlfd := 0;
  s1 := Trim(Trim(edScanPi.Text));
  try
    if (Length(s1) >= 10)
    then begin
      if (Length(s1) > 10)
      then begin
        if not TScan.StaticEvalScan(s1,s, mUlfd)
        then begin
          LadisMessage('Konnte PI oder Lfd-Nr. der Proben-Analyse nicht ermitteln!');
          exit;
        end
        else s1 := s;
      end;

      Enabled := false;
      try
        ProbeManager.LadeEinenPruefauftrag(s1,mUlfd);
      finally
        Enabled := true;
      end;
    end;//if
  finally
    edScanPI.Clear;
    if not edScanPI.Focused
    then edScanPI.SetFocus;
    edScanPI.Color := clMoneyGreen;
  end;
end;

procedure TPruefBrow.edScanPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN)
  then begin
    Key := 0;
//    FindNextControl(edScanPI,True,True,True);
    edScanPIExit(sender);
  end;
end;

procedure TPruefBrow.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:= caFree;
end;

procedure TPruefBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

procedure TPruefBrow.FuelleCombo(aCombo: TJvComboBox; aBindList: TBindList; aBufferCount: Integer; aPruefBrowExtraSortFn: TPruefBrowExtraSortFn = nil);
var
  mTmp: TStringList;
  i : integer;
  mOrgText: string;
begin
  mTmp:= TStringList.Create;
  try
//    mTmp.Duplicates := TDuplicates.dupIgnore;
//    mTmp.Sorted := true;

    aCombo.Items.Capacity := MaxInt;
    mOrgText := aCombo.Text;
    aBindList.BufferCount := aBufferCount;

    aBindList.FillList;
    for I := 0 to aCombo.Items.Count - 1
    do begin
      if(mTmp.IndexOf(aCombo.Items[i]) = -1)
      then mTmp.Add(aCombo.Items[i]);
    end;//for

    if(Assigned(aPruefBrowExtraSortFn))
    then aPruefBrowExtraSortFn(mTmp);

    aCombo.Items.Clear;
    aCombo.Items.Assign(mTmp);
    i := aCombo.Items.IndexOf('0');
    if(i >= 0)
    then begin
      while(i >= 0)
      do begin
        aCombo.Items.Delete(i);
        i := aCombo.Items.IndexOf('0');
      end;//while
    end
    else begin
      i := aCombo.Items.IndexOf('30.12.1899');
      if(i >= 0)
      then begin
        while(i >= 0)
        do begin
          aCombo.Items.Delete(i);
          i := aCombo.Items.IndexOf('30.12.1899');
        end;//while
      end;//if
    end;//if

    aCombo.Items.Insert(0,'');
    aCombo.Items.Insert(1,cOhne);

    i := aCombo.Items.IndexOf(mOrgText);
    if(i > -1)
    then aCombo.ItemIndex := i;
  finally
    mTmp.Free;
  end;
end;

procedure TPruefBrow.FuelleCombos;
var
  mBufferCount : integer;
  mProgressbarData: TProgressbarHelper;
  mOrgFilterStatus: Boolean;
begin
  mOrgFilterStatus := srcPruef.DataSet.Filtered;
  srcPruef.DataSet.Filtered := False;
  mProgressbarData:= TProgressbarHelper.Create(Integer(self));
  try
    mProgressbarData.Info := 'Initialisiere Filter';
    mProgressbarData.UntenText := '';
    mProgressbarData.Max := 8;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarData));

    mBufferCount := srcPruef.DataSet.RecordCount;
    srcPruef.EventsEnabled := False;

    FuelleCombo(cmbPI,cmbPI_Bind,mBufferCount,SortNummern);
    mProgressbarData.UntenText := 'Initialisiere PI-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbPB,cmbPB_Bind,mBufferCount,SortNummern);
    mProgressbarData.UntenText := 'Initialisiere PB-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbAnalyseNr,cmbAnalyseNr_Bind,mBufferCount,SortNummern);
    mProgressbarData.UntenText := 'Initialisiere Analyse-Nummer-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbAnalyseName,cmbAnalyseName_Bind,mBufferCount);
    mProgressbarData.UntenText := 'Initialisiere Analyse-Name-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbPaNr, cmbPaNr_Bind,mBufferCount,SortNummern);
    mProgressbarData.UntenText := 'Initialisiere PA-Nr-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbKundeNr, cmbKundeNr_Bind,mBufferCount,SortNummern);
    mProgressbarData.UntenText := 'Initialisiere Kunde-Nummer-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbKundeName, cmbKundeName_Bind, mBufferCount);
    mProgressbarData.UntenText := 'Initialisiere Kunde-Name-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    FuelleCombo(cmbPbDatum, cmbPBDatum_Bind, mBufferCount);
    mProgressbarData.UntenText := 'Initialisiere PB-Datum-Filter';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

    srcPruef.EventsEnabled := true;
  finally
    mProgressbarData.Info := '';
    mProgressbarData.UntenText := '';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
    srcPruef.DataSet.Filtered := mOrgFilterStatus;
  end;
end;

procedure TPruefBrow.Genehmigungprfen1Click(Sender: TObject);
begin
  Aktion(procedure
         var
           mProbe: TProbe;
           mLadisProbe: ProbenType;
         begin
           mProbe:= TProbe.Create;
           try
             grdPruef.DataSource.DataSet.First;
             while not grdPruef.DataSource.DataSet.Eof
             do begin
               try
                 if not mProbe.LoadProbe(grdPruef.DataSource.DataSet.FieldByName('PI').AsString)
                 then begin
                   Continue;
                 end;//if

                 mLadisProbe := mProbe.LadisProbe;
//                 TSyncData.StaticSyncGenehmigungPruefAuftraege(mLadisProbe,
//                                                               grdPruef.DataSource.DataSet.FieldByname('Ulfd').AsInteger);
                 mProbe.LadisProbe := mLadisProbe;
                 mProbe.Genehmigt(grdPruef.DataSource.DataSet.FieldByname('Ulfd').AsInteger)
               finally
                 grdPruef.DataSource.DataSet.Next;
               end;
             end;//while
           finally
              mProbe.Free;
           end;
         end
         );

end;

function TPruefBrow.grdPruefCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  result := false;
  if SameText(Field.FieldName, 'Ok')
  then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TPruefBrow.grdPruefDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdPruef,Rect,Column.Field, Typen.cActiveRowBk,State,['Ok']);
end;

procedure TPruefBrow.grdPruefTitleClick(Column: TColumn);
begin
  ProbeManager.SortPruefDataset(Column.FieldName);
  grdPruef.Refresh;
end;

procedure TPruefBrow.grpFilterCheckBoxClick(Sender: TObject);
begin
  grdPruef.DataSource.DataSet.Filtered := grpFilter.Checked;
end;

procedure TPruefBrow.mnAnalyseoeffnenClick(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  or (srcPruef.DataSet.FieldByName('AnalyseArt').AsInteger = 0)
  then exit;

  PostMessage( Application.MainFormHandle , cOnShowAnalyse, grdPruef.DataSource.DataSet.FieldByName('AnalyseArt').AsInteger , 0);
  Application.ProcessMessages;
end;

procedure TPruefBrow.mnKundeOeffnenClick(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  or (srcPruef.DataSet.FieldByName('KundeNummer').AsInteger = 0)
  then exit;

  PostMessage(Application.MainFormHandle,
              cOnShowKunde,
              srcPruef.DataSet.FieldByName('KundeNummer').AsInteger, 0);
end;

procedure TPruefBrow.mnPIoeffnenClick(Sender: TObject);
begin
  if srcPruef.DataSet.IsEmpty
  then exit;

  PostMessage(Application.MainFormHandle,
              cOnShowProbe,
              srcPruef.DataSet.FieldByName('PI').AsInteger,
              srcPruef.DataSet.FieldByName('ULfd').AsInteger);
end;

procedure TPruefBrow.OnAfterExit(var Msg : TMessage);
var
  mSender: TJvDateTimePicker;
begin
  mSender := TJvDateTimePicker(Msg.WParam);
  CheckDatum(mSender.DateTime);

  if (cmbVonDatum.DateTime > cmbBisDatum.DateTime)
  then begin
    if(mSender = cmbVonDatum)
    then cmbBisDatum.DateTime := cmbVonDatum.DateTime
    else if(mSender = cmbBisDatum)
    then cmbVonDatum.DateTime := cmbBisDatum.DateTime;
  end;
end;

procedure TPruefBrow.OnAftershow(var Msg : TMessage);
begin
  Refresh;
end;

procedure TPruefBrow.OnProbeNichtGefunden(var Message: TMessage);
begin
  LadisMessage('PI ' + PChar(Message.WParam) + ' nicht gefunden!');
end;

procedure TPruefBrow.OnPruefauftragGeloescht(var Message: TMessage);
var
  mPrtLoeschListen: TStringlist;
  mPrtLoeschItemsListe: TStringlist;
  mPtrPruefSatz: TPruefsatz;
  I, mIndex: Integer;
begin
  mPrtLoeschListen := TStringlist(Message.WParam);

  mIndex := mPrtLoeschListen.IndexOf('PI');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbPI, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('PB');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbPB, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('PB-Datum');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbPbDatum, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('Kunde-Nr');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbKundeNr, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('Kunde-Name');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbKundeName, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('PA');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbPaNr, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('Analyse-Nr');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbAnalyseNr, mPrtLoeschItemsListe);

  mIndex := mPrtLoeschListen.IndexOf('Analyse-Name');
  mPrtLoeschItemsListe := TStringList(mPrtLoeschListen.Objects[mIndex]);
  ComboCheck(cmbAnalyseName, mPrtLoeschItemsListe);

  DoFilter;
end;

procedure TPruefBrow.OnPruefsatzInMemTable(var Msg : TMessage);
begin
  grdPruef.DataSource.DataSet.EnableControls;
  Application.ProcessMessages;
  if(Msg.WParam = Integer(TProgressbarAction.pbaEnd))
  then FuelleCombos
  else grdPruef.DataSource.DataSet.DisableControls;
end;

procedure TPruefBrow.PBinPortal1Click(Sender: TObject);
begin
  if CheckZugriffT(280)=false
  then exit;

  if LadisJaNein('PB-Daten für das Portal erzeugen?')
  then Aktion(ProbeManager.PbToPortal);
end;

function TPruefBrow.PruefNull(const aText: string; const aNullWert: string = '0'): string;
begin
  if(SameText(aText,cOhne))
  then result := aNullWert
  else result := Trim(aText);
end;

procedure TPruefBrow.ResetFilter(aCombo: TJvComboBox);
begin
  if(aCombo.Items.Count > 0)
  then begin
    aCombo.ItemIndex := 0;
    DoFilter;
  end;
end;

procedure TPruefBrow.SortNummern(aNummerListe: TStringList);
var
  mTmp_NummernListe: TNummernliste;
  I: Integer;
begin
  mTmp_NummernListe:= TNummernliste.Create;
  try
    for I := 0 to aNummerListe.Count - 1
    do mTmp_NummernListe.Add(StrToInt64(aNummerListe[i]));
    mTmp_NummernListe.Sort;

    aNummerListe.Clear;
    for I := 0 to mTmp_NummernListe.Count - 1
    do aNummerListe.Add(IntToStr(mTmp_NummernListe[i]));
  finally
    mTmp_NummernListe.Free;
  end;
end;

procedure TPruefBrow.srcPruefDataChange(Sender: TObject; Field: TField);
begin
  JvStatusBar1.Panels[0].Text := Format('%d/%d',[grdPruef.DataSource.DataSet.RecNo, grdPruef.DataSource.DataSet.RecordCount]);
end;

class procedure TPruefBrow.StaticShow;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TPruefBrow) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TPruefBrow.Create().Show();
end;




end.




























