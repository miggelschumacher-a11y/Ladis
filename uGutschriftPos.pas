unit uGutschriftPos;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragPos;

type
  TGutschriftPos = class(TAuftragPos)
  public
    constructor Create(aJahr, aKopfNummer: Integer); reintroduce;
  end;


implementation

uses uLafaktu;

{
************************************************************************************************************************************************************************************************************************************************** TGutschriftPos **************************************************************************************************************************************************************************************************************************************************
}
constructor TGutschriftPos.Create(aJahr, aKopfNummer: Integer);
begin
  inherited Create(aJahr,aKopfNummer,TLafaktuBelegTyp.laGutschrift);
  fFileStream := CreateFileStream(aJahr, aKopfNummer, TLafaktuBelegTyp.laGutschrift);
end;



end.
