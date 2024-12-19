unit uFixPara;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Typen, uParameterEx,
  System.Generics.Collections, System.Generics.Defaults, uBasisList;

type
  IFixPara = interface(IParameter)
    function GetSatzNr: Integer; stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    function GetListNr: Integer; stdcall;
    procedure SetListNr(Value: Integer); stdcall;
    function GetInterneBezeichnung: string; stdcall;
    procedure SetInterneBezeichnung(const Value: string); stdcall;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property ListNr: Integer read GetListNr write SetListNr;
    property InterneBezeichnung: string read GetInterneBezeichnung write SetInterneBezeichnung;
  end;

  TFixPara = class(TInterfacedObject, IParameter, IFixPara)
  private
    fLadisParaFix: ParaFixType;
    fSatzNr: Integer;
    fNummer: Integer;
    fInterneBezeichnung: string;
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
    function GetDeaktiviert: Byte; stdcall;
    function GetNummer: Integer; stdcall;
    function GetrwFlag: Byte; stdcall;
    function GetTextD: string; stdcall;
    function GetTextE: string; stdcall;
    procedure SetDeaktiviert(Value: Byte); stdcall;
    procedure SetNummer(Value: Integer); stdcall;
    procedure SetrwFlag(Value: Byte); stdcall;
    procedure SetTextD(const Value: string); stdcall;
    procedure SetTextE(const Value: string); stdcall;
    function GetSatzNr: Integer; stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    function GetInterneBezeichnung: string; stdcall;
    function GetListNr: Integer; stdcall;
    procedure SetInterneBezeichnung(const Value: string); stdcall;
    procedure SetListNr(Value: Integer); stdcall;
    property LadisParaFix: ParaFixType read fLadisParaFix write fLadisParaFix;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
    property InterneBezeichnung: string read GetInterneBezeichnung write SetInterneBezeichnung;
    property ListNr: Integer read GetListNr write SetListNr;
  end;

  TFixParaList = class(TParaListe)
  private
    type
      TParaInterneBezeichnung = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

  public
    procedure SortHierarchie; override;
  end;

implementation

uses
  Sonstig, Calls;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TFixPara ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TFixPara.Create(aLadisParaFix: ParaFixType; aSatzNr: Integer = 0; aListNr: Integer = 0);
begin
  inherited Create;
  fLadisParaFix := aLadisParaFix;
  fSatzNr := aSatzNr;
  if(aListNr = 0)
  then fNummer := aLadisParaFix.Nummer
  else fNummer := aListNr;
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
      Calls.LoadParaFix(aPruefsatz.Messwert[aIndex].FixListItem,
        mParaFix, mFsp);
    finally
      mFsp.Free;
    end;

    result := (mParaFix.PBFlag > 0);
  end; // if
end;

function TFixPara.GetDeaktiviert: Byte;
begin
  result := LadisParaFix.deaktiviert;
end;

function TFixPara.GetInterneBezeichnung: string;
begin
  result := fInterneBezeichnung;
end;

function TFixPara.GetListNr: Integer;
begin
  result := fListNr;
end;

function TFixPara.GetNummer: Integer;
begin
  result := fNummer;
end;

function TFixPara.GetrwFlag: Byte;
begin
  result := LadisParaFix.rwFlag;
end;

function TFixPara.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TFixPara.GetTextD: string;
begin
  result := Trim(LadisParaFix.TextD);
end;

function TFixPara.GetTextE: string;
begin
  result := Trim(LadisParaFix.TextE);
end;

function TFixPara.LoadParaFix(aListenNr, aSatzNr: Integer): Boolean;
begin
  result := StaticLoadParaFix(aListenNr, aSatzNr, fLadisParaFix);
end;

procedure TFixPara.SaveParaFix;
var
  mFileStream: TFileStream;
begin
  Calls.OpenParaFix(self.Nummer, mFileStream);
  try
    Calls.SaveParaFix(SatzNr, fLadisParaFix, mFileStream);
  finally
    FreeAndNil(mFileStream);
  end;
end;

procedure TFixPara.SetDeaktiviert(Value: Byte);
begin
  fLadisParaFix.deaktiviert := Value;
end;

procedure TFixPara.SetInterneBezeichnung(const Value: string);
begin
  fInterneBezeichnung := Value;
end;

procedure TFixPara.SetListNr(Value: Integer);
begin
  fListNr := Value;
end;

procedure TFixPara.SetNummer(Value: Integer);
begin
  fLadisParaFix.Nummer := Value;
  fNummer := Value;
end;

procedure TFixPara.SetrwFlag(Value: Byte);
begin
  fLadisParaFix.rwFlag := Value;
end;

procedure TFixPara.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;

procedure TFixPara.SetTextD(const Value: string);
begin
  SetStr(Trim(Value),fLadisParaFix.TextD,SizeOf(fLadisParaFix.TextD));
end;

procedure TFixPara.SetTextE(const Value: string);
begin
  SetStr(Trim(Value),fLadisParaFix.TextE,SizeOf(fLadisParaFix.TextE));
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
  if FileExists(NormDirVz + 'DEFFP' + Stri(aListenNr) + '.DES') then
  begin
    Calls.OpenParaFix(aListenNr, result);
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TFixParaList *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TFixParaList.SortHierarchie;
var
  mParaInterneBezeichnung: TParaInterneBezeichnung;
begin
  mParaInterneBezeichnung:= TParaInterneBezeichnung.Create;
  try
    Sort(mParaInterneBezeichnung);
  finally
    mParaInterneBezeichnung.Free;
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TFixParaList.TParaInterneBezeichnung *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TFixParaList.TParaInterneBezeichnung.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := CompareStr(Trim(IFixPara(aPara1).InterneBezeichnung),Trim(IFixPara(aPara2).InterneBezeichnung));
end;


end.
