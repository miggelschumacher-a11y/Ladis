unit uLafaktuArtikel;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TArtikelpreis = class(TInterfacedObject)
  end;

  TArtikelPreisListe<TArtikelPreis> = class(TBaseList<TArtikelPreis>)
  end;

  TArtikel = class(TInterfacedObject)
  public
    Nummer: Integer;
    Kuerzel: string;
    Bezeichnung: string;
    Warengruppe: Word;
    Lieferant: Integer;
    VkPreis: TArtikelpreis;
    Einheit: string;
    MwstKz: Byte;
    GueltigVon: TDateTime;
    GueltigBis: TDateTime;
    Uebersicht: Byte;
    EanCode: string;
    AenderungsDatum: TDateTime;
    KontoInland: Integer;
    KontoEgAusland: Integer;
    KontoSoAusland: Integer;
    Kostenstelle: Integer;
    constructor Create;
    destructor Destroy; override;
  end;


implementation

{
***************************************************************************************************************************************************************************************************************************************************** TArtikel *****************************************************************************************************************************************************************************************************************************************************
}
constructor TArtikel.Create;
begin
  inherited Create;
  inherited Create;
  VkPreis := TNummernListe.Create(aMaxAnzahl);
end;

destructor TArtikel.Destroy;
begin
  FreeAndNil(VkPreis);
  inherited Destroy;
end;



end.
