unit uNummernliste;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms,
  System.Generics.Collections, System.Generics.Defaults, Dialogs;

type
  TNummernliste = class(TList<Integer>)
  private
    fMaxAnzahl: Integer;
  public
    constructor Create(aMaxAnzahl: Integer = MaxInt);
    property MaxAnzahl: Integer read fMaxAnzahl write fMaxAnzahl;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TNummernliste ***************************************************************************************************************************************************************************************************************************************************
}
constructor TNummernliste.Create(aMaxAnzahl: Integer = MaxInt);
begin
  inherited Create;
  fMaxAnzahl := aMaxAnzahl;
end;




end.
