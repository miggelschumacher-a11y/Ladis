unit uAnHeristo;

interface

uses
  System.SysUtils, System.Classes, TypInfo, JclAnsiStrings, uHeristo;

type
  TAnHeristoHeader = class(THeristo)
  protected
    function GetZeile(aZeile : Integer): string; override;
  public
    procedure GetZeilen(aZeilen: TStringlist); override;
    procedure Init;
  end;

  TAnHeristoSatzart2 = class(TBasisSatzart2)
  protected
    function GetFeld(aZeile : Integer; aFeld : THeristo_Feld): string;
    function GetZeile(aZeile: Integer): string; override;
    procedure InitZeile(aZeile : Integer); override;
  end;

  // Die Klasse wird zum Export von Daten an Heristo gebraucht.
  // Heristo hat in seiner Beschreibung die Daten-Struktur als Import-Struktur benannt.
  // Das heißt, für Heristo dient sie als Import-Struktur.
  // Daher hat die Klasse hier den Name "TAnHeristo", obwohl sie hier zum Export gebraucht wird.
  TAnHeristo = class(THeristo)
  private
    FHeristoImpHeader: TAnHeristoHeader;
    FHeristoImpSatzart2: TAnHeristoSatzart2;
  public
    constructor Create;
    destructor Destroy; override;
    function NeueZeileSatzart2: Integer; overload;
    function NeueZeileSatzart2(const aAnalyseNr, aParaItem, aWert, aPruefer: string; aStartZeitpunkt, aEndZeitpunkt: TDateTime): Integer; overload;
    //1 Header-Felder werden in der Methode gesetzt.
    procedure SetHeader;
    procedure SetHeaderFeld(aFeld : THeristo_Feld; const aWert : string);
    procedure SetSatzart2_Feld(aZeile : Integer; aFeld : THeristo_Feld; const aWert : string);
    property HeristoImpHeader: TAnHeristoHeader read FHeristoImpHeader;
    property HeristoImpSatzart2: TAnHeristoSatzart2 read FHeristoImpSatzart2;
  end;

implementation

uses
  Calls;

// THeader

{
******************************************************************************************* TAnHeristoHeader *******************************************************************************************
}
function TAnHeristoHeader.GetZeile(aZeile : Integer): string;
var
  i : TAnHeristoFeldHeader;
begin
  result := '';
  for i := Low(TAnHeristoFeldHeader) to High(TAnHeristoFeldHeader) do
  begin
    result := result + GetFeldAusZeilenNr(aZeile,i);
  end;
end;

procedure TAnHeristoHeader.GetZeilen(aZeilen: TStringlist);
begin
  aZeilen.Clear;
  aZeilen.Add(GetZeile(0));
end;

procedure TAnHeristoHeader.Init;
var
  i : TAnHeristoFeldHeader;
begin
  for I := Low(TAnHeristoFeldHeader) to High(TAnHeristoFeldHeader) do
    SetFeld(Zeilen, i, cHeristoFuellzeichen);
  SetFeld(Zeilen, AN_H_START, '0');
  SetFeld(Zeilen, AN_H_STEND, '@');
end;

// TSatzart2
{
****************************************************************************************** TAnHeristoSatzart2 ******************************************************************************************
}
function TAnHeristoSatzart2.GetFeld(aZeile : Integer; aFeld : THeristo_Feld): string;
var
  mZeile : TStringlist;
begin
  if(aZeile >= Zeilen.Count)then
  begin
    result := '';
    exit;
  end;
  mZeile := TStringlist(Zeilen.Objects[aZeile]);
  result := mZeile.Values[GetEnumName(TypeInfo(THeristo_Feld),Ord(aFeld))];
end;

function TAnHeristoSatzart2.GetZeile(aZeile: Integer): string;
var
  i : TAnHeristoFeldSatzart2;
begin
  result := '';
  for i := Low(TAnHeristoFeldSatzart2) to High(TAnHeristoFeldSatzart2) do
    result := result + GetFeld(aZeile,i);
end;

procedure TAnHeristoSatzart2.InitZeile(aZeile : Integer);
var
  i : TAnHeristoFeldSatzart2;
begin
  for i := Low(TAnHeristoFeldSatzart2) to High(TAnHeristoFeldSatzart2) do
    SetFeldInZeile(aZeile,i, StrPadRight(cHeristoFuellzeichen, cHeristoFeldLaengen[i], cHeristoFuellzeichen));
  SetFeldInZeile(aZeile,AN_S2_START_H, StrPadRight('2', cHeristoFeldLaengen[AN_S2_START_H], cHeristoFuellzeichen));
  SetFeldInZeile(aZeile,AN_S2_CLOSED,  StrPadRight('X', cHeristoFeldLaengen[AN_S2_CLOSED], cHeristoFuellzeichen));
  SetFeldInZeile(aZeile,AN_S2_VALID_VALS, StrPadRight('1', cHeristoFeldLaengen[AN_S2_VALID_VALS], cHeristoFuellzeichen));
  SetFeldInZeile(aZeile,AN_S2_RES_ORG, StrPadRight('05', cHeristoFeldLaengen[AN_S2_RES_ORG], cHeristoFuellzeichen));
  SetFeldInZeile(aZeile,AN_S2_STEND, StrPadRight('@', cHeristoFeldLaengen[AN_S2_STEND], cHeristoFuellzeichen));
