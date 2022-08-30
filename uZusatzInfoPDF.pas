unit uZusatzInfoPDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPDF,
  Typen;

type
  TZusatzInfoPDF = class(TPDFdm)
  private
    fDateinamePDF: string;
  protected
    procedure Init; override;
  public
    function GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean; override;
    property DateinamePDF: string read fDateinamePDF write fDateinamePDF;
  end;


implementation


{
************************************************************************************************************************************************************************************************************************************************** TZusatzInfoPDF **************************************************************************************************************************************************************************************************************************************************
}
function TZusatzInfoPDF.GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
begin
  result := false;
  try
    gtPDFDoc.LoadFromFile(fDateinamePDF);
  except
    on E : Exception
    do raise Exception.CreateFmt('TZusatzInfoPDF.GetPdfData -> %s --- %s',[fDateinamePDF, E.Message]);
  end;

  result := true;
end;

procedure TZusatzInfoPDF.Init;
begin
  fInfoText := 'AI zufügen.';
end;



end.
