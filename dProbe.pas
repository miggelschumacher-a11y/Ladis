unit dProbe;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TProbeData = class(TDataModule)
    qrProbe: TADOQuery;
    prcD_ProbePruefauftragDuplikate: TADOStoredProc;
    prcD_PruefDuplikate: TADOStoredProc;
    prcD_ProbenDuplikate: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
  public
    procedure LoescheProbenDuplikate(aAbDatum: TDateTime);
    procedure LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime);
    procedure LoeschePruefDuplikate(aAbDatum: TDateTime);
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException;

{$R *.dfm}

{
**************************************************************************************************************************************************************************************************************************************************** TProbeData ****************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeData.DataModuleCreate(Sender: TObject);
begin
  qrProbe.ConnectionString := Main.CurrentConString;

  prcD_ProbenDuplikate.ConnectionString := Main.CurrentConString;
  prcD_ProbenDuplikate.Parameters.Refresh;

  prcD_ProbePruefauftragDuplikate.ConnectionString := Main.CurrentConString;
  prcD_ProbePruefauftragDuplikate.Parameters.Refresh;

  prcD_PruefDuplikate.ConnectionString := Main.CurrentConString;
  prcD_PruefDuplikate.Parameters.Refresh;
end;

procedure TProbeData.LoescheProbenDuplikate(aAbDatum: TDateTime);
begin
  try
    prcD_ProbenDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbenDuplikate.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime);
begin
  try
    prcD_ProbePruefauftragDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbePruefauftragDuplikate.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbePruefauftragDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePruefDuplikate(aAbDatum: TDateTime);
begin
  try
    prcD_PruefDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_PruefDuplikate.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePruefDuplikate'+#13#10+E.Message);
  end;
end;

end.



