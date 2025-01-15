unit uKostenstelle;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uBasisList, Data.FmtBCD;

type
  TKostenstelle = class(TInterfacedObject)
  private
    fBetrag: TBCD;
    fName: string;
  public
    property Betrag: TBCD read fBetrag write fBetrag;
    property Name: string read fName write fName;
  end;

  TKostenstellenList = class(TBasisList<TKostenstelle>)
  end;



implementation

end.
