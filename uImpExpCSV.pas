unit uImpExpCSV;

interface

uses impexp, Sysutils, classes, csvreader;

type
  /// <url>element://model:project::Ladis/design:view:::j0a69sor7wdu0933p_v</url>
  TImpExpCSV = class abstract(TImportdata)
  protected
    FAktuellerProbenIndex : Integer;
    FProbenListe,
    FDatenZeile,
    FAktuelleDatei : TStringList;
    FCsvReader : TCsvReader;
    function pruefeKopfzeile(const aZeile: String;aDelimiter, aQuotedChar : char; out aKopfZeile : string; const aDateiname: String = ''):Boolean; virtual;
    procedure CsvReaderToStrings(aStrings : TStrings);
    procedure CsvReaderGetLine(aStrings : TStrings; aLineNo : Integer);
  public
    //const Delimiter = ';';
    constructor Create(aPara: TImpExpPara); reintroduce;
    destructor Destroy;override;
    class function EncloseValues(const aZeile: String; aDelimiter, aEncloseChar : char):string;
    class function EncloseValue(const aVal : String; aEncloseChar : char):string;
  end;

implementation



constructor TImpExpCSV.Create(aPara: TImpExpPara);
begin
  inherited Create(aPara);
  FProbenListe := TStringlist.Create;
  FAktuelleDatei := TStringlist.Create;
  FDatenZeile := TStringlist.Create;
  FCsvReader := TCsvReader.Create(nil);
end;

procedure TImpExpCSV.CsvReaderGetLine(aStrings: TStrings; aLineNo: Integer);
var
  i : Integer;
begin
  aStrings.Clear;
  for i  := 0 to FCSvReader.Fieldscount do
  begin
    aStrings.Add(FCSvReader.GetValue(i,aLineNo));
  end;
end;


procedure TImpExpCSV.CsvReaderToStrings(aStrings : TStrings);
var
  i,j : Integer;
  mZeile : String;
begin
  aStrings.Clear;
  aStrings.Capacity := FCSvReader.Linescount;
  for i  := 0 to FCSvReader.Linescount do
  begin
    mZeile := '';
    for j  := 0 to FCSvReader.Fieldscount do
    begin
      mZeile := mZeile + FCSvReader.GetValue(j,i);
      if j < FCSvReader.Fieldscount then
        mZeile := mZeile + FCsvReader.CommaSeparator;
    end;
    aStrings.Add(mZeile);
  end;
end;

destructor TImpExpCSV.Destroy;
var
  I: Integer;
begin
  FCsvReader.Free;
  for I := 0 to FProbenListe.Count-1 do
  begin
    if Assigned(FProbenListe.Objects[i]) then
      FProbenListe.Objects[i].Free;
  end;

  FProbenListe.Free;
  FDatenZeile.Free;
  FAktuelleDatei.Free;
  inherited;
end;

function TImpExpCSV.pruefeKopfzeile(const aZeile: string; aDelimiter, aQuotedChar : char; out aKopfZeile : string; const aDateiname: String = ''):Boolean;
begin
  aKopfZeile := TImpExpCSV.EncloseValues(aZeile,aDelimiter,aQuotedChar);
  result := Trim(aKopfZeile) <> '';
end;

// Prüft, ob die Werte der Spalten der Zeile in aEncloseChar umschlossen sind.
// Falls nicht, wird aEncloseChar zugefügt.
class function TImpExpCSV.EncloseValues(const aZeile: String; aDelimiter, aEncloseChar : char):string;
var
  s,s1 : string;
  p : integer;
begin
  result := '';
  s := Trim(aZeile);
  if Trim(s) = '' then
    exit;

  repeat
    // Hier zunächst ein Sonderfall.
    // Einige Werte sind bereits mit aEncloseChar umschlossen.
    // Das wurde gemacht, weil innerhalb dieser Werte das Trennzeichen vorkommt!
    // Ist das erste Zeichen des Strings aEncloseChar ?
    if s[1] = aEncloseChar then
    begin
      // Ja -- Das erste Zeichen des Strings ist aEncloseChar ?
      // Alles nach diesem Zeichen kopieren.
      s := Copy(s,2,Length(s));
      // Abschliessendes aEncloseChar suchen
      p := Pos(aEncloseChar,s);
      // Wenn das abschliessende aEncloseChar nicht gefunden werden konnte, sind die Daten fehlerhaft!
      if(p = 0)then
        raise EInvalidData.CreateFmt('%s -> Abschliessendes '+ aEncloseChar+ ' fehlt!',[aZeile]);
      // Das abschliessende aEncloseChar wurde gefunden.
      // Das führende aEncloseChar wieder an den Anfang setzen und
      // alles bis inklusive des abschliessenden aEncloseChar dazu kopieren.
      s1 := aEncloseChar + Copy(s,1,p);
      result := result + s1 + aDelimiter;
      // Den Rest des Strings weiter prüfen.
      s := Trim(Copy(s,p+1,Length(s)));
//      s := Copy(s,p+1,Length(s));
      // Alle Delimter, die noch Anfang stehen, löschen.
      // Normalerweise kann das nur noch einer sein.
      while (s <> '') and (s[1] = aDelimiter) do
        Delete(s,1,1);
    end
    else
    begin
      p := Pos(aDelimiter,s);
      if p = 0 then
//        s1 := s
        s1 := Trim(s)
      else
//        s1 := Copy(s,1,p-1);
        s1 := Trim(Copy(s,1,p-1));
//      if s1 = '' then
//        break;
      result := result + aEncloseChar + s1 + aEncloseChar + aDelimiter;
      s := Trim(Copy(s,p+1,Length(s)));
//      s := Copy(s,p+1,Length(s));
      if(s = '')then
        break;
    end;
  until p = 0;

//  result:= Trim(result);
  while (result <> '') and (result[Length(result)] = aDelimiter) do
    Delete(result,length(result),1);
end;

class function TImpExpCSV.EncloseValue(const aVal : String; aEncloseChar : char):string;
begin
  result := aEncloseChar + aVal + aEncloseChar;
end;




end.
