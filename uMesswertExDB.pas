unit uMesswertExDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uMesswertEx;

type
  TMesswertExDB = class(TInterfacedObject)
  private
    fConString: string;
    fSelectQuery: TAdoQuery;
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    fD_MesswertEx: TADOStoredProc;
    fIU_MesswertEx: TADOStoredProc;
    procedure PrepPI_WhereSql;
    procedure PrepZeileNrWhereSql;
    procedure PrepUlfdWhereSql;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: LongWord; aUlfd, aMesswertZeileNr: Integer): Boolean;
  public
    constructor Create(const aConString: string);
    destructor Destroy; override;
    function LadePI_Ulfd(aPI: LongWord; aUlfd: Integer): Integer;
    function LadePI_Ulfd_ZeileNr(aPI: LongWord; aUlfd, aMesswertZeileNr: Integer): Integer;
    procedure LoescheMesswertEx(aID: Integer); overload;
    procedure LoescheMesswertEx(aID, aPI, aUlfd: Integer); overload;
    procedure LoescheMesswertEx(aPI: LongWord; aUlfd: Integer); overload;
    procedure IU_MesswertEx(aPI: LongWord; aUlfd, aMesswertZeileNr: Integer; aMaxwert: Double; aDigits: Integer; aID: Integer = 0);
    class procedure StaticLoescheMesswertEx(const aConString: string; aPI: LongWord; aUlfd: Integer); static;
    class function StaticMaxwertExists(const aConString: string; aPI: LongWord; aUlfd: Integer): Boolean; static;
    procedure FuelleMesswertListe(aPI: LongWord; aUlfd: Integer; aMesswertListe: TMesswertExListe);
    function MaxwertExists(aPI: LongWord; aUlfd: Integer): Boolean;
    property SelectQuery: TAdoQuery read fSelectQuery;
  end;


implementation


uses Typen, uException;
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
  fSelectSql.Add(',MesswertZeileNr');
  fSelectSql.Add(',Maxwert');
  fSelectSql.Add(',Digits');
  fSelectSql.Add('FROM MesswertEx_V');
  fSelectSql.Add('where 1=1');

  fWhereSql := TStringList.Create();
  fIU_MesswertEx := TADOStoredProc.Create(nil);
  fIU_MesswertEx.ConnectionString := aConString;
  fIU_MesswertEx.ProcedureName := 'prcIU_MesswertEx';
  fIU_MesswertEx.Parameters.Refresh;

  fD_MesswertEx := TADOStoredProc.Create(nil);
  fD_MesswertEx.ConnectionString := aConString;
  fD_MesswertEx.ProcedureName := 'prcD_MesswertEx';
  fD_MesswertEx.Parameters.Refresh;

  fSelectQuery := TAdoQuery.Create(nil);
  fSelectQuery.ConnectionString := aConString;
end;

destructor TMesswertExDB.Destroy;
begin
  FreeAndNil(fD_MesswertEx);
  FreeAndNil(fSelectQuery);
  FreeAndNil(fWhereSql);
  FreeAndNil(fIU_MesswertEx);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

procedure TMesswertExDB.FuelleMesswertListe(aPI: LongWord; aUlfd: Integer; aMesswertListe: TMesswertExListe);
begin
  aMesswertListe.Clear;
  LadePI_Ulfd(aPI, aUlfd);

  fSelectQuery.First;
  while not fSelectQuery.Eof
  do begin
    aMesswertListe.Add(TMesswertEx.Create(fSelectQuery.FieldByName('PI').AsLargeInt,
                                          fSelectQuery.FieldByName('Ulfd').AsInteger,
                                          fSelectQuery.FieldByName('MesswertZeileNr').AsInteger,
                                          fSelectQuery.FieldByName('MaxWert').AsFloat,
                                          fSelectQuery.FieldByName('Digits').AsInteger,
                                          fSelectQuery.FieldByName('ID').AsInteger));
    fSelectQuery.Next;
  end;//while
end;

