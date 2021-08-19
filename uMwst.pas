unit uMwst;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB,
  SyncObjs, uStringlistEx;

type
  TMwstConst = class(TObject)
  public
    type
      TMwstTyp = ( Standard );
  end;

  TMwst = class(TInterfacedObject)
  private
    fMwstSatzSQL: TStringlistEx;
    fqMwst: TADOQuery;
    fqMwstSatz: TADOQuery;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function HoleAktuellenMwstSatz(out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean;
    function HoleMwstSatz(aDatum: TDateTime; out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean;
    class function StaticHoleAktuellenMwstSatz(const aConnectionString: string; out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean; static;
    class function StaticHoleMwstSatz(const aConnectionString: string; aDatum: TDateTime; out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean; static;
  end;

implementation

{
****************************************************************************************************************************************************************************************************************************************************** TMwst *******************************************************************************************************************************************************************************************************************************************************
}
constructor TMwst.Create(const aConnectionString: string);
begin
  inherited Create;
  fqMwst := TADOQuery.Create(nil);
  fqMwst.ConnectionString := aConnectionString;

  fMwstSatzSQL := TStringlistEx.Create;
  fMwstSatzSQL.Add('SELECT   Max(Prz) Prz');
  fMwstSatzSQL.Add(',Max(GueltigAb) GueltigAb');
  fMwstSatzSQL.Add('FROM Finanzen.dbo.MwstSatz');
  fMwstSatzSQL.Add('where GueltigAb < :GueltigAb');
  fMwstSatzSQL.Add('and Kategorie01 = :Kategorie01;');

  fqMwstSatz := TADOQuery.Create(nil);
  fqMwstSatz.ConnectionString := aConnectionString;
  fqMwstSatz.Sql.Assign(fMwstSatzSQL);
end;

destructor TMwst.Destroy;
begin
  fMwstSatzSQL.Free;
  fqMwst.Free;
  fqMwstSatz.Free;
  inherited Destroy;
end;

function TMwst.HoleAktuellenMwstSatz(out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean;
begin
  HoleMwstSatz(now, aPrz);
end;

function TMwst.HoleMwstSatz(aDatum: TDateTime; out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean;
begin
  fqMwstSatz.Close;
  fqMwstSatz.Parameters.ParamByName('GueltigAb').Direction := pdInput;
  fqMwstSatz.Parameters.ParamByName('GueltigAb').DataType := ftDate;
  fqMwstSatz.Parameters.ParamByName('GueltigAb').Value := aDatum;
  fqMwstSatz.Parameters.ParamByName('Kategorie01').Direction := pdInput;
  fqMwstSatz.Parameters.ParamByName('Kategorie01').DataType := ftInteger;
  fqMwstSatz.Parameters.ParamByName('Kategorie01').Value := Integer(aMwstTyp);
  fqMwstSatz.Open;
  aPrz := fqMwstSatz.FieldByName('Prz').AsFloat;
  result := not fqMwstSatz.IsEmpty;
end;

class function TMwst.StaticHoleAktuellenMwstSatz(const aConnectionString: string; out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean;
var
  mMwst : TMwst;
begin
  mMwst := TMwst.Create(aConnectionString);
  try
    result := mMwst.HoleAktuellenMwstSatz(aPrz);
  finally
    mMwst.Free;
  end;
end;

class function TMwst.StaticHoleMwstSatz(const aConnectionString: string; aDatum: TDateTime; out aPrz: Double; aMwstTyp: TMwstConst.TMwstTyp = TMwstConst.TMwstTyp.Standard): Boolean;
var
  mMwst : TMwst;
begin
  mMwst := TMwst.Create(aConnectionString);
  try
    result := mMwst.HoleMwstSatz(aDatum, aPrz);
  finally
    mMwst.Free;
  end;
end;

end.
