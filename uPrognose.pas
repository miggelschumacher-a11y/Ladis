unit uPrognose;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Typen, uStringlistEx, System.Generics.Collections,
  Generics.Defaults, uObjectList, uProbe, uPerformanceInfo, uProtokoll, uPrognoseDB,
  uPreisErmittlung;

type
  TPrognose = class(TPreisErmittlung)
  private
    fPrognoseDB: TPrognoseDB;
    function DoPaketPreis(aIsZuerstGefundenePaketZeile: Boolean; aPreis: real): Real; override;
  protected
    procedure ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean); override;
    /// Alle anderen Kostenstellen-Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
    procedure DoKostenstellenPreis(aPaketNr: Integer; aPaketCmpList: TStringList; aKostBetrag: real; var aPreis: Real); virtual;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure DoPrognoseZeitraum(aVonDatum, aBisDatum: TDateTime; aShowProgressBar: Boolean = true);
    procedure PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx); override;
    class procedure StaticDoRepairFromFile(const aFilename: string; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean); static;
    class procedure StaticDoPrognose(aLadisProbe: ProbenType; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean); overload; static;
    class procedure StaticDoPrognose(aProbe: TProbe; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean); overload; static;
    class procedure StaticDoPrognosePI_List(aPI_List: TStringList; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean); static;
    class procedure StaticDoPrognose(aAnalysen: TStringlistEx; aMitProtokoll: Boolean; aInfo: TStringlistEx = nil); overload; static;
    class procedure StaticDoPrognoseAktuellerMonat(aMitProtokoll: Boolean); static;
    class procedure StaticDoPrognoseZeitraum(aVonDatum: TDateTime; aMitProtokoll: Boolean; aBisDatum: TDateTime = 0); static;
    procedure InitProtokoll; override;
    property PrognoseDB: TPrognoseDB read fPrognoseDB;
  end;

implementation

uses
  Calls, Sonstig, NetzIO, dPerformanceInfo, uEmail, JclAnsiStrings, DateUtils, uKunde,
  JvProgressDialog, uEvalDB, uPruefsatz, Bemerkung, uDatei, Inifiles, dDB, uException;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognose ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognose.Create;
begin
  inherited Create;
  fPrognoseDB := TPrognoseDB.Create(DataDB.MainCon);
end;

destructor TPrognose.Destroy;
begin
  FreeAndNil(fPrognoseDB);
  inherited Destroy;
end;

/// Alle anderen Kostenstellen-Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
procedure TPrognose.DoKostenstellenPreis(aPaketNr: Integer; aPaketCmpList: TStringList; aKostBetrag: real; var aPreis: Real);
begin
  aPreis := aPreis - aKostBetrag;
end;

function TPrognose.DoPaketPreis(aIsZuerstGefundenePaketZeile: Boolean; aPreis: real): Real;
begin
  result := aPreis;
end;

procedure TPrognose.DoPrognoseZeitraum(aVonDatum, aBisDatum: TDateTime; aShowProgressBar: Boolean = true);
var
  mProbe : TProbe;
  mDatum : TDateTime;
  mBisDatum : TDateTime;
  mLadisDatum : Integer;
  mPiLfdNr : Integer;
  s,mPiStr : String;
  mKusatz : KundenType;
  mInfoWin : TJvProgressDialog;
  mTagNr : integer;
  mTagMaxTage : integer;
  mMaxLfdNr: integer;
