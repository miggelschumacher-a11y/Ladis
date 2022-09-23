unit dKalender;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen;

type
  TKalenderData = class(TDataModule)
    DB: TADOConnection;
    qrFeiertage: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
  private
    { Private-Deklarationen }
    class function FreieTage(aVonDatum, aBisDatum: TTag): Integer; static;
    class function AnzFeiertage(aVon, aBis : TDateTime):Integer; static;
    class function KalkIntTermin(aVon : TTag; aTage : Integer):Integer; static;
    class function KalkTerminTage(aAnalyseart : Integer; aVonDatum : TTag; aDefaultTage : integer) : integer; static;
  public
    { Public-Deklarationen }
    class function KalkTermin(aAnalyseNr : Integer; aVonDatum, aBisDatum: TTag; aDefaultTage : Integer): TTag;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls, Sonstig, Dialogs;

{$R *.dfm}

class function TKalenderData.AnzFeiertage(aVon, aBis: TDateTime): Integer;
var
  mKalenderData: TKalenderData;
begin
  result := 0;
  mKalenderData := TKalenderData.Create(nil);
  try
    mKalenderData.qrFeiertage.Parameters.ParamByName('VON').Value := aVon;
    mKalenderData.qrFeiertage.Parameters.ParamByName('BIS').Value := aBis;
    mKalenderData.qrFeiertage.Open;
    result := mKalenderData.qrFeiertage.FieldByName('Feiertage').AsInteger;
  finally
    mKalenderData.Free;
  end;
end;

procedure TKalenderData.DBBeforeConnect(Sender: TObject);
begin
    DB.ConnectionString := Main.prpConnectionString01;
//  TMain.LogEvent('procedure TKalenderData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

class function TKalenderData.KalkIntTermin(aVon : TTag; aTage : Integer): Integer;
var mFeiertag : integer;
    d : TTag;
    mVonStr : string;
begin
  d := aVon;
  result := d;
  if aTage = 0 then
    exit;

  mVonStr := DatumStri(aVon);
  repeat
    d := d + 1;
    if DatumTest(DatumStri(d)) in [1..5] then
    begin
      try
        mFeiertag := TKalenderData.AnzFeiertage(StrToDateTime(DatumStri(d)) , StrToDateTime(DatumStri(d)));
      except
        on E : Exception do
          LadisMessage(E.Message, mtWarning);
      end;
      aTage := aTage - 1 + mFeiertag;
    end;
  until aTage = 0;
  result := d;
end;

class function TKalenderData.KalkTermin(aAnalyseNr : Integer; aVonDatum, aBisDatum: TTag; aDefaultTage : Integer): TTag;
var
  mTage,
  mNettoTage,
  mFreieTage,
  mTageInAnalyse : Integer; // Tage, die in der Analyse hinterlegt sind (DauerTage oder DauerTageMin)
  mAnsatz : AnalyseType;
begin
  result := 0;
  mFreieTage := 0;
  mNettoTage := 0;
  mTageInAnalyse := 0;
  mTage := aBisDatum - aVonDatum;
  if mTage > 0 then
  begin
    mFreieTage := TKalenderData.FreieTage(aVonDatum,aBisDatum);
    mNettoTage := mTage - mFreieTage;
  end;

  GetAnalyseart(aAnalyseNr,mAnSatz);
  // Zun�chst die Tage f�r die Dauer der Analyse aus dem Analyse-Satz ziehen
  if(mAnSatz.DauerTage > 0)
  then mTageInAnalyse := mAnSatz.DauerTage;

  // Jetzt schauen, ob die Minimum-Tage f�r die Dauer der Analyse gr��er 0 sind, und
  // ob dieser Wert gr��er als der zuvor gezogene Wert (mAnSatz.DauerTage) ist.
  if((mAnSatz.DauerTageMin > 0)
  and(mAnSatz.DauerTageMin > mTageInAnalyse))
  then
    mTageInAnalyse := mAnSatz.DauerTageMin;

  // Braucht die Anhalyse mehr oder genau soviel Tage wie die berechneten Tage?
  if(mTage > 0)and(mTageInAnalyse > 0)and(mTageInAnalyse >= mNettoTage)
  then begin
    // Es werden mehr Tage zur Bearbeitung der Analyse gebraucht als berechnet wurden.
    result := TKalenderData.KalkIntTermin(aVonDatum,mTageInAnalyse);
  end
  // Berechnete Tage sind hier nicht relevant.
  // Es wird aber gepr�ft, ob die Anhalyse mehr Tage als die DefaultTage ben�tigt?
  else
  if(mTage = 0)
  and(mTageInAnalyse > 0)
  and(mTageInAnalyse > aDefaultTage)
  then begin
    // Es werden mehr Tage zur Bearbeitung der Analyse gebraucht als Default-Tage.
    result := TKalenderData.KalkIntTermin(aVonDatum,mTageInAnalyse);
  end
  // mAnSatz.DauerTageMin oder mAnSatz.DauerTage spielen keine Rolle!
  // Das VonDatum ist kleiner oder gleich dem BisDatum,
  // was in bestimmten F�llen, wie z.B der Berechnung des Termins bei Wenn-Dann
  // und Nachuntersuchung gewollt ist.
  // Denn bei Anlage dieser, werden die Defaultage verwendet. (Laut Frau Keil 28.05.2018)
  else if(mTage <= 0)
  then result := TKalenderData.KalkIntTermin(aVonDatum,aDefaultTage)
  // Die Anzahl der Tage, die in der Analyse hinterlegt ist, ist kleiner aDefaultTage
//  else if (mTageInAnalyse < aDefaultTage)
//  and (mTageInAnalyse > 0)
//  then result := TKalenderData.KalkIntTermin(aVonDatum,mTageInAnalyse)
  // Wenn keine der Prüfungen vorher ein Datum geliefert, wird das Bis-Datum aus dem Übergabe-Parameter genommen.
  else result := aBisDatum;
end;


class function TKalenderData.FreieTage(aVonDatum, aBisDatum : TTag): Integer;
var mFeiertag : integer;
    d : TTag;
    mVonStr : string;
    mTage, mAnzFeiertage : Integer;
begin
  result := 0;
  d := aVonDatum;
  mTage := aBisDatum - aVonDatum;
  if mTage <= 0 then
    exit;
  mVonStr := DatumStri(aVonDatum);
  mAnzFeiertage := 0;
  repeat
    d := d + 1;
    if DatumTest(DatumStri(d)) in [1..5] then
    begin
      try
        mFeiertag := TKalenderData.AnzFeiertage(StrToDateTime(DatumStri(d)) , StrToDateTime(DatumStri(d)));
      except
        on E : Exception do
          LadisMessage(E.Message, mtWarning);
      end;
      mAnzFeiertage := mAnzFeiertage + mFeiertag;
    end
    else
      // Wochendende
      result := result + 1;
    mTage := mTage - 1;
  until mTage = 0;
  result := result + mAnzFeiertage;
end;

class function TKalenderData.KalkTerminTage(aAnalyseart : Integer; aVonDatum : TTag; aDefaultTage : integer) : integer;
var j : integer;
    hAnSatz : AnalyseType;
    mVonBisTage : integer;
    mTmpDatum : TTag;
begin
  j := aDefaultTage;
  GetAnalyseart(aAnalyseart,hAnSatz);
  if (hAnsatz.DauerTageMin > 0)and(hAnsatz.DauerTageMin < aDefaultTage) then
    j := hAnsatz.DauerTageMin;
  result := j;
end;


end.
