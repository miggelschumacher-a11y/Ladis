unit uStringlistEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TCopyToProc = procedure(sender : TObject) of object;

  TStringlistEx = class(TStringList)
  public
    destructor Destroy; override;
    procedure Clear; override;
    procedure Delete(aIndex : integer); override;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TStringlistEx ***************************************************************************************************************************************************************************************************************************************************
}
procedure TStringlistEx.Delete(aIndex : integer);
begin
  if Assigned(Objects[aIndex]) then
  begin
    Objects[aIndex].Free;
    Objects[aIndex] := nil;
  end;
  inherited;
end;

destructor TStringlistEx.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure TStringlistEx.Clear;
var
  i : integer;
begin
  for i := 0 to count-1 do
  begin
    if Assigned(Objects[i]) then
    begin
      Objects[i].Free;
      Objects[i] := nil;
    end;
  end;
  inherited Clear;
end;



end.
