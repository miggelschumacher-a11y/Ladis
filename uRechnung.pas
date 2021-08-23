unit uRechnung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragKopf, uBasisList;

type
  TRechnungKopf = class(TAuftragKopf)
  public
    function GetBelegTyp: AnsiChar; override; stdcall;
  end;

  TRechnungList = class(TBasisList<TRechnungKopf>)
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TRechnungKopf ***************************************************************************************************************************************************************************************************************************************************
}

uses uLafaktu;

function TRechnungKopf.GetBelegTyp: AnsiChar;
begin
  result := TLafaktu.cRechnung;
end;



end.
