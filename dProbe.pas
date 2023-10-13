unit dProbe;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TAfterDelDup = reference to procedure(aDelProc: TADOStoredProc);

  TProbeData = class(TDataModule)
    qrArbeit: TADOQuery;
    prcD_ProbePruefauftragDuplikate: TADOStoredProc;
    prcD_PruefDuplikate: TADOStoredProc;
    prcD_ProbenDuplikate: TADOStoredProc;
    qrProbeDup: TADOQuery;
    qrProbepruefAuftragDup: TADOQuery;
    qrPruefDup: TADOQuery;
    Connection: TADOConnection;
    prcD_Probe: TADOStoredProc;
    prcD_Pruef: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure ConnectionBeforeConnect(Sender: TObject);
  public
    procedure LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    function LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    procedure LoescheProbe(const aPI, aBenutzer: string);
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException, uProbe, dDB;

{$R *.dfm}

{
**************************************************************************************************************************************************************************************************************************************************** TProbeData ****************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeData.ConnectionBeforeConnect(Sender: TObject);
begin
  Connection.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TProbeData.DataModuleCreate(Sender: TObject);
begin
  prcD_ProbenDuplikate.Parameters.Refresh;
  prcD_ProbePruefauftragDuplikate.Parameters.Refresh;
  prcD_PruefDuplikate.Parameters.Refresh;
end;

function TProbeData.LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrProbeDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbenDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrProbepruefAuftragDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbenPruefauftrgaDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrPruefDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadePruefDupAllRows'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbe(const aPI, aBenutzer: string);
begin
  try
    TDataDB.StaticSetStringProcPara(prcD_Probe.Parameters.ParamByName('@PI'),aPI);
    TDataDB.StaticSetStringProcPara(prcD_Probe.Parameters.ParamByName('@LoeschWer'),aBenutzer);
    prcD_Probe.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbe'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_ProbenDuplikate.Close;
    prcD_ProbenDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbenDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_ProbenDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_ProbePruefauftragDuplikate.Close;
    prcD_ProbePruefauftragDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbePruefauftragDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_ProbePruefauftragDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbePruefauftragDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_PruefDuplikate.Close;
    prcD_PruefDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_PruefDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_PruefDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePruefDuplikate'+#13#10+E.Message);
  end;
end;

end.










