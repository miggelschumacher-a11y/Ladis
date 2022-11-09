unit uArtikel;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList, Typen,
  System.Generics.Collections, System.Generics.Defaults;

type
  TArtikelpreis = class(TInterfacedObject)
  private
    fPreisInt64: Int64;
    fDigits: Word;
    function GetPreisExtended: Extended;
    procedure SetPreisExtended(Value: Extended);
  public
    constructor Create(aDigits: word = 5);
    property PreisExtended: Extended read GetPreisExtended write SetPreisExtended;
    property PreisInt64: Int64 read fPreisInt64 write fPreisInt64;
    property Digits: Word read fDigits write fDigits;
  end;

  TArtikelPreisListe = class(TBasisList<TArtikelPreis>)
  end;

  TArtikel = class(TInterfacedObject)
  private
    fLafaktuArtikel: ArtikelType;
    function GetAenderungsDatum: TDateTime;
    function GetBezeichnung: string;
    procedure SetAenderungsDatum(const Value: TDateTime);
    procedure SetBezeichnung(const Value: string);
    function GetGueltigBisAsTTag: TTag;
    procedure SetGueltigBisAsTTag(const Value: TTag);
    function GetGueltigBisAsDatetime: TDateTime;
    procedure SetGueltigBisAsDatetime(Value: TDateTime);
  public
    Nummer: Integer;
    Kuerzel: string;
    Warengruppe: Word;
    Lieferant: Integer;
    VkPreisListe: TArtikelPreisListe;
    Einheit: string;
    MwstKz: Byte;
    GueltigVon: TDateTime;
    Uebersicht: Byte;
    EanCode: string;
    KontoInland: Integer;
    KontoEgAusland: Integer;
    KontoSoAusland: Integer;
    Kostenstelle: Integer;
    constructor Create;
    destructor Destroy; override;
    property AenderungsDatum: TDateTime read GetAenderungsDatum write SetAenderungsDatum;
    property Bezeichnung: string read GetBezeichnung write SetBezeichnung;
    property LafaktuArtikel: ArtikelType read fLafaktuArtikel write fLafaktuArtikel;
    property GueltigBisAsTTag: TTag read GetGueltigBisAsTTag write SetGueltigBisAsTTag;
    property GueltigBisAsDatetime: TDateTime read GetGueltigBisAsDatetime write SetGueltigBisAsDatetime;
  end;

  TArtikelListe = class(TBasisList<TArtikel>)
  public
    type
      TSortBezeichnung = class(TComparer<TArtikel>)
      public
        function Compare(const aArtikel1, aArtikel2: TArtikel): Integer; override;
      end;

  end;


implementation

uses
  Sonstig,Math,uConvertDatum;

{
************************************************************************************************************************************************************************************************************************************************** TArtikelpreis ***************************************************************************************************************************************************************************************************************************************************
}
constructor TArtikelpreis.Create(aDigits: word = 5);
begin
  inherited Create;
  fDigits := aDigits;
end;

function TArtikelpreis.GetPreisExtended: Extended;
begin
  result := fPreisInt64 / Max(Digits,1);
end;

procedure TArtikelpreis.SetPreisExtended(Value: Extended);
begin
  fPreisInt64 := System.Round(RoundTo(Value,fDigits) * Max(fDigits,1));
end;

{
***************************************************************************************************************************************************************************************************************************************************** TArtikel *****************************************************************************************************************************************************************************************************************************************************
}
constructor TArtikel.Create;
begin
  inherited Create;
  VkPreisListe := TArtikelPreisListe.Create();
end;

destructor TArtikel.Destroy;
begin
  FreeAndNil(VkPreisListe);
  inherited Destroy;
end;

function TArtikel.GetAenderungsDatum: TDateTime;
begin
  result := LafaktuArtikel.Aenderungsdat;
end;

function TArtikel.GetBezeichnung: string;
begin
  Result := Strip(LafaktuArtikel.Bezeichnung);
end;

function TArtikel.GetGueltigBisAsDatetime: TDateTime;
begin
  result := TConvertdatum.StaticIntDateToDateTime(fLafaktuArtikel.GueltigBis);
end;

function TArtikel.GetGueltigBisAsTTag: TTag;
begin
  Result := fLafaktuArtikel.GueltigBis;
end;

procedure TArtikel.SetAenderungsDatum(const Value: TDateTime);
begin
  fLafaktuArtikel.Aenderungsdat := Value;
end;

procedure TArtikel.SetBezeichnung(const Value: string);
begin
  SetStr(Value, fLafaktuArtikel.Bezeichnung, Length(Value));
end;

procedure TArtikel.SetGueltigBisAsDatetime(Value: TDateTime);
begin
  fLafaktuArtikel.GueltigBis := TConvertDatum.Static_DbDateStrToInt(FormatDateTime('dd.mm.yyyy',Value),'.');
end;

procedure TArtikel.SetGueltigBisAsTTag(const Value: TTag);
begin
  fLafaktuArtikel.GueltigBis := Value;
end;

{
****************************************************************************************************************************************************************************************************************************************** TArtikelListe.TSortBezeichnung ******************************************************************************************************************************************************************************************************************************************
}
function TArtikelListe.TSortBezeichnung.Compare(const aArtikel1, aArtikel2: TArtikel): Integer;
begin
  result := CompareStr( aArtikel1.Bezeichnung, aArtikel2.Bezeichnung);
end;



end.
