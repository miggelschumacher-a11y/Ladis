unit uWirkstoffPDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPDF,
  Typen, uPoaPara, uWirkstoffDocManager;

type
  TWirkstoffPDF = class(TPDFdm)
  private
    fConnectionString: string;
    fWirkstoffID: Integer;
  protected
    procedure Init; override;
  public
    constructor CreatePDF_01(aOwner: TComponent; const aConnectionString: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean); reintroduce;
    class procedure StaticExecute(const aConnectionString: string; aWirkstoffID: integer; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean); static;
    procedure NotOkHandler; override;
    procedure SpracheNotOk; override;
    function GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean; override;
    property WirkstoffID: Integer read fWirkstoffID write fWirkstoffID;
  end;


implementation

uses
  TypInfo;

{
************************************************************************************************************************************************************************************************************************************************** TWirkstoffPDF ***************************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffPDF.CreatePDF_01(aOwner: TComponent; const aConnectionString: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean);
begin
  inherited CreatePDF_01(aOwner, aNewPageFn, aZielTyp, aStartMitNeuerSeite, false);
  fConnectionString := aConnectionString;
end;

function TWirkstoffPDF.GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
begin
  // PDF-Daten der Wirkstoffe aus DB laden.
  result := TWirkstoffDocManager.StaticLadeDocStream(fConnectionString,WirkstoffID,fPDFdata, aSprache, aZielTyp);
end;

procedure TWirkstoffPDF.Init;
begin
  fInfoText := 'Wirkstoffe zufügen.';
end;

procedure TWirkstoffPDF.NotOkHandler;
begin
  raise Exception.Create('Keine PDF-Daten für Wirkstoffe gefunden!');
end;

procedure TWirkstoffPDF.SpracheNotOk;
begin
  raise Exception.Create('Keine Sprache für Wirkstoffe gesetzt!');
end;

class procedure TWirkstoffPDF.StaticExecute(const aConnectionString: string; aWirkstoffID: integer; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean);
var
  mPDFdm : TWirkstoffPDF;
  // Ist hier nur Dummy, muss aber an "AppendPDF" uebergeben werden,
  // weil dort geprueft wird, ob mind. eine Sprache gesetzt ist.
  // Wenn das nicht der Fall ist, wirft "AppendPDF" eine Exception!
  mSprachen : TStringlist;
begin
  mPDFdm := TWirkstoffPDF.CreatePDF_01(nil, aConnectionString, aNewPageFn, aZielTyp, aStartMitNeuerSeite);
  mSprachen := TStringlist.Create;
  try
    // Sprache setzen. (Siehe Kommentar oben!)
    mSprachen.Add(GetEnumName(TypeInfo(TSprache), Ord(TSprache.Englisch)));
    mPDFdm.WirkstoffID := aWirkstoffID;
    mPDFdm.AppendPDF(mSprachen,aCanvasHandle,aNewPageFn,aZielTyp);
  finally
    mSprachen.Free;
    mPDFdm.Free;
  end;
end;



end.
