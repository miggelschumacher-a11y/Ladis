unit uA_VersionProbenAnalyseForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, JvSplitter, Vcl.StdCtrls, Vcl.DBCtrls, JvSplit, JvExStdCtrls, JvEdit,
  uProbeManager, Typen, JvCheckBox, Vcl.WinXCtrls;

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
    chkFreitext: TJvCheckBox;
    RelativePanel1: TRelativePanel;
    JvPanel6: TJvPanel;
    btnSpeichern: TButton;
    btnVerwerfen: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure edAuswahlExit(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure btnSpeichernClick(Sender: TObject);
    procedure btnVerwerfenClick(Sender: TObject);
    procedure srcA_VersionProbenAnalyseStateChange(Sender: TObject);
  private
    fProbeManager: TProbeManager;
    fA_VersionNummer: Integer;
    fUlfd: integer;
    fPI: string;
    fProbe4Handle: THandle;
    fKorrekturNr: integer;
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
  public
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property A_VersionNummer: Integer read fA_VersionNummer write fA_VersionNummer;
    property PI: string read fPI write fPI;
    property Ulfd: integer read fUlfd write fUlfd;
    property KorrekturNr : integer read fKorrekturNr write fKorrekturNr;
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
procedure TA_VersionProbenAnalyseForm.btnSpeichernClick(Sender: TObject);
begin
  if(srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Post;
end;

procedure TA_VersionProbenAnalyseForm.Button1Click(Sender: TObject);
var
  mA_VersionTextForm: TA_VersionTextForm;
begin
  mA_VersionTextForm:= TA_VersionTextForm.Create(self);
  try
    mA_VersionTextForm.SelectPanelVisible := true;

    if (mA_VersionTextForm.ShowModal = mrOk)
    then begin
      srcA_VersionProbenAnalyse.DataSet.Edit;
      edAuswahl.Text := mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('Nummer').AsString;
      srcA_VersionProbenAnalyse.DataSet['Nummer'] := mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger;
      srcA_VersionProbenAnalyse.DataSet['InhaltDE'] := mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('InhaltDE').AsString;
      srcA_VersionProbenAnalyse.DataSet['InhaltEN'] := mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('InhaltEN').AsString;
      srcA_VersionProbenAnalyse.DataSet.Post;
    end;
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

procedure TA_VersionProbenAnalyseForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TA_VersionProbenAnalyseForm.OnAftershow(var Msg: TMessage);
begin
  fProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(PI,Ulfd, fKorrekturNr);
  srcA_VersionProbenAnalyse.DataSet := fProbeManager.A_VersionManager.A_VersionData.cdsA_VersionProbenAnalyse;
  srcA_VersionProbenAnalyseStateChange(nil);
end;

procedure TA_VersionProbenAnalyseForm.srcA_VersionProbenAnalyseStateChange(Sender: TObject);
begin
  btnSpeichern.Enabled := (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]);
  btnVerwerfen.Enabled := (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]);
end;

procedure TA_VersionProbenAnalyseForm.btnVerwerfenClick(Sender: TObject);
begin
  if(srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Cancel;
end;

end.
