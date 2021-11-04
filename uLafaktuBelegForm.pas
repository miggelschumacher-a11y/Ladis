unit uLafaktuBelegForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, Typen,
  JvExtComponent, JvPanel, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids,
  JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.ComCtrls, JvExComCtrls, JvComCtrls,
  uLafaktuExportManager;

type
  TLafaktuBelegForm = class(TForm)
    srcKopf: TJvDataSource;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel4: TJvPanel;
    JvTabControl1: TJvTabControl;
    grdKopf: TJvDBUltimGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    fLafaktuExportManager: TLafaktuExportManager;
    procedure OnAftershow(var Msg : TMessage);
    procedure OnLafaktuLoading(var Msg : TMessage);
    procedure WndProc(var msg : TMessage);override;
  public
    property LafaktuExportManager: TLafaktuExportManager read fLafaktuExportManager write fLafaktuExportManager;
  end;

implementation

uses uLafaktuMemData, Funktion, DateUtils, Calls;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************ TLafaktuBelegForm *************************************************************************************************************************************************************************************************************************************************
}
procedure TLafaktuBelegForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TLafaktuBelegForm.FormCreate(Sender: TObject);
var
  mJahr : integer;
begin
  mJahr := YearOf(now);
  fLafaktuExportManager := TLafaktuExportManager.Create(Main.CurrentConString,mJahr, mJahr, true);
  fLafaktuExportManager.MsgWin := Handle;
  srcKopf.DataSet := fLafaktuExportManager.MemDataKopf;
  grdKopf.SortedField := 'RechungNummer';
end;

procedure TLafaktuBelegForm.FormDestroy(Sender: TObject);
begin
  fLafaktuExportManager.Free;
end;

procedure TLafaktuBelegForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAftershow, 0, 0);
end;

procedure TLafaktuBelegForm.OnAftershow(var Msg : TMessage);
begin
  fLafaktuExportManager.DoMemData(true); // true => ClearBrowData
end;

procedure TLafaktuBelegForm.OnLafaktuLoading(var Msg : TMessage);
begin
  if InSendMessage
  then ReplyMessage(1);

  if LadisJaNein(['Faktur-Daten werden geladen!',
                 '',
                 'Aktion abbrechen?'])
  then fLafaktuExportManager.DoAbbruch(nil);
end;

procedure TLafaktuBelegForm.WndProc(var msg : TMessage);
begin
  case msg.Msg of
    cOnAfterShow : OnAfterShow(msg);
    cOnLafaktuLoading: OnLafaktuLoading(msg);
  end;

  inherited;
end;

end.







