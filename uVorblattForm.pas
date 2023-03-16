unit uVorblattForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid,
  dVorblatt, Typen, Vcl.DBCtrls, JvDBControls, Vcl.StdCtrls, JvDBImage;

type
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
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure grdVorblattDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormResize(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgVorblattGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
    procedure srcZurverfuegungVorblattStateChange(Sender: TObject);
  private
    fVorblattDB: TVorblattDB;
    fAnalyseID: Integer;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    property AnalyseID: Integer read fAnalyseID write fAnalyseID;
  end;

implementation

{$R *.dfm}

uses uDBGridExtras, Sonstig, Vcl.Imaging.pngimage, uException, Calls;

{
************************************************************************************************************************************************************************************************************************************************** TVorblattForm ***************************************************************************************************************************************************************************************************************************************************
}
procedure TVorblattForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TVorblattForm.FormCreate(Sender: TObject);
begin
  fVorblattDB:= TVorblattDB.Create(self);
  grdVorblatt.AlternateRowColor := Typen.cAlternateRowColor;
end;

procedure TVorblattForm.FormResize(Sender: TObject);
begin
  btnOk.Left := pnBottom.Left + pnBottom.Width div 2 - btnOk.Width div 2; // middle
end;

procedure TVorblattForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TVorblattForm.grdVorblattDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdVorblatt,Rect,Column.Field, Typen.cActiveRowBk,State,[]);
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
  then navVorblatt.VisibleButtons := navVorblatt.VisibleButtons + [nbInsert]
  else navVorblatt.VisibleButtons := navVorblatt.VisibleButtons - [nbInsert];

  fVorblattDB.LadeVorblaetter(//TAfterLoadVorblatt
                              procedure(aDataset: TDataset)
                              begin
                                srcVorblatt.DataSet := aDataset;
                              end
                              );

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

procedure TVorblattForm.srcZurverfuegungVorblattStateChange(Sender: TObject);
begin
  if (srcVorblatt.State = TDataSetState.dsInsert)
  then raise EStill.Create;
end;

end.






