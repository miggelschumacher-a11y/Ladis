unit uLafaktuTyp;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList, Typen;

type
  IFaktu = interface(IInterface)
    function GetSatzNr: Integer; stdcall;
    function LadeFaktuSatz(aSatzNr: Integer): Boolean; stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
  end;

  TFaktuTyp = class(TInterfacedObject, IFaktu)
  private
    fLadisLafaktuSatz: FaktuType;
    fSatzNr: Integer;
    function GetSatzNr: Integer; stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
  public
    function LadeFaktuSatz(aSatzNr: Integer): Boolean; stdcall;
    function LadeFaktuSatzPA(aPaNr: integer): Boolean; stdcall;
    property LadisLafaktuSatz: FaktuType read fLadisLafaktuSatz write fLadisLafaktuSatz;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
  end;

  TFaktusatzList = class(TBasisList<TFaktuTyp>)
  end;


implementation

uses
  NetzIO,Sonstig;

{
**************************************************************************************************************************************************************************************************************************************************** TFaktuTyp *****************************************************************************************************************************************************************************************************************************************************
}
function TFaktuTyp.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TFaktuTyp.LadeFaktuSatz(aSatzNr: Integer): Boolean;
begin
  FillChar(fLadisLafaktuSatz,SizeOf(fLadisLafaktuSatz),0);
  fSeek(fFaktu,aSatzNr);
  fRead(fFaktu,fLadisLafaktuSatz);
  result := (fLadisLafaktuSatz.PaNr > 0);
end;

function TFaktuTyp.LadeFaktuSatzPA(aPaNr: integer): Boolean;
begin
  result := LadeFaktuSatz(FaktuVz.ReadInt(aPaNr));
end;

procedure TFaktuTyp.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;



end.
