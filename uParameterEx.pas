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

      TParaSortHierarchie = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

      TParaSortSatzNr = class(TComparer<IParameter>)
        function Compare(const aPara1, aPara2: IParameter): Integer; override;
      end;

    function FindTextD(aSuchObject: IParameter; aSorted: Boolean = false): IParameter; overload;
    function ExractStatusListe(aSuchObject: IParameter; aStatusListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function ExractTextD_Liste(aSuchObject: IParameter; aExtractListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortNummer;
    procedure SortTextD;
    procedure SortHierarchie;
    procedure SortSatzNr;
    function FindTextD(const aSuchParameter: IParameter; aExtractListe: TParaListe; aSorted: Boolean = false): IParameter; overload;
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
**************************************************************************************************************************************************************************************************************************************************** TParaListe ****************************************************************************************************************************************************************************************************************************************************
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

function TParaListe.FindTextD(aSuchObject: IParameter; aSorted: Boolean = false): IParameter;
begin
  // Call overloaded Method
  result := FindTextD(aSuchObject,self,aSorted);
end;

function TParaListe.FindTextD(const aSuchParameter: IParameter; aExtractListe: TParaListe; aSorted: Boolean = false): IParameter;
var
  mParaSortTextD: TParaSortTextD;
begin
  result := nil;
  mParaSortTextD := TParaSortTextD.Create();
  try
    if Find(aSuchParameter,aExtractListe,mParaSortTextD,aSorted,0)
    then result := aExtractListe.First();
  finally
    mParaSortTextD.Free;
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
***************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortAktivStatus ******************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortAktivStatus.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.Deaktiviert - aPara2.Deaktiviert;
end;

{
****************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortHierarchie ******************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortHierarchie.Compare(const aPara1, aPara2: IParameter): Integer;
var
  s1, s2: string;
begin
  s1 := Copy(NoUmlaute(aPara1.TextD)+Space(10),1,10)+Stri(aPara1.SatzNr);
  s2 := Copy(NoUmlaute(aPara2.TextD)+Space(10),1,10)+Stri(aPara2.SatzNr);
//  s1 := Copy(aPara1.TextD + Space(10),1,10)+Stri(aPara1.SatzNr);
//  s2 := Copy(aPara2.TextD + Space(10),1,10)+Stri(aPara2.SatzNr);
//  s1 := aPara1.TextD + Stri(aPara1.SatzNr);
//  s2 := aPara2.TextD + Stri(aPara2.SatzNr);
  result := CompareStr(s1,s2);
end;

{
******************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortNummer ********************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortNummer.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.Nummer - aPara2.Nummer;
end;

{
******************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortSatzNr ********************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortSatzNr.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.SatzNr - aPara2.SatzNr;
end;

{
******************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortTextD *********************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortTextD.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := CompareStr(aPara1.TextD,aPara2.TextD);
end;


end.
