unit uAutoPrint;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Printers;

type
  //1 Silent-Print fuer PDFCreator
  //1 Silent-Print fuer PDFCreator
  TAutoPrint = class(TObject)
  public
    procedure DoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutosaveOrdner, aAutosaveDatei: string); virtual; stdcall; abstract;
    class procedure StaticDoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutosaveOrdner, aAutosaveDatei: string); stdcall;
  end;

  IAutoPrint = interface(IInterface)
    procedure DoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutosaveOrdner, aAutosaveDatei: string); stdcall;
  end;


implementation

{
**************************************************************************************************************************************************************************************************************************************************** TAutoPrint ****************************************************************************************************************************************************************************************************************************************************
}
class procedure TAutoPrint.StaticDoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutosaveOrdner, aAutosaveDatei: string);
var
  mAutoPrint: TAutoPrint;
begin
  mAutoPrint := TAutoPrint.Create();
  try
    mAutoPrint.DoAutoPrint(aPdfCreatorPrinter, aAutosaveOrdner, aAutosaveDatei);
  finally
    mAutoPrint.Free;
  end;
end;



end.
