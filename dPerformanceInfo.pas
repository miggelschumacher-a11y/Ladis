
unit dPerformanceInfo;

interface

uses
  System.SysUtils, System.Classes, Typen, Data.DB, Data.Win.ADODB,
  uPerformanceInfo;

type
  TPerformanceInfoStatus = ( pfiNeu, pfiFertig );
const
  cPerformanceInfoStatus : array[TPerformanceInfoStatus] of string[12] = ('neu','fertig');
type
  TPerformanceInfoData = class(TDataModule)
    qrArbeit: TADOQuery;
    qrInfoSatz: TADOQuery;
    qrPI: TADOQuery;
    qrSuch: TADOQuery;
    prcIU: TADOStoredProc;
    qrBrow: TADOQuery;
    prcD_PerformanceInfo_PI: TADOStoredProc;
    prcU_PA_PerformanceInfo: TADOStoredProc;
    Connection: TADOConnection;
    prcI_DeletedPerformanceInfo: TADOStoredProc;
    qrHistory: TADOQuery;
    qrDelete: TADOQuery;
    qrPI_DruckPBS: TADOQuery;
    prcU_DruckZeitpunktPDF_PerformanceInfo: TADOStoredProc;
    prcU_PerformanceInfo_Patch_ErstellZeitpunktPB: TADOStoredProc;
    procedure ConnectionBeforeConnect(Sender: TObject);
  private
    fSelectSql: TStringlist;
    fOrderSql: TStringlist;
    fWhereSql: TStringlist;
    //1 Es wird keine Instanz erzeugt
    fConnectionPtr: TAdoConnection;
    class function StaticPruefeKunde(aProbe: ProbenType; aLfdNr: integer): Boolean; static;
    procedure PrepGeloeschtWhereSql;
    procedure PrepPBGisNull_WhereSql;
    procedure PrepGlimsSchemaWhereSql;
    procedure PrepID_WhereSql;
    procedure PrepAnalyseNrWhereSql;
    procedure PrepPI_WhereSql;
    procedure PrepUlfdNrWhereSql;
    procedure PrepGlimsSiteIDGroesser_WhereSql;
    procedure PrepGlimsSiteID_WhereSql;
    procedure PrepAbDatum;
    procedure PrepPA;
    procedure PrepGimsSampleNumberWhereSql;
    function GetDB: TAdoConnection;
  public
    constructor CreatePerf(AConnection: TAdoConnection = nil);
    destructor Destroy; override;
    procedure AlleLoeschen(aPI: Int64; const aBenutzer: string);
    procedure DruckZeitpunktPBS(aPI : Int64; aAnalyseNr, aULfdNr : integer);
    procedure ErstelleZeitpunktPB(aPI: Int64; aAnalyseNr, aULfdNr: integer; const aBenutzer: string; aErstellZeitpunktPB: TDateTime);
    procedure ErstelleZeitpunktFertigFuerVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime);
    procedure ErstelleZeitpunktVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime);
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: Int64; aAnalyseNr, aULfdNr, aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGeloescht: Integer; aAutoCloseQuery: TAutoCloseQuery; aDruckZeitpunktPBS, aDatum: TDateTime; aGLIMS_SiteID_Groesser, aPA: Integer; const aTableHints: string = ''): Boolean;
    function LadeNullPaAbDatum(aAbDatum: TDateTime): Boolean;
    function LadeInfoSatz(aPI: Int64; aAnalyseNr, aULfdNr: integer; aAutoCloseQuery: TAutoCloseQuery; const aTableHints: string = ''): Boolean;
    function LadeperPI_UlfdNr(aPI: Int64; aULfdNr: integer): Boolean;
    function LadePI(aPI: Int64): Boolean;
    function LadeNichtGedrucktePBG(aDataSource: TDataSource = nil): Boolean;
    function SpeicherPerfAnalyse(aID: Integer; aDatum: TDateTime; aPI: Int64; aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime; const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended; aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime; const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA, aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer; aGLIMS_ImportiertWann: TDateTime; aMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer): Integer; overload;
    procedure ProbeAbschliessen(aPI : Int64; aAnalyseNr, aULfdNr : integer);
    procedure PruefeProbe(aProbe: ProbenType);
    procedure PruefeProbeInDBx(aProbe: ProbenType); overload;
    procedure SetBelegInfo(aAnzPI, aANzPB, aAnzAnalysen : integer);
    procedure SetStatus(aPI : Int64; aAnalyseNr, aULfdNr : integer; aStatus : TPerformanceInfoStatus);
    class function StaticAlleLoeschen(aConnection: TAdoConnection; aPI: Int64; const aBenutzer: string): Boolean; static;
    class procedure StaticDruckZeitpunktPBS(aPI: Int64; aAnalyseNr, aULfdNr: integer; aConnection: TAdoConnection = nil); static;
    class procedure StaticErstelleZeitpunktPB(aPI: Int64; aAnalyseNr, aULfdNr: integer; const aBenutzer: string; aErstellZeitpunktPB: TDateTime; aConnection: TAdoConnection = nil); static;
    class procedure StaticErstelleZeitpunktFertigfuerVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime; aConnection: TAdoConnection = nil); static;
    class procedure StaticErstelleZeitpunktVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime; aConnection: TAdoConnection = nil); static;
    class procedure StaticProbeAbschliessen(aPI: Int64; aAnalyseNr, aULfdNr: integer; aConnection: TAdoConnection = nil); static;
    class procedure StaticPruefeProbe(aProbe: ProbenType; aConnection: TAdoConnection = nil);
    class procedure StaticSetBelegInfo(aAnzPI, aANzPB, aAnzAnalysen: integer; aConnection: TAdoConnection = nil); static;
    class procedure StaticSetStatus(aPI: Int64; aAnalyseNr, aULfdNr: integer; aStatus: TPerformanceInfoStatus; aConnection: TAdoConnection = nil); static;
    function Loesche(aID: Integer): Boolean;
    procedure InsertIntoDeletedPerformanceInfo(const aPI: string; aAnalyseNr, aULfdNr: integer; const aBenutzer: string);
    function LoescheMitHistorie(aID: Integer; aPerformanceInfo: TPerformanceInfo; const aAnwender, aStatus: string): Integer;
    function InsertLoeschHistorie(aPerformanceInfo: TPerformanceInfo; const aAnwender, aStatus: string): Integer;
    procedure EvalData(aStartJahr, aStartMonat: Integer);
    class procedure StaticEvalData(aVonJahr, aVonMonat: Integer; aConnection: TAdoConnection = nil); static;
    class function StaticSucheProbenGlimsEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer; aConnection: TAdoConnection = nil): Boolean; static;
    function EvalGlimsEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_MitarbeiterNr: Integer; aDatum: TDateTime; aPI: Int64; aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime; const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended; aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime; const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA: Integer; aGLIMS_ImportiertWann: TDateTime; var aLadisMitarbeiterNr: Integer): Boolean;
    class function StaticEvalGlimsEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_MitarbeiterNr: Integer; aDatum: TDateTime; aPI: Int64; aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime; const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended; aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime; const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA: Integer; aGLIMS_ImportiertWann: TDateTime; var aLadisMitarbeiterNr: Integer; aConnection: TAdoConnection = nil): Boolean; static;
    function SucheGlimsProbenEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer): Boolean;
    function SucheGlimsPruefEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aULfd: Integer; const aTableHints: string = ''): Boolean;
    procedure DoEvalPA;
    class procedure StaticDoEvalPA(aConnection: TAdoConnection); static;
    function CheckDruckPBS(aPI: Int64): Boolean;
    class function StaticCheckDruckPBS(aPI: Int64): Boolean; static;
    class procedure Static_U_DruckZeitpunktPDF_PerformanceInfo(const aBenutzer: string; aPI: string; aUlfd, aAnalyseNr: Integer; aDruckZeitpunktPDF: TDateTime); static;
    procedure U_DruckZeitpunktPDF_PerformanceInfo(const aBenutzer, aPI: string; aUlfd, aAnalyseNr: Integer; aDruckZeitpunktPDF: TDateTime);
    /// <summary>
    /// Füllt in StandortInfo.dbo.PerformanceInfo (über die View dbo.PerformanceInfo_V)
    /// das Feld ErstellZeitpunktPB mit dem
    /// Wert aus DruckZeitpunktPDF – aber nur, wenn
    /// - ErstellZeitpunktPB noch leer (NULL) ist und
    /// - DruckZeitpunktPDF gefüllt (nicht NULL) ist.
    /// Dabei wird auch ErstellZeitpunktPB_Wer aus
    /// DruckZeitpunktPDF_Wer übernommen, sofern es noch leer ist.
    /// </summary>
    function U_PerformanceInfo_Patch_ErstellZeitpunktPB(const aPI: string; aUlfd, aAnalyseNr: Integer): Boolean;
    property DB: TAdoConnection read GetDB;
  end;

implementation

