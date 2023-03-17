unit uVorblattForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid,
  dVorblatt, Typen, Vcl.DBCtrls, JvDBControls, Vcl.StdCtrls, JvDBImage, JvBaseDlg, JvImageDlg;

type
  TAfterOkClick = reference to procedure(aDataset: TDataset {VorblattStammDaten});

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
    JvDBUltimGrid1: TJvDBUltimGrid;
    srcZugewiesen: TJvDataSource;
    pnOkButton: TJvPanel;
    dlgOpen: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure grdVorblattDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormResize(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgVorblattGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
    procedure srcZurverfuegungVorblattStateChange(Sender: TObject);
    procedure grdVorblattEditButtonClick(Sender: TObject);
    procedure srcZurverfuegungVorblattDataChange(Sender: TObject; Field: TField);
    procedure btnOkClick(Sender: TObject);
  private
    fVorblattDB: TVorblattDB;
    fAnalyseID: Integer;
    fAnalyseVorblattID: Integer;
    fAfterOkClick: TAfterOkClick;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure BeforePost(aDataset: TDataset);
    procedure OnNewRecord(aDataset: TDataset);
    procedure OnAnalyseVorblattChanged(var Msg : TMessage); message cOnAnalyseVorblattChanged;
  public
    property AnalyseID: Integer read fAnalyseID write fAnalyseID;
    property AnalyseVorblattID: Integer read fAnalyseVorblattID write fAnalyseVorblattID;
    property AfterOkClick: TAfterOkClick read fAfterOkClick write fAfterOkClick;
  end;

implementation

{$R *.dfm}

uses uDBGridExtras, Sonstig, Vcl.Imaging.pngimage, uException, Calls, JclStrings, uVorblattManager;

{
************************************************************************************************************************************************************************************************************************************************** TVorblattForm ***************************************************************************************************************************************************************************************************************************************************
}
procedure TVorblattForm.BeforePost(aDataset: TDataset);
var
  mImg: TMemoryStream;
  mID : Integer;
  mReturnID : Integer;
begin
  if(srcZurverfuegungVorblatt.DataSet.FieldByName('Kategorie').Text = cVorblattKategorie[TVorblattKategorie.vbkOhne])
  then raise ELadisException.Create('Sie müssen eine Kategorie wählen!');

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
    raise EStill.Create;
  finally
    mImg.Free;
  end;
end;

procedure TVorblattForm.btnOkClick(Sender: TObject);
begin
  if(AnalyseID > 0)
  then begin
    TVorblattManager.StaticIU_AnalyseVorblatt(AnalyseID,
                                              srcZurverfuegungVorblatt.DataSet.FieldByName('ID').AsInteger,
                                              AnalyseVorblattID
                                              );

    if Assigned(AfterOkClick)
    then AfterOkClick(srcZurverfuegungVorblatt.DataSet);
  end;//if
end;

procedure TVorblattForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TVorblattForm.FormCreate(Sender: TObject);
begin
  fVorblattDB:= TVorblattDB.Create(self);
  grdVorblatt.AlternateRowColor := Typen.cAlternateRowColor;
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

procedure TVorblattForm.OnAnalyseVorblattChanged(var Msg: TMessage);
begin
 { TODO : TVorblattForm.OnAnalyseVorblattChanged(var Msg: TMessage); }
end;

procedure TVorblattForm.OnNewRecord(aDataset: TDataset);
begin
  srcZurverfuegungVorblatt.DataSet['Kategorie'] := Integer(TVorblattKategorie.vbkOhne);
end;

procedure TVorblattForm.srcZurverfuegungVorblattDataChange(Sender: TObject; Field: TField);
begin
  imgVorblatt.Visible := not TBlobField(srcZurverfuegungVorblatt.DataSet.FieldByName('VorblattImg')).IsNull;
end;

procedure TVorblattForm.srcZurverfuegungVorblattStateChange(Sender: TObject);
begin
{ TODO :  (srcVorblatt.State = TDataSetState.dsInsert) }
//  if (srcVorblatt.State = TDataSetState.dsInsert)
//  then raise EStill.Create;
end;

end.








