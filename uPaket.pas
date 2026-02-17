unit uPaket;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults, uBasisList;

type
  TPaketEx = class(TInterfacedObject)
  private
    type
      TRichtung = (Start, Rechts, Links, Oben, Unten);
      TDirection = (Vorwaerts, Rueckwaerts);
  private
    fLastValidMatrixColumn: Integer;
    fLastValidMatrixRow: Integer;
    procedure EvalBoundaries;
    procedure SetLadisPaket(Value: PaketType);
  public
    type
      TKombination = class(TObject)
      strict private
        fPaketAnalysenList: TList<Integer>;
        function GetAnzahlAnalysen: Integer;
      public
        constructor create; reintroduce;
        destructor Destroy; override;
        procedure AddAnalyseNr(aAnalyseNr: integer);
        function Copy: TPaketEx.TKombination;
        property PaketAnalysenList: TList<Integer> read fPaketAnalysenList;
        property AnzahlAnalysen: Integer read GetAnzahlAnalysen;
      end;

      TKombinationsList = class(TBasisList<TKombination>)
      private
        type
          TSortAnzahlAnalysenDesc = class(TComparer<TKombination>)
          public
            function Compare(const aKombination1, aKombination2: TKombination): Integer; override;
          end;

          TSortByErsterAnalyse = class(TComparer<TKombination>)
          public
            function Compare(const aKombination1, aKombination2: TKombination): Integer; override;
          end;

      public
        procedure SortByErsterAnalyse;
        procedure SortiereAnzahlAnalysen;
      end;

  public
    fLadisPaket: PaketType;
    fSatzNr: Integer;
    fKombinationsList: TPaketEx.TKombinationsList;
    fBesterKundenPreisAsInt: Integer;
    constructor CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0); overload;
    destructor Destroy; override;
    function GetMaxAnzahlAnalysen: Integer;
    function Copy: TPaketEx; virtual;
    function FindValidAnalyseInMatrix(aRow, aColumn: Integer; aDummyKombination: TKombination; aGekommenVon:TRichtung; var aRichtung: TDirection): Boolean;
    function CopyKombination(aIndex: integer): TPaketEx.TKombination;
    {{
    Prüft, ob eine Analyse in der Paket-Analysen-Liste, die im Parameter übergeben wird, vorhanden ist.
    }
    function FindAnalyseInPaketAnalysenListe(aAnalyseNr: integer; aPaketAnalysenListe: TList<Integer>): Boolean;
    function FindKombination(aSuchKombination: TKombination): Boolean;
    function LoadPaket(aPaketNr: Integer): Boolean;
    function PaketExists(aPaketNr: Integer): Boolean; overload;
    procedure SavePaket;
    procedure ErmittleKombinationen;
    procedure ErmittleKombinationenFuerEineAnalyse(aRow, aColumn: Integer);
    property LadisPaket: PaketType read fLadisPaket write SetLadisPaket;
    property SatzNr: Integer read fSatzNr;
    property KombinationsList: TPaketEx.TKombinationsList read fKombinationsList write fKombinationsList;
    property BesterKundenPreisAsInt: Integer read fBesterKundenPreisAsInt write fBesterKundenPreisAsInt;
    property MaxAnzahlAnalysen: Integer read GetMaxAnzahlAnalysen;
    property LastValidMatrixColmun: Integer read fLastValidMatrixColumn;
    property LastValidMatrixRow: Integer read fLastValidMatrixRow;
  end;

  TPaketExList = class(TBasisList<TPaketEx>)
  strict private
    type
      TSortByPaketKuerzel = class(TComparer<TPaketEx>)
      public
        function Compare(const aPaket1, aPaket2: TPaketEx): Integer; override;
      end;

      TSortByPaketNr = class(TComparer<TPaketEx>)
      public
        function Compare(const aPaket1, aPaket2: TPaketEx): Integer; override;
      end;

      TSortAnzahlAnalysenDescBesterPreis = class(TComparer<TPaketEx>)
      public
        function Compare(const aPaket1, aPaket2: TPaketEx): Integer; override;
      end;

  public
    function FindByPaketNr(aNummer: Integer; out aPaketEx: TPaketEx; aIsSorted: Boolean = false): Boolean; overload;
    function FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): Boolean; overload;
    procedure SortByPaketKuerzel;
    procedure SortByPaketNr;
    procedure SortAnzahlAnalysenDescBesterPreis;
    procedure AddPaket(aLadisPaket: PaketType);
  end;

