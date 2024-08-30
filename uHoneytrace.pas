unit uHoneytrace;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  THoneytraceKategorie = ( htkNoCreate, htkCreate);

  THoneytraceMessage = class(TObject)
  private
    fForce: Boolean;
    fKategorie: THoneytraceKategorie;
    fKundeNr: Integer;
  public
    constructor Create(aKategorie: THoneytraceKategorie; aForce: Boolean; aKundeNr: integer); reintroduce;
    property Force: Boolean read fForce write fForce;
    property Kategorie: THoneytraceKategorie read fKategorie write fKategorie;
    property KundeNr: Integer read fKundeNr write fKundeNr;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************ THoneytraceMessage ************************************************************************************************************************************************************************************************************************************************
}
constructor THoneytraceMessage.Create(aKategorie: THoneytraceKategorie; aForce: Boolean; aKundeNr: integer);
begin
  Kategorie := aKategorie;
  Force := aForce;
  KundeNr := aKundeNr;
end;



end.
