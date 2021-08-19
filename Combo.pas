unit Combo;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls,
  Sonstig, Calls, ComCtrls;


type
  TComboAuswahl = class(TForm)
    InfoLabel: TLabel;
    ComboBox: TComboBox;
    OkButton: TButton;
    ErrButton: TButton;
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ErrButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    Ergebnis : integer;
  end;


implementation

{$R *.DFM}

procedure TComboAuswahl.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Ergebnis:=-1;
end;

procedure TComboAuswahl.OkButtonClick(Sender: TObject);
begin
  Ergebnis:=ValNr(ComboBox.Text);
  Close;
end;

procedure TComboAuswahl.ErrButtonClick(Sender: TObject);
begin
  Ergebnis:=-1;
  Close;
end;

procedure TComboAuswahl.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

end.
