unit InText;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls,
  Sonstig, Calls, ComCtrls;


type
  TInputTextfeld = class(TForm)
    InfoLabel: TLabel;
    OkButton: TButton;
    ErrButton: TButton;
    Memo1: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ErrButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SetGroesse(x,y:integer; Kopf,Hinweis:string);
  private
    { Private-Deklarationen }

  public
    { Public-Deklarationen }
    EndeCode : integer;
  end;


implementation
                                          
{$R *.DFM}

procedure TInputTextfeld.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
end;

procedure TInputTextfeld.OkButtonClick(Sender: TObject);
begin
  EndeCode:=0;
  Close;
end;

procedure TInputTextfeld.ErrButtonClick(Sender: TObject);
begin
  EndeCode:=1;
  Close;
end;

procedure TInputTextfeld.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

procedure TInputTextfeld.SetGroesse(x,y:integer; Kopf,Hinweis:string);
begin
  ClientWidth:=x;
  ClientHeight:=y;
  Memo1.Width:=x-Memo1.Left*2;
  Memo1.Height:=y-70;
  OkButton.Top:=y-34;
  OkButton.Left:=x-177;
  ErrButton.Top:=OkButton.Top;
  ErrButton.Left:=x-89;
  Caption:=Kopf;
  InfoLabel.Caption:=Hinweis;
end;

end.
