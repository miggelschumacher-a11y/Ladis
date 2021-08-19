unit uDocuwareProbenbegleitschein;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDocuware;

type
  TDocuwareProbenbegleitschein = class(TDocuware)
  public
    function GetDocuwareTypStr: string; override;
  end;


implementation

{
******************************************************************************************************************************************************************************************************************************************* TDocuwareProbenbegleitschein *******************************************************************************************************************************************************************************************************************************************
}
function TDocuwareProbenbegleitschein.GetDocuwareTypStr: string;
begin
  result := 'Probenbegleitschein';
end;



end.
