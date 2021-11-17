unit uProbeDruckPBG;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbe, uAnalyseDB, Typen;

type
  TProbeDruckPBG = class(TProbe)
  private
    fAnalyseDB: TAnalyseDB;
  public
    constructor Create(const aConString: string);
    destructor Destroy; override;
    function PruefDruckPBG(aLadisProbe: ProbenType): Boolean;
    class function StaticPruefDruckPBG(const aConString: string; aLadisProbe: ProbenType): Boolean; static;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TProbeDruckPBG **************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeDruckPBG.Create(const aConString: string);
begin
  inherited Create;
  fAnalyseDB := TAnalyseDB.Create(aConString);
end;

destructor TProbeDruckPBG.Destroy;
begin
  FreeAndNil(fAnalyseDB);
  inherited Destroy;
end;

function TProbeDruckPBG.PruefDruckPBG(aLadisProbe: ProbenType): Boolean;
var
  I: Integer;
begin
  result := true;
  for i:=1 to MaxPruefAuftrag
  do begin
    if (aLadisProbe.PruefAuftrag[i].Art > 0)
    and (fAnalyseDB.ProbenPBG(aLadisProbe.PruefAuftrag[i].Art) <= 0)
    then begin
      result := false;
      exit;
    end; //for
  end;//for
end;

class function TProbeDruckPBG.StaticPruefDruckPBG(const aConString: string; aLadisProbe: ProbenType): Boolean;
var
  mProbeDruckPBG : TProbeDruckPBG;
begin
  mProbeDruckPBG := TProbeDruckPBG.Create(aConString);
  try
    result := mProbeDruckPBG.PruefDruckPBG(aLadisProbe);
  finally
    mProbeDruckPBG.Free;
  end;
end;



end.
