unit uA_VersionTextForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uA_VersionManager, Vcl.Buttons, Vcl.DBCtrls, JvDBControls, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource,
  Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Typen, JvSplit, JvExStdCtrls, JvEdit;

type
  TA_VersionTextForm = class(TForm)
    JvPanel1: TJvPanel;
    JvDBNavigator1: TJvDBNavigator;
    srcA_VersionText: TJvDataSource;
    JvPanel2: TJvPanel;
    grdA_VersionText: TJvDBGrid;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    JvPanel5: TJvPanel;
    DBMemo1: TDBMemo;
    DBMemo2: TDBMemo;
    Label2: TLabel;
    Label3: TLabel;
    JvxSplitter1: TJvxSplitter;
    JvPanel6: TJvPanel;
    Label1: TLabel;
    edNummer: TJvEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure edNummerChange(Sender: TObject);
  private
    fA_VersionManager: TA_VersionManager;
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
    procedure OnA_VersionTextAfterPost (var Msg: TMessage); message cA_VersionTextAfterPost;
  public
    property A_VersionManager: TA_VersionManager read fA_VersionManager write fA_VersionManager;
  end;

implementation

{$R *.dfm}

{ TA_VersionTextForm }

procedure TA_VersionTextForm.edNummerChange(Sender: TObject);
begin
  srcA_VersionText.DataSet.Filtered := false;
  srcA_VersionText.DataSet.Filter := 'Nummer = ' + Trim(edNummer.Text);
  srcA_VersionText.DataSet.Filtered := Trim(edNummer.Text) <> '';
end;

procedure TA_VersionTextForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TA_VersionTextForm.FormCreate(Sender: TObject);
begin
  fA_VersionManager:= TA_VersionManager.Create;
end;

procedure TA_VersionTextForm.FormDestroy(Sender: TObject);
begin
  fA_VersionManager.Free;
end;

procedure TA_VersionTextForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TA_VersionTextForm.OnAftershow(var Msg: TMessage);
begin
  fA_VersionManager.LadeA_VersionTextAll;
  fA_VersionManager.A_VersionData.MsgWin := Handle;
  srcA_VersionText.DataSet := fA_VersionManager.A_VersionData.cdsA_VersionText;
end;

procedure TA_VersionTextForm.OnA_VersionTextAfterPost(var Msg: TMessage);
var
  mOrgAfterPost: TDataSetNotifyEvent;
begin
  if(srcA_VersionText.Dataset.FieldByName('ID').AsInteger > 0)
  then exit;

  fA_VersionManager.LadeA_VersionTextAll;
  fA_VersionManager.A_VersionData.qrA_VersionText.Locate('Nummer',Msg.WParam,[]);
  mOrgAfterPost := srcA_VersionText.DataSet.AfterPost;
  srcA_VersionText.DataSet.AfterPost := nil;
  srcA_VersionText.DataSet.DisableControls;
  srcA_VersionText.DataSet.Locate('Nummer',Msg.WParam,[]);
  srcA_VersionText.DataSet.Edit;
  srcA_VersionText.Dataset['ID'] := fA_VersionManager.A_VersionData.qrA_VersionText.FieldByName('ID').AsInteger;
  srcA_VersionText.Dataset['FK_Textbaustein'] := fA_VersionManager.A_VersionData.qrA_VersionText.FieldByName('FK_Textbaustein').AsInteger;
  srcA_VersionText.DataSet.Post;
  srcA_VersionText.DataSet.EnableControls;
  srcA_VersionText.DataSet.AfterPost := mOrgAfterPost;
end;

end.
