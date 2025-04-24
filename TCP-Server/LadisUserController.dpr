program LadisUserController;

uses
  Vcl.Forms,
  uMain in 'uMain.pas' {MainForm},
  Vcl.Themes,
  Vcl.Styles,
  JclAppInst;


{$R *.res}

begin
  JclAppInstances.CheckSingleInstance;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Cobalt XEMedia');
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
