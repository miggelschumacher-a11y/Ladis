unit uDocuwarePruefauftrag;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDocuware,
  Druck1, Typen,uDocuwarePara;

type
  TDocuwarePruefauftrag = class(TDocuware)
  public
    function GetDocuwareTypStr: string; override;
  end;


implementation

uses
  Sonstig,Calls;

{
********************************************************************************************************************************************************************************************************************************************** TDocuwarePruefauftrag ***********************************************************************************************************************************************************************************************************************************************
}
function TDocuwarePruefauftrag.GetDocuwareTypStr: string;
begin
  result := 'Prüfauftrag';
end;



end.
