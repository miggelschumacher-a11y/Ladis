unit uLfdNr;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen, uStringlistEx;

type
  TLfdNrTyp = ( PI );

  TLfdnr = class(TInterfacedObject)
  private
    fDB: TADOConnection;
    fqLastLfdNr: TADOQuery;
    fqServerDate: TADOQuery;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function GetLastLfdnr(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; out aIsEmpty: Boolean; out aID: Integer; aAutoClose: TAutoCloseQuery = acqAutoCloseQuery): Integer;
    function GetServerDate: TDateTime;
    procedure HoleFreieLfdNrVonBis(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; out aVon, aBis: integer; aAnzahl: integer = 1); overload;
    procedure HoleFreieLfdNrVonBis(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; aLfdNrListe: TStringlistEx; aAnzahl: integer = 1); overload;
    procedure NeueLfdNr(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; aNr: Integer = 1);
    class function Static_GetLastLfdnr(const aConnectionString: string; aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime): Integer; overload; static;
    class function Static_GetServerDate(const aConnectionString: string): TDateTime;
    class procedure Static_HoleFreieLfdNrVonBis(const aConnectionString: string; aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; out aVon, aBis: integer; aAnzahl: integer = 1); overload;
    class procedure Static_HoleFreieLfdNrVonBis(const aConnectionString: string; aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; aLfdNrListe: TStringlistEx; aAnzahl: integer = 1); overload;
    procedure UpdateLfdNr(aID: Integer; aNr: Integer = 1);
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, System.TypInfo, ActiveX;

{
****************************************************************************************************************************************************************************************************************************************************** TLfdnr ******************************************************************************************************************************************************************************************************************************************************
}
constructor TLfdnr.Create(const aConnectionString: string);
begin
  inherited Create;
  fDB := TADOConnection.Create(nil);
  fDB.LoginPrompt := false;
  fDB.ConnectionString := aConnectionString;
  fDB.IsolationLevel := TIsolationLevel.ilSerializable;

  fqLastLfdNr := TADOQuery.Create(nil);
  fqLastLfdNr.Connection := fDB;
  fqLastLfdNr.Sql.Add('select id, typ ,datum , nr');
//  fqLastLfdNr.Sql.Add('from Lfdnr WITH (ROWLOCK HOLDLOCK )');
  fqLastLfdNr.Sql.Add('from Lfdnr WITH (XLOCK)');
  fqLastLfdNr.Sql.Add('where Typ = :Typ');
  fqLastLfdNr.Sql.Add('and CONVERT(date, Datum) = CONVERT(date, :Datum)');
  fqLastLfdNr.Parameters.ParamByName('Typ').Direction := TParameterDirection.pdInput;
  fqLastLfdNr.Parameters.ParamByName('Typ').DataType := ftString;
  fqLastLfdNr.Parameters.ParamByName('Datum').Direction := TParameterDirection.pdInput;
  fqLastLfdNr.Parameters.ParamByName('Datum').DataType := ftDateTime;
  fqLastLfdNr.Prepared := true;

  fqServerDate := TADOQuery.Create(nil);
  fqServerDate.Connection := fDB;
  fqServerDate.Sql.Add('select GetDate() as ServerDate');
  fqServerDate.Prepared := true;
end;

destructor TLfdnr.Destroy;
begin
  fqLastLfdNr.Free;
  fqServerDate.Free;
  fDB.Free;
end;

function TLfdnr.GetLastLfdnr(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; out aIsEmpty: Boolean; out aID: Integer; aAutoClose: TAutoCloseQuery = acqAutoCloseQuery): Integer;
begin
  fqLastLfdNr.Close;
  fqLastLfdNr.Parameters.ParamByName('Typ').Value := GetEnumName(TypeInfo(TLfdNrTyp),Ord(aLfdNrTyp));
  fqLastLfdNr.Parameters.ParamByName('Datum').Value := aDatum;
  fqLastLfdNr.Open;
  aID := fqLastLfdNr.FieldByName('ID').AsInteger;
  result := fqLastLfdNr.FieldByName('Nr').AsInteger;
  aIsEmpty := fqLastLfdNr.IsEmpty;
  if(aAutoClose = acqAutoCloseQuery)then
    fqLastLfdNr.Close;
end;

function TLfdnr.GetServerDate: TDateTime;
begin
  fqServerDate.Close;
  fqServerDate.Open;
  result := fqServerDate.FieldByName('ServerDate').AsDateTime;
end;

procedure TLfdnr.HoleFreieLfdNrVonBis(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; out aVon, aBis: integer; aAnzahl: integer = 1);
var
  mIsEmpty: Boolean;
  mID : Integer;
begin
  try
    aVon := GetLastLfdnr(aLfdNrTyp, aDatum, mIsEmpty, mID, TAutoCloseQuery.acqDoNotAutoCloseQuery) + 1;
    aBis := aVon + aAnzahl - 1;
    if mIsEmpty then
    begin
      NeueLfdNr(aLfdNrTyp, aDatum, 0);
      HoleFreieLfdNrVonBis(aLfdNrTyp, aDatum, aVon, aBis, aAnzahl);
      exit;
    end;
    UpdateLfdNr(mID, aBis);
  finally
    fqLastLfdNr.Close;
  end;