end;

{
********************************************************************************************** TAnHeristo **********************************************************************************************
}
constructor TAnHeristo.Create;
begin
  inherited Create;
  FHeristoImpHeader := TAnHeristoHeader.Create;
  FHeristoImpSatzart2 := TAnHeristoSatzart2.Create;
end;

destructor TAnHeristo.Destroy;
begin
  FHeristoImpHeader.Free;
  FHeristoImpSatzart2.Free;
  inherited Destroy;
end;

function TAnHeristo.NeueZeileSatzart2: Integer;
begin
  result := FHeristoImpSatzart2.AddZeile;
end;

function TAnHeristo.NeueZeileSatzart2(const aAnalyseNr, aParaItem, aWert, aPruefer: string; aStartZeitpunkt, aEndZeitpunkt: TDateTime): Integer;
var
  mFWert : Extended;
  mSWert : string;
begin
  result := NeueZeileSatzart2();
  SetSatzart2_Feld(result-1, AN_S2_INSPLOT, StrPadRight(HeristoNr, cHeristoFeldLaengen[AN_S2_INSPLOT], cHeristoFuellzeichen));
  SetSatzart2_Feld(result-1, ANN_S2_INSPOPER, StrPadRight(aAnalyseNr, cHeristoFeldLaengen[ANN_S2_INSPOPER], cHeristoFuellzeichen));
  SetSatzart2_Feld(result-1, AN_S2_INSPCHAR, StrPadRight(aParaItem, cHeristoFeldLaengen[AN_S2_INSPCHAR], cHeristoFuellzeichen));
  // Float-Wert prüfen, denn evt. muss Dezimal-Punkt gegen Dezimal-Komma getauscht werden!
  if TryStrToFloatEx(aWert,mFWert)then
    mSWert := FloatToStr(mFwert)
  else
    mSWert := aWert;
  SetSatzart2_Feld(result-1, AN_S2_MEAN_VALUE, StrPadLeft(mSWert, cHeristoFeldLaengen[AN_S2_MEAN_VALUE], cHeristoFuellzeichen));
  SetSatzart2_Feld(result-1, AN_S2_START_DATE, FormatDateTime('yyyymmdd',aStartZeitpunkt));
  SetSatzart2_Feld(result-1, AN_S2_START_TIME, FormatDateTime('hhnnss',aStartZeitpunkt));
  SetSatzart2_Feld(result-1, AN_S2_END_DATE, FormatDateTime('yyyymmdd',aEndZeitpunkt));
  SetSatzart2_Feld(result-1, AN_S2_END_TIME, FormatDateTime('hhnnss',aEndZeitpunkt));
  SetSatzart2_Feld(result-1, AN_S2_INSPECTOR, StrPadRight(aPruefer, cHeristoFeldLaengen[AN_S2_INSPECTOR], cHeristoFuellzeichen));
end;

procedure TAnHeristo.SetHeader;
var
  mZeitpunkt : TDateTime;
begin
  mZeitpunkt := now;
  HeristoImpHeader.Init();
  SetHeaderFeld(AN_H_DATE, FormatDateTime('yyyymmdd',mZeitpunkt));
  SetHeaderFeld(AN_H_TIME, FormatDateTime('hhnnss',mZeitpunkt));
  SetHeaderFeld(AN_H_SYSTEM, StrPadRight('INTER',cHeristoFeldLaengen[AN_H_SYSTEM], cHeristoFuellzeichen));
  // Alle Satzart2-Zeilen und die Header-Zeile
  SetHeaderFeld(AN_H_ROWS, StrPadLeft(IntToStr(FHeristoImpSatzart2.AnzZeilen + 1),cHeristoFeldLaengen[AN_H_ROWS] ,'0'));
end;

procedure TAnHeristo.SetHeaderFeld(aFeld : THeristo_Feld; const aWert : string);
begin
  FHeristoImpHeader.SetFeld(FHeristoImpHeader.Zeilen, aFeld,aWert);
end;

procedure TAnHeristo.SetSatzart2_Feld(aZeile : Integer; aFeld : THeristo_Feld; const aWert : string);
begin
  FHeristoImpSatzart2.SetFeldInZeile(aZeile,aFeld,aWert);
end;

end.
