program TcpServer;

uses
  Vcl.Forms,
  uMain in 'uMain.pas' {MainForm},
  dDB in 'dDB.pas' {DBdata: TDataModule},
  uMessages in 'uMessages.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TDBdata, DBdata);
  Application.Run;
end.
