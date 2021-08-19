{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Werten per Tabelle, definieren im Aufrufprogramm}

unit GridEin;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,
  Sonstig, Calls, NetzIO, Grids;

type
  TGridEingabe = class(TForm)
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    InfoLabel: TLabel;
    Grid: TStringGrid;
    DrButton: TSpeedButton;
    procedure SetAnzahl(mx:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbrechen(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
  private
    { Private-Deklarationen }
    MerkHint : TNotifyEvent;
  public
    { Public-Deklarationen }
    Ergebnis : integer;
  end;


implementation

{$R *.DFM}

uses Funktion, Druck1;

procedure TGridEingabe.SetAnzahl(mx:integer);
begin
  Grid.RowCount:=mx+1;
  Grid.Cells[0,0]:=gx('1523:lfd.');
  Grid.Cells[1,0]:=gx('1524:Feldbezeichnung');
  Grid.Cells[2,0]:=gx('1525:Wert');
  Grid.Width:=ClientWidth-17;
  Grid.Height:=ClientHeight-90;
  ErrButton.Left:=ClientWidth-ErrButton.Width-8;
  OkButton.Left:=ClientWidth-ErrButton.Width-OkButton.Width-16;
  ErrButton.Top:=Grid.Top+Grid.Height+7;
  OkButton.Top:=ErrButton.Top;
  DrButton.Top:=ErrButton.Top;
end;

procedure TGridEingabe.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Visible:=false;   // wird per showmodal angezeigt...
  Grid.ColCount:=3;
  Grid.ColWidths[0]:=30;
  Grid.ColWidths[1]:=165;
  Grid.ColWidths[2]:=100;
  Ergebnis:=0;
end;

procedure TGridEingabe.Fertig(Sender: TObject);
begin
  Ergebnis:=1;
  Close;
end;

procedure TGridEingabe.Abbrechen(Sender: TObject);
begin
  Ergebnis:=0;
  Close;
end;

procedure TGridEingabe.FormClose(Sender: TObject;
                                 var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
  Action:=caHide;
end;

procedure TGridEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TGridEingabe.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1526:Werte eingeben'));
end;

procedure TGridEingabe.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
  Application.OnHint:=nil;
end;

procedure TGridEingabe.DrButtonClick(Sender: TObject);
var i,j,h,mxc : integer;
    Drucker : TDru;
    ColArr : array [0..20] of word;
begin
  mxc:=Grid.ColCount;
  j:=0;
  for i:=0 to mxc-1 do j:=j+Grid.ColWidths[i];
  for i:=0 to mxc-1 do ColArr[i]:=Grid.ColWidths[i]*80 div j;
  j:=0;
  for i:=0 to mxc-1 do j:=j+ColArr[i];
  if j<80 then for i:=mxc-1 downto mxc-(80-j) do ColArr[i]:=ColArr[i]+1;
  if j>80 then for i:=mxc-1 downto mxc-(80-j) do ColArr[i]:=ColArr[i]-1;
  j:=ColArr[0]; ColArr[0]:=1; // start
  for i:=1 to mxc-1 do
    begin h:=ColArr[i]; ColArr[i]:=ColArr[i-1]+j; j:=h; end;
  ColArr[mxc]:=ColArr[mxc-1]+j;  // müsste 81 sein?

  Drucker:=TDru.Create(Main.CurrentConString);
  Drucker.Reset(0);
  Drucker.Titel:=Caption;
  with Drucker do
    for j:=1 to Grid.RowCount-1 do
      begin
        if (PrintNr=0) or (PrintNr>70)
          then
            begin
              if PrintNr>0 then PrintNewpage;
              StartPage(2,0,0);
              PrintStand(Caption);
              PrintXY(ColArr[0],-1,Grid.Cells[0,0]);
              if Grid.ColCount=2
                then PrintXY(20,-1,Grid.Cells[1,0])
                else
                  begin
                    for i:=1 to mxc-1 do
                      PrintXY(ColArr[i],-1,Copy(Grid.Cells[i,0],1,ColArr[i+1]-ColArr[i]));
                  end;
              RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
              PrintNewline;
            end;
        PrintXY(1,-1,Grid.Cells[0,j]);
        if Grid.ColCount=2
          then PrintXY(20,-1,Grid.Cells[1,j])
          else
            begin
              for i:=1 to mxc-1 do
                PrintXY(ColArr[i],-1,Copy(Grid.Cells[i,j],1,ColArr[i+1]-ColArr[i]));
              //PrintXY(8,-1,Grid.Cells[1,i]);
              //PrintXY(40,-1,Grid.Cells[2,i]);
            end;
        PrintNewline;
      end;
  if Drucker.PrintNr>0 then Drucker.Printnewpage;
  Drucker.Preview;
  Drucker.Free;
end;

end.

