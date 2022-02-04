unit uGutschrift;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLafaktu, uAuftragKopf, uBasisList;

type
  TGutschriftKopf = class(TAuftragKopf)
  public
    function GetBelegTyp: AnsiChar; override; stdcall;
    function CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf; override;
  end;

  TGutschriftList = class(TBasisList<TGutschriftKopf>)
  end;


implementation



{
************************************************************************************************************************************************************************************************************************************************* TGutschriftKopf **************************************************************************************************************************************************************************************************************************************************
}
function TGutschriftKopf.CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf;
begin
  result := TGutschriftKopf.Create(aJahr);
end;

function TGutschriftKopf.GetBelegTyp: AnsiChar;
begin
  result := TLafaktu.cGutschrift;
end;



end.
