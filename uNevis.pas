unit uNevis;

interface

uses
  System.SysUtils, System.Classes, uExportToExcel, uPruefParaConst, uNevisConst;

type
  TNevisZeile = class(TInterfacedObject)
  private
    {{
    Stellt eine (Excel-)Zeile dar.
    Die Daten sind im Key-Value-Format in der Liste.
    Die Values-Namen sind entsprechend cNevisSpalten.
    Beispiel:
    fDaten.Values['Columna1'] := 'bla';
    fDaten.Values['Columna2'] := 'bla';
    ...
    }
    fDaten: TStringList;
  public
    constructor create; reintroduce;
    destructor destroy; override;
    procedure Clear;
    function Copy: TNevisZeile;
    procedure GetAllData(aData: TStringlist);
    function GetColumnData(aNevisSpalte: TNevisConst.TSpalten): string;
    procedure SetNevis(const aWert: string; aNevisSpalte: TNevisConst.TSpalten);
  end;

implementation

{
*************************************************************************************************************************************************************************************************************************************************** TNevisZeile ****************************************************************************************************************************************************************************************************************************************************
}
constructor TNevisZeile.create;
var
  I: TNevisConst.TSpalten;
begin
  inherited Create;
  fDaten := TStringlist.Create;
  // Alle Spalten initialsieren.
  for i := Low(TNevisConst.TSpalten) to High(TNevisConst.TSpalten) do
  begin
    fDaten.Values[TNevisConst.NevisSpalten[i]] := '';
  end;
end;

destructor TNevisZeile.destroy;
begin
  fDaten.Free;
  inherited;
end;

procedure TNevisZeile.Clear;
begin
  fDaten.Clear;
end;

function TNevisZeile.Copy: TNevisZeile;
begin
  result := TNevisZeile.create;
  GetAllData(result.fDaten);
end;

procedure TNevisZeile.GetAllData(aData: TStringlist);
begin
  aData.Assign(fDaten);
end;

function TNevisZeile.GetColumnData(aNevisSpalte: TNevisConst.TSpalten): string;
begin
  result := fDaten.Values[TNevisConst.NevisSpalten[aNevisSpalte]];
end;

procedure TNevisZeile.SetNevis(const aWert: string; aNevisSpalte: TNevisConst.TSpalten);
begin
  fDaten.Values[TNevisConst.NevisSpalten[aNevisSpalte]] := aWert;
end;


end.
