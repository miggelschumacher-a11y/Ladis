unit uPA_Info;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uProbeManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Data.DB, JvDataSource, Vcl.StdCtrls, JvExStdCtrls, JvCombobox, JvEdit, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, Vcl.Menus, Vcl.DBCtrls, JvRollOut, JvSplitter, JvDBControls, Data.Bind.EngExt, Vcl.Bind.DBEngExt, System.Rtti, System.Bindings.Outputs, Vcl.Bind.Editors, Data.Bind.Components, JvComCtrls, Vcl.Buttons;

type
  TPA_InfoForm = class(TForm)
    JvPanel1: TJvPanel;
    pnTop: TJvPanel;
    pnMitte: TJvPanel;
    JvPanel2: TJvPanel;
    srcProbenAnalyse: TJvDataSource;
    cmbAllgemeinFilter: TJvComboBox;
    Label1: TLabel;
    btnStart: TButton;
    pnProbe: TJvPanel;
    JvStatusBar3: TJvStatusBar;
    grdAnalyse: TJvDBUltimGrid;
    PopupMenu3: TPopupMenu;
    mnPAkopieren: TMenuItem;
    PAprfen1: TMenuItem;
    AlleselektiertenPAprfen1: TMenuItem;
    Alleauswhlen1: TMenuItem;
    N1: TMenuItem;
    Allenichtauswhlen1: TMenuItem;
    chbClearGrid: TCheckBox;
    JvDBNavigator4: TJvDBNavigator;
    mnPAaendern: TMenuItem;
    Label4: TLabel;
    N3: TMenuItem;
    ffnePI1: TMenuItem;
    ffnePIundAnalyse1: TMenuItem;
    Label5: TLabel;
    cmbPI_Filter: TJvComboBox;
    cmbPA_Filter: TJvComboBox;
    pgcPIoderPA: TJvPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    Label2: TLabel;
    Label3: TLabel;
    edVonPI: TJvEdit;
    edBisPI: TJvEdit;
    JvEdit1: TJvEdit;
    Label6: TLabel;
    edVonPA: TJvEdit;
    Label7: TLabel;
    edBisPA: TJvEdit;
    JvStatusBar1: TJvStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure cmbAllgemeinFilterChange(Sender: TObject);
    procedure btnStartClick(Sender: TObject);
    procedure mnShowProbenAnalyseClick(Sender: TObject);
    procedure OeffnePIClick(Sender: TObject);
    procedure mnPAkopierenClick(Sender: TObject);
    function grdPACheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure grdPADrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure AlleselektiertenPAprfen1Click(Sender: TObject);
    procedure mnPAaendernClick(Sender: TObject);
    procedure grdAnalyseShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
    procedure grdPAShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
    procedure Alleauswhlen2Click(Sender: TObject);
    procedure Allenichtauswhlen2Click(Sender: TObject);
    procedure PAprfen1Click(Sender: TObject);
    procedure cmbPI_FilterChange(Sender: TObject);
    procedure cmbPA_FilterChange(Sender: TObject);
    procedure srcProbenAnalyseDataSetScrolled(Sender: TObject);
  private
    type
      TDoAnalyseFn = reference to procedure;
      TPaFilter = (Kein_Filter,
                   PA_existiert,
                   PA_existiert_nicht,
                   Nur_Auswahl,
                   Nur_nicht_Auswählte);
      TPIoderPA = ( PI,PA);
  private
    fProbeManager: TProbeManager;
    fEinleseStartZeit: TDateTime;
  protected
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    procedure DoStatusBar;
    procedure EinenPApruefen;
    procedure PApruefen;
    procedure DoAlleAnalysenProgress(aDoAnalyse: TDoAnalyseFn; const aProgressCaption: string);
    procedure DoAlleAnalysen(aDoAnalyse: TDoAnalyseFn; aProcessMessages: boolean = false);
    procedure AuswahlAendern;
    procedure FuelleFilterCombos;
    procedure DoFilter;
  end;

