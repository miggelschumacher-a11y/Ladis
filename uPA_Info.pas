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
    DBMemo1: TDBMemo;
    chbClearGrid: TCheckBox;
    BeiallneselektiertendieneuePANummereintragen1: TMenuItem;
    rloMemo: TJvRollOut;
    JvSplitter1: TJvSplitter;
    JvDBNavigator1: TJvDBNavigator;
    JvDBNavigator2: TJvDBNavigator;
    JvDBNavigator3: TJvDBNavigator;
    JvDBNavigator4: TJvDBNavigator;
    PAndern1: TMenuItem;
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
    procedure BeiallneselektiertendieneuePANummereintragen1Click(Sender: TObject);
    procedure PAndern1Click(Sender: TObject);
    procedure grdAnalyseShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
    procedure grdPAShowTitleHint(Sender: TObject; Field: TField; var AHint: string; var ATimeOut: Integer);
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
  uDBGridExtras,Vcl.Clipbrd,sonstig, Calls;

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

procedure TPA_InfoForm.BeiallneselektiertendieneuePANummereintragen1Click(Sender: TObject);
var
  mInfo: TStringList;
begin
  mInfo := TStringList.Create;
  try
    DoAllePA(
      procedure
      var
        mUlfdNummern : TStringList;
      begin
        mUlfdNummern := TStringList.Create;
        try
          if (srcPA.DataSet.FieldByName('Select').AsInteger = 1)
          then begin
            mInfo.Clear;
            srcPI.DataSet.First;
            while not srcPI.DataSet.eof
            do begin
              mUlfdNummern.Clear;
              srcProbenAnalyse.DataSet.First;
              while not srcProbenAnalyse.DataSet.eof
              do begin
                mUlfdNummern.Add(srcProbenAnalyse.DataSet.FieldByName('Ulfd').AsString);
                srcProbenAnalyse.DataSet.Next;
              end;

              fProbeManager.PAaendern( srcPA.DataSet.FieldByName('NeuPA').AsInteger,
                                       mInfo,
                                       srcPI.DataSet.FieldByName('PI').AsLargeInt,
                                       mUlfdNummern);


//              srcPA.DataSet.Edit;
//
//              if(mInfo.Count > 0)
//              then srcPA.DataSet.FieldByName('Info').AsString := mInfo.Text
//              else srcPA.DataSet['PA'] := srcPA.DataSet.FieldByName('NeuPA').AsInteger;
//
//              srcPA.DataSet.Post;
              srcPI.DataSet.Next;
            end;//while
          end;//if
        finally
          mUlfdNummern.Free;
        end;
      end
    );
  finally
    mInfo.Free;
  end;

  PApruefen();
end;

procedure TPA_InfoForm.btnStartClick(Sender: TObject);
var
  mVon,mBis: Int64;
begin
  btnStart.Enabled := False;
  try
    srcPA.DataSet := nil;
    srcProbenAnalyse.DataSet := nil;
    srcPI.DataSet := nil;
    TryStrToInt64(edVonPI.Text,mVon);
    TryStrToInt64(edBisPI.Text,mBis);

    fProbeManager.LadePIausLadis(mVon,
                                 mBis,
                                 chbClearGrid.Checked,
                                 false // Kein UpdateMode
                                 );

    srcPA.DataSet := fProbeManager.ProbeData.mtPa;
    srcPI.DataSet := fProbeManager.ProbeData.mtPI;
    srcProbenAnalyse.DataSet := fProbeManager.ProbeData.mtProbenAnalyse;
    srcPA.First;
    DoStatusBar;
  finally
    btnStart.Enabled := true;
  end;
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
  rloMemo.Caption := 'Info für PA ' + srcPA.DataSet.FieldByName('PA').AsString;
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


procedure TPA_InfoForm.PAndern1Click(Sender: TObject);
var
  mPiListe: TStringList;
  mUlfdNummern: TStringList;
  mInfo: TStringList;
  I: Integer;
  mPI64: Int64;
begin
  if not LadisJaNein(Format('PA %d mit PA %d ersetzen?',[srcPA.DataSet.FieldByName('PA').AsInteger,
                                                         srcPA.DataSet.FieldByName('NeuPA').AsInteger]))
  then exit;

  mPiListe:= TStringList.Create;
  mInfo := TStringList.Create();
  mUlfdNummern := TStringList.Create();
  try
    mPiListe.Sorted := true;
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    srcPI.DataSet.Filtered := false;
    srcPI.DataSet.Filter := Format('(PA = %d)',[srcPA.DataSet.FieldByName('PA').AsInteger]);
    srcPI.DataSet.Filtered := true;
    srcPI.DataSet.First;
    while not srcPI.DataSet.Eof
    do begin
      mInfo.Clear;
      mUlfdNummern.Clear;
      srcProbenAnalyse.DataSet.First;
      while not srcProbenAnalyse.DataSet.eof
      do begin
        mUlfdNummern.Add(srcProbenAnalyse.DataSet.FieldByName('Ulfd').AsString);
        srcProbenAnalyse.DataSet.Next;
      end;

      if fProbeManager.PAaendern( srcPA.DataSet.FieldByName('NeuPA').AsInteger,
                                  mInfo,
                                  srcPI.DataSet.FieldByName('PI').AsLargeInt,
                                  mUlfdNummern)
      then mPiListe.Add(srcPI.DataSet.FieldByName('PI').AsString)
      else begin
        srcPA.DataSet.Edit;
        srcPA.DataSet['Info'] := mInfo.Text;
        srcPA.DataSet.Post;
      end;

      srcPI.DataSet.Next;
    end;//while

    for I := 0 to mPiListe.Count - 1
    do begin
      TryStrToInt64(mPiListe[i],mPI64);
      if(mPI64 > 0)
      then fProbeManager.LadePIausLadis(mPI64,
                                        mPI64,
                                        false, // Grid-Daten nicht entfernen
                                        true // UpdateMode
                                        );

    end;//for
  finally
    mUlfdNummern.Free;
    mInfo.Free;
    srcPI.DataSet.Filtered := false;
  end;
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














