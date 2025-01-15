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
    function GetNameAsInt: Integer;
  public
    property Betrag: TBCD read fBetrag write fBetrag;
    property Name: string read fName write fName;
    property NameAsInt: Integer read GetNameAsInt;
  end;

  TKostenstellenList = class(TBasisList<TKostenstelle>)
  end;



implementation

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TKostenstelle *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TKostenstelle.GetNameAsInt: Integer;
var
  mWert: integer;
begin
  TryStrToInt(Name,mWert);
  result := mWert;
end;

end.
