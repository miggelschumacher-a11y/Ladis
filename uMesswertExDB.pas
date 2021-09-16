unit uMesswertExDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB;

type
  TMesswertExDB = class(TInterfacedObject)
  private
    fConString: string;
    fSelectQuery: TAdoQuery;
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    fIU_MesswertEx: TADOStoredProc;
    procedure PrepPI_WhereSql;
    procedure PrepParaNrWhereSql;
    procedure PrepUlfdWhereSql;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: LongWord; aUlfd, aParaNr: Integer): Boolean;
  public
    constructor Create(const aConString: string);
    destructor Destroy; override;
    function LadePI_Ulfd_ParaNr(aPI: LongWord; aUlfd, aParaNr: Integer): Boolean;
    procedure IU_MesswertEx(aPI: LongWord; aUlfd, aParaNr: Integer; aMaxwert: Double; aID: Integer = 0);
    property SelectQuery: TAdoQuery read fSelectQuery;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TMesswertExDB ***************************************************************************************************************************************************************************************************************************************************
}
constructor TMesswertExDB.Create(const aConString: string);
begin
  inherited Create;
  fConString := aConString;

  fSelectSql := TStringList.Create();
  fSelectSql.Add('Select');
  fSelectSql.Add(' ID');
  fSelectSql.Add(',PI');
  fSelectSql.Add(',ulfd');
  fSelectSql.Add(',ParaNr');
  fSelectSql.Add(',Maxwert');
  fSelectSql.Add('FROM MesswertEx_V');
  fSelectSql.Add('where 1=1');

  fWhereSql := TStringList.Create();
  fIU_MesswertEx := TADOStoredProc.Create(nil);
  fIU_MesswertEx.ConnectionString := aConString;
  fIU_MesswertEx.ProcedureName := 'prcIU_MesswertEx';
  fIU_MesswertEx.Parameters.Refresh;

  fSelectQuery := TAdoQuery.Create(nil);
  fSelectQuery.ConnectionString := aConString;
end;

destructor TMesswertExDB.Destroy;
begin
  FreeAndNil(fSelectQuery);
  FreeAndNil(fWhereSql);
  FreeAndNil(fIU_MesswertEx);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

procedure TMesswertExDB.IU_MesswertEx(aPI: LongWord; aUlfd, aParaNr: Integer; aMaxwert: Double; aID: Integer = 0);
begin
  fIU_MesswertEx.Parameters.ParamByName('@ID').Value := aID;
  fIU_MesswertEx.Parameters.ParamByName('@PI').Value := aPI;
  fIU_MesswertEx.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fIU_MesswertEx.Parameters.ParamByName('@ParaNr').Value := aParaNr;
  fIU_MesswertEx.Parameters.ParamByName('@MaxWert').Value := aMaxWert;
  fIU_MesswertEx.ExecProc;
end;

function TMesswertExDB.LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: LongWord; aUlfd, aParaNr: Integer): Boolean;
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

      mPara := aQuery.Parameters.FindParam('ParaNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aParaNr;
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

function TMesswertExDB.LadePI_Ulfd_ParaNr(aPI: LongWord; aUlfd, aParaNr: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  result := LadeDaten(fSelectQuery,
                      0, //ID
                      aPI,
                      aUlfd,
                      aParaNr);
end;

procedure TMesswertExDB.PrepParaNrWhereSql;
begin
  fWhereSql.Add('and ParaNr = :ParaNr');
end;

procedure TMesswertExDB.PrepPI_WhereSql;
begin
  fWhereSql.Add('and PI = :PI');
end;

procedure TMesswertExDB.PrepUlfdWhereSql;
begin
  fWhereSql.Add('and Ulfd = :Ulfd');
end;



end.
