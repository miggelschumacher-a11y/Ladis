unit uPollenanalysePDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPDF, uPoaPara,
  Typen;

type
  TPollenanalysePDF = class(TPDFdm)
  private
    fPoaID: Integer;
  protected
    procedure Init; override;
  public
    class procedure StaticExecute(aPOA_ID: integer; aSprachen: TStringlist; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean); static;
    procedure NotOkHandler; override;
    procedure SpracheNotOk; override;
    function GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean; override;
    property PoaID: Integer read fPoaID write fPoaID;
  end;


implementation


uses uPollenanalyse, uException, dDB;

{
************************************************************************************************************************************************************************************************************************************************ TPollenanalysePDF *************************************************************************************************************************************************************************************************************************************************
}
function TPollenanalysePDF.GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
var
  mSprachen : array of TSprache;
begin
  SetLength(mSprachen,1);
  mSprachen[0] := aSprache;
  // PDF-Daten der Pollenanalyse aus DB laden.
  try
    result := TPollenanalyseData.StaticGetPoaData(PoaID,
                                                  fPDFdata,
                                                  mSprachen,
                                                  aZielTyp,
                                                  DataDB.MainCon);
  except
    on E: E_POA_Pruefbericht
    do raise ELadisException.Create('TPollenanalysePDF.GetPdfData'+#13#10+E.Message);
  end; //except
end;

procedure TPollenanalysePDF.Init;
begin
  fInfoText := 'Pollenanalyse zufügen.';
end;

procedure TPollenanalysePDF.NotOkHandler;
var
  mInfo : TStringlist;
begin
  mInfo := TStringList.Create();
  try
    mInfo.Add('Keine PDF-Daten für');
    mInfo.Add(Format('Pollenanalyse (%d) gefunden!',[PoaID]));
    mInfo.Add('');
    mInfo.Add('Sie ist wahrscheinlich noch nicht abgeschlossen!?');
    mInfo.Add('Bitte wenden Sie sich an die Fach-Abteilung.');
    raise Exception.Create(mInfo.Text);
  finally
    mInfo.Free;
  end;
end;

procedure TPollenanalysePDF.SpracheNotOk;
begin
  raise Exception.Create('Keine Sprache für Pollenanalyse gesetzt!');
end;

class procedure TPollenanalysePDF.StaticExecute(aPOA_ID: integer; aSprachen: TStringlist; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean);
var
  mPDFdm : TPollenanalysePDF;
begin
  mPDFdm := TPollenanalysePDF.CreatePDF_01(nil, aNewPageFn, aZielTyp, aStartMitNeuerSeite, false);
  try
    mPDFdm.PoaID := aPOA_ID;
    mPDFdm.AppendPDF(aSprachen,aCanvasHandle,aNewPageFn,aZielTyp);
  finally
    mPDFdm.Free;
  end;
end;



end.
