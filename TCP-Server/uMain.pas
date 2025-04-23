unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uTcpServerManager,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.ComCtrls, JvExComCtrls,
  uTcpMessage, JvStatusBar, Vcl.StdCtrls, Vcl.DBCtrls, JvDBControls, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, JvComponentBase, JvThreadTimer, JvTrayIcon, JvExStdCtrls, JvCombobox;

type
  TMainForm = class(TForm)
    pnProbe: TJvPanel;
    StatusBar: TJvStatusBar;
    Memo1: TMemo;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvDBUltimGrid1: TJvDBUltimGrid;
    srcClient: TJvDataSource;
    JvDBNavigator1: TJvDBNavigator;
    Timer1: TTimer;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    cmbPcNr: TJvComboBox;
    Label1: TLabel;
    TrayIcon1: TTrayIcon;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure cmbPcNrChange(Sender: TObject);
    procedure cmbPcNrEnter(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure TrayIcon1Click(Sender: TObject);
  private
    fTcpServerManager : TTcpServerManager;
    procedure DoTcpMessage(aTcpMessage: TTcpMessage);
    procedure DoHost(const aHost: string);
    procedure DoPort(const aPort: integer);
    procedure FuellePcNrCombo();
  protected
    procedure WndProc(var msg : TMessage); override;
  public
    property TcpServerManager: TTcpServerManager read fTcpServerManager;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses uMessages;


{ TMainForm }

{
**************************************************************************************************************************************************************************************************************************************************** TMainForm *****************************************************************************************************************************************************************************************************************************************************
}
procedure TMainForm.cmbPcNrChange(Sender: TObject);
begin
  srcClient.DataSet.Filtered := false;
  srcClient.DataSet.Filter := '';

  if(Trim(cmbPcNr.Text) <> '')
  then srcClient.DataSet.Filter := Format('PC_NR = %s',[cmbPcNr.Text]);

  srcClient.DataSet.Filtered := (Trim(srcClient.DataSet.Filter) <> '');
end;

procedure TMainForm.cmbPcNrEnter(Sender: TObject);
begin
  FuellePcNrCombo();
end;

procedure TMainForm.DoHost(const aHost: string);
begin
  StatusBar.Panels[0].Text := 'Host: ' + Trim(aHost);
end;

procedure TMainForm.DoTcpMessage(aTcpMessage: TTcpMessage);
begin
  Memo1.Lines.Add(Format('--- %s ---',[FormatDatetime('dd.mm.yyyy hh:nn:ss',now)]));
  case aTcpMessage.MessageKategorie of
    TMessageKategorie.mkgAnmelden:
    begin
      TcpServerManager.TCPdata.NeuerClient(aTcpMessage.IP,
                                           aTcpMessage.Vorname,
                                           aTcpMessage.Nachname,
                                           now,
                                           aTcpMessage.PcNr);
      Memo1.Lines.Add(Format('%s %s mit PC-Nr %d in die Liste aufgenommen.',
                             [ aTcpMessage.Vorname
                              ,aTcpMessage.Nachname
                              ,aTcpMessage.PcNr]));
      FuellePcNrCombo();
    end;//TMessageKategorie.mkgAnmelden
    TMessageKategorie.mkgAbmelden:
    begin
    begin
      srcClient.DataSet.DisableControls;
      if srcClient.DataSet.Locate('IP;PC_NR',VarArrayOf([aTcpMessage.IP ,aTcpMessage.PcNr]), [])
      then srcClient.DataSet.Delete;
      srcClient.DataSet.EnableControls;

      Memo1.Lines.Add(Format('%s %s mit PC-Nr %d aus der Liste entfernt.',
                             [ aTcpMessage.Vorname
                              ,aTcpMessage.Nachname
                              ,aTcpMessage.PcNr]));
      FuellePcNrCombo();
    end;//TMessageKategorie.mkgAnmelden
    end; // TMessageKategorie.mkgAbmelden
  end;//case
  Memo1.Lines.Add('');
  aTcpMessage.Free;
  Application.ProcessMessages;
end;

procedure TMainForm.DoPort(const aPort: integer);
begin
  StatusBar.Panels[0].Text := 'Port: ' + IntToStr(aPort);
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  Memo1.Lines.Clear;
  fTcpServerManager := TTcpServerManager.Create(Handle);
  fTcpServerManager.Init;
  srcClient.DataSet := fTcpServerManager.TCPdata.cdsClient;
  FuellePcNrCombo();
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  fTcpServerManager.Free;
end;

procedure TMainForm.FormResize(Sender: TObject);
begin
  TrayIcon1.Visible := WindowState = TWindowState.wsMinimized;
end;

procedure TMainForm.FuellePcNrCombo;
var
  mPcNummern: TStringList;
  mID, mIndex: integer;
  mCmbPcNrText: string;
  I: Integer;
begin
  mPcNummern:= TStringList.Create;
  fTcpServerManager.TCPdata.Lock.Acquire;
  try
    mPcNummern.Sorted := true;
    mPcNummern.Duplicates := TDuplicates.dupIgnore;
    cmbPcNr.OnChange := nil;

    for I := 0 to fTcpServerManager.TCPdata.ClientList.Count - 1
    do mPcNummern.Add(IntToStr(fTcpServerManager.TCPdata.ClientList[i].PcNr));

    mCmbPcNrText := cmbPcNr.Text;
    cmbPcNr.Items.Clear;
    mPcNummern.Sorted := false;
    mPcNummern.Insert(0,'');
    cmbPcNr.Items.AddStrings(mPcNummern);
    mIndex := cmbPcNr.Items.IndexOf(mCmbPcNrText);

    if(mIndex > -1)
    then cmbPcNr.ItemIndex := mIndex;

    srcClient.DataSet.EnableControls;
    cmbPcNr.OnChange := cmbPcNrChange;
  finally
    fTcpServerManager.TCPdata.Lock.Release;
    mPcNummern.Free;
  end;
end;

procedure TMainForm.Timer1Timer(Sender: TObject);
begin
  FuellePcNrCombo();
end;

procedure TMainForm.TrayIcon1Click(Sender: TObject);
begin
  WindowState := TWindowState.wsNormal;
  BringToFront;
end;

procedure TMainForm.WndProc(var msg : TMessage);
begin
  case msg.Msg of
//    cOnIPaddress: DoHost(PChar(msg.WParam));
    cOnPort: DoPort(msg.WParam);
    cOnInfo: DoTcpMessage(TTcpMessage(msg.WParam));
    //cOnPort: DoPort(msg.WParam);
    else inherited;
  end;//case

end;

end.