begin
  if (aBisDatum = 0)
  then mBisDatum := Trunc(now)
  else mBisDatum := Trunc(aBisDatum);

  if(aShowProgressBar)
  then mInfoWin:= TJvProgressDialog.Create(nil)
  else mInfoWin:= nil;

  try
    fCancel := false;
    mDatum := Trunc(aVonDatum);
    mTagMaxTage := DaysBetween(mBisDatum, mDatum) + 1;
    mMaxLfdNr := 9999;

    if Assigned(mInfoWin)
    then begin
      mInfoWin.ScreenPosition := poScreenCenter;
      mInfoWin.Max := mMaxLfdNr;
      mInfoWin.Caption := 'Prognosen-Check';
      mInfoWin.Show;
      mInfoWin.OnCancel := Cancel;
    end;//if

    mTagNr := 1;
    Application.ProcessMessages;

    if MitProtokoll
    then Protokoll.ProtokollStart();

    while(mDatum <= mBisDatum)
    do begin
      s := FormatDatetime('dd.mm.yyyy', mDatum);
      mLadisDatum := DatumVali(s);

      if Assigned(mInfoWin)
      then begin
        mInfoWin.Caption := Format('Prognosen-Check Tag %d/%d',[mTagNr,mTagMaxTage]);
        mInfoWin.Text := 'Prüfe Proben am ' + s;
        mInfoWin.Position := 0;
      end;//if

      Inc(mTagNr);

      for mPiLfdNr := 1 to mMaxLfdNr
      do begin
        if Application.Terminated
        then exit;

        mPiStr := GetPiKey(mLadisDatum, mPiLfdNr);
        mProbe := TProbe.Create;
        try
          if Application.Terminated
          then exit;

          if mProbe.LoadProbe(mPiStr)
          then begin
            FillChar(mKusatz,SizeOf(mKusatz),0);
            GetKunde(mProbe.LadisProbe.KundenNummer0, mKusatz);
            if(mKusatz.Nummer > 0) then
              mProbe.KundenListe.Add(TKunde.Create(mKusatz));

            FillChar(mKusatz,SizeOf(mKusatz),0);
            GetKunde(mProbe.LadisProbe.KundenNummer1, mKusatz);
            if(mKusatz.Nummer > 0) then
              mProbe.KundenListe.Add(TKunde.Create(mKusatz));

            FillChar(mKusatz,SizeOf(mKusatz),0);
            GetKunde(mProbe.LadisProbe.KundenNummer2, mKusatz);
            if(mKusatz.Nummer > 0) then
              mProbe.KundenListe.Add(TKunde.Create(mKusatz));

            if Application.Terminated
            then exit;

            // Jetzt die Prognose durchfuehren.
            Execute(mProbe,
                    true // aDoProtokoll
                    );
          end;

          if Application.Terminated
          then exit;

          if Assigned(mInfoWin)
          then begin
            mInfoWin.Position := mInfoWin.Position + 1;
            Application.ProcessMessages;
          end;//if
        finally
          mProbe.Free;
        end;

        if fCancel
        then exit;
      end; //for
      mDatum := IncDay(mDatum);
    end; //while
  finally
    if Assigned(mInfoWin)
    then mInfoWin.Free;

    if MitProtokoll
    then Protokoll.ProtokollEnde();
  end;
end;

procedure TPrognose.InitProtokoll;
begin
  inherited InitProtokoll;
  fProtokoll :=  TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'Prognose-Check'
                                 ,'Prognose-Check'
                                 ,'.prot' // Prot-Datei-Extension
                                 ,30 // TageZurueck
                                 , 100000 // MaxProtZeilen
                                 ,uqfTag
                                 ,' --- Start-Prognose-Check' // HeaderSuffix,
                                 ,' --- End-Prognose-Check' // FooterSuffix
                                 ,TEmail.TEmailTyp.Prognose
                                 ,'Fehler bei Prognose-Check');
end;

procedure TPrognose.PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx);
begin
  InitPaketListen();
  inherited PreiseErmitteln(aProbe, aBuchStl);
end;

procedure TPrognose.ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean);
var
  mBuchungsZeile: TStringlistEx;
  mPerformanceInfo : TPerformanceInfo;
  I: Integer;
  mPI64: int64;
  mFehlerList: TStringlist;
