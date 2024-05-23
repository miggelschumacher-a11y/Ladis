unit uPA_Info;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uProbeManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Data.DB, JvDataSource, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, JvEdit, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, Vcl.Menus, Vcl.DBCtrls, JvRollOut, JvSplitter, JvDBControls;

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
    cmbPaFilter: TJvComboBox;
    Label1: TLabel;
    edVonPI: TJvEdit;
    edBisPI: TJvEdit;
    Label2: TLabel;
    Label3: TLabel;
    btnStart: TButton;
    JvStatusBar2: TJvStatusBar;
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
    DBMemo1: TDBMemo;
    chbClearGrid: TCheckBox;
    rloMemo: TJvRollOut;
    JvDBNavigator1: TJvDBNavigator;
    JvDBNavigator2: TJvDBNavigator;
    JvDBNavigator3: TJvDBNavigator;
    JvDBNavigator4: TJvDBNavigator;
    mnPAaendern: TMenuItem;
    Alleauswhlen2: TMenuItem;
    Allenichtauswhlen2: TMenuItem;
    N2: TMenuItem;
    rolPI: TJvRollOut;
    lbEinleseZeitpunkt: TLabel;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    Label4: TLabel;
    edPaSuche: TJvEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure cmbPaFilterChange(Sender: TObject);
    procedure btnStartClick(Sender: TObject);
    procedure mnShowProbeClick(Sender: TObject);
    procedure OeffnePIClick(Sender: TObject);
    procedure mnPAkopierenClick(Sender: TObject);
    procedure PAprfen1Click(Sender: TObject);
    function grdPACheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure grdPADrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure AlleselektiertenPAprfen1Click(Sender: TObject);
    procedure srcPIDataSetScrolled(Sender: TObject);
    procedure Alleauswhlen1Click(Sender: TObject);
    procedure Allenichtauswhlen1Click(Sender: TObject);
    procedure mnAlleSelektierteNeuePANummerClick(Sender: TObject);
    procedure mnPAaendernClick(Sender: TObject);
    procedure grdAnalyseShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
    procedure grdPAShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
    procedure srcPADataSetScrolled(Sender: TObject);
    procedure Alleauswhlen2Click(Sender: TObject);
    procedure Allenichtauswhlen2Click(Sender: TObject);
    procedure rolPIExpand(Sender: TObject);
    procedure rolPICollapse(Sender: TObject);
    procedure edPaSucheChange(Sender: TObject);
  private
    type
      TDoPAfn = reference to procedure;
      TDoAnalyseFn = reference to procedure;
      TPaFilter = (Kein_Filter,
                   PA_existiert,
                   PA_existiert_nicht,
                   Nur_Auswahl,
                   Nur_nicht_Auswählte);
    var
      fProbeManager: TProbeManager;
      fEinleseStartZeit: TDateTime;
  protected
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    procedure DoStatusBar;
    procedure EinenPApruefen;
    procedure PApruefen;
    procedure DoAlleAnalysen(aDoAnalyse: TDoAnalyseFn);
    procedure DoAllePA(aDoPAfn: TDoPAfn);
    procedure AuswahlAendern;
  end;

implementation

uses
  uDBGridExtras,Vcl.Clipbrd,sonstig, Calls, uProbe;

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

procedure TPA_InfoForm.Alleauswhlen2Click(Sender: TObject);
var
  mBookmark: TBookmark;
