unit ReadMe;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls;

type
  TReadMeText = class(TForm)
    Memo1: TMemo;
    Label1: TLabel;
    Button1: TButton;
    Timer1: TTimer;
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

implementation

uses Calls;

{$R *.DFM}

procedure TReadMeText.Button1Click(Sender: TObject);
begin
  Close;
end;

procedure TReadMeText.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Left:=(Screen.Width-Width) div 2;
  Top:=(Screen.Height-Height) div 2;
  Memo1.SelStart:=Memo1.GetTextLen;
end;

procedure TReadMeText.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled:=false;
  Memo1.SelStart:=Memo1.GetTextLen;
  Memo1.Perform(WM_keydown,$11,$001d0001);
  Memo1.Perform(WM_keydown,$23,$014f0001);
  Memo1.Perform(WM_keyup,$23,-$014f0001);
  Memo1.Perform(WM_keyup,$11,-$001d0001);
end;

procedure TReadMeText.FormShow(Sender: TObject);
begin
  //Timer1.Enabled:=true;
  PostMessage(Memo1.Handle,WM_keydown,$11,$001d0001);
  PostMessage(Memo1.Handle,WM_keydown,$23,$014f0001);
  PostMessage(Memo1.Handle,WM_keyup,$23,-$014f0001);
  PostMessage(Memo1.Handle,WM_keyup,$11,-$001d0001);
end;

procedure TReadMeText.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;                        
end;

end.
