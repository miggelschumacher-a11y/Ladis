unit uAnsprechpartner;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, Typen;

type
  TAnsprechpartner = class(TInterfacedObject)
  private
    fKundeNr: Integer;
    fLadisAnsprechPartner: TLadisAnsprechPartner;
  public
    constructor Create(const aLadisAnsprechPartner: TLadisAnsprechPartner; aKundeNr: Integer); reintroduce;
    property KundeNr: Integer read fKundeNr;
    property LadisAnsprechPartner: TLadisAnsprechPartner read fLadisAnsprechPartner write fLadisAnsprechPartner;
  end;

  TAnsprechpartnerListe = class(TObjectList<TAnsprechpartner>)
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TAnsprechpartner *************************************************************************************************************************************************************************************************************************************************
}
constructor TAnsprechpartner.Create(const aLadisAnsprechPartner: TLadisAnsprechPartner; aKundeNr: Integer);
begin
  fLadisAnsprechPartner := aLadisAnsprechPartner;
  fKundeNr := aKundeNr;
end;



end.
