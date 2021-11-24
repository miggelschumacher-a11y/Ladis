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
    class function StaticCheckBrukerOrdner(const aConString: string; out aOrdner: string): Boolean; static;
    class procedure StaticDoIdentData(const aConString: string; aCanvas: TCanvas; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean; aDataWPA: IProbenAnalysePDF; aSprache: TSprache); static;
    function GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean; override;
    function CheckBrukerOrdner(out aOrdner: string): Boolean;
    property Ident: IBasisProbenAnalyse read fIdent write fIdent;
  end;


implementation


uses uPbVersandManager;

{
**************************************************************************************************************************************************************************************************************************************************** TBrukerPDF ****************************************************************************************************************************************************************************************************************************************************
}
constructor TBrukerPDF.CreatePDF_01(aOwner: TComponent; const aConnectionString: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean);
begin
  inherited CreatePDF_01(aOwner, aNewPageFn, aZielTyp, aStartMitNeuerSeite, false);
  fConnectionString := aConnectionString;
end;

function TBrukerPDF.CheckBrukerOrdner(out aOrdner: string): Boolean;
var
  s : string;
begin
  result := false;
  aOrdner := '';

  s := TKonfig.StaticHoleBrukerOrdner(fConnectionString);
  if(s = '')
  then raise EBrukerOrdner.Create('Bruker-Ordner ist nicht gesetzt');

  if not DirectoryExists(s)
  then raise EBrukerOrdner.Create('Bruker-Ordner nicht gefunden');

  aOrdner := s;
  result := true;
end;

function TBrukerPDF.GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
begin
  result := false;
  try
    if TPbVersandManager.StaticFindBrukerPDF(fConnectionString, Ident.PI, fDateinamePDF)
    then fPDFdata.LoadFromFile(fDateinamePDF);
  except
    on E : Exception
    do raise Exception.CreateFmt('BrukerPDF.GetPdfData -> %s --- %s',[fDateinamePDF, E.Message]);
  end;

  result := true;
end;

procedure TBrukerPDF.Init;
begin
  fInfoText := 'Bruker zufügen.';
end;

class function TBrukerPDF.StaticCheckBrukerOrdner(const aConString: string; out aOrdner: string): Boolean;
var
  mBrukerPDF : TBrukerPDF;
begin
  mBrukerPDF := TBrukerPDF.CreatePDF_01(nil,
                                        aConString,
                                        nil, // aNewPageFn,
                                        TZielTyp.ztPDF,  // Hier nur Dummy
                                        false // StartMitNeuerSeite
                                        );
  try
    result := mBrukerPDF.CheckBrukerOrdner(aOrdner);
  finally
    mBrukerPDF.Free;
  end;
end;

class procedure TBrukerPDF.StaticDoIdentData(const aConString: string; aCanvas: TCanvas; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean; aDataWPA: IProbenAnalysePDF; aSprache: TSprache);
var
  mBrukerPDF : TBrukerPDF;
begin
  mBrukerPDF := TBrukerPDF.CreatePDF_01(nil,
                                        aConString,
                                        aNewPageFn,
                                        aZielTyp,
                                        aStartMitNeuerSeite);
  try
    mBrukerPDF.Ident := aDataWPA;
    mBrukerPDF.DoIdentData(aCanvas, aZielTyp, aDataWPA, aSprache, aNewPageFn, TFormularTyp.ftBruker);
  finally
    mBrukerPDF.Free;
  end;
end;



end.
