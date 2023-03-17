unit uAutoPruefbericht;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisAutoAction, uAutoPrint, Printers;

type
  TAutoPruefbericht = class(TBasisAutoAction, IAutoPrint)
  public
    procedure Execute(aPara: TAutoActionPara); override; stdcall;
    procedure DoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutosaveOrdner, aAutosaveDatei: string); stdcall;
  end;


implementation

uses
  Probe2;

{
************************************************************************************************************************************************************************************************************************************************ TAutoPruefbericht *************************************************************************************************************************************************************************************************************************************************
}
procedure TAutoPruefbericht.DoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutosaveOrdner, aAutosaveDatei: string);
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

procedure TAutoPruefbericht.Execute(aPara: TAutoActionPara);
begin
end;




end.