uses
  Funktion, Calls, Sonstig, TypInfo, uStringlistEx, uProbe, Variants, uProbeConst, JclStrings,
  DateUtils, uPruefsatz, uMitarbeiterOrdner, uException, uConvertDatum, Bemerkung, Inifiles,
  dDB, Forms;

  {$R *.dfm}

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPerformanceInfoData *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPerformanceInfoData.CreatePerf(AConnection: TAdoConnection = nil);
begin
  inherited Create(nil);

  if Assigned(aConnection)
  then fConnectionPtr := aConnection
  else fConnectionPtr := Connection;

  fWhereSql := TStringList.Create();
  fOrderSql := TStringList.Create();

  prcIU.Connection := fConnectionPtr;
  prcD_PerformanceInfo_PI.Connection := fConnectionPtr;
  prcU_PA_PerformanceInfo.Connection := fConnectionPtr;
  prcI_DeletedPerformanceInfo.Connection := fConnectionPtr;
  qrBrow.Connection := fConnectionPtr;
  qrArbeit.Connection := fConnectionPtr;
  qrPI.Connection := fConnectionPtr;
  qrSuch.Connection := fConnectionPtr;
  qrInfoSatz.Connection := fConnectionPtr;

  fSelectSql := TStringList.Create();
  fSelectSql.Add('SELECT');
  fSelectSql.Add('ID');
  fSelectSql.Add(',Datum');
  fSelectSql.Add(',PI');
  fSelectSql.Add(',AnalyseNr');
  fSelectSql.Add(',ULfdnr');
  fSelectSql.Add(',Status');
  fSelectSql.Add(',cast(AbschlussDatum as datetime) AbschlussDatum');
  fSelectSql.Add(',AbschlussZeitpunkt');
  fSelectSql.Add(',ErstellZeitpunktPB');
  fSelectSql.Add(',DruckZeitpunktPBS');
  fSelectSql.Add(',Bezeichnung');
  fSelectSql.Add(',Geloescht');
  fSelectSql.Add(',Menge');
  fSelectSql.Add(',Einzelpreis');
  fSelectSql.Add(',RabattPreis');
  fSelectSql.Add(',GesamtNetto');
  fSelectSql.Add(',GesamtBrutto');
  fSelectSql.Add(',RabattProzentNeu');
  fSelectSql.Add(',MwstPrz');
  fSelectSql.Add(',PaketNr');
  fSelectSql.Add(',PaketSubNr');
  fSelectSql.Add(',KundeNr');
  fSelectSql.Add(',VersandZeitpunkt');
  fSelectSql.Add(',FertigFuerVersandZeitpunkt');
  fSelectSql.Add(',VersandZeitpunktWer');
  fSelectSql.Add(',AbschlussZeitpunktWer');
  fSelectSql.Add(',PA');
  fSelectSql.Add(',GLIMS_SiteID');
  fSelectSql.Add(',GLIMS_Schema');
  fSelectSql.Add(',GLIMS_SampleNumber');
  fSelectSql.Add(',GLIMS_ImportiertWann');
  fSelectSql.Add(',MitarbeiterNr');
  fSelectSql.Add(',GLIMS_MitarbeiterNr');
  fSelectSql.Add(',ErstellZeitpunktPB_Wer');
  fSelectSql.Add('FROM PerformanceInfo_V');

  qrPI.Sql.Clear;
  qrPI.Sql.AddStrings(fSelectSql);

  qrSuch.Sql.Clear;
  qrSuch.Sql.AddStrings(fSelectSql);

  qrDelete.Connection := fConnectionPtr;
  qrDelete.SQL.Add('delete PerformanceInfo_V where ID = :ID');
  qrDelete.Parameters.ParamByName('ID').Direction := TParameterDirection.pdInput;
  qrDelete.Parameters.ParamByName('ID').DataType := ftInteger;
  qrDelete.Prepared := true;

  qrHistory.Connection := fConnectionPtr;
  qrHistory.SQL.Add('insert into Deleted_PerformanceInfo_V(');
  qrHistory.SQL.Add(' Datum');
  qrHistory.SQL.Add(',PI');
  qrHistory.SQL.Add(',AnalyseNr');
  qrHistory.SQL.Add(',ULfdnr');
  qrHistory.SQL.Add(',Status');
  qrHistory.SQL.Add(',AbschlussDatum');
  qrHistory.SQL.Add(',AbschlussZeitpunkt');
  qrHistory.SQL.Add(',ErstellZeitpunktPB');
  qrHistory.SQL.Add(',DruckZeitpunktPBS');
  qrHistory.SQL.Add(',Bezeichnung');
  qrHistory.SQL.Add(',Geloescht');
  qrHistory.SQL.Add(',Menge');
  qrHistory.SQL.Add(',Einzelpreis');
  qrHistory.SQL.Add(',RabattPreis');
  qrHistory.SQL.Add(',GesamtNetto');
  qrHistory.SQL.Add(',GesamtBrutto');
  qrHistory.SQL.Add(',RabattProzentNeu');
  qrHistory.SQL.Add(',MwstPrz');
  qrHistory.SQL.Add(',PaketNr');
  qrHistory.SQL.Add(',PaketSubNr');
  qrHistory.SQL.Add(',LoeschWer');
  qrHistory.SQL.Add(',VersandZeitpunkt');
  qrHistory.SQL.Add(')values(');
  qrHistory.SQL.Add(' :Datum');
  qrHistory.SQL.Add(',:PI');
  qrHistory.SQL.Add(',:AnalyseNr');
  qrHistory.SQL.Add(',:ULfdnr');
  qrHistory.SQL.Add(',:Status');
  qrHistory.SQL.Add(',:AbschlussDatum');
  qrHistory.SQL.Add(',:AbschlussZeitpunkt');
  qrHistory.SQL.Add(',:ErstellZeitpunktPB');
  qrHistory.SQL.Add(',:DruckZeitpunktPBS');
  qrHistory.SQL.Add(',:Bezeichnung');
  qrHistory.SQL.Add(',:Geloescht');
  qrHistory.SQL.Add(',:Menge');
  qrHistory.SQL.Add(',:Einzelpreis');
  qrHistory.SQL.Add(',:RabattPreis');
  qrHistory.SQL.Add(',:GesamtNetto');
  qrHistory.SQL.Add(',:GesamtBrutto');
  qrHistory.SQL.Add(',:RabattProzentNeu');
  qrHistory.SQL.Add(',:MwstPrz');
  qrHistory.SQL.Add(',:PaketNr');
  qrHistory.SQL.Add(',:PaketSubNr');
  qrHistory.SQL.Add(',:LoeschWer');
  qrHistory.SQL.Add(',:VersandZeitpunkt');
  qrHistory.SQL.Add(') set :ID = scope_identity()');
//  qrHistory.SQL.SaveToFile('Sql.txt');
  qrHistory.Parameters.ParamByName('Datum').DataType := ftDateTime;
  qrHistory.Parameters.ParamByName('Datum').Direction := pdInput;
  qrHistory.Parameters.ParamByName('PI').DataType := ftString;
  qrHistory.Parameters.ParamByName('PI').Size := cPI_StringSize;
  qrHistory.Parameters.ParamByName('PI').Direction := pdInput;
  qrHistory.Parameters.ParamByName('ULfdNr').DataType := ftInteger;
  qrHistory.Parameters.ParamByName('ULfdNr').Direction := pdInput;
  qrHistory.Parameters.ParamByName('AnalyseNr').DataType := ftInteger;
  qrHistory.Parameters.ParamByName('AnalyseNr').Direction := pdInput;
  qrHistory.Parameters.ParamByName('Menge').DataType := ftFloat;
  qrHistory.Parameters.ParamByName('Menge').Direction := pdInput;
  qrHistory.Parameters.ParamByName('Einzelpreis').DataType := ftFloat;
  qrHistory.Parameters.ParamByName('Einzelpreis').Direction := pdInput;
  qrHistory.Parameters.ParamByName('RabattPreis').DataType := ftFloat;
  qrHistory.Parameters.ParamByName('RabattPreis').Direction := pdInput;
  qrHistory.Parameters.ParamByName('GesamtNetto').DataType := ftFloat;
  qrHistory.Parameters.ParamByName('GesamtNetto').Direction := pdInput;
  qrHistory.Parameters.ParamByName('GesamtBrutto').DataType := ftFloat;
  qrHistory.Parameters.ParamByName('GesamtBrutto').Direction := pdInput;
  qrHistory.Parameters.ParamByName('MwstPrz').DataType := ftFloat;
  qrHistory.Parameters.ParamByName('MwstPrz').Direction := pdInput;
  qrHistory.Parameters.ParamByName('RabattProzentNeu').DataType:= ftFloat;
  qrHistory.Parameters.ParamByName('RabattProzentNeu').Direction:= pdInput;
  qrHistory.Parameters.ParamByName('PaketNr').DataType := ftInteger;
  qrHistory.Parameters.ParamByName('PaketNr').Direction := pdInput;
  qrHistory.Parameters.ParamByName('PaketSubNr').DataType := ftInteger;
  qrHistory.Parameters.ParamByName('PaketSubNr').Direction := pdInput;
  qrHistory.Parameters.ParamByName('Status').DataType := ftString;
  qrHistory.Parameters.ParamByName('Status').Direction := pdInput;
  qrHistory.Parameters.ParamByName('Bezeichnung').DataType := ftString;
  qrHistory.Parameters.ParamByName('Bezeichnung').Direction := pdInput;
  qrHistory.Parameters.ParamByName('LoeschWer').DataType := ftString;
  qrHistory.Parameters.ParamByName('LoeschWer').Direction := pdInput;
  qrHistory.Parameters.ParamByName('VersandZeitpunkt').DataType := ftDateTime;
  qrHistory.Parameters.ParamByName('VersandZeitpunkt').Direction := pdInput;
  qrHistory.Parameters.ParamByName('AbschlussDatum').DataType := ftDateTime;
  qrHistory.Parameters.ParamByName('AbschlussDatum').Direction := pdInput;
  qrHistory.Parameters.ParamByName('AbschlussZeitpunkt').DataType := ftDateTime;
  qrHistory.Parameters.ParamByName('AbschlussZeitpunkt').Direction := pdInput;
  qrHistory.Parameters.ParamByName('ErstellZeitpunktPB').DataType := ftDateTime;
  qrHistory.Parameters.ParamByName('ErstellZeitpunktPB').Direction := pdInput;
  qrHistory.Parameters.ParamByName('DruckZeitpunktPBS').DataType := ftDateTime;
  qrHistory.Parameters.ParamByName('DruckZeitpunktPBS').Direction := pdInput;
  qrHistory.Parameters.ParamByName('Geloescht').DataType := ftInteger;
  qrHistory.Parameters.ParamByName('Geloescht').Direction := pdInput;
  qrHistory.Parameters.ParamByName('ID').DataType := ftInteger;
  qrHistory.Parameters.ParamByName('ID').Direction := pdReturnValue;
  qrHistory.Prepared := true;
end;

destructor TPerformanceInfoData.Destroy;
begin
  if Assigned(fOrderSql)
  then FreeAndNil(fOrderSql);

  if Assigned(fWhereSql)
  then FreeAndNil(fWhereSql);

  if Assigned(fSelectSql)
  then FreeAndNil(fSelectSql);

  inherited;
end;

procedure TPerformanceInfoData.AlleLoeschen(aPI: Int64; const aBenutzer: string);
begin
  try
    prcD_PerformanceInfo_PI.Parameters.Refresh;
    prcD_PerformanceInfo_PI.Parameters.ParamByName('@PI').Value := aPI;
    prcD_PerformanceInfo_PI.Parameters.ParamByName('@Benutzer').Value := aBenutzer;
    prcD_PerformanceInfo_PI.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TPerformanceInfoData.AlleLoeschen'+#13#10+E.Message);
  end;
end;

