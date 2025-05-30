unit uPrognoseDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads,uProbe, uProbeConst,
   Data.DB, Data.Win.ADODB, uStringlistEx, SyncObjs, dPerformanceInfo,
   uPerformanceInfo, System.Generics.Collections;

type
  TPrognoseDB = class(TBasisThread)
  private
      fInfo: TStringlistEx;
      fPerformanceInfoZeilen: TPerformanceInfoList;
      fPerformanceInfoData: TPerformanceInfoData;
      fConnection: TAdoConnection;
      fConnectionPtr: TAdoConnection;
    class var
      fStaticLock: TCriticalSection;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(aConnection: TAdoConnection = nil); reintroduce;
    destructor Destroy; override;
    function AddDaten(aDaten: TPerformanceInfo): Integer;
    function SavePrognose(const aPI: Int64; aAnalyseNr: Integer; const aBezeichnung: string; aEinzelpreis, aGesamtBrutto, aGesamtNetto, aMenge, aMwstKz, aRabattPreis, aRabattProzentNeu: Double; aULfd, aPaketNr, aPaketSubNr, aKundeNr, aMitarbeiterNr: Integer): Integer;
    class property StaticLock: TCriticalSection read fStaticLock write fStaticLock;
  end;


implementation

uses
  Typen, uConvertDatum, dDB;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPrognoseDB **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognoseDB.Create(aConnection: TAdoConnection = nil);
begin
  inherited Create;
//  Status := TThreadStatus.thrAngehalten;
  FreeOnTerminate := false;
  fPerformanceInfoZeilen := TPerformanceInfoList.Create;

  fConnection := TAdoConnection.Create(Application);
  fConnection.ConnectionString := DataDB.MainCon.ConnectionString;
  fConnection.LoginPrompt := false;

  if Assigned(aConnection)
  then fConnectionPtr := aConnection
  else fConnectionPtr := fConnection;

  if not fConnectionPtr.Connected
  then fConnectionPtr.Open;

  fPerformanceInfoData := TPerformanceInfoData.Create(fConnectionPtr);
end;

destructor TPrognoseDB.Destroy;
begin
  FreeAndNil(fPerformanceInfoData);
  fPerformanceInfoZeilen.Free;
//  fqUpdatePrognose.Free;
//  fqPrognose.Free;
//  fqPrognoseSQL.Free;
//  fqPrognoseWhere.Free;
  inherited Destroy;
end;

function TPrognoseDB.AddDaten(aDaten: TPerformanceInfo): Integer;
begin
  StaticLock.Acquire;
  try
    fPerformanceInfoZeilen.Add(aDaten.Copy);
  finally
    StaticLock.Leave;
  end;

  if (Status = TThreadStatus.thrAngehalten)
  then ContinueWork;
end;

procedure TPrognoseDB.ExecutePrim;
var
  mPerformanceInfo : TPerformanceInfo;
begin
  mPerformanceInfo := nil;
  try
    while (fPerformanceInfoZeilen.Count > 0)
    do begin
      fStaticLock.Acquire;
      try
        if (fPerformanceInfoZeilen.Count > 0)
        then begin
          mPerformanceInfo := fPerformanceInfoZeilen[0].Copy;
          fPerformanceInfoZeilen.Delete(0);
        end;
      finally
        fStaticLock.Leave;
      end;

      if Assigned(mPerformanceInfo)
      then begin
        if Terminated
        then begin
          if(fPerformanceInfoZeilen.Count = 0)
          then SendMessage(Application.MainFormHandle,
                           cWaitForThreadEnd,
                           Integer(PChar(cHintergrundProzess +' -> Eine Prognose muss noch berechnet werden!')),
                           0)
          else SendMessage(Application.MainFormHandle,
                           cWaitForThreadEnd,
                           Integer(PChar(Format(cHintergrundProzess +' -> %d Prognosen müssen noch berechnet werden!',[fPerformanceInfoZeilen.Count+1]))),
                           0);
        end;//if

        SavePrognose(mPerformanceInfo.PI,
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
                     mPerformanceInfo.MitarbeiterNr
                     );

        FreeAndNil(mPerformanceInfo);
      end;
    end;//while
  finally
    // Thread anhalten.
    SuspendWork;

    if Terminated
    then begin
      SendMessage(Application.MainFormHandle,
                  cWaitForThreadEnd,
                  Integer(PChar('')),
                  1);
    end;//if
  end;//finally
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

initialization
  TPrognoseDB.StaticLock := TCriticalSection.Create;

finalization
  TPrognoseDB.StaticLock.Free;



end.
