unit uParameterEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults,uBasisList;

type
  IParameter = interface(IInterface)
    function GetDeaktiviert: Byte; stdcall;
    function GetNummer: Integer; stdcall;
    function GetSatzNr: Integer; stdcall;
    function GetrwFlag: Byte; stdcall;
    function GetTextD: string; stdcall;
    function GetTextE: string; stdcall;
    procedure SetDeaktiviert(Value: Byte); stdcall;
    procedure SetNummer(Value: Integer); stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    procedure SetrwFlag(Value: Byte); stdcall;
    procedure SetTextD(const Value: string); stdcall;
    procedure SetTextE(const Value: string); stdcall;
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
  end;

  {{
  Diese Klasse wird - stand heute (18.12.2023) - lediglich als Hilfsklasse für die Suche beziehungsweise Sortierung verwendet.
  }
  TSuchPara = class(TInterfacedObject, IParameter)
  private
    fDeaktiviert: Byte;
    fNummer: Integer;
    frwFlag: Byte;
    fSatzNr: Integer;
    fTextE: string;
    fTextD: string;
  public
    function GetDeaktiviert: Byte; stdcall;
    function GetNummer: Integer; stdcall;
    function GetrwFlag: Byte; stdcall;
    function GetSatzNr: Integer; stdcall;
    function GetTextD: string; stdcall;
    function GetTextE: string; stdcall;
    procedure SetDeaktiviert(Value: Byte); stdcall;
    procedure SetNummer(Value: Integer); stdcall;
    procedure SetrwFlag(Value: Byte); stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    procedure SetTextD(const Value: string); stdcall;
    procedure SetTextE(const Value: string); stdcall;
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
  end;

  {{
  Hier sind die Basis-Sortier-Routinen und Basis-Extrahier-Routinen implementiert, die von den abgeleiteten Listen in der Regel benutzt werden.
  }
  TParaListe = class(TBasisList<IParameter>)
  public
    type
      TParaSortAktivStatus = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

      TParaSortNummer = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

      TParaSortTextD = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

      TSortByListNrSatzNr = class(TComparer<IParameter>)
      public
        function Compare(const aSuchPara1, aSuchPara2: IParameter): Integer; override;
      end;

      TParaSortHierarchie = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

      TParaSortSatzNr = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

    procedure SortByListNr;
    function FindAktive(aAktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindInaktive(aDeaktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindByFixListAndSatzNr(aListenNr, aSatzNr: Integer; aIsSorted: Boolean = false): IParameter;
    function ExractStatusListe(aSuchObject: IParameter; aStatusListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function ExractTextD_Liste(aSuchObject: IParameter; aExtractListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortNummer;
    procedure SortTextD;
    procedure SortHierarchie; virtual;
    procedure SortSatzNr;
    function FindSatzNr(aSatzNr: Integer; aSorted: Boolean = true): IParameter;
    function FindTextD(const aTextD: string; aSorted: Boolean = true): IParameter;
  end;


//  TParameterEx = class(TInterfacedObject)
//  private
//    fBezeichnungD: string;
//    fBezeichnungE: string;
//    fKundeBezeichnung: string;
//    fKundeNummer: Integer;
//    fKundeParaNr: Integer;
//    fMaxWertGelb: Extended;
//    fMaxWertGruen: Extended;
//    fMaxWertNB: Extended;
//    fMaxWertNN: Extended;
//  public
//    property BezeichnungD: string read fBezeichnungD write fBezeichnungD;
//    property BezeichnungE: string read fBezeichnungE write fBezeichnungE;
//    property KundeBezeichnung: string read fKundeBezeichnung write fKundeBezeichnung;
//    property KundeNummer: Integer read fKundeNummer write fKundeNummer;
//    property KundeParaNr: Integer read fKundeParaNr write fKundeParaNr;
//    property MaxWertGelb: Extended read fMaxWertGelb write fMaxWertGelb;
//    property MaxWertGruen: Extended read fMaxWertGruen write fMaxWertGruen;
//    property MaxWertNB: Extended read fMaxWertNB write fMaxWertNB;
//    property MaxWertNN: Extended read fMaxWertNN write fMaxWertNN;
//  end;
//
//  TParameterListe = class(TBasisList<TParameterEx>)
//  end;


implementation



{ TParaListe }

uses Sonstig;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TSuchPara ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TSuchPara.GetDeaktiviert: Byte;
begin
  result := fDeaktiviert;
end;

function TSuchPara.GetNummer: Integer;
begin
  result := fNummer;
end;

function TSuchPara.GetrwFlag: Byte;
begin
  result := frwFlag
end;

function TSuchPara.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TSuchPara.GetTextD: string;
begin
  result := fTextD;
end;

function TSuchPara.GetTextE: string;
begin
  result := fTextE;
end;

procedure TSuchPara.SetDeaktiviert(Value: Byte);
begin
  fDeaktiviert := Value;
end;

procedure TSuchPara.SetNummer(Value: Integer);
begin
  fNummer := Value;
end;

procedure TSuchPara.SetrwFlag(Value: Byte);
begin
  frwFlag := Value;
end;

procedure TSuchPara.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;

procedure TSuchPara.SetTextD(const Value: string);
begin
  fTextD := Value;
end;

procedure TSuchPara.SetTextE(const Value: string);
begin
  fTextE := Value;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.ExractStatusListe(aSuchObject: IParameter; aStatusListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mParaSortAktivStatus : TParaSortAktivStatus;
begin
  mParaSortAktivStatus := TParaSortAktivStatus.Create;
  try
    result := Find(aSuchObject,aStatusListe,mParaSortAktivStatus,aSorted,aStartIndex);
  finally
    mParaSortAktivStatus.Free;
  end;
end;

function TParaListe.ExractTextD_Liste(aSuchObject: IParameter; aExtractListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mParaSortTextD: TParaSortTextD;
begin
  mParaSortTextD := TParaSortTextD.Create();
  try
    result := Find(aSuchObject,aExtractListe,mParaSortTextD,aSorted,aStartIndex);
  finally
    mParaSortTextD.Free;
  end;
end;

function TParaListe.FindAktive(aAktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSuchPara: IParameter;
begin
  // Für die Suche nach aktiven Parametern muss die Eigenschaft Deaktiviert 0 sein
  // und das ist mit dem Erzeugen von mParaVarEx bereits getan.
  mSuchPara := TSuchPara.Create();
  try
    result := ExractStatusListe(mSuchPara,aAktivierte,aSorted,aStartIndex);
  finally
    mSuchPara := nil;
  end;
end;

function TParaListe.FindByFixListAndSatzNr(aListenNr, aSatzNr: Integer; aIsSorted: Boolean = false): IParameter;
var
  mSuchPara: IParameter;
  mIndex: Integer;
  mSuchListe: TParaListe;
  mSortByListNr: TSortByListNrSatzNr;
begin
  result := nil;
  mSuchPara := TSuchPara.Create();
  mSuchPara.Nummer := aListenNr;
  mSuchPara.SatzNr := aSatzNr;
  mSuchListe:= TParaListe.Create;
  mSortByListNr:= TSortByListNrSatzNr.Create;
  try
     Find(mSuchPara,mSuchListe, TComparer<IParameter>(mSortByListNr),aIsSorted,0);
     if(mSuchListe.count > 0)
     then result := mSuchListe.First();
  finally
    mSortByListNr.Free;
    mSuchListe.Free;
    mSuchPara := nil;
  end;
end;

function TParaListe.FindInaktive(aDeaktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mParaVarEx: IParameter;
begin
  mParaVarEx := TSuchPara.Create();
  try
    // Für die Suche nach aktiven Parametern muss die Eigenschaft Deaktiviert auf 1 gesetzt werden.
    mParaVarEx.Deaktiviert := 1;
    result := ExractStatusListe(mParaVarEx,aDeaktivierte,aSorted,aStartIndex);
  finally
    mParaVarEx := nil;
  end;
end;

function TParaListe.FindSatzNr(aSatzNr: Integer; aSorted: Boolean = true): IParameter;
var
  mSuchPara: IParameter;
  mParaSortSatzNr: TParaSortSatzNr;
  mExtractListe: TParaListe;
begin
  result := nil;
  mParaSortSatzNr:= TParaSortSatzNr.Create();
  mSuchPara:= TSuchPara.Create();
  mExtractListe:= TParaListe.Create();
  try
    mSuchPara.SatzNr:= aSatzNr;
    if Find(mSuchPara,mExtractListe,mParaSortSatzNr,aSorted,0)
    then result := mExtractListe.First();
  finally
    mSuchPara := nil;
    mParaSortSatzNr.Free;
    mExtractListe.Free;
  end;
end;

function TParaListe.FindTextD(const aTextD: string; aSorted: Boolean = true): IParameter;
var
  mSuchPara: IParameter;
  mParaSortTextD: TParaSortTextD;
  mExtractListe: TParaListe;
begin
  result := nil;
  mParaSortTextD := TParaSortTextD.Create();
  mSuchPara:= TSuchPara.Create();
  mExtractListe:= TParaListe.Create();
  try
    mSuchPara.TextD := aTextD;
    if Find(mSuchPara,mExtractListe,mParaSortTextD,aSorted,0)
    then result := mExtractListe.First();
  finally
    mSuchPara := nil;
    mParaSortTextD.Free;
    mExtractListe.Free;
  end;
end;

procedure TParaListe.SortByListNr;
var
  mSortByListNr: TSortByListNrSatzNr;
begin
  mSortByListNr:= TSortByListNrSatzNr.Create;
  try
    Sort(TComparer<IParameter>(mSortByListNr));
  finally
    mSortByListNr.Free;
  end;
end;

procedure TParaListe.SortHierarchie;
var
  mParaSortHierarchie : TParaSortHierarchie;
begin
  mParaSortHierarchie := TParaSortHierarchie.Create;
  try
    Sort(mParaSortHierarchie);
  finally
    mParaSortHierarchie.Free;
  end;
end;

procedure TParaListe.SortNummer;
var
  mParaSortNummer: TParaSortNummer;
begin
  mParaSortNummer:= TParaSortNummer.Create;
  try
    Sort(mParaSortNummer);
  finally
    mParaSortNummer.Free;
  end;
end;

procedure TParaListe.SortSatzNr;
var
  mParaSortSatzNr : TParaSortSatzNr;
begin
  mParaSortSatzNr:= TParaSortSatzNr.Create;
  try
    Sort(mParaSortSatzNr);
  finally
    mParaSortSatzNr.Free;
  end;
end;

procedure TParaListe.SortTextD;
var
  mParaSortTextD: TParaSortTextD;
begin
  mParaSortTextD:= TParaSortTextD.Create;
  try
    Sort(mParaSortTextD);
  finally
    mParaSortTextD.Free;
  end;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortAktivStatus ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortAktivStatus.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.Deaktiviert - aPara2.Deaktiviert;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortHierarchie ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortHierarchie.Compare(const aPara1, aPara2: IParameter): Integer;
var
  s1, s2: string;
begin
  s1 := Copy(NoUmlaute(Trim(aPara1.TextD))+Space(10),1,10)+Stri(aPara1.SatzNr);
  s2 := Copy(NoUmlaute(Trim(aPara2.TextD))+Space(10),1,10)+Stri(aPara2.SatzNr);
//  s1 := Copy(aPara1.TextD + Space(10),1,10)+Stri(aPara1.SatzNr);
//  s2 := Copy(aPara2.TextD + Space(10),1,10)+Stri(aPara2.SatzNr);
//  s1 := aPara1.TextD + Stri(aPara1.SatzNr);
//  s2 := aPara2.TextD + Stri(aPara2.SatzNr);
  result := CompareStr(s1,s2);
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortNummer ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortNummer.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.Nummer - aPara2.Nummer;
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortSatzNr ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortSatzNr.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.SatzNr - aPara2.SatzNr;
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortTextD *******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortTextD.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := CompareStr(Trim(aPara1.TextD),Trim(aPara2.TextD));
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TParaListe.TSortByListNrSatzNr ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TSortByListNrSatzNr.Compare(const aSuchPara1, aSuchPara2: IParameter): Integer;
begin
  result := aSuchPara1.Nummer - aSuchPara2.Nummer;
  if (result = 0)
  then result := aSuchPara1.SatzNr - aSuchPara2.SatzNr;
end;


end.
