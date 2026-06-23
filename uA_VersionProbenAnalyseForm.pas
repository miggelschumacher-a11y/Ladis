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
    procedure chkFreitextClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure srcA_VersionProbenAnalyseStateChange(Sender: TObject);
  private
    fProbeManager: TProbeManager;
    fA_VersionNummer: Integer;
    fUlfd: Integer;
    fPI: string;
    fProbe4Handle: THandle;
    fKorrekturNr: Integer;
    fMerkVorlageNr: Integer;
    fMerkProbenAnalyseA_VersionID: Integer;
    fMerkTextbausteinID: Integer;
    fFreiTextDE: TStringlist;
    fFreiTextEN: TStringlist;
    fVorlageTextDE: TStringlist;
    fVorlageTextEN: TStringlist;
    procedure SetAuswahl(aA_VersionTextID, aTextbausteinID, aNummer: Integer; const aTextDE, aTextEN: string; aPost: Boolean = false);
  protected
    procedure OnAftershow(var Msg: TMessage); message cOnAfterShow;
    procedure OnAfterExit(var Msg: TMessage); message cOnAfterExit;
    procedure OnA_VersionAfterPost(var Msg: TMessage); message cA_VersionAfterPost;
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
  uA_VersionTextForm, Calls, dA_Version;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TA_VersionProbenAnalyseForm ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TA_VersionProbenAnalyseForm.btnSpeichernClick(Sender: TObject);
