unit uPruefsatzPara;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uStringlistEx, uPruefSatz;

const
  cPatchedParameter = 'PatchedParameter';

type
  TPruefsatzPara = class(TInterfacedObject)
  private
    fParameter: TStringlistEx;
    fPatchedParameter: TStringlistEx;
    fPruefsatz: TPruefsatz;
  public
    constructor Create(aPruefsatz: TPruefsatz); reintroduce;
    destructor Destroy; override;
    procedure AddParameter(const aParameter: string);
    function Copy: TPruefsatzPara;
    procedure SetPatchValue(const aParameter, aValue: string);
    property Parameter: TStringlistEx read fParameter;
    property PatchedParameter: TStringlistEx read fPatchedParameter;
    property Pruefsatz: TPruefsatz read fPruefsatz;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TPruefsatzPara **************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefsatzPara.Create(aPruefsatz: TPruefsatz);
begin
  inherited Create;
  fPruefsatz := aPruefsatz.Copy;
  fParameter := TStringlistEx.Create;
  fParameter.Sorted := true;
  fParameter.Duplicates := TDuplicates.dupIgnore;
  fPatchedParameter := TStringlistEx.Create;
end;

destructor TPruefsatzPara.Destroy;
begin
  FreeAndNil(fPruefsatz);
  FreeAndNil(fPatchedParameter);
  FreeAndNil(fParameter);
  inherited Destroy;
end;

procedure TPruefsatzPara.AddParameter(const aParameter: string);
begin
  fParameter.Add(aParameter);
  SetPatchValue(aParameter, '');
end;

function TPruefsatzPara.Copy: TPruefsatzPara;
var
  i, mIndex : integer;
  mParameterList : TStringlistEx;
begin
  result := TPruefsatzPara.Create(self.Pruefsatz.Copy);
  for I := 0 to self.fParameter.Count-1 do
  begin
    if Assigned(self.fParameter.Objects[i]) then
    begin
      mParameterList := TStringlistEx.Create;
      mParameterList.Assign(TStringlistEx(self.fParameter.Objects[i]));
      result.Parameter.AddObject(self.fParameter[i], mParameterList);
    end
    else
      result.Parameter.Add(self.fParameter[i]);
  end;// for

  for I := 0 to self.fPatchedParameter.Count-1 do
  begin
    if Assigned(self.fPatchedParameter.Objects[i]) then
    begin
      mParameterList := TStringlistEx.Create;
      mParameterList.Assign(TStringlistEx(self.fPatchedParameter.Objects[i]));
      result.Parameter.AddObject(self.fPatchedParameter[i], mParameterList);
    end
    else
      result.Parameter.Add(fPatchedParameter[i]);
  end;// for
end;

procedure TPruefsatzPara.SetPatchValue(const aParameter, aValue: string);
begin
  PatchedParameter.Values[aParameter] := aValue;
end;



end.
