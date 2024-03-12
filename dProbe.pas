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
    prcIU_SafePA: TADOStoredProc;
    prcD_SafePA: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure ConnectionBeforeConnect(Sender: TObject);
  public
    procedure LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    function LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    procedure LoeschePA_ID(aID: Integer);
    procedure LoeschePA_Nr(aPA_Nr: Integer);
    function SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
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
  prcIU_SafePA.Parameters.Refresh;
  prcD_SafePA.Parameters.Refresh;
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

procedure TProbeData.LoeschePA_ID(aID: Integer);
begin
  try
    prcD_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aID;
    prcD_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_ID'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePA_Nr(aPA_Nr: Integer);
begin
  try
    prcD_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcD_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_Nr'+#13#10+E.Message);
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

function TProbeData.SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
begin
  try
    prcIU_SafePA.Close;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcIU_SafePA.Parameters.ParamByName('@PAVersion').Value := aPA_Version;
    prcIU_SafePA.Parameters.ParamByName('@Kundennummer').Value := aKundennummer;
    prcIU_SafePA.Parameters.ParamByName('@PABemerkung').Value := aPA_Bemerkung;
    prcIU_SafePA.Parameters.ParamByName('@CreatedOn').Value := aCreatedOn;
    prcIU_SafePA.Parameters.ParamByName('@CreatedByID').Value := aCreatedByID;
    prcIU_SafePA.Parameters.ParamByName('@isActive').Value := aIsActive;
    prcIU_SafePA.Parameters.ParamByName('@Rechnungsnummer').Value := aRechnungsnummer;
    prcIU_SafePA.Open;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SpeicherPA'+#13#10+E.Message);
  end;
end;

end.