end;

procedure TLfdnr.HoleFreieLfdNrVonBis(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; aLfdNrListe: TStringlistEx; aAnzahl: integer = 1);
var
  mVon, mBis : Integer;
  I: Integer;
begin
  fDB.BeginTrans;
  try
    HoleFreieLfdNrVonBis(aLfdNrTyp, aDatum, mVon, mBis, aAnzahl);
    for I := mVon to mBis do
    begin
      aLfdNrListe.Add(IntToStr(i));
    end;
  finally
    fDB.CommitTrans;
  end;
end;

procedure TLfdnr.NeueLfdNr(aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; aNr: Integer = 1);
var
  mQuery : TADOQuery;
begin
  mQuery := TADOQuery.Create(nil);
  try
    mQuery.Connection := fDB;
    mQuery.Sql.Add('insert into LfdNr( typ ,datum , nr)values(:typ ,:datum , :nr)');
    mQuery.Parameters.ParamByName('Typ').Direction := TParameterDirection.pdInput;
    mQuery.Parameters.ParamByName('Typ').DataType := ftString;
    mQuery.Parameters.ParamByName('Typ').Value := GetEnumName(TypeInfo(TLfdNrTyp),Ord(aLfdNrTyp));
    mQuery.Parameters.ParamByName('Datum').Direction := TParameterDirection.pdInput;
    mQuery.Parameters.ParamByName('Datum').DataType := ftDateTime;
    mQuery.Parameters.ParamByName('Datum').Value := aDatum;
    mQuery.Parameters.ParamByName('Nr').Direction := TParameterDirection.pdInput;
    mQuery.Parameters.ParamByName('Nr').DataType := ftInteger;
    mQuery.Parameters.ParamByName('Nr').Value := aNr;
    mQuery.Prepared := true;
    mQuery.ExecSQL;
  finally
    mQuery.Free;
  end;
end;

class function TLfdnr.Static_GetLastLfdnr(const aConnectionString: string; aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime): Integer;
var
  mLfdnr : TLfdnr;
  mDummy : Boolean;
  mID : integer;
begin
  mLfdnr := TLfdnr.Create(aConnectionString);
  try
    result := mLfdnr.GetLastLfdnr(aLfdNrTyp, aDatum, mDummy, mID);
  finally
    mLfdnr.Free;
  end;
end;

class function TLfdnr.Static_GetServerDate(const aConnectionString: string): TDateTime;
var
  mLfdnr : TLfdnr;
begin
  mLfdnr := TLfdnr.Create(aConnectionString);
  try
    result := mLfdnr.GetServerDate;
  finally
    mLfdnr.Free;
  end;
end;

class procedure TLfdnr.Static_HoleFreieLfdNrVonBis(const aConnectionString: string; aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; out aVon, aBis: integer; aAnzahl: integer = 1);
var
  mLfdnr : TLfdnr;
begin
  mLfdnr := TLfdnr.Create(aConnectionString);
  try
    mLfdnr.HoleFreieLfdNrVonBis(aLfdNrTyp, aDatum, aVon, aBis, aAnzahl);
  finally
    mLfdnr.Free;
  end;
end;

class procedure TLfdnr.Static_HoleFreieLfdNrVonBis(const aConnectionString: string; aLfdNrTyp: TLfdNrTyp; aDatum: TDateTime; aLfdNrListe: TStringlistEx; aAnzahl: integer = 1);
var
  mLfdnr : TLfdnr;
  mVon, mBis: integer;
  I: Integer;
begin
  mLfdnr := TLfdnr.Create(aConnectionString);
  try
    mLfdnr.HoleFreieLfdNrVonBis(aLfdNrTyp, aDatum, mVon, mBis, aAnzahl);
    aLfdNrListe.Clear;
    for I := mVon to mBis do
    begin
      aLfdNrListe.Add(IntToStr(i));
    end;
  finally
    mLfdnr.Free;
  end;
end;

procedure TLfdnr.UpdateLfdNr(aID: Integer; aNr: Integer = 1);
var
  mQuery : TADOQuery;
begin
  mQuery := TADOQuery.Create(nil);
  try
    mQuery.Connection := fDB;
    mQuery.Sql.Add('update LfdNr set');
    mQuery.Sql.Add(' Nr = :Nr');
    mQuery.Sql.Add('where ID = :ID');
    mQuery.Parameters.ParamByName('Nr').Direction := TParameterDirection.pdInput;
    mQuery.Parameters.ParamByName('Nr').DataType := ftInteger;
    mQuery.Parameters.ParamByName('Nr').Value := aNr;
    mQuery.Parameters.ParamByName('ID').Direction := TParameterDirection.pdInput;
    mQuery.Parameters.ParamByName('ID').DataType := ftInteger;
    mQuery.Parameters.ParamByName('ID').Value := aID;
    mQuery.Prepared := true;
    mQuery.ExecSQL;
  finally
    mQuery.Free;
  end;
end;


end.


