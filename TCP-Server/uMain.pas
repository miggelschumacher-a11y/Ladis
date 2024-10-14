unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uTcpManager,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.ComCtrls, JvExComCtrls, JvStatusBar;

type
  TMainForm = class(TForm)
    pnProbe: TJvPanel;
    StatusBar: TJvStatusBar;
    procedure FormCreate(Sender: TObject);
  private
    fTcpManager: ITcpManager;
    procedure DoIpAddress(const aIpAddress: string);
    procedure DoPort(const aPort: integer);
  protected
    procedure WndProc(var msg : TMessage); override;
  public
    property TcpManager: ITcpManager read fTcpManager;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses dTCP, uMessages,uTcpServerManager ;


{ TMainForm }

{
**************************************************************************************************************************************************************************************************************************************************** TMainForm *****************************************************************************************************************************************************************************************************************************************************
}
procedure TMainForm.DoIpAddress(const aIpAddress: string);
begin
  StatusBar.Panels[0].Text := 'IP: ' + Trim(aIPAddress);
end;

procedure TMainForm.DoPort(const aPort: integer);
begin
  StatusBar.Panels[1].Text := 'Port: ' + IntToStr(aPort);
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  fTcpManager := TTcpServerManager.Create;
  SendMessage(Handle,
              cOnIPaddress,
              Integer(Pointer(fTcpManager.GetIP)),
              0);
  SendMessage(Handle,
              cOnPort,
              Integer(Pointer(fTcpManager.GetPort)),
              0);
end;

procedure TMainForm.WndProc(var msg : TMessage);
begin
  case msg.Msg of
    cOnIPaddress: DoIpAddress(PChar(msg.WParam));
    cOnPort: DoPort(msg.WParam);
    else inherited;
  end;//case

end;

end.





