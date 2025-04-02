unit uBasisKunde;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB ;

type
  TKundeOrderedBy = ( kobNummer, kobFirma);

  {{
  MS 21.01.2021
  Basis-Struktur "TKundeDB" und "TKundeEx"
  }
  TBasisKunde = class(TInterfacedObject)
  private
    fKundeSelectQuery: TADOQuery;
  protected
    fKundeSelectSql: TStringlist;
    fDB: TADOConnection;
    fMsgWin: THandle;
    procedure SetQueryKundeNummer(aQuery: TADOQuery; aKundeNr: Integer);
    procedure Init; virtual; abstract;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function LadeAlleKunden: Boolean; overload;
    function LadeKunde(aKundeNr: Integer; aLockType: TADOLockType; aQuery: TADOQuery = nil; aSendMessage: Boolean = true): Boolean; overload;
    function LadeKundeNr(aKundeNr: Integer): Boolean; overload;
    function LadeBrowKunde(aKundeNr: Integer; aLockType: TADOLockType; aQuery: TADOQuery = nil): Boolean; overload;
    function SucheKunde(aKundeNr: Integer): Boolean;
    class function StaticSucheKunde(aKundeNr: Integer): Boolean;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property KundeSelectQuery: TADOQuery read fKundeSelectQuery;
  end;


implementation

uses
  Typen, uException, Funktion, Calls;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TBasisKunde **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TBasisKunde.Create(const aConnectionString: string);
begin
  inherited Create;
  fDB := TADOConnection.Create(nil);
  fDB.ConnectionString := aConnectionString;
  fDB.LoginPrompt := false;

  fKundeSelectQuery := TADOQuery.Create(nil);
  fKundeSelectQuery.Connection := fDB;
  fKundeSelectQuery.Prepared := true;

  fKundeSelectSql := TStringlist.Create;
  Init();
end;

destructor TBasisKunde.Destroy;
begin
  fKundeSelectSql.Free;
  fKundeSelectQuery.Free;
  fDB.Free;
  inherited Destroy;
end;

function TBasisKunde.LadeAlleKunden: Boolean;
begin
  KundeSelectQuery.SQL.Clear;
  KundeSelectQuery.SQL.AddStrings(fKundeSelectSql);

  KundeSelectQuery.Open;
  result := not KundeSelectQuery.IsEmpty;
end;

function TBasisKunde.LadeBrowKunde(aKundeNr: Integer; aLockType: TADOLockType; aQuery: TADOQuery = nil): Boolean;
begin
  if Assigned(aQuery)
  then result := LadeKunde(aKundeNr, aLockType,aQuery, false)
  else result := LadeKunde(aKundeNr, aLockType,fKundeSelectQuery, false);
end;

function TBasisKunde.LadeKunde(aKundeNr: Integer; aLockType: TADOLockType; aQuery: TADOQuery = nil; aSendMessage: Boolean = true): Boolean;
begin
  try
    if not Assigned(aQuery)
    then aQuery := fKundeSelectQuery;

    if not Assigned(aQuery.Connection)
    then aQuery.Connection := fKundeSelectQuery.Connection;

    aQuery.Close;
    aQuery.Sql.Clear;
    aQuery.SQL.AddStrings(fKundeSelectSql);
    SetQueryKundeNummer(aQuery, aKundeNr);
    aQuery.LockType := aLockType;

    if (aLockType = TADOLockType.ltBatchOptimistic)
    then begin
      aQuery.CursorLocation := clUseClient;
      aQuery.CursorType := ctStatic;
    end;

    aQuery.Open;
//    LadisSaveToFile(fKundeSelectQuery.Sql);
    result := not aQuery.IsEmpty;
  except
    on E:Exception
    do begin
      if Assigned(aQuery.Connection)
      then raise ELadisException.Create('TBasisKunde.LadeKunde'+#13#10+aQuery.Connection.ConnectionString+#13#10+E.Message)
      else raise ELadisException.Create('TBasisKunde.LadeKunde'+#13#10+aQuery.ConnectionString+#13#10+E.Message);
    end;
  end;


  if aSendMessage
  then begin
    PostMessage(MsgWin, cOnKundeSelected,Integer(aQuery),0);
    Application.ProcessMessages;
  end;
end;

function TBasisKunde.LadeKundeNr(aKundeNr: Integer): Boolean;
begin
  try
    result := LadeKunde(aKundeNr,
                        TAdoLockType.ltOptimistic,
                        fKundeSelectQuery,
                        false // aSendMessage
                        )
  except
    on E:Exception
    do begin
      if Assigned(fKundeSelectQuery.Connection)
      then raise ELadisException.Create('TBasisKunde.LadeKundeNr'+#13#10+fKundeSelectQuery.Connection.ConnectionString+#13#10+E.Message)
      else raise ELadisException.Create('TBasisKunde.LadeKundeNr'+#13#10+fKundeSelectQuery.ConnectionString+#13#10+E.Message);
    end;
  end;
end;

procedure TBasisKunde.SetQueryKundeNummer(aQuery: TADOQuery; aKundeNr: Integer);
begin
  aQuery.SQL.Add('and Nummer = :KundeNummer');
  aQuery.Parameters.ParamByName('KundeNummer').DataType := ftInteger;
  aQuery.Parameters.ParamByName('KundeNummer').Direction := pdInput;
  aQuery.Parameters.ParamByName('KundeNummer').Value := aKundeNr;
end;

class function TBasisKunde.StaticSucheKunde(aKundeNr: Integer): Boolean;
var
  mKundeDB : TBasisKunde;
begin
  mKundeDB := TBasisKunde.Create(Main.CurrentConString);
  try
    result := mKundeDB.SucheKunde(aKundeNr);
  finally
    mKundeDB.Free;
  end;
end;

function TBasisKunde.SucheKunde(aKundeNr: Integer): Boolean;
begin
  LadeKunde(aKundeNr, TADOLockType.ltOptimistic, fKundeSelectQuery, false);
  result := not fKundeSelectQuery.IsEmpty;
end;



end.
