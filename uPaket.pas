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
    fLadisPaket: PaketType;
    fSatzNr: Integer;
    fBesterKundenPreisAsInt: Integer;
    constructor CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0); overload;
    destructor Destroy; override;
    function Copy: TPaketEx; virtual;
    function FindAnalyseInPaketAnalysenListe(aAnalyseNr: integer; aPaketAnalysenListe: TList<Integer>): Boolean;
    function LoadPaket(aPaketNr: Integer): Boolean;
    function PaketExists(aPaketNr: Integer): Boolean; overload;
    procedure SavePaket;
    property LadisPaket: PaketType read fLadisPaket write SetLadisPaket;
    property SatzNr: Integer read fSatzNr;
    property BesterKundenPreisAsInt: Integer read fBesterKundenPreisAsInt write fBesterKundenPreisAsInt;
    property LastValidMatrixColumn: Integer read fLastValidMatrixColumn;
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
    function FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): TPaketEx;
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
end;

destructor TPaketEx.Destroy;
begin
  inherited Destroy;
end;

function TPaketEx.Copy: TPaketEx;
begin
  result := TPaketEx.CreatePaket(fLadisPaket,fSatzNr);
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

procedure TPaketExList.AddPaket(aLadisPaket: PaketType);
var
  mPaket: TPaketEx;
begin
  if (aLadisPaket.Nummer <= 0)
  then exit;

  mPaket:= TPaketEx.CreatePaket(aLadisPaket);
  Add(mPaket);
end;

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
  result := aPaket2.LastValidMatrixColumn - aPaket1.LastValidMatrixColumn;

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
