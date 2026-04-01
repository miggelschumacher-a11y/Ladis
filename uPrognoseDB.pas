unit uPrognoseDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads,uProbe, uProbeConst,
   Data.DB, Data.Win.ADODB, uStringlistEx, SyncObjs, dPerformanceInfo,
   uPerformanceInfo, System.Generics.Collections;

type
  TPrognoseDB = class(TObject)
  private
    fInfo: TStringlistEx;
    fPerformanceInfoZeilen: TPerformanceInfoList;
    fPerformanceInfoData: TPerformanceInfoData;
    fConnection: TAdoConnection;
    fConnectionPtr: TAdoConnection;
  public
    constructor Create(aConnection: TAdoConnection = nil); reintroduce;
    destructor Destroy; override;
    function SavePrognose(const aPI: Int64; aAnalyseNr: Integer; const aBezeichnung: string; aEinzelpreis, aGesamtBrutto, aGesamtNetto, aMenge, aMwstKz, aRabattPreis, aRabattProzentNeu: Double; aULfd, aPaketNr, aPaketSubNr, aKundeNr, aMitarbeiterNr: Integer): Integer;
    property PerformanceInfoData: TPerformanceInfoData read fPerformanceInfoData;
  end;


implementation

uses
  Typen, uConvertDatum, dDB, uException;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPrognoseDB **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognoseDB.Create(aConnection: TAdoConnection = nil);
begin
  inherited Create;
//  Status := TThreadStatus.thrAngehalten;
  fPerformanceInfoZeilen := TPerformanceInfoList.Create;

  if Assigned(aConnection)
  then fConnectionPtr := aConnection
  else begin
    fConnection := TAdoConnection.Create(nil);
    fConnection.ConnectionString := DataDB.MainCon.ConnectionString;
    fConnection.LoginPrompt := false;
    fConnectionPtr := fConnection;
  end;

  if not fConnectionPtr.Connected
  then fConnectionPtr.Open;

  fPerformanceInfoData := TPerformanceInfoData.CreatePerf(fConnectionPtr);
end;

destructor TPrognoseDB.Destroy;
begin
  try
    if(Assigned(fConnection))
    then fConnection.Free;

    fPerformanceInfoData.Free;
    fPerformanceInfoZeilen.Free;
    inherited Destroy;
  except
    on E:Exception
    do ELadisException.Create('TPrognoseDB.Destroy -> '+E.Message);
  end;
end;

function TPrognoseDB.SavePrognose(const aPI: Int64; aAnalyseNr: Integer; const aBezeichnung: string; aEinzelpreis, aGesamtBrutto, aGesamtNetto, aMenge, aMwstKz, aRabattPreis, aRabattProzentNeu: Double; aULfd, aPaketNr, aPaketSubNr, aKundeNr, aMitarbeiterNr: Integer): Integer;
var
  mStatus: string;
  mDatum: TDatetime;
begin
  try
    try
      if (fPerformanceInfoData.LadeInfoSatz(aPI,
                                            aAnalyseNr,
                                            aULfd,
                                            TAutoCloseQuery.acqDoNotAutoCloseQuery))
      then begin
        mStatus := fPerformanceInfoData.qrInfoSatz.FieldByName('Status').AsString;
        mDatum := fPerformanceInfoData.qrInfoSatz.FieldByName('Datum').AsDatetime;
      end
      else begin
        mStatus := cPerformanceInfoStatus[TPerformanceInfoStatus.pfiNeu];
        mDatum := now;
      end;

      fPerformanceInfoData.SpeicherPerfAnalyse(
        fPerformanceInfoData.qrInfoSatz.FieldByName('ID').AsInteger,
        mDatum,
        aPI,
        aAnalyseNr,
        aULfd,
        mStatus,
        fPerformanceInfoData.qrInfoSatz.FieldByName('AbschlussDatum').AsDateTime,
        fPerformanceInfoData.qrInfoSatz.FieldByName('AbschlussZeitpunkt').AsDateTime,
        fPerformanceInfoData.qrInfoSatz.FieldByName('ErstellZeitpunktPB').AsDateTime,
        fPerformanceInfoData.qrInfoSatz.FieldByName('DruckZeitpunktPBS').AsDateTime,
        aBezeichnung,// fPerformanceInfoData.qrInfoSatz.FieldByName('Bezeichnung').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('Geloescht').AsInteger,
        aMenge,
        aEinzelpreis,
        aRabattPreis,
        aGesamtNetto,
        aGesamtBrutto,
        aRabattProzentNeu,
        aMwstKz,
        aPaketNr,
        aPaketSubNr,
        aKundeNr,
        fPerformanceInfoData.qrInfoSatz.FieldByName('VersandZeitpunkt').AsDateTime,
        fPerformanceInfoData.qrInfoSatz.FieldByName('FertigFuerVersandZeitpunkt').AsDateTime,
        fPerformanceInfoData.qrInfoSatz.FieldByName('VersandZeitpunktWer').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('AbschlussZeitpunktWer').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('PA').AsInteger,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_SiteID').AsInteger,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_Schema').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_SampleNumber').AsInteger,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_ImportiertWann').AsDateTime,
        aMitarbeiterNr,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_MitarbeiterNr').AsInteger);
      except
        on e: Exception
        do begin
          if Assigned(fInfo)
          then fInfo.Add('TPrognoseDB.SavePrognose'+#13#10+e.Message);
        end;
    end;
  finally
    fPerformanceInfoData.qrInfoSatz.Close;
  end;
end;

end.
