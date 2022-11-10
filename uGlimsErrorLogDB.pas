unit uGlimsErrorLogDB;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB;

type
  TGlimsErrorLogDB = class(TDataModule)
    IU_LaDIS_ImportLOGS: TADOStoredProc;
  private
    fConString: string;
  public
    constructor Create(const aConString: string; aOwner: TComponent = nil);
    function SaveError(aImportDatetime: TDatetime; aImportFail0: Integer; const aTableName: string; aSiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber:integer; aGLIMS_TestNumber: integer; aGLIMS_ClientId: integer; const aPiNr: string; aULfd: integer; aParaNr: integer; aAnalyseNr: integer; aID: integer = 0): Integer;
    class function StaticSaveError(const aConString: string; aImportDatetime: TDatetime; aImportFail0: Integer; const aTableName: string; aSiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aGLIMS_ClientId: integer; const aPiNr: string; aULfd, aParaNr, aAnalyseNr: integer; aID: integer = 0): Integer; static;
  end;

var
  GlimsErrorLogDB: TGlimsErrorLogDB;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

implementation


uses dDB, uException;

{
************************************************************************************************************************************************************************************************************************************************* TGlimsErrorLogDB *************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsErrorLogDB.Create(const aConString: string; aOwner: TComponent = nil);
begin
  inherited Create(aOwner);
  fConString := aConString;
  IU_LaDIS_ImportLOGS.ConnectionString := aConString;
  IU_LaDIS_ImportLOGS.Parameters.Refresh;
end;

function TGlimsErrorLogDB.SaveError(aImportDatetime: TDatetime; aImportFail0: Integer; const aTableName: string; aSiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber:integer; aGLIMS_TestNumber: integer; aGLIMS_ClientId: integer; const aPiNr: string; aULfd: integer; aParaNr: integer; aAnalyseNr: integer; aID: integer = 0): Integer;
begin
  try
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@ImportDatetime').Value := aImportDatetime;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@ImportFail0').Value := aImportFail0;
    TDataDB.StaticSetStringProcPara(IU_LaDIS_ImportLOGS.Parameters.ParamByName('@TableName'), aTableName);
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@SiteID').Value := aSiteID;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@GLIMS_TestNumber').Value := aGLIMS_TestNumber;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@GLIMS_ClientId').Value := aGLIMS_ClientId;
    TDataDB.StaticSetStringProcPara(IU_LaDIS_ImportLOGS.Parameters.ParamByName('@PiNr'), aPiNr);
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@ULfd').Value := aULfd;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@ParaNr').Value := aParaNr;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@Art').Value := aAnalyseNr;
    IU_LaDIS_ImportLOGS.Parameters.ParamByName('@ID').Value := aID;
    IU_LaDIS_ImportLOGS.ExecProc;
    result := IU_LaDIS_ImportLOGS.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TGlimsErrorLogDB.SaveError' + #13#10 + E.Message)
  end;
end;

class function TGlimsErrorLogDB.StaticSaveError(const aConString: string; aImportDatetime: TDatetime; aImportFail0: Integer; const aTableName: string; aSiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aGLIMS_ClientId: integer; const aPiNr: string; aULfd, aParaNr, aAnalyseNr: integer; aID: integer = 0): Integer;
var
  mGlimsErrorLogDB: TGlimsErrorLogDB;
begin
  mGlimsErrorLogDB:= TGlimsErrorLogDB.Create(aConString);
  try
    result := mGlimsErrorLogDB.SaveError(aImportDatetime,
                                         aImportFail0,
                                         aTableName,
                                         aSiteID,
                                         aGLIMS_Schema,
                                         aGLIMS_SampleNumber,
                                         aGLIMS_TestNumber,
                                         aGLIMS_ClientId,
                                         aPiNr,
                                         aULfd,
                                         aParaNr,
                                         aAnalyseNr,
                                         aID);
  finally
    mGlimsErrorLogDB.Free;
  end;
end;


end.