implementation

uses
  uDBGridExtras,Vcl.Clipbrd,sonstig, Calls, uProbe, uLadisProgressForm;

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************** TPA_InfoForm ***************************************************************************************************************************************************************************************************************************************************
}
procedure TPA_InfoForm.Alleauswhlen2Click(Sender: TObject);
var
  mBookmark: TBookmark;
begin
  DoAlleAnalysenProgress(
    procedure
    begin
      grdAnalyse.DataSource.DataSet.Edit;
      grdAnalyse.DataSource.DataSet['Select'] := 1;
      grdAnalyse.DataSource.DataSet.Post;
    end,
    'Alles auswählen'
  );
end;

procedure TPA_InfoForm.Allenichtauswhlen2Click(Sender: TObject);
var
  mFiltered: Boolean;
begin
 mFiltered := grdAnalyse.DataSource.DataSet.Filtered;
 grdAnalyse.DataSource.DataSet.Filtered := false;

 DoAlleAnalysenProgress(
    procedure
    begin
      grdAnalyse.DataSource.DataSet.Edit;
      grdAnalyse.DataSource.DataSet['Select'] := 0;
      grdAnalyse.DataSource.DataSet.Post;
    end,
    'Alle abwählen'
  );
  grdAnalyse.DataSource.DataSet.Filtered := mFiltered;
end;

procedure TPA_InfoForm.AlleselektiertenPAprfen1Click(Sender: TObject);
begin
  DoAlleAnalysenProgress(
    procedure
    begin
      EinenPApruefen;
    end,
    'Alle ausgewählten prüfen'
  )
end;

procedure TPA_InfoForm.AuswahlAendern;
var
  mPiListe: TStringList;
  mUlfdNummern,
  mInfo: TStringList;
  I: Integer;
  mPI64: Int64;
begin
  mPiListe:= TStringList.Create;
  mUlfdNummern:= TStringList.Create;
  mInfo:= TStringList.Create;
  try
    mPiListe.Sorted := true;
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    mInfo.Clear;

    DoAlleAnalysenProgress(
      procedure
      begin
        mUlfdNummern.Clear;
        if (srcProbenAnalyse.DataSet.FieldByName('Select').AsInteger = 1)
        then begin
          mUlfdNummern.Add(srcProbenAnalyse.DataSet.FieldByName('Ulfd').AsString);

          fProbeManager.PAaendern( srcProbenAnalyse.DataSet.FieldByName('NeuePA').AsInteger,
                                   mInfo,
                                   srcProbenAnalyse.DataSet.FieldByName('PI').AsLargeInt,
                                   mUlfdNummern);

          mPiListe.Add(srcProbenAnalyse.DataSet.FieldByName('PI').AsString);
        end;//if
      end,
      'PA für Ausgewählte ändern'
    );

    for I := 0 to mPiListe.Count - 1
    do begin
      TryStrToInt64(mPiListe[i],mPI64);
      if(mPI64 > 0)
      then fProbeManager.LadePIausLadis(mPI64,
                                        mPI64,
                                        0, // VonPA
                                        0, // BisPA
                                        false, // Grid-Daten nicht entfernen
                                        true, // UpdateMode
                                        false // Kein Protokoll
                                        );

    end;//for
    DoFilter;
  finally
    mPiListe.Free;
    mUlfdNummern.Free;
    mInfo.Free;
  end;
end;

procedure TPA_InfoForm.btnStartClick(Sender: TObject);
var
  mVon,mBis: Int64;
  mLaenge, mVonPA, mBisPA: integer;
