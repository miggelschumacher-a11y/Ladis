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
  protected
    procedure DoKostenstellen(aAnsatz: AnalyseType; aPreis: real; aPaketNr: integer); override;
    procedure ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean); override;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData = nil);
    destructor Destroy; override;
    procedure InitProtokoll; override;
    procedure PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil); override;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
  end;


implementation

uses
  uEmail, uDatei, uProtokoll, Sonstig, Calls, uPruefSatz, uException;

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

procedure TWIP_Preisermittlung.PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
begin
  fPaketNrCmpList.Clear;
  inherited PreiseErmitteln(aProbe, aBuchStl, aFilterPreisErmittelnFn);
end;

procedure TWIP_Preisermittlung.ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean);
var
  mWIP_Zeile: TStringlistEx;
  I: Integer;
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

        if aDoProtokoll
        then Protokoll.AddProtokollEintrag(Format('PI%s -- Analyse: "%s" -> OK',[mPI_Str,mWIP_Zeile.Values[cAnalysename]]));
      except
        on E: Exception
        do raise ELadisException.CreateFmt('TWIP_Preisermittlung.ResultsToDB'+#13#10+
                                          'IU_ArchivedWIP -> PI: %s Ulfd: %d'+#13+#10+E.Message, [mPI_Str,i]);
      end;
    except
      on E: Exception
      do Protokoll.AddFehlerEintrag(Format('TWIP_Preisermittlung.ResultsToDB'+#13#10+'PI%s -- Analyse: "%s" -> %s',[aErgebnisse[i],mWIP_Zeile.Values[cAnalysename],E.Message]));
    end;
  end;//for
end;



end.
