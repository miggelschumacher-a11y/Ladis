unit dGlimsLog;

interface

uses
  System.SysUtils, System.Classes, Forms, Data.DB, Data.Win.ADODB, uException;

type
  EGlimsLog = class(ELadisException)
  end;

  TGlimsLog = class(TDataModule)
    qrLog: TADOQuery;
    prcIU_Log: TADOStoredProc;
  public
    constructor Create(aOwner: TComponent; const aConnectionString: string); reintroduce;
    function Speicher_PI_Log(aSiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber: Integer; const aPiNr: string; aULfd: Integer; aLogDatum: TDateTime; aID: Integer = 0): Integer;
    class function StaticEvalPI_Log(const aConnectionString: string; aSiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber: Integer; const aPiNr: string; aULfd: Integer): Integer; static;
  end;


implementation

{
**************************************************************************************************************************************************************************************************************************************************** TGlimsLog *****************************************************************************************************************************************************************************************************************************************************
}

uses Typen;
constructor TGlimsLog.Create(aOwner: TComponent; const aConnectionString: string);
begin
  inherited Create(aOwner);
  qrLog.ConnectionString := aConnectionString;
  prcIU_Log.ConnectionString := aConnectionString;
  prcIU_Log.Parameters.Refresh;
end;

function TGlimsLog.Speicher_PI_Log(aSiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber: Integer; const aPiNr: string; aULfd: Integer; aLogDatum: TDateTime; aID: Integer = 0): Integer;
begin
  try
    prcIU_Log.Parameters.ParamByName('@ID').Value := aID;
    prcIU_Log.Parameters.ParamByName('@SiteID').Value := aSiteID;
    prcIU_Log.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
    prcIU_Log.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
    prcIU_Log.Parameters.ParamByName('@GLIMS_TestNumber').Value := aGLIMS_TestNumber;
    prcIU_Log.Parameters.ParamByName('@PiNr').Value := aPiNr;
    prcIU_Log.Parameters.ParamByName('@Ulfd').Value := aULfd;
    prcIU_Log.Parameters.ParamByName('@LogDatum').Value := aLogDatum;
    prcIU_Log.ExecProc;
    result := prcIU_Log.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise EGlimsLog.Create('TGlimsLog.Speicher_PI_Log' + CRLF + E.Message);
  end;
end;

class function TGlimsLog.StaticEvalPI_Log(const aConnectionString: string; aSiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber: Integer; const aPiNr: string; aULfd: Integer): Integer;
var
  mGlimsLog: TGlimsLog;
begin
  mGlimsLog := TGlimsLog.Create(nil,aConnectionString);
  try
    result := mGlimsLog.Speicher_PI_Log(aSiteID,
                                        aGLIMS_Schema,
                                        aGLIMS_SampleNumber,
                                        aGLIMS_TestNumber,
                                        aPiNr,
                                        aULfd,
                                        now);
  finally
    mGlimsLog.Free;
  end;
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.





