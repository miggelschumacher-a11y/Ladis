unit uGutschrift;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragKopf, uBasisList;

type
  TGutschriftKopf = class(TAuftragKopf)
  public
    function GetBelegTyp: AnsiChar; override; stdcall;
  end;

  TGutschriftList = class(TBasisList<TGutschriftKopf>)
  end;


implementation

uses
  uLafaktu;

{
************************************************************************************************************************************************************************************************************************************************* TGutschriftKopf **************************************************************************************************************************************************************************************************************************************************
}
function TGutschriftKopf.GetBelegTyp: AnsiChar;
begin
  result := TLafaktu.cGutschrift;
end;



end.
