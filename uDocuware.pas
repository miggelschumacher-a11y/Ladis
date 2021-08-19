unit uDocuware;

interface

uses
  Typen, Druck1, uDocuwarePara;

const
  cFileCabinetName = 'Intertek Labor Bremen';

type
  IDocuware = interface(IInterface)
    function GetDocuwareText(aDocuwarePara: TDocuwarePara): string; stdcall;
    function PrepForDocuware(aDocuwarePara: TDocuwarePara): Boolean;
  end;

  TDocuware = class(TInterfacedObject, IDocuware)
  public
    function GetDocuwareText(aDocuwarePara: TDocuwarePara): string; stdcall;
    function GetDocuwareTypStr: string; virtual; abstract;
    function PrepForDocuware(aDocuwarePara: TDocuwarePara): Boolean; virtual;
    class function StaticGetToDocuwareText(aDocuwarePara: TDocuwarePara; aProbe: Probentype): string; static;
    class procedure StaticPrepForDocuware(aDocuwarePara: TDocuwarePara); static;
  end;

implementation

uses
  uDocuwarePruefauftrag,
  uDocuwareProbenbegleitschein,
  uDocuwarePruefbericht,
  uDocuwareTyp,
  SysUtils, JclStrings, Calls, Sonstig,  gtPDFPrinter, gtPDFDoc;


{
**************************************************************************************************************************************************************************************************************************************************** TDocuware *****************************************************************************************************************************************************************************************************************************************************
}
function TDocuware.GetDocuwareText(aDocuwarePara: TDocuwarePara): string;
begin
 result :=   '<dwControl:FileCabinet name=''Intertek Labor Bremen''/>'
           + '<dwControl:Field dbName=''VERSION'' type=''Text'' value=''aktuell''/>'
           + '<dwControl:Field dbName=''DOCUMENT_TYPE'' type=''Text'' value=' + StrDoubleQuote(GetDocuwareTypStr()) + '/>'
           + '<dwControl:Field dbName=''HERKUNFT'' type=''Text'' value=''druck''/>'
           + '<dwControl:Field dbName=''PI_NUMMER'' type=''Text'' value=' + StrDoubleQuote(GetPiKey(aDocuwarePara.LadisProbe.PIDat,aDocuwarePara.LadisProbe.PILfd)) + '/>'
           + '<dwControl:Field dbName=''PA_NUMMER'' type=''Text'' value=' + StrDoubleQuote(aDocuwarePara.PaNr) + '/>'
           + '<dwControl:Field dbName=''DATE'' type=''Date'' value='+ StrDoubleQuote(DatumStri(aDocuwarePara.LadisProbe.PIDat)) +'/>';
end;

function TDocuware.PrepForDocuware(aDocuwarePara: TDocuwarePara): Boolean;
var
  st : string;
begin
  result := false;
  if (aDocuwarePara.Drucker.PrintPageNr <> 1) then
  begin
    exit;
  end;

  aDocuwarePara.Drucker.SetSchrift(6,0,0,'DWControl');
  aDocuwarePara.Drucker.SetFarbe(255);
  aDocuwarePara.Drucker.PrintXY(10,18,GetDocuwareText(aDocuwarePara) );
  result := true;
end;

class function TDocuware.StaticGetToDocuwareText(aDocuwarePara: TDocuwarePara; aProbe: Probentype): string;
var
  mDocuware : IDocuware;
begin
  case aDocuwarePara.DocuwareTyp of
    uDocuwareTyp.dwtPruefauftrag: mDocuware := TDocuwarePruefauftrag.Create;
    else
      exit;
  end;

  result := mDocuware.GetDocuwareText(aDocuwarePara);
end;

class procedure TDocuware.StaticPrepForDocuware(aDocuwarePara: TDocuwarePara);
var
  mDocuware : IDocuware;
begin
  case aDocuwarePara.DocuwareTyp of
    uDocuwareTyp.dwtPruefauftrag: mDocuware := TDocuwarePruefauftrag.Create;
    uDocuwareTyp.dwtProbenbegleitschein: mDocuware := TDocuwareProbenbegleitschein.Create;
    uDocuwareTyp.dwtPruefbericht: mDocuware := TDocuwarePruefbericht.Create;

    else
      exit;
  end;

  mDocuware.PrepForDocuware(aDocuwarePara);
end;


end.
