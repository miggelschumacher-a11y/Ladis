unit uRechnung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLafaktu, uAuftragKopf, uBasisList;

type
  TRechnungKopf = class(TAuftragKopf)
  public
    function GetBelegTyp: AnsiChar; override; stdcall;
    function CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf; override;
  end;

  TRechnungList = class(TBasisList<TRechnungKopf>)
  end;


implementation



{
************************************************************************************************************************************************************************************************************************************************** TRechnungKopf ***************************************************************************************************************************************************************************************************************************************************
}
function TRechnungKopf.CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf;
begin
  result := TRechnungKopf.Create(aJahr);
end;

function TRechnungKopf.GetBelegTyp: AnsiChar;
begin
  result := TLafaktu.cRechnung;
end;



end.
