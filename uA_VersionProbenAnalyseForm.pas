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
    mmEN: TDBMemo;
    mmDE: TDBMemo;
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
    pnVorlage: TJvPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure edAuswahlExit(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure btnSpeichernClick(Sender: TObject);
    procedure btnVerwerfenClick(Sender: TObject);
    procedure srcA_VersionProbenAnalyseStateChange(Sender: TObject);
    procedure chkFreitextClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    fProbeManager: TProbeManager;
    fA_VersionNummer: Integer;
    fUlfd: Integer;
    fPI: string;
    fProbe4Handle: THandle;
    fKorrekturNr: Integer;
    fMerkVorlageNr: Integer;
    fFreiTextDE: TStringlist;
    fFreiTextEN: TStringlist;
    fVorlageTextDE: TStringlist;
    fVorlageTextEN: TStringlist;
    procedure SetAuswahl(aNummer: Integer; const aTextDE, aTextEN: string; aSetFreiText: Boolean);
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
    procedure OnAfterExit(var Msg: TMessage); message cOnAfterExit;
  public
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property A_VersionNummer: Integer read fA_VersionNummer write fA_VersionNummer;
    property PI: string read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
    property KorrekturNr: Integer read fKorrekturNr write fKorrekturNr;
    property Probe4Handle: THandle read fProbe4Handle write fProbe4Handle;
  end;

implementation

{$R *.dfm}

{ TA_VersionProbenAnalyseForm }

uses
  uA_VersionTextForm, Calls;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TA_VersionProbenAnalyseForm ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TA_VersionProbenAnalyseForm.btnSpeichernClick(Sender: TObject);
begin
  if(srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Post;
end;

procedure TA_VersionProbenAnalyseForm.btnVerwerfenClick(Sender: TObject);
begin
  if(srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Cancel;
end;

procedure TA_VersionProbenAnalyseForm.Button1Click(Sender: TObject);
var
  mA_VersionTextForm: TA_VersionTextForm;
begin
  mA_VersionTextForm:= TA_VersionTextForm.Create(self);
  try
    mA_VersionTextForm.SelectPanelVisible := true;

    if (mA_VersionTextForm.ShowModal = mrOk)
    then SetAuswahl(mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger,
                    mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('InhaltDE').AsString,
                    mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('InhaltEN').AsString,
                    false);
  finally
    mA_VersionTextForm.Free;
  end;
end;

procedure TA_VersionProbenAnalyseForm.chkFreitextClick(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterExit,0,0);
end;

procedure TA_VersionProbenAnalyseForm.edAuswahlExit(Sender: TObject);
var
  mNummer: Integer;
begin
  try
    if not TryStrToInt(edAuswahl.Text, mNummer)
    or not edAuswahl.Modified
    then exit;

    if fProbeManager.A_VersionManager.LadeA_VersionText_Nummer(mNummer)
    then SetAuswahl(fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('Nummer').AsInteger,
                    fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('InhaltDE').AsString,
                    fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('InhaltEN').AsString,
                    Sender <> nil)
    else LadisMessage(Format('Konnte keinen Text mit der Nummer %d finden!',[mNummer]));
  finally
    edAuswahl.Modified := false;
  end;
end;

procedure TA_VersionProbenAnalyseForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TA_VersionProbenAnalyseForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]
  then begin
    case MessageDlg('Änderungen verwerfen?',TMsgDlgType.mtConfirmation,[mbNo,mbYes,mbCancel],0, mbNo) of
      mrNo: srcA_VersionProbenAnalyse.DataSet.Post;
      mrYes: srcA_VersionProbenAnalyse.DataSet.Cancel;
      else CanClose := false;
    end;//case
  end;//if
end;

procedure TA_VersionProbenAnalyseForm.FormCreate(Sender: TObject);
begin
  fProbeManager := TProbeManager.Create();
  fFreiTextDE := TStringlist.Create;
  fFreiTextEN := TStringlist.Create;
  fVorlageTextDE := TStringlist.Create;
  fVorlageTextEN := TStringlist.Create;
end;

procedure TA_VersionProbenAnalyseForm.FormDestroy(Sender: TObject);
begin
  fVorlageTextDE.Free;
  fVorlageTextEN.Free;
  fFreiTextDE.Free;
  fFreiTextEN.Free;
  fProbeManager.Free;
end;

procedure TA_VersionProbenAnalyseForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TA_VersionProbenAnalyseForm.OnAfterExit(var Msg: TMessage);
begin
  if chkFreitext.Checked
  then begin
    mmEN.ReadOnly := false;
    mmDE.ReadOnly := false;
    mmDE.Text := fFreiTextDE.Text;
    mmEN.Text := fFreiTextEN.Text;
    edAuswahl.Clear;
    pnVorlage.Visible := false;
  end
  else begin
    pnVorlage.Visible := true;
    mmEN.ReadOnly := true;
    mmDE.ReadOnly := true;
    fFreiTextDE.Clear;
    fFreiTextDE.Text := mmDE.Text;
    fFreiTextEN.Clear;
    fFreiTextEN.Text := mmEN.Text;

    if(fMerkVorlageNr > 0)
    then begin
      edAuswahl.Text := IntToStr(fMerkVorlageNr);
      edAuswahl.Modified := true;
      edAuswahlExit(nil);
    end
    else edAuswahl.Clear;
  end;//if
end;

procedure TA_VersionProbenAnalyseForm.OnAftershow(var Msg: TMessage);
begin
  fProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(PI,Ulfd, fKorrekturNr);
  srcA_VersionProbenAnalyse.DataSet := fProbeManager.A_VersionManager.A_VersionData.cdsA_VersionProbenAnalyse;
  srcA_VersionProbenAnalyseStateChange(nil);
end;

procedure TA_VersionProbenAnalyseForm.SetAuswahl(aNummer: Integer; const aTextDE, aTextEN: string; aSetFreiText: Boolean);
begin
  if (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Cancel;

  srcA_VersionProbenAnalyse.DataSet.Edit;
  edAuswahl.Text := IntToStr(aNummer);
  srcA_VersionProbenAnalyse.DataSet['Nummer'] := aNummer;
  srcA_VersionProbenAnalyse.DataSet['InhaltDE'] := aTextDE;
  srcA_VersionProbenAnalyse.DataSet['InhaltEN'] := aTextEN;
  fMerkVorlageNr := aNummer;
  mmEN.ReadOnly := true;
  mmDE.ReadOnly := true;

  if aSetFreiText
  then begin
    fFreiTextDE.Clear;
    fFreiTextDE.Text := aTextDE;
    fFreiTextEN.Clear;
    fFreiTextEN.Text := aTextEN;
  end;//if
end;

procedure TA_VersionProbenAnalyseForm.srcA_VersionProbenAnalyseStateChange(Sender: TObject);
begin
  btnSpeichern.Enabled := (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]);
  btnVerwerfen.Enabled := (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]);
end;

end.
