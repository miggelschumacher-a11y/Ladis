unit uVonHeristo;
//
interface

uses
  System.SysUtils, System.Classes, TypInfo, JclAnsiStrings, uHeristo;

type
  TVonHeristoHeader = class(THeristo)
    function GetHeader: string;
    function GetZeile(aZeile : TStringlist): string;
    procedure Init;
  end;

  TVonHeristoSatzartA = class(THeristo)
    function GetSatzArtA: string;
    function GetZeile(aZeile : TStringlist): string;
    procedure Init;
  end;

  TVonHeristoSatzart1 = class(THeristo)
    function GetSatzArt1: string;
    function GetZeile(aZeile : TStringlist): string;
    procedure Init;
  end;

  TVonHeristoSatzart2 = class(TBasisSatzart2)
  protected
    function GetZeile(aZeile: Integer): string; override;
    procedure InitZeile(aZeile : Integer); override;
  end;

  // Die Klasse wird zum Import von Daten aus Heristo gebraucht.
  // Heristo hat in seiner Beschreibung die Daten-Struktur als Export-Struktur benannt.
  // Das heißt, für Heristo dient sie als Export-Struktur.
  // Daher hat die Klasse hier den Name "TVonHeristo", obwohl sie hier zum Import gebraucht wird.
  TVonHeristo = class(THeristo)
  private
    fHeader: TVonHeristoHeader;
    fImportDatei: TStringlist;
    fSatz1: TVonHeristoSatzart1;
    fSatz2: TVonHeristoSatzart2;
    fSatzA: TVonHeristoSatzartA;
  protected
    fZeilenIndexDateiHeader: Integer;
    fZeilenIndexSatzart1: Integer;
    fZeilenIndexSatzartA: Integer;
    function DateiHeaderExistInImport: Integer;
    procedure DoImportDateiHeader(aImportInfo : TStringlist);
    procedure DoImportSatz1(aImportInfo : TStringlist);
    procedure DoImportSatz2(aImportInfo : TStringlist);
    procedure DoImportSatzA(aImportInfo : TStringlist);
    function GetExpHeader: string;
    function GetSatzArt1: string;
    function GetSatzArtA: string;
    procedure GetZeilenDateiHeader(aZeilen : TStringlist);
    procedure GetZeilenSatzArt(aSatzArt : char; aZeilen : TStringlist);
    procedure GetZeilenSatzArt1(aZeilen : TStringlist);
    procedure GetZeilenSatzart2(aZeilen : TStringlist);
    procedure GetZeilenSatzArtA(aZeilen : TStringlist);
    function Satz1_ExistInImport: Integer;
    function Satz2_ExistInImport: Integer;
    function SatzA_ExistInImport: Integer;
    function Satz_ExistInImport(aSatzArt : char): Integer;
  public
    constructor Create; reintroduce;
    destructor destroy;
    procedure DoImport(const aDateien : array of String; aImportInfo : TStringlist);
    function GetHeaderFeld(aFeld : THeristo_Feld): string;
    function GetSatzart1_Feld(aFeld : THeristo_Feld): string;
    function GetSatzart2_AnzZeilen: Integer;
    function GetSatzart2_Feld(aZeile : Integer; aFeld : THeristo_Feld): string;
    function GetSatzartA_Feld(aFeld : THeristo_Feld): string;
    procedure Satzart2_AddZeile;
    procedure Satzart2_GetZeilen(aZeilen : TStringlist);
    procedure SetHeaderFeld(aFeld : THeristo_Feld; const aWert : string);
    procedure SetSatzart1_Feld(aFeld : THeristo_Feld; const aWert : string);
    procedure SetSatzart2_Feld(aZeile : Integer; aFeld : THeristo_Feld; const aWert : string);
    procedure SetSatzartA_Feld(aFeld : THeristo_Feld; const aWert : string);
    property Header: string read GetExpHeader;
    property SatzArt1: string read GetSatzArt1;
    property SatzArtA: string read GetSatzArtA;
  end;


implementation

