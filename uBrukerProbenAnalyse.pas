unit uBrukerProbenAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse, uProbenAnalysePDF;
type
  TBrukerProbenAnalyse = class(TInterfacedObject)
  end;

  TBrukerFehlerFn = reference to procedure(aFehlerListe: TStringlist);
  TBrukerOkFn = reference to procedure;

  {{
  22.11.2021
  PBA -> Proben-Analyse
  Wird zur Erstellung der PDF verwendet.
  }
  TBrukerPBA = class(TProbenAnalysePDF, IProbenAnalysePDF)
  public
    constructor Create(const aName: string; aAnalyseNr: Integer; aPB, aPI: LongWord; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer); reintroduce;
    function CopyAnalysePDF: IProbenAnalysePDF; override;
  end;


implementation

{
**************************************************************************************************************************************************************************************************************************************************** TBrukerPBA ****************************************************************************************************************************************************************************************************************************************************
}
constructor TBrukerPBA.Create(const aName: string; aAnalyseNr: Integer; aPB, aPI: LongWord; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
begin
  inherited Create(0, //ID
                   false, //aInPBeinbinden,
                   aName, aAnalyseNr, aPB, aPI, aPbVersion, aUlfd, aKundeNr, aPA);
end;

function TBrukerPBA.CopyAnalysePDF: IProbenAnalysePDF;
begin
  result := TBrukerPBA.Create(Name, AnalyseAsInt, PB, PI, PbVersion, Ulfd, KundeNr, PA );
end;



end.
