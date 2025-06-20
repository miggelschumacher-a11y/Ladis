unit dCheck;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TCheckData = class(TDataModule)
    qrPI_Probe_pruefauftrag: TADOQuery;
    qrPI_SafePA_MasterDetail_V: TADOQuery;
    qrPI_PerformanceInfo_V: TADOQuery;
    qrPI_ProbenAnalyse_V: TADOQuery;
    Conn: TADOConnection;
    procedure ConnBeforeConnect(Sender: TObject);
  public
    function Lade_PI_PerformanceInfo_V(const aVonPI: string): Boolean;
    function Lade_PI_ProbenAnalyse_V(const aVonPI: string): Boolean;
    function Lade_PI_Probe_pruefauftrag(const aVonPI: string): Boolean;
    function Lade_PI_SafePA_MasterDetail_V(const aVonPI: string): Boolean;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses dDB, uException;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TCheckData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TCheckData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := DataDB.MainCon.ConnectionString;
end;

function TCheckData.Lade_PI_PerformanceInfo_V(const aVonPI: string): Boolean;
begin
  try
    qrPI_PerformanceInfo_V.Close;
    qrPI_PerformanceInfo_V.Parameters.ParamByName('VonPI').Value := aVonPI;
    qrPI_PerformanceInfo_V.Open;
    result := not qrPI_PerformanceInfo_V.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TCheckData.Lade_PI_PerformanceInfo_V'+#13#10+E.Message);
  end;
end;

function TCheckData.Lade_PI_ProbenAnalyse_V(const aVonPI: string): Boolean;
begin
  try
    qrPI_ProbenAnalyse_V.Close;
    qrPI_ProbenAnalyse_V.Parameters.ParamByName('VonPI').Value := aVonPI;
    qrPI_ProbenAnalyse_V.Open;
    result := not qrPI_ProbenAnalyse_V.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TCheckData.Lade_PI_ProbenAnalyse_V'+#13#10+E.Message);
  end;
end;

function TCheckData.Lade_PI_Probe_pruefauftrag(const aVonPI: string): Boolean;
begin
  try
    qrPI_Probe_pruefauftrag.Close;
    qrPI_Probe_pruefauftrag.Parameters.ParamByName('VonPI').Value := aVonPI;
    qrPI_Probe_pruefauftrag.Open;
    result := not qrPI_Probe_pruefauftrag.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TCheckData.Lade_PI_Probe_pruefauftrag'+#13#10+E.Message);
  end;
end;

function TCheckData.Lade_PI_SafePA_MasterDetail_V(const aVonPI: string): Boolean;
begin
  try
    qrPI_ProbenAnalyse_V.Close;
    qrPI_ProbenAnalyse_V.Parameters.ParamByName('VonPI').Value := aVonPI;
    qrPI_ProbenAnalyse_V.Open;
    result := not qrPI_ProbenAnalyse_V.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TCheckData.Lade_PI_SafePA_MasterDetail_V'+#13#10+E.Message);
  end;
end;

end.


