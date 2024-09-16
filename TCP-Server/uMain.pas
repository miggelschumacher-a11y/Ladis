unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.ComCtrls, JvExComCtrls, JvStatusBar;

type
  TMainForm = class(TForm)
    pnProbe: TJvPanel;
    StatusBar: TJvStatusBar;
  private
    procedure DoIpAddress(const aIpAddress: string);
    { Private-Deklarationen }
  protected
    procedure WndProc(var msg : TMessage);override;
  public
    { Public-Deklarationen }
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses dDB, uMessages;

{ TMainForm }


{ TMainForm }

procedure TMainForm.DoIpAddress(const aIpAddress: string);
begin
  StatusBar.Panels[0].Text := aIPAddress;
end;

procedure TMainForm.WndProc(var msg: TMessage);
begin
  case msg.Msg of
    cOnIPaddress: DoIpAddress(PChar(msg.WParam));
    else inherited;
  end;//case

end;

end.
