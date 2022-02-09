unit uLafaktuExportForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  JvExComCtrls, JvDateTimePicker, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent,
  JvPanel, uLafaktuManager, JvProgressBar, JvExStdCtrls, JvBehaviorLabel;

type
  TLafaktuExportForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    mmProtokoll: TMemo;
    cmbVon: TJvDateTimePicker;
    cmbBis: TJvDateTimePicker;
    Label1: TLabel;
    Label2: TLabel;
    btnStart: TButton;
    ProgressBar: TJvProgressBar;
    lbPruef: TJvBehaviorLabel;
    procedure btnStartClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fLafaktuManager: TLafaktuManager;
    fLaeuft: Boolean;
  protected
    procedure WndProc(var msg : TMessage); override;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    class procedure StaticShowForm(const aConnectionString: string); static;
    procedure DoExportError(aInfoText: string);
    procedure DoExportInfo(aInfoText: string; aAnzBelege: Integer);
    procedure DoLafaktuEndBelegPruefung;
    procedure DoLafaktuStartBelegPruefung(aInfoText: string);
    procedure DoLafaktuBelegExportStart(aInfoText: string; aAnzBelege: Integer);
    procedure DoEndExport(aInfoText: string);
    procedure DoStartExport;
    property LafaktuManager: TLafaktuManager read fLafaktuManager;
  end;


implementation

uses
  DateUtils, Typen, Calls;

{
************************************************************************************************************************************************************************************************************************************************ TLafaktuExportForm ************************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuExportForm.Create(const aConnectionString: string);
begin
  inherited Create(Application);
  fLafaktuManager := TLafaktuManager.Create(aConnectionString, false, Handle);
  cmbVon.DateTime := DateUtils.IncDay(Trunc(cmbBis.Datetime) - 7);
end;

destructor TLafaktuExportForm.Destroy;
begin
  FreeAndNil(fLafaktuManager);
  inherited Destroy;
end;

procedure TLafaktuExportForm.btnStartClick(Sender: TObject);
begin
  fLaeuft := not fLaeuft;
  try
    if fLaeuft
    then begin
      btnStart.Caption := 'Stop';
      if cmbBis.Checked
      then LafaktuManager.DoExport(cmbVon.DateTime, cmbBis.DateTime)
      else LafaktuManager.DoExport(cmbVon.DateTime, now);
    end else
    begin
      btnStart.Caption := 'Start';
      LafaktuManager.DoAbbruch(nil);
    end//if
  finally
    fLaeuft := false;
    btnStart.Caption := 'Start';
  end;
end;

procedure TLafaktuExportForm.DoEndExport(aInfoText: string);
begin
  if(Trim(aInfoText) <> '')
  then mmProtokoll.Lines.Add(aInfoText);
  mmProtokoll.Lines.Add(Format('Export beendet um %s',[FormatDateTime('dd.mm.yyyy hh:nn', Now)]));
  DoLafaktuEndBelegPruefung;
  Application.ProcessMessages;
end;

procedure TLafaktuExportForm.DoExportError(aInfoText: string);
begin
  if Trim(aInfoText) <> ''
  then mmProtokoll.Lines.Add(aInfoText);

  ProgressBar.Max := ProgressBar.Max - 1;
  Application.ProcessMessages;
end;

procedure TLafaktuExportForm.DoExportInfo(aInfoText: string; aAnzBelege: Integer);
var
  mTmpInfo: TStringlist;
  I: Integer;
begin
  mTmpInfo := TStringlist.Create;
  try
    if(Trim(aInfoText) <> '')
    then begin
      mTmpInfo.Text := aInfoText;
      for I := 0 to mTmpInfo.Count - 1
      do begin
        if Trim(mTmpInfo[i]) <> ''
        then mmProtokoll.Lines.Add(mTmpInfo[i]);
      end;//for
      Application.ProcessMessages;
    end;//if

    ProgressBar.Position := ProgressBar.Position + aAnzBelege;

  finally
    mTmpInfo.Free;
  end;
end;

procedure TLafaktuExportForm.DoLafaktuBelegExportStart(aInfoText: string; aAnzBelege: Integer);
begin
  if(Trim(aInfoText) <> '')
  then begin
    mmProtokoll.Lines.Add(aInfoText);
    Application.ProcessMessages;
  end;//if

  ProgressBar.Max := aAnzBelege;
  ProgressBar.Position := 0;
end;

procedure TLafaktuExportForm.DoLafaktuEndBelegPruefung;
begin
  lbPruef.Caption := '';
  lbPruef.BehaviorOptions.Active := false;
  lbPruef.Visible := false;
  ProgressBar.Marquee := False;
  ProgressBar.Position := 0;
  Application.ProcessMessages;
end;

procedure TLafaktuExportForm.DoLafaktuStartBelegPruefung(aInfoText: string);
begin
  lbPruef.Caption := aInfoText;
  lbPruef.Visible := true;
  lbPruef.BehaviorOptions.Active := true;
  ProgressBar.Marquee := true;
  Application.ProcessMessages;
end;

procedure TLafaktuExportForm.DoStartExport;
begin
  mmProtokoll.Clear;
  mmProtokoll.Lines.Add(Format('Export gestartet um %s',[FormatDateTime('dd.mm.yyyy hh:nn', now)]));
  mmProtokoll.Lines.Add('');
  ProgressBar.Position := 0;
  Application.ProcessMessages;
end;

procedure TLafaktuExportForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caFree;
end;

class procedure TLafaktuExportForm.StaticShowForm(const aConnectionString: string);
var
  i : integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TLafaktuExportForm) then
    begin
      Screen.Forms[i].BringToFront;
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      exit;
    end;
  end; //for

  TLafaktuExportForm.Create(aConnectionString).Show;
end;

procedure TLafaktuExportForm.WndProc(var msg : TMessage);
begin
  try
    case msg.Msg of
      cOnLafaktuExportStart: DoStartExport;
      cOnLafaktuExportInfo: DoExportInfo(PChar(msg.WParam), msg.LParam);
      cOnLafaktuExportEnd: DoEndExport(PChar(msg.WParam));
      cOnLafaktuBelegExportStart: DoLafaktuBelegExportStart(PChar(msg.WParam), msg.LParam);
      cOnLafaktuExportError: DoExportError(PChar(msg.WParam));
      cOnLafaktuStartBelegPruefung: DoLafaktuStartBelegPruefung(PChar(msg.WParam));
      cOnLafaktuEndBelegPruefung: DoLafaktuEndBelegPruefung();
    end; //case
  except
    on E : Exception do
      raise Exception.Create('xxx');
  end;

  inherited WndProc(msg);

  if InSendMessage
  then ReplyMessage(1);
end;

{$R *.dfm}

end.















