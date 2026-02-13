unit uPaket;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults, uBasisList;

type
  TPaketEx = class(TInterfacedObject)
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
      public
        procedure SortiereAnzahlAnalysen;
      end;

      function GetMaxAnzahlAnalysen:integer;
  public
    fLadisPaket: PaketType;
    fSatzNr: Integer;
    fKombinationsList: TPaketEx.TKombinationsList;
    fBesterKundenPreisAsInt: Integer;
    constructor CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0); overload;
    destructor Destroy; override;
    function Copy: TPaketEx; virtual;
    function CopyKombination(aIndex: integer): TKombination;
    {{
    Prüft, ob eine Analyse in der Paket-Analysen-Liste, die im Parameter übergeben wird, vorhanden ist.
    }
    function FindAnalyseInPaketAnalysenListe(aAnalyseNr: integer; aPaketAnalysenListe: TList<Integer>): Boolean;
    function FindKombination(aSuchKombination: TKombination): Boolean;
    function LoadPaket(aPaketNr: Integer): Boolean;
    function PaketExists(aPaketNr: Integer): Boolean; overload;
    procedure SavePaket;
    property LadisPaket: PaketType read fLadisPaket write fLadisPaket;
    property SatzNr: Integer read fSatzNr;
    property KombinationsList: TPaketEx.TKombinationsList read fKombinationsList write fKombinationsList;
    property BesterKundenPreisAsInt: Integer read fBesterKundenPreisAsInt write fBesterKundenPreisAsInt;
    property MaxAnzahlAnalysen: Integer read GetMaxAnzahlAnalysen;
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
  Calls, Sonstig;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPaketEx ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPaketEx.CopyKombination(aIndex: integer): TKombination;
var
  I: Integer;
begin
  result := TKombination.create;
  for I := 0 to fKombinationsList[aIndex].PaketAnalysenList.Count - 1
  do result.AddAnalyseNr(fKombinationsList[aIndex].PaketAnalysenList[i]);
end;

constructor TPaketEx.CreatePaket(aLadisPaket: PaketType; aSatzNr: Integer = 0);
begin
  inherited Create;
  fLadisPaket := aLadisPaket;
  fSatzNr := aSatzNr;
  fKombinationsList := TKombinationsList.Create();
end;

destructor TPaketEx.Destroy;
begin
  FreeAndNil(fKombinationsList);
  inherited Destroy;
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

function TPaketEx.GetMaxAnzahlAnalysen: integer;
var
  I: Integer;
begin
  result := 0;
  for I := 0 to self.KombinationsList.Count-1
  do result := Max(result,KombinationsList[i].AnzahlAnalysen);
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

function TPaketEx.TKombination.GetAnzahlAnalysen: Integer;
begin
  result := fPaketAnalysenList.Count;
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
  mKombination: TPaketEx.TKombination;
  mAnalyseNr,
  mAnalysenSpalte: Integer;
  mZeile: Integer;
  k: Integer;
  mAnzKombinationsList: integer;
begin
  if (aLadisPaket.Nummer <= 0)
  then exit;

  mPaket:= TPaketEx.CreatePaket(aLadisPaket);
  // In der ersten Zeile muessen gültige Analysen-Nr. sein.
  // Damit ist auch die erste Analysen-Kombination gefunden.
  for mAnalysenSpalte := 1 to Length(aLadisPaket.AnalyseArr15[mAnalysenSpalte].e) do
  begin
    mAnalyseNr := aLadisPaket.AnalyseArr15[mAnalysenSpalte].e[1];
    if(mAnalyseNr <= 0)
    then break;

    if(mAnalysenSpalte = 1)
    then begin
      mKombination:= TPaketEx.TKombination.create;
      mPaket.KombinationsList.Add(mKombination);
    end;//if

    mKombination.PaketAnalysenList.Add(mAnalyseNr);
  end;//for

  mKombination.PaketAnalysenList.Capacity := mKombination.PaketAnalysenList.Count;
  mPaket.KombinationsList.Capacity := mPaket.KombinationsList.Count;

  if (mPaket.KombinationsList.Count <= 0)
  then exit;

  // Weitere Analysen-Kombination suchen
  // Die erste Analysen Kombination ist maßgeblich.
  // Alle weiteren Kombination können nicht mehr Analysen haben als die Erste.
  for mAnalysenSpalte := 0 to mKombination.PaketAnalysenList.Count-1 do
  begin
    // Die erste Analysen Kombination ist erledigt.
    // Daher mit der zweiten starten
    for mZeile := 2 to Length(aLadisPaket.AnalyseArr15[mAnalysenSpalte + 1].e) do
    begin
      mAnalyseNr := aLadisPaket.AnalyseArr15[mAnalysenSpalte + 1].e[mZeile];
      if(mAnalyseNr <= 0)
      then break;
      // Eine weitere Analyse wurde gefunden.
      // Alle bisher vorhandenen Kombinationen kopieren und die gefundene Analyse an den entsprechenden Element-Index eintragen.
      mAnzKombinationsList := mPaket.KombinationsList.Count;
      for k := 0 to mAnzKombinationsList-1 do
      begin
        mKombination:= mPaket.CopyKombination(k);
        // Die gefundene Analyse an den entsprechenden Element-Index eintragen.
        mKombination.PaketAnalysenList[mAnalysenSpalte] := mAnalyseNr;
        mKombination.PaketAnalysenList.Capacity := mKombination.PaketAnalysenList.Count;
        // Jede Analysen-Kombination nur einmal in die Liste aufnehmen
        if mPaket.FindKombination(mKombination)
        then mKombination.Free
        else mPaket.KombinationsList.Add(mKombination);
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
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPaketExList.TSortBesterKundenPreis **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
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


{ TPaketExList.TSortBesterKundenPreis }

end.
