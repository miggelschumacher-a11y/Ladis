unit uNummernliste;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms,
  System.Generics.Collections, System.Generics.Defaults, Dialogs;

type
  TNummernliste = class(TList<Int64>)
  private
    fMaxAnzahl: Int64;
  public
    constructor Create(aMaxAnzahl: Int64 = MaxInt);
    property MaxAnzahl: Int64 read fMaxAnzahl write fMaxAnzahl;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TNummernliste ***************************************************************************************************************************************************************************************************************************************************
}
constructor TNummernliste.Create(aMaxAnzahl: Int64 = MaxInt);
begin
  inherited Create;
  fMaxAnzahl := aMaxAnzahl;
end;




end.
