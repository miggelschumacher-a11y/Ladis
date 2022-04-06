unit InfoText;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, ComCtrls, JvExExtCtrls, JvExtComponent, JvPanel;

type
  TInfoTextanzeige = class(TForm)
    ProgressBar: TProgressBar;
    Info: TLabel;
    ObenText: TStaticText;
    pnAbbruch: TPanel;
    btnAbbruch: TButton;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SetText(OText:shortstring);
    procedure SetMax(MaxWert:integer; UnterText:shortstring);
    procedure Up(aAddSteps: integer = 1);
  private
    { Private-Deklarationen }
    Count : integer;
  public
    { Public-Deklarationen }
  end;


implementation

{$R *.DFM}

uses Calls;

procedure TInfoTextanzeige.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Left:=(Screen.Width-Info.Width) div 2;
  Top:=(Screen.Height-Info.Height) div 2;
  ProgressBar.Min:=0;
  ProgressBar.Max:=100;
  ProgressBar.Position:=0;
  Count:=0;
  Info.Caption:='';
  Height := Height - pnAbbruch.Height;
end;

procedure TInfoTextanzeige.SetText(OText:shortstring);
begin
  Obentext.Caption:=OText;
  Application.ProcessMessages;
end;

procedure TInfoTextanzeige.SetMax(MaxWert:integer; UnterText:shortstring);
begin
  Count:=0;
  ProgressBar.Position:=0;
  ProgressBar.Max:=MaxWert;
  Info.Caption:=UnterText;
  Show;
  Application.ProcessMessages;
end;

procedure TInfoTextanzeige.Up(aAddSteps: integer = 1);
begin
  Count:=Count + aAddSteps;
  ProgressBar.Position:=Count;
  Show;
  Application.ProcessMessages;
end;

procedure TInfoTextanzeige.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;
end;

end.
