unit uReorgLog;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Variants, Typen, uException;

type
  EReorgLog = class(ELadisException)
  end;

  TReorgLog = class(TInterfacedObject)
  private
    fReorgInsertPrc: TADOStoredProc;
    fReorgSelectQuery: TADOQuery;
    fReorgSelectSql: TStringList;
    fReorgWhereSelectSql: TStringList;
    procedure PrepWhereSelectBisZeitpunkt(aWhereSql: TStringlist);
    procedure PrepWhereSelectVonZeitpunkt(aWhereSql: TStringlist);
    function LadeReorgLogPrim(aVonZeitpunkt, aBisZeitpunkt: TDateTime): Boolean;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    function LadeReorgLog(aVonZeitpunkt: TDateTime; aBisZeitpunkt: TDateTime = 0): Boolean;
    procedure InsertLog(aZeitpunkt: TDateTime);
    class procedure StaticInsertLog(const aConnectionString: string; aZeitpunkt: TDateTime); static;
  end;


implementation

{
**************************************************************************************************************************************************************************************************************************************************** TReorgLog *****************************************************************************************************************************************************************************************************************************************************
}
constructor TReorgLog.Create(const aConnectionString: string);
begin
  inherited Create;
  fReorgSelectSql := TStringList.Create();
  fReorgSelectSql.Add('select');
  fReorgSelectSql.Add(' ID');
  fReorgSelectSql.Add(',Zeitpunkt');
  fReorgSelectSql.Add('from ReorgLog_V');
  fReorgSelectSql.Add('where 1=1');

  fReorgSelectQuery := TADOQuery.Create(nil);
  fReorgSelectQuery.ConnectionString := aConnectionString;
  fReorgSelectQuery.SQL.Assign(fReorgSelectSql);
  fReorgSelectQuery.Prepared := true;
  fReorgWhereSelectSql := TStringList.Create();

  fReorgInsertPrc := TADOStoredProc.Create(nil);
  fReorgInsertPrc.ConnectionString := aConnectionString;
  fReorgInsertPrc.ProcedureName  := 'prcReorgLog';
  fReorgInsertPrc.Parameters.CreateParameter('@Zeitpunkt',ftDatetime,pdInput,0,null);
  fReorgInsertPrc.Prepared := true;
end;

destructor TReorgLog.Destroy;
begin
  FreeAndNil(fReorgInsertPrc);
  FreeAndNil(fReorgWhereSelectSql);
  FreeAndNil(fReorgSelectSql);
  FreeAndNil(fReorgSelectQuery);
  inherited Destroy;
end;

procedure TReorgLog.InsertLog(aZeitpunkt: TDateTime);
begin
  try
    fReorgInsertPrc.Parameters.ParamByName('@Zeitpunkt').Value := aZeitpunkt;
    fReorgInsertPrc.ExecProc;
  except
    on E: Exception do
      raise EReorgLog.Create('TReorgLog.InsertLog -> ' + E.Message);
  end;
end;

function TReorgLog.LadeReorgLog(aVonZeitpunkt: TDateTime; aBisZeitpunkt: TDateTime = 0): Boolean;
begin
  fReorgWhereSelectSql.Clear;
  PrepWhereSelectVonZeitpunkt(fReorgWhereSelectSql);
  if(aBisZeitpunkt > 0)then
    PrepWhereSelectBisZeitpunkt(fReorgWhereSelectSql);

  LadeReorgLogPrim(aVonZeitPunkt, aBisZeitPunkt);
end;

function TReorgLog.LadeReorgLogPrim(aVonZeitpunkt, aBisZeitpunkt: TDateTime): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  fReorgSelectQuery.Close;
  try
    fReorgSelectQuery.Sql.Clear;
    fReorgSelectQuery.Sql.AddStrings(fReorgSelectSql);
    fReorgSelectQuery.Sql.AddStrings(fReorgWhereSelectSql);

    mPara := fReorgSelectQuery.Parameters.FindParam('VonZeitPunkt');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftDate;
      mPara.Value := aVonZeitpunkt;
    end;

    mPara := fReorgSelectQuery.Parameters.FindParam('BisZeitpunkt');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftDate;
      mPara.Value := aBisZeitpunkt;
    end;

    fReorgSelectQuery.Open;
    result := not fReorgSelectQuery.IsEmpty;
  except
    on E : Exception do
      raise Exception.CreateFmt('TReogLog.LadeReorgLogPrim'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TReorgLog.PrepWhereSelectBisZeitpunkt(aWhereSql: TStringlist);
begin
  aWhereSql.Add('and Cast(Zeitpunkt as Date) <= Cast(:BisZeitpunkt as Date');
end;

procedure TReorgLog.PrepWhereSelectVonZeitpunkt(aWhereSql: TStringlist);
begin
  aWhereSql.Add('and Cast(Zeitpunkt as Date) >= Cast(:VonZeitpunkt as Date');
end;

class procedure TReorgLog.StaticInsertLog(const aConnectionString: string; aZeitpunkt: TDateTime);
var
  mReorgLog: TReorgLog;
begin
  mReorgLog := TReorgLog.Create(aConnectionString);
  try
    mReorgLog.InsertLog(aZeitpunkt);
  finally
    mReorgLog.Free;
  end;
end;



end.

