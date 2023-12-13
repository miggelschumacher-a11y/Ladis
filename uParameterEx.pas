unit uParameterEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults,uBasisList;

type
  IParameter = interface(IInterface)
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
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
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

    function FindAktivStatus(aSuchObject: IParameter; aFindListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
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

{
**************************************************************************************************************************************************************************************************************************************************** TParaListe ****************************************************************************************************************************************************************************************************************************************************
}
function TParaListe.FindAktivStatus(aSuchObject: IParameter; aFindListe: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mParaSortAktivStatus : TParaSortAktivStatus;
begin
  mParaSortAktivStatus := TParaSortAktivStatus.Create;
  try
    result := Find(aSuchObject,aFindListe,mParaSortAktivStatus,aSorted,aStartIndex);
  finally
    mParaSortAktivStatus.Free;
  end;
end;

{
***************************************************************************************************************************************************************************************************************************************** TParaListe.TParaSortDeaktiviert ******************************************************************************************************************************************************************************************************************************************
}
function TParaListe.TParaSortAktivStatus.Compare(const aPara1, aPara2: IParameter): Integer;
begin
  result := aPara1.Deaktiviert - aPara2.Deaktiviert;
end;

{ TParaListe.TParaSortDeaktiviert }

end.
