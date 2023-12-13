unit uFixPara;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Typen,
  System.Generics.Collections, System.Generics.Defaults;

type
  TFixPara = class(TInterfacedObject)
  private
    fLadisParaFix: ParaFixType;
    fSatzNr: Integer;
    fListNr: Integer;
  public
    constructor Create(aLadisParaFix: ParaFixType; aSatzNr: Integer = 0; aListNr: Integer = 0);
    class function EvalFixParaAnalyse(aIndex: Integer; var aAnalyse: AnalyseType; aPruefsatz: PruefType): string;
    class function EvalFixParaAnalyseTeilAktiv(aIndex: Integer; const aAnalyse: AnalyseType): Boolean;
    class function EvalFixParaBezeichnung(aSprache: TSprache; aIndex: Integer; const aAnalyse: AnalyseType; aPruefsatz: PruefType): string;
    class function EvalFixParaPB(aIndex: Integer; const aAnalyse: AnalyseType; aPruefsatz: PruefType): Boolean;
    procedure SaveParaFix;
    class function StaticLoadParaFix(aListenNr, aSatzNr: Integer): TFixPara; overload;
    function LoadParaFix(aListenNr, aSatzNr: Integer): Boolean;
    class function StaticLoadParaFix(aListenNr, aSatzNr: Integer; out aLadisParaFix: ParaFixType): Boolean; overload;
    class function StaticOpenListFile(aListenNr: Integer): TFileStream;
    property LadisParaFix: ParaFixType read fLadisParaFix write fLadisParaFix;
    property ListNr: Integer read fListNr;
    property SatzNr: Integer read fSatzNr;
  end;

  TFixParaList = class(TObjectList<TFixPara>)
    function FindByFixListAndParaNr(aListenNr, aParaNr: Integer; aIsSorted: Boolean = false): TFixPara;
  end;

  type
    TSortByBez = class(TComparer<TFixPara>)
    public
      function Compare(const aFixPara1, aFixPara2: TFixPara): Integer; override;
    end;

    TSortByNummer = class(TComparer<TFixPara>)
    public
      function Compare(const aFixPara1, aFixPara2: TFixPara): Integer; override;
    end;

    TSortByListNr = class(TComparer<TFixPara>)
    public
      function Compare(const aFixPara1, aFixPara2: TFixPara): Integer; override;
    end;

    TSortAktiv = class(TComparer<TFixPara>)
    public
      function Compare(const aFixPara1, aFixPara2: TFixPara): Integer; override;
    end;

    TSortInaktiv = class(TComparer<TFixPara>)
    public
      function Compare(const aFixPara1, aFixPara2: TFixPara): Integer; override;
    end;

implementation

uses
  Sonstig, Calls;

{
  ***************************************************************************************************************************************************************************************************************************************************** TFixPara *****************************************************************************************************************************************************************************************************************************************************
}
{
***************************************************************************************************************************************************************************************************************************************************** TFixPara *****************************************************************************************************************************************************************************************************************************************************
}
constructor TFixPara.Create(aLadisParaFix: ParaFixType; aSatzNr: Integer = 0; aListNr: Integer = 0);
begin
  inherited Create;
  fLadisParaFix := aLadisParaFix;
  fSatzNr := aSatzNr;
  fListNr := aListNr;
end;

class function TFixPara.EvalFixParaAnalyse(aIndex: Integer; var aAnalyse: AnalyseType; aPruefsatz: PruefType): string;
var
  mFsp: TFileStream;
  mParaFix: ParaFixType;
