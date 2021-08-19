unit uPbVersandFehler;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uFehler, JvDBUltimGrid;

type
  TPbVersandFehler = class(TFehler)
  public
    procedure Init(aGrid: TJvDBUltimGrid); override; stdcall;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TPbVersandFehler *************************************************************************************************************************************************************************************************************************************************
}
procedure TPbVersandFehler.Init(aGrid: TJvDBUltimGrid);
var
 i : integer;
begin
  for I := 0 to aGrid.Columns.Count - 1
  do begin
    if (aGrid.Columns[i].FieldName = ('ID'))
    or (aGrid.Columns[i].FieldName = ('DateinameLangePB_PDF'))
    then aGrid.Columns[i].Visible := false;
  end;//for
end;




end.