{
********************************************************************************************* TVonHeristo **********************************************************************************************
}
constructor TVonHeristo.Create;
begin
  inherited Create;
  fImportDatei := TStringlist.Create;
  fHeader := TVonHeristoHeader.Create;
  fHeader.Init();
  fSatzA := TVonHeristoSatzartA.Create;
  fSatzA.Init();
  fSatz1 := TVonHeristoSatzart1.Create;
  fSatz1.Init();
  fSatz2 := TVonHeristoSatzart2.Create;
  fSatz2.Init();
end;

destructor TVonHeristo.destroy;
begin
  fImportDatei.Free;
  fHeader.Free;
  fSatzA.Free;
  fSatz1.Free;
  fSatz2.Free;
end;

function TVonHeristo.DateiHeaderExistInImport: Integer;
begin
  fZeilenIndexDateiHeader := Satz_ExistInImport('0');
  result := fZeilenIndexDateiHeader;
end;

procedure TVonHeristo.DoImport(const aDateien : array of String; aImportInfo : TStringlist);
var
  I,j: Integer;
  mInfo : TStringlist;
  mDateiFehler : TStringlist;
begin
  aImportInfo.Clear;
  mDateiFehler := TStringlist.Create;
  try
    for I := 0 to Length(aDateien)-1 do
    begin
      if not FileExists(aDateien[i]) then
      begin
        mInfo := TStringlist.Create;
        mInfo.Values['Fehler'] := Format('Datei: "%s" existiert nicht!',[aDateien[i]]);
        mDateiFehler.AddObject(IntToStr(aImportInfo.Count+1),mInfo);
      end;

      fImportDatei.Clear;
      fImportDatei.LoadFromFile(aDateien[i]);

      if DateiHeaderExistInImport = -1 then
      begin
        mInfo := TStringlist.Create;
        mInfo.Values['Fehler'] := Format('Datei: "%s" -- "Datei-Header" fehlt!',[aDateien[i]]);
        mDateiFehler.AddObject(IntToStr(aImportInfo.Count+1),mInfo);
      end;

      if SatzA_ExistInImport = -1 then
      begin
        mInfo := TStringlist.Create;
        mInfo.Values['Fehler'] := Format('Datei: "%s" -- "SatzA" fehlt!',[aDateien[i]]);
        mDateiFehler.AddObject(IntToStr(aImportInfo.Count+1),mInfo);
      end;

      if Satz1_ExistInImport = -1 then
      begin
        mInfo := TStringlist.Create;
        mInfo.Values['Fehler'] := Format('Datei: "%s" -- "Satz1" fehlt!',[aDateien[i]]);
        mDateiFehler.AddObject(IntToStr(aImportInfo.Count+1),mInfo);
      end;

      if Satz2_ExistInImport = -1 then
      begin
        mInfo := TStringlist.Create;
        mInfo.Values['Fehler'] := Format('Datei: "%s" -- "Satz2" fehlt!',[aDateien[i]]);
        mDateiFehler.AddObject(IntToStr(aImportInfo.Count+1),mInfo);
      end;

      if mDateiFehler.Count > 0 then
      begin
        // Die Datei ist nicht in Ordnung.
        // Fehler in Info kopieren.
        for j := 0 to mDateiFehler.Count-1 do
          aImportInfo.AddObject(mDateiFehler[i],mDateiFehler.Objects[i]);
        // Hier abbrechen und mit nächster Datei weiter.
        continue;
      end;

      DoImportDateiHeader(aImportInfo);
      DoImportSatzA(aImportInfo);
      DoImportSatz1(aImportInfo);
      DoImportSatz2(aImportInfo);
    end;
  finally
    // Die Freigabe der angehängten Objekte erfolgt bei Freigabe von "aImportInfo".
    mDateiFehler.Clear;
  end;
end;

procedure TVonHeristo.DoImportDateiHeader(aImportInfo : TStringlist);
var
  i : TVonHeristoFeldHeader;
begin
  fHeader.Zeilen.Clear;
  fHeader.Init;
  for i := Succ(Low(TVonHeristoFeldHeader)) to Pred(High(TVonHeristoFeldHeader)) do
    fHeader.SetFeld(fHeader.Zeilen, i, fHeader.GetFeldAusZeile(Low(TVonHeristoFeldHeader), i, fImportDatei[fZeilenIndexDateiHeader]));
