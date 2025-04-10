unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uTcpServerManager,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.ComCtrls, JvExComCtrls, JvStatusBar;

type
  TMainForm = class(TForm)
    pnProbe: TJvPanel;
    StatusBar: TJvStatusBar;
    procedure FormCreate(Sender: TObject);
  private
    fTcpServerManager : TTcpServerManager;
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

procedure TMainForm.DoPort(const aPort: integer);
begin
  StatusBar.Panels[1].Text := 'Port: ' + IntToStr(aPort);
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  fTcpServerManager := TTcpServerManager.Create(Handle);
  fTcpServerManager.Init;
end;

procedure TMainForm.WndProc(var msg : TMessage);
begin
  case msg.Msg of
    cOnIPaddress: DoHost(PChar(msg.WParam));
    cOnPort: DoPort(msg.WParam);
    else inherited;
  end;//case

end;

end.