begin
  DoAlleAnalysen(
    procedure
    begin
      grdAnalyse.DataSource.DataSet.Edit;
      grdAnalyse.DataSource.DataSet['Select'] := 1;
      grdAnalyse.DataSource.DataSet.Post;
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

procedure TPA_InfoForm.Allenichtauswhlen2Click(Sender: TObject);
begin
 DoAlleAnalysen(
    procedure
    begin
      grdAnalyse.DataSource.DataSet.Edit;
      grdAnalyse.DataSource.DataSet['Select'] := 0;
      grdAnalyse.DataSource.DataSet.Post;
    end
  );
end;

procedure TPA_InfoForm.AlleselektiertenPAprfen1Click(Sender: TObject);
begin
  PApruefen;
end;

procedure TPA_InfoForm.AuswahlAendern;
var
  mPiListe: TStringList;
  mUlfdNummern: TStringList;
  mInfo: TStringList;
  I: Integer;
  mPI64: Int64;
begin
  mPiListe:= TStringList.Create;
  mInfo := TStringList.Create();
  mUlfdNummern := TStringList.Create();
  try
    mPiListe.Sorted := true;
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    mInfo.Clear;

    srcProbenAnalyse.DataSet.First;
    while not srcProbenAnalyse.DataSet.eof
    do begin
      mUlfdNummern.Clear;
      if (srcProbenAnalyse.DataSet.FieldByName('Select').AsInteger = 1)
      then begin
        mUlfdNummern.Add(srcProbenAnalyse.DataSet.FieldByName('Ulfd').AsString);

        if fProbeManager.PAaendern( srcPA.DataSet.FieldByName('NeuPA').AsInteger,
                                    mInfo,
                                    srcProbenAnalyse.DataSet.FieldByName('PI').AsLargeInt,
                                    mUlfdNummern)

        then mPiListe.Add(srcProbenAnalyse.DataSet.FieldByName('PI').AsString)
        else begin
          srcPA.DataSet.Edit;
          srcPA.DataSet['Info'] := mInfo.Text;
          srcPA.DataSet.Post;
        end;
      end;
      srcProbenAnalyse.DataSet.Next;
    end;

    for I := 0 to mPiListe.Count - 1
    do begin
      TryStrToInt64(mPiListe[i],mPI64);
      if(mPI64 > 0)
      then fProbeManager.LadePIausLadis(mPI64,
                                        mPI64,
                                        false, // Grid-Daten nicht entfernen
                                        true, // UpdateMode
                                        false // Kein Protokoll
                                        );

    end;//for
  finally
    mUlfdNummern.Free;
    mInfo.Free;
  end;
end;

procedure TPA_InfoForm.btnStartClick(Sender: TObject);
var
  mVon,mBis: Int64;
  mLaenge: integer;
begin
  Enabled := False;
  try
    cmbPaFilter.ItemIndex := Integer(TPaFilter.Kein_Filter);
    srcPA.DataSet := nil;
    srcProbenAnalyse.DataSet := nil;
    srcPI.DataSet := nil;

    if(Length(edVonPI.Text) < 10)
    then begin
      LadisMessage('Von-PI muss 10-stellig sein!');
      exit;
    end;//if

    TryStrToInt64(edVonPI.Text,mVon);
    try
      TProbe.StaticExtractPiDat(edVonPI.Text);
    except
      on E:Exception
      do raise Exception.Create('Von-PI -> ' + E.Message);
    end;

    if(Length(edBisPI.Text) < 10)
    then begin
      LadisMessage('Bis-PI muss 10-stellig sein!');
      exit;
    end;//if

    TryStrToInt64(edBisPI.Text,mBis);
    try
      TProbe.StaticExtractPiDat(edBisPI.Text);
    except
      on E:Exception
      do raise Exception.Create('Bis-PI -> ' + E.Message);
    end;

    fEinleseStartZeit := now;
    lbEinleseZeitpunkt.Caption := Format('Einlesen gestartet %s',[FormatDateTime('dd.mm.yyyy hh:nn:ss',fEinleseStartZeit)]);
    Application.ProcessMessages;
    fProbeManager.LadePIausLadis(mVon,
                                 mBis,
                                 chbClearGrid.Checked,
                                 false, // Kein UpdateMode
                                 true // Mit Protokoll
                                 );

    lbEinleseZeitpunkt.Caption := Format('Einlesen gestartet %s -- Einlesen beendet %s',
                                          [FormatDateTime('dd.mm.yyyy hh:nn:ss',fEinleseStartZeit),
                                           FormatDateTime('dd.mm.yyyy hh:nn:ss',now)
                                          ]);
    srcPA.DataSet := fProbeManager.ProbeData.mtPa;
    srcPI.DataSet := fProbeManager.ProbeData.mtPI;
    srcProbenAnalyse.DataSet := fProbeManager.ProbeData.mtProbenAnalyse;
    srcPA.First;
    DoStatusBar;
  finally
    Enabled := true;
  end;
end;

procedure TPA_InfoForm.cmbPaFilterChange(Sender: TObject);
begin
  case TPaFilter(cmbPaFilter.ItemIndex) of
    PA_existiert: srcPA.DataSet.Filter := 'Exists = ' + IntToStr(Integer(TProbeManager.TPaPruefStatus.Existiert));
    PA_existiert_nicht: srcPA.DataSet.Filter := 'Exists = ' + IntToStr(Integer(TProbeManager.TPaPruefStatus.ExistiertNicht));
    Nur_Auswahl: srcPA.DataSet.Filter := 'Select = 1';
    Nur_nicht_Auswählte:  srcPA.DataSet.Filter := 'Select = 0';
    else srcPA.DataSet.Filter := '';
  end;//if

  srcPA.DataSet.Filtered := Trim(srcPA.DataSet.Filter) <> '';
  DoStatusBar;
end;

procedure TPA_InfoForm.DoAlleAnalysen(aDoAnalyse: TDoAnalyseFn);
var
  mBookmark: TBookmark;
begin
  mBookmark := grdAnalyse.DataSource.DataSet.GetBookmark;
  grdAnalyse.DataSource.DataSet.DisableControls;
  try
    grdAnalyse.DataSource.DataSet.First;
    while not grdAnalyse.DataSource.DataSet.Eof
    do begin
      aDoAnalyse;
      grdAnalyse.DataSource.DataSet.Next;
    end;//while

    if grdAnalyse.DataSource.DataSet.BookmarkValid(mBookmark)
    then grdAnalyse.DataSource.DataSet.GotoBookmark(mBookmark);
  finally
    grdAnalyse.DataSource.DataSet.FreeBookmark(mBookmark);
    grdAnalyse.DataSource.DataSet.EnableControls;
  end;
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
  rloMemo.Caption := 'Info für PA ' + srcPA.DataSet.FieldByName('PA').AsString;
end;

procedure TPA_InfoForm.edPaSucheChange(Sender: TObject);
begin
  srcPA.DataSet.Filtered := false;
  srcPA.DataSet.Filter := 'PA = ' + edPaSuche.Text;
  srcPA.DataSet.Filtered := (Trim(srcPA.DataSet.Filter) <> '');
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
var
  mCol: TColumn;
  I: Integer;
begin
  fProbeManager:= TProbeManager.Create;
  grdPA.AlternateRowColor := cAlternateRowColor;
  grdPI.AlternateRowColor := cAlternateRowColor;
  grdAnalyse.AlternateRowColor := cAlternateRowColor;
  rolPI.Placement := TJvPlacement.plLeft;
  mnPAaendern.Visible := CheckZugriff(285);

  mCol := nil;
  for I := 0 to grdPA.Columns.Count - 1
  do begin
    if(SameText(grdPA.Columns[i].FieldName,'NeuPA'))
    then begin
      mCol := grdPA.Columns[i];
      break;
    end;//if
  end;//for

  if (CheckZugriffT(69)=false)
  then begin
    if Assigned(mCol)
    then mCol.Visible := false;

    rloMemo.Visible := false;
    mnPAaendern.Visible := false;
  end else
  begin
    if Assigned(mCol)
    then mCol.Visible := true;

    rloMemo.Visible := true;
    mnPAaendern.Visible := true;
  end;
end;

procedure TPA_InfoForm.FormDestroy(Sender: TObject);
begin
  fProbeManager.Free;
end;

procedure TPA_InfoForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TPA_InfoForm.grdAnalyseShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
begin
  if(SameText(Field.FieldName,'PB'))
  then aHint := 'PB-Nr. aus Proben-Prüfauftrag'
  else if(SameText(Field.FieldName,'PBmitVersionsNr'))
  then aHint := 'PB-Nr. aus Prüf'
  else if(SameText(Field.FieldName,'PA'))
  then aHint := 'PA-Nr. aus Proben-Prüfauftrag'
  else if(SameText(Field.FieldName,'PAausPruef'))
  then aHint := 'PA-Nr. aus Prüf'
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
  TDBGridExtras.StaticDrawRow(TJvDBGrid(Sender),Rect,Column.Field, Typen.cActiveRowBk,State,['Select']);
end;

procedure TPA_InfoForm.grdPAShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
begin
  if(SameText(Field.FieldName,'PA'))
  then aHint := 'PA-Nr. aus Proben-Prüfauftrag';
end;

procedure TPA_InfoForm.mnAlleSelektierteNeuePANummerClick(Sender: TObject);
var
  mInfo: TStringList;
begin
  mInfo := TStringList.Create;
  try
    DoAllePA(
      procedure
      begin
        AuswahlAendern;
      end
    );
  finally
    mInfo.Free;
  end;

  PApruefen();
end;

procedure TPA_InfoForm.mnPAaendernClick(Sender: TObject);
begin
  if not LadisJaNein(Format('PA %d mit PA %d ersetzen?',[srcPA.DataSet.FieldByName('PA').AsInteger,
                                                         srcPA.DataSet.FieldByName('NeuPA').AsInteger]))
  then exit;

  AuswahlAendern;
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

procedure TPA_InfoForm.rolPICollapse(Sender: TObject);
begin
  fProbeManager.ProbeData.mtProbenAnalyse.MasterFields := 'PA';
  fProbeManager.ProbeData.mtProbenAnalyse.MasterSource := srcPA;
  DoStatusBar;
end;

procedure TPA_InfoForm.rolPIExpand(Sender: TObject);
begin
  fProbeManager.ProbeData.mtProbenAnalyse.MasterSource := srcPI;
  fProbeManager.ProbeData.mtProbenAnalyse.MasterFields := 'PA;PI';
  DoStatusBar;
end;

procedure TPA_InfoForm.srcPADataSetScrolled(Sender: TObject);
begin
  DoStatusBar;
end;

procedure TPA_InfoForm.srcPIDataSetScrolled(Sender: TObject);
begin
  DoStatusBar;
end;



end.

















