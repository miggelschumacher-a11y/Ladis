unit uBrukerPDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uPDF, uProbenAnalyse, Typen, uProbenAnalysePDF, uKonfig, uException;

type
  EBrukerOrdner = class(ELadisException)
  end;

  TBrukerPDF = class(TPDFdm)
  private
    fConnectionString: string;
    fIdent: IBasisProbenAnalyse;
    fDateinamePDF: string;
  protected
    procedure Init; override;
  public
    constructor CreatePDF_01(aOwner: TComponent; const aConnectionString: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean); reintroduce;
    class procedure StaticDoIdentData(const aConString: string; aCanvas: TCanvas; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean; aDataWPA: IProbenAnalysePDF; aSprache: TSprache); static;
    function GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean; override;
    property Ident: IBasisProbenAnalyse read fIdent write fIdent;
  end;


implementation

{
**************************************************************************************************************************************************************************************************************************************************** TBrukerPDF ****************************************************************************************************************************************************************************************************************************************************
}

uses uPbVersandManager;

constructor TBrukerPDF.CreatePDF_01(aOwner: TComponent; const aConnectionString: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean);
begin
  inherited CreatePDF_01(aOwner, aNewPageFn, aZielTyp, aStartMitNeuerSeite, false);
  fConnectionString := aConnectionString;
end;

function TBrukerPDF.GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
begin
  fDateinamePDF := TPbVersandManager.StaticFindBrukerPDF(fConnectionString, Ident.PI);
//  result := TWirkstoffDocManager.StaticLadeDocStream(fConnectionString,Ident.ID,fPDFdata, aSprache, aZielTyp);
end;

procedure TBrukerPDF.Init;
begin
  fInfoText := 'Bruker zufügen.';
end;

class procedure TBrukerPDF.StaticDoIdentData(const aConString: string; aCanvas: TCanvas; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean; aDataWPA: IProbenAnalysePDF; aSprache: TSprache);
var
  mPDFdm : TBrukerPDF;
begin
  mPDFdm := TBrukerPDF.CreatePDF_01(nil,
                                    aConString,
                                    aNewPageFn,
                                    aZielTyp,
                                    aStartMitNeuerSeite);
  try
    mPDFdm.Ident := aDataWPA;
    mPDFdm.DoIdentData(aCanvas, aZielTyp, aDataWPA, aSprache, aNewPageFn, TFormularTyp.ftBruker);
  finally
    mPDFdm.Free;
  end;
end;



end.