function TPerformanceInfoData.CheckDruckPBS(aPI: Int64): Boolean;
begin
  qrPI_DruckPBS.Close;
  qrPI_DruckPBS.Parameters.ParamValues['PI'] := aPI;
  qrPI_DruckPBS.Open;
  result := qrPI_DruckPBS.IsEmpty;
  qrPI_DruckPBS.Close;
end;

procedure TPerformanceInfoData.ConnectionBeforeConnect(Sender: TObject);
begin
  Connection.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TPerformanceInfoData.DoEvalPA;
var
  mAbDatum: TDateTime;
  mAbDatumOffset: integer;
  mIni: TInifile;
  mPruefKey,
  mFilePath: string;
  mLadisPruefSatz: PruefType;
begin
  mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
  if(FileExists(mFilePath))then
  begin
    mIni := TIniFile.Create(mFilePath);
    try
      // AbDatum-Offset aus Ini holen
      mAbDatumOffset := mIni.ReadInteger('Auto-Action','AbDatumOffset',7);
      mAbDatum := Trunc(now - mAbDatumOffset);
      // Lade Daten aus PerformanceInfo ohne PA
      if LadeNullPaAbDatum(mAbDatum)
      then begin
        // Daten aus PerformanceInfo ohne PA sind vorhanden
        qrInfoSatz.First;
        while not qrInfoSatz.Eof
        do begin
          try
            try
              mPruefKey := TPruefSatz.StaticGetPruefKey(TProbe.StaticExtractPiDat(qrInfoSatz.FieldByName('PI').AsString),
                                                        TProbe.StaticExtractPiLfd(qrInfoSatz.FieldByName('PI').AsString),
                                                        qrInfoSatz.FieldByName('ULfdnr').AsInteger);
              // Lade Ladis-Prüfsatz
              if not TPruefsatz.StaticLoadPruefsatz(mPruefKey,mLadisPruefSatz)
              or (mLadisPruefSatz.PaNr <= 0)
              // Ladis-Prüfsatz konnte NICHT geladen werden oder PA ist nicht gesetzt
              then continue;

              prcU_PA_PerformanceInfo.Parameters.Refresh;
              // Ladis-Prüfsatz konnte geladen werden und PA ist gesetzt
              // PA aus Ladis-Prüfsatz in PerformanceInfo eintragen
              prcU_PA_PerformanceInfo.Parameters.ParamByName('@PA').Value := mLadisPruefSatz.PaNr;
              // Datensatz-Schlüssel aus Query setzen
              prcU_PA_PerformanceInfo.Parameters.ParamByName('@ID').Value := qrInfoSatz.FieldByName('ID').AsInteger;
              // PerformanceInfo mit PA-Nr. in DB zurückschreiben
              prcU_PA_PerformanceInfo.ExecProc;
            except
              { TODO : on E:EUngueltigePI }
              on E:EUngueltigePI
              do; // Nichts tun
              { TODO : on E:EUngueltigesDatum }
              on E:EUngueltigesDatum
              do; // Nichts tun
            end;
          finally
            qrInfoSatz.Next;
          end;
        end;//while
      end;//if
    finally
      mIni.Free;
    end;
  end;//if
end;

procedure TPerformanceInfoData.DruckZeitpunktPBS(aPI : Int64; aAnalyseNr, aULfdNr : integer);
begin
  // Ist der Infosatz vorhanden?
  if not LadeInfoSatz(aPI,aAnalyseNr,aULfdNr, TAutoCloseQuery.acqDoNotAutoCloseQuery)
  // oder ist der PBS schon gedruckt?
  or not qrInfoSatz.FieldByName('DruckZeitpunktPBS').IsNull
  then begin
    // Es gibt es den Infosatz nicht oder der PBS ist schon gedruckt.
    exit;
  end;

  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('update PerformanceInfo_V set ');
  qrArbeit.Sql.Add('  DruckZeitpunktPBS = getdate()');
  qrArbeit.Sql.Add('where PI = :PI');
  qrArbeit.Sql.Add('and AnalyseNr = :AnalyseNr');
  qrArbeit.Sql.Add('and ULfdNr = :ULfdNr');
  qrArbeit.Parameters.ParamByName('PI').Value := aPI;
  qrArbeit.Parameters.ParamByName('ULfdNr').Value := aULfdNr;
  qrArbeit.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrArbeit.ExecSQL;
end;

procedure TPerformanceInfoData.ErstelleZeitpunktFertigFuerVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime);
begin
  // Ist der Infosatz vorhanden?
  if not LadeInfoSatz(aPI,aAnalyseNr,aULfdNr, TAutoCloseQuery.acqDoNotAutoCloseQuery) then
  begin
    // Es gibt den Infosatz nicht oder das Erstellen des Prüfberichtes ist schon geloggt.
    exit;
  end;

  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('update PerformanceInfo_V set ');
  qrArbeit.Sql.Add('   FertigFuerVersandZeitpunkt = :Zeitpunkt');
  qrArbeit.Sql.Add('where PI = :PI');
  qrArbeit.Sql.Add('and AnalyseNr = :AnalyseNr');
  qrArbeit.Sql.Add('and ULfdNr = :ULfdNr');
  qrArbeit.Parameters.ParamByName('PI').Value := aPI;
  qrArbeit.Parameters.ParamByName('ULfdNr').Value := aULfdNr;
  qrArbeit.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrArbeit.Parameters.ParamByName('Zeitpunkt').Value := aZeitpunkt;
  qrArbeit.ExecSQL;
end;

procedure TPerformanceInfoData.ErstelleZeitpunktPB(aPI: Int64; aAnalyseNr, aULfdNr: integer; const aBenutzer: string; aErstellZeitpunktPB: TDateTime);
begin
  // Ist der Infosatz vorhanden?
  if not LadeInfoSatz(aPI,aAnalyseNr,aULfdNr, TAutoCloseQuery.acqDoNotAutoCloseQuery)
  // oder ist das Erstellen des Prüfberichtes schon geloggt
//  or not qrInfoSatz.FieldByName('ErstellZeitpunktPB').IsNull
  then
  begin
    // Es gibt den Infosatz nicht oder das Erstellen des Prüfberichtes ist schon geloggt.
    exit;
  end;

  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('update PerformanceInfo_V set ');
  qrArbeit.Sql.Add('   ErstellZeitpunktPB = :ErstellZeitpunktPB');
  qrArbeit.Sql.Add('  ,ErstellZeitpunktPB_Wer = :ErstellZeitpunktPB_Wer');
  qrArbeit.Sql.Add('where PI = :PI');
  qrArbeit.Sql.Add('and ULfdNr = :ULfdNr');
  qrArbeit.Sql.Add('and AnalyseNr = :AnalyseNr');
  qrArbeit.Parameters.ParamByName('PI').Value := aPI;
  qrArbeit.Parameters.ParamByName('ULfdNr').Value := aULfdNr;
  qrArbeit.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrArbeit.Parameters.ParamByName('ErstellZeitpunktPB').Value := Trunc(aErstellZeitpunktPB);
  qrArbeit.Parameters.ParamByName('ErstellZeitpunktPB_Wer').Value := aBenutzer;
  qrArbeit.ExecSQL;
end;

procedure TPerformanceInfoData.ErstelleZeitpunktVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime);
begin
  // Ist der Infosatz vorhanden?
  if not LadeInfoSatz(aPI,aAnalyseNr,aULfdNr, TAutoCloseQuery.acqDoNotAutoCloseQuery) then
  begin
    // Es gibt den Infosatz nicht oder das Erstellen des Prüfberichtes ist schon geloggt.
    exit;
  end;

  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('update PerformanceInfo_V set ');
  qrArbeit.Sql.Add('   VersandZeitpunkt = :Zeitpunkt');
  qrArbeit.Sql.Add('  ,VersandZeitpunktWer = :Anwender');
  qrArbeit.Sql.Add('where PI = :PI');
  qrArbeit.Sql.Add('and AnalyseNr = :AnalyseNr');
  qrArbeit.Sql.Add('and ULfdNr = :ULfdNr');
  qrArbeit.Parameters.ParamByName('PI').Value := aPI;
  qrArbeit.Parameters.ParamByName('ULfdNr').Value := aULfdNr;
  qrArbeit.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrArbeit.Parameters.ParamByName('Zeitpunkt').Value := aZeitpunkt;
  qrArbeit.Parameters.ParamByName('Anwender').Value := JclStrings.StrLeft(Calls.ZugriffKomplettName,50);
  qrArbeit.ExecSQL;
end;

procedure TPerformanceInfoData.EvalData(aStartJahr, aStartMonat: Integer);
var
  mFound : Boolean;
  st : Ansistring;
  mPruefsatz : PruefType;
  sn,mx : Integer;
  mVonMonat, j,m, mJahr, mMonat, mBisMonat: Integer;
  mHeute: TDatetime;
  mPI64: int64;
  mProbe: TProbe;
  mBemerkungPA: string;
  mLadisProbe: ProbenType;
