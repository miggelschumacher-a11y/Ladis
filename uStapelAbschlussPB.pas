unit uStapelAbschlussPB;

interface

uses
  uStapelVerarbeitung, SysUtils, Forms, System.Classes, Dialogs, dHeristo;

type
  TStapelAbschlussPB = class;
  TStapelAbschlussPBFn = procedure (aPI : TStrings; aStapelVerarbeitungF: TStapelAbschlussPB) of Object;

  TStapelAbschlussPB = class(TStapelVerarbeitungF)
  private
    FprpStapelAbschlussPBFn: TStapelAbschlussPBFn;
  protected
     procedure Abarbeiten();override;
  public
    constructor CreateStapelAbschlussPB(aOwner : TComponent);
    class procedure DoScan(aStapelAbschlussPBFn : TStapelAbschlussPBFn);
    property prpStapelAbschlussPBFn : TStapelAbschlussPBFn read FprpStapelAbschlussPBFn write FprpStapelAbschlussPBFn;
  end;

implementation

procedure TStapelAbschlussPB.Abarbeiten;
var
  i : Integer;
begin
  try
    Enabled := false;
    if not Assigned(prpStapelAbschlussPBFn)then
    begin
      MessageDlg(Format('"%s" -> "prpStapelVerarbeitungFn" nicht gesetzt!',[ClassName]),mtWarning,[mbOk],0);
      Exit;
    end;

    ProgressBar1.Max := mmScan.Lines.Count;
    prpStapelAbschlussPBFn(mmScan.Lines,self);
    { TODO -cHeristo : Heristo-Versand sofort nach Abschluﬂ in einer Email? }
   // THeristoData.Versenden();
    ProgressBar1.Position := ProgressBar1.Position + 1;
    mmScan.Clear;
  finally
    BringToFront;
    Enabled := true;
    mmFehler.Enabled := getScanLines = 0;
    mmErfolg.Enabled := mmFehler.Enabled;
    ProgressBar1.Position := 0;
    prpAmAbarbeiten := false;
  end;
end;

constructor TStapelAbschlussPB.CreateStapelAbschlussPB(aOwner : TComponent);
begin
  inherited Create(aOwner);
  Caption := 'PB-Abschliessen per Scanner';
end;

class procedure TStapelAbschlussPB.DoScan(aStapelAbschlussPBFn : TStapelAbschlussPBFn);
var
  mStapelAbschlussPB : TStapelAbschlussPB;
begin
  mStapelAbschlussPB := TStapelAbschlussPB.CreateStapelAbschlussPB(nil);
  try
    mStapelAbschlussPB.prpStapelAbschlussPBFn := aStapelAbschlussPBFn;
    mStapelAbschlussPB.ShowForm;
  finally
    mStapelAbschlussPB.Free;
  end;
end;



end.
