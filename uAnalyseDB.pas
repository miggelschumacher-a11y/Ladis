unit uAnalyseDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uPbVersand, Typen, uException;

type
  TAnalyseDB = class(TInterfacedObject)
  private
    fConString: string;
    fSelectQuery: TAdoQuery;
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    fUpdateAnalyse: TADOStoredProc;
    procedure LadeDaten(aQuery: TAdoQuery; aID, aNummer: Integer);
    procedure PrepWhereNummer;
    procedure onNewRecord(DataSet: TDataSet);
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function CheckAnalyse(aNummer: Integer; aCreate: Boolean = true): Boolean;
    function LadeAnalyseNummer(aNummer: Integer): Boolean;
    procedure IU_Analyse(aNummer, aDruckeProbenBegleitschein, aLetzterTermin: Integer; const aMaxLevelTitelDE, aMaxLevelTitelEN: string; aBruker: Integer; aID: Integer = 0);
    function ProbenPBG(aAnalyseNr: Integer): Integer;
    function HoleMaxLevelTitel(aAnalyseNr: Integer; aSprache: TSprache): string;
    function IsBruker(aAnalyseNr: Integer): Boolean;
    class function StaticHoleMaxLevelTitel(const aConString: string; aAnalyseNr: Integer; aSprache: TSprache): string; static;
    class function StaticIsBruker(const aConString: string; aAnalyseNr: Integer): Boolean; static;
    class function StaticVorblattPBG(const aConString: string; aAnalyseNr: Integer): Integer; static;
    class function StaticProbenPBG(const aConString: string; aAnalyseNr: Integer): Integer; static;
    //1 Git die Nummer des Vorblatts für den Druck des Proben-Begleitscheins zurück.
    function VorblattPBG(aAnalyseNr: Integer): Integer;
    property SelectQuery: TAdoQuery read fSelectQuery;
  end;

implementation

{
**************************************************************************************************************************************************************************************************************************************************** TAnalyseDB ****************************************************************************************************************************************************************************************************************************************************
}
constructor TAnalyseDB.Create(const aConnectionString: string);
begin
  fConString := aConnectionString;
  fSelectSql := TStringList.Create();
  fSelectSql.Add('Select');
  fSelectSql.Add(' Id');
  fSelectSql.Add(',nummer');
  fSelectSql.Add(',DruckeProbenBegleitschein');
  fSelectSql.Add(',LetzterTermin');
  fSelectSql.Add(',MaxLevelTitelDE');
  fSelectSql.Add(',MaxLevelTitelEN');
  fSelectSql.Add(',PBG_VorblattNr');
  fSelectSql.Add(',Bruker');
  fSelectSql.Add('from Analyse_V');
  fSelectSql.Add('where 1= 1');

  fSelectQuery := TAdoQuery.Create(nil);
  fSelectQuery.ConnectionString := aConnectionString;
  fSelectQuery.Prepared := true;
  fSelectQuery.OnNewRecord := onNewRecord;

  fUpdateAnalyse := TADOStoredProc.Create(nil);
  fUpdateAnalyse.ProcedureName := 'prcIU_Analyse';
  fUpdateAnalyse.ConnectionString := aConnectionString;
  fUpdateAnalyse.Parameters.Refresh;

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
                 0 // Bruker
                 );
    end; //if
  until result;
end;

function TAnalyseDB.HoleMaxLevelTitel(aAnalyseNr: Integer; aSprache: TSprache): string;
begin
  fWhereSql.Clear;
  PrepWhereNummer;
  LadeDaten(fSelectQuery, 0, aAnalyseNr);
  if (aSprache = TSprache.Deutsch)
  then result := fSelectQuery.FieldByName('MaxLevelTitelDE').AsString
  else result := fSelectQuery.FieldByName('MaxLevelTitelEN').AsString;
end;

function TAnalyseDB.IsBruker(aAnalyseNr: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepWhereNummer;
  LadeDaten(fSelectQuery, 0, aAnalyseNr);
  result := (fSelectQuery.FieldByName('Bruker').AsInteger = 1);
end;

procedure TAnalyseDB.IU_Analyse(aNummer, aDruckeProbenBegleitschein, aLetzterTermin: Integer; const aMaxLevelTitelDE, aMaxLevelTitelEN: string; aBruker: Integer; aID: Integer = 0);
begin
  fUpdateAnalyse.Parameters.ParamByName('@ID').Value := aID;
  fUpdateAnalyse.Parameters.ParamByName('@Nummer').Value := aNummer;
  fUpdateAnalyse.Parameters.ParamByName('@DruckeProbenBegleitschein').Value := aDruckeProbenBegleitschein;
  fUpdateAnalyse.Parameters.ParamByName('@LetzterTermin').Value := aLetzterTermin;
  fUpdateAnalyse.Parameters.ParamByName('@MaxLevelTitelDE').Value := aMaxLevelTitelDE;
  fUpdateAnalyse.Parameters.ParamByName('@MaxLevelTitelEN').Value := aMaxLevelTitelEN;
  fUpdateAnalyse.Parameters.ParamByName('@Bruker').Value := Integer(aBruker);
  fUpdateAnalyse.ExecProc;
end;

function TAnalyseDB.LadeAnalyseNummer(aNummer: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepWhereNummer;
  LadeDaten(fSelectQuery, 0, aNummer);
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
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aNummer;
      end;

   //   LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
    except
      on E : Exception do
        raise Exception.CreateFmt('TAnalyse.LadeDaten'+#13#10+'%s',[E.Message]);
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

class function TAnalyseDB.StaticHoleMaxLevelTitel(const aConString: string; aAnalyseNr: Integer; aSprache: TSprache): string;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create(aConString);
  try
    result := mAnalyseDB.HoleMaxLevelTitel(aAnalyseNr, aSprache);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticIsBruker(const aConString: string; aAnalyseNr: Integer): Boolean;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create(aConString);
  try
    result := mAnalyseDB.IsBruker(aAnalyseNr);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticProbenPBG(const aConString: string; aAnalyseNr: Integer): Integer;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create(aConString);
  try
    result := mAnalyseDB.ProbenPBG(aAnalyseNr);
  finally
    mAnalyseDB.Free;
  end;
end;

class function TAnalyseDB.StaticVorblattPBG(const aConString: string; aAnalyseNr: Integer): Integer;
var
  mAnalyseDB: TAnalyseDB;
begin
  mAnalyseDB := TAnalyseDB.Create(aConString);
  try
    result := mAnalyseDB.VorblattPBG(aAnalyseNr);
  finally
    mAnalyseDB.Free;
  end;
end;

//1 Git die Nummer des Vorblatts für den Druck des Proben-Begleitscheins zurück.
{{
}
function TAnalyseDB.VorblattPBG(aAnalyseNr: Integer): Integer;
begin
  LadeAnalyseNummer(aAnalyseNr);
  result := SelectQuery.FieldByName('PBG_VorblattNr').AsInteger;
end;


end.
