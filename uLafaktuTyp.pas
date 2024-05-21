unit uLafaktuTyp;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList, Typen;

type
  IFaktu = interface(IInterface)
  end;

  TFaktuTyp = class(TInterfacedObject, IFaktu)
  private
    fLadisLafaktuSatz: FaktuType;
  public
    property LadisLafaktuSatz: FaktuType read fLadisLafaktuSatz write fLadisLafaktuSatz;
  end;

  TFaktusatzList = class(TBasisList<TFaktuTyp>)
  end;


implementation



end.
