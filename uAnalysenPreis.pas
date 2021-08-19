unit uAnalysenPreis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uModulPreis,
  System.Generics.Collections, System.Generics.Defaults ;

type
  TAnalysenPreis = class(TModulPreis)
  private
    fAnalysenBezeichnung: string;
    fAnalyseNr: Integer;
  public
    constructor Create(aAnalyseNr: Integer; const aAnalysenBezeichnung: string; aLadisSatzNr: Integer);
    property AnalysenBezeichnung: string read fAnalysenBezeichnung write fAnalysenBezeichnung;
    property AnalyseNr: Integer read fAnalyseNr write fAnalyseNr;
  end;

  TAnalysenPreisListe = class(TList<IModulPreis>)
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TAnalysenPreis **************************************************************************************************************************************************************************************************************************************************
}
constructor TAnalysenPreis.Create(aAnalyseNr: Integer; const aAnalysenBezeichnung: string; aLadisSatzNr: Integer);
begin
  inherited Create;
  fAnalysenBezeichnung := aAnalysenBezeichnung;
  fAnalyseNr := aAnalyseNr;
  fLadisSatzNr := aLadisSatzNr;
end;



end.
