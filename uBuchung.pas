unit uBuchung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults,  uBasisList;

type
  TBuchung = class(TInterfacedObject)
  private
    fExtraText: TStringlist;
    fGegenKonto: Integer;
    fKonto: Integer;
    fPosNr: Integer;
    fRgNr: Int64;
  public
    constructor Create;
    destructor Destroy; override;
    property ExtraText: TStringlist read fExtraText write fExtraText;
    property GegenKonto: Integer read fGegenKonto write fGegenKonto;
    property Konto: Integer read fKonto write fKonto;
    property PosNr: Integer read fPosNr write fPosNr;
    property RgNr: Int64 read fRgNr write fRgNr;
  end;

  TBuchListe = class(TBasisList<TBuchung>)
    type
      TSortRechnungNr = class(TComparer<TBuchung>)
        function Compare(const aBuchung1, aBuchung2: TBuchung): Integer; override;
      end;

  end;


implementation

{
***************************************************************************************************************************************************************************************************************************************************** TBuchung *****************************************************************************************************************************************************************************************************************************************************
}
constructor TBuchung.Create;
begin
  inherited Create;
  fExtraText := TStringList.Create();
end;

destructor TBuchung.Destroy;
begin
  FreeAndNil(fExtraText);
  inherited Destroy;
end;

{
******************************************************************************************************************************************************************************************************************************************** TBuchListe.TSortRechnungNr ********************************************************************************************************************************************************************************************************************************************
}
function TBuchListe.TSortRechnungNr.Compare(const aBuchung1, aBuchung2: TBuchung): Integer;
begin
  result := aBuchung1.RgNr - aBuchung2.RgNr;
  if(result = 0)
  then result := aBuchung1.PosNr - aBuchung2.PosNr;
end;



{ TBuchListe.TSortRechnungNr }

end.
