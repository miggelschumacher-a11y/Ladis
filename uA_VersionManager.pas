unit uA_VersionManager;

interface

uses
  dA_Version;

type
  TA_VersionManager = class(TObject)
  private
    fA_VersionData: TA_VersionData;
  public
    constructor Create;
    destructor Destroy; override;
    function LadeA_VersionTextAll: Boolean;
    function LadeA_VersionProbenAnalyse(aNummer: Integer): Boolean;
    property A_VersionData: TA_VersionData read fA_VersionData;
  end;

implementation

uses
  SysUtils;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TA_VersionManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TA_VersionManager.Create;
begin
  inherited Create;
  fA_VersionData := TA_VersionData.Create(nil);
end;

destructor TA_VersionManager.Destroy;
begin
  FreeAndNil(fA_VersionData);
  inherited Destroy;
end;

function TA_VersionManager.LadeA_VersionProbenAnalyse(aNummer: Integer): Boolean;
begin
  result := A_VersionData.LadeA_VersionProbenAnalyse_Nummer(aNummer);
end;

function TA_VersionManager.LadeA_VersionTextAll: Boolean;
begin
  A_VersionData.LadeA_VersionTextAll;
  A_VersionData.cdsA_VersionText.Open;
end;


end.
