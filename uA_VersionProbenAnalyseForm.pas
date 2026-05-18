unit uA_VersionProbenAnalyseForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, JvSplitter, Vcl.StdCtrls, Vcl.DBCtrls, JvSplit, JvExStdCtrls, JvEdit,
  uProbeManager, Typen;

type
  TA_VersionProbenAnalyseForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    srcA_VersionProbenAnalyse: TJvDataSource;
    DBMemo1: TDBMemo;
    DBMemo2: TDBMemo;
    JvPanel4: TJvPanel;
    JvPanel5: TJvPanel;
    JvxSplitter1: TJvxSplitter;
    Label3: TLabel;
    Label1: TLabel;
    Label2: TLabel;
    Button1: TButton;
    edAuswahl: TJvEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure edAuswahlExit(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fProbeManager: TProbeManager;
    fA_VersionNummer: Integer;
    fUlfd: integer;
    fPI: string;
    fProbe4Handle: THandle;
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
  public
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property A_VersionNummer: Integer read fA_VersionNummer write fA_VersionNummer;
    property PI: string read fPI write fPI;
    property Ulfd: integer read fUlfd write fUlfd;
    property Probe4Handle: THandle read fProbe4Handle write fProbe4Handle;
  end;

implementation

{$R *.dfm}

{ TA_VersionProbenAnalyseForm }

uses
  uA_VersionTextForm;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TA_VersionProbenAnalyseForm ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TA_VersionProbenAnalyseForm.Button1Click(Sender: TObject);
var
  mA_VersionTextForm: TA_VersionTextForm;
begin
  mA_VersionTextForm:= TA_VersionTextForm.Create(self);
  try
    mA_VersionTextForm.SelectPanelVisible := true;

    if (mA_VersionTextForm.ShowModal = mrOk)
    then ;
  finally
    mA_VersionTextForm.Free;
  end;
end;

procedure TA_VersionProbenAnalyseForm.edAuswahlExit(Sender: TObject);
var
  mNummer: Integer;
begin
  if not TryStrToInt(edAuswahl.Text, mNummer)
  then exit;

  fProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(mNummer);
end;

procedure TA_VersionProbenAnalyseForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TA_VersionProbenAnalyseForm.FormCreate(Sender: TObject);
begin
  fProbeManager := TProbeManager.Create();
end;

procedure TA_VersionProbenAnalyseForm.FormDestroy(Sender: TObject);
begin
  fProbeManager.Free;
end;

procedure TA_VersionProbenAnalyseForm.OnAftershow(var Msg: TMessage);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

end.