begin
  mFehlerList:= TStringlist.Create;
  try
    mFehlerList.Sorted := true;
    mFehlerList.Duplicates := TDuplicates.dupIgnore;
    for I := 0 to aErgebnisse.Count - 1
    do begin
      try
        mPerformanceInfo := TPerformanceInfo.Create;
        try
          mBuchungsZeile := TStringlistEx(aErgebnisse.Objects[I]);

          if not TryStrToInt64(aErgebnisse[i],mPI64) then
            mFehlerList.Add('Konnte PI nicht finden');

          mPerformanceInfo.PI := mPI64;
          mPerformanceInfo.AnalyseNr := ValI(mBuchungsZeile.Values[cAnalyseNr]);
          mPerformanceInfo.Bezeichnung := mBuchungsZeile.Values[cAnalysename];
          mPerformanceInfo.Einzelpreis := Valr(mBuchungsZeile.Values[cEinzelpreis]);
          mPerformanceInfo.GesamtBrutto := Valr(mBuchungsZeile.Values[cGesamtBrutto]);
          mPerformanceInfo.GesamtNetto := Valr(mBuchungsZeile.Values[cGesamtNetto]);
          mPerformanceInfo.Menge := Valr(mBuchungsZeile.Values[cMenge]);
          mPerformanceInfo.MwstKz := Valr(mBuchungsZeile.Values[cMwstKz]);
          mPerformanceInfo.PaketNr := ValI(mBuchungsZeile.Values[cPaketNr]);
          mPerformanceInfo.PaketSubNr := ValI(mBuchungsZeile.Values[cPaketSubNr]);
          mPerformanceInfo.RabattPreis := Valr(mBuchungsZeile.Values[cRabattPreis]);
          mPerformanceInfo.RabattPrz := Valr(mBuchungsZeile.Values[cRabattProzentNeu]);
          mPerformanceInfo.ULfdnr := ValI(mBuchungsZeile.Values[cULfd]);
          mPerformanceInfo.KundeNr := ValI(mBuchungsZeile.Values[cKundeNr]);
          mPerformanceInfo.MitarbeiterNr := ValI(mBuchungsZeile.Values[cLadisMitarbeiterNr]);

          PrognoseDB.SavePrognose(mPerformanceInfo.PI,
                                  mPerformanceInfo.AnalyseNr,
                                  mPerformanceInfo.Bezeichnung,
                                  mPerformanceInfo.Einzelpreis,
                                  mPerformanceInfo.GesamtBrutto,
                                  mPerformanceInfo.GesamtNetto,
                                  mPerformanceInfo.Menge,
                                  mPerformanceInfo.MwstKz,
                                  mPerformanceInfo.RabattPreis,
                                  mPerformanceInfo.RabattPrz,
                                  mPerformanceInfo.ULfdnr,
                                  mPerformanceInfo.PaketNr,
                                  mPerformanceInfo.PaketSubNr,
                                  mPerformanceInfo.KundeNr,
                                  mPerformanceInfo.MitarbeiterNr);

          if aDoProtokoll
          then Protokoll.AddProtokollEintrag(Format('PI%s -- Analyse: "%s" -> OK',[aErgebnisse[i],mBuchungsZeile.Values[cAnalysename]]));
        finally
          mPerformanceInfo.Free;
        end;
      except
        on E: Exception
        do Protokoll.AddFehlerEintrag(Format('PI%s -- Analyse: "%s" -> %s',[aErgebnisse[i],mBuchungsZeile.Values[cAnalysename],E.Message]));
      end;
    end;//for

    if (mFehlerList.Count > 0) then
    begin
      mFehlerList.Add(Format('TPrognose.ResultsToDB -> %s',[self.ClassName]));
      raise ELadisException.Create(mFehlerList.Text);
    end;
  finally
    mFehlerList.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognose(aLadisProbe: ProbenType; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  mProbe: TProbe;
  I: Integer;
begin
  try
    mPrognose := TPrognose.Create();
    try
      mProbe:= TProbe.Create;
      try
        mProbe.LadisProbe := aLadisProbe;
        mPrognose.MitProtokoll := aMitProtokoll;

        if aMitProtokoll
        then mPrognose.Protokoll.ProtokollStart;

        mProbe.AlleKundenInKundenListe;

        if (mProbe.KundenListe.Count = 0)
        then exit;

        mPrognose.LadisMitarbeiterNr := aLadisMitarbeiterNr;
        mPrognose.Execute(mProbe,
                          aMitProtokoll
                          );
      finally
        mProbe.Free;

        if aMitProtokoll
        then mPrognose.Protokoll.ProtokollEnde;
      end;
    finally
      mPrognose.Free;
    end;
  except
    on E:Exception
    do raise Exception.Create('TPrognose.StaticDoPrognose -> '+ E.Message);
  end;
end;

class procedure TPrognose.StaticDoPrognose(aProbe: TProbe; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  I: Integer;
begin
  try
    mPrognose := TPrognose.Create();
    try
      mPrognose.MitProtokoll := aMitProtokoll;

      if aMitProtokoll
      then mPrognose.Protokoll.ProtokollStart;

      aProbe.AlleKundenInKundenListe;

      if (aProbe.KundenListe.Count = 0)
      then exit;

      mPrognose.LadisMitarbeiterNr := aLadisMitarbeiterNr;
      mPrognose.Execute(aProbe,
                        aMitProtokoll
                        );
    finally
      if aMitProtokoll
      then mPrognose.Protokoll.ProtokollEnde;

      mPrognose.Free;
    end;
  except
    on E:Exception
    do raise Exception.Create('TPrognose.StaticDoPrognose -> '+ E.Message);
  end;
end;

class procedure TPrognose.StaticDoPrognose(aAnalysen: TStringlistEx; aMitProtokoll: Boolean; aInfo: TStringlistEx = nil);
var
  mPrognose: TPrognose;
  mEinePrognose: TStringlistEx;
  I: Integer;
begin
  mPrognose := TPrognose.Create();
  try
    mPrognose.MitProtokoll := aMitProtokoll;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollStart();

    for I := 0 to aAnalysen.Count - 1 do
    begin
      mEinePrognose := TStringlistEx(aAnalysen.Objects[I]);
      mPrognose.ResultsToDB(mEinePrognose,
                            true // aDoProtokoll
                            );
    end;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollEnde();

    Application.ProcessMessages;
  finally
    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognoseAktuellerMonat(aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  mVonDatum, mBisDatum: TDateTime;
  mYear, mMonth, mDay, mHour, mMinute, mSecond, mMilliSecond: Word;
  mInifile: TIniFile;
  mTage: integer;
begin
  mPrognose := TPrognose.Create();
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    mPrognose.MitProtokoll := aMitProtokoll;
    mBisDatum := now;
    DecodeDateTime(now, mYear, mMonth, mDay, mHour, mMinute, mSecond, mMilliSecond);
    mBisDatum := EncodeDateTime(mYear, mMonth, mDay, mHour, 59, 59, 999);
    mTage := Abs(mInifile.ReadInteger('Prognose','TageZurueckPrognoseCheck',38));
    mVonDatum := IncDay(mBisDatum, -mTage);
    mPrognose.DoPrognoseZeitraum(mVonDatum,
                                 mBisDatum,
                                 false// aShowProgressBar
                                 );
  finally
    mInifile.Free;
    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognosePI_List(aPI_List: TStringList; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  mProbe: TProbe;
  i: integer;
  mKusatz: KundenType;
begin
  mProbe := TProbe.Create();
  try
    mPrognose := TPrognose.Create();
    try
      mPrognose.MitProtokoll := aMitProtokoll;

      if aMitProtokoll
      then mPrognose.Protokoll.ProtokollStart;

      mPrognose.LadisMitarbeiterNr := aLadisMitarbeiterNr;

      for I := 0 to aPI_List.Count - 1
      do begin
        if mProbe.LoadProbe(aPI_List[i],
                            true // PruefSaetze laden
                            )
        then begin
          mProbe.AlleKundenInKundenListe;

          if (mProbe.KundenListe.Count = 0)
          then exit;

          mPrognose.Execute(mProbe,
                            aMitProtokoll
                            );
        end;//if
      end;//for
    finally
      try
        if aMitProtokoll
        then mPrognose.Protokoll.ProtokollEnde;
      finally
        mPrognose.Free;
      end;
    end;
  finally
    mProbe.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognoseZeitraum(aVonDatum: TDateTime; aMitProtokoll: Boolean; aBisDatum: TDateTime = 0);
var
  mPrognose: TPrognose;
begin
  mPrognose := TPrognose.Create();
  try
    mPrognose.MitProtokoll := aMitProtokoll;
    mPrognose.DoPrognoseZeitraum(aVonDatum, aBisDatum);
  finally
    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoRepairFromFile(const aFilename: string; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean);
var
  mPI_List: TStringlist;
begin
//  mDateiname := NormDirVz + 'Prognose-neu-berechnen.txt';
  if not FileExists(aFilename)
  then exit;

  mPI_List:= TStringlist.Create;
  try
    mPI_List.LoadFromFile(aFilename);
    TPrognose.StaticDoPrognosePI_List(mPI_List,
                                      aLadisMitarbeiterNr,
                                      aMitProtokoll
                                      );
  finally
    mPI_List.Free;
  end;

end;

{{
Standardmäßig werden die Kostenstellen-Preise nur in einer Probenanalysen-Zeile des betreffenden Paketes geschrieben.
Alle anderen Kostenstellen-Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
Bei der Prognose werden die Kostenstellen-Preise für jede Probenanalysen-Zeile in die DB geschrieben.
}
{{
Bei der Prognose werden die Paketpreise für jede Probenanalysen-Zeile in die DB geschrieben.
}
end.
