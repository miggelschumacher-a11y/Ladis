unit uPruefsatzListeEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, uPruefSatz;

type
  TPruefsatzListeEx = class(TStringList)
  public
    constructor Create; reintroduce;
    function Add(aLadisPruefsatz: PruefType; aLadisAnalyse: AnalyseType): Integer; reintroduce; overload;
    function Add(aPruefsatz: TPruefsatz): Integer; reintroduce; overload;
    class function MakeKey(aLadisPruefsatz: PruefType): string; overload; static;
    class function MakeKey(aPruefsatz: TPruefsatz): string; overload; static;
    procedure Remove(aLadisPruefsatz: PruefType); reintroduce; overload;
    procedure Remove(aPruefsatz: TPruefsatz); reintroduce; overload;
  end deprecated 'Verwende TPruefsatzListe';


implementation

uses
  Calls, uAnalyse;

{
************************************************************************************************************************************************************************************************************************************************ TPruefsatzListeEx *************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefsatzListeEx.Create;
begin
  inherited Create;
  Sorted := true;
  Duplicates := TDuplicates.dupIgnore;
end;

function TPruefsatzListeEx.Add(aLadisPruefsatz: PruefType; aLadisAnalyse: AnalyseType): Integer;
begin
  result := AddObject(TPruefsatzListeEx.MakeKey(aLadisPruefsatz), TPruefsatz.Create(aLadisPruefsatz, TAnalyse.Create(aLadisAnalyse)))
end;

function TPruefsatzListeEx.Add(aPruefsatz: TPruefsatz): Integer;
begin
  result := AddObject(TPruefsatzListeEx.MakeKey(aPruefsatz.LadisPruefsatz), aPruefsatz)
end;

class function TPruefsatzListeEx.MakeKey(aLadisPruefsatz: PruefType): string;
begin
  result := TPruefsatz.StaticGetPI(aLadisPruefsatz) + '-' + IntToStr(aLadisPruefsatz.ULfd);
end;

class function TPruefsatzListeEx.MakeKey(aPruefsatz: TPruefsatz): string;
begin
  result := TPruefsatz.StaticGetPI(aPruefsatz) + '-' + IntToStr(aPruefsatz.LadisPruefsatz.ULfd);
end;

procedure TPruefsatzListeEx.Remove(aLadisPruefsatz: PruefType);
var
  mIndex : integer;
begin
  repeat
    mIndex := IndexOf(TPruefsatzListeEx.MakeKey(aLadisPruefsatz));
    if(mIndex > -1)then
    begin
      if Assigned(Objects[mIndex]) then
        Objects[mIndex].Free;
      Delete(mIndex);
    end;
  until mIndex < 0;
end;

procedure TPruefsatzListeEx.Remove(aPruefsatz: TPruefsatz);
begin
  Remove(aPruefsatz.LadisPruefsatz);
end;

end.
