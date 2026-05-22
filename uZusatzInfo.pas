unit uZusatzInfo;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, System.Generics.Collections,
  Data.DB, Data.Win.ADODB, Typen, uNummernliste;

type
  TZusatzInfo = class(TInterfacedObject)
  private
    fNummernListe: TNummernListe;
    fDBxxx: TAdoConnection;
    fSelectZusatzInfoSql: TStringlist;
    fWhereZusatzInfoSql: TStringlist;
    fZusatzInfoDelQuery: TADOQuery;
    fZusatzInfoInsQuery: TADOQuery;
    fZusatzInfoQuery: TADOQuery;
    fZusatzInfoUpQuery: TADOQuery;
    fConnection: TAdoConnection;
    procedure PrepWhereSelectPI(aWhereSql: TStringlist);
    procedure PrepWhereSelectUlfd(aWhereSql: TStringlist);
  public
    constructor Create(aConnection: TAdoConnection);
    destructor Destroy; override;
    function LadePrim(aPI: Int64; aULfd: integer): Boolean;
    procedure LadeZusatzInfoPI(aPI: Int64);
    procedure LadeZusatzInfoUlfd(aPI: Int64; aULfd: Integer);
    function FindZusatzInfo(aPI: Int64; aULfd: Integer; aNummerListe: TNummernListe): Boolean;
    class function StaticFindZusatzInfo(aConnection: TAdoConnection; aPI: Int64; aULfd: Integer): Boolean; overload;
    class function StaticFindZusatzInfo(aConnection: TAdoConnection; aPI: Int64; aULfd: Integer; aNummerListe: TNummernListe): Boolean; overload;
    procedure Loesche(aPI: Int64; aULfd: Integer);
    class procedure StaticLoesche(aConnection: TAdoConnection; aPI: Int64; aULfd: Integer);
    property NummernListe: TNummernListe read fNummernListe write fNummernListe;
    property ZusatzInfoQuery: TADOQuery read fZusatzInfoQuery;
  end;


implementation

uses dDB;

const
  cMaxAnzText = 5;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TZusatzInfo **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TZusatzInfo.Create(aConnection: TAdoConnection);
begin
  inherited Create;
  fNummernListe := TNummernListe.Create;
  fConnection := aConnection;

  fWhereZusatzInfoSql := TStringList.Create();
  fSelectZusatzInfoSql := TStringList.Create();

  // Select
  fZusatzInfoQuery := TADOQuery.Create(nil);
  fZusatzInfoQuery.Connection := fConnection;
  fSelectZusatzInfoSql.Add('SELECT ID');
  fSelectZusatzInfoSql.Add(',PI');
  fSelectZusatzInfoSql.Add(',ULfd');
  fSelectZusatzInfoSql.Add(',TextNr');
  fSelectZusatzInfoSql.Add(',LfdNr'); // Reihenfolge innerhalb der PI
  fSelectZusatzInfoSql.Add(',AngelegtAm');
  fSelectZusatzInfoSql.Add(',AngelegtVon');
  fSelectZusatzInfoSql.Add('FROM ZusatzText_V');
  fSelectZusatzInfoSql.Add('where 1=1');

  //Insert
  fZusatzInfoInsQuery := TADOQuery.Create(nil);
  fZusatzInfoInsQuery.Connection := fConnection;
  fZusatzInfoInsQuery.SQL.Add('insert into ZusatzText_V');
  fZusatzInfoInsQuery.SQL.Add('(');
  fZusatzInfoInsQuery.SQL.Add(' Ulfd');
  fZusatzInfoInsQuery.SQL.Add(',TextNr');
  fZusatzInfoInsQuery.SQL.Add(',LfdNr'); // Reihenfolge innerhalb der PI
  fZusatzInfoInsQuery.SQL.Add(',AngelegtVon');
  fZusatzInfoInsQuery.SQL.Add(')');
  fZusatzInfoInsQuery.SQL.Add('values');
  fZusatzInfoInsQuery.SQL.Add('(');
  fZusatzInfoInsQuery.SQL.Add(' :Ulfd');
  fZusatzInfoInsQuery.SQL.Add(',:TextNr');
  fZusatzInfoInsQuery.SQL.Add(',:LfdNr'); // Reihenfolge innerhalb der PI
  fZusatzInfoInsQuery.SQL.Add(',:AngelegtVon');
  fZusatzInfoInsQuery.SQL.Add(')');
  fZusatzInfoInsQuery.Prepared := true;
  // Update
  fZusatzInfoUpQuery := TADOQuery.Create(nil);
  fZusatzInfoUpQuery.Connection :=  fConnection;
  fZusatzInfoUpQuery.SQL.Add('update ZusatzText_V set');
  fZusatzInfoUpQuery.SQL.Add(' Ulfd = :Ulfd');
  fZusatzInfoUpQuery.SQL.Add(',TextNr = :TextNr');
  fZusatzInfoUpQuery.SQL.Add(',LfdNr = :LfdNr'); // Reihenfolge innerhalb der PI
  fZusatzInfoUpQuery.SQL.Add('where ID = :ID');
  fZusatzInfoUpQuery.Prepared := true;
  // Delete
  fZusatzInfoDelQuery := TADOQuery.Create(nil);
  fZusatzInfoDelQuery.Connection := fConnection;
  fZusatzInfoDelQuery.SQL.Add('Delete from ZusatzText_V where PI = :PI and Ulfd = :Ulfd');
  fZusatzInfoDelQuery.Prepared := true;