begin
  st:='';
  sn := 0;
  mProbe:= TProbe.Create;
  try
    PruefVz.FirstStr(st,sn,mFound);
    while mFound
    do begin
      LoadPruef(sn, mPruefsatz);
      mProbe.LoadProbe(TPruefsatz.StaticGetPI(mPruefSatz),
                       false // Keine Pruefsaetze laden
                      );

      mLadisProbe := mProbe.LadisProbe;
      Sonstig.SetStr(mBemerkungPA,mLadisProbe.PaBemerkung, Length(mLadisProbe.PaBemerkung));

      TryStrToInt64(TPruefsatz.StaticGetPI(mPruefSatz), mPI64);
      if not LadeInfoSatz(mPI64,
                          mPruefsatz.Analyseart,
                          mPruefsatz.ULfd,
                          TAutoCloseQuery.acqDoNotAutoCloseQuery)
      then begin
        SpeicherPerfAnalyse(
          0, // ID
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr),
          mPI64,
          mPruefsatz.Analyseart,
          mPruefsatz.ULfd,
          cPerformanceInfoStatus[TPerformanceInfoStatus.pfiNeu], // Status
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('AbschlussDatum').AsDateTime,
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('AbschlussZeitpunkt').AsDateTime,
          now, //qrSuch.FieldByName('ErstellZeitpunktPB').AsDateTime,
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('DruckZeitpunktPBS').AsDateTime,
          '', // Bezeichnung
          0, // Geloescht,
          0, // Menge
          0, // Einzelpreis
          0, // RabattPreis
          0, // GesamtNetto
          0, // GesamtBrutto'
          0, // RabattProzentNeu
          0, // MwstPrz
          0, // PaketNr
          0, // PaketSubNr
          0, // KundeNr
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('VersandZeitpunkt').AsInteger,
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('FertigFuerVersandZeitpunkt').AsDateTime,
          '', // VersandZeitpunktWer
          '', // AbschlussZeitpunktWer
          mPruefSatz.PaNr,
          0, //  GLIMS_SiteID,
          '', // GLIMS_Schema,
          0, //  GLIMS_SampleNumber
          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // GLIMS_ImportiertWann,
          0, // Ladis_MitarbeiterNr,
          0 // GLIMS_MitarbeiterNr
          );
      end;//if

      PruefVz.NextStr(st,sn,mFound);
    end;

    mHeute := now;
    mJahr := DateUtils.YearOf(mHeute);
    mMonat := DateUtils.MonthOf(mHeute);
    mVonMonat := aStartMonat;

    for j := aStartJahr to mJahr
    do begin
      if(j = mJahr)
      then mBisMonat := mMonat
      else mBisMonat := 12;

      for m := mVonMonat to mBisMonat
      do begin
        OpenArchiv(GetMJ(m,j));
        ArPruefVz.SetQuickFlag(true);
        st:='';
        ArPruefVz.FirstStr(st,sn,mFound);
        while mFound
        do begin
          LoadArPruef(sn,mPruefsatz);

          mProbe.LoadProbe(TPruefsatz.StaticGetPI(mPruefSatz),
                           false // Keine Pruefsaetze laden
                          );
          mLadisProbe := mProbe.LadisProbe;

          TryStrToInt64(TPruefsatz.StaticGetPI(mPruefSatz), mPI64);
          if not LadeInfoSatz(mPI64,
                              mPruefsatz.Analyseart,
                              mPruefsatz.ULfd,
                              TAutoCloseQuery.acqDoNotAutoCloseQuery)
          then begin
            SpeicherPerfAnalyse(
              0, // ID
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr),
              mPI64,
              mPruefsatz.Analyseart,
              mPruefsatz.ULfd,
              cPerformanceInfoStatus[TPerformanceInfoStatus.pfiNeu], // Status
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // AbschlussDatum
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // AbschlussZeitpunkt
              now, //ErstellZeitpunktPB
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // DruckZeitpunktPBS
              '', // Bezeichnung
              0, // Geloescht,
              0, // Menge
              0, // Einzelpreis
              0, // RabattPreis
              0, // GesamtNetto
              0, // GesamtBrutto'
              0, // RabattProzentNeu
              0, // MwstPrz
              0, // PaketNr
              0, // PaketSubNr
              0, // KundeNr
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // VersandZeitpunkt
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // FertigFuerVersandZeitpunkt
              '', // VersandZeitpunktWer
              '', // AbschlussZeitpunktWer
              mPruefsatz.PaNr,
              0, //  GLIMS_SiteID,
              '', // GLIMS_Schema,
              0, //  GLIMS_SampleNumber
              StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // GLIMS_ImportiertWann,
              0, // Ladis_MitarbeiterNr,
              0  // GLIMS_MitarbeiterNr
              );
          end;//if

          ArPruefVz.NextStr(st,sn,mFound);
        end;
      end;
      mVonMonat := 1;
    end; //for
  finally
    mProbe.Free;
  end;
end;

function TPerformanceInfoData.EvalGlimsEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_MitarbeiterNr: Integer; aDatum: TDateTime; aPI: Int64; aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime; const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended; aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime; const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA: Integer; aGLIMS_ImportiertWann: TDateTime; var aLadisMitarbeiterNr: Integer): Boolean;
var
  mLadis_MitarbeiterNr: integer;
  mGLIMS_MitarbeiterNrGefunden: Boolean;
  mFehler: TStringlist;
  mBezeichnung: string;
begin
  mGLIMS_MitarbeiterNrGefunden := TMitarbeiterOrdnerData.StaticSucheLadisMitarbeiterNr(aGLIMS_MitarbeiterNr,
                                                                                       aLadisMitarbeiterNr);
{ Diesen Code-Block nur im Test deaktivieren. }
//  if not mGLIMS_MitarbeiterNrGefunden
//  then begin
//    mFehler:= TStringlist.Create;
//    try
//      mFehler.Add(Format('GLIMS_SiteID: %d',[aGLIMS_SiteID]));
//      mFehler.Add(Format('GLIMS_Schema: %s',[aGLIMS_Schema]));
//      mFehler.Add(Format('GLIMS_SampleNumber: %d',[aGLIMS_SampleNumber]));
//      mFehler.Add('');
//      mFehler.Add('GLIMS-Mitarbeiter-Nr. nicht gefunden!');
//      raise EGLIMS_MitarbeiterNrNichtGefunden.Create(mFehler.Text);
//    finally
//      mFehler.Free;
//    end;
//  end;//if

//  if(aLadisMitarbeiterNr <= 0)
//  then begin
//    mFehler:= TStringlist.Create;
//    try
//      mFehler.Add(Format('GLIMS_SiteID: %d',[aGLIMS_SiteID]));
//      mFehler.Add(Format('GLIMS_Schema: %s',[aGLIMS_Schema]));
//      mFehler.Add(Format('GLIMS_SampleNumber: %d',[aGLIMS_SampleNumber]));
//      mFehler.Add('');
//      mFehler.Add('Ladis-Mitarbeiter-Nr. nicht gefunden!');
//      raise ELadisMitarbeiterNrNichtGefunden.Create(mFehler.Text);
//    finally
//      mFehler.Free;
//    end;
//  end;//if

  self.DB.BeginTrans;
  try
    if(SucheGlimsPruefEintrag(aGLIMS_SiteID,
                              aGLIMS_Schema,
                              aGLIMS_SampleNumber,
                              aULfdNr,
                              'with(TabLockX, Holdlock)') = true)
    then begin
      // Es gibt schon einen Eintrag in der PerformanceInfo-Tabelle
      if(aAnalyseNr = qrSuch.FieldByName('AnalyseNr').AsInteger)
      then mBezeichnung := qrSuch.FieldByName('Bezeichnung').AsString
      else mBezeichnung := aBeZeichnung;

      SpeicherPerfAnalyse(
        qrSuch.FieldByName('ID').AsInteger,
        qrSuch.FieldByName('Datum').AsDateTime,
        aPI,
        aAnalyseNr,
        aULfdNr,
        qrSuch.FieldByName('Status').AsString,
        qrSuch.FieldByName('AbschlussDatum').AsDateTime,
        qrSuch.FieldByName('AbschlussZeitpunkt').AsDateTime,
        qrSuch.FieldByName('ErstellZeitpunktPB').AsDateTime,
        qrSuch.FieldByName('DruckZeitpunktPBS').AsDateTime,
        mBezeichnung,
        qrSuch.FieldByName('Geloescht').AsInteger,
        qrSuch.FieldByName('Menge').AsFloat,
        qrSuch.FieldByName('Einzelpreis').AsFloat,
        qrSuch.FieldByName('RabattPreis').AsFloat,
        qrSuch.FieldByName('GesamtNetto').AsFloat,
        qrSuch.FieldByName('GesamtBrutto').AsFloat,
        qrSuch.FieldByName('RabattProzentNeu').AsFloat,
        qrSuch.FieldByName('MwstPrz').AsFloat,
        qrSuch.FieldByName('PaketNr').AsInteger,
        qrSuch.FieldByName('PaketSubNr').AsInteger,
        aKundeNr,
        qrSuch.FieldByName('VersandZeitpunkt').AsDateTime,
        qrSuch.FieldByName('FertigFuerVersandZeitpunkt').AsDateTime,
        qrSuch.FieldByName('VersandZeitpunktWer').AsString,
        qrSuch.FieldByName('AbschlussZeitpunktWer').AsString,
        aPA,
        aGLIMS_SiteID,
        aGLIMS_Schema,
        aGLIMS_SampleNumber,
        aGLIMS_ImportiertWann,
        aLadisMitarbeiterNr,
        aGLIMS_MitarbeiterNr
        );
    end else
    begin
      // Es gibt noch keinen Eintrag in der PerformanceInfo-Tabelle
      SpeicherPerfAnalyse(
          0, // ID
          aDatum,
          aPI,
          aAnalyseNr,
          aULfdNr,
          aStatus,
          aAbschlussDatum,
          aAbschlussZeitpunkt,
          aErstellZeitpunktPB,
          aDruckZeitpunktPBS,
          aBezeichnung,
          aGeloescht,
          aMenge,
          aEinzelpreis,
          aRabattPreis,
          aGesamtNetto,
          aGesamtBrutto,
          aRabattProzentNeu,
          aMwstPrz,
          aPaketNr,
          aPaketSubNr,
          aKundeNr,
          aVersandZeitpunkt,
          aFertigFuerVersandZeitpunkt,
          aVersandZeitpunktWer,
          aAbschlussZeitpunktWer,
          aPA,
          aGLIMS_SiteID,
          aGLIMS_Schema,
          aGLIMS_SampleNumber,
          aGLIMS_ImportiertWann,
          aLadisMitarbeiterNr,
          aGLIMS_MitarbeiterNr
          );
    end;//if
    self.DB.CommitTrans;
  except
    on  E: Exception
    do begin
      self.DB.RollbackTrans;
      raise E;
    end;
  end;
end;

function TPerformanceInfoData.GetDB: TAdoConnection;
begin
  result := DataDB.MainCon;
end;

