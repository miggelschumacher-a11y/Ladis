unit uPaketPreis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uModulPreis,
  System.Generics.Collections, System.Generics.Defaults;
type
  TPaketPreis = class(TModulPreis)
  private
    fPaketBezeichnung: string;
    fPaketNr: Integer;
  public
    constructor Create(aPaketNr: Integer; const aPaketBezeichnung: string; aLadisSatzNr: Integer = 0);
    function ErzeugeModulPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis; override;
    property PaketBezeichnung: string read fPaketBezeichnung write fPaketBezeichnung;
    property PaketNr: Integer read fPaketNr write fPaketNr;
  end;

  TPaketPreisListe = class(TObjectList<TPaketPreis>)
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TPaketPreis ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPaketPreis.Create(aPaketNr: Integer; const aPaketBezeichnung: string; aLadisSatzNr: Integer = 0);
begin
  inherited Create;
  fLadisSatzNr := aLadisSatzNr;
  fPaketBezeichnung := aPaketBezeichnung;
  fLadisSatzNr := 0;
  fPaketNr := aPaketNr;
end;

function TPaketPreis.ErzeugeModulPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis;
begin
  result := TPaketPreis.Create(aNummer,aBezeichnung, aLadisSatzNr);
end;



end.
