unit uAnalyseDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uPbVersand, Typen, uException;

type
  TAnalyseDB = class(TInterfacedObject)
  private
    fSelectQuery: TAdoQuery;
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    fUpdateAnalyse: TADOStoredProc;
    procedure LadeDaten(aQuery: TAdoQuery; aID, aNummer: Integer);
    procedure PrepWhereNummer;
    procedure onNewRecord(DataSet: TDataSet);
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    function CheckAnalyse(aNummer: Integer; aCreate: Boolean = true): Boolean;
    function LadeAnalyseNummer(aNummer: Integer): Boolean;
    procedure IU_Analyse(aNummer, aDruckeProbenBegleitschein, aLetzterTermin: Integer; const aMaxLevelTitelDE, aMaxLevelTitelEN: string; aBruker, aVorblattRef, aPollenzaehlung: Integer; aCheckOhneBefund, aHoneytrace: Boolean; aID: Integer = 0);
    function ProbenPBG(aAnalyseNr: Integer): Integer;
    function HoleMaxLevelTitel(aAnalyseNr: Integer; aSprache: TSprache): string;
    function HolePollenZaehlung(aAnalyseNr: Integer; var aZaehlung: Boolean): Boolean;
    function IsBruker(aAnalyseNr: Integer): Boolean;
    class function StaticHoleMaxLevelTitel(aAnalyseNr: Integer; aSprache: TSprache): string; static;
    class function StaticHolePollenZaehlung(aAnalyseNr: Integer; var aZaehlung: Boolean): Boolean; static;
    class function StaticIsBruker(aAnalyseNr: Integer): Boolean; static;
    class function StaticVorblattPBG(aAnalyseNr: Integer): Integer; static;
    class function StaticProbenPBG(aAnalyseNr: Integer): Integer; static;
    //1 Gibt die Nummer des Vorblatts für den Druck des Proben-Begleitscheins zurück.
    function VorblattPBG(aAnalyseNr: Integer): Integer;
    function isHoneytrace(aNummer: Integer): Boolean;
    property SelectQuery: TAdoQuery read fSelectQuery;
  end;

implementation

uses dDB, Calls;

{
**************************************************************************************************************************************************************************************************************************************************** TAnalyseDB ****************************************************************************************************************************************************************************************************************************************************
}
constructor TAnalyseDB.Create;
begin
  fSelectSql := TStringList.Create();
  fSelectSql.Add('Select');
  fSelectSql.Add(' Id');
  fSelectSql.Add(',nummer');
  fSelectSql.Add(',DruckeProbenBegleitschein');
  fSelectSql.Add(',LetzterTermin');
  fSelectSql.Add(',MaxLevelTitelDE');
  fSelectSql.Add(',MaxLevelTitelEN');
  fSelectSql.Add(',Bruker');
  fSelectSql.Add(',VorblattRef');
  fSelectSql.Add(',Pollenzaehlung');
  fSelectSql.Add(',CheckOhneBefund');
  fSelectSql.Add(',Honeytrace');
  fSelectSql.Add('from Analyse_V');
  fSelectSql.Add('where 1= 1');

  fSelectQuery := TAdoQuery.Create(nil);
  fSelectQuery.Connection:= DataDB.AnalyseCon;
  fSelectQuery.Prepared := true;
  fSelectQuery.OnNewRecord := onNewRecord;

  fUpdateAnalyse := TADOStoredProc.Create(nil);
  fUpdateAnalyse.ProcedureName := 'prcIU_Analyse';
  fUpdateAnalyse.Connection:= DataDB.AnalyseCon;

  fWhereSql := TStringList.Create();
end;

destructor TAnalyseDB.Destroy;
begin
  FreeAndNil(fWhereSql);
  FreeAndNil(fUpdateAnalyse);
  FreeAndNil(fSelectQuery);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

function TAnalyseDB.CheckAnalyse(aNummer: Integer; aCreate: Boolean = true): Boolean;
var
  mCreateAnalyse : Boolean;
begin
  mCreateAnalyse := aCreate;
  fWhereSql.Clear;
  PrepWhereNummer;
  repeat
    LadeDaten(fSelectQuery, 0, aNummer);
    result := not fSelectQuery.IsEmpty;

    if not mCreateAnalyse
    then exit;

    if fSelectQuery.IsEmpty
    then begin
      // Nur einmal versuchen die Analyse einzutragen
      mCreateAnalyse := false;
      IU_Analyse(aNummer,
                 1, // DruckeProbenBegleitschein
                 0, // LetzterTermin
                 '', // MaxwertTitelDE
                 '', // MaxwertTitelEN
                 0, // Bruker
                 0, // VorblattRef
                 0, // aPollenzaehlung
                 false, // aCheckOhneBefund
                 false // Honeytrace
                 );
    end; //if
  until result;
end;

function TAnalyseDB.HoleMaxLevelTitel(aAnalyseNr: Integer; aSprache: TSprache): string;
begin
  LadeAnalyseNummer(aAnalyseNr);
  if (aSprache = TSprache.Deutsch)
  then result := fSelectQuery.FieldByName('MaxLevelTitelDE').AsString
  else result := fSelectQuery.FieldByName('MaxLevelTitelEN').AsString;
end;

