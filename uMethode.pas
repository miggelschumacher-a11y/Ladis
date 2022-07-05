unit uMethode;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisList, Typen;

type
  TMethode = class(TInterfacedObject)
  private
    fNummer: Integer;
    fTextDEU: TStringList;
    fTextEn: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    property Nummer: Integer read fNummer write fNummer;
    property TextDEU: TStringList read fTextDEU write fTextDEU;
    property TextEn: TStringList read fTextEn write fTextEn;
  end;

  TMethodenListe = class(TBasisList<TMethode>)
  end;


implementation

{
***************************************************************************************************************************************************************************************************************************************************** TMethode *****************************************************************************************************************************************************************************************************************************************************
}
constructor TMethode.Create;
begin
  inherited Create;
  fTextEN := TStringList.Create();
  fTextDEU := TStringList.Create();
end;

destructor TMethode.Destroy;
begin
  FreeAndNil(fTextDEU);
  FreeAndNil(fTextEN);
  inherited Destroy;
end;



end.
