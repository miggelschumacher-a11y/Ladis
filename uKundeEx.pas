unit uKundeEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisKunde, uExport;

type
  {{
  MS 21.01.2021
  Holt die Daten aus der Tabelle Kunde aus der Kunden-DB (Schema -> Kunde).
  }
  TKundeEx = class(TBasisKunde)
  private
    function GetAnalyseNameInPBDateiname: Boolean;
    function GetExportEigeneFeldnamen: Boolean;
    function GetCsvExport: TExportPB.TExportKategorie;
  protected
    procedure Init; override;
  public
    function KundeAutoUnterschriftPB(aKundeNr: Integer): Boolean; overload;
    function KompletterAuftragInPB(aKundeNr: Integer): Boolean; overload;
    function WirkstoffeInPB(aKundeNr: Integer): Boolean; overload;
    function ZusatzInfoWeglassen(aKundeNr: Integer): Boolean; overload;
    class function StaticKundeAutoUnterschriftPB(aKundeNr: Integer): Boolean; overload;
    class function StaticWirkstoffeInPB(aKundeNr: Integer): Boolean; overload;
    class function StaticKompletterAuftragInPB(aKundeNr: Integer): Boolean; overload;
    class function StaticZusatzInfoWeglassen(aKundeNr: Integer): Boolean; overload;
    class procedure StaticSucheKunde(aKundeNr: Integer); overload;
    class function StaticAnalyseNameInPBDateiname(aKundeNr: Integer): Boolean;
    property AnalyseNameInPBDateiname: Boolean read GetAnalyseNameInPBDateiname;
    property ExportEigeneFeldnamen: Boolean read GetExportEigeneFeldnamen;
    property CsvExport: TExportPB.TExportKategorie read GetCsvExport;
  end;


implementation

uses
  Data.Win.ADODB, Funktion;

{
***************************************************************************************************************************************************************************************************************************************************** TKundeEx *****************************************************************************************************************************************************************************************************************************************************
}
function TKundeEx.GetAnalyseNameInPBDateiname: Boolean;
begin
  result := (fKundeSelectQuery.FieldByName('AnalyseNameInPbDateiname').AsInteger = 1);
end;

function TKundeEx.GetCsvExport: TExportPB.TExportKategorie;
begin
  result := TExportPB.TExportKategorie(fKundeSelectQuery.FieldByName('CsvExport').AsInteger);
end;

function TKundeEx.GetExportEigeneFeldnamen: Boolean;
begin
   result := (fKundeSelectQuery.FieldByName('ExportEigeneFeldnamen').AsInteger = 1);
end;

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
  // MS 19.09.2023
  fKundeSelectSql.Add(',AnalyseNameInPbDateiname');
  // MS 24.01.2024
  fKundeSelectSql.Add(',CsvExport');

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

class function TKundeEx.StaticAnalyseNameInPBDateiname(aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(Main.CurrentConString);
  try
    result := false;
    if mKundeEx.SucheKunde(aKundeNr)
    then result := mKundeEx.AnalyseNameInPBDateiname;
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticKompletterAuftragInPB(aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(Main.CurrentConString);
  try
    result := mKundeEx.KompletterAuftragInPB(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticKundeAutoUnterschriftPB(aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(Main.CurrentConString);
  try
    result := mKundeEx.KundeAutoUnterschriftPB(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class procedure TKundeEx.StaticSucheKunde(aKundeNr: Integer);
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(Main.CurrentConString);
  try
    mKundeEx.SucheKunde(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticWirkstoffeInPB(aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(Main.CurrentConString);
  try
    result := mKundeEx.WirkstoffeInPB(aKundeNr);
  finally
    mKundeEx.Free;
  end;
end;

class function TKundeEx.StaticZusatzInfoWeglassen(aKundeNr: Integer): Boolean;
var
  mKundeEx : TKundeEx;
begin
  mKundeEx := TKundeEx.Create(Main.CurrentConString);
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
