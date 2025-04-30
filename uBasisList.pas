unit uBasisList;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults;

type
  TBasisList<TAnyObject> = class(TList<TAnyObject>)
  protected
    function Find(aSuchObjekt: TAnyObject; aFindList: TList<TAnyObject>; aSorter: TComparer<TAnyObject>; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
  end;


implementation

{
********************************************************************************************************************************************************************************************************************************************** TBasisList<TAnyObject> **********************************************************************************************************************************************************************************************************************************************
}
function TBasisList<TAnyObject>.Find(aSuchObjekt: TAnyObject; aFindList: TList<TAnyObject>; aSorter: TComparer<TAnyObject>; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mIndex : integer;
begin
  result := false;
  try
    if(not aSorted)then
      Sort(aSorter);

    // Ersten Startindex fuer die Suche bestimmen
    mIndex := aStartIndex;
    // Laenge des Such-Arrays setzen
    repeat
      // Ist der Suchwert in der Liste?
      if not TArray.BinarySearch<TAnyObject>(self.ToArray, aSuchObjekt, mIndex, aSorter, mIndex, self.count - mIndex) then
        // Der Suchwert ist nicht in der Liste
        exit;
      result := true;
      // Der Suchwert ist in der Liste.
      // Object mit dem Suchwert in die Ergebnis-Liste aufnehmen.
      aFindList.Add(self.Items[mIndex]);
      // Index um eins erhoehen.
      mIndex := mIndex + 1;
    until false;
  finally
    result := (aFindList.Count > 0);
  end;
end;



end.
