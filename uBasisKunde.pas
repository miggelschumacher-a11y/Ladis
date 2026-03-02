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
    fDelete_Kunde_AnalyseAI_Proc: TADOStoredProc;
    fIU_Kunde_AnalyseAI_Proc: TADOStoredProc;
    fKunde_AnalyseAI_Query: TADOQuery;
    fKunde_AnalyseAI_WhereSql: TStringList;
    function LadeKunde_AnalyseAI_V(aID, aKundeNr, aAnalyseNr: integer; aLockType: TADOLockType): Boolean; overload;
    function MakeKunde_AnalyseAI_Sql: string;
    procedure PrepKundeAnalyseAI_AnalyseNr;
    procedure PrepKundeAnalyseAI_ID;
    procedure PrepKundeAnalyseAI_KundeNr;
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
    function LadeKundeAnalyseAI_AnalyseNr(aAnalyseNr: integer; aLockType: TADOLockType): Boolean;
    function LadeKundeAnalyseAI_ID(aID: Integer; aLockType: TADOLockType): Boolean;
    function LadeKundeAnalyseAI_KundeNr(aKundeNr: Integer; aLockType: TADOLockType = TAdoLockType.ltOptimistic): Boolean;
    function LadeKundeAnalyseAI_KundeNr_AnalyseNr(aKundeNr, aAnalyseNr: Integer; aLockType: TADOLockType = TAdoLockType.ltOptimistic): Boolean;
    procedure Loesche_Kunde_AnalyseAI(aID: Integer);
    function SpeicherKunde_AnalyseAI(aID, aKundeNr, aAnalyseNr: Integer; const aAngelegtVon: string; aAngelegtAm: TDateTime): Integer;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property KundeSelectQuery: TADOQuery read fKundeSelectQuery;
    property Kunde_AnalyseAI_Query: TADOQuery read fKunde_AnalyseAI_Query;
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
  fKunde_AnalyseAI_Query := TADOQuery.Create(nil);
  fKunde_AnalyseAI_Query.Connection := fDB;
  fKunde_AnalyseAI_Query.Prepared := true;
  fDelete_Kunde_AnalyseAI_Proc:= TADOStoredProc.Create(nil);
  fDelete_Kunde_AnalyseAI_Proc.Connection := fDB;
  fDelete_Kunde_AnalyseAI_Proc.ProcedureName := 'D_Kunde_AnalyseAI';
  fIU_Kunde_AnalyseAI_Proc:= TADOStoredProc.Create(nil);
  fIU_Kunde_AnalyseAI_Proc.Connection := fDB;
  fIU_Kunde_AnalyseAI_Proc.ProcedureName := 'IU_Kunde_AnalyseAI';
  Init();
  fKunde_AnalyseAI_WhereSql := TStringList.Create();
end;

destructor TBasisKunde.Destroy;
begin
  FreeAndNil(fKunde_AnalyseAI_WhereSql);
  FreeAndNil(fKunde_AnalyseAI_Query);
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

function TBasisKunde.LadeKundeAnalyseAI_AnalyseNr(aAnalyseNr: integer; aLockType: TADOLockType): Boolean;
begin
  fKunde_AnalyseAI_WhereSql.Clear;
  PrepKundeAnalyseAI_AnalyseNr;
  result := LadeKunde_AnalyseAI_V(0, // aID
                                  0, // aKundeNr
                                  aAnalyseNr,
                                  aLockType
                                  );
end;

function TBasisKunde.LadeKundeAnalyseAI_ID(aID: Integer; aLockType: TADOLockType): Boolean;
begin
  fKunde_AnalyseAI_WhereSql.Clear;
  PrepKundeAnalyseAI_ID;
  result := LadeKunde_AnalyseAI_V(aID,
                                  0, // aKundeNr,
                                  0, // aAnalyseNr,
                                  aLockType
                                  );
end;

function TBasisKunde.LadeKundeAnalyseAI_KundeNr(aKundeNr: Integer; aLockType: TADOLockType = TAdoLockType.ltOptimistic): Boolean;
begin
  fKunde_AnalyseAI_WhereSql.Clear;
  PrepKundeAnalyseAI_KundeNr;
  result := LadeKunde_AnalyseAI_V(0, // aID
                                  aKundeNr,
                                  0, // aAnalyseNr
                                  aLockType
                                  );
end;