procedure TMesswertExDB.IU_MesswertEx(aPI: LongWord; aUlfd, aMesswertZeileNr: Integer; aMaxwert: Double; aDigits: Integer; aID: Integer = 0);
begin
  try
    fIU_MesswertEx.Parameters.ParamByName('@ID').Value := aID;
    fIU_MesswertEx.Parameters.ParamByName('@PI').Value := aPI;
    fIU_MesswertEx.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    fIU_MesswertEx.Parameters.ParamByName('@MesswertZeileNr').Value := aMesswertZeileNr;
    fIU_MesswertEx.Parameters.ParamByName('@MaxWert').Value := aMaxWert;
    fIU_MesswertEx.Parameters.ParamByName('@Digits').Value := aDigits;
    fIU_MesswertEx.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TMesswertExDB.IU_MesswertEx'+#13#10+ E.Message);
  end;
end;

function TMesswertExDB.LadeDaten(aQuery: TADOQuery; aID: Integer; aPI: LongWord; aUlfd, aMesswertZeileNr: Integer): Boolean;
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

      mPara := aQuery.Parameters.FindParam('MesswertZeileNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aMesswertZeileNr;
      end;
   //   LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := aQuery.Active;
    except
      on E : Exception
      do raise Exception.CreateFmt('TMesswertExDB.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TMesswertExDB.LadePI_Ulfd(aPI: LongWord; aUlfd: Integer): Integer;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  LadeDaten(fSelectQuery,
            0, //ID
            aPI,
            aUlfd,
            0 // ParaNr
            );
  result := fSelectQuery.FieldByName('ID').AsInteger;
end;

function TMesswertExDB.LadePI_Ulfd_ZeileNr(aPI: LongWord; aUlfd, aMesswertZeileNr: Integer): Integer;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  PrepZeileNrWhereSql;
  LadeDaten(fSelectQuery,
               0, //ID
               aPI,
               aUlfd,
               aMesswertZeileNr);
  result := fSelectQuery.FieldByName('ID').AsInteger;
end;

procedure TMesswertExDB.LoescheMesswertEx(aID: Integer);
begin
  fD_MesswertEx.Parameters.ParamByName('@ID').Value := aID;
  fD_MesswertEx.ExecProc;
end;

procedure TMesswertExDB.LoescheMesswertEx(aID, aPI, aUlfd: Integer);
begin
  fD_MesswertEx.Parameters.ParamByName('@ID').Value := aID;
  fD_MesswertEx.Parameters.ParamByName('@PI').Value := aPI;
  fD_MesswertEx.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fD_MesswertEx.ExecProc;
end;

procedure TMesswertExDB.LoescheMesswertEx(aPI: LongWord; aUlfd: Integer);
begin
  fD_MesswertEx.Parameters.ParamByName('@PI').Value := aPI;
  fD_MesswertEx.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fD_MesswertEx.ExecProc;
end;

function TMesswertExDB.MaxwertExists(aPI: LongWord; aUlfd: Integer): Boolean;
begin
  result := false;
  if(LadePI_Ulfd(aPI, aUlfd) > 0)
  then begin
    fSelectQuery.First;
    while not fSelectQuery.Eof
    do begin
      if (fSelectQuery.FieldByName('MaxWert').AsFloat > 0)
      then begin
        result := true;
        exit;
      end;//if
      fSelectQuery.Next;
    end;//while
  end;//if
end;

procedure TMesswertExDB.PrepPI_WhereSql;
begin
  fWhereSql.Add('and PI = :PI');
end;

procedure TMesswertExDB.PrepUlfdWhereSql;
begin
  fWhereSql.Add('and Ulfd = :Ulfd');
end;

procedure TMesswertExDB.PrepZeileNrWhereSql;
begin
  fWhereSql.Add('and MesswertZeileNr = :MesswertZeileNr');
end;

class procedure TMesswertExDB.StaticLoescheMesswertEx(const aConString: string; aPI: LongWord; aUlfd: Integer);
var
  mMesswertExDB : TMesswertExDB;
begin
  mMesswertExDB := TMesswertExDB.Create(aConstring);
  try
    mMesswertExDB.LoescheMesswertEx(aPI, aUlfd);
  finally
    mMesswertExDB.Free;
  end;
end;

class function TMesswertExDB.StaticMaxwertExists(const aConString: string; aPI: LongWord; aUlfd: Integer): Boolean;
var
  mMesswertExDB : TMesswertExDB;
begin
  mMesswertExDB := TMesswertExDB.Create(aConstring);
  try
    result := mMesswertExDB.MaxwertExists(aPI, aUlfd);
  finally
    mMesswertExDB.Free;
  end;
end;



end.