begin
  if (aAnalyse.Teil[aIndex].FixListeNr > 0) and
    (aPruefsatz.Messwert[aIndex].FixListItem > 0) then
  begin
    try
      Calls.OpenParaFix(aAnalyse.Teil[aIndex].FixListeNr, mFsp);
      Calls.LoadParaFix(aPruefsatz.Messwert[aIndex].FixListItem,mParaFix, mFsp);
    finally
      mFsp.Free;
    end;

    if (mParaFix.PBFlag = 0) and (mParaFix.Methode > 0) then
    begin
      aAnalyse.Teil[aIndex].MinWertGruenV := mParaFix.Vorgaben.MinWertGruen;
      aAnalyse.Teil[aIndex].MaxWertGruenV := mParaFix.Vorgaben.MaxWertGruen;
      aAnalyse.Teil[aIndex].MinWertGelbV := mParaFix.Vorgaben.MinWertGelb;
      aAnalyse.Teil[aIndex].MaxWertGelbV := mParaFix.Vorgaben.MaxWertGelb;
      aAnalyse.Teil[aIndex].MaxWertNnV := mParaFix.Vorgaben.MaxWertNn;
      aAnalyse.Teil[aIndex].MaxWertNbV := mParaFix.Vorgaben.MaxWertNb;
      aAnalyse.Teil[aIndex].EinheitV := mParaFix.Vorgaben.Einheit;
      aAnalyse.Teil[aIndex].dpV := mParaFix.Vorgaben.dp;
      aAnalyse.Teil[aIndex].AltMethodeNr := mParaFix.AltMethodeNr;
      aAnalyse.Teil[aIndex].MethodeNr := mParaFix.Methode;
    end; // if
  end; // if
end;

class function TFixPara.EvalFixParaAnalyseTeilAktiv(aIndex: Integer; const aAnalyse: AnalyseType): Boolean;
begin
  result := (Pos('Z', Strip(aAnalyse.Teil[aIndex].Formel)) = 0);
end;

class function TFixPara.EvalFixParaBezeichnung(aSprache: TSprache; aIndex: Integer; const aAnalyse: AnalyseType; aPruefsatz: PruefType): string;
var
  mFsp: TFileStream;
  mParaFix: ParaFixType;
begin
  // Zunächst die Bezeichnung aus dem aAnalyse.Teil[aIndex] nehmen
  if (aSprache = TSprache.Englisch) then
    result := Strip(aAnalyse.Teil[aIndex].BezeichnungE)
  else
    result := Strip(aAnalyse.Teil[aIndex].BezeichnungD);

  // Gibt es für aAnalyse.Teil[aIndex] einen Fixlisten-Eintrag für PB?
  if TFixPara.EvalFixParaPB(aIndex, aAnalyse, aPruefsatz) then
  begin
    try
      Calls.OpenParaFix(aAnalyse.Teil[aIndex].FixListeNr, mFsp);
      Calls.LoadParaFix(aPruefsatz.Messwert[aIndex].FixListItem,
        mParaFix, mFsp);
    finally
      mFsp.Free;
    end;

    if (aSprache = TSprache.Englisch) then
      result := Strip(mParaFix.TextE)
    else
      result := Strip(mParaFix.TextD);
  end; // if
end;

class function TFixPara.EvalFixParaPB(aIndex: Integer; const aAnalyse: AnalyseType; aPruefsatz: PruefType): Boolean;
var
  mFsp: TFileStream;
  mParaFix: ParaFixType;
begin
  result := false;
  // Prüfen, ob für aAnalyse.Teil[aIndex] ein Fixlisten-eintrag existiert
  if (aAnalyse.Teil[aIndex].FixListeNr > 0) and
    (aPruefsatz.Messwert[aIndex].FixListItem > 0) then
  begin
    try
      Calls.OpenParaFix(aAnalyse.Teil[aIndex].FixListeNr, mFsp);
      Calls.LoadParaFix(aPruefsatz.Messwert[aIndex].FixListItem, mParaFix, mFsp);
    finally
      mFsp.Free;
    end;

    result := (mParaFix.PBFlag > 0);
  end; // if
end;

function TFixPara.LoadParaFix(aListenNr, aSatzNr: Integer): Boolean;
begin
  result := StaticLoadParaFix(aListenNr, aSatzNr, fLadisParaFix);
end;

procedure TFixPara.SaveParaFix;
var
  mFileStream: TFileStream;
