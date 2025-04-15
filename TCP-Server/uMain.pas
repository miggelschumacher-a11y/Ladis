unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uTcpServerManager,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.ComCtrls, JvExComCtrls,
  uTcpMessage, JvStatusBar, Vcl.StdCtrls, Vcl.DBCtrls, JvDBControls, Data.DB, JvDataSource, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, JvComponentBase, JvThreadTimer, JvTrayIcon;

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
    TrayIcon1: TTrayIcon;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    fTcpServerManager : TTcpServerManager;
    procedure DoInfo(aTcpMessage: TTcpMessage);
    procedure DoHost(const aHost: string);
    procedure DoPort(const aPort: integer);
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
procedure TMainForm.DoHost(const aHost: string);
begin
  StatusBar.Panels[0].Text := 'Host: ' + Trim(aHost);
end;

procedure TMainForm.DoInfo(aTcpMessage: TTcpMessage);
begin
  Memo1.Lines.Add(Format('%d. %s',[Memo1.Lines.Count+1,aTcpMessage.Info]));
  aTcpMessage.Free;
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
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  fTcpServerManager.Free;
end;

procedure TMainForm.Timer1Timer(Sender: TObject);
begin
//  fTcpServerManager.TCPdata.DoTicker();
end;

procedure TMainForm.WndProc(var msg : TMessage);
begin
  case msg.Msg of
//    cOnIPaddress: DoHost(PChar(msg.WParam));
    cOnPort: DoPort(msg.WParam);
    cOnInfo: DoInfo(TTcpMessage(msg.WParam));
    //cOnPort: DoPort(msg.WParam);
    else inherited;
  end;//case

end;

end.






