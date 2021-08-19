unit uGutschrift;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragKopf, uBasisList;

type
  TGutschriftKopf = class(TAuftragKopf)
  public
    function GetBelegTyp: Char; override; stdcall;
  end;

  TGutschriftList = class(TBasisList<TGutschriftKopf>)
  end;


implementation

uses
  uLafaktu;

{
************************************************************************************************************************************************************************************************************************************************* TGutschriftKopf **************************************************************************************************************************************************************************************************************************************************
}
function TGutschriftKopf.GetBelegTyp: Char;
begin
  result := TLafaktu.cGutschrift;
end;



end.
