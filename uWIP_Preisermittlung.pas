unit uWIP_Preisermittlung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPreisErmittlung,
  uStringlistEx, uProbe, dWorkInProgress, Typen;

type
  TWIP_Preisermittlung = class(TPreisErmittlung)
  private
    type
      TAbgerechneteSucheIn = (Ladis, DB);
  private
      fWorkInProgressData: TWorkInProgressData;
      fPaketNrCmpList: TStringlist;
      fDatum: TTag;
      fDieseKundenNicht: TStringlist;
    const
      cOperator = 0;
      cWert = cOperator + 1;
    var
      fAbgerechneteSuchIn: TAbgerechneteSucheIn;
    function IgnorKunde(aKundeNr: Integer): Boolean;
    function CheckPrim(const aZeile: string; aCompWert: int64): Boolean;
    property AbgerechneteSuchIn: TAbgerechneteSucheIn read fAbgerechneteSuchIn;
  protected
    procedure DoKostenstellen(aPreis: real; aKostenStellen: TKostenStellen; aPaketNr: integer); override;
    procedure ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean); override;
    function CheckProbenAnalyse(aLadisProbe: ProbenType; aUlfd: Integer; aFaktuSatz: FaktuType; const aAnalyseName: string): Boolean; override;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData = nil);
    destructor Destroy; override;
    procedure InitProtokoll; override;
    procedure PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx); override;
    /// <summary>
    /// Prüft, ob der PA in Sage vorhanden ist.
    /// Wenn ja, werden aBelegNummer und der aBelegTyp gesetzt.
    /// Wenn nicht, wird aBelegNummer mit der Rechnungsnummer aus dem Faktusatz gefüllt und aBelegTyp wird auf 'Rechnung (Lafaktu)' gesetzt.
    /// </summary>
    function BelegExists(aFaktuSatz: FaktuType; aDatum: TDateTime; var aBelegNummer: Integer; var aBelegTyp: string; var aInSageVorhanden: Boolean): Boolean;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
    property Datum: TTag read fDatum write fDatum;
    property DieseKundenNicht: TStringlist read fDieseKundenNicht write fDieseKundenNicht;
  end;


implementation

uses
  uEmail, uDatei, uProtokoll, Sonstig, Calls, uPruefSatz, uException, uConvertDatum, JclStrings, IniFiles;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_Preisermittlung *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_Preisermittlung.Create(aWorkInProgressData: TWorkInProgressData = nil);
var
  mIniFile: TIniFile;
begin
  inherited Create;
  fPaketNrCmpList := TStringlist.Create();
  fPaketNrCmpList.Sorted := true;
  fPaketNrCmpList.Duplicates := TDuplicates.dupIgnore;
  fWorkInProgressData := aWorkInProgressData;

  mIniFile:= TIniFile.Create(IncludeTrailingPathDelimiter(NormDirVz) + 'Ladis.ini');
  try
    fAbgerechneteSuchIn := TAbgerechneteSucheIn(mIniFile.ReadInteger('WIP','AbgerechneteSuchIn', Integer(TAbgerechneteSucheIn.Ladis)));
  finally
    mIniFile.Free;
  end;
end;

destructor TWIP_Preisermittlung.Destroy;
begin
  FreeAndNil(fPaketNrCmpList);
//  FreeAndNil(fWorkInProgressData);
  inherited Destroy;
end;

/// <summary>
/// Prüft, ob der PA in Sage vorhanden ist.
/// Wenn ja, werden aBelegNummer und der aBelegTyp gesetzt.
/// Wenn nicht, wird aBelegNummer mit der Rechnungsnummer aus dem Faktusatz gefüllt und aBelegTyp wird auf 'Rechnung (Lafaktu)' gesetzt.
/// </summary>
function TWIP_Preisermittlung.BelegExists(aFaktuSatz: FaktuType; aDatum: TDateTime; var aBelegNummer: Integer; var aBelegTyp: string; var aInSageVorhanden: Boolean): Boolean;
begin
  // Der PA wird in der Tabelle SageBeleg gesucht. Wenn er gefunden wurde, muss es auch die Belegnummer geben, weil diese nicht null sein darf.
  // Wenn es sie gibt, ist der PA in Sage vorhanden und aBelegNummer und aBelegTyp werden gesetzt.
  if fWorkInProgressData.BelegExists(aFaktuSatz.PaNr, aBelegNummer, aBelegTyp)then
  begin
    result := true;
    aInSageVorhanden := true;
  end
  else begin
    // In der Datenbank konnte keine Rechnungsnummer gefunden werden
    aInSageVorhanden := false;
    aBelegNummer := aFaktuSatz.RechNr;

    if(aFaktuSatz.RechNr > 0) then
      aBelegTyp := 'Rechnung (Lafaktu)';

    result := not((aFaktuSatz.RechNr = 0)or(aFaktuSatz.FaktuDat > aDatum));
  end;