end;

procedure TVonHeristo.DoImportSatz1(aImportInfo : TStringlist);
var
  i : TVonHeristoFeldSatzart1;
begin
  fSatz1.Zeilen.Clear;
  fSatz1.Init;
  for i := Succ(Low(TVonHeristoFeldSatzart1))to Pred(High(TVonHeristoFeldSatzart1)) do
    fSatz1.SetFeld(fSatz1.Zeilen, i, fSatz1.GetFeldAusZeile(Low(TVonHeristoFeldSatzart1), i, fImportDatei[fZeilenIndexSatzart1]));
end;

procedure TVonHeristo.DoImportSatz2(aImportInfo : TStringlist);
var
  i : TVonHeristoFeldSatzart2;
  j : integer;
  mZeilenSatzart2 : TStringlist;
begin
  fSatz2.Zeilen.Clear;
  mZeilenSatzart2 := TStringlist.Create;
  try
    // Alle Zeilen mit der Satzart2 aus der Import-Datei extrahieren.
    GetZeilenSatzart2(mZeilenSatzart2);
    for j := 0 to mZeilenSatzart2.Count-1 do
    begin
      fSatz2.AddZeile();
      for i := Succ(Low(TVonHeristoFeldSatzart2))to Pred(High(TVonHeristoFeldSatzart2)) do
      begin
        fSatz2.SetFeldInZeile(fSatz2.Zeilen.Count-1, i, fSatz2.GetFeldAusZeile(Low(TVonHeristoFeldSatzart2),i,mZeilenSatzart2[j]));
      end;
    end;
  finally
    mZeilenSatzart2.Free;
  end;
end;

procedure TVonHeristo.DoImportSatzA(aImportInfo : TStringlist);
var
  i : TVonHeristoFeldSatzartA;
begin
  fSatzA.Zeilen.Clear;
  fSatzA.Init;
  for i := Succ(Low(TVonHeristoFeldSatzartA))to Pred(High(TVonHeristoFeldSatzartA)) do
    fSatzA.SetFeld(fSatzA.Zeilen, i, fSatzA.GetFeldAusZeile(Low(TVonHeristoFeldSatzartA), i, fImportDatei[fZeilenIndexSatzartA]));
end;

function TVonHeristo.GetExpHeader: string;
begin
  result := fHeader.GetHeader;
end;

function TVonHeristo.GetHeaderFeld(aFeld : THeristo_Feld): string;
begin
  fHeader.GetFeld(fHeader.Zeilen,aFeld);
end;

function TVonHeristo.GetSatzArt1: string;
begin
  result := fSatz1.GetSatzArt1;
end;

function TVonHeristo.GetSatzart1_Feld(aFeld : THeristo_Feld): string;
begin
  fSatz1.GetFeld(fSatz1.Zeilen, aFeld);
end;

function TVonHeristo.GetSatzart2_AnzZeilen: Integer;
begin
  result := fSatz2.Zeilen.Count;
end;

function TVonHeristo.GetSatzart2_Feld(aZeile : Integer; aFeld : THeristo_Feld): string;
begin
  result := fSatz2.GetFeldAusZeilenNr(aZeile,aFeld);
end;

function TVonHeristo.GetSatzArtA: string;
begin
  result := fSatzA.GetSatzArtA;
end;

function TVonHeristo.GetSatzartA_Feld(aFeld : THeristo_Feld): string;
begin
  fSatzA.GetFeld(fSatzA.Zeilen, aFeld);
end;

procedure TVonHeristo.GetZeilenDateiHeader(aZeilen : TStringlist);
begin
  GetZeilenSatzArt('0',aZeilen);
end;

procedure TVonHeristo.GetZeilenSatzArt(aSatzArt : char; aZeilen : TStringlist);
var
  I: Integer;
  s : string;
