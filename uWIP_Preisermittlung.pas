unit uWIP_Preisermittlung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPreisErmittlung,
  uStringlistEx, uProbe, dWorkInProgress, Typen;

type
  TWIP_Preisermittlung = class(TPreisErmittlung)
  private
      fWorkInProgressData: TWorkInProgressData;
      fPaketNrCmpList: TStringlist;
      fDatum: TTag;
      fDieseKundenNicht: TStringlist;
    const
      cOperator = 0;
      cWert = cOperator + 1;
    function IgnorKunde(aKundeNr: Integer): Boolean;
    function CheckPrim(const aZeile: string; aCompWert: int64): Boolean;
    function MakeProtText(const aPI: string; aUlfd: Integer; const aAnalyseName, aText: string): string;
  protected
    procedure DoKostenstellen(aAnsatz: AnalyseType; aPreis: real; aPaketNr: integer); override;
    procedure ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean); override;
    function CheckProbenAnalyse(aLadisProbe: ProbenType; aUlfd: Integer; aFaktuSatz: FaktuType; const aAnalyseName: string): Boolean; override;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData = nil);
    destructor Destroy; override;
    procedure InitProtokoll; override;
    procedure PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx); override;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
    property Datum: TTag read fDatum write fDatum;
    property DieseKundenNicht: TStringlist read fDieseKundenNicht write fDieseKundenNicht;
  end;


implementation

uses
  uEmail, uDatei, uProtokoll, Sonstig, Calls, uPruefSatz, uException, uConvertDatum, JclStrings;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_Preisermittlung *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_Preisermittlung.Create(aWorkInProgressData: TWorkInProgressData = nil);
begin
  inherited Create;
  fPaketNrCmpList := TStringlist.Create();
  fPaketNrCmpList.Sorted := true;
  fPaketNrCmpList.Duplicates := TDuplicates.dupIgnore;
  fWorkInProgressData := aWorkInProgressData;
end;

destructor TWIP_Preisermittlung.Destroy;
begin
  FreeAndNil(fPaketNrCmpList);
//  FreeAndNil(fWorkInProgressData);
  inherited Destroy;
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
//var
//  s: string;
begin
  result := false;

  if not inherited CheckProbenAnalyse(aLadisProbe,aUlfd,aFaktuSatz,aAnalyseName)and not IgnorKunde(aFaktuSatz.KuNr)
  then exit;

//  s := Format('PI%s -- Zeile %2d -- Analyse: %s -> ',[TProbe.Static_GetPI(aLadisProbe),
//                                                                          aUlfd,
//                                                                          StrPadRight(aAnalyseName,30,'.')]);

  if(aLadisProbe.PruefAuftrag[aUlfd].PaNr <= 0)
  then begin
    Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                            aUlfd,
                                            StrPadRight(aAnalyseName,30,'.'),
                                            'PA-Nr. ist nicht gesetzt!'));
    result := false;
  end
  else result := true;

  if(aLadisProbe.PruefAuftrag[aUlfd].PBDat > 0)
  then result := result and true
  else begin
    Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                            aUlfd,
                                            StrPadRight(aAnalyseName,30,'.'),
                                            'PB-Datum ist nicht gesetzt!'));
    result := false;
  end;

  if (aLadisProbe.PruefAuftrag[aUlfd].PBDat <= Datum)
  then result := result and true
  else begin
    Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                            aUlfd,
                                            StrPadRight(aAnalyseName,30,'.'),
                                            Format('PB-Datum "%s" ist größer als "%s"!',[TConvertDatum.StaticIntDateToDateTimeStr(aLadisProbe.PruefAuftrag[aUlfd].PBDat),
                                                                                         TConvertDatum.StaticIntDateToDateTimeStr(Datum)])));
    result := false;
  end;

  if (aFaktuSatz.PaNr = aLadisProbe.PruefAuftrag[aUlfd].PaNr)
  then begin
    if ((aFaktuSatz.RechNr = 0)or(aFaktuSatz.FaktuDat > fDatum))
    then result := result and true
    else begin
      Protokoll.AddFehlerEintrag(MakeProtText(TProbe.Static_GetPI(aLadisProbe),
                                              aUlfd,
                                              StrPadRight(aAnalyseName,30,'.'),
                                              Format('Ist schon in Rechnung %d abgerechnet!',[aFaktuSatz.RechNr])));
      result := false;
    end;//if
  end;//if
end;

procedure TWIP_Preisermittlung.DoKostenstellen(aAnsatz: AnalyseType; aPreis: real; aPaketNr: integer);
var
  s: string;
begin
  s := IntToStr(aPaketNr);

  if((fPaketNrCmpList.IndexOf(s) < 0)or(aPaketNr = 0))
  then inherited DoKostenstellen(aAnsatz, aPreis, aPaketNr);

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

function TWIP_Preisermittlung.MakeProtText(const aPI: string; aUlfd: Integer; const aAnalyseName, aText: string): string;
begin
  result := Format('PI%s -- Zeile %2d -- Analyse: %s -> %s',[aPI,
                                                           aUlfd,
                                                           StrPadRight(aAnalyseName,30,'.'),
                                                           aText]);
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
                                             );

        if aDoProtokoll then
          Protokoll.AddProtokollEintrag(MakeProtText(mPI_Str,
                                                     mUlfd,
                                                     mWIP_Zeile.Values[cAnalysename],
                                                     'OK'));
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
                                                 E.Message));
    end;
  end;//for
end;




end.