implementation

uses
  Calls, Sonstig, Math;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPaketEx.CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0);
begin
  inherited Create;
  LadisPaket := aLadisPaket;
  fSatzNr := aSatzNr;
  fKombinationsList := TKombinationsList.Create();
end;

destructor TPaketEx.Destroy;
begin
  FreeAndNil(fKombinationsList);
  inherited Destroy;
end;

function TPaketEx.Copy: TPaketEx;
begin
  result := TPaketEx.CreatePaket(fLadisPaket,fSatzNr);
end;

function TPaketEx.CopyKombination(aIndex: integer): TPaketEx.TKombination;
var
  I: Integer;
begin
  result := TKombination.create;
  for I := 0 to fKombinationsList[aIndex].PaketAnalysenList.Count - 1
  do result.AddAnalyseNr(fKombinationsList[aIndex].PaketAnalysenList[i]);
end;

procedure TPaketEx.ErmittleKombinationen;
var
  mSpalte,mZeile: Integer;
  mAnalysen: Tstringlist;
  I,j: Integer;
  s: string;
begin
  for mSpalte := 1 to fLastValidMatrixColumn do
  begin
    for mZeile := 1 to fLastValidMatrixRow do
    begin
      if(LadisPaket.AnalyseArr15[mSpalte].e[mZeile] > 0)
      then ErmittleKombinationenFuerEineAnalyse(mZeile, mSpalte);
    end;//for
  end;//for

  if((LadisPaket.Nummer = 10101)or(LadisPaket.Nummer = 10118))
  then begin
    mAnalysen:= Tstringlist.Create;
    try
      for I := 0 to KombinationsList.Count-1 do
      begin
        s := '';

        for j := 0 to KombinationsList[i].PaketAnalysenList.Count-1
        do s := s + ';' + IntToStr(KombinationsList[i].PaketAnalysenList[j]);

        mAnalysen.Add(s);
      end;

      mAnalysen.SaveToFile(NormDirVz + 'P-Kombi-'+ IntToStr(LadisPaket.Nummer)+ '.csv');
    finally
      mAnalysen.Free;
    end;
  end;//if
end;

procedure TPaketEx.ErmittleKombinationenFuerEineAnalyse(aRow, aColumn: Integer);
var
  mSpalte,mZeile: Integer;
  mAnalysen: Array of Integer;
  mKombination: TKombination;
  I: Integer;
  //---------
  function AnzAnalysen:integer;
  var
    i: integer;
  begin
    result := 0;
    for I := 0 to fLastValidMatrixColumn-1 do
    begin
      if(mAnalysen[i] > 0)
      then result := result + 1;
    end;
  end;
  //---------
  procedure Init;
  var
    i: integer;
  begin
    for i := 0 to fLastValidMatrixColumn-1
    do mAnalysen[i] := 0;
  end;
  //---------
begin
  SetLength(mAnalysen,fLastValidMatrixColumn);
  for mZeile := 1 to fLastValidMatrixRow do
  begin
    Init();
    mAnalysen[aColumn-1] := LadisPaket.AnalyseArr15[aColumn].e[aRow];

    for mSpalte := 1 to fLastValidMatrixColumn do
    begin
      if(mSpalte = aColumn)
      or(LadisPaket.AnalyseArr15[mSpalte].e[mZeile] <= 0)
      then continue;

      mAnalysen[mSpalte-1] := LadisPaket.AnalyseArr15[mSpalte].e[mZeile];
    end;//for

    if(AnzAnalysen = fLastValidMatrixColumn)
    then begin
      mKombination:= TKombination.create;
      for I := 0 to fLastValidMatrixColumn-1
      do mKombination.AddAnalyseNr(mAnalysen[i]);

      if not FindKombination(mKombination)
      then KombinationsList.add(mKombination)
      else mKombination.Free;
    end;
  end;//for
  KombinationsList.SortByErsterAnalyse;
end;

procedure TPaketEx.EvalBoundaries;
var
  mSpalte,mZeile: Integer;