end;

function TWIP_Preisermittlung.CheckPrim(const aZeile: string; aCompWert: int64): Boolean;
var
  mWertInt64: int64;
  mSplit: TStringlist;
begin
  result := false;
  mSplit:= TStringlist.Create;
  try
    mSplit.Delimiter := ';';
    mSplit.DelimitedText := aZeile;

    if(mSplit.Count < 2)
    then exit;

    if not TryStrToInt64(mSplit[cWert], mWertInt64)
    then exit;

    if(mSplit[cOperator] = '=')
    then begin
      result := (mWertInt64 = aCompWert);
      exit;
    end;

    if(mSplit[cOperator] = '>')
    then begin
      result := (aCompWert > mWertInt64);
      exit;
    end;

    if(mSplit[cOperator] = '<')
    then result := (aCompWert < mWertInt64);
  finally
    mSplit.Free;
  end;
end;

function TWIP_Preisermittlung.CheckProbenAnalyse(aLadisProbe: ProbenType; aUlfd: Integer; aFaktuSatz: FaktuType; const aAnalyseName: string): Boolean;
var
  mBelegNr: integer;
  mBelegTyp: string;
  mInSageVorhanden: Boolean;
begin
  result := false;

  if IgnorKunde(aFaktuSatz.KuNr) or not inherited CheckProbenAnalyse(aLadisProbe,aUlfd,aFaktuSatz,aAnalyseName)
  then exit;

//  s := Format('PI%s -- Zeile %2d -- Analyse: %s -> ',[TProbe.Static_GetPI(aLadisProbe),
//                                                                          aUlfd,
//                                                                          StrPadRight(aAnalyseName,30,'.')]);

  if(aLadisProbe.PruefAuftrag[aUlfd].PaNr <= 0)
  then begin
    Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                            aUlfd,
                                            aAnalyseName,
                                            'PA-Nr. ist nicht gesetzt!',
                                            TPreisErmittlung.cOhnePA));
    result := false;
  end
  else result := true;

  if(aLadisProbe.PruefAuftrag[aUlfd].PBDat > 0)
  then result := result and true
  else begin
    Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                            aUlfd,
                                            aAnalyseName,
                                            'PB-Datum ist nicht gesetzt!',
                                            aLadisProbe.PruefAuftrag[aUlfd].PaNr));
    result := false;
  end;

  if (aLadisProbe.PruefAuftrag[aUlfd].PBDat <= Datum)
  then result := result and true
  else begin
    Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                            aUlfd,
                                            aAnalyseName,
                                            Format('PB-Datum "%s" ist größer als "%s"!',[TConvertDatum.StaticIntDateToDateTimeStr(aLadisProbe.PruefAuftrag[aUlfd].PBDat),
                                                                                         TConvertDatum.StaticIntDateToDateTimeStr(Datum)]),
                                            aLadisProbe.PruefAuftrag[aUlfd].PaNr));
    result := false;
  end;

  if (aFaktuSatz.PaNr = aLadisProbe.PruefAuftrag[aUlfd].PaNr)
  then begin
    if not BelegExists(aFaktuSatz, fDatum, mBelegNr,mBelegTyp, mInSageVorhanden)
    then result := result and true
    else begin
      if mInSageVorhanden then
        Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                                aUlfd,
                                                aAnalyseName,
                                                Format('Ist schon an Sage übergeben -> %s %d!',[mBelegTyp,mBelegNr]),
                                                aLadisProbe.PruefAuftrag[aUlfd].PaNr))
      else
        Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                                aUlfd,
                                                aAnalyseName,
                                                Format('Ist schon abgerechnet -> %s %d!',[mBelegTyp,mBelegNr]),
                                                aLadisProbe.PruefAuftrag[aUlfd].PaNr));
      result := false;
    end;//if
  end;//if
end;

procedure TWIP_Preisermittlung.DoKostenstellen(aPreis: real; aKostenStellen: TKostenStellen; aPaketNr: integer);
var
  s: string;
begin
  s := IntToStr(aPaketNr);

  if((fPaketNrCmpList.IndexOf(s) < 0)or(aPaketNr = 0))
  then inherited DoKostenstellen(aPreis, aKostenStellen, aPaketNr);

  if(aPaketNr > 0)
  then fPaketNrCmpList.Add(s);
end;

function TWIP_Preisermittlung.IgnorKunde(aKundeNr: Integer): Boolean;
var
  i: integer;
begin
  // Den Kunden mit der Kunden-Nr. in aKundeNr erstmal nicht ignorieren
  result := false;

  if(DieseKundenNicht.Count = 0)
  // Es gibt keine Kunden, die ignoriert werden sollen.
  then exit;

  for I := 0 to DieseKundenNicht.Count - 1
  do begin
    if CheckPrim(DieseKundenNicht[I], aKundeNr)
    then begin
      // Den Kunden mit der Kunden-Nr. in aKundeNr ignorieren
      result := true;
      exit;
    end;
  end;