procedure TPerformanceInfoData.InsertIntoDeletedPerformanceInfo(const aPI: string; aAnalyseNr, aULfdNr: integer; const aBenutzer: string);
begin
  try
    prcI_DeletedPerformanceInfo.Parameters.Refresh;
    TDataDB.StaticSetStringProcPara(prcI_DeletedPerformanceInfo.Parameters.ParamByName('@PI'),aPI);
    prcI_DeletedPerformanceInfo.Parameters.ParamByName('@AnalyseNr').value := aAnalyseNr;
    prcI_DeletedPerformanceInfo.Parameters.ParamByName('@ulfd').value := aULfdNr;
    TDataDB.StaticSetStringProcPara(prcI_DeletedPerformanceInfo.Parameters.ParamByName('@LoeschWer'),aBenutzer);
    prcI_DeletedPerformanceInfo.ExecProc;
  except
    on E: Exception
    do raise Exception.CreateFmt('TPerformanceInfoData.Loesche'+#13#10+'%s',[E.Message]);
  end;
end;

function TPerformanceInfoData.InsertLoeschHistorie(aPerformanceInfo: TPerformanceInfo; const aAnwender, aStatus: string): Integer;
begin
  qrHistory.Parameters.ParamByName('PI').Value := aPerformanceInfo.PI;
  qrHistory.Parameters.ParamByName('ULfdNr').Value := aPerformanceInfo.ULfdnr;
  qrHistory.Parameters.ParamByName('AnalyseNr').Value := aPerformanceInfo.AnalyseNr;
  qrHistory.Parameters.ParamByName('Menge').Value := aPerformanceInfo.Menge;
  qrHistory.Parameters.ParamByName('Einzelpreis').Value := aPerformanceInfo.Einzelpreis;
  qrHistory.Parameters.ParamByName('RabattPreis').Value := aPerformanceInfo.RabattPreis;
  qrHistory.Parameters.ParamByName('GesamtNetto').Value := aPerformanceInfo.GesamtNetto;
  qrHistory.Parameters.ParamByName('GesamtBrutto').Value := aPerformanceInfo.GesamtBrutto;
  qrHistory.Parameters.ParamByName('MwstPrz').Value := 0;//aPerformanceInfo.0;;
  qrHistory.Parameters.ParamByName('RabattProzentNeu').Value:= aPerformanceInfo.RabattPrz;
  qrHistory.Parameters.ParamByName('PaketNr').Value := aPerformanceInfo.PaketNr;
  qrHistory.Parameters.ParamByName('PaketSubNr').Value := aPerformanceInfo.PaketSubNr;
  qrHistory.Parameters.ParamByName('Status').Value := aStatus;
  qrHistory.Parameters.ParamByName('Bezeichnung').Value := aPerformanceInfo.Bezeichnung;
  qrHistory.Parameters.ParamByName('LoeschWer').Value := aAnwender;
  qrHistory.ExecSQL;
  result := (qrHistory.Parameters.ParamByName('ID').Value);
end;

function TPerformanceInfoData.LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: Int64; aAnalyseNr, aULfdNr, aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGeloescht: Integer; aAutoCloseQuery: TAutoCloseQuery; aDruckZeitpunktPBS, aDatum: TDateTime; aGLIMS_SiteID_Groesser, aPA: Integer; const aTableHints: string = ''): Boolean;
var
  mPara : TParameter;
  s : string;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Parameters.Clear;
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fSelectSql);
      if(Trim(aTableHints) <> '')
      then aQuery.Sql.Add(aTableHints);
      aQuery.Sql.Add('where 1=1');
      aQuery.Sql.AddStrings(fWhereSql);
      aQuery.Sql.AddStrings(fOrderSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aID;
      end;

      mPara := aQuery.Parameters.FindParam('GLIMS_SiteID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aGLIMS_SiteID;
      end;

      mPara := aQuery.Parameters.FindParam('GLIMS_SiteID_Groesser');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aGLIMS_SiteID_Groesser;
      end;


      mPara := aQuery.Parameters.FindParam('GLIMS_Schema');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aGLIMS_Schema;
      end;

      mPara := aQuery.Parameters.FindParam('GLIMS_SampleNumber');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aGLIMS_SampleNumber;
      end;

      mPara := aQuery.Parameters.FindParam('PI');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftLargeInt;
        mPara.Value := aPI;
      end;

      mPara := aQuery.Parameters.FindParam('AnalyseNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aAnalyseNr;
      end;

      mPara := aQuery.Parameters.FindParam('ULfdnr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aULfdnr;
      end;

      mPara := aQuery.Parameters.FindParam('Geloescht');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aGeloescht;
      end;

      mPara := aQuery.Parameters.FindParam('DruckZeitpunktPBS');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        //1899-12-30 00:00:00.000
        if(aDruckZeitpunktPBS = StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr))
        then mPara.Value := null
        else mPara.Value := aDruckZeitpunktPBS;
      end;

      mPara := aQuery.Parameters.FindParam('Datum');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        //1899-12-30 00:00:00.000
//        if(aDruckZeitpunktPBS = StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr))
//        then mPara.Value := null
        mPara.Value := aDatum;
      end;

      mPara := aQuery.Parameters.FindParam('PA');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aPA;
      end;

//    for I := 0 to Length(aMitarbeiterNr)-1 do begin
//      mPara := aQuery.Parameters.FindParam('MitarbeiterNr' + IntToStr(i));
//      if (mPara <> nil) then
//      begin
//        mPara.Direction := TParameterDirection.pdInput;
//        mPara.DataType := TFieldType.ftInteger;
//        mPara.Value := aMitarbeiterNr[i];
//      end;
//    end;//for

//    mPara := aQuery.Parameters.FindParam('KundeNr');
//    if (mPara <> nil) then
//    begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftInteger;
//      mPara.Value := aKundeNr;
//    end;

//     LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := not aQuery.IsEmpty;

      if aAutoCloseQuery = TAutoCloseQuery.acqAutoCloseQuery
      then aQuery.Close;
    except
      on E : Exception do
        raise Exception.CreateFmt('TPerformanceInfoData.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TPerformanceInfoData.LadeInfoSatz(aPI: Int64; aAnalyseNr, aULfdNr: integer; aAutoCloseQuery: TAutoCloseQuery; const aTableHints: string = ''): Boolean;
begin
  fWhereSql.Clear;
  fOrderSql.Clear;
  PrepPI_WhereSql;
  PrepAnalyseNrWhereSql;
  PrepUlfdNrWhereSql;
  result := LadeDaten(qrInfoSatz,
                      0, //aID
                      aPI,
                      aAnalyseNr,
                      aULfdNr,
                      0, //aGLIMS_SiteID
                      '',// aGLIMS_Schema
                      0, // aGLIMS_SampleNumber
                      0, // aGeloescht
                      aAutoCloseQuery,
                      StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aDruckZeitpunktPBS
                      0, // Datum
                      0, // GLIMS_SiteID_Groesser
                      0, // aPA
                      aTableHints);
end;

function TPerformanceInfoData.LadeNichtGedrucktePBG(aDataSource: TDataSource = nil): Boolean;
begin
  fWhereSql.Clear;
  fOrderSql.Clear;
//  PrepGlimsSiteIDGroesser_WhereSql;
  PrepPBGisNull_WhereSql;
  fOrderSql.Add('order by PI');
  result := LadeDaten(qrBrow,
                      0, //aID
                      0, // aPI,
                      0, // aAnalyseNr,
                      0, // aULfdNr,
                      0, // aGLIMS_SiteID
                      '',// aGLIMS_Schema
                      0, // aGLIMS_SampleNumber
                      0, // aGeloescht
                      TAutoCloseQuery.acqDoNotAutoCloseQuery,
                      StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aDruckZeitpunktPBS
                      0, // Datum
                      0, // GLIMS_SiteID_Groesser
                      0 // aPA
                      );
  if(Assigned(aDataSource))
  then aDataSource.Dataset := qrBrow;
end;

function TPerformanceInfoData.LadeNullPaAbDatum(aAbDatum: TDateTime): Boolean;
begin
  fWhereSql.Clear;
  fOrderSql.Clear;
  PrepAbDatum;
  PrepPA;
  result := LadeDaten(qrInfoSatz,
                      0, // aID
                      0, // aPI,
                      0, // aAnalyseNr,
                      0, // aULfdNr,
                      0, // aGLIMS_SiteID
                      '',// aGLIMS_Schema
                      0, // aGLIMS_SampleNumber
                      0, // aGeloescht
                      TAutoCloseQuery.acqDoNotAutoCloseQuery,
                      0, // aDruckZeitpunktPBS
                      aAbDatum,
                      0, // GLIMS_SiteID_Groesser
                      0, // 0 -> Lade Datensätze mit nicht gesetztem PA
                      '' // aTableHints
                      );
end;

function TPerformanceInfoData.LadeperPI_UlfdNr(aPI: Int64; aULfdNr: integer): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdNrWhereSql;
  result := LadeDaten(qrInfoSatz,
                      0, //aID
                      aPI,
                      0, // aAnalyseNr
                      aULfdNr,
                      0, //aGLIMS_SiteID
                      '',// aGLIMS_Schema
                      0, // aGLIMS_SampleNumber
                      0, // aGeloescht
                      TAutoCloseQuery.acqDoNotAutoCloseQuery,
                      StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aDruckZeitpunktPBS
                      0, // Datum
                      0, // GLIMS_SiteID_Groesser
                      0, // aPA
                      '' //aTableHints
                      );
end;

function TPerformanceInfoData.LadePI(aPI: Int64): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  fOrderSql.Clear;
  fOrderSql.Add('order by ulfdnr');
  result := LadeDaten(qrInfoSatz,
                      0, //aID
                      aPI,
                      0, // aAnalyseNr
                      0, // aULfdNr,
                      0, //aGLIMS_SiteID
                      '',// aGLIMS_Schema
                      0, // aGLIMS_SampleNumber
                      0, // aGeloescht
                      TAutoCloseQuery.acqDoNotAutoCloseQuery,
                      StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aDruckZeitpunktPBS
                      0, // Datum
                      0, // GLIMS_SiteID_Groesser
                      0, // aPA
                      '' //aTableHints
                      );
end;

function TPerformanceInfoData.Loesche(aID: Integer): Boolean;
begin
  qrDelete.Parameters.ParamByName('ID').Value := aID;
  qrDelete.ExecSQL;
  result := (qrDelete.RowsAffected > 0);
end;

function TPerformanceInfoData.LoescheMitHistorie(aID: Integer; aPerformanceInfo: TPerformanceInfo; const aAnwender, aStatus: string): Integer;
begin
  if Loesche(aID)
  then InsertLoeschHistorie(aPerformanceInfo, aAnwender, aStatus);
end;

procedure TPerformanceInfoData.PrepAbDatum;
begin
  fWhereSql.Add('and Datum >= :Datum');
end;

procedure TPerformanceInfoData.PrepAnalyseNrWhereSql;
begin
  fWhereSql.Add('and AnalyseNr = :AnalyseNr');
end;

procedure TPerformanceInfoData.PrepGeloeschtWhereSql;
begin
  fWhereSql.Add('and Geloescht = :Geloescht');
end;

procedure TPerformanceInfoData.PrepGimsSampleNumberWhereSql;
begin
  fWhereSql.Add('and GLIMS_SampleNumber = :GLIMS_SampleNumber');
end;

procedure TPerformanceInfoData.PrepGlimsSchemaWhereSql;
begin
  fWhereSql.Add('and GLIMS_Schema = :GLIMS_Schema');
end;

procedure TPerformanceInfoData.PrepGlimsSiteIDGroesser_WhereSql;
begin
  fWhereSql.Add('and GLIMS_SiteID > :GLIMS_SiteID_Groesser');
end;

procedure TPerformanceInfoData.PrepGlimsSiteID_WhereSql;
begin
  fWhereSql.Add('and GLIMS_SiteID = :GLIMS_SiteID');
end;

procedure TPerformanceInfoData.PrepID_WhereSql;
begin
  fWhereSql.Add('and ID = :ID');
end;

procedure TPerformanceInfoData.PrepPA;
begin
  fWhereSql.Add('and PA = :PA');
end;

procedure TPerformanceInfoData.PrepPBGisNull_WhereSql;
begin
  fWhereSql.Add('and DruckZeitpunktPBS is null');
end;

procedure TPerformanceInfoData.PrepPI_WhereSql;
begin
  fWhereSql.Add('and PI = :PI');
end;

procedure TPerformanceInfoData.PrepUlfdNrWhereSql;
begin
  fWhereSql.Add('and ULfdnr = :ULfdnr');
end;

procedure TPerformanceInfoData.ProbeAbschliessen(aPI : Int64; aAnalyseNr, aULfdNr : integer);
begin
  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('update PerformanceInfo_V set ');
  qrArbeit.Sql.Add('Status = :NeuStatus');
  qrArbeit.Sql.Add(',AbschlussDatum = getdate()');
  qrArbeit.Sql.Add(',AbschlussZeitpunkt = getdate()');
  qrArbeit.Sql.Add(',AbschlussZeitpunktWer = :Anwender');
  qrArbeit.Sql.Add('where PI = :PI');
  qrArbeit.Sql.Add('and AnalyseNr = :AnalyseNr');
  qrArbeit.Sql.Add('and ULfdNr = :ULfdNr');
//  qrArbeit.Sql.Add('and Status = :PruefStatus');
  qrArbeit.Parameters.ParamByName('NeuStatus').Value := cPerformanceInfoStatus[TPerformanceInfoStatus.pfiFertig];
  qrArbeit.Parameters.ParamByName('PI').Value := aPI;
  qrArbeit.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrArbeit.Parameters.ParamByName('ULfdNr').Value := aULfdNr;
//  qrArbeit.Parameters.ParamByName('PruefStatus').Value := cPerformanceInfoStatus[TPerformanceInfoStatus.pfiNeu];
  qrArbeit.Parameters.ParamByName('Anwender').Value := JclStrings.StrLeft(Calls.ZugriffKomplettName,50);
  qrArbeit.ExecSQL;
end;

procedure TPerformanceInfoData.PruefeProbe(aProbe: ProbenType);
var
  I : Integer;
  mPerformanceInfo : TPerformanceInfo;
  mqPerf : TAdoQuery;
  mPI64: int64;
  mBemerkungPA: AnsiString;
begin
  mqPerf := TAdoQuery.Create(nil);
  try
    mqPerf.Connection := fConnectionPtr;
    try
      mqPerf.SQL.Add('select');
      mqPerf.SQL.Add(' ID');
      mqPerf.SQL.Add(',PI');
      mqPerf.SQL.Add(',ULfdNr');
      mqPerf.SQL.Add(',Datum');
      mqPerf.SQL.Add(',AnalyseNr');
      mqPerf.SQL.Add(',Status');
      mqPerf.SQL.Add(',AbschlussDatum');
      mqPerf.SQL.Add(',AbschlussZeitpunkt');
      mqPerf.SQL.Add(',ErstellZeitpunktPB');
      mqPerf.SQL.Add(',DruckZeitpunktPBS');
      mqPerf.SQL.Add(',Bezeichnung');
      mqPerf.SQL.Add(',Geloescht');
      mqPerf.SQL.Add(',Menge');
      mqPerf.SQL.Add(',Einzelpreis');
      mqPerf.SQL.Add(',RabattPreis');
      mqPerf.SQL.Add(',GesamtNetto');
      mqPerf.SQL.Add(',GesamtBrutto');
      mqPerf.SQL.Add(',RabattProzentNeu');
      mqPerf.SQL.Add(',MwstPrz');
      mqPerf.SQL.Add(',PaketNr');
      mqPerf.SQL.Add(',PaketSubNr');
      mqPerf.SQL.Add(',KundeNr');
      mqPerf.SQL.Add(',VersandZeitpunkt');
      mqPerf.SQL.Add(',FertigFuerVersandZeitpunkt');
      mqPerf.SQL.Add(',VersandZeitpunktWer');
      mqPerf.SQL.Add(',AbschlussZeitpunktWer');
      mqPerf.SQL.Add(',PA');
      mqPerf.SQL.Add(',GLIMS_SiteID');
      mqPerf.SQL.Add(',GLIMS_Schema');
      mqPerf.SQL.Add(',GLIMS_SampleNumber');
      mqPerf.SQL.Add(',GLIMS_ImportiertWann');
      mqPerf.SQL.Add(',MitarbeiterNr');
      mqPerf.SQL.Add(',GLIMS_MitarbeiterNr');
      mqPerf.SQL.Add(',ErstellZeitpunktPB_Wer');
      mqPerf.SQL.Add('from PerformanceInfo_V WITH (ROWLOCK, HOLDLOCK )'); // Selected Rows will be locked.
      mqPerf.SQL.Add('where PI = :PI');
      mqPerf.SQL.Add('and Geloescht = :Geloescht');

      TryStrToInt64(GetPiKey(aProbe.PIDat,aProbe.PILfd), mPI64);
      mqPerf.Parameters.ParamByName('PI').Value := mPI64;
      mqPerf.Parameters.ParamByName('Geloescht').Value := Integer(TProbeConst.TStatus.Existiert);
      mqPerf.Prepared := true;
      mqPerf.Open;

      Sonstig.GetStr(mBemerkungPA, aProbe.PaBemerkung,Length(aProbe.PaBemerkung));

      if not mqPerf.IsEmpty then
      begin
        // Prüfen, ob die Analysen aus der DB in aProbe sind.
        while not mqPerf.eof do
        begin
          for I := 1 to Length(aProbe.PruefAuftrag) do
          begin
            // Ist i ungleich ULfdNr?
            if (i <> mqPerf.FieldByName('ULfdNr').AsInteger)
            then continue;

            // Sind Analysen-Nr ungleich?
            if (aProbe.PruefAuftrag[i].Art <> mqPerf.FieldByName('AnalyseNr').AsInteger)
            then begin
              // Die Analysen-Nr sind ungleich
              // Loeschen
              mPerformanceInfo := TPerformanceInfo.Create;
              try
                mPerformanceInfo.PI := mqPerf.FieldByName('PI').AsLargeInt;
                mPerformanceInfo.AnalyseNr := mqPerf.FieldByName('AnalyseNr').AsInteger;
                mPerformanceInfo.ULfdnr := mqPerf.FieldByName('ULfdnr').AsInteger;
                mPerformanceInfo.Bezeichnung := mqPerf.FieldByName('Bezeichnung').AsString;
                mPerformanceInfo.Einzelpreis := mqPerf.FieldByName('Einzelpreis').AsFloat;
                mPerformanceInfo.GesamtBrutto := mqPerf.FieldByName('GesamtBrutto').AsFloat;
                mPerformanceInfo.GesamtNetto := mqPerf.FieldByName('GesamtNetto').AsFloat;
                mPerformanceInfo.Menge := mqPerf.FieldByName('Menge').AsFloat;
                mPerformanceInfo.MwstKz := mqPerf.FieldByName('MwstPrz').AsFloat;
                mPerformanceInfo.PaketNr := mqPerf.FieldByName('PaketNr').AsInteger;
                mPerformanceInfo.PaketSubNr := mqPerf.FieldByName('PaketSubNr').AsInteger;
                mPerformanceInfo.RabattPreis := mqPerf.FieldByName('RabattPreis').AsFloat;

                LoescheMitHistorie(mqPerf.FieldByName('ID').AsInteger,
                                   mPerformanceInfo,
                                   Calls.ZugriffKomplettName(),
                                   mqPerf.FieldByName('Status').AsString);
              finally
                mPerformanceInfo.Free;
              end;
              // Die Ladis-Analysen muessen nicht mehr weiter geprueft werden.
              // Daher gleich mit dem naechsten DB-Datensatz weitermachen.
              break;
            end else
            //
            begin
              // Die Analysen-Nr sind gleich
              // Es wird nicht gelöscht, sondern ein Update gemacht
              SpeicherPerfAnalyse(
                mqPerf.FieldByName('ID').AsInteger,
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('Datum').AsString),
                //mqPerf.FieldByName('Datum').AsDateTime,
                mqPerf.FieldByName('PI').AsLargeInt,
                mqPerf.FieldByName('AnalyseNr').AsInteger,
                mqPerf.FieldByName('ULfdNr').AsInteger,
                mqPerf.FieldByName('Status').AsString,
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('AbschlussDatum').AsString),
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('AbschlussZeitpunkt').AsString),
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('ErstellZeitpunktPB').AsString),
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('DruckZeitpunktPBS').AsString),
                mqPerf.FieldByName('Bezeichnung').AsString,
                mqPerf.FieldByName('Geloescht').AsInteger,
                mqPerf.FieldByName('Menge').AsFloat,
                mqPerf.FieldByName('Einzelpreis').AsFloat,
                mqPerf.FieldByName('RabattPreis').AsFloat,
                mqPerf.FieldByName('GesamtNetto').AsFloat,
                mqPerf.FieldByName('GesamtBrutto').AsFloat,
                mqPerf.FieldByName('RabattProzentNeu').AsFloat,
                mqPerf.FieldByName('MwstPrz').AsFloat,
                mqPerf.FieldByName('PaketNr').AsInteger,
                mqPerf.FieldByName('PaketSubNr').AsInteger,
                GetKuNrFuerAuftrag(i,aProbe), // evtl. Update
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('VersandZeitpunkt').AsString),
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('FertigFuerVersandZeitpunkt').AsString),
                mqPerf.FieldByName('VersandZeitpunktWer').AsString,
                mqPerf.FieldByName('AbschlussZeitpunktWer').AsString,
                aProbe.PruefAuftrag[i].PaNr, // evtl. Update
                mqPerf.FieldByName('GLIMS_SiteID').AsInteger,
                mqPerf.FieldByName('GLIMS_Schema').AsString,
                mqPerf.FieldByName('GLIMS_SampleNumber').AsInteger,
                TConvertDatum.StaticDateStringToDate(mqPerf.FieldByName('GLIMS_ImportiertWann').AsString),
                mqPerf.FieldByName('MitarbeiterNr').AsInteger,
                mqPerf.FieldByName('GLIMS_MitarbeiterNr').AsInteger
                );
            end;//if
          end;//for
          mqPerf.Next;
        end;// while

        // MS 04.08.2020
        // An dieser Stelle wurde urspruenglich geprueft, ob eventuell neue DB-Eintraege noetig sind.
        // Das wird aber auch bei der Berechnung der Prognose gemacht.
        // Da dieses in unterschiedlichen Threads stattfindet, kann es zu / doppelten Einträgen in der DB kommen!
        // Deshalb wird die Pruefung jetzt nur noch bei der Berechnung der Prognose ausgefuehrt.
      end;
    except
      on E : Exception
      do raise ELadisException.Create('TPerformanceInfoData.PruefeProbe'+#13#10+E.Message);
    end;
  finally
    mqPerf.Free;
  end;
end;

procedure TPerformanceInfoData.PruefeProbeInDBx(aProbe: ProbenType);
var
  I: Integer;
  mPI : Int64;
begin
//  TryStrToInt64(GetPiKey(aProbe.PIDat,aProbe.PILfd), mPi);
//
//  qrPI.Close;
//  qrPI.Parameters.ParamByName('PI').Value := mPI;
//  qrPI.Parameters.ParamByName('Geloescht').Value := Integer(false);
//  qrPI.Open;
//
//  for I := 1 to Length(aProbe.PruefAuftrag) do
//  begin
//    if (aProbe.PruefAuftrag[i].Art > 0)
//    then begin
//      if (not TPerformanceInfoData.StaticPruefeKunde(aProbe,i))
//      or (qrPI.Active and qrPI.Locate('PI;AnalyseNr;ULfdNr', VarArrayOf([mPI,aProbe.PruefAuftrag[i].Art,i]), []))
//      then continue;
//
//      SpeicherPerfAnalyse(
//        0, // ID
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr),// Datum
//        mPI,
//        aProbe.PruefAuftrag[i].Art,
//        i, // Ulfd
//        '', // Status
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // AbschlussDatum,
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // AbschlussZeitpunkt
//        now, // ErstellZeitpunktPB
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // DruckZeitpunktPBS
//        '', // Bezeichnung
//        0, // Geloescht,
//        0, // Menge
//        0, // Einzelpreis
//        0, // RabattPreis
//        0, // GesamtNetto
//        0, // GesamtBrutto'
//        0, // RabattProzentNeu
//        0, // MwstPrz
//        0, // PaketNr
//        0, // PaketSubNr
//        0, // KundeNr
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('VersandZeitpunkt').AsInteger,
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // qrSuch.FieldByName('FertigFuerVersandZeitpunkt').AsDateTime,
//        '', // VersandZeitpunktWer
//        '', // AbschlussZeitpunktWer
//        aProbe.PruefAuftrag[i].PaNr,
//        0, //  GLIMS_SiteID,
//        '', // GLIMS_Schema,
//        0, //  GLIMS_SampleNumber
//        StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr) // GLIMS_ImportiertWann
//
//      );
//
//function TPerformanceInfoData.SpeicherPerfAnalyse(aID: Integer; aDatum: TDateTime; aPI: Int64;
//aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime;
//const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended;
//aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime;
//    const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA, aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer;
//    aGLIMS_ImportiertWann: TDateTime; aMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer): Integer;
//
//    end;
//  end;
//
end;