function TAnalyseDB.HolePollenZaehlung(aAnalyseNr: Integer; var aZaehlung: Boolean): Boolean;
begin
  result := false;
  aZaehlung := false;
  if LadeAnalyseNummer(aAnalyseNr)
  then begin
    result := true;
    aZaehlung := (fSelectQuery.FieldByName('Pollenzaehlung').AsInteger > 0);
  end;
end;

function TAnalyseDB.IsBruker(aAnalyseNr: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepWhereNummer;
  LadeDaten(fSelectQuery, 0, aAnalyseNr);
  result := (fSelectQuery.FieldByName('Bruker').AsInteger = 1);
end;

function TAnalyseDB.isHoneytrace(aNummer: Integer): Boolean;
begin
  if LadeAnalyseNummer(aNummer)
  then result := (fSelectQuery.FieldByName('Honeytrace').AsInteger = 1)
  else result := false;
end;

procedure TAnalyseDB.IU_Analyse(aNummer, aDruckeProbenBegleitschein, aLetzterTermin: Integer; const aMaxLevelTitelDE, aMaxLevelTitelEN: string; aBruker, aVorblattRef, aPollenzaehlung: Integer; aCheckOhneBefund, aHoneytrace: Boolean; aID: Integer = 0);
begin
  fUpdateAnalyse.Parameters.Refresh;
  fUpdateAnalyse.Parameters.ParamByName('@ID').Value := aID;
  fUpdateAnalyse.Parameters.ParamByName('@Nummer').Value := aNummer;
  fUpdateAnalyse.Parameters.ParamByName('@DruckeProbenBegleitschein').Value := aDruckeProbenBegleitschein;
  fUpdateAnalyse.Parameters.ParamByName('@LetzterTermin').Value := aLetzterTermin;
  fUpdateAnalyse.Parameters.ParamByName('@MaxLevelTitelDE').Value := aMaxLevelTitelDE;
  fUpdateAnalyse.Parameters.ParamByName('@MaxLevelTitelEN').Value := aMaxLevelTitelEN;
  fUpdateAnalyse.Parameters.ParamByName('@Bruker').Value := Integer(aBruker);
  fUpdateAnalyse.Parameters.ParamByName('@VorblattRef').Value := aVorblattRef;
  fUpdateAnalyse.Parameters.ParamByName('@Pollenzaehlung').Value := aPollenzaehlung;
  fUpdateAnalyse.Parameters.ParamByName('@CheckOhneBefund').Value := Integer(aCheckOhneBefund);
  fUpdateAnalyse.Parameters.ParamByName('@Honeytrace').Value := Integer(aHoneytrace);
  fUpdateAnalyse.ExecProc;
end;

function TAnalyseDB.LadeAnalyseNummer(aNummer: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepWhereNummer;
  LadeDaten(fSelectQuery,
            0, // ID
            aNummer);
  result := not fSelectQuery.IsEmpty;
end;

procedure TAnalyseDB.LadeDaten(aQuery: TAdoQuery; aID, aNummer: Integer);
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fSelectSql);
      aQuery.Sql.AddStrings(fWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aID;
      end;

      mPara := aQuery.Parameters.FindParam('Nummer');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end;

    //  LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
    except
      on E : Exception
      do raise Exception.CreateFmt('TAnalyseDB.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TAnalyseDB.onNewRecord(DataSet: TDataSet);
begin
  fSelectQuery['DruckeProbenBegleitschein'] := 1;
  fSelectQuery['LetzterTermin'] := 0;
end;

procedure TAnalyseDB.PrepWhereNummer;
begin
  fWhereSql.Add('and Nummer = :Nummer');
end;

function TAnalyseDB.ProbenPBG(aAnalyseNr: Integer): Integer;
begin
  result := 0;
  if CheckAnalyse(aAnalyseNr ,true) // true => Wenn kein Eintrag für Analyse vorhanden ist, erzeuge ihn.
  then result := SelectQuery.FieldByName('DruckeProbenBegleitschein').AsInteger;
end;

class function TAnalyseDB.StaticHoleMaxLevelTitel(aAnalyseNr: Integer; aSprache: TSprache): string;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create();
  try
    result := mAnalyseDB.HoleMaxLevelTitel(aAnalyseNr, aSprache);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticHolePollenZaehlung(aAnalyseNr: Integer; var aZaehlung: Boolean): Boolean;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create();
  try
    result := mAnalyseDB.HolePollenZaehlung(aAnalyseNr, aZaehlung);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticIsBruker(aAnalyseNr: Integer): Boolean;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create();
  try
    result := mAnalyseDB.IsBruker(aAnalyseNr);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticProbenPBG(aAnalyseNr: Integer): Integer;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create();
  try
    result := mAnalyseDB.ProbenPBG(aAnalyseNr);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticVorblattPBG(aAnalyseNr: Integer): Integer;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create();
  try
    result := mAnalyseDB.VorblattPBG(aAnalyseNr);
  finally
    mAnalyseDB.Free;
  end;
end;

//1 Gibt die Nummer des Vorblatts für den Druck des Proben-Begleitscheins zurück.
function TAnalyseDB.VorblattPBG(aAnalyseNr: Integer): Integer;
begin
  LadeAnalyseNummer(aAnalyseNr);
  result := SelectQuery.FieldByName('VorblattRef').AsInteger;
end;

//1 Gibt die Nummer des Vorblatts für den Druck des Proben-Begleitscheins zurück.

end.