function TBasisKunde.LadeKundeAnalyseAI_KundeNr_AnalyseNr(aKundeNr, aAnalyseNr: Integer; aLockType: TADOLockType = TAdoLockType.ltOptimistic): Boolean;
begin
  fKunde_AnalyseAI_WhereSql.Clear;
  PrepKundeAnalyseAI_KundeNr;
  PrepKundeAnalyseAI_AnalyseNr;
  result := LadeKunde_AnalyseAI_V(0, // aID
                                  aKundeNr,
                                  aAnalyseNr,
                                  aLockType
                                  );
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

function TBasisKunde.LadeKunde_AnalyseAI_V(aID, aKundeNr, aAnalyseNr: integer; aLockType: TADOLockType): Boolean;
var
  mPara : TParameter;
begin
  try
    Kunde_AnalyseAI_Query.Close;
    Kunde_AnalyseAI_Query.Sql.Text := MakeKunde_AnalyseAI_Sql;
    Kunde_AnalyseAI_Query.LockType := aLockType;

    if (aLockType = TADOLockType.ltBatchOptimistic)
    then begin
      Kunde_AnalyseAI_Query.CursorLocation := clUseClient;
      Kunde_AnalyseAI_Query.CursorType := ctStatic;
    end;

    Kunde_AnalyseAI_Query.Sql.AddStrings(fKunde_AnalyseAI_WhereSql);

    mPara := Kunde_AnalyseAI_Query.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := Kunde_AnalyseAI_Query.Parameters.FindParam('KundeNr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aKundeNr;
    end;

    mPara := Kunde_AnalyseAI_Query.Parameters.FindParam('AnalyseNr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseNr;
    end;

    Kunde_AnalyseAI_Query.Open;
//    LadisSaveToFile(Kunde_AnalyseAI_Query.Sql);
    result := not Kunde_AnalyseAI_Query.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TBasisKunde.LadeKunde_AnalyseAI_V'+#13#10+E.Message)
  end;
end;

procedure TBasisKunde.Loesche_Kunde_AnalyseAI(aID: Integer);
begin
  try
    fDelete_Kunde_AnalyseAI_Proc.Parameters.Refresh;
    fDelete_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@ID').Value := aID;
    fDelete_Kunde_AnalyseAI_Proc.ExecProc;
  except
    on E:Exception
    do ELadisException.Create('TBasisKunde.Loesche_Kunde_AnalyseAI'+#13#10+E.Message)
  end;
end;

function TBasisKunde.MakeKunde_AnalyseAI_Sql: string;
var
  mSql: TStringList;
begin
  mSql:= TStringList.Create;
  try
    mSql.Add('select');
    mSql.Add('ID');
    mSql.Add(',Oberbegriff');
    mSql.Add(',AdditionalInfo');
    mSql.Add(',AngelegtAm');
    mSql.Add(',KundeNr');
    mSql.Add(',AnalyseNr');
    mSql.Add(',AngelegtVon');
    mSql.Add('from Kunde_AnalyseAI_V');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TBasisKunde.PrepKundeAnalyseAI_AnalyseNr;
begin
  fKunde_AnalyseAI_WhereSql.Add(' and AnalyseNr = :AnalyseNr');
end;

procedure TBasisKunde.PrepKundeAnalyseAI_ID;
begin
  fKunde_AnalyseAI_WhereSql.Add(' and ID = :ID');
end;

procedure TBasisKunde.PrepKundeAnalyseAI_KundeNr;
begin
  fKunde_AnalyseAI_WhereSql.Add(' and KundeNr = :KundeNr');
end;

procedure TBasisKunde.SetQueryKundeNummer(aQuery: TADOQuery; aKundeNr: Integer);
begin
  aQuery.SQL.Add('and Nummer = :KundeNummer');
  aQuery.Parameters.ParamByName('KundeNummer').DataType := ftInteger;
  aQuery.Parameters.ParamByName('KundeNummer').Direction := pdInput;
  aQuery.Parameters.ParamByName('KundeNummer').Value := aKundeNr;
end;

function TBasisKunde.SpeicherKunde_AnalyseAI(aID, aKundeNr, aAnalyseNr: Integer; const aAngelegtVon: string; aAngelegtAm: TDateTime): Integer;
begin
  try
    fIU_Kunde_AnalyseAI_Proc.Parameters.Refresh;
    fIU_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@ID').Value := aID;
    fIU_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    fIU_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    fIU_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
    fIU_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    fIU_Kunde_AnalyseAI_Proc.ExecProc;
    result := fIU_Kunde_AnalyseAI_Proc.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do ELadisException.Create('TBasisKunde.SpeicherKunde_AnalyseAI'+#13#10+E.Message)
  end;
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

