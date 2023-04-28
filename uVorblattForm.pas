unit uVorblattForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid,
  dVorblatt, Typen, Vcl.DBCtrls, JvDBControls, Vcl.StdCtrls, JvDBImage, JvBaseDlg, JvImageDlg, dAnalyseVorblatt;

type
  TVorblattForm = class;
  TAfterOkClick = reference to procedure(aDataset: TDataset; // VorblattStammDaten
                                         aVorblattForm: TVorblattForm
                                        );

  TVorblattForm = class(TForm)
    JvPanel1: TJvPanel;
    Panel1: TJvPanel;
    pnZurVerfuegung: TJvPanel;
    grdVorblatt: TJvDBUltimGrid;
    srcZurverfuegungVorblatt: TJvDataSource;
    navVorblatt: TJvDBNavigator;
    pnBottom: TJvPanel;
    btnOk: TButton;
    imgVorblatt: TJvDBImage;
    pnLeft: TJvPanel;
    Label28: TLabel;
    pnZugewiesen: TJvPanel;
    lbZugewiesen: TLabel;
    JvDBNavigator1: TJvDBNavigator;
    grdZugewiesen: TJvDBUltimGrid;
    srcZugewiesen: TJvDataSource;
    pnOkButton: TJvPanel;
    dlgOpen: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure grdVorblattDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormResize(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgVorblattGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
    procedure grdVorblattEditButtonClick(Sender: TObject);
    procedure srcZurverfuegungVorblattDataChange(Sender: TObject; Field: TField);
    procedure btnOkClick(Sender: TObject);
    procedure srcZurverfuegungVorblattRecordChanged(Sender: TObject);
    procedure grdZugewiesenDblClick(Sender: TObject);
  private
    fVorblattDB: TVorblattDB;
    fAnalyseID: Integer;
    fAnalyseVorblattID: Integer;
    fAfterOkClick: TAfterOkClick;
    fAnalyseVorblattDB: TAnalyseVorblattDB;
    fCallerHandle: Integer;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure OnVorblattAnalysenAuffrischen(var Msg : TMessage); message cOnVorblattAnalysenAuffrischen;
    procedure BeforePost(aDataset: TDataset);
    procedure AfterDelete(aDataset: TDataset);
    procedure OnNewRecord(aDataset: TDataset);
    procedure OnVorblaetterAuffrischen(var Message: TMessage); message cOnVorblaetterAuffrischen;
  public
    property AnalyseID: Integer read fAnalyseID write fAnalyseID;
    property AnalyseVorblattID: Integer read fAnalyseVorblattID write fAnalyseVorblattID;
    property CallerHandle: Integer read fCallerHandle write fCallerHandle;
    property AfterOkClick: TAfterOkClick read fAfterOkClick write fAfterOkClick;
  end;

implementation

{$R *.dfm}

uses uDBGridExtras, Sonstig, Vcl.Imaging.pngimage, uException, Calls, JclStrings, uVorblattManager;

{
************************************************************************************************************************************************************************************************************************************************** TVorblattForm ***************************************************************************************************************************************************************************************************************************************************
}
procedure TVorblattForm.AfterDelete(aDataset: TDataset);
begin
  MessageAllForms(cOnVorblaetterAuffrischen,
                 [Handle] // aExcludeForms -> Kein Auuffrischen der eigenen Instanz
                 );
end;

procedure TVorblattForm.BeforePost(aDataset: TDataset);
var
  mImg: TMemoryStream;
  mID : Integer;
  mReturnID : Integer;
  mVorblattDataChange: TDataChangeEvent;
begin
  if(srcZurverfuegungVorblatt.DataSet.FieldByName('Kategorie').Text = cVorblattKategorie[TVorblattKategorie.vbkOhne])
  then raise ELadisException.Create('Sie müssen eine Kategorie wählen!');

  mVorblattDataChange:= srcZurverfuegungVorblatt.OnDataChange;
  srcZurverfuegungVorblatt.OnDataChange := nil;

  mImg:= TMemoryStream.Create;
  try
    TBlobField(srcZurverfuegungVorblatt.DataSet.FieldByName('VorblattImg')).SaveToStream(mImg);

    if(srcZurverfuegungVorblatt.DataSet.State = dsInsert)
    then mID := 0
    else mID := srcZurverfuegungVorblatt.DataSet.FieldByName('ID').AsInteger;

    mReturnID := fVorblattDB.IU_Vorblatt(srcZurverfuegungVorblatt.DataSet.FieldByName('Name').AsString,
                                         mImg,
                                         TVorblattDB.StaticStrToKategorie(srcZurverfuegungVorblatt.DataSet.FieldByName('Kategorie').Text),
                                         mID
                                    );

    aDataset.Cancel;
    PostMessage(Handle, cOnAfterShow, 0,0);
    Application.ProcessMessages;
    aDataset.Locate('ID', mReturnID, []);
    MessageAllForms(cOnVorblaetterAuffrischen,
                    [Handle] // aExcludeForms -> Kein Auuffrischen der eigenen Instanz
                    );

    raise EStill.Create;
  finally
    mImg.Free;
    srcZurverfuegungVorblatt.OnDataChange := mVorblattDataChange;
  end;
end;

procedure TVorblattForm.btnOkClick(Sender: TObject);
begin
  if Assigned(AfterOkClick)
  then AfterOkClick(srcZurverfuegungVorblatt.DataSet,self)
  else Close;
end;

procedure TVorblattForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TVorblattForm.FormCreate(Sender: TObject);
begin
  fAnalyseVorblattDB := TAnalyseVorblattDB.Create(self);
  fVorblattDB:= TVorblattDB.Create(self);
  grdVorblatt.AlternateRowColor := Typen.cAlternateRowColor;
  grdZugewiesen.AlternateRowColor := Typen.cAlternateRowColor;
  dlgOpen.InitialDir := IncludeTrailingBackslash(NormDirVz)+'Vorblätter';
end;

procedure TVorblattForm.FormResize(Sender: TObject);
begin
  pnOkButton.Width := pnZurVerfuegung.Width;
  btnOk.Left := pnOkButton.Left + pnOkButton.Width div 2 - btnOk.Width div 2; // middle
end;

procedure TVorblattForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TVorblattForm.grdVorblattDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdVorblatt,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
end;

procedure TVorblattForm.grdVorblattEditButtonClick(Sender: TObject);
var
  s,s1 : string;
  mImg: TMemoryStream;
begin
  if dlgOpen.Execute(Handle)
  then begin
    s := ExtractFileName(dlgOpen.FileName);
    s1 := ExtractFileExt(dlgOpen.FileName);
    StrReplace(s, '.' + s1, '');

    if(srcZurverfuegungVorblatt.DataSet.FieldByName('ID').AsInteger = 0)
    then srcZurverfuegungVorblatt.DataSet.Insert
    else srcZurverfuegungVorblatt.DataSet.Edit;

    srcZurverfuegungVorblatt.DataSet['Name'] := s;
    mImg:= TMemoryStream.Create;
    try
      TBlobField(srcZurverfuegungVorblatt.DataSet.FieldByName('VorblattImg')).LoadFromFile(dlgOpen.FileName);
    finally
      mImg.Free;
    end;
  end;//if
end;

procedure TVorblattForm.grdZugewiesenDblClick(Sender: TObject);
begin
  if (not srcZugewiesen.DataSet.IsEmpty)
  then PostMessage(Application.MainFormHandle,
                   cOnShowAnalyse,
                   srcZugewiesen.Dataset.FieldByName('AnalyseNr').AsInteger,
                   0);
end;

procedure TVorblattForm.imgVorblattGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
begin
  GraphicClass := TPngImage;
end;

procedure TVorblattForm.OnAftershow(var Msg : TMessage);
var
  I: Integer;
  s,s1: string;
  mImg: TMemoryStream;
begin
  if CheckZugriffT(283)
  then begin
    navVorblatt.VisibleButtons := navVorblatt.VisibleButtons + [nbInsert];
    navVorblatt.VisibleButtons := navVorblatt.VisibleButtons + [nbDelete];
    grdVorblatt.Options := grdVorblatt.Options + [dgEditing] - [dgRowSelect]
  end
  else begin
    navVorblatt.VisibleButtons := navVorblatt.VisibleButtons - [nbInsert];
    navVorblatt.VisibleButtons := navVorblatt.VisibleButtons - [nbDelete];
    grdVorblatt.Options := grdVorblatt.Options - [dgEditing] + [dgRowSelect]
  end;

  fVorblattDB.LadeVorblaetter(//TAfterLoadVorblatt
                              procedure(aDataset: TDataset)
                              begin
                                srcZurverfuegungVorblatt.DataSet := aDataset;
                                srcZurverfuegungVorblatt.DataSet.BeforePost := BeforePost;
                                srcZurverfuegungVorblatt.DataSet.OnNewRecord := OnNewRecord;
                                srcZurverfuegungVorblatt.DataSet.AfterDelete := AfterDelete;
                              end
                              );

  for I := 0 to grdVorblatt.Columns.Count-1
  do begin
    if (grdVorblatt.Columns[i].FieldName = 'Kategorie')
    then begin
      TVorblattDB.StaticFuelleKategorieListe(grdVorblatt.Columns[i].PickList);
      break;
    end;
  end;//for



//  if srcVorblatt.DataSet.IsEmpty
//  then begin
//    mImg:= TMemoryStream.Create;
//    try
//      for I := 1 to 5
//      do begin
//        s1 := 'Vorblatt-0' + IntToStr(i);
//        s := IncludeTrailingBackslash(NormDirVz)+'Vorblätter\Vorblatt-0' + IntToStr(i) + '.png';
//        mImg.LoadFromFile(s);
//        fVorblattDB.IU_Vorblatt(s1,mImg);
//        mImg.Clear;
//      end;//for
//    finally
//      mImg.Free;
//    end;
//  end;//if
end;

procedure TVorblattForm.OnNewRecord(aDataset: TDataset);
begin
  srcZurverfuegungVorblatt.DataSet['Kategorie'] := Integer(TVorblattKategorie.vbkOhne);
end;

procedure TVorblattForm.OnVorblaetterAuffrischen(var Message: TMessage);
var
  mVorblattDataChange: TDataChangeEvent;
begin
  mVorblattDataChange:= srcZurverfuegungVorblatt.OnDataChange;
  srcZurverfuegungVorblatt.OnDataChange := nil;

  fVorblattDB.LadeVorblaetter(//TAfterLoadVorblatt
                              procedure(aDataset: TDataset)
                              begin
                                srcZurverfuegungVorblatt.DataSet := aDataset;
                                srcZurverfuegungVorblatt.DataSet.BeforePost := BeforePost;
                                srcZurverfuegungVorblatt.DataSet.OnNewRecord := OnNewRecord;
                              end
                              );

  srcZurverfuegungVorblatt.OnDataChange := mVorblattDataChange;
end;

procedure TVorblattForm.OnVorblattAnalysenAuffrischen(var Msg : TMessage);
var
  mVorblattID: Integer;
  mZurverfuegungVorblattID: integer;
  mVorblattDataChange: TDataChangeEvent;
begin
  mVorblattDataChange := srcZurverfuegungVorblatt.OnDataChange;
  srcZurverfuegungVorblatt.OnDataChange := nil;

  if Assigned(srcZugewiesen.DataSet)
  then mVorblattID:= srcZugewiesen.Dataset.FieldByName('VorblattID').AsInteger
  else mVorblattID:= 0;

  mZurverfuegungVorblattID:= srcZurverfuegungVorblatt.Dataset.FieldByName('ID').AsInteger;

  fAnalyseVorblattDB.LadePerVorblattID(srcZurverfuegungVorblatt.Dataset.FieldByName('ID').AsInteger,
                                       // aAfterLoad
                                       procedure(aDataset: TDataset)
                                       begin
                                         srcZugewiesen.DataSet := aDataset;
                                       end
                                       );

  srcZurverfuegungVorblatt.Dataset.Locate('ID', mZurverfuegungVorblattID,[]);
  srcZugewiesen.Dataset.Locate('VorblattID', mVorblattID,[]);

  srcZurverfuegungVorblatt.OnDataChange := mVorblattDataChange;
end;

procedure TVorblattForm.srcZurverfuegungVorblattDataChange(Sender: TObject; Field: TField);
begin
  lbZugewiesen.Caption := Format('Zugewiesene Analysen für Vorblatt "%s"',[srcZurverfuegungVorblatt.DataSet.FieldByName('Name').AsString]);
  imgVorblatt.Visible := not TBlobField(srcZurverfuegungVorblatt.DataSet.FieldByName('VorblattImg')).IsNull;

  if(not (srcZurverfuegungVorblatt.DataSet.State in [dsInsert,dsEdit]))
  then PostMessage(Handle,cOnVorblattAnalysenAuffrischen,0,0);
end;

procedure TVorblattForm.srcZurverfuegungVorblattRecordChanged(Sender: TObject);
begin
//srcZurverfuegungVorblatt.DataSet
  fAnalyseVorblattDB.LadePerVorblattID(srcZurverfuegungVorblatt.Dataset.FieldByName('ID').AsInteger,
                                       // aAfterLoad
                                       procedure(aDataset: TDataset)
                                       begin
                                         srcZugewiesen.DataSet := aDataset;
                                       end
                                       );
end;


end.
















