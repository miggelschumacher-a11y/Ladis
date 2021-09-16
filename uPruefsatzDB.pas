unit uPruefsatzDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB;

type
  TPruefsatzDB = class(TInterfacedObject)
  private
    fConString: string;
    fSelectQuery: TAdoQuery;
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    fUpdatePruefsatz: TADOStoredProc;
    procedure PrepPI_WhereSql;
    procedure PrepUlfdWhereSql;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: LongWord; aUlfd: Integer): Boolean;
  public
    constructor Create(const aConString: string);
    destructor Destroy; override;
    function LadePI_Ulfd(aPI: LongWord; aUlfd: Integer): Boolean;
    property SelectQuery: TAdoQuery read fSelectQuery;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TPruefsatzDB ***************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefsatzDB.Create(const aConString: string);
begin
  inherited Create;
  fConString := aConString;

  fSelectSql := TStringList.Create();
  fSelectSql.Add('Select');
  fSelectSql.Add(' ID');
  fSelectSql.Add(',PI');
  fSelectSql.Add(',ulfd');
  fSelectSql.Add(',Maxwert');
  fSelectSql.Add('FROM PruefEx_V');
  fSelectSql.Add('where 1=1');

  fWhereSql := TStringList.Create();
  fUpdatePruefsatz := TADOStoredProc.Create(nil);
  fSelectQuery := TAdoQuery.Create(nil);
end;

destructor TPruefsatzDB.Destroy;
begin
  FreeAndNil(fSelectQuery);
  FreeAndNil(fWhereSql);
  FreeAndNil(fUpdatePruefsatz);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

function TPruefsatzDB.LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: LongWord; aUlfd: Integer): Boolean;
var
  mPara : TParameter;
begin
  result := false;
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

      mPara := aQuery.Parameters.FindParam('PI');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aPI;
      end;

      mPara := aQuery.Parameters.FindParam('Ulfd');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aUlfd;
      end;

   //   LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := aQuery.Active;
    except
      on E : Exception do
        raise Exception.CreateFmt('TPuefsatzDB.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TPruefsatzDB.LadePI_Ulfd(aPI: LongWord; aUlfd: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  result := LadeDaten(fSelectQuery,
                      0, //ID
                      aPI,
                      aUlfd);
end;

procedure TPruefsatzDB.PrepPI_WhereSql;
begin
  fWhereSql.Add('and PI = :PI');
end;

procedure TPruefsatzDB.PrepUlfdWhereSql;
begin
  fWhereSql.Add('and Ulfd = :Ulfd');
end;



end.
