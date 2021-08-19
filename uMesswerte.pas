unit uMesswerte;

interface

uses
  Classes,Typen;

type
  TMesswert = class(TObject)
  private
    const
      cWertFormat = '0.00';
    var
      fAlternMethode: Integer;
      fEingetragen: string;
      fErgebnis: string;
      fFixListItem: Integer;
      fMaxWertGelb: Double;
      fMaxWertGruen: Double;
      fMaxWertNB: Double;
      fMaxWertNN: Double;
      fMinWertGelb: Double;
      fMinWertGruen: Double;
      fMinWertNB: Double;
      fMinWertNN: Double;
      fParaNr: Integer;
      fPI: Integer;
      fSiteID: Integer;
      fUlfd: Integer;
      fVarListItem: Integer;
      fWerListItem: Integer;
      fWert: Double;
      fDP: Integer;
  public
    class procedure SetzeMesswert(const aTestWert : string;var aPrSatz : PruefType; aMesswertIndex : Integer; const aFormat : string = cWertFormat);
    class procedure PruefeMesswert(const aWertName, aTestWert : string;aPrSatz : PruefType; aMesswertIndex : Integer; aAenderungen : TStrings; const aFormat : string = cWertFormat);
    property AlternMethode: Integer read fAlternMethode write fAlternMethode;
    property Eingetragen: string read fEingetragen write fEingetragen;
    property Ergebnis: string read fErgebnis write fErgebnis;
    property FixListItem: Integer read fFixListItem write fFixListItem;
    property MaxWertGelb: Double read fMaxWertGelb write fMaxWertGelb;
    property MaxWertGruen: Double read fMaxWertGruen write fMaxWertGruen;
    property MaxWertNB: Double read fMaxWertNB write fMaxWertNB;
    property MaxWertNN: Double read fMaxWertNN write fMaxWertNN;
    property MinWertGelb: Double read fMinWertGelb write fMinWertGelb;
    property MinWertGruen: Double read fMinWertGruen write fMinWertGruen;
    property MinWertNB: Double read fMinWertNB write fMinWertNB;
    property MinWertNN: Double read fMinWertNN write fMinWertNN;
    property ParaNr: Integer read fParaNr write fParaNr;
    property PI: Integer read fPI write fPI;
    property SiteID: Integer read fSiteID write fSiteID;
    property Ulfd: Integer read fUlfd write fUlfd;
    property VarListItem: Integer read fVarListItem write fVarListItem;
    property WerListItem: Integer read fWerListItem write fWerListItem;
    property Wert: Double read fWert write fWert;
    property DP: Integer read fDP write fDP;
  end;

implementation

{ TMesswert }


uses
  TypInfo, Data.FmtBcd, StrUtils, Calls, SysUtils;

{
**************************************************************************************************************************************************************************************************************************************************** TMesswert *****************************************************************************************************************************************************************************************************************************************************
}
class procedure TMesswert.PruefeMesswert(const aWertName, aTestWert : string;aPrSatz : PruefType; aMesswertIndex : Integer; aAenderungen : TStrings; const aFormat : string = cWertFormat);
var
  mWert : Extended;
  mWert1, mWert2 : TBCD;
  s, mTestWert : string;
begin
  mTestWert := Trim(aTestWert);
  if(mTestWert = '') then
    mTestWert := '0';

  mWert := 0;
  if aPrSatz.MessWert[aMesswertIndex].Eingetragen = 1 then
  begin
    // Prüfen, ob ein (numerischer) Wert vorliegt
    // Unbedingt "TryStrToFloatEx" verwenden, denn diese Routine kommt
    // mit Werten wie z.B. 123,456.89 als auch 123.456,89 klar!
    if TryStrToFloatEx(Trim(mTestWert),mWert) then
    begin
      // Wert ist gefunden worden.
      // Wert so formatieren, wie er in Ladis gespeichert wird (normalerweise auf 2 Nachkommastellen!)
      // und in String schreiben.
      s := FormatFloat(aFormat,mWert);
      // Formatierten Werte-String in Float wandeln.
      TryStrToFloatEx(s,mWert);
      // Da Float-Werte zu ungenau sind,
      // diesen Float-Wert und den Float-Wert aus Ladis in BCD wandeln.
      DoubleToBcd(mWert, mWert1);
      // Float-Wert aus Ladis in BCD wandeln
      DoubleToBcd(aPrSatz.MessWert[aMesswertIndex].Wert, mWert2);
      // Jetzt die beiden BCD-Werte vergleichen.
      if mWert1 <> mWert2 then
        aAenderungen.Add(Format('%s -> Alter Wert: %5.3f Neuer Wert: %5.3f',[aWertName, mWert, aPrSatz.MessWert[aMesswertIndex].Wert]));
    end
    else
    begin
      aAenderungen.Add(Format('%s -> Alter Wert: %s Neuer Wert: %5.3f',[aWertName, aTestWert, aPrSatz.MessWert[aMesswertIndex].Wert]));
    end;
  end;
end;

class procedure TMesswert.SetzeMesswert(const aTestWert : string;var aPrSatz : PruefType; aMesswertIndex : Integer; const aFormat : string = cWertFormat);
var
  mWert : Extended;
  w : string;
begin
  w := Trim(aTestWert);
  if SameText(w,'n.a.') then
    aPrSatz.MessWert[aMesswertIndex].Eingetragen := 2
  else
  begin
    if TryStrToFloatEx(w,mWert) then
    begin
      aPrSatz.MessWert[aMesswertIndex].Eingetragen := 1;
      // Wert formatieren
      TryStrToFloatEx(FormatFloat(aFormat,mWert),mWert);
      aPrSatz.MessWert[aMesswertIndex].Wert := mWert;
    end
    else
      aPrSatz.MessWert[aMesswertIndex].Eingetragen := 0
  end;
end;


end.
