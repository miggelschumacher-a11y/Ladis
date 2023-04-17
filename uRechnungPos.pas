unit uRechnungPos;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragPos;

type
  TRechnungPos = class(TAuftragPos)
  public
    constructor Create(aJahr, aKopfNummer: Integer); reintroduce;
  end;


implementation


uses uLafaktuDB, uLafaktu;

{
*************************************************************************************************************************************************************************************************************************************************** TRechnungPos ***************************************************************************************************************************************************************************************************************************************************
}
constructor TRechnungPos.Create(aJahr, aKopfNummer: Integer);
begin
  inherited Create(aJahr,aKopfNummer,TLafaktuBelegTyp.laRechnung);
  fFileStream := CreateFileStream(aJahr, aKopfNummer, TLafaktuBelegTyp.laRechnung);
end;



end.
