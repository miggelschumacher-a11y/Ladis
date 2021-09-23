unit uPB_PDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uPDF, uProbenAnalyse;

type
  TPB_PDF = class(TPDFdm)
  public
    class procedure StaticSetIdentData(aCanvas: TCanvas; aIdentData: IBasisProbenAnalyse); static;
  end;


implementation

uses Typen;

{
***************************************************************************************************************************************************************************************************************************************************** TPB_PDF ******************************************************************************************************************************************************************************************************************************************************
}
class procedure TPB_PDF.StaticSetIdentData(aCanvas: TCanvas; aIdentData: IBasisProbenAnalyse);
var
  mWirkstoffPDF: TPB_PDF;
begin
  mWirkstoffPDF := TPB_PDF.Create(nil);
  try
    mWirkstoffPDF.SetIdentData(aCanvas,aIdentData, TDateiTyp.dtPruefberichtPDF);
  finally
    mWirkstoffPDF.Free;
  end;
end;



end.
