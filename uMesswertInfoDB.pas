unit uMesswertInfoDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uStringlistEx,  Data.DB, Data.Win.ADODB;

type
  TMesswertInfoStatus = ( misUngueltig,
                          misFuerLadisVorbereitet,
                          misInLadisEingetragen,
                          misErledigt  );

  TMesswertInfoOrderBy = ( mioPI,
                           mioAngelegtAm,
                           mioStatus );

  TMesswertInfoDB = class(TInterfacedObject)
  private
    fConnection: TADOConnection;
    fqDeleteMesswertInfo: TADOQuery;
    fqUpdateMesswertInfo: TADOQuery;
    fqInsertMesswertInfo: TADOQuery;
    fqMesswertInfo: TADOQuery;
    fSelectSqlMesswerteInfo: TStringlistEx;
    fWhereDeleteMesswertInfo: TStringlistEx;
    fDeleteSqlMesswertInfo: TStringlistEx;
    fWhereMesswertInfo: TStringlistEx;
    function LadeMesswertePrim(aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus; aAngelegtAm: TDateTime; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean;
    procedure PrepWhereSelectAngelegtAm;
    procedure PrepWhereDeleteID;
    procedure PrepWhereDeletePI;
    procedure PrepWhereSelectPI;
    procedure PrepWhereDeleteStatus;
    procedure PrepWhereSelectStatus;
    procedure PrepWhereDeleteUlfd;
    procedure PrepWhereSelectUlfd;
    procedure DeleteMesswertInfoPrim(aID: integer; aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus);
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    function LadeMesswerte(aPI: int64; aULfd: integer; aStatus: TMesswertInfoStatus; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean; overload;
    function LadeMesswerte(aStatus: TMesswertInfoStatus; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean; overload;
    function LadeMesswerte(aStatus: TMesswertInfoStatus; aAngelegtAm: TDateTime; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean; overload;
    function InsertMesswertInfo(const aAnwender: string; aPI: int64; aULfd: integer; aStatus: TMesswertInfoStatus): Integer;
    procedure DeleteMesswertInfo(aID: Integer); overload;
    procedure DeleteMesswertInfo(aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus); overload;
    class procedure StaticUpdateMesswertInfo(const aConnectionString: string; aPI, aULfd: Integer; aStatus: TMesswertInfoStatus; aChangeValues: TStringlistEx); static;
    procedure UpdateMesswertInfo(aID: Integer; aPara: TStringlistEx);
    //1 Gibt die ID des erstem gefundenen Messwerts zurueck
    function FindMesswert(aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus): Integer;
  end;


implementation

uses
  Calls,Sonstig, Typen;

const
  cMesswertInfoOrderBy : array[TMesswertInfoOrderBy]of string[12] = ('PI', 'AngelegtAm', 'Status');
{
************************************************************************************************************************************************************************************************************************************************* TMesswertInfoDB **************************************************************************************************************************************************************************************************************************************************
}
constructor TMesswertInfoDB.Create(const aConnectionString: string);
begin
  inherited Create;
  fConnection := TADOConnection.Create(nil);
  fConnection.LoginPrompt := false;
  fConnection.ConnectionString := aConnectionString;

  fqMesswertInfo := TADOQuery.Create(nil);
  fqMesswertInfo.Connection := fConnection;
  fqMesswertInfo.Prepared := true;

  fSelectSqlMesswerteInfo := TStringlistEx.Create();
  fWhereMesswertInfo := TStringlistEx.Create();

  fSelectSqlMesswerteInfo.Add('select');
  fSelectSqlMesswerteInfo.Add(' mw.ID');
  fSelectSqlMesswerteInfo.Add(',mw.AngelegtAm');
  fSelectSqlMesswerteInfo.Add(',mw.AngelegtVon');
  fSelectSqlMesswerteInfo.Add(',mw.Status');
  fSelectSqlMesswerteInfo.Add(',mw.PI');
  fSelectSqlMesswerteInfo.Add(',cast(mw.PI as varchar(10)) PiStr');   // wird für Filter in Formular benoetigt.
  fSelectSqlMesswerteInfo.Add(',mw.Ulfd');
  fSelectSqlMesswerteInfo.Add(',case');
  fSelectSqlMesswerteInfo.Add('   when (a.oberbegriff is not null) then a.oberbegriff else b.oberbegriff');
  fSelectSqlMesswerteInfo.Add('end AnalyseBez');
  fSelectSqlMesswerteInfo.Add(',per.DruckZeitpunktPBS');
  fSelectSqlMesswerteInfo.Add('from ImpMesswertInfo_V mw');
  fSelectSqlMesswerteInfo.Add('left join PerformanceInfo_V per on per.PI = mw.PI');
  fSelectSqlMesswerteInfo.Add('                                and per.ulfdnr = mw.ulfd');
  fSelectSqlMesswerteInfo.Add('left join probe_pruefauftrag pp on pp.PiNr  = mw.Pi');
  fSelectSqlMesswerteInfo.Add('                               and pp.ulfd = mw.ulfd');
  fSelectSqlMesswerteInfo.Add('left join defana a on a.nummer  = per.AnalyseNr');
  fSelectSqlMesswerteInfo.Add('left join defana b on b.nummer  = pp.Art');
  fSelectSqlMesswerteInfo.Add('where 1=1');
 // LadisSaveToFile(fSelectSqlMesswerteInfo);

  fqInsertMesswertInfo := TADOQuery.Create(nil);
  fqInsertMesswertInfo.Connection := fConnection;
  fqInsertMesswertInfo.SQL.Add('insert into ImpMesswertInfo_V');
  fqInsertMesswertInfo.SQL.Add('(');
  fqInsertMesswertInfo.SQL.Add(' AngelegtVon');
  fqInsertMesswertInfo.SQL.Add(',Status');
  fqInsertMesswertInfo.SQL.Add(',PI');
  fqInsertMesswertInfo.SQL.Add(',ULfd');
  fqInsertMesswertInfo.SQL.Add(')');
  fqInsertMesswertInfo.SQL.Add('values');
  fqInsertMesswertInfo.SQL.Add('(');
  fqInsertMesswertInfo.SQL.Add(' :AngelegtVon');
  fqInsertMesswertInfo.SQL.Add(',:Status');
  fqInsertMesswertInfo.SQL.Add(',:PI');
  fqInsertMesswertInfo.SQL.Add(',:ULfd');
  fqInsertMesswertInfo.SQL.Add(')');
  fqInsertMesswertInfo.SQL.Add('set :ID = scope_identity()');
  fqInsertMesswertInfo.Parameters.ParamByName('AngelegtVon').Direction := TParameterDirection.pdInput;
  fqInsertMesswertInfo.Parameters.ParamByName('AngelegtVon').DataType := TFieldType.ftString;
  fqInsertMesswertInfo.Parameters.ParamByName('Status').Direction := TParameterDirection.pdInput;
  fqInsertMesswertInfo.Parameters.ParamByName('Status').DataType := TFieldType.ftSmallint;
  fqInsertMesswertInfo.Parameters.ParamByName('PI').Direction := TParameterDirection.pdInput;
  fqInsertMesswertInfo.Parameters.ParamByName('PI').DataType := TFieldType.ftString;
  fqInsertMesswertInfo.Parameters.ParamByName('PI').Size := cPI_StringSize;
  fqInsertMesswertInfo.Parameters.ParamByName('Ulfd').Direction := TParameterDirection.pdInput;
  fqInsertMesswertInfo.Parameters.ParamByName('Ulfd').DataType := TFieldType.ftInteger;
  fqInsertMesswertInfo.Parameters.ParamByName('ID').DataType := ftInteger;
  fqInsertMesswertInfo.Parameters.ParamByName('ID').Direction := pdReturnValue;
  fqInsertMesswertInfo.Prepared := true;

  fqDeleteMesswertInfo := TADOQuery.Create(nil);
  fqDeleteMesswertInfo.Connection := fConnection;
  fqDeleteMesswertInfo.Prepared := true;

  fqUpdateMesswertInfo := TADOQuery.Create(nil);
  fqUpdateMesswertInfo.Connection := fConnection;
  fWhereDeleteMesswertInfo := TStringlistEx.Create();
  fDeleteSqlMesswertInfo := TStringlistEx.Create();
  fDeleteSqlMesswertInfo.Add('delete from ImpMesswertInfo_V where 1=1');
end;

destructor TMesswertInfoDB.Destroy;
begin
  FreeAndNil(fDeleteSqlMesswertInfo);
  FreeAndNil(fWhereDeleteMesswertInfo);
  FreeAndNil(fqUpdateMesswertInfo);
  FreeAndNil(fqDeleteMesswertInfo);
  FreeAndNil(fqInsertMesswertInfo);
  FreeAndNil(fWhereMesswertInfo);
  FreeAndNil(fSelectSqlMesswerteInfo);
  FreeAndNil(fConnection);
  FreeAndNil(fqMesswertInfo);
  inherited Destroy;
end;

procedure TMesswertInfoDB.DeleteMesswertInfo(aID: Integer);
begin
  fWhereDeleteMesswertInfo.Clear;
  PrepWhereDeleteID;
  DeleteMesswertInfoPrim(aID, 0, 0, TMesswertInfoStatus.misUngueltig);
end;

procedure TMesswertInfoDB.DeleteMesswertInfo(aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus);
begin
  fWhereDeleteMesswertInfo.Clear;
  PrepWhereDeletePI;
  PrepWhereDeleteUlfd;
  PrepWhereDeleteStatus;
  DeleteMesswertInfoPrim(0, aPI, aUlfd, aStatus);
end;

procedure TMesswertInfoDB.DeleteMesswertInfoPrim(aID: integer; aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus);
var
  mPara : TParameter;
  I: Integer;
begin
  try
    fqDeleteMesswertInfo.Sql.Clear;
    fqDeleteMesswertInfo.Sql.AddStrings(fDeleteSqlMesswertInfo);
    fqDeleteMesswertInfo.Sql.AddStrings(fWhereDeleteMesswertInfo);

    mPara := fqDeleteMesswertInfo.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := fqDeleteMesswertInfo.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeint;
      mPara.Value := aPI;
    end;

    mPara := fqDeleteMesswertInfo.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := fqDeleteMesswertInfo.Parameters.FindParam('Status');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aStatus);
    end;

    fqDeleteMesswertInfo.ExecSql;
  except
    on E : Exception do
      raise Exception.CreateFmt('TMesswertInfoDB.DeleteMesswertInfoPrim'+#13#10+'%s',[E.Message]);
  end;
end;

function TMesswertInfoDB.FindMesswert(aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus): Integer;
begin
  result := 0;
  LadeMesswerte(aPI,aULfd,aStatus,[]);
  if(not fqMesswertInfo.IsEmpty)then
    result := fqMesswertInfo.FieldByName('ID').AsInteger;
end;

function TMesswertInfoDB.InsertMesswertInfo(const aAnwender: string; aPI: int64; aULfd: integer; aStatus: TMesswertInfoStatus): Integer;
begin
  fqInsertMesswertInfo.Parameters.ParamByName('AngelegtVon').Value := aAnwender;
  fqInsertMesswertInfo.Parameters.ParamByName('Status').Value := Integer(aStatus);
  fqInsertMesswertInfo.Parameters.ParamByName('PI').Value := IntToStr(aPI);
  fqInsertMesswertInfo.Parameters.ParamByName('Ulfd').Value := aULfd;
  fqInsertMesswertInfo.ExecSQL;
  result := (fqInsertMesswertInfo.Parameters.ParamByName('ID').Value);
end;

function TMesswertInfoDB.LadeMesswerte(aPI: int64; aULfd: integer; aStatus: TMesswertInfoStatus; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean;
begin
  fWhereMesswertInfo.clear;
  PrepWhereSelectPI;
  PrepWhereSelectUlfd;
  PrepWhereSelectStatus;
  LadeMesswertePrim(aPi,aUlfd, aStatus,0, aOrderBy, aDatasource);
end;

function TMesswertInfoDB.LadeMesswerte(aStatus: TMesswertInfoStatus; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean;
begin
  fWhereMesswertInfo.clear;
  PrepWhereSelectStatus;
  LadeMesswertePrim(0,0, aStatus,0, aOrderBy, aDatasource);
end;

function TMesswertInfoDB.LadeMesswerte(aStatus: TMesswertInfoStatus; aAngelegtAm: TDateTime; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean;
begin
  fWhereMesswertInfo.clear;
  PrepWhereSelectStatus;
  PrepWhereSelectAngelegtAm;
  LadeMesswertePrim(0,0, aStatus,aAngelegtAm, aOrderBy, aDatasource);
end;

function TMesswertInfoDB.LadeMesswertePrim(aPI: int64; aULfd: Integer; aStatus: TMesswertInfoStatus; aAngelegtAm: TDateTime; aOrderBy: array of TMesswertInfoOrderBy; aDatasource: TDataSource = nil): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  fqMesswertInfo.Close;
  try
    fqMesswertInfo.Sql.Clear;
    fqMesswertInfo.Sql.AddStrings(fSelectSqlMesswerteInfo);
    fqMesswertInfo.Sql.AddStrings(fWhereMesswertInfo);

    if(Length(aOrderBy) > 0)then
    begin
      fqMesswertInfo.Sql.Add('Order by');
      for I := 0 to Length(aOrderBy)-1 do
      begin
        if(i > 0)then
          fqMesswertInfo.Sql.Add(',' + cMesswertInfoOrderBy[aOrderBy[i]])
        else
          fqMesswertInfo.Sql.Add(cMesswertInfoOrderBy[aOrderBy[i]]);
      end;
    end;

    mPara := fqMesswertInfo.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeInt;
      mPara.Value := aPI;
    end;

    mPara := fqMesswertInfo.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := fqMesswertInfo.Parameters.FindParam('Status');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aStatus);
    end;

    mPara := fqMesswertInfo.Parameters.FindParam('AngelegtAm');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftDateTime;
      mPara.Value := aAngelegtAm;
    end;

    fqMesswertInfo.Open;
    if(aDataSource <> nil)then
      aDataSource.Dataset := fqMesswertInfo;
    result := true;
  except
    on E : Exception do
      raise Exception.CreateFmt('TMesswertInfoDB.LadeMesswertePrim'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TMesswertInfoDB.PrepWhereDeleteID;
begin
  fWhereDeleteMesswertInfo.Add('and ID = :ID');
end;

procedure TMesswertInfoDB.PrepWhereDeletePI;
begin
  fWhereDeleteMesswertInfo.Add('and PI = :PI');
end;

procedure TMesswertInfoDB.PrepWhereDeleteStatus;
begin
  fWhereDeleteMesswertInfo.Add('and Status = :Status');
end;

procedure TMesswertInfoDB.PrepWhereDeleteUlfd;
begin
  fWhereDeleteMesswertInfo.Add('and ulfd = :ulfd');
end;

procedure TMesswertInfoDB.PrepWhereSelectAngelegtAm;
begin
  fWhereMesswertInfo.Add('and mw.AngelegtAm = :AngelegtAm');
end;

procedure TMesswertInfoDB.PrepWhereSelectPI;
begin
  fWhereMesswertInfo.Add('and mw.PI = :PI');
end;

procedure TMesswertInfoDB.PrepWhereSelectStatus;
begin
  fWhereMesswertInfo.Add('and mw.Status = :Status');
end;

procedure TMesswertInfoDB.PrepWhereSelectUlfd;
begin
  fWhereMesswertInfo.Add('and mw.ulfd = :ulfd');
end;

class procedure TMesswertInfoDB.StaticUpdateMesswertInfo(const aConnectionString: string; aPI, aULfd: Integer; aStatus: TMesswertInfoStatus; aChangeValues: TStringlistEx);
var
  mMesswertInfoDB : TMesswertInfoDB;
  mID : integer;
begin
  mMesswertInfoDB := TMesswertInfoDB.Create(aConnectionString);
  try
    mID := mMesswertInfoDB.FindMesswert(aPI,aULfd,aStatus);
    if(mID > 0)then
    begin
      mMesswertInfoDB.UpdateMesswertInfo(mID,aChangeValues);
    end;
  finally
    mMesswertInfoDB.Free;
  end;
end;

procedure TMesswertInfoDB.UpdateMesswertInfo(aID: Integer; aPara: TStringlistEx);
var
  mUpdateWerte : TStringlistEx;
  mPara : TParameter;
  I: Integer;
begin
  if(aPara.Count = 0)then
    raise Exception.Create('TMesswertInfoDB.UpdateMesswertInfo -> aPara ist nicht gesetzt!');


  if (aPara.IndexOfName('PI') < 0)
  and (aPara.IndexOfName('Status') < 0)
  and (aPara.IndexOfName('Ulfd') < 0)then
    raise Exception.Create('TMesswertInfoDB.UpdateMesswertInfo -> aPara hat keinen gültigen Wert!');

  mUpdateWerte := TStringlistEx.Create;
  try
    if (aPara.IndexOfName('PI') >= 0)then
      mUpdateWerte.Add('pi = :pi');

    if (aPara.IndexOfName('Status') >= 0)then
      mUpdateWerte.Add('Status = :Status');

    if (aPara.IndexOfName('Ulfd') >= 0)then
      mUpdateWerte.Add('Ulfd = :Ulfd');

    fqUpdateMesswertInfo.Prepared := false;
    fqUpdateMesswertInfo.SQL.Clear;
    fqUpdateMesswertInfo.SQL.Add('update ImpMesswertInfo_V set');

    for I := 0 to mUpdateWerte.Count-1 do
    begin
      if(i = 0)then
        fqUpdateMesswertInfo.SQL.Add(mUpdateWerte[i])
      else
        fqUpdateMesswertInfo.SQL.Add(',' + mUpdateWerte[i]);
    end;
  finally
    mUpdateWerte.Free;
  end;


  mPara := fqUpdateMesswertInfo.Parameters.FindParam('PI');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftLargeInt;
    mPara.Value := ValI(aPara.Values['PI']);
  end;

  mPara := fqUpdateMesswertInfo.Parameters.FindParam('Status');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := ValI(aPara.Values['Status']);
  end;

  mPara := fqUpdateMesswertInfo.Parameters.FindParam('Ulfd');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := ValI(aPara.Values['Ulfd']);
  end;

  fqUpdateMesswertInfo.SQL.Add('where ID = :ID');
  fqUpdateMesswertInfo.Parameters.ParamByName('ID').Direction := TParameterDirection.pdInput;
  fqUpdateMesswertInfo.Parameters.ParamByName('ID').DataType := TFieldType.ftInteger;
  fqUpdateMesswertInfo.Parameters.ParamByName('ID').Value := aID;

  fqUpdateMesswertInfo.Prepared := true;
  fqUpdateMesswertInfo.ExecSQL;
end;



end.
