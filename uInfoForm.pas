unit uInfoForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, Vcl.OleCtrls, SHDocVw, HTMLUn2, HtmlView;

type
  TInfoForm = class(TForm)
    pnFirst: TJvPanel;
    Memo1: TMemo;
    HtmlViewer1: THtmlViewer;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

implementation

{$R *.dfm}

uses Calls, Typen;

procedure TInfoForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  PostMessage(TForm(Owner).Handle,cNoInfoForm,0,0);
  Action := caHide;
end;

end.