begin
  Calls.OpenParaFix(self.ListNr, mFileStream);
  try
    Calls.SaveParaFix(SatzNr, fLadisParaFix, mFilestream);
  finally
    FreeAndNil(mFileStream);
  end;
end;

class function TFixPara.StaticLoadParaFix(aListenNr, aSatzNr: Integer): TFixPara;
var
  mLadisFixPara: ParaFixType;
begin
  result := nil;
  if TFixPara.StaticLoadParaFix(aListenNr, aSatzNr, mLadisFixPara) then
  begin
    result := TFixPara.Create(mLadisFixPara, aSatzNr, aListenNr);
  end;
end;

class function TFixPara.StaticLoadParaFix(aListenNr, aSatzNr: Integer; out aLadisParaFix: ParaFixType): Boolean;
var
  mFileStream: TFileStream;
begin
  result := false;
  FillChar(aLadisParaFix, SizeOf(aLadisParaFix), 0);
  mFileStream := TFixPara.StaticOpenListFile(aListenNr);
  try
    if Assigned(mFileStream) then
      result := Calls.LoadParaFix(aSatzNr, aLadisParaFix, mFileStream);
  finally
    FreeAndNil(mFileStream);
  end;
end;

class function TFixPara.StaticOpenListFile(aListenNr: Integer): TFileStream;
begin
  result := nil;
  if FileExists(NormDirVz + 'DEFFP' + Stri(aListenNr) + '.DES') then begin
    Calls.OpenParaFix(aListenNr, result);
  end;
end;

{
*************************************************************************************************************************************************************************************************************************************************** TFixParaList ***************************************************************************************************************************************************************************************************************************************************
}
function TFixParaList.FindByFixListAndParaNr(aListenNr, aParaNr: Integer; aIsSorted: Boolean = false): TFixPara;
var
  mSuchFixPara: TFixPara;
  mLadisParaFix: ParaFixType;
  mIndex: Integer;
begin
  result := nil;
  FillChar(mLadisParaFix, SizeOf(mLadisParaFix), 0);
  mLadisParaFix.Nummer := aParaNr;
  mSuchFixPara := TFixPara.Create(mLadisParaFix, aParaNr, aListenNr);
  try
    if not aIsSorted then
      Sort(TSortByListNr.Create);

    if BinarySearch(mSuchFixPara, mIndex, TSortByListNr.Create) then
    begin
      result := Items[mIndex];
    end;
  finally
    mSuchFixPara.Free;
  end;
end;

function TSortByBez.Compare(const aFixPara1, aFixPara2: TFixPara): Integer;
begin
  result := CompareStr(Strip(aFixPara1.fLadisParaFix.TextD),
    Strip(aFixPara2.fLadisParaFix.TextD));
end;

{
************************************************************************************************************************************************************************************************************************************************** TSortByListNr ***************************************************************************************************************************************************************************************************************************************************
}
function TSortByListNr.Compare(const aFixPara1, aFixPara2: TFixPara): Integer;
begin
  result := aFixPara1.fListNr - aFixPara2.fListNr;
  if (result = 0) then
    result := aFixPara1.fSatzNr - aFixPara2.fSatzNr;
end;

{
************************************************************************************************************************************************************************************************************************************************** TSortByNummer ***************************************************************************************************************************************************************************************************************************************************
}
function TSortByNummer.Compare(const aFixPara1, aFixPara2: TFixPara): Integer;
begin
  result := aFixPara1.fLadisParaFix.Nummer - aFixPara2.fLadisParaFix.Nummer;
end;

{ TSortAktiv }

function TSortAktiv.Compare(const aFixPara1, aFixPara2: TFixPara): Integer;
begin
  result := aFixPara1.fLadisParaFix.deaktiviert - aFixPara2.fLadisParaFix.deaktiviert;
end;

{ TSortInaktiv }

function TSortInaktiv.Compare(const aFixPara1, aFixPara2: TFixPara): Integer;
begin
  result := aFixPara2.fLadisParaFix.deaktiviert - aFixPara1.fLadisParaFix.deaktiviert;
end;

end.
