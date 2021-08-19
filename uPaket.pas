unit uPaket;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults;

type
  TPaket = class(TObject)
  private
    fLadisPaket: PaketType;
    fSatzNr: Integer;
  public
    constructor Create(aLadisPaket: PaketType; aSatzNr: Integer = 0);
    function LoadPaket(aPaketNr: Integer): Boolean;
    function PaketExists(aPaketNr: Integer): Boolean; overload;
    procedure SavePaket;
    property LadisPaket: PaketType read fLadisPaket write fLadisPaket;
    property SatzNr: Integer read fSatzNr;
  end;

  TPaketList = class(TObjectList<TPaket>)
  public
    type
      TSortByPaketKuerzel = class(TComparer<TPaket>)
      public
        function Compare(const aPaket1, aPaket2: TPaket): Integer; override;
      end;

      TSortByPaketNr = class(TComparer<TPaket>)
      public
        function Compare(const aPaket1, aPaket2: TPaket): Integer; override;
      end;

    function FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): TPaket;
    procedure SortByPaketKuerzel;
  end;

implementation

uses
  Calls, Sonstig;

{
****************************************************************************************************************************************************************************************************************************************************** TPaket ******************************************************************************************************************************************************************************************************************************************************
}
constructor TPaket.Create(aLadisPaket: PaketType; aSatzNr: Integer = 0);
begin
  inherited Create;
  fLadisPaket := aLadisPaket;
  fSatzNr := aSatzNr;
end;

function TPaket.LoadPaket(aPaketNr: Integer): Boolean;
begin
  result := false;
  if not PaketExists(aPaketNr) then
    exit;

  Calls.LoadPaket(fSatzNr,fLadisPaket);
  result := (fLadisPaket.Nummer > 0);
end;

function TPaket.PaketExists(aPaketNr: Integer): Boolean;
var
  mAnalyseNr : integer;
begin
  PaketVz.SetQuickFlag(true);
  fSatzNr := PaketVz.ReadInt(aPaketNr);
  PaketVz.SetQuickFlag(false);
  result := (fSatzNr > 0);
end;

procedure TPaket.SavePaket;
begin
  Calls.SavePaket(fSatzNr, fLadisPaket);
end;

{
**************************************************************************************************************************************************************************************************************************************************** TPaketList ****************************************************************************************************************************************************************************************************************************************************
}
function TPaketList.FindByPaketNr(aNummer: Integer; aIsSorted: Boolean = false): TPaket;
var
  mPaket: TPaket;
  mLadisPaket : PaketType;
  mIndex : Integer;
begin
  result := nil;
  FillChar(mLadisPaket, SizeOf(mLadisPaket),0);
  mLadisPaket.Nummer := aNummer;
  mPaket := TPaket.Create(mLadisPaket);

  if not aIsSorted then
    Sort(TSortByPaketNr.Create);

  try
    if BinarySearch(mPaket, mIndex, TSortByPaketNr.Create) then
    begin
      result := Items[mIndex];
    end;
  finally
    mPaket.Free;
  end;
end;

procedure TPaketList.SortByPaketKuerzel;
begin
  Sort(TSortByPaketKuerzel.Create);
end;

{
****************************************************************************************************************************************************************************************************************************************** TPaketList.TSortByPaketKuerzel ******************************************************************************************************************************************************************************************************************************************
}
function TPaketList.TSortByPaketKuerzel.Compare(const aPaket1, aPaket2: TPaket): Integer;
begin
  result := CompareStr(Strip(aPaket1.LadisPaket.Kuerzel),Strip(aPaket2.LadisPaket.Kuerzel));
end;

{
******************************************************************************************************************************************************************************************************************************************** TPaketList.TSortByPaketNr *********************************************************************************************************************************************************************************************************************************************
}
function TPaketList.TSortByPaketNr.Compare(const aPaket1, aPaket2: TPaket): Integer;
begin
  result := aPaket1.LadisPaket.Nummer - aPaket2.LadisPaket.Nummer;
end;



end.