procedure TPerformanceInfoData.SetBelegInfo(aAnzPI, aANzPB, aAnzAnalysen : integer);
begin
  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('select * from BelegInfo_V where Datum = cast(getdate() as date)');
  qrArbeit.Open;
  if qrArbeit.IsEmpty then
    qrArbeit.Insert
  else
    qrArbeit.Edit;

  qrArbeit['AnzPI'] := aAnzPI;
  qrArbeit['AnzPB'] := aAnzPB;
  qrArbeit['AnzAnalysen'] := aAnzAnalysen;
  qrArbeit.Post;
  qrArbeit.Close;
end;

procedure TPerformanceInfoData.SetStatus(aPI : Int64; aAnalyseNr, aULfdNr : integer; aStatus : TPerformanceInfoStatus);
begin
  qrArbeit.Close;
  qrArbeit.Sql.Clear;
  qrArbeit.Parameters.Clear;
  qrArbeit.Sql.Add('update PerformanceInfo_V set ');
  qrArbeit.Sql.Add('Status = :Status');
  qrArbeit.Sql.Add('where PI = :PI');
  qrArbeit.Sql.Add('and AnalyseNr = :AnalyseNr');
  qrArbeit.Sql.Add('and ULfdNr = :ULdNr');
  qrArbeit.Parameters.ParamByName('Status').Value := cPerformanceInfoStatus[aStatus];
  qrArbeit.Parameters.ParamByName('PI').Value := aPI;
  qrArbeit.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrArbeit.Parameters.ParamByName('ULfdNr').Value := aULfdNr;
  qrArbeit.ExecSQL;
