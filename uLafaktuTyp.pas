unit uLafaktuTyp;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList, Typen;

type
  IFaktu = interface(IInterface)
    function GetSatzNr: Integer; stdcall;
    procedure LadeFaktuSatz(aSatzNr: Integer); stdcall;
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
    procedure LadeFaktuSatz(aSatzNr: Integer); stdcall;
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

procedure TFaktuTyp.LadeFaktuSatz(aSatzNr: Integer);
begin
  fSeek(fFaktu,aSatzNr);
  fRead(fFaktu,fLadisLafaktuSatz);
end;

procedure TFaktuTyp.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;



end.
