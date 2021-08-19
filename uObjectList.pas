unit uObjectList;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections;

type
  TObjectList = class(TList<TObject>)
    destructor destroy; override;
    procedure clear; reintroduce;
    procedure delete(aIndex : integer); reintroduce;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TObjectList ****************************************************************************************************************************************************************************************************************************************************
}
destructor TObjectList.destroy;
begin
  clear;
end;{ TObjectList.destroy }

procedure TObjectList.clear;
begin
  while(count > 0) do
  begin
    delete(0);
  end;
  inherited;
end;{ TObjectList.clear }

procedure TObjectList.delete(aIndex : integer);
begin
  items[aIndex].Free;
  items[aIndex] := nil;
  inherited;
end;{ TObjectList.delete }



end.