end;

procedure TWIP_Preisermittlung.InitProtokoll;
begin
  inherited InitProtokoll;
  fProtokoll := TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'WIP-Protokolle' //Ordner
                                   ,'WIP' // Dateiname,
                                   ,'.prot' // Prot-Datei-Extension
                                   ,30 // TageZurueck
                                   ,10000 // MaxProtZeilen
                                   ,uqfTag
                                   ,' --- WIP-Start' // HeaderSuffix,
                                   ,' --- WIP-Ende' // FooterSuffix
                                   ,TEmail.TEmailTyp.WIP
                                   ,'Fehler bei Prüfen von "WIP"');
end;

procedure TWIP_Preisermittlung.PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx);
begin
  fPaketNrCmpList.Clear;
  inherited PreiseErmitteln(aProbe, aBuchStl);
end;

procedure TWIP_Preisermittlung.ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean);
var
  mWIP_Zeile: TStringlistEx;
  I, mUlfd: Integer;
  mPI_Str: string;
  mID: Integer;
begin
  for I := 0 to aErgebnisse.Count - 1
  do begin
    try
      mWIP_Zeile := TStringlistEx(aErgebnisse.Objects[I]);
      mPI_Str := aErgebnisse[i];

      if (WorkInProgressData.LadeWIP_PI_Ulfd(mPI_Str, ValI(mWIP_Zeile.Values[cULfd])))
      then mID := WorkInProgressData.qrWIP.FieldByName('ID').AsInteger
      else mID := 0;

      try
        TryStrToInt(mWIP_Zeile.Values[cULfd],mUlfd);
        WorkInProgressData.IU_WorkInProgress( mID
                                             ,mPI_Str
                                             ,mWIP_Zeile.Values[cPB_Nummer]
                                             ,ValI(mWIP_Zeile.Values[cPA_Nummer])
                                             ,StrToDateTime(mWIP_Zeile.Values[cPA_Datum])
                                             ,ValI(mWIP_Zeile.Values[cKundeNr])
                                             ,mWIP_Zeile.Values[cKundeKuerzel]
                                             ,StrToInt(mWIP_Zeile.Values[cAnalyseNr])
                                             ,mWIP_Zeile.Values[cAnalysename]
                                             ,ValR(mWIP_Zeile.Values[cEinzelpreis]) // VK_Preis
                                             ,ValR(mWIP_Zeile.Values[cRabattBetrag]) // Rabattbetrag
                                             ,ValR(mWIP_Zeile.Values[cGesamtNetto])
                                             ,mWIP_Zeile.Values[cKonto]
                                             ,TPruefStatus(ValI(mWIP_Zeile.Values[cPruefStatus]))
                                             ,TPA_Status(ValI(mWIP_Zeile.Values[cPA_Status]))
                                             ,ValI(mWIP_Zeile.Values[cKost1])
                                             ,ValI(mWIP_Zeile.Values[cKost2])
                                             ,ValI(mWIP_Zeile.Values[cKost3])
                                             ,ValI(mWIP_Zeile.Values[cKost4])
                                             ,ValI(mWIP_Zeile.Values[cKost5])
                                             ,ValR(mWIP_Zeile.Values[cKost1Betrag]) // fKostArr[1].Betrag / 100
                                             ,ValR(mWIP_Zeile.Values[cKost2Betrag])
                                             ,ValR(mWIP_Zeile.Values[cKost3Betrag])
                                             ,ValR(mWIP_Zeile.Values[cKost4Betrag])
                                             ,ValR(mWIP_Zeile.Values[cKost5Betrag])
                                             ,StrToDateTime(mWIP_Zeile.Values[cFakturDatum]) // TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.FaktuDat)
                                             ,mWIP_Zeile.Values[cPaketNr]
                                             ,ValI(mWIP_Zeile.Values[cULfd])
                                             ,ValR(mWIP_Zeile.Values[cRabattProzentNeu])
                                             );

        if aDoProtokoll then
          Protokoll.AddProtokollEintrag(MakeProtText(mPI_Str,
                                                     mUlfd,
                                                     mWIP_Zeile.Values[cAnalysename],
                                                     'OK',
                                                     ValI(mWIP_Zeile.Values[cPA_Nummer])));
      except
        on E: Exception
        do raise ELadisException.CreateFmt('TWIP_Preisermittlung.ResultsToDB'+#13#10+
                                           'IU_ArchivedWIP -> PI: %s Ulfd: %d'+#13+#10+E.Message, [mPI_Str,i]);
      end;
    except
      on E: Exception
      do Protokoll.AddFehlerEintrag(MakeProtText(mPI_Str,
                                                 mUlfd,
                                                 mWIP_Zeile.Values[cAnalysename],
                                                 E.Message,
                                                 ValI(mWIP_Zeile.Values[cPA_Nummer])));
    end;
  end;//for
end;




end.
