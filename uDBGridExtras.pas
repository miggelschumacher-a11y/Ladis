unit uDBGridExtras;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, DBGrids, Vcl.Grids, JvDBGrid, Data.DB;

type
  TDBGridExtras = class(TObject)
  public
    class procedure StaticDrawRow(aDBGrid: TJvDBGrid; aRect: TRect; const aField: TField; aBrush: TColor; aState: TGridDrawState; aCheckBoxFieldNames: array of string; aMindActiveRow: Boolean = true); static;
    class procedure StaticDrawCheckBox(aDBGrid: TJvDBGrid; const aFieldname: string; const aField: TField; aRect: TRect); static;
    class function StaticGetRow(aDBGrid: TJvDBGrid; aRect: TRect): Integer; static;
  end;


implementation


{
************************************************************************************************************************************************************************************************************************************************** TDBGridExtras ***************************************************************************************************************************************************************************************************************************************************
}
class procedure TDBGridExtras.StaticDrawCheckBox(aDBGrid: TJvDBGrid; const aFieldname: string; const aField: TField; aRect: TRect);
const
  CtrlState: Array[Boolean] of Integer = (DFCS_BUTTONCHECK, DFCS_BUTTONCHECK or DFCS_CHECKED);
var
  mInflateRect : TRect;
begin
  if not Assigned(aField)
  or not Assigned(aDBGrid)
  or (aDBGrid.DataSource.DataSet.ControlsDisabled)
  then exit;

  if SameText(aField.FieldName,aFieldName)then begin
    mInflateRect := aRect;
    InflateRect(mInflateRect, -2, -2);
    DrawFrameControl(aDBGrid.Canvas.Handle, mInflateRect, DFC_BUTTON, CtrlState[Boolean(aField.AsInteger)]);
  end;
end;

class procedure TDBGridExtras.StaticDrawRow(aDBGrid: TJvDBGrid; aRect: TRect; const aField: TField; aBrush: TColor; aState: TGridDrawState; aCheckBoxFieldNames: array of string; aMindActiveRow: Boolean = true);
var
  I: Integer;
begin
  if not Assigned(aField) then
    exit;

  if aMindActiveRow
  and (StaticGetRow(aDBGrid, aRect) = aDBGrid.Row) then begin
    aDBGrid.Canvas.Brush.Color := aBrush;
    aDBGrid.DefaultDataCellDraw(aRect,aField,aState);
  end;

  for I := 0 to Length(aCheckBoxFieldNames) - 1 do begin
    if SameText(aCheckBoxFieldNames[i], aField.FieldName)then begin
      TDBGridExtras.StaticDrawCheckBox(aDBGrid, aField.FieldName, aField, aRect);
      exit;
    end;
  end;
end;

class function TDBGridExtras.StaticGetRow(aDBGrid: TJvDBGrid; aRect: TRect): Integer;
begin
  result := Trunc(aRect.Bottom/aDBGrid.RowsHeight) - 1;
end;




end.
