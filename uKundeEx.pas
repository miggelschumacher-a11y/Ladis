unit uKundeEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisKunde;

type
  {{
  MS 21.01.2021
  Holt die Daten aus der Tabelle Kunde aus der Kunden-DB (Schema -> Kunde).
  }
  TKundeEx = class(TBasisKunde)
  protected
    procedure Init; override;
  public
    function KundeAutoUnterschriftPB(aKundeNr: Integer): Boolean; overload;
    function KompletterAuftragInPB(aKundeNr: Integer): Boolean; overload;
    function WirkstoffeInPB(aKundeNr: Integer): Boolean; overload;
    function ZusatzInfoWeglassen(aKundeNr: Integer): Boolean; overload;
    class function StaticKundeAutoUnterschriftPB(const aConnectionString: string; aKundeNr: Integer): Boolean; overload;
    class function StaticWirkstoffeInPB(const aConnectionString: string; aKundeNr: Integer): Boolean; overload;
    class function StaticKompletterAuftragInPB(const aConnectionString: string; aKundeNr: Integer): Boolean; overload;
    class function StaticZusatzInfoWeglassen(const aConnectionString: string; aKundeNr: Integer): Boolean; overload;
    class procedure StaticSucheKunde(const aConnectionString: string; aKundeNr: Integer); overload;
  end;


implementation

uses
  Data.Win.ADODB;

{
***************************************************************************************************************************************************************************************************************************************************** TKundeEx *****************************************************************************************************************************************************************************************************************************************************
}
procedure TKundeEx.Init;
begin
  fKundeSelectSql.Add('SELECT');
  fKundeSelectSql.Add('ID');
  fKundeSelectSql.Add(',Nummer');
  fKundeSelectSql.Add(',AngelegtAm');
  fKundeSelectSql.Add(',AngelegtVon');
  fKundeSelectSql.Add(',AutoUnterschriftPB');
  // MS 11.02.2021
  fKundeSelectSql.Add(',WirkstoffeInPB');
  // MS 04.06.2021
  fKundeSelectSql.Add(',ZusatzInfoWeglassen');
  // MS 24.06.2022
  fKundeSelectSql.Add(',KompletterAuftragInPB');
  //
  fKundeSelectSql.Add('FROM Kunde_V');
  fKundeSelectSql.Add('where 1=1');
end;

function TKundeEx.KompletterAuftragInPB(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic, false)
  then result := (Self.fKundeSelectQuery.FieldByName('KompletterAuftragInPB').AsInteger > 0);
end;

function TKundeEx.KundeAutoUnterschriftPB(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic, false) then
    result := (Self.fKundeSelectQuery.FieldByName('AutoUnterschriftPB').AsInteger > 0);
end;

class function TKundeEx.StaticKompletterAuftragInPB(const aConnectionString: string; aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(aConnectionString);
  try
    result := mKundeEx.KompletterAuftragInPB(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticKundeAutoUnterschriftPB(const aConnectionString: string; aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(aConnectionString);
  try
    result := mKundeEx.KundeAutoUnterschriftPB(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class procedure TKundeEx.StaticSucheKunde(const aConnectionString: string; aKundeNr: Integer);
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(aConnectionString);
  try
    mKundeEx.SucheKunde(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticWirkstoffeInPB(const aConnectionString: string; aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(aConnectionString);
  try
    result := mKundeEx.WirkstoffeInPB(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticZusatzInfoWeglassen(const aConnectionString: string; aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(aConnectionString);
  try
    result := mKundeEx.ZusatzInfoWeglassen(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

function TKundeEx.WirkstoffeInPB(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic, false)
  then result := (Self.fKundeSelectQuery.FieldByName('WirkstoffeInPB').AsInteger > 0);
end;

function TKundeEx.ZusatzInfoWeglassen(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic, false)
  then result := (Self.fKundeSelectQuery.FieldByName('ZusatzInfoWeglassen').AsInteger > 0);
end;



end.