begin
  aZeilen.Clear;
  for I := 0 to fImportDatei.Count-1 do
  begin
    s := Trim(fImportDatei[i]);
    if (Length(s) > 0)and(s[1] = aSatzArt) then
    begin
      aZeilen.Add(s);
    end;
  end;
end;

procedure TVonHeristo.GetZeilenSatzArt1(aZeilen : TStringlist);
begin
  GetZeilenSatzArt('1',aZeilen);
end;

procedure TVonHeristo.GetZeilenSatzart2(aZeilen : TStringlist);
begin
  GetZeilenSatzArt('2',aZeilen);
end;

procedure TVonHeristo.GetZeilenSatzArtA(aZeilen : TStringlist);
begin
  GetZeilenSatzArt('A',aZeilen);
end;

function TVonHeristo.Satz1_ExistInImport: Integer;
begin
  fZeilenIndexSatzart1 := Satz_ExistInImport('1');
  result := fZeilenIndexSatzart1;
end;

function TVonHeristo.Satz2_ExistInImport: Integer;
begin
  result := Satz_ExistInImport('2');
end;

procedure TVonHeristo.Satzart2_AddZeile;
begin
  fSatz2.AddZeile();
end;

procedure TVonHeristo.Satzart2_GetZeilen(aZeilen : TStringlist);
var
  I: Integer;
begin
  aZeilen.Clear;
  for I := 0 to fSatz2.Zeilen.Count-1 do
  begin
    aZeilen.Add(fSatz2.GetZeile(i));
  end;
end;

function TVonHeristo.SatzA_ExistInImport: Integer;
begin
  fZeilenIndexSatzartA :=  Satz_ExistInImport('A');
  result := fZeilenIndexSatzartA;
end;

function TVonHeristo.Satz_ExistInImport(aSatzArt : char): Integer;
var
  I: Integer;
  s : string;
begin
  result := -1;
  for I := 0 to fImportDatei.Count-1 do
  begin
    s := Trim(fImportDatei[i]);
    if (Length(s) > 0)and(s[1] = aSatzArt) then
    begin
      result := i;
      exit;
    end;
  end;
end;

procedure TVonHeristo.SetHeaderFeld(aFeld : THeristo_Feld; const aWert : string);
begin
  fHeader.SetFeld(fHeader.Zeilen, aFeld,aWert);
end;

procedure TVonHeristo.SetSatzart1_Feld(aFeld : THeristo_Feld; const aWert : string);
begin
  fSatz1.SetFeld(fSatz1.Zeilen, aFeld, aWert);
end;

procedure TVonHeristo.SetSatzart2_Feld(aZeile : Integer; aFeld : THeristo_Feld; const aWert : string);
begin
  while(fSatz2.Zeilen.Count-1 < aZeile)do
    fSatz2.AddZeile();
  fSatz2.SetFeldInZeile(aZeile,aFeld,aWert);
end;

procedure TVonHeristo.SetSatzartA_Feld(aFeld : THeristo_Feld; const aWert : string);
begin
  fSatzA.SetFeld(fSatzA.Zeilen, aFeld, aWert);
end;

// Importiert den Datei-Header.
// In Heristo ist das der Datei-Header der Export-Struktur.
// Vor Aufruf MUSS geprüft werden, ob der Datei-Header vorhanden ist!
// Importiert die SatzartA.
// In Heristo ist das die SatzartA aus der Export-Struktur.
// Vor Aufruf MUSS geprüft werden, ob SatzartA vorhanden ist!
// Importiert die Satzart1.
// In Heristo ist das die SatzartA aus der Export-Struktur.
// Vor Aufruf MUSS geprüft werden, ob Satzart1 vorhanden ist!
// Importiert die Satzart2.
// In Heristo ist das die Satzart2 aus der Export-Struktur.
// Vor Aufruf sollte geprüft werden, ob Satzart2 vorhanden ist!

{
****************************************************************************************** TVonHeristoHeader *******************************************************************************************
}
function TVonHeristoHeader.GetHeader: string;
begin
  result := GetZeile(Zeilen);
end;

function TVonHeristoHeader.GetZeile(aZeile : TStringlist): string;
begin
  result := inherited GetZeile(aZeile,Low(TVonHeristoFeldHeader), High(TVonHeristoFeldHeader))