end;

destructor TZusatzInfo.Destroy;
begin
  FreeAndNil(fZusatzInfoDelQuery);
  FreeAndNil(fZusatzInfoUpQuery);
  FreeAndNil(fZusatzInfoInsQuery);
  FreeAndNil(fZusatzInfoQuery);
  FreeAndNil(fSelectZusatzInfoSql);
  FreeAndNil(fWhereZusatzInfoSql);
//  FreeAndNil(fDB);
  inherited Destroy;
end;

function TZusatzInfo.FindZusatzInfo(aPI: Int64; aULfd: Integer; aNummerListe: TNummernListe): Boolean;
var
  I: Integer;
begin
  result := false;
  aNummerListe.Clear;
  fWhereZusatzInfoSql.clear;
  PrepWhereSelectPI(fWhereZusatzInfoSql);
  PrepWhereSelectUlfd(fWhereZusatzInfoSql);
  if LadePrim(aPI,aUlfd) then
  begin
    ZusatzInfoQuery.First;
    while not ZusatzInfoQuery.Eof do begin
      if (aNummerListe.Count >= aNummerListe.MaxAnzahl)then
        exit;

      if (ZusatzInfoQuery.FieldByName('TextNr').AsInteger > 0)then
        aNummerListe.Add(ZusatzInfoQuery.FieldByName('TextNr').AsInteger);

      ZusatzInfoQuery.Next;
    end; //while
  end;//if
  result := (aNummerListe.Count > 0);
end;

function TZusatzInfo.LadePrim(aPI: Int64; aULfd: integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  fZusatzInfoQuery.Close;
  try
    fZusatzInfoQuery.Sql.Clear;
    fZusatzInfoQuery.Sql.AddStrings(fSelectZusatzInfoSql);
    fZusatzInfoQuery.Sql.AddStrings(fWhereZusatzInfoSql);

    mPara := fZusatzInfoQuery.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := IntToStr(aPI);
    end;

    mPara := fZusatzInfoQuery.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    fZusatzInfoQuery.Open;
    result := not fZusatzInfoQuery.IsEmpty;
  except
    on E : Exception do
      raise Exception.CreateFmt('TZuSatzInfo.LadePrim'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TZusatzInfo.LadeZusatzInfoPI(aPI: Int64);
begin
  fWhereZusatzInfoSql.clear;
  PrepWhereSelectPI(fWhereZusatzInfoSql);
  LadePrim(aPI,0);
end;

procedure TZusatzInfo.LadeZusatzInfoUlfd(aPI: Int64; aULfd: Integer);
begin
  fWhereZusatzInfoSql.clear;
  PrepWhereSelectPI(fWhereZusatzInfoSql);
  PrepWhereSelectUlfd(fWhereZusatzInfoSql);
  LadePrim(aPI, aUlfd);
end;

procedure TZusatzInfo.Loesche(aPI: Int64; aULfd: Integer);
begin
  fZusatzInfoDelQuery.Parameters.ParamByName('PI').Value := aPI;
  fZusatzInfoDelQuery.Parameters.ParamByName('Ulfd').Value := aUlfd;
  fZusatzInfoDelQuery.ExecSQL;
end;

procedure TZusatzInfo.PrepWhereSelectPI(aWhereSql: TStringlist);
begin
  aWhereSql.Add('and PI = :PI');
end;

procedure TZusatzInfo.PrepWhereSelectUlfd(aWhereSql: TStringlist);
begin
  aWhereSql.Add('and Ulfd = :Ulfd');
end;

class function TZusatzInfo.StaticFindZusatzInfo(aConnection: TAdoConnection; aPI: Int64; aULfd: Integer): Boolean;
var
  mZusatzInfo: TZusatzInfo;
  mNummerListe : TNummernListe;
begin
  mZusatzInfo := TZusatzInfo.Create(aConnection);
  mNummerListe := TNummernListe.Create;
  try
    result := mZusatzInfo.FindZusatzInfo(aPI, aULfd, mNummerListe);
  finally
    mNummerListe.Free;
    mZusatzInfo.Free;
  end;
end;

class function TZusatzInfo.StaticFindZusatzInfo(aConnection: TAdoConnection; aPI: Int64; aULfd: Integer; aNummerListe: TNummernListe): Boolean;
var
  mZusatzInfo: TZusatzInfo;
begin
  mZusatzInfo := TZusatzInfo.Create(aConnection);
  try
    result := mZusatzInfo.FindZusatzInfo(aPI, aULfd, aNummerListe);
  finally
    mZusatzInfo.Free;
  end;
end;

class procedure TZusatzInfo.StaticLoesche(aConnection: TAdoConnection; aPI: Int64; aULfd: Integer);
var
  mZusatzInfo: TZusatzInfo;
begin
  mZusatzInfo := TZusatzInfo.Create(aConnection);
  try
    mZusatzInfo.Loesche(aPI,aUlfd);
  finally
    mZusatzInfo.Free;
  end;
end;



end.
