unit uPaket;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults, uBasisList;

type
  TPaketEx = class(TInterfacedObject)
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

          TSortByFirstAnalyse = class(TComparer<TKombination>)
          public
            function Compare(const aKombination1, aKombination2: TKombination): Integer; override;
          end;

      public
        procedure SortByFirstAnalyse;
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
    function CopyKombination(aIndex: integer): TPaketEx.TKombination;
    function FindAnalyseInPaketAnalysenListe(aAnalyseNr: integer; aPaketAnalysenListe: TList<Integer>): Boolean;
    function FindKombination(aSuchKombination: TKombination): Boolean;
    function LoadPaket(aPaketNr: Integer): Boolean;
    function PaketExists(aPaketNr: Integer): Boolean; overload;
    procedure SavePaket;
    procedure ErmittleKombinationen;
    procedure ErmittleKombinationenFuerEineAnalyse(aColumn: Integer; aAnalysen: Array of Integer);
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
    /// Sucht nach dem Paket mit der Nummer = aNummer, und gibt, falls es gefunden wird, eine Kopie zurück.
    /// Achtung: der Speicher für diese Kopie muss vom Aufrufer freigegeben werden.
    function FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): TPaketEx;
    /// <summary>
    /// Sucht nach dem Paket mit der Nummer = aNummer, und gibt, falls es gefunden wird, true zurück.
    /// </summary>
    function PaketExists(aNummer: integer; aIsSorted: Boolean = false): Boolean;
    procedure SortByPaketKuerzel;
    procedure SortByPaketNr;
    procedure SortAnzahlAnalysenDescBesterPreis;
    procedure AddPaket(aLadisPaket: PaketType);
  end;

implementation

uses
  Calls, Sonstig, Math, uException;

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
  mZeile: Integer;
  mAnalysen: Tstringlist;
  mAnalysenArr: Array of Integer;
  I,j: Integer;
  s: string;
  mKombination: TKombination;
begin
  try
    SetLength(mAnalysenArr,fLastValidMatrixColumn);
    for I := 0 to fLastValidMatrixColumn-1
    do mAnalysenArr[i] := 0;

    for mZeile := 1 to fLastValidMatrixRow do
    begin
       if(LadisPaket.AnalyseArr15[1].e[mZeile] > 0)
       then begin
         mAnalysenArr[0] := LadisPaket.AnalyseArr15[1].e[mZeile];

         if(fLastValidMatrixColumn > 1)
         then ErmittleKombinationenFuerEineAnalyse(2, mAnalysenArr)
         else begin
           mKombination:= TKombination.create;
           for I := 0 to fLastValidMatrixColumn-1
           do mKombination.AddAnalyseNr(mAnalysenArr[i]);

           if not FindKombination(mKombination)
           then KombinationsList.add(mKombination)
           else mKombination.Free;
         end;
       end;
    end;//for
  except
    on E:Exception
    do raise ELadisException.Create('TPaketEx.ErmittleKombinationen -> ' + E.Message);
  end;


//  KombinationsList.SortByFirstAnalyse;
//  if((LadisPaket.Nummer = 10101)or(LadisPaket.Nummer = 10118))
//  if(LadisPaket.Nummer = 10125)
//  then begin
//    mAnalysen:= Tstringlist.Create;
//    try
//      for I := 0 to KombinationsList.Count-1 do
//      begin
//        s := '';
//
//        for j := 0 to KombinationsList[i].PaketAnalysenList.Count-1
//        do s := s + ';' + IntToStr(KombinationsList[i].PaketAnalysenList[j]);
//
//        mAnalysen.Add(s);
//      end;
//
//      mAnalysen.SaveToFile(NormDirVz + 'P-Kombi-'+ IntToStr(LadisPaket.Nummer)+ '.csv');
//    finally
//      mAnalysen.Free;
//    end;
//  end;//if
end;

procedure TPaketEx.ErmittleKombinationenFuerEineAnalyse(aColumn: Integer; aAnalysen: Array of Integer);
var
  mZeile: Integer;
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
      if(aAnalysen[i] > 0)
      then result := result + 1;
    end;
  end;
  //---------
begin
  for mZeile := 1 to fLastValidMatrixRow do
  begin
    if(LadisPaket.AnalyseArr15[aColumn].e[mZeile] <= 0)
    then begin
      if(aColumn >= fLastValidMatrixColumn)
      then exit;

      ErmittleKombinationenFuerEineAnalyse(aColumn + 1, aAnalysen);
      exit;
    end;

    aAnalysen[aColumn-1] := LadisPaket.AnalyseArr15[aColumn].e[mZeile];

    if(AnzAnalysen = fLastValidMatrixColumn)
    then begin
      mKombination:= TKombination.create;
      for I := 0 to fLastValidMatrixColumn-1
      do mKombination.AddAnalyseNr(aAnalysen[i]);

      if not FindKombination(mKombination)
      then KombinationsList.add(mKombination)
      else mKombination.Free;
    end;//if

    if(aColumn < fLastValidMatrixColumn)
    then ErmittleKombinationenFuerEineAnalyse(aColumn + 1, aAnalysen);
  end;//for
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

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx.TKombinationsList ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPaketEx.TKombinationsList.SortByFirstAnalyse;
var
  mSortByErsterAnalyse: TPaketEx.TKombinationsList.TSortByFirstAnalyse;
begin
  mSortByErsterAnalyse := TPaketEx.TKombinationsList.TSortByFirstAnalyse.create;
  try
    Sort(mSortByErsterAnalyse);
  finally
    mSortByErsterAnalyse.Free;
  end;
end;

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
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx.TKombinationsList.TSortByFirstAnalyse ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketEx.TKombinationsList.TSortByFirstAnalyse.Compare(const aKombination1, aKombination2: TKombination): Integer;
begin
  result := aKombination1.PaketAnalysenList.First - aKombination2.PaketAnalysenList.First;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPaketExList *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPaketExList.AddPaket(aLadisPaket: PaketType);
var
  mPaket: TPaketEx;
begin
  if (aLadisPaket.Nummer <= 0)
  then exit;

  mPaket:= TPaketEx.CreatePaket(aLadisPaket);
  Add(mPaket);
  mPaket.ErmittleKombinationen;
end;

/// Sucht nach dem Paket mit der Nummer = aNummer, und gibt, falls es gefunden wird, eine Kopie zurück.
/// Achtung: der Speicher für diese Kopie muss vom Aufrufer freigegeben werden.
function TPaketExList.FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): TPaketEx;
var
  mPaket: TPaketEx;
  mLadisPaket : PaketType;
  mIndex : Integer;
  mSortByPaketNr: TSortByPaketNr;
  mFindList: TPaketExList;
begin
  result := nil;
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
     then result := mFindList.First.Copy;
  finally
    mFindList.Free;
    mSortByPaketNr.Free;
    mPaket.Free;
  end;
end;

/// <summary>
/// Sucht nach dem Paket mit der Nummer = aNummer, und gibt, falls es gefunden wird, true zurück.
/// </summary>
function TPaketExList.PaketExists(aNummer: integer; aIsSorted: Boolean = false): Boolean;
var
  mPaket: TPaketEx;
begin
  mPaket := FindByPaketNr(aNummer,aIsSorted);
  if(Assigned(mPaket))
  then begin
    result := true;
    FreeAndNil(mPaket);
  end
  else result := false;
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

end.
