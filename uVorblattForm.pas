unit uVorblattForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid,
  dVorblatt, Typen, Vcl.DBCtrls, JvDBControls, Vcl.StdCtrls, JvDBImage;

type
  TVorblattForm = class(TForm)
    JvPanel1: TJvPanel;
    pnTop: TJvPanel;
    JvPanel2: TJvPanel;
    grdVorblatt: TJvDBUltimGrid;
    srcVorblatt: TJvDataSource;
    JvDBNavigator1: TJvDBNavigator;
    JvPanel3: TJvPanel;
    pnBottom: TJvPanel;
    btnOk: TButton;
    JvDBImage1: TJvDBImage;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure grdVorblattDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure FormResize(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure JvDBImage1GetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
    procedure srcVorblattStateChange(Sender: TObject);
  private
    fVorblattDB: TVorblattDB;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    class procedure StaticShow; static;
  end;

implementation

{$R *.dfm}

uses uDBGridExtras, Sonstig, Vcl.Imaging.pngimage, uException;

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

procedure TVorblattForm.JvDBImage1GetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
begin
  GraphicClass := TPngImage;
end;

procedure TVorblattForm.OnAftershow(var Msg : TMessage);
var
  I: Integer;
  s,s1: string;
  mImg: TMemoryStream;
begin
  fVorblattDB.LadeVorblaetter(//TAfterLoadVorblatt
                              procedure(aDataset: TDataset)
                              begin
                                srcVorblatt.DataSet := aDataset;
                              end
                              );

  if srcVorblatt.DataSet.IsEmpty
  then begin
    mImg:= TMemoryStream.Create;
    try
      for I := 1 to 5
      do begin
        s1 := 'Vorblatt-0' + IntToStr(i);
        s := IncludeTrailingBackslash(NormDirVz)+'Vorblätter\Vorblatt-0' + IntToStr(i) + '.png';
        mImg.LoadFromFile(s);
        fVorblattDB.IU_Vorblatt(s1,mImg);
        mImg.Clear;
      end;//for
    finally
      mImg.Free;
    end;
  end;//if
end;

procedure TVorblattForm.srcVorblattStateChange(Sender: TObject);
begin
  if (srcVorblatt.State = TDataSetState.dsInsert)
  then raise EStill.Create;
end;

class procedure TVorblattForm.StaticShow;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount - 1
  do begin
    if (Screen.Forms[i] is TVorblattForm)
    then begin
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      Screen.Forms[i].BringToFront;
      exit;
    end;//if
  end;

  TVorblattForm.Create(nil).Show;
end;

end.




