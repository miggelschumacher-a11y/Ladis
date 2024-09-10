unit uTextbausteinForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.StdCtrls,
  Vcl.DBCtrls, uTextbausteinData, Typen, JvDBControls, Vcl.ComCtrls, JvExComCtrls, JvComCtrls;

type
  TTextbausteinForm = class(TForm)
    JvPanel1: TJvPanel;
    pnErgebnis: TJvPanel;
    pnTop: TJvPanel;
    JvPanel2: TJvPanel;
    grdText: TJvDBUltimGrid;
    JvPanel3: TJvPanel;
    srcText: TJvDataSource;
    mmInhaltDE: TDBMemo;
    srcTextMemo: TJvDataSource;
    JvDBNavigator1: TJvDBNavigator;
    JvPageControl1: TJvPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    mmInhaltEN: TDBMemo;
    Label1: TLabel;
    pnTextTop: TJvPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure JvTabControl1Change(Sender: TObject);
  private
    fTextbausteinData: TTextbausteinData;
  protected
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    property TextbausteinData: TTextbausteinData read fTextbausteinData;
  end;


implementation

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************ TTextbausteinForm *************************************************************************************************************************************************************************************************************************************************
}
procedure TTextbausteinForm.FormCreate(Sender: TObject);
begin
  fTextbausteinData:= TTextbausteinData.Create(self);
  srcText.DataSet := fTextbausteinData.qrTextbaustein;
  grdText.AlternateRowColor := cAlternateRowColor;
end;

procedure TTextbausteinForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TTextbausteinForm.JvTabControl1Change(Sender: TObject);
begin
  if(JvTabControl1.TabIndex = 0)
  then mmInhalt.DataField := 'InhaltDE'
  else mmInhalt.DataField := 'InhaltEN';
end;

procedure TTextbausteinForm.OnAftershow(var Msg : TMessage);
begin
  fTextbausteinData.LadeAlleTexte(true (* Lade Memos*));
end;

end.
