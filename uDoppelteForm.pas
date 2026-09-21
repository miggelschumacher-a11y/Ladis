unit uDoppelteForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, JvDataSource,
  dProbenTyp, Typen, Vcl.StdCtrls, Vcl.Buttons, Vcl.DBCtrls, JvDBControls, JvSplit, uProbeManager, Vcl.WinXCtrls, Vcl.ComCtrls, JvExComCtrls, JvStatusBar, JvExStdCtrls, JvEdit;

type
  TDoppelteForm = class(TForm)
    pnMain: TJvPanel;
    pnProbe: TJvPanel;
    pnProbeAll: TJvPanel;
    grdProbe: TJvDBUltimGrid;
    srcPruef: TJvDataSource;
    srcProbe: TJvDataSource;
    Label1: TLabel;
    JvDBNavigator1: TJvDBNavigator;
    RelativePanel1: TRelativePanel;
    Button1: TButton;
    JvStatusBar1: TJvStatusBar;
    pnPruef: TJvPanel;
    Label2: TLabel;
    grdPruef: TJvDBUltimGrid;
    JvDBNavigator3: TJvDBNavigator;
    pnPruefTop: TJvPanel;
    edPruefPI: TJvEdit;
    Label3: TLabel;
    pnProbeTop: TJvPanel;
    Label4: TLabel;
    edProbePI: TJvEdit;
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure srcPruefDataSetScrolled(Sender: TObject);
    procedure grdPruefDblClick(Sender: TObject);
    procedure edPruefPIChange(Sender: TObject);
    procedure edProbePIChange(Sender: TObject);
    procedure grdProbeDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    function grdProbeCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure srcProbeDataSetScrolled(Sender: TObject);
  private
    { Private-Deklarationen }
    fProbeManager: TProbeManager;
    fProbenTypData: TProbenTypData;
    procedure DoFilter( aDataset: TDataset; const aText: string);
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure SuchDoppelte();
  public
    { Public-Deklarationen }
    class procedure StaticShowDoppelte(); static;
  end;


implementation

{$R *.dfm}

uses uPruefsatz, uProbe, Funktion, Calls, Datasnap.DBClient, uDBGridExtras;

{ TDoppelteForm }

procedure TDoppelteForm.Button1Click(Sender: TObject);
var
  mProbeID, mPruefID, i: integer;
  mArchive: TStringlist;
  mMonJahr: integer;
begin
  if not Main.CheckUniqueUser
  then exit;

  if LadisJaNein('Ausgewählte Datensätzte löschen?',TMsgDlgBtn.mbNo)
  then begin
    mArchive:= TStringlist.Create;
    try
      mArchive.Sorted := true;
      mArchive.Duplicates := TDuplicates.dupIgnore;
      srcProbe.Dataset.DisableControls;
      srcPruef.Dataset.DisableControls;

      mProbeID := srcProbe.Dataset.FieldByName('ID').Asinteger;
      srcProbe.Dataset.First;
      while not srcProbe.Dataset.Eof
      do begin
        if (Boolean(srcProbe.Dataset.FieldByName('Select').AsInteger))
        then fProbeManager.DelOneRecordFromProbe(srcProbe.Dataset.FieldByName('RecNo').Asinteger,
                                                 srcProbe.Dataset.FieldByName('Datei').AsString,
                                                 mArchive);
        srcProbe.Dataset.Next;
      end;

      srcPruef.Dataset.First;
      while not srcPruef.Dataset.Eof
      do begin
        if (Boolean(srcPruef.Dataset.FieldByName('Select').AsInteger))
        then fProbeManager.DelOneRecordFromPruef(srcPruef.Dataset.FieldByName('RecNo').Asinteger,
                                                 srcPruef.Dataset.FieldByName('Dateiname').AsString,
                                                 mArchive);
        srcPruef.Dataset.Next;
      end;

      TClientDataset(srcProbe.DataSet).EmptyDataset;
      TClientDataset(srcPruef.DataSet).EmptyDataset;
      srcProbe.Dataset.EnableControls;
      srcPruef.Dataset.EnableControls;
      Application.ProcessMessages;
      Reorganisieren(gProgrammStartZeitpunkt,
                     false,
                     false,
                     false,
                     nil // TMessageReceiverPrc
                     );

      for i := 0 to mArchive.Count-1 do
      begin
        if TryStrToInt(mArchive[i],mMonJahr)
        and (mMonJahr > 0)
        then begin
          OpenArchiv(mMonJahr);
          if not calls.ArchivReorganisieren(gProgrammStartZeitpunkt)
          then
            // Es gab behobene Fehler bei der Reorganisation.
            // Nochmal reorganisieren.
            calls.ArchivReorganisieren(gProgrammStartZeitpunkt);
        end;//if
      end;//if
      SuchDoppelte;
    finally
      mArchive.Free;
    end;
  end;//if
end;

procedure TDoppelteForm.DoFilter(aDataset: TDataset; const aText: string);
begin
  aDataset.Filtered := false;
  aDataset.Filter := 'PI like ' +  QuotedStr('%' + Trim(aText) + '%');
  aDataset.Filtered := Trim(aDataset.Filter) <> '';
