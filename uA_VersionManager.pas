unit uA_VersionManager;

interface

uses
  dA_Version, Classes;

type
  TA_VersionManager = class(TObject)
  private
    fA_VersionData: TA_VersionData;
  public
    constructor Create;
    destructor Destroy; override;
    function LadeA_VersionTextAll: Boolean;
    function LadeA_VersionProbenAnalyse(aNummer: Integer): Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
    /// </summary>
    function LadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer): Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
    /// </summary>
    function LadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer; var aA_VersionsTextDE, aA_VersionsTextEN: TStringList): Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
    /// </summary>
    class function StaticLadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer; var aA_VersionsTextDE, aA_VersionsTextEN: TStringList): Boolean; overload; static;
    function LadeA_VersionText_Nummer(aNummer: Integer): Boolean;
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
  A_VersionData.cdsA_VersionProbenAnalyse.Open;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
function TA_VersionManager.LadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer): Boolean;
begin
  result := A_VersionData.LadeA_VersionProbenAnalyse(aPI,aUlfd,aKorrekturNr);
  A_VersionData.cdsA_VersionProbenAnalyse.Close;
  A_VersionData.cdsA_VersionProbenAnalyse.Open;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
function TA_VersionManager.LadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer; var aA_VersionsTextDE, aA_VersionsTextEN: TStringList): Boolean;
begin
  if A_VersionData.LadeA_VersionProbenAnalyse(aPI,aUlfd,aKorrekturNr)
  then begin
    aA_VersionsTextDE.Text := A_VersionData.qrA_VersionProbenAnalyse.FieldByname('InhaltDE').AsString;
    aA_VersionsTextEN.Text := A_VersionData.qrA_VersionProbenAnalyse.FieldByname('InhaltEN').AsString;
    result := true;
  end
  else begin
    aA_VersionsTextDE.Clear;
    aA_VersionsTextEN.Clear;
    result := false;
  end;
end;

function TA_VersionManager.LadeA_VersionTextAll: Boolean;
begin
  A_VersionData.LadeA_VersionTextAll;
  A_VersionData.cdsA_VersionText.Close;
  A_VersionData.cdsA_VersionText.Open;
end;

function TA_VersionManager.LadeA_VersionText_Nummer(aNummer: Integer): Boolean;
begin
  result := A_VersionData.LadeA_VersionText_Nummer(aNummer);
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
class function TA_VersionManager.StaticLadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer; var aA_VersionsTextDE, aA_VersionsTextEN: TStringList): Boolean;
var
  mA_VersionManager: TA_VersionManager;
begin
  mA_VersionManager := TA_VersionManager.Create();
  try
    if mA_VersionManager.A_VersionData.LadeA_VersionProbenAnalyse(aPI,aUlfd,aKorrekturNr)
    then begin
      aA_VersionsTextDE.Text := mA_VersionManager.A_VersionData.qrA_VersionProbenAnalyse.FieldByname('InhaltDE').AsString;
      aA_VersionsTextEN.Text := mA_VersionManager.A_VersionData.qrA_VersionProbenAnalyse.FieldByname('InhaltEN').AsString;
      result := true;
    end
    else begin
      aA_VersionsTextDE.Clear;
      aA_VersionsTextEN.Clear;
      result := false;
    end;
  finally
    mA_VersionManager.Free;
  end;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd ,und aKorrekturNr
/// </summary>
end.