begin
  Enabled := False;
  try
    cmbAllgemeinFilter.ItemIndex := Integer(TPaFilter.Kein_Filter);
    srcProbenAnalyse.DataSet := nil;

    if(TPIoderPA(pgcPIoderPA.ActivePageIndex) = TPIoderPA.PI)
    then begin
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
      JvStatusBar1.SimpleText := Format('Einlesen von PI %s bis PI %s gestartet %s',
                                           [edVonPI.Text,
                                            edBisPI.Text,
                                            FormatDateTime('dd.mm.yyyy hh:nn:ss',fEinleseStartZeit)]);
      Application.ProcessMessages;
      fProbeManager.LadePIausLadis(mVon,
                                   mBis,
                                   0, // VonPA
                                   0, // BisPA
                                   chbClearGrid.Checked,
                                   false, // Kein UpdateMode
                                   true // Mit Protokoll
                                   );
    end else
    begin
      fEinleseStartZeit := now;
      JvStatusBar1.SimpleText := Format('Einlesen von PA %s bis PA %s gestartet %s',
                                        [edVonPA.Text,
                                         edBisPA.Text,
                                         FormatDateTime('dd.mm.yyyy hh:nn:ss',fEinleseStartZeit)]);
      Application.ProcessMessages;
      TryStrToInt(edVonPA.Text,mVonPA);
      TryStrToInt(edBisPA.Text,mBisPA);
      fProbeManager.PaInfo(mVonPA,
                           mBisPA,
                           chbClearGrid.Checked
                           );
    end;//if

    JvStatusBar1.SimpleText :=  JvStatusBar1.SimpleText + Format(' beendet %s',[FormatDateTime('dd.mm.yyyy hh:nn:ss',now)]);
    srcProbenAnalyse.DataSet := fProbeManager.ProbeData.mtProbenAnalyse;
    FuelleFilterCombos;
    DoStatusBar;
  finally
    Enabled := true;
  end;
end;

procedure TPA_InfoForm.cmbAllgemeinFilterChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TPA_InfoForm.cmbPA_FilterChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TPA_InfoForm.cmbPI_FilterChange(Sender: TObject);
begin
  DoFilter;
end;

procedure TPA_InfoForm.DoAlleAnalysen(aDoAnalyse: TDoAnalyseFn; aProcessMessages: boolean = false);
var
  mBookmark: TBookmark;
  i: integer;
begin
  if(grdAnalyse.DataSource.DataSet.RecordCount = 0)
  then exit;

  mBookmark := grdAnalyse.DataSource.DataSet.GetBookmark;
  grdAnalyse.DataSource.DataSet.DisableControls;
  try
    grdAnalyse.DataSource.DataSet.First;
    while not grdAnalyse.DataSource.DataSet.Eof
    do begin
      aDoAnalyse;

      if aProcessMessages
      then Application.ProcessMessages;

      grdAnalyse.DataSource.DataSet.Next;
    end;//while

    if grdAnalyse.DataSource.DataSet.BookmarkValid(mBookmark)
    then grdAnalyse.DataSource.DataSet.GotoBookmark(mBookmark);
  finally
    grdAnalyse.DataSource.DataSet.FreeBookmark(mBookmark);
    grdAnalyse.DataSource.DataSet.EnableControls;
  end;
end;

procedure TPA_InfoForm.DoAlleAnalysenProgress(aDoAnalyse: TDoAnalyseFn; const aProgressCaption: string);
var
  mStepBy: integer;
