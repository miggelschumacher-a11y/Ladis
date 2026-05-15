unit uA_VersionTextForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uA_VersionManager, Vcl.Buttons, Vcl.DBCtrls, JvDBControls, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource,
  Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, Typen, JvSplit;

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
    Label1: TLabel;
    JvxSplitter1: TJvxSplitter;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fA_VersionManager: TA_VersionManager;
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
  public
    property A_VersionManager: TA_VersionManager read fA_VersionManager write fA_VersionManager;
  end;

implementation

{$R *.dfm}

{ TA_VersionTextForm }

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
  srcA_VersionText.DataSet := fA_VersionManager.A_VersionData.cdsA_VersionText;
//  srcA_VersionText.DataSet := fA_VersionManager.A_VersionData.qrA_VersionText;
end;

end.
