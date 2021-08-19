unit uPoaPara;

interface

uses Classes, Typen;

type
  // MS: 30.01.2019
  // Hilfsstruktur um das PDF der Pollenanalyse hinter dem dazugehörigem PB auszudrucken.
  // Die Struktur ist abgeleitet von TStringlist;
  // Der Key der einzelnen Elemente ist die Seite nach der das PDF der Pollenanalyse
  // gedruckt werden soll.
  TPoaList = class(TStringlist)
  private
    type
      TPara = class
        POA_ID : integer;
        Sprache : string;
      end;
    function FindDuplicate(aPoaReferenz : integer; const aSprache : String):integer;
  private
    fSeitenListe : TIntegerList;
  public
    function FindPOA(aSeite : integer; aSuchSprachen, aResultSprachen: TStringList):integer;
    procedure AddPara(aPoaReferenz,aSeite : integer; const aSprache : String);
    procedure Assign(aSource : TPersistent);override;
    procedure Clear; override;
    function GetMaxSeitenNr:integer;
    constructor Create;reintroduce;
    destructor Destroy;override;
  end;

implementation

uses
  SysUtils, Sonstig;

{ TPDFdm.TPoaList }

procedure TPoaList.AddPara(aPoaReferenz, aSeite : integer; const aSprache : String);
var
  mPara : TPara;
begin
  if FindDuplicate(aPoaReferenz, aSprache) > -1 then
    exit;
  mPara := TPara.Create;
  mPara.POA_ID := aPoaReferenz;
  mPara.Sprache := aSprache;
  fSeitenListe.Add(aSeite);
  AddObject(IntToStr(aSeite), mPara);
end;

procedure TPoaList.Assign(aSource: TPersistent);
var
  mQuelle : TPoaList;
  mPara : TPara;
  I: Integer;
begin
  Clear;
  mQuelle := TPoaList(aSource);
  for I := 0 to mQuelle.count-1 do
  begin
    mPara := TPara(mQuelle.Objects[i]);
    AddPara(mPara.POA_ID, ValI(mQuelle[i]),mPara.Sprache);
  end;
end;

procedure TPoaList.Clear;
var
  i : integer;
begin
  for I := 0 to count-1 do
  begin
    if Assigned(Objects[i]) then
      Objects[i].Free;
    Objects[i] := nil;
  end;
  inherited;
end;

constructor TPoaList.Create;
begin
  fSeitenListe := TIntegerList.Create;
end;

destructor TPoaList.Destroy;
begin
  fSeitenListe.Free;
  Clear;
  inherited;
end;

function TPoaList.FindDuplicate(aPoaReferenz: integer;
  const aSprache: String): integer;
var
  I: Integer;
  mEvalItem : TPara;
begin
  result := -1;
  for I := 0 to count-1 do
  begin
    mEvalItem := TPara(Objects[i]);
    if (mEvalItem.POA_ID = aPoaReferenz) and (mEvalItem.Sprache = aSprache)then
    begin
      result := i;
      break;
    end;
  end;
end;

function TPoaList.FindPOA(aSeite: integer; aSuchSprachen, aResultSprachen: TStringList): integer;
var
  I, j: Integer;
  mEvalItem : TPara;
  mSeitenIndex : Integer;
  sprache0Added : boolean;
begin
  result := 0;
  sprache0Added := false;
  aResultSprachen.Clear;
  mSeitenIndex := IndexOf(IntToStr(aSeite));
  if mSeitenIndex > -1 then
  begin
    mEvalItem := TPara(Objects[mSeitenIndex]);
    for I := 0 to aSuchSprachen.Count-1 do
    begin
      // XF XF XF XF XF XF // Try... except ist ganz neu
      try
        if ValI(self[i]) = aSeite then
        begin
          if (mEvalItem.Sprache = aSuchSprachen[i]) then
          begin
            result := mEvalItem.POA_ID;
            aResultSprachen.Add(aSuchSprachen[i]);
            if I=0 then sprache0Added := true;
          end;
        end
      except
        result := mEvalItem.POA_ID;
        if (sprache0Added = false) then
        begin
          aResultSprachen.Add(aSuchSprachen[0]);
        end;
      end;
      // XF XF XF XF XF XF XF XF XF XF //
    end;
  end;
end;

function TPoaList.GetMaxSeitenNr: integer;
begin
  result := 0;
  if(fSeitenListe.Count > 0)
  then begin
    // Integer-Liste sortieren
    fSeitenListe.Sort;
    // Hoechste Zahl muss jetzt die letzte sein.
    result := fSeitenListe.Last;
  end;
end;

end.