begin
  mStepBy := grdAnalyse.DataSource.DataSet.RecordCount div 20;
  TLadisProgressForm.StaticShowProgressSingleNoList(aProgressCaption,
                                                    grdAnalyse.DataSource.DataSet.RecordCount,
                                                    '',
                                                    '', // aCaptionBottom1
                                                    false, // aShowButton
                                                    true, // aAutoClose
                                                    false, // aResizeable
                                                    true, // aFreeOnClose
                                                    '', // aButtonCaption
                                                    nil,// TLadisProgressOnCloseClick
                                                    // TLadisProgressAction
                                                    procedure(aLadisProgressForm: TLadisProgressForm)
                                                    begin
                                                      aLadisProgressForm.ProgressBar1.Position := 0;

                                                      DoAlleAnalysen(
                                                        procedure
                                                        begin
                                                          aDoAnalyse();

                                                          if((grdAnalyse.DataSource.DataSet.RecNo mod Max(1,mStepBy) = 0 )
                                                          or(grdAnalyse.DataSource.DataSet.RecNo = grdAnalyse.DataSource.DataSet.RecordCount))
                                                          then begin
                                                            aLadisProgressForm.ProgressBar1.StepBy(mStepBy);
                                                            aLadisProgressForm.lbBottomPanel1.Caption := Format('PA %d - PI%s - Ulfd %d - Analyse %s',
                                                                                                               [grdAnalyse.DataSource.DataSet.FieldByName('PA').AsInteger,
                                                                                                                grdAnalyse.DataSource.DataSet.FieldByName('PI').AsString,
                                                                                                                grdAnalyse.DataSource.DataSet.FieldByName('Ulfd').AsInteger,
                                                                                                                grdAnalyse.DataSource.DataSet.FieldByName('Analysename').AsString
                                                                                                                ]);
                                                            DoStatusBar;
                                                            Application.ProcessMessages;
                                                          end
                                                        end
                                                      )
                                                    end // <<< // TLadisProgressAction
                                                   );
end;

procedure TPA_InfoForm.DoFilter;
var
  s,s1: string;
begin
  s := '';
  srcProbenAnalyse.DataSet.DisableControls;
  srcProbenAnalyse.DataSet.Filtered := false;

  if(Trim(cmbPA_Filter.Text) <> '')
  then s := Format('(PA = %s)',[cmbPA_Filter.Text]);

  if(Trim(cmbPI_Filter.Text) <> '')
  then begin
    if(Trim(s) = '')
    then s := Format('(PI = %s)',[cmbPI_Filter.Text])
    else s := s + Format(' and (PI = %s)',[cmbPI_Filter.Text]);
  end;//if

  case TPaFilter(cmbAllgemeinFilter.ItemIndex) of
    PA_existiert: s1 := Format('(Exists = %d)',[Integer(TProbeManager.TPaPruefStatus.Existiert)]);
    PA_existiert_nicht: s1 := Format('(Exists = %d)',[Integer(TProbeManager.TPaPruefStatus.ExistiertNicht)]);
    Nur_Auswahl: s1 := '(Select = 1)';
    Nur_nicht_Auswählte: s1 := '(Select = 0)';
    else s1 := '';
  end;//if

  if(Trim(s1) <> '')
  then begin
    if(Trim(s) = '')
    then s := s1
    else s := s + ' and ' + s1;
  end;//if

  srcProbenAnalyse.DataSet.Filter := s;
  srcProbenAnalyse.DataSet.Filtered := (Trim(s) <> '');
  srcProbenAnalyse.DataSet.EnableControls;
  DoStatusBar;
end;

procedure TPA_InfoForm.DoStatusBar;
begin
  JvStatusBar3.SimpleText := Format('%d/%d',[fProbeManager.ProbeData.mtProbenAnalyse.RecNo,fProbeManager.ProbeData.mtProbenAnalyse.RecordCount]);
//  rloMemo.Caption := 'Info für PA ' + srcPA.DataSet.FieldByName('PA').AsString;
end;

procedure TPA_InfoForm.EinenPApruefen;
begin
  srcProbenAnalyse.DataSet.Edit;

  if(FaktuVz.ReadInt(srcProbenAnalyse.DataSet.FieldByName('PA').AsInteger) > 0)
  then srcProbenAnalyse.DataSet.FieldByName('Exists').AsInteger := 1
  else srcProbenAnalyse.DataSet.FieldByName('Exists').AsInteger := 0;

  srcProbenAnalyse.DataSet.Post;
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
  mnPAaendern.Visible := CheckZugriff(285);
  pgcPIoderPA.TabIndex := Integer(TPIoderPA.PI);

  mCol := nil;
  for I := 0 to grdAnalyse.Columns.Count - 1
  do begin
    if(SameText(grdAnalyse.Columns[i].FieldName,'NeuePA'))
    then begin
      mCol := grdAnalyse.Columns[i];
      break;
    end;//if
  end;//for

  if (CheckZugriffT(69)=false)
  then begin
    if Assigned(mCol)
    then mCol.Visible := false;

