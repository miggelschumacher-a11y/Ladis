unit uKundeBrow;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  Vcl.ExtCtrls, Data.DB, Vcl.StdCtrls, uKundeDB, Typen, JvExStdCtrls, JvEdit, JvMemoryDataset;

type
  TKundenBrow = class(TForm)
    btnAuswaehlen: TButton;
    edSuchKunde: TJvEdit;
    grdKunde: TJvDBGrid;
    JvDBNavigator1: TJvDBNavigator;
    Label1: TLabel;
    mtKundenMessageData: TJvMemoryData;
    mtKundenMessageDataFirma: TStringField;
    mtKundenMessageDataNummer: TIntegerField;
    Panel1: TPanel;
    Panel2: TPanel;
    srcKunde: TDataSource;
    procedure btnAuswaehlenClick(Sender: TObject);
    procedure edSuchKundeChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    fKundeDB: TKundeDB;
    fMsgWin: THandle;
    procedure FuellKundeMessageData;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    constructor Create(aOwner: TComponent; aMultiSelect: Boolean); reintroduce;
    destructor Destroy; override;
    class procedure StaticBrowse(aMessageWin: THandle; aMultiSelect: Boolean); static;
    property MsgWin: THandle read fMsgWin write fMsgWin;
  end;

implementation

{$R *.dfm}



uses Funktion, uBasisKunde;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TKundenBrow **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TKundenBrow.Create(aOwner: TComponent; aMultiSelect: Boolean);
begin
  inherited Create(aOwner);
  if (Main.prpDevMode) then
    fKundeDB := TKundeDB.Create(Main.prpConnectionString02)
  else
    fKundeDB := TKundeDB.Create(Main.prpConnectionString01);

  mtKundenMessageData.Open;

  if aMultiSelect then
    grdKunde.Options := grdKunde.Options + [dgMultiSelect]
  else
    grdKunde.Options := grdKunde.Options - [dgMultiSelect];
end;

destructor TKundenBrow.Destroy;
begin
  FreeAndNil(fKundeDB);
  inherited Destroy;
end;

procedure TKundenBrow.btnAuswaehlenClick(Sender: TObject);
var
  i : integer;
begin
  mtKundenMessageData.EmptyTable;
  if (grdKunde.SelectedRows.Count = 0)then
    FuellKundeMessageData
  else begin
    for i := 0 to grdKunde.SelectedRows.Count-1 do begin
      grdKunde.DataSource.DataSet.GotoBookmark(grdKunde.SelectedRows.Items[i]);
      FuellKundeMessageData;
    end; // for
  end;

  if SendNotifyMessage(MsgWin, cOnKundeSelected, Integer(mtKundenMessageData), 0) then
    Close;
end;

procedure TKundenBrow.edSuchKundeChange(Sender: TObject);
begin
  if not Assigned(srcKunde.Dataset)
  or not srcKunde.Dataset.Active then
    exit;

  srcKunde.DataSet.Filtered := false;
  srcKunde.DataSet.Filter := 'Firma like ' +  QuotedStr('*' + Trim(edSuchKunde.Text) + '*');
  srcKunde.DataSet.Filtered := Trim(edSuchKunde.Text) <> '';
end;

procedure TKundenBrow.FormShow(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterShow, 0,0);
end;

procedure TKundenBrow.FuellKundeMessageData;
begin
  mtKundenMessageData.Insert();
  mtKundenMessageData['Nummer'] := grdKunde.DataSource.DataSet.FieldByName('Nummer').AsInteger;
  mtKundenMessageData['Firma'] := grdKunde.DataSource.DataSet.FieldByName('Firma').AsString;
  mtKundenMessageData.Post;
end;

procedure TKundenBrow.OnAftershow(var Msg : TMessage);
begin
  Application.ProcessMessages;
  fKundeDB.LadeKunde(TKundeOrderedBy.kobNummer, srcKunde);
end;

class procedure TKundenBrow.StaticBrowse(aMessageWin: THandle; aMultiSelect: Boolean);
var
  mKundenBrow : TKundenBrow;
begin
  mKundenBrow := TKundenBrow.Create(nil, aMultiSelect);
  try
    mKundenBrow.MsgWin := aMessageWin;
    mKundenBrow.ShowModal;
  finally
    mKundenBrow.Free;
  end;
end;



end.
