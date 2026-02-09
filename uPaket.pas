unit uPaket;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults, uBasisList;

type
  TPaketEx = class(TInterfacedObject)
  private
    fLadisPaket: PaketType;
    fSatzNr: Integer;
  public
    constructor CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0); overload;
    function Copy: TPaketEx; virtual;
    function LoadPaket(aPaketNr: Integer): Boolean;
    function PaketExists(aPaketNr: Integer): Boolean; overload;
    procedure SavePaket;
    property LadisPaket: PaketType read fLadisPaket write fLadisPaket;
    property SatzNr: Integer read fSatzNr;
  end;

  TPaketExList<TAnyObject> = class(TBasisList<TPaketEx>)
  public
    type
      TSortByPaketKuerzel = class(TComparer<TPaketEx>)
      public
        function Compare(const aPaket1, aPaket2: TPaketEx): Integer; override;
      end;

      TSortByPaketNr = class(TComparer<TPaketEx>)
      public
        function Compare(const aPaket1, aPaket2: TPaketEx): Integer; override;
      end;

    function FindByPaketNr(aNummer: Integer; out aPaketEx: TPaketEx; aIsSorted: Boolean = false): Boolean; overload;
    function FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): Boolean; overload;
    procedure SortByPaketKuerzel;
    procedure SortByPaketNr;
    procedure AddPaket(aPaket: TPaketEx); virtual;
  end;

implementation

uses
  Calls, Sonstig;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPaketEx.CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0);
begin
  inherited Create;
  fLadisPaket := aLadisPaket;
  fSatzNr := aSatzNr;
end;

function TPaketEx.Copy: TPaketEx;
begin
  result := TPaketEx.CreatePaket(fLadisPaket,fSatzNr);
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

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPaketExList *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPaketExList<TAnyObject>.AddPaket(aPaket: TPaketEx);
begin
  Add(aPaket);
end;

function TPaketExList<TAnyObject>.FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): Boolean;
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

function TPaketExList<TAnyObject>.FindByPaketNr(aNummer: Integer; out aPaketEx: TPaketEx; aIsSorted: Boolean = false): Boolean;
var
  mPaket: TPaketEx;
  mLadisPaket : PaketType;
  mIndex : Integer;
  mSortByPaketNr: TSortByPaketNr;
  mFindList: TPaketExList<TAnyObject>;
begin
  result := false;
  aPaketEx := nil;
  FillChar(mLadisPaket, SizeOf(mLadisPaket),0);
  mLadisPaket.Nummer := aNummer;
  mPaket := TPaketEx.CreatePaket(mLadisPaket);
  mSortByPaketNr := TSortByPaketNr.Create;
  mFindList:= TPaketExList<TAnyObject>.Create;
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

procedure TPaketExList<TAnyObject>.SortByPaketKuerzel;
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

procedure TPaketExList<TAnyObject>.SortByPaketNr;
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
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketExList.TSortByPaketKuerzel ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketExList<TAnyObject>.TSortByPaketKuerzel.Compare(const aPaket1, aPaket2: TPaketEx): Integer;
begin
  result := CompareStr(Strip(aPaket1.LadisPaket.Kuerzel),Strip(aPaket2.LadisPaket.Kuerzel));
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketExList.TSortByPaketNr ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketExList<TAnyObject>.TSortByPaketNr.Compare(const aPaket1, aPaket2: TPaketEx): Integer;
begin
  result := aPaket1.LadisPaket.Nummer - aPaket2.LadisPaket.Nummer;
end;

end.
