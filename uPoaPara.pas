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
      TPara = class(TObject)
        POA_ID: Integer;
        Sprache: string;
      end;

  private
    fLfdNrListe: TIntegerList;
    function FindDuplicate(aPoaReferenz : integer; const aSprache : String): Integer;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    function FindPOA(aUlfd: integer; aSuchSprachen, aResultSprachen: TStringList): Integer;
    procedure FindSprachen(aUlfd: integer; aSuchSprachen, aResultSprachen: TStringList);
    procedure AddPara(aPoaReferenz, aUlfdNr: integer; const aSprache: String);
    procedure Assign(aSource : TPersistent); override;
    procedure Clear; override;
    function GetMaxUlfdNr: Integer;
  end;

implementation

uses
  SysUtils, Sonstig;

{ TPDFdm.TPoaList }

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPoaList ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPoaList.Create;
begin
  fLfdNrListe := TIntegerList.Create;
end;

destructor TPoaList.Destroy;
begin
  fLfdNrListe.Free;
  Clear;
  inherited;
end;

procedure TPoaList.AddPara(aPoaReferenz, aUlfdNr: integer; const aSprache: String);
var
  mPara : TPara;
begin
  if FindDuplicate(aPoaReferenz, aSprache) > -1 then
    exit;
  mPara := TPara.Create;
  mPara.POA_ID := aPoaReferenz;
  mPara.Sprache := aSprache;
  fLfdNrListe.Add(aUlfdNr);
  AddObject(IntToStr(aUlfdNr), mPara);
end;

procedure TPoaList.Assign(aSource : TPersistent);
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

function TPoaList.FindDuplicate(aPoaReferenz : integer; const aSprache : String): Integer;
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

function TPoaList.FindPOA(aUlfd: integer; aSuchSprachen, aResultSprachen: TStringList): Integer;
var
  I, j: Integer;
  mEvalItem : TPara;
  mSeitenIndex : Integer;
  sprache0Added : boolean;
begin
  result := 0;
  sprache0Added := false;
  aResultSprachen.Clear;
  mSeitenIndex := IndexOf(IntToStr(aUlfd));
  if mSeitenIndex > -1 then
  begin
    mEvalItem := TPara(Objects[mSeitenIndex]);
    for I := 0 to aSuchSprachen.Count-1 do
    begin
      try
        if ValI(self[i]) = aUlfd then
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
    end;
  end;
end;

procedure TPoaList.FindSprachen(aUlfd: integer; aSuchSprachen, aResultSprachen: TStringList);
var
  I, j: Integer;
  mEvalItem : TPara;
  mUlfdIndex : Integer;
  sprache0Added : boolean;
begin
  sprache0Added := false;
  aResultSprachen.Clear;
  mUlfdIndex := IndexOf(IntToStr(aUlfd));
  if mUlfdIndex > -1 then
  begin
    mEvalItem := TPara(Objects[mUlfdIndex]);
    for I := 0 to aSuchSprachen.Count-1 do
    begin
      try
        if ValI(self[i]) = aUlfd then
        begin
          if (mEvalItem.Sprache = aSuchSprachen[i]) then
          begin
            aResultSprachen.Add(aSuchSprachen[i]);
            if I=0
            then sprache0Added := true;
          end;
        end
      except
        if (sprache0Added = false)
        then aResultSprachen.Add(aSuchSprachen[0]);
      end;
    end;
  end;
end;

function TPoaList.GetMaxUlfdNr: Integer;
begin
  result := 0;
  if(fLfdNrListe.Count > 0)
  then begin
    // Integer-Liste sortieren
    fLfdNrListe.Sort;
    // Hoechste Zahl muss jetzt die letzte sein.
    result := fLfdNrListe.Last;
  end;
end;

end.
