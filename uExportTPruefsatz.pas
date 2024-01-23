unit uExportTPruefsatz;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uExportParameter,uPruefSatz;

type
  TExportTPruefsatz = class(TPruefsatz)
  private
    fExportParameterList: TExportParameterList;
  public
    constructor Create(aPruefsatz: PruefType; aAnalyse: TAnalyse; aKunde: TKunde = nil); reintroduce;
    property ExportParameterList: TExportParameterList read fExportParameterList;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************ TExportTPruefsatz *************************************************************************************************************************************************************************************************************************************************
}
constructor TExportTPruefsatz.Create(aPruefsatz: PruefType; aAnalyse: TAnalyse; aKunde: TKunde = nil);
begin
  inherited Create(aPruefsatz, aAnalyse, aKunde);
  fExportParameterList := TExportParameterList.Create();
end;



end.