end;

procedure TDoppelteForm.edProbePIChange(Sender: TObject);
begin
  DoFilter(srcProbe.DataSet, edProbePI.Text);
end;

procedure TDoppelteForm.edPruefPIChange(Sender: TObject);
begin
  DoFilter(srcPruef.DataSet, edPruefPI.Text);
end;

procedure TDoppelteForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TDoppelteForm.FormCreate(Sender: TObject);
begin
  fProbeManager:= TProbeManager.Create;
  fProbenTypData:= TProbenTypData.Create(self);
  srcProbe.DataSet := fProbenTypData.cdsProbe;
  srcPruef.DataSet := fProbenTypData.cdsPruef;
  grdProbe.AlternateRowColor := cAlternateRowColor;
  grdPruef.AlternateRowColor := cAlternateRowColor;
end;

procedure TDoppelteForm.FormDestroy(Sender: TObject);
begin
  fProbeManager.Free;
end;

procedure TDoppelteForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0, 0);
end;

function TDoppelteForm.grdProbeCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
begin
  result := false;
  if SameText(Field.FieldName,'select') then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;
end;

procedure TDoppelteForm.grdProbeDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  if TJvDBUltimGrid(Sender).DataSource.DataSet.IsEmpty
  then exit;

  TDBGridExtras.StaticDrawRow(TJvDBUltimGrid(Sender),
                              Rect,
                              Column.Field,
                              Typen.cActiveRowBk,
                              State,
                              ['select']);
end;

procedure TDoppelteForm.grdPruefDblClick(Sender: TObject);
begin
  if (TJvDBUltimGrid(Sender).DataSource.Dataset.FieldByName('PI').AsLargeInt> 0)
  then PostMessage( Application.MainFormHandle,
                    cOnShowProbe,
                    TJvDBUltimGrid(Sender).DataSource.DataSet.FieldByName('PI').AsLargeInt,
                    0 // Ulfd -> Ergebnisse werden nicht geöffnet
                    )
end;

procedure TDoppelteForm.OnAftershow(var Msg: TMessage);
begin
  Application.ProcessMessages;
  SuchDoppelte;
end;

procedure TDoppelteForm.srcProbeDataSetScrolled(Sender: TObject);
begin
  JvStatusBar1.Panels[0].Text := Format('ProbenType %d/%d',[srcProbe.DataSet.RecNo,srcProbe.DataSet.RecordCount]);
end;

procedure TDoppelteForm.srcPruefDataSetScrolled(Sender: TObject);
begin
  JvStatusBar1.Panels[1].Text := Format('PruefType %d/%d',[srcPruef.DataSet.RecNo,srcPruef.DataSet.RecordCount]);
end;

class procedure TDoppelteForm.StaticShowDoppelte;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TDoppelteForm)
    then begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end;

  TDoppelteForm.Create(Application).Show;
end;

procedure TDoppelteForm.SuchDoppelte;
var
  mStartDatum: TDateTime;
begin
  srcProbe.OnDataSetScrolled := nil;
  srcPruef.OnDataSetScrolled := nil;
  Cursor := crHourglass;
  try
    Application.ProcessMessages;
    mStartDatum:= now - 365 div 2;
    mStartDatum:= now - 365;
    fProbeManager.DoLadisProbenDuplikate(mStartDatum,
                                         procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext)
                                         var
                                           mPI64: Int64;
                                         begin
                                           TryStrToInt64(aProbe.GetPI,mPI64);
                                           fProbenTypData.FuelleProbe(aProbe.LadisProbe,
                                                                      mPI64,
                                                                      aProbe.SatzNr,
                                                                      aProbe.Datei);
                                           Application.ProcessMessages;
                                         end,
                                         nil, // TLadisProbeNullPiFn
                                         false, // aTraceAction
                                         true,// aNurInfo
                                         true // aShowProgress
                                        );
    fProbeManager.DoLadisPruefsatzDuplikate( mStartDatum,
                                             procedure(aPruef: TPruefSatz; aLadisActionContext: TLadisActionContext)
                                             var
                                               mPI64: Int64;
                                             begin
                                               TryStrToInt64(TPruefSatz.StaticGetPI(aPruef.LadisPruefsatz),mPI64);
                                               fProbenTypData.FuellePruef(aPruef.LadisPruefsatz,
                                                                          mPI64,
                                                                          aPruef.SatzNr,
                                                                          aPruef.Datei);
                                               Application.ProcessMessages;
                                             end,
                                             nil, // TLadisPruefsatzNullPiFn
                                             false, // aTraceAction
                                             true,// aNurInfo
                                             true // aShowProgress
                                            );
  finally
    srcProbe.OnDataSetScrolled := srcProbeDataSetScrolled;
    srcPruef.OnDataSetScrolled := srcPruefDataSetScrolled;
    Cursor := crDefault;
  end;
  srcProbe.DataSet.First;
  srcPruef.DataSet.First;
  Application.ProcessMessages;
  LadisMessage('Fertig');
end;

end.
