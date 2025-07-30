unit uKundeEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisKunde, uExport, Data.DB, Data.Win.ADODB, uHoneytrace;

type
  {{
  MS 21.01.2021
  Holt die Daten aus der Tabelle Kunde aus der Kunden-DB (Schema -> Kunde).
  }
  TKundeEx = class(TBasisKunde)
  private
    type
      TReportErstellungPriv = ( ZumTermin,
                                Komplett,
                                Sofort );
  private
    const
      cReportErstellung: array[TReportErstellungPriv] of string[10] = ( 'Zum Termin' ,'Komplett' ,'Sofort');
    var
      fIU_Kunde_V: TADOStoredProc;
    function GetAnalyseNameInPBDateiname: Boolean;
    function GetExportEigeneFeldnamen: Boolean;
    function GetCsvExport: TExportKategorie;
    function GetKundenZusatzTabelle: TDataset;
    function GetHoneytraceExport: TExportKategorie;
    function GetPolleCSV: Boolean;
  protected
    procedure Init; override;
  public
    type
      TReportErstellung = TReportErstellungPriv;
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function KundeAutoUnterschriftPB(aKundeNr: Integer): Boolean; overload;
    function KompletterAuftragInPB(aKundeNr: Integer): Boolean; overload;
    function SofortAuftragInPB(aKundeNr: Integer): Boolean; overload;
    function WirkstoffeInPB(aKundeNr: Integer): Boolean; overload;
    function ZusatzInfoWeglassen(aKundeNr: Integer): Boolean; overload;
    class function StaticKundeAutoUnterschriftPB(aKundeNr: Integer): Boolean; overload;
    class function StaticWirkstoffeInPB(aKundeNr: Integer): Boolean; overload;
    class function StaticKompletterAuftragInPB(aKundeNr: Integer): Boolean; overload;
    class function StaticZusatzInfoWeglassen(aKundeNr: Integer): Boolean; overload;
    class procedure StaticSucheKunde(aKundeNr: Integer); overload;
    class function StaticAnalyseNameInPBDateiname(aKundeNr: Integer): Boolean;
    class procedure StaticFuellReportRequestList(aNameList: TStrings); overload; static;
    class procedure StaticFuellReportRequestList(aNameList, aValueList: TStrings); overload; static;
    function IU_Kunde_V(aKundeNr: Integer; const aAngelegtVon: string; aAngelegtAm: TDateTime; aAutoUnterschriftPB, aWirkstoffeInPB, aZusatzInfoWeglassen, aKompletterAuftragInPB, aAnalyseNameInPbDateiname, aCsvExport, aPB_XML, aPB_Auto_XML, aProbenbezeichnung1_In_PB_PDF, aExportToExcel, aPB_PerFTP, aEigeneParameter: Integer; aHoneytrace: THoneytraceModus; aEinzelfakturierung: Integer; aID: Integer = 0): Integer;
    function isHoneytrace(aNummer: Integer): THoneytraceModus;
    function SetzeXML(aPB_XML, aPB_Auto_XML, aID: Integer): Integer;
    function KundeAnalyseKeinAI(aKundeNr, aAnalyseNr: Integer): Boolean;
    property AnalyseNameInPBDateiname: Boolean read GetAnalyseNameInPBDateiname;
    property ExportEigeneFeldnamen: Boolean read GetExportEigeneFeldnamen;
    property CsvExport: TExportKategorie read GetCsvExport;
    property KundenZusatzTabelle: TDataset read GetKundenZusatzTabelle;
    property HoneytraceExport: TExportKategorie read GetHoneytraceExport;
    property PolleCSV: Boolean read GetPolleCSV;
  end;


implementation

uses
  Funktion, TypInfo, uException;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TKundeEx ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TKundeEx.Create(const aConnectionString: string);
begin
  inherited Create(aConnectionString);
  fIU_Kunde_V := TADOStoredProc.Create(nil);
  fIU_Kunde_V.Connection := fDB;
  fIU_Kunde_V.ProcedureName := 'IU_Kunde_V';
end;

destructor TKundeEx.Destroy;
begin
  FreeAndNil(fIU_Kunde_V);
  inherited Destroy;
end;

function TKundeEx.GetAnalyseNameInPBDateiname: Boolean;
begin
  result := (KundeSelectQuery.FieldByName('AnalyseNameInPbDateiname').AsInteger = 1);
end;

function TKundeEx.GetCsvExport: TExportKategorie;
begin
  result := TExportKategorie(KundeSelectQuery.FieldByName('CsvExport').AsInteger);
end;

function TKundeEx.GetExportEigeneFeldnamen: Boolean;
begin
   result := (KundeSelectQuery.FieldByName('ExportEigeneFeldnamen').AsInteger = 1);
end;

function TKundeEx.GetHoneytraceExport: TExportKategorie;
begin
  result := TExportKategorie(KundeSelectQuery.FieldByName('Honeytrace').AsInteger);
end;

function TKundeEx.GetKundenZusatzTabelle: TDataset;
begin
  result := KundeSelectQuery;
end;

function TKundeEx.GetPolleCSV: Boolean;
begin
  result := (KundeSelectQuery.FieldByName('PolleCSV').AsInteger = 1);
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
  // MS 05.06.2024
  fKundeSelectSql.Add(',Honeytrace');
  // MS 07.06.2024
  fKundeSelectSql.Add(',PolleCSV');
  // MS 05.08.2024
  fKundeSelectSql.Add(',PB_XML');
  // MS 05.08.2024
  fKundeSelectSql.Add(',PB_Auto_XML');
  // MS 24.10.2024
  fKundeSelectSql.Add(',Probenbezeichnung1_In_PB_PDF');
  // MS 24.10.2024
  fKundeSelectSql.Add(',ExportToExcel');
  // MS 24.10.2024
  fKundeSelectSql.Add(',PB_PerFTP');
  // MS 24.10.2024
  fKundeSelectSql.Add(',EigeneParameter');
  // MS 30.07.2025
  fKundeSelectSql.Add(',Einzelfakturierung');
  fKundeSelectSql.Add('FROM Kunde_V');
  fKundeSelectSql.Add('where 1=1');
end;

function TKundeEx.isHoneytrace(aNummer: Integer): THoneytraceModus;
begin
  if LadeKundeNr(aNummer)
  then result := THoneytraceModus(KundeSelectQuery.FieldByName('Honeytrace').AsInteger)
  else result := THoneytraceModus.htmNoCreate;
end;

function TKundeEx.IU_Kunde_V(aKundeNr: Integer; const aAngelegtVon: string; aAngelegtAm: TDateTime; aAutoUnterschriftPB, aWirkstoffeInPB, aZusatzInfoWeglassen, aKompletterAuftragInPB, aAnalyseNameInPbDateiname, aCsvExport, aPB_XML, aPB_Auto_XML, aProbenbezeichnung1_In_PB_PDF, aExportToExcel, aPB_PerFTP, aEigeneParameter: Integer; aHoneytrace: THoneytraceModus; aEinzelfakturierung: Integer; aID: Integer = 0): Integer;
begin
  try
    fIU_Kunde_V.Parameters.Refresh;
    fIU_Kunde_V.Parameters.ParamByName('@Nummer').Value := aKundeNr;
    fIU_Kunde_V.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
    fIU_Kunde_V.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    fIU_Kunde_V.Parameters.ParamByName('@AutoUnterschriftPB').Value := aAutoUnterschriftPB;
    fIU_Kunde_V.Parameters.ParamByName('@WirkstoffeInPB').Value := aWirkstoffeInPB;
    fIU_Kunde_V.Parameters.ParamByName('@ZusatzInfoWeglassen').Value := aZusatzInfoWeglassen;
    fIU_Kunde_V.Parameters.ParamByName('@KompletterAuftragInPB').Value := aKompletterAuftragInPB;
    fIU_Kunde_V.Parameters.ParamByName('@AnalyseNameInPbDateiname').Value := aAnalyseNameInPbDateiname;
    fIU_Kunde_V.Parameters.ParamByName('@PB_XML').Value := aPB_XML;
    fIU_Kunde_V.Parameters.ParamByName('@PB_AUTO_XML').Value := aPB_AUTO_XML;
    fIU_Kunde_V.Parameters.ParamByName('@CsvExport').Value := aCsvExport;
    fIU_Kunde_V.Parameters.ParamByName('@Probenbezeichnung1_In_PB_PDF').Value := aProbenbezeichnung1_In_PB_PDF;
    fIU_Kunde_V.Parameters.ParamByName('@ExportToExcel').Value := aExportToExcel;
    fIU_Kunde_V.Parameters.ParamByName('@PB_PerFTP').Value := aPB_PerFTP;
    fIU_Kunde_V.Parameters.ParamByName('@EigeneParameter').Value := aEigeneParameter;
    fIU_Kunde_V.Parameters.ParamByName('@Honeytrace').Value := aHoneytrace;
    fIU_Kunde_V.Parameters.ParamByName('@Einzelfakturierung').Value :=  aEinzelfakturierung;
    fIU_Kunde_V.Parameters.ParamByName('@ID').Value := aID;
    fIU_Kunde_V.ExecProc;
    result := fIU_Kunde_V.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TKundeEx.IU_Kunde_V'+#13#10+E.Message);
  end;
end;

function TKundeEx.KompletterAuftragInPB(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic,KundeSelectQuery, false)
  then result := (Self.KundeSelectQuery.FieldByName('KompletterAuftragInPB').AsInteger = Integer(TReportErstellung.Komplett));
end;

function TKundeEx.KundeAnalyseKeinAI(aKundeNr, aAnalyseNr: Integer): Boolean;
begin
  result := LadeKundeAnalyseAI_KundeNr_AnalyseNr(aKundeNr,aAnalyseNr);
end;

function TKundeEx.KundeAutoUnterschriftPB(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic,KundeSelectQuery, false) then
    result := (Self.KundeSelectQuery.FieldByName('AutoUnterschriftPB').AsInteger > 0);
end;

function TKundeEx.SetzeXML(aPB_XML, aPB_Auto_XML, aID: Integer): Integer;
begin
  try
    fIU_Kunde_V.Parameters.Refresh;
    fIU_Kunde_V.Parameters.ParamByName('@PB_XML').Value := aPB_XML;
    fIU_Kunde_V.Parameters.ParamByName('@PB_AUTO_XML').Value := aPB_AUTO_XML;
    fIU_Kunde_V.Parameters.ParamByName('@ID').Value := aID;
    fIU_Kunde_V.ExecProc;
    result := fIU_Kunde_V.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TKundeEx.SetzeXML'+#13#10+E.Message);
  end;
end;

function TKundeEx.SofortAuftragInPB(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic,KundeSelectQuery, false)
  then result := (Self.KundeSelectQuery.FieldByName('KompletterAuftragInPB').AsInteger = Integer(TReportErstellung.Sofort));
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

class procedure TKundeEx.StaticFuellReportRequestList(aNameList: TStrings);
var
  I: TReportErstellung;
begin
  aNameList.Clear;
  for I := Low(TReportErstellung) to High(TReportErstellung)
  do aNameList.Add(cReportErstellung[i]);
end;

class procedure TKundeEx.StaticFuellReportRequestList(aNameList, aValueList: TStrings);
var
  I: TReportErstellung;
begin
  TKundeEx.StaticFuellReportRequestList(aNameList);

  aValueList.Clear;
  for I := Low(TReportErstellung) to High(TReportErstellung)
  do aValueList.Add(IntToStr(Integer(i)));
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
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic, KundeSelectQuery,false)
  then result := (Self.KundeSelectQuery.FieldByName('WirkstoffeInPB').AsInteger > 0);
end;

function TKundeEx.ZusatzInfoWeglassen(aKundeNr: Integer): Boolean;
begin
  result := false;
  if LadeKunde(aKundeNr, TADOLockType.ltOptimistic, KundeSelectQuery, false)
  then result := (Self.KundeSelectQuery.FieldByName('ZusatzInfoWeglassen').AsInteger > 0);
end;





end.