end;

procedure TVonHeristoHeader.Init;
var
  i : TVonHeristoFeldHeader;
begin
  for I := Low(TVonHeristoFeldHeader) to High(TVonHeristoFeldHeader) do
    SetFeld(Zeilen, i, '');
  SetFeld(Zeilen, VON_START_H, '0');
  SetFeld(Zeilen, VON_STEND_H, '@');
end;

// SatzartA
{
***************************************************************************************** TVonHeristoSatzartA ******************************************************************************************
}
function TVonHeristoSatzartA.GetSatzArtA: string;
begin
  result := GetZeile(Zeilen);
end;

function TVonHeristoSatzartA.GetZeile(aZeile : TStringlist): string;
begin
  result := inherited GetZeile(aZeile,Low(TVonHeristoFeldSatzartA),High(TVonHeristoFeldSatzartA));
end;

procedure TVonHeristoSatzartA.Init;
var
  i : TVonHeristoFeldSatzartA;
begin
  for i := Low(TVonHeristoFeldSatzartA) to High(TVonHeristoFeldSatzartA) do
    SetFeld(Zeilen,i, '');
  SetFeld(Zeilen,VON_START_A, 'A');
  SetFeld(Zeilen,VON_STEND_A, '@');
end;

// TSatzart1
{
***************************************************************************************** TVonHeristoSatzart1 ******************************************************************************************
}
function TVonHeristoSatzart1.GetSatzArt1: string;
begin
  result := GetZeile(Zeilen);
end;

function TVonHeristoSatzart1.GetZeile(aZeile : TStringlist): string;
begin
  result := inherited GetZeile(aZeile, Low(THeristo_Feld),High(THeristo_Feld));
end;

procedure TVonHeristoSatzart1.Init;
var
  I: TVonHeristoFeldSatzartA;
begin
  for I := Low(TVonHeristoFeldSatzartA) to High(TVonHeristoFeldSatzartA) do
    SetFeld(Zeilen,i, '');
  SetFeld(Zeilen,Low(TVonHeristoFeldSatzartA), '1');
  SetFeld(Zeilen,High(TVonHeristoFeldSatzartA), '@');
end;

// TSatzart2
{
***************************************************************************************** TVonHeristoSatzart2 ******************************************************************************************
}
function TVonHeristoSatzart2.GetZeile(aZeile: Integer): string;
var
  i : TVonHeristoFeldSatzart2;
begin
  result := '';
  for i := Low(TVonHeristoFeldSatzart2) to High(TVonHeristoFeldSatzart2) do
    result := result + GetFeldAusZeilenNr(aZeile,i);
end;

procedure TVonHeristoSatzart2.InitZeile(aZeile : Integer);
var
  i : TVonHeristoFeldSatzart2;
begin
  for i := Low(TVonHeristoFeldSatzart2) to High(TVonHeristoFeldSatzart2) do
    SetFeldInZeile(aZeile,i, '');
  SetFeldInZeile(aZeile,THeristo_Feld.VON_START_H, '2');
  SetFeldInZeile(aZeile,THeristo_Feld.VON_STEND_S2, '@');
end;


// Zum TESTEN

//var exp : TExpAusHeristo;
//s : string;
//z : integer;
//zl : TStringlist;
//info : TStringlist;
//i : integer;
//
//initialization
//  exp := TExpAusHeristo.Create();
//  zl := TStringlist.Create;
//  info := TStringlist.Create;
//  try
//    exp.DoImport(['C:\Projekte\SAP-Heristo-Testdaten\Import\H1P700_2241_20190117110615.csv'],info);
//    exp.Satzart2_GetZeilen(zl);
//    s := exp.Header;
//    s := exp.SatzArtA;
//    s := exp.SatzArt1;
//    s := exp.Header;
//  finally
//    for I := 0 to info.Count-1 do
//    begin
//      if Assigned(info.objects[i]) then
//        info.objects[i].Free;
//    end;
//    info.Free;
//    zl.Free;
//    exp.Free;
//  end;
end.