begin
  fLastValidMatrixColumn := 0;
  for mSpalte := 1 to Length(LadisPaket.AnalyseArr15) do
  begin
    if(LadisPaket.AnalyseArr15[mSpalte].e[1] <= 0)
    then break;

    fLastValidMatrixColumn := mSpalte;
  end;//for

  fLastValidMatrixRow := 0;
  for mSpalte := 1 to fLastValidMatrixColumn do
  begin
    for mZeile := 1 to Length(LadisPaket.AnalyseArr15[mSpalte].e) do
    begin
      if(LadisPaket.AnalyseArr15[mSpalte].e[mZeile] > 0)
      then fLastValidMatrixRow := Max(fLastValidMatrixRow,mZeile);
    end;//for
  end;//for
end;

{{
Prüft, ob eine Analyse in der Paket-Analysen-Liste, die im Parameter übergeben wird, vorhanden ist.
}
function TPaketEx.FindAnalyseInPaketAnalysenListe(aAnalyseNr: integer; aPaketAnalysenListe: TList<Integer>): Boolean;
var
  I: Integer;
  mCmpAnalyse: Integer;
begin
  result := false;
  for I := 0 to aPaketAnalysenListe.Count-1 do
  begin
    mCmpAnalyse := aPaketAnalysenListe[i];

    if(mCmpAnalyse = aAnalyseNr)
    then begin
      result := true;
      break;
    end;
  end;//for
end;

function TPaketEx.FindKombination(aSuchKombination: TKombination): Boolean;
var
  I: Integer;
  j: Integer;
begin
  result := false;
  for j := 0 to KombinationsList.count-1
  do begin
    if (KombinationsList[j].PaketAnalysenList.Count <= 0)
    then continue;

    result := true;
    for I := 0 to aSuchKombination.PaketAnalysenList.Count-1
    do begin
      if not FindAnalyseInPaketAnalysenListe(aSuchKombination.PaketAnalysenList[i],
                                             KombinationsList[j].PaketAnalysenList)
      then begin
        result := false;
        break;
      end;
    end;//for

    if(result)
    then exit;
  end;//for
end;

function TPaketEx.FindValidAnalyseInMatrix(aRow, aColumn: Integer; aDummyKombination: TKombination; aGekommenVon:TRichtung; var aRichtung: TDirection): Boolean;
var
  mAnalyseNr: Integer;
  mKombinationBisHier: TKombination;
  mGegangenNach:TRichtung;
  //-----------
  procedure RemoveLastKombination;
  begin
    if(mAnalyseNr > 0)
    then // Die letzte Analysen-Nr aus der Dummy-Kombination nur entfernen
         aDummyKombination.PaketAnalysenList.Remove(aDummyKombination.PaketAnalysenList.Count-1);
  end;
  //-----------
begin
  result := false;

  if ((aRow < 1) or (aRow > fLastValidMatrixRow) or (aColumn < 1) or (aColumn > fLastValidMatrixColumn))
  then exit;

  mAnalyseNr := LadisPaket.AnalyseArr15[aColumn].e[aRow];

  if(mAnalyseNr > 0)
  then begin
    if(fLastValidMatrixColumn = aDummyKombination.PaketAnalysenList.Count)
    then aDummyKombination.PaketAnalysenList[aColumn-1] := mAnalyseNr
    else aDummyKombination.AddAnalyseNr(mAnalyseNr);

    mKombinationBisHier := aDummyKombination.Copy;
  end;//if

  try
    // Ist die letzte Spalte ist erreicht?
    if(aColumn = fLastValidMatrixColumn)
    then begin
      // Die letzte Spalte ist erreicht
      // Jetzt eine Kopie der Dummy-Kombination an die KombinationsListe hängen
      if(mAnalyseNr > 0)
      then KombinationsList.Add(aDummyKombination.Copy);

      // Befinden wir uns in der letzten Zeile?
      if(aRow < fLastValidMatrixRow)
      then begin
        // Wir befinden wir uns NICHT in letzten Zeile
        // In die nächste Zeile gehen
        mGegangenNach := TRichtung.Oben;
        FindValidAnalyseInMatrix(aRow + 1,
                                 aColumn,
                                 aDummyKombination,
                                 mGegangenNach,
                                 aRichtung);
        exit;
//        if(mKombinationBisHier.PaketAnalysenList.Count = fLastValidMatrixColumn)
//        then exit;
//
//        aRichtung := TDirection.Vorwaerts;
//        FindValidAnalyseInMatrix(aRow + 1,
//                                 aColumn,
//                                 aDummyKombination,
//                                 TGekommenVon.VonRechts,
//                                 aRichtung);
      end;//if
      // Wir befinden wir uns in letzten Zeile
      aRichtung := TDirection.Rueckwaerts;
      exit;
    end;// if

    // Die letzte Spalte ist NICHT erreicht
    if(aGekommenVon in [TRichtung.Start, TRichtung.Oben, TRichtung.Links])
    then begin
      // Wir sind von oben oder von links gekommem
      // Zur nächsten Spalte gehen
      mGegangenNach := TRichtung.Links;
      FindValidAnalyseInMatrix(aRow,
                               aColumn + 1,
                               aDummyKombination,
                               mGegangenNach,
                               aRichtung);
      exit;
    end;//if


    // Die letzte Spalte ist noch nicht erreicht
    // Wohin sind wir gegangen?
    if(mGegangenNach = TRichtung.Rechts)
    then begin
      if(aRow = 1)
      then begin
        // Befinden wir uns in der ersten Zeile?
        // In die nächste Spalte gehen
        aRichtung := TDirection.Vorwaerts;
        mGegangenNach := TRichtung.Unten;
        FindValidAnalyseInMatrix(aRow,
                                 aColumn,
                                 aDummyKombination,
                                 TRichtung.Unten,
                                 aRichtung);
      end;
    end;
    exit;

//    if(aRichtung = TDirection.Rueckwaerts)
//    then begin
//      aDummyKombination := mKombinationBisHier.Copy;
//
//    end;
  finally
  end;
end;

function TPaketEx.GetMaxAnzahlAnalysen: Integer;
var
  I: Integer;
begin
  result := 0;
  for I := 0 to self.KombinationsList.Count-1
  do result := Max(result,KombinationsList[i].AnzahlAnalysen);
end;

function TPaketEx.LoadPaket(aPaketNr: Integer): Boolean;
begin
  result := false;
  if not PaketExists(aPaketNr) then
    exit;

  Calls.LoadPaket(fSatzNr,fLadisPaket);
  result := (fLadisPaket.Nummer > 0);
end;

function TPaketEx.PaketExists(aPaketNr: Integer): Boolean;
var
  mAnalyseNr : integer;
begin
  PaketVz.SetQuickFlag(true);
  fSatzNr := PaketVz.ReadInt(aPaketNr);
  PaketVz.SetQuickFlag(false);
  result := (fSatzNr > 0);
end;

procedure TPaketEx.SavePaket;
begin
  Calls.SavePaket(fSatzNr, fLadisPaket);
end;

procedure TPaketEx.SetLadisPaket(Value: PaketType);
begin
  fLadisPaket := Value;
  EvalBoundaries();
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx.TKombination *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPaketEx.TKombination.create;
begin
  inherited create;
  fPaketAnalysenList := TList<Integer>.create;
end;

destructor TPaketEx.TKombination.Destroy;
begin
  FreeAndNil(fPaketAnalysenList);
end;

procedure TPaketEx.TKombination.AddAnalyseNr(aAnalyseNr: integer);
begin
  if(aAnalyseNr > 0)
  then PaketAnalysenList.Add(aAnalyseNr);
end;

function TPaketEx.TKombination.Copy: TPaketEx.TKombination;
var
  i: integer;
begin
  result := TKombination.Create;
  for I := 0 to PaketAnalysenList.Count - 1
  do result.PaketAnalysenList.Add(PaketAnalysenList[i]);
end;

function TPaketEx.TKombination.GetAnzahlAnalysen: Integer;
begin
  result := fPaketAnalysenList.Count;
end;

procedure TPaketEx.TKombinationsList.SortByErsterAnalyse;
var
  mSortByErsterAnalyse: TPaketEx.TKombinationsList.TSortByErsterAnalyse;
begin
  mSortByErsterAnalyse := TPaketEx.TKombinationsList.TSortByErsterAnalyse.create;
  try
    Sort(mSortByErsterAnalyse);
  finally
    mSortByErsterAnalyse.Free;
  end;
end;
{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx.TKombinationsList ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPaketEx.TKombinationsList.SortiereAnzahlAnalysen;
var
  mSortAnzahlAnalysenDesc: TPaketEx.TKombinationsList.TSortAnzahlAnalysenDesc;
begin
  mSortAnzahlAnalysenDesc := TPaketEx.TKombinationsList.TSortAnzahlAnalysenDesc.create;
  try
    Sort(mSortAnzahlAnalysenDesc);
  finally
    mSortAnzahlAnalysenDesc.Free;
  end;
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx.TKombinationsList.TSortAnzahlAnalysenDesc ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketEx.TKombinationsList.TSortAnzahlAnalysenDesc.Compare(const aKombination1, aKombination2: TKombination): Integer;
begin
  result := aKombination2.AnzahlAnalysen - aKombination1.AnzahlAnalysen;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPaketExList *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPaketExList.AddPaket(aLadisPaket: PaketType);
var
  mPaket: TPaketEx;
  mDummyKombination: TPaketEx.TKombination;
  mAnalyseNr,
  mMatrixColumn,
  mMatrixRow: Integer;
  mZeile: Integer;
  k: Integer;
  mAnzKombinationsList: integer;
  mRichtung: TPaketEx.TDirection;
begin
  if (aLadisPaket.Nummer <= 0)
  then exit;

  mPaket:= TPaketEx.CreatePaket(aLadisPaket);
  Add(mPaket);
  mDummyKombination := TPaketEx.TKombination.create;
  try
    mRichtung := TPaketEx.TDirection.Vorwaerts;
    mPaket.ErmittleKombinationen;
//      mPaket.FindValidAnalyseInMatrix(1,1,
//                                      mDummyKombination,
//                                      TPaketEx.TRichtung.Start,
//                                      mRichtung);


//    for mMatrixRow := 1 to Length(aLadisPaket.AnalyseArr15[1].e)
//    do begin
//
//      mPaket.FindValidAnalyseInMatrix(mMatrixRow,
//                                      1,
//                                      mDummyKombination,
//                                      TPaketEx.TGekommenVon.Start,
//                                      mRichtung);
//    end;//for
  finally
    mDummyKombination.Free
  end;

exit;

  // In der ersten Zeile muessen gültige Analysen-Nr. sein.
  // Damit ist auch die erste Analysen-Kombination gefunden.
  for mMatrixColumn := 1 to Length(aLadisPaket.AnalyseArr15[mMatrixColumn].e) do
  begin
    mAnalyseNr := aLadisPaket.AnalyseArr15[mMatrixColumn].e[1];
    if(mAnalyseNr <= 0)
    then break;

    if(mMatrixColumn = 1)
    then begin
      mDummyKombination:= TPaketEx.TKombination.create;
      mPaket.KombinationsList.Add(mDummyKombination);
    end;//if

    mDummyKombination.PaketAnalysenList.Add(mAnalyseNr);
  end;//for

  mDummyKombination.PaketAnalysenList.Capacity := mDummyKombination.PaketAnalysenList.Count;
  mPaket.KombinationsList.Capacity := mPaket.KombinationsList.Count;

  if (mPaket.KombinationsList.Count <= 0)
  then exit;

  // Weitere Analysen-Kombination suchen
  // Die erste Analysen Kombination ist maßgeblich.
  // Alle weiteren Kombination können nicht mehr Analysen haben als die Erste.
  for mMatrixColumn := 0 to mDummyKombination.PaketAnalysenList.Count-1 do
  begin
    // Die erste Analysen Kombination ist erledigt.
    // Daher mit der zweiten starten
    for mZeile := 2 to Length(aLadisPaket.AnalyseArr15[mMatrixColumn + 1].e) do
    begin
      mAnalyseNr := aLadisPaket.AnalyseArr15[mMatrixColumn + 1].e[mZeile];
      if(mAnalyseNr <= 0)
      then break;
      // Eine weitere Analyse wurde gefunden.
      // Alle bisher vorhandenen Kombinationen kopieren und die gefundene Analyse an den entsprechenden Element-Index eintragen.
      mAnzKombinationsList := mPaket.KombinationsList.Count;
      for k := 0 to mAnzKombinationsList-1 do
      begin
        mDummyKombination:= mPaket.CopyKombination(k);
        // Die gefundene Analyse an den entsprechenden Element-Index eintragen.
        mDummyKombination.PaketAnalysenList[mMatrixColumn] := mAnalyseNr;
        mDummyKombination.PaketAnalysenList.Capacity := mDummyKombination.PaketAnalysenList.Count;
        // Jede Analysen-Kombination nur einmal in die Liste aufnehmen
        if mPaket.FindKombination(mDummyKombination)
        then mDummyKombination.Free
        else mPaket.KombinationsList.Add(mDummyKombination);
      end;//for
    end;//for
  end;//for

  mPaket.KombinationsList.Capacity := mPaket.KombinationsList.Count;
  Add(mPaket);
end;

function TPaketExList.FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): Boolean;
var
  mDummy: TPaketEx;
begin
  mDummy:= TPaketEx.Create;
  try
    result := FindByPaketNr(aNummer,mDummy, aIsSorted);
  finally
    mDummy.Free;
  end;
end;

function TPaketExList.FindByPaketNr(aNummer: Integer; out aPaketEx: TPaketEx; aIsSorted: Boolean = false): Boolean;
var
  mPaket: TPaketEx;
  mLadisPaket : PaketType;
  mIndex : Integer;
  mSortByPaketNr: TSortByPaketNr;
  mFindList: TPaketExList;
begin
  result := false;
  aPaketEx := nil;
  FillChar(mLadisPaket, SizeOf(mLadisPaket),0);
  mLadisPaket.Nummer := aNummer;
  mPaket := TPaketEx.CreatePaket(mLadisPaket);
  mSortByPaketNr := TSortByPaketNr.Create;
  mFindList:= TPaketExList.Create;
  try
    if Find( mPaket,
             mFindList,
             mSortByPaketNr,
             aIsSorted)
     then begin
       result := true;
       aPaketEx := mFindList.First.Copy;
     end;//if
  finally
    mFindList.Free;
    mSortByPaketNr.Free;
    mPaket.Free;
  end;
end;

procedure TPaketExList.SortAnzahlAnalysenDescBesterPreis;
var
  mSorter: TSortAnzahlAnalysenDescBesterPreis;
begin
  mSorter := TSortAnzahlAnalysenDescBesterPreis.Create;
  try
    Sort(mSorter);
  finally
    mSorter.Free;
  end;
end;

procedure TPaketExList.SortByPaketKuerzel;
var
  mSorter: TSortByPaketKuerzel;
begin
  mSorter := TSortByPaketKuerzel.Create;
  try
    Sort(mSorter);
  finally
    mSorter.Free;
  end;
end;

procedure TPaketExList.SortByPaketNr;
var
  mSorter: TSortByPaketNr;
begin
  mSorter := TSortByPaketNr.Create;
  try
    Sort(mSorter);
  finally
    mSorter.Free;
  end;
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPaketExList.TSortAnzahlAnalysenDescBesterPreis ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketExList.TSortAnzahlAnalysenDescBesterPreis.Compare(const aPaket1, aPaket2: TPaketEx): Integer;
begin
  result := aPaket2.GetMaxAnzahlAnalysen - aPaket1.GetMaxAnzahlAnalysen;

  if(result = 0)
  then result := aPaket1.BesterKundenPreisAsInt - aPaket2.BesterKundenPreisAsInt;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketExList.TSortByPaketKuerzel ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketExList.TSortByPaketKuerzel.Compare(const aPaket1, aPaket2: TPaketEx): Integer;
begin
  result := CompareStr(Strip(aPaket1.LadisPaket.Kuerzel),Strip(aPaket2.LadisPaket.Kuerzel));
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketExList.TSortByPaketNr ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketExList.TSortByPaketNr.Compare(const aPaket1, aPaket2: TPaketEx): Integer;
begin
  result := aPaket1.LadisPaket.Nummer - aPaket2.LadisPaket.Nummer;
end;


{ TPaketEx.TKombinationsList.TSortByErsterAnalyse }

function TPaketEx.TKombinationsList.TSortByErsterAnalyse.Compare(const aKombination1, aKombination2: TKombination): Integer;
begin
  result := aKombination1.PaketAnalysenList.First - aKombination2.PaketAnalysenList.First;
end;

end.
