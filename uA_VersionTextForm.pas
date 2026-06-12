unit uA_VersionTextForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uA_VersionManager, Vcl.Buttons, Vcl.DBCtrls, JvDBControls, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource,
  Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Typen, JvSplit, JvExStdCtrls, JvEdit, Vcl.WinXCtrls, JvExButtons, JvBitBtn;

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
    btnSelect: TJvBitBtn;
    pnSelect: TRelativePanel;
    JvPanel7: TJvPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure edNummerChange(Sender: TObject);
    procedure srcA_VersionTextDataSetScrolled(Sender: TObject);
    procedure btnSelectClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    fA_VersionManager: TA_VersionManager;
    fSelectHandle: THandle;
    fSelectPanelVisible: Boolean;
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
    procedure OnA_VersionTextAfterPost (var Msg: TMessage); message cA_VersionTextAfterPost;
  public
    property A_VersionManager: TA_VersionManager read fA_VersionManager write fA_VersionManager;
    property SelectHandle: THandle read fSelectHandle write fSelectHandle;
    property SelectPanelVisible: Boolean read fSelectPanelVisible write fSelectPanelVisible;
  end;

implementation

{$R *.dfm}

{ TA_VersionTextForm }

procedure TA_VersionTextForm.btnSelectClick(Sender: TObject);
begin
  PostMessage(SelectHandle,
              cA_SelectVersionText,
              srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger,
              0);
end;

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

procedure TA_VersionTextForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if srcA_VersionText.DataSet.State in [dsInsert,dsEdit]
  then begin
    case MessageDlg('Änderungen verwerfen?',TMsgDlgType.mtConfirmation,[mbNo,mbYes,mbCancel],0, mbNo) of
      mrNo: srcA_VersionText.DataSet.Post;
      mrYes: srcA_VersionText.DataSet.Cancel;
      else CanClose := false;
    end;//case
  end;//if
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

procedure TA_VersionTextForm.srcA_VersionTextDataSetScrolled(Sender: TObject);
begin
  btnSelect.Caption := Format('Text %d auswählen',[srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger]);
  btnSelect.Enabled := SelectPanelVisible and (srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger > 0);
  pnSelect.Visible := SelectPanelVisible and not srcA_VersionText.DataSet.IsEmpty;
end;

end.
