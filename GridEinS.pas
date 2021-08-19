{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Werten per Tabelle, definieren im Aufrufprogramm}

unit GridEinS;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,
  Sonstig, Calls, NetzIO, Grids, ExtCtrls;

type
  TGridSprache = class(TForm)
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    InfoLabel: TLabel;
    Grid: TStringGrid;
    DrButton: TSpeedButton;
    Suchwort: TEdit;
    Label1: TLabel;
    SuchButton: TButton;
    SuchArt: TRadioGroup;
    procedure SetAnzahl(mx:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbrechen(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure SuchButtonClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
  private
    { Private-Deklarationen }
    MerkHint : TNotifyEvent;
    mxAnz : integer;
  public
    { Public-Deklarationen }
    Ergebnis : integer;
  end;


implementation

{$R *.DFM}

uses Funktion, Druck1;

procedure TGridSprache.SetAnzahl(mx:integer);
begin
  Grid.RowCount:=mx+1;
  mxAnz:=mx;
  FormResize(nil);
end;

procedure TGridSprache.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Visible:=false;   // wird per showmodal angezeigt...

  Ergebnis:=0;
end;

procedure TGridSprache.Fertig(Sender: TObject);
begin
  Ergebnis:=1;
  Close;
end;

procedure TGridSprache.Abbrechen(Sender: TObject);
begin
  Ergebnis:=0;
  Close;
end;

procedure TGridSprache.FormClose(Sender: TObject;
                                 var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
  Action:=caHide;
end;

procedure TGridSprache.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TGridSprache.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1528:Werte eingeben'));
end;

procedure TGridSprache.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
  Application.OnHint:=nil;
end;

procedure TGridSprache.DrButtonClick(Sender: TObject);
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

procedure TGridSprache.SuchButtonClick(Sender: TObject);
var i,k : integer;
    st : string;
begin
  st:=Ups(Suchwort.Text);
  if Length(st)=0 then exit;
  i:=Grid.Row+1;
  if SuchArt.ItemIndex=0
    then k:=2
    else k:=3;
  while i<mxAnz do
    begin
      if Pos(st,Ups(Grid.Cells[k,i]))>0
        then
          begin
            Grid.Row:=i;
            if i>Grid.TopRow+20
              then Grid.TopRow:=i-10;
            Grid.Col:=k;
            ActiveControl:=Grid;
            exit;
          end
        else i:=i+1;
    end;
  beep;
  ActiveControl:=Grid;
end;

procedure TGridSprache.FormResize(Sender: TObject);
begin
  Grid.Width:=ClientWidth-Grid.Left*2;
  Grid.Height:=ClientHeight-100;
  OkButton.Top:=Grid.Height+Grid.Top+8;
  ErrButton.Top:=OkButton.Top;
  SuchButton.Top:=OkButton.Top;
  Suchwort.Top:=OkButton.Top;
  SuchArt.Top:=OkButton.Top-5;
  Label1.Top:=OkButton.Top+3;
  DrButton.Top:=OkButton.Top;
  ErrButton.Left:=ClientWidth-ErrButton.Width-8;
  OkButton.Left:=ErrButton.Left-OkButton.Width-8;
end;

end.

