unit uMethodenManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uMethode, dMethode;

type
  TMethodenManager = class(TInterfacedObject)
  private
    fMethodeData: TMethodeData;
  public
    constructor Create(aOwner: TComponent);
    destructor Destroy; override;
    function FindMethode(aNummer: Integer; aMethode: TMethode): Boolean;
    property MethodeData: TMethodeData read fMethodeData;
  end;

var
  gMethodenManager: TMethodenManager;

implementation

{
************************************************************************************************************************************************************************************************************************************************* TMethodenManager *************************************************************************************************************************************************************************************************************************************************
}
constructor TMethodenManager.Create(aOwner: TComponent);
begin
  inherited Create;
  fMethodeData := TMethodeData.Create(aOwner);
end;

destructor TMethodenManager.Destroy;
begin
  FreeAndNil(fMethodeData);
  inherited Destroy;
end;

function TMethodenManager.FindMethode(aNummer: Integer; aMethode: TMethode): Boolean;
begin
  result := false;
  if MethodeData.LadeDaten(aNummer)
  then begin
    result := true;
    aMethode.Nummer := aNummer;
    aMethode.TextDEU.Text := MethodeData.MethodeQuery.FieldByName('VerfahrenExD').AsString;
    aMethode.TextEN.Text := MethodeData.MethodeQuery.FieldByName('VerfahrenExE').AsString;
    MethodeData.MethodeQuery.Close;
  end;//if
end;



end.