begin
  if(srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then begin
    // Freitexte haben keine Vorlagenummer
    if(chkFreitext.Checked)
    then begin
      srcA_VersionProbenAnalyse.DataSetEdit;
      srcA_VersionProbenAnalyse.DataSet['Nummer'] := 0;
    end;

    srcA_VersionProbenAnalyse.DataSet.Post;
  end;
end;

procedure TA_VersionProbenAnalyseForm.btnVerwerfenClick(Sender: TObject);
begin
  if(srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Cancel;

  if(srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger > 0)
  then chkFreitext.Checked := false;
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
      fMerkVorlageNr := mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger;
      SetAuswahl(mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('ID').AsInteger, // A_VersionText-ID
                 mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('FK_Textbaustein').AsInteger, // Textbaustein-ID
                 mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('Nummer').AsInteger,
                 mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('InhaltDE').AsString,
                 mA_VersionTextForm.srcA_VersionText.DataSet.FieldByName('InhaltEN').AsString);
    end;//if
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
    then begin
      fMerkVorlageNr := fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('Nummer').AsInteger;
      SetAuswahl(fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('ID').AsInteger,
                 fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('FK_TextbauStein').AsInteger,// Textbaustein-ID
                 fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('Nummer').AsInteger,
                 fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('InhaltDE').AsString,
                 fProbeManager.A_VersionManager.A_VersionData.qrA_VersionText.FieldByName('InhaltEN').AsString);
    end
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
  fProbeManager.A_VersionManager.A_VersionData.MsgWin := Handle;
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
//  if srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]
//  then srcA_VersionProbenAnalyse.DataSet.Cancel;


  if chkFreitext.Checked
  then begin
    mmEN.Enabled := true;
    mmDE.Enabled := true;
    mmDE.Text := fFreiTextDE.Text;
    mmEN.Text := fFreiTextEN.Text;
    edAuswahl.Clear;
    pnVorlage.Visible := false;
    SetAuswahl(srcA_VersionProbenAnalyse.DataSet.FieldByName('FK_A_VersionText').AsInteger,
               fMerkTextbausteinID,
               0, // Vorlagenummer
               fFreiTextDE.Text,
               fFreiTextEN.Text);
  end
  else begin
    pnVorlage.Visible := true;
    mmEN.Enabled := false;
    mmDE.Enabled := false;
    fFreiTextDE.Clear;
    fFreiTextDE.Text := mmDE.Text;
    fFreiTextEN.Clear;
    fFreiTextEN.Text := mmEN.Text;

    if(fMerkVorlageNr > 0)
    then begin
      edAuswahl.Text := IntToStr(fMerkVorlageNr);
      edAuswahl.Modified := true;
      SetAuswahl(srcA_VersionProbenAnalyse.DataSet.FieldByName('FK_A_VersionText').AsInteger,
                 fMerkTextbausteinID,
                 fMerkVorlageNr,
                 fVorlageTextDE.Text,
                 fVorlageTextEN.Text);
    end
    else edAuswahl.Clear;
  end;//if
end;

procedure TA_VersionProbenAnalyseForm.OnAftershow(var Msg: TMessage);
begin
  fProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(PI,Ulfd, fKorrekturNr);
  srcA_VersionProbenAnalyse.DataSet := fProbeManager.A_VersionManager.A_VersionData.cdsA_VersionProbenAnalyse;
  fMerkVorlageNr := srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger;
  srcA_VersionProbenAnalyseStateChange(nil);

  if(srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger > 0)
  then edAuswahl.Text := srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsString
  else edAuswahl.Text := '';

  SetAuswahl(srcA_VersionProbenAnalyse.DataSet.FieldByName('FK_A_VersionText').AsInteger,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('FK_Textbaustein').AsInteger,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('InhaltDE').AsString,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('InhaltEN').AsString,
             true // Post
             );

   fFreiTextDE.Text := srcA_VersionProbenAnalyse.DataSet.FieldByName('InhaltDE').AsString;
   fFreiTextEN.Text := srcA_VersionProbenAnalyse.DataSet.FieldByName('InhaltEN').AsString;
   chkFreitext.OnClick := nil;

   if (srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger <= 0)
    and(srcA_VersionProbenAnalyse.DataSet.FieldByName('ID').AsInteger > 0)
   then begin
     pnVorlage.Visible := false;
     chkFreitext.Checked := true;
   end
  else begin
     pnVorlage.Visible := true;
     chkFreitext.Checked := false;
  end;//if

  chkFreitext.OnClick := chkFreitextClick;
  srcA_VersionProbenAnalyseStateChange(nil);
end;

procedure TA_VersionProbenAnalyseForm.OnA_VersionAfterPost(var Msg: TMessage);
begin
  fProbeManager.A_VersionManager.LadeA_VersionProbenAnalyse(PI,Ulfd, fKorrekturNr);
  srcA_VersionProbenAnalyseStateChange(nil);

  if(srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger > 0)
  then edAuswahl.Text := srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsString
  else edAuswahl.Text := '';

  srcA_VersionProbenAnalyse.OnStateChange := nil;

  SetAuswahl(srcA_VersionProbenAnalyse.DataSet.FieldByName('FK_A_VersionText').AsInteger,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('FK_Textbaustein').AsInteger,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('InhaltDE').AsString,
             srcA_VersionProbenAnalyse.DataSet.FieldByName('InhaltEN').AsString,
             true // Post
             );

  srcA_VersionProbenAnalyse.OnStateChange := srcA_VersionProbenAnalyseStateChange;

   if (srcA_VersionProbenAnalyse.DataSet.FieldByName('Nummer').AsInteger <= 0)
   and(srcA_VersionProbenAnalyse.DataSet.FieldByName('ID').AsInteger > 0)
   then begin
     pnVorlage.Visible := false;
     chkFreitext.Checked := true;
   end
  else begin
     pnVorlage.Visible := true;
     chkFreitext.Checked := false;
  end;
end;

procedure TA_VersionProbenAnalyseForm.SetAuswahl(aA_VersionTextID, aTextbausteinID, aNummer: Integer; const aTextDE, aTextEN: string; aPost: Boolean);
var
  mOrgAfterPost: TDatasetNotifyEvent;
begin
  if (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit])
  then srcA_VersionProbenAnalyse.DataSet.Cancel;

  if(aNummer > 0)
  then edAuswahl.Text := IntToStr(aNummer)
  else edAuswahl.Text := '';

  edAuswahl.Modified := false;

  srcA_VersionProbenAnalyse.DataSetEdit;
  srcA_VersionProbenAnalyse.DataSet['PI'] := PI;
  srcA_VersionProbenAnalyse.DataSet['Ulfd'] := Ulfd;
  srcA_VersionProbenAnalyse.DataSet['KorrekturNr'] := KorrekturNr;
  srcA_VersionProbenAnalyse.DataSet['Nummer'] := aNummer;
  srcA_VersionProbenAnalyse.DataSet['InhaltDE'] := aTextDE;
  srcA_VersionProbenAnalyse.DataSet['InhaltEN'] := aTextEN;
  srcA_VersionProbenAnalyse.DataSet['FK_Textbaustein'] := aTextbausteinID;
  srcA_VersionProbenAnalyse.DataSet['FK_A_VersionText'] := aA_VersionTextID;

  if aPost then
  begin
    mOrgAfterPost := srcA_VersionProbenAnalyse.DataSet.AfterPost;
    srcA_VersionProbenAnalyse.DataSet.AfterPost := nil;
    srcA_VersionProbenAnalyse.DataSet.Post;
    srcA_VersionProbenAnalyse.DataSet.AfterPost := mOrgAfterPost;
  end;//if

  fMerkTextbausteinID := aTextbausteinID;

  if(aNummer > 0)
  then begin
    mmEN.Enabled := false;
    mmDE.Enabled := false;
    fVorlageTextDE.Text := aTextDE;
    fVorlageTextEN.Text := aTextEN;
  end
  else begin
    mmEN.Enabled := true;
    mmDE.Enabled := true;
    fFreiTextDE.Text := aTextDE;
    fFreiTextEN.Text := aTextEN;
  end;//if
end;

procedure TA_VersionProbenAnalyseForm.srcA_VersionProbenAnalyseStateChange(Sender: TObject);
begin
  btnSpeichern.Enabled := (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]);
  btnVerwerfen.Enabled := (srcA_VersionProbenAnalyse.DataSet.State in [dsInsert,dsEdit]);
end;

end.
