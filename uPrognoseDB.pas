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
    fLock: TCriticalSection;
    fPerformanceInfoZeilen: TPerformanceInfoList;
    fPerformanceInfoData: TPerformanceInfoData;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function AddDaten(aDaten: TPerformanceInfo): Integer;
    function SavePrognose(const aPI: Int64; aAnalyseNr: Integer; const aBezeichnung: string; aEinzelpreis, aGesamtBrutto, aGesamtNetto, aMenge, aMwstKz, aRabattPreis, aRabattProzentNeu: Double; aULfd, aPaketNr, aPaketSubNr, aKundeNr, aMitarbeiterNr: Integer): Integer;
  end;


implementation

uses
  Typen, uConvertDatum;

{
*************************************************************************************************************************************************************************************************************************************************** TPrognoseDB ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognoseDB.Create(const aConnectionString: string);
begin
  inherited Create;
  FreeOnTerminate := false;
  fLock := TCriticalSection.Create;
  fPerformanceInfoZeilen := TPerformanceInfoList.Create;

//  fDB := TADOConnection.Create(nil);
//  fDB.LoginPrompt := false;
//  fDB.ConnectionString := aConnectionString;
//
//  fqPrognoseSQL := TStringlistEx.Create;
//  fqPrognoseWhere := TStringlistEx.Create;
//
//  fqInsertPrognose := TADOQuery.Create(nil);
//  fqInsertPrognose.Connection := fDb;
//  fqInsertPrognose.SQL.Add('insert into PerformanceInfo_V (');
//  fqInsertPrognose.SQL.Add(' PI');
//  fqInsertPrognose.SQL.Add(',ULfdNr');
//  fqInsertPrognose.SQL.Add(',AnalyseNr');
//  fqInsertPrognose.SQL.Add(',KundeNr');
//  fqInsertPrognose.SQL.Add(',Menge');
//  fqInsertPrognose.SQL.Add(',Einzelpreis');
//  fqInsertPrognose.SQL.Add(',RabattPreis');
//  fqInsertPrognose.SQL.Add(',GesamtNetto');
//  fqInsertPrognose.SQL.Add(',GesamtBrutto');
//  fqInsertPrognose.SQL.Add(',MwstPrz');
//  fqInsertPrognose.SQL.Add(',RabattProzentNeu');
//  fqInsertPrognose.SQL.Add(',Bezeichnung');
//  fqInsertPrognose.SQL.Add(',PaketNr');
//  fqInsertPrognose.SQL.Add(',PaketSubNr');
//  fqInsertPrognose.SQL.Add(',Status )');
//  fqInsertPrognose.SQL.Add('values( ');
//  fqInsertPrognose.SQL.Add(' :PI');
//  fqInsertPrognose.SQL.Add(',:ULfdNr');
//  fqInsertPrognose.SQL.Add(',:AnalyseNr');
//  fqInsertPrognose.SQL.Add(',:KundeNr');
//  fqInsertPrognose.SQL.Add(',:Menge');
//  fqInsertPrognose.SQL.Add(',:Einzelpreis');
//  fqInsertPrognose.SQL.Add(',:RabattPreis');
//  fqInsertPrognose.SQL.Add(',:GesamtNetto');
//  fqInsertPrognose.SQL.Add(',:GesamtBrutto');
//  fqInsertPrognose.SQL.Add(',:MwstPrz');
//  fqInsertPrognose.SQL.Add(',:RabattProzentNeu');
//  fqInsertPrognose.SQL.Add(',:Bezeichnung');
//  fqInsertPrognose.SQL.Add(',:PaketNr');
//  fqInsertPrognose.SQL.Add(',:PaketSubNr');
//  fqInsertPrognose.SQL.Add(',:Status ) set :ID = scope_identity()');
//
//  fqInsertPrognose.Parameters.ParamByName('PI').DataType := ftString;
//  fqInsertPrognose.Parameters.ParamByName('PI').Size := cPI_StringSize;
//  fqInsertPrognose.Parameters.ParamByName('PI').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('ULfdNr').DataType := ftInteger;
//  fqInsertPrognose.Parameters.ParamByName('ULfdNr').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('AnalyseNr').DataType := ftInteger;
//  fqInsertPrognose.Parameters.ParamByName('AnalyseNr').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('KundeNr').DataType := ftInteger;
//  fqInsertPrognose.Parameters.ParamByName('KundeNr').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('Menge').DataType := ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('Menge').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('Einzelpreis').DataType := ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('Einzelpreis').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('RabattPreis').DataType := ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('RabattPreis').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('GesamtNetto').DataType := ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('GesamtNetto').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('GesamtBrutto').DataType := ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('GesamtBrutto').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('MwstPrz').DataType := ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('MwstPrz').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('RabattProzentNeu').DataType:= ftFloat;
//  fqInsertPrognose.Parameters.ParamByName('RabattProzentNeu').Direction:= pdInput;
//  fqInsertPrognose.Parameters.ParamByName('PaketNr').DataType := ftInteger;
//  fqInsertPrognose.Parameters.ParamByName('PaketNr').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('PaketSubNr').DataType := ftInteger;
//  fqInsertPrognose.Parameters.ParamByName('PaketSubNr').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('Status').DataType := ftString;
//  fqInsertPrognose.Parameters.ParamByName('Status').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('Bezeichnung').DataType := ftString;
//  fqInsertPrognose.Parameters.ParamByName('Bezeichnung').Direction := pdInput;
//  fqInsertPrognose.Parameters.ParamByName('ID').DataType := ftInteger;
//  fqInsertPrognose.Parameters.ParamByName('ID').Direction := pdReturnValue;
//
//  fqInsertPrognose.Prepared := true;
//
//  fqUpdatePrognose := TADOQuery.Create(nil);
//  fqUpdatePrognose.Connection := fDB;
//  fqUpdatePrognose.SQL.Add('update PerformanceInfo_V set');
//  fqUpdatePrognose.SQL.Add(' PI = :PI');
//  fqUpdatePrognose.SQL.Add(',ULfdNr = :ULfdNr');
//  fqUpdatePrognose.SQL.Add(',AnalyseNr = :AnalyseNr');
//  fqUpdatePrognose.SQL.Add(',KundeNr = :KundeNr');
//  fqUpdatePrognose.SQL.Add(',Menge = :Menge');
//  fqUpdatePrognose.SQL.Add(',Einzelpreis = :Einzelpreis');
//  fqUpdatePrognose.SQL.Add(',RabattPreis = :RabattPreis');
//  fqUpdatePrognose.SQL.Add(',GesamtNetto = :GesamtNetto');
//  fqUpdatePrognose.SQL.Add(',GesamtBrutto = :GesamtBrutto');
//  fqUpdatePrognose.SQL.Add(',MwstPrz = :MwstPrz');
//  fqUpdatePrognose.SQL.Add(',RabattProzentNeu = :RabattProzentNeu');
//  fqUpdatePrognose.SQL.Add(',Bezeichnung = :Bezeichnung');
//  fqUpdatePrognose.SQL.Add(',PaketNr = :PaketNr');
//  fqUpdatePrognose.SQL.Add(',PaketSubNr = :PaketSubNr');
//  fqUpdatePrognose.SQL.Add(',Status = :Status');
//  fqUpdatePrognose.SQL.Add('where ID = :ID');
//
//  fqUpdatePrognose.Parameters.ParamByName('PI').DataType := ftString;
//  fqUpdatePrognose.Parameters.ParamByName('PI').Size := cPI_StringSize;
//  fqUpdatePrognose.Parameters.ParamByName('PI').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('ULfdNr').DataType := ftInteger;
//  fqUpdatePrognose.Parameters.ParamByName('ULfdNr').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('AnalyseNr').DataType := ftInteger;
//  fqUpdatePrognose.Parameters.ParamByName('AnalyseNr').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('KundeNr').DataType := ftInteger;
//  fqUpdatePrognose.Parameters.ParamByName('KundeNr').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('Menge').DataType := ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('Menge').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('Einzelpreis').DataType := ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('Einzelpreis').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('RabattPreis').DataType := ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('RabattPreis').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('GesamtNetto').DataType := ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('GesamtNetto').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('GesamtBrutto').DataType := ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('GesamtBrutto').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('MwstPrz').DataType := ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('MwstPrz').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('RabattProzentNeu').DataType:= ftFloat;
//  fqUpdatePrognose.Parameters.ParamByName('RabattProzentNeu').Direction:= pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('PaketNr').DataType := ftInteger;
//  fqUpdatePrognose.Parameters.ParamByName('PaketNr').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('PaketSubNr').DataType := ftInteger;
//  fqUpdatePrognose.Parameters.ParamByName('PaketSubNr').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('Status').DataType := ftString;
//  fqUpdatePrognose.Parameters.ParamByName('Status').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('Bezeichnung').DataType := ftString;
//  fqUpdatePrognose.Parameters.ParamByName('Bezeichnung').Direction := pdInput;
//  fqUpdatePrognose.Parameters.ParamByName('ID').DataType := ftInteger;
//  fqUpdatePrognose.Parameters.ParamByName('ID').Direction := pdInput;
//
//  fqUpdatePrognose.Prepared := true;
//
//  fqPrognose := TADOQuery.Create(nil);
//  fqPrognose.Connection := fDB;
//
//  fqPrognoseSQL.Add('select');
//  fqPrognoseSQL.Add(' ID');
//  fqPrognoseSQL.Add(',PI');
//  fqPrognoseSQL.Add(',ULfdNr');
//  fqPrognoseSQL.Add(',AnalyseNr');
//  fqPrognoseSQL.Add(',Menge');
//  fqPrognoseSQL.Add(',Einzelpreis');
//  fqPrognoseSQL.Add(',RabattPreis');
//  fqPrognoseSQL.Add(',GesamtNetto');
//  fqPrognoseSQL.Add(',GesamtBrutto');
//  fqPrognoseSQL.Add(',MwstPrz');
//  fqPrognoseSQL.Add(',RabattProzentNeu');
//  fqPrognoseSQL.Add(',Bezeichnung');
//  fqPrognoseSQL.Add(',PaketNr');
//  fqPrognoseSQL.Add(',PaketSubNr');
//  fqPrognoseSQL.Add(',Status');
//  fqPrognoseSQL.Add('from PerformanceInfo_V');
//  fqPrognoseWhere.Add('where 1=1');
//  fqPrognoseWhere.Add('and PI = :PI');
//  fqPrognoseWhere.Add('and AnalyseNr = :AnalyseNr');
//  fqPrognoseWhere.Add('and ULfdNr = :ULfd');
//  fqPrognoseWhere.Add('and Geloescht = :Geloescht');
//
//  fqPrognose.SQL.AddStrings(fqPrognoseSQL);
//  fqPrognose.SQL.AddStrings(fqPrognoseWhere);
  fPerformanceInfoData := TPerformanceInfoData.Create(aConnectionString);
end;

destructor TPrognoseDB.Destroy;
begin
  FreeAndNil(fPerformanceInfoData);
  fPerformanceInfoZeilen.Free;
//  fqUpdatePrognose.Free;
//  fqPrognose.Free;
//  fqPrognoseSQL.Free;
//  fqPrognoseWhere.Free;
  fLock.Free;
  inherited Destroy;
end;

function TPrognoseDB.AddDaten(aDaten: TPerformanceInfo): Integer;
begin
  fLock.Acquire;
  try
    fPerformanceInfoZeilen.Add(aDaten.Copy);
  finally
    fLock.Leave;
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
    while (fPerformanceInfoZeilen.Count > 0) do
    begin
      fLock.Acquire;
      try
        if (fPerformanceInfoZeilen.Count > 0)then
        begin
          mPerformanceInfo := fPerformanceInfoZeilen[0].Copy;
          fPerformanceInfoZeilen.Delete(0);
        end;
      finally
        fLock.Leave;
      end;

      if Assigned(mPerformanceInfo) then
      begin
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
  end;
end;

function TPrognoseDB.SavePrognose(const aPI: Int64; aAnalyseNr: Integer; const aBezeichnung: string; aEinzelpreis, aGesamtBrutto, aGesamtNetto, aMenge, aMwstKz, aRabattPreis, aRabattProzentNeu: Double; aULfd, aPaketNr, aPaketSubNr, aKundeNr, aMitarbeiterNr: Integer): Integer;
var
  mStatus: string;
  mDatum: TDatetime;
begin
    // Um zu verhindern, dass jemand anders einen neuen Datensatz in die DB-Tabelle schreibt (mehrfache Eintraege!), wird sie mit Exklusiv-Lock geoeffnet.
    // Dazu muss eine Transaktion gestartet werden,
    // die unten im "finally"-Block beendet wird und das Lock somit auf jeden Fall entfernt wird.
  fPerformanceInfoData.DB.BeginTrans;
  try
    try
      if (fPerformanceInfoData.LadeInfoSatz(aPI,
                                            aAnalyseNr,
                                            aULfd,
                                            TAutoCloseQuery.acqDoNotAutoCloseQuery,
                                            'with(TabLockX, Holdlock)'))
      then begin
        mStatus := fPerformanceInfoData.qrInfoSatz.FieldByName('Status').AsString;
        mDatum := TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('Datum')));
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
        TConvertDatum.StaticCheckDateTimeField(TDateField(fPerformanceInfoData.qrInfoSatz.FieldByName('AbschlussDatum'))),
        TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('AbschlussZeitpunkt'))),
        TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('ErstellZeitpunktPB'))),
        TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('DruckZeitpunktPBS'))),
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
        TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('VersandZeitpunkt'))),
        TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('FertigFuerVersandZeitpunkt'))),
        fPerformanceInfoData.qrInfoSatz.FieldByName('VersandZeitpunktWer').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('AbschlussZeitpunktWer').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('PA').AsInteger,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_SiteID').AsInteger,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_Schema').AsString,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_SampleNumber').AsInteger,
        TConvertDatum.StaticCheckDateTimeField(TDateTimeField(fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_ImportiertWann'))),
        aMitarbeiterNr,
        fPerformanceInfoData.qrInfoSatz.FieldByName('GLIMS_MitarbeiterNr').AsInteger);
      except
        on e: Exception
        do begin
          fPerformanceInfoData.qrInfoSatz.Close;
          fPerformanceInfoData.DB.RollbackTrans;
          if Assigned(fInfo)
          then fInfo.Add(e.Message);
        end;
    end;
  finally
    // Tabelle ist Exklusiv-Lock geoeffnet!
    // Mit dem Beenden der Transaktion ist die Sperre wieder raus.
    if fPerformanceInfoData.DB.InTransaction
    then fPerformanceInfoData.DB.CommitTrans;
    fPerformanceInfoData.qrInfoSatz.Close;
  end;
end;



end.
