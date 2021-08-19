unit uDocuwarePruefbericht;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDocuware;

type
  TDocuwarePruefbericht = class(TDocuware)
  public
    function GetDocuwareTypStr: string; override;
  end;


implementation

{
********************************************************************************************************************************************************************************************************************************************** TDocuwarePruefbericht ***********************************************************************************************************************************************************************************************************************************************
}
function TDocuwarePruefbericht.GetDocuwareTypStr: string;
begin
  result := 'Prüfbericht';
end;



end.