//    rloMemo.Visible := false;
    mnPAaendern.Visible := false;
  end else
  begin
    if Assigned(mCol)
    then mCol.Visible := true;

//    rloMemo.Visible := true;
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

procedure TPA_InfoForm.FuelleFilterCombos;
var
  mPI_Liste: TStringlist;
  mPA_Liste: TStringlist;
begin
  cmbPA_Filter.Enabled := false;
  cmbPI_Filter.Enabled := false;
  mPI_Liste:= TStringlist.Create;
  mPA_Liste:= TStringlist.Create;
  try
    mPI_Liste.Sorted := true;
    mPI_Liste.Duplicates := TDuplicates.dupIgnore;
    mPA_Liste.Sorted := true;
    mPA_Liste.Duplicates := TDuplicates.dupIgnore;

    DoAlleAnalysen(
      procedure
      begin
        mPI_Liste.Add(grdAnalyse.DataSource.DataSet.FieldByName('PI').AsString);
        mPA_Liste.Add(grdAnalyse.DataSource.DataSet.FieldByName('PA').AsString);
      end
    );

    cmbPI_Filter.Items.Clear;
    cmbPI_Filter.Items.AddStrings(mPI_Liste);
    cmbPI_Filter.Items.Insert(0,'');
    cmbPI_Filter.ItemIndex := 0;

    cmbPA_Filter.Items.Clear;
    cmbPA_Filter.Items.AddStrings(mPA_Liste);
    cmbPA_Filter.Items.Insert(0,'');
    cmbPA_Filter.ItemIndex := 0;
  finally
    mPI_Liste.Free;
    mPA_Liste.Free;
    cmbPI_Filter.Enabled := true;
    cmbPA_Filter.Enabled := true;
  end;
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
  else if(SameText(Field.FieldName,'PAausFaktu'))
  then aHint := 'PA-Nr. aus Faktu';
end;

function TPA_InfoForm.grdPACheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  if(  (Field.FieldName = 'Select')
     or(Field.FieldName = 'Exists'))
  then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TPA_InfoForm.grdPADrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(TJvDBGrid(Sender),Rect,Column.Field, Typen.cActiveRowBk,State,['Select','Exists']);
end;

procedure TPA_InfoForm.grdPAShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
begin
  if(SameText(Field.FieldName,'PA'))
  then aHint := 'PA-Nr. aus Proben-Prüfauftrag';
end;

procedure TPA_InfoForm.mnPAaendernClick(Sender: TObject);
begin
  if not LadisJaNein('Die neue PA für die Auswahl eintragen?')
  then exit;

  AuswahlAendern;
end;

procedure TPA_InfoForm.mnPAkopierenClick(Sender: TObject);
begin
  Clipboard.AsText := srcProbenAnalyse.DataSet.FieldByName('PA').AsString;
end;

procedure TPA_InfoForm.mnShowProbenAnalyseClick(Sender: TObject);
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
  srcProbenAnalyse.DataSet := fProbeManager.ProbeData.mtProbenAnalyse;
end;

procedure TPA_InfoForm.PAprfen1Click(Sender: TObject);
begin
  EinenPApruefen;
end;

procedure TPA_InfoForm.PApruefen;
begin
end;

procedure TPA_InfoForm.srcProbenAnalyseDataSetScrolled(Sender: TObject);
begin
  DoStatusBar;
end;

end.























