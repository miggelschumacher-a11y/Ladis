unit uFehlerForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent,
  JvPanel, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Data.DB, JvDataSource,
  Vcl.DBCtrls, JvDBControls, Vcl.StdCtrls, uFehler, Vcl.Menus, Typen, JvSplitter;

type
  TFehlerForm = class(TForm)
      JvPanel1: TJvPanel;
      grdFehler: TJvDBUltimGrid;
      JvPanel2: TJvPanel;
      JvPanel3: TJvPanel;
      DBMemo1: TDBMemo;
      JvDBNavigator1: TJvDBNavigator;
      srcFehler: TJvDataSource;
      popFehlerZeile: TPopupMenu;
      mnOeffnePB_PDF: TMenuItem;
      mnAllePbOk: TMenuItem;
      mnAlleNichtOk: TMenuItem;
      N1: TMenuItem;
      mnAlleNochmalPruefen: TMenuItem;
      ffnePI1: TMenuItem;
      N2: TMenuItem;
      mnExtra01: TMenuItem;
      mnOeffneAnalyse: TMenuItem;
      mnOeffneKunde: TMenuItem;
    JvSplitter1: TJvSplitter;
    procedure grdFehlerDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
    function grdFehlerCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
    procedure srcFehlerActiveChanged(Sender: TObject);
    procedure ffnePI1Click(Sender: TObject);
    procedure mnOeffneAnalyseClick(Sender: TObject);
    procedure mnOeffneKundeClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
      {{
      Interface-Zeiger, der im Konstruktor übergeben wird.
      Es wird keine Instanz erzeugt.
      }
      fpFehler: IFehler;
  protected
    procedure OnAfterShow(var Message: TMessage); message cOnAfterShow;
  public
    const
      popOeffnePB_PDF = 0;
      popOeffnePI = popOeffnePB_PDF + 1;
      popKunde = popOeffnePI + 1;
      popAnalyse = popKunde + 1;
      popTenner1 = popAnalyse + 1;
      popAlleOk = popTenner1      + 1;
      popAlleNichtOk = popAlleOk       + 1;
      popTenner2 = popAlleNichtOk  + 1;
      popAlleNochmal = popTenner2      + 1;
      popExtra01 = popAlleNochmal + 1;
    constructor Create(aOwner: TComponent; aFehler: IFehler); reintroduce;
    procedure SetAlleOk(aStatus: Boolean);
  end;


implementation


uses uDBGridExtras, Calls;
{
*************************************************************************************************************************************************************************************************************************************************** TFehlerForm ****************************************************************************************************************************************************************************************************************************************************
}
constructor TFehlerForm.Create(aOwner: TComponent; aFehler: IFehler);
begin
  inherited Create(aOwner);
  fpFehler := aFehler;
  fpFehler.Init(grdFehler);
  grdFehler.AlternateRowColor := Typen.cAlternateRowColor;
  srcFehler.Dataset := fpFehler.FehlerMemData.mtFehler;
end;

procedure TFehlerForm.ffnePI1Click(Sender: TObject);
begin
  if srcFehler.DataSet.IsEmpty
  then exit;

  PostMessage(Application.MainFormHandle,
              cOnShowProbe,
              srcFehler.DataSet.FieldByName('PI').AsLargeInt,
              srcFehler.DataSet.FieldByName('Ulfd').AsInteger);
end;

procedure TFehlerForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

function TFehlerForm.grdFehlerCheckIfBooleanField(Grid: TJvDBGrid; Field: TField; var StringForTrue, StringForFalse: string): Boolean;
begin
  result := false;
  if SameText(Field.FieldName, 'Ok')
  then begin
    result := true;
    StringForTrue := '1';
    StringForFalse := '0';
  end;
end;

procedure TFehlerForm.grdFehlerDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  TDBGridExtras.StaticDrawRow(grdFehler,Rect,Column.Field, Typen.cActiveRowBk,State,['Ok']);
end;

procedure TFehlerForm.mnOeffneAnalyseClick(Sender: TObject);
begin
  if srcFehler.DataSet.IsEmpty
  or (srcFehler.DataSet.FieldByName('AnalyseNr').AsInteger = 0)
  then exit;

  PostMessage( Application.MainFormHandle , cOnShowAnalyse, grdFehler.DataSource.DataSet.FieldByName('AnalyseNr').AsInteger , 0);
  Application.ProcessMessages;
end;

procedure TFehlerForm.mnOeffneKundeClick(Sender: TObject);
begin
  if srcFehler.DataSet.IsEmpty
  or (srcFehler.DataSet.FieldByName('KundeNr').AsInteger = 0)
  then exit;

  PostMessage(Application.MainFormHandle,
              cOnShowKunde,
              srcFehler.DataSet.FieldByName('KundeNr').AsInteger, 0);
end;

procedure TFehlerForm.OnAfterShow(var Message: TMessage);
begin
  if grdFehler.DataSource.DataSet.IsEmpty
  then LadisMessage('Alles in Ordnung');
end;

procedure TFehlerForm.SetAlleOk(aStatus: Boolean);
var
  mID : integer;
begin
  srcFehler.DataSet.DisableControls;
  try
    mID := srcFehler.DataSet.FieldByName('ID').AsInteger;
    srcFehler.DataSet.First;
    while not srcFehler.DataSet.Eof
    do begin
      srcFehler.DataSet.Edit;
      srcFehler.DataSet['OK'] := Integer(aStatus);
      srcFehler.DataSet.Post;
      srcFehler.DataSet.Next
    end;//while
    srcFehler.DataSet.Locate('ID',mID,[]);
  finally
    srcFehler.DataSet.EnableControls;
  end;
end;

procedure TFehlerForm.srcFehlerActiveChanged(Sender: TObject);
begin

end;


{$R *.dfm}

end.