end;

function TPerformanceInfoData.SpeicherPerfAnalyse(aID: Integer; aDatum: TDateTime; aPI: Int64; aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime; const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended; aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime; const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA, aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer; aGLIMS_ImportiertWann: TDateTime; aMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer): Integer;
var
  mQuery : TAdoQuery;
begin
  try
    prcIU.Parameters.Refresh;
    prcIU.Parameters.ParamByName('@ID').Value := aID;
    prcIU.Parameters.ParamByName('@Datum').Value := TConvertDatum.StaticPrepDateTimeForDB(aDatum);
    prcIU.Parameters.ParamByName('@PI').Value := aPI;
    prcIU.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    prcIU.Parameters.ParamByName('@ULfdnr').Value := aULfdNr;
    prcIU.Parameters.ParamByName('@Status').Value := Trim(aStatus);
    prcIU.Parameters.ParamByName('@AbschlussDatum').Value := TConvertDatum.StaticPrepDateTimeForDB(aAbschlussDatum);
    prcIU.Parameters.ParamByName('@AbschlussZeitpunkt').Value := TConvertDatum.StaticPrepDateTimeForDB(aAbschlussZeitpunkt);
    prcIU.Parameters.ParamByName('@ErstellZeitpunktPB').Value := TConvertDatum.StaticPrepDateTimeForDB(aErstellZeitpunktPB);
    prcIU.Parameters.ParamByName('@DruckZeitpunktPBS').Value := TConvertDatum.StaticPrepDateTimeForDB(aDruckZeitpunktPBS);
    prcIU.Parameters.ParamByName('@Bezeichnung').Value := StrLeft(aBezeichnung,40);
    prcIU.Parameters.ParamByName('@Geloescht').Value := aGeloescht;
    prcIU.Parameters.ParamByName('@PaketNr').Value := aPaketNr;
    prcIU.Parameters.ParamByName('@PaketSubNr').Value := aPaketSubNr;
    prcIU.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcIU.Parameters.ParamByName('@VersandZeitpunkt').Value := TConvertDatum.StaticPrepDateTimeForDB(aVersandZeitpunkt);
    prcIU.Parameters.ParamByName('@FertigFuerVersandZeitpunkt').Value := TConvertDatum.StaticPrepDateTimeForDB(aFertigFuerVersandZeitpunkt);
    prcIU.Parameters.ParamByName('@VersandZeitpunktWer').Value := aVersandZeitpunktWer;
    prcIU.Parameters.ParamByName('@AbschlussZeitpunktWer').Value := aAbschlussZeitpunktWer;
    prcIU.Parameters.ParamByName('@PA').Value := aPA;
    prcIU.Parameters.ParamByName('@GLIMS_SiteID').Value := aGLIMS_SiteID;
    prcIU.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
    prcIU.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
    prcIU.Parameters.ParamByName('@GLIMS_ImportiertWann').Value := TConvertDatum.StaticPrepDateTimeForDB(aGLIMS_ImportiertWann);
    prcIU.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
    prcIU.Parameters.ParamByName('@GLIMS_MitarbeiterNr').Value := aGLIMS_MitarbeiterNr;
    prcIU.Parameters.ParamByName('@Menge').Value := aMenge;
    prcIU.Parameters.ParamByName('@Einzelpreis').Value := aEinzelpreis;
    prcIU.Parameters.ParamByName('@RabattPreis').Value := aRabattPreis;
    prcIU.Parameters.ParamByName('@GesamtNetto').Value := aGesamtNetto;
    prcIU.Parameters.ParamByName('@GesamtBrutto').Value := aGesamtBrutto;
    prcIU.Parameters.ParamByName('@RabattProzentNeu').Value := aRabattProzentNeu;
    prcIU.Parameters.ParamByName('@MwstPrz').Value := aMwstPrz;

    prcIU.ExecProc;
    result := prcIU.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
     do raise ELadisException.CreateFmt('TPerformanceInfoData.SpeicherPerfAnalyse'+#13#10+'%s',[E.Message]);
  end;
end;

class function TPerformanceInfoData.StaticAlleLoeschen(aConnection: TAdoConnection; aPI: Int64; const aBenutzer: string): Boolean;
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.AlleLoeschen(aPI, aBenutzer);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class function TPerformanceInfoData.StaticCheckDruckPBS(aPI: Int64): Boolean;
var
  mPerformanceInfoData: TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf();
  try
    result := mPerformanceInfoData.CheckDruckPBS(aPI);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticDoEvalPA(aConnection: TAdoConnection);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.DoEvalPA();
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticDruckZeitpunktPBS(aPI: Int64; aAnalyseNr, aULfdNr: integer; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.DruckZeitpunktPBS(aPI, aAnalyseNr, aULfdNr);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticErstelleZeitpunktFertigfuerVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.ErstelleZeitpunktFertigFuerVersand(aPI, aAnalyseNr, aULfdNr, aZeitpunkt);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticErstelleZeitpunktPB(aPI: Int64; aAnalyseNr, aULfdNr: integer; const aBenutzer: string; aErstellZeitpunktPB: TDateTime; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.ErstelleZeitpunktPB(aPI, aAnalyseNr, aULfdNr, aBenutzer, aErstellZeitpunktPB);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticErstelleZeitpunktVersand(aPI: Int64; aAnalyseNr, aULfdNr: integer; aZeitpunkt: TDatetime; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.ErstelleZeitpunktVersand(aPI, aAnalyseNr, aULfdNr, aZeitpunkt);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticEvalData(aVonJahr, aVonMonat: Integer; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData: TPerformanceInfoData;
begin
  mPerformanceInfoData:= TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.EvalData(aVonJahr, aVonMonat);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class function TPerformanceInfoData.StaticEvalGlimsEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_MitarbeiterNr: Integer; aDatum: TDateTime; aPI: Int64; aAnalyseNr, aULfdNr: integer; const aStatus: string; aAbschlussDatum, aAbschlussZeitpunkt, aErstellZeitpunktPB, aDruckZeitpunktPBS: TDateTime; const aBezeichnung: string; aGeloescht: Integer; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto, aGesamtBrutto: Extended; aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer; aVersandZeitpunkt, aFertigFuerVersandZeitpunkt: TDateTime; const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string; aPA: Integer; aGLIMS_ImportiertWann: TDateTime; var aLadisMitarbeiterNr: Integer; aConnection: TAdoConnection = nil): Boolean;
var
  mPerformanceInfoData: TPerformanceInfoData;
begin
  mPerformanceInfoData:= TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.EvalGlimsEintrag(aGLIMS_SiteID,
                                          aGLIMS_Schema,
                                          aGLIMS_SampleNumber,
                                          aGLIMS_MitarbeiterNr,
                                          aDatum,
                                          aPI,
                                          aAnalyseNr,
                                          aULfdNr,
                                          aStatus,
                                          aAbschlussDatum,
                                          aAbschlussZeitpunkt,
                                          aErstellZeitpunktPB,
                                          aDruckZeitpunktPBS,
                                          aBezeichnung,
                                          aGeloescht,
                                          aMenge,
                                          aEinzelpreis,
                                          aRabattPreis,
                                          aGesamtNetto,
                                          aGesamtBrutto,
                                          aRabattProzentNeu,
                                          aMwstPrz,
                                          aPaketNr,
                                          aPaketSubNr,
                                          aKundeNr,
                                          aVersandZeitpunkt,
                                          aFertigFuerVersandZeitpunkt,
                                          aVersandZeitpunktWer,
                                          aAbschlussZeitpunktWer,
                                          aPA,
                                          aGLIMS_ImportiertWann,
                                          aLadisMitarbeiterNr);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticProbeAbschliessen(aPI: Int64; aAnalyseNr, aULfdNr: integer; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.ProbeAbschliessen(aPI, aAnalyseNr, aULfdNr);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class function TPerformanceInfoData.StaticPruefeKunde(aProbe: ProbenType; aLfdNr: integer): Boolean;
const cMinKunde = 11;
begin
  result := true;

  if(aProbe.PruefAuftrag[aLfdNr].FuerKunde = 0)and(aProbe.KundenNummer0 > 0)and(aProbe.KundenNummer0 < cMinKunde)
  then result := false
  else if(aProbe.PruefAuftrag[aLfdNr].FuerKunde = 1)and(aProbe.KundenNummer1 > 0)and(aProbe.KundenNummer1 < cMinKunde)
  then result := false
  else if(aProbe.PruefAuftrag[aLfdNr].FuerKunde = 2)and(aProbe.KundenNummer2 > 0)and(aProbe.KundenNummer2 < cMinKunde)
  then result := false;
end;

class procedure TPerformanceInfoData.StaticPruefeProbe(aProbe: ProbenType; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.PruefeProbe(aProbe);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticSetBelegInfo(aAnzPI, aANzPB, aAnzAnalysen: integer; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.SetBelegInfo(aAnzPI, aAnzPB, aAnzAnalysen);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.StaticSetStatus(aPI: Int64; aAnalyseNr, aULfdNr: integer; aStatus: TPerformanceInfoStatus; aConnection: TAdoConnection = nil);
var
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.SetStatus(aPI, aAnalyseNr, aULfdNr, aStatus);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class function TPerformanceInfoData.StaticSucheProbenGlimsEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer; aConnection: TAdoConnection = nil): Boolean;
var
  mPerformanceInfoData: TPerformanceInfoData;
begin
  mPerformanceInfoData:= TPerformanceInfoData.CreatePerf(aConnection);
  try
    mPerformanceInfoData.SucheGlimsProbenEintrag(aGLIMS_SiteID, aGLIMS_Schema, aGLIMS_SampleNumber);
  finally
    mPerformanceInfoData.Free;
  end;
end;

class procedure TPerformanceInfoData.Static_U_DruckZeitpunktPDF_PerformanceInfo(const aBenutzer: string; aPI: string; aUlfd, aAnalyseNr: Integer; aDruckZeitpunktPDF: TDateTime);
var
  mPerformanceInfoData: TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.CreatePerf();
  try
    mPerformanceInfoData.U_DruckZeitpunktPDF_PerformanceInfo(aBenutzer, aPI, aUlfd, aAnalyseNr, aDruckZeitpunktPDF);
    mPerformanceInfoData.U_PerformanceInfo_Patch_ErstellZeitpunktPB(aPI, aUlfd, aAnalyseNr);
  finally
    mPerformanceInfoData.Free;
  end;
end;

function TPerformanceInfoData.SucheGlimsProbenEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer): Boolean;
begin
  fWhereSql.Clear;
  fOrderSql.Clear;
  PrepGlimsSiteID_WhereSql;
  PrepGlimsSchemaWhereSql;
  PrepGimsSampleNumberWhereSql;
  result := LadeDaten(qrSuch,
                      0, //aID
                      0, //aPI
                      0, //aAnalyseNr,
                      0, //aULfdNr,
                      aGLIMS_SiteID,
                      aGLIMS_Schema,
                      aGLIMS_SampleNumber,
                      0,  // aGeloescht
                      TAutoCloseQuery.acqDoNotAutoCloseQuery,
                      0, // aDruckZeitpunktPBS
                      0, // aDatum
                      0, // aGLIMS_SiteID_Groesser
                      0 // aPA
                      );
end;

function TPerformanceInfoData.SucheGlimsPruefEintrag(aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aULfd: Integer; const aTableHints: string = ''): Boolean;
begin
  fWhereSql.Clear;
  fOrderSql.Clear;
  PrepGlimsSiteID_WhereSql;
  PrepGlimsSchemaWhereSql;
  PrepGimsSampleNumberWhereSql;
  PrepUlfdNrWhereSql;
  result := LadeDaten(qrSuch,
                      0, //aID
                      0, //aPI
                      0, //aAnalyseNr,
                      aULfd,
                      aGLIMS_SiteID,
                      aGLIMS_Schema,
                      aGLIMS_SampleNumber,
                      0,  // aGeloescht
                      TAutoCloseQuery.acqDoNotAutoCloseQuery,
                      0, // aDruckZeitpunktPBS
                      0, // aDatum
                      0, // aGLIMS_SiteID_Groesser
                      0, // aPA
                      aTableHints);
end;

procedure TPerformanceInfoData.U_DruckZeitpunktPDF_PerformanceInfo(const aBenutzer, aPI: string; aUlfd, aAnalyseNr: Integer; aDruckZeitpunktPDF: TDateTime);
begin
  try
    prcU_DruckZeitpunktPDF_PerformanceInfo.Parameters.Refresh;
    prcU_DruckZeitpunktPDF_PerformanceInfo.Parameters.ParamValues['@PI'] := aPI;
    prcU_DruckZeitpunktPDF_PerformanceInfo.Parameters.ParamValues['@Ulfd'] := aUlfd;
    prcU_DruckZeitpunktPDF_PerformanceInfo.Parameters.ParamValues['@AnalyseNr'] := aAnalyseNr;
    prcU_DruckZeitpunktPDF_PerformanceInfo.Parameters.ParamValues['@DruckZeitpunktPDF'] := Trunc(aDruckZeitpunktPDF);
    prcU_DruckZeitpunktPDF_PerformanceInfo.Parameters.ParamValues['@DruckZeitpunktPDF_Wer'] := aBenutzer;
    prcU_DruckZeitpunktPDF_PerformanceInfo.ExecProc;
  except on E: Exception do
    raise ELadisException.Create('TPerformanceInfoData.U_DruckZeitpunktPDF_PerformanceInfo'+#13#10+E.Message)
  end;
end;

/// <summary>
/// Füllt in StandortInfo.dbo.PerformanceInfo (über die View dbo.PerformanceInfo_V)
/// das Feld ErstellZeitpunktPB mit dem
/// Wert aus DruckZeitpunktPDF – aber nur, wenn
/// - ErstellZeitpunktPB noch leer (NULL) ist und
/// - DruckZeitpunktPDF gefüllt (nicht NULL) ist.
/// Dabei wird auch ErstellZeitpunktPB_Wer aus
/// DruckZeitpunktPDF_Wer übernommen, sofern es noch leer ist.
/// </summary>
function TPerformanceInfoData.U_PerformanceInfo_Patch_ErstellZeitpunktPB(const aPI: string; aUlfd, aAnalyseNr: Integer): Boolean;
begin
  try
    prcU_PerformanceInfo_Patch_ErstellZeitpunktPB.Parameters.Refresh;
    prcU_PerformanceInfo_Patch_ErstellZeitpunktPB.Parameters.ParamValues['@PI'] := aPI;
    prcU_PerformanceInfo_Patch_ErstellZeitpunktPB.Parameters.ParamValues['@ULfdnr'] := aUlfd;
    prcU_PerformanceInfo_Patch_ErstellZeitpunktPB.Parameters.ParamValues['@AnalyseNr'] := aAnalyseNr;
    prcU_PerformanceInfo_Patch_ErstellZeitpunktPB.ExecProc;
    result := (prcU_PerformanceInfo_Patch_ErstellZeitpunktPB.Parameters.ParamByName('@Geaendert').value > 0);
  except on E: Exception do
    raise ELadisException.Create('TPerformanceInfoData.U_PerformanceInfo_Patch_ErstellZeitpunktPB'+#13#10+E.Message)
  end;
end;


end.



















































































