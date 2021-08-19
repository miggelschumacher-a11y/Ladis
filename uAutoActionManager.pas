unit uAutoActionManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uStringlistEx, uBasisAutoAction;

type
  TAutoActionManager = class(TObject)
  private
    fDB: TAdoConnection;
    fSelectActionQuery: TADOQuery;
    fSelectActionSql: TStringlistEx;
    fWhereActionSql: TStringlistEx;
    fSelectTodoActionQuery: TADOQuery;
    fSelectToDoActionSql: TStringlistEx;
    fWhereToDoActionSql: TStringlistEx;
    fFehlerListe: TStringlistEx;
    function ParseCurrentAction(const aActionText: string): TAutoAction;
    procedure AddFehler(const aText: string);
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    procedure LadeActionListe;
    procedure Execute;
    class procedure StaticExecute(const aConnectionString: string);
  end;


implementation

uses
  TypInfo, uAutoPruefbericht;

{
************************************************************************************************************************************************************************************************************************************************ TAutoActionManager ************************************************************************************************************************************************************************************************************************************************
}
constructor TAutoActionManager.Create(const aConnectionString: string);
begin
  inherited Create;
  fDB := TAdoConnection.Create(nil);
  fDB.LoginPrompt := false;
  fDB.ConnectionString := aConnectionString;
  // Table -> Action
  fSelectActionSql := TStringlistEx.Create();
  fSelectActionSql.Add('SELECT ID');
  fSelectActionSql.Add(',Name');
  fSelectActionSql.Add(',ActionDescription');
  fSelectActionSql.Add(',Level1Description');
  fSelectActionSql.Add(',Level2Description');
  fSelectActionSql.Add(',Level3Description');
  fSelectActionSql.Add(',AngelegtAm');
  fSelectActionSql.Add(',AngelegtVon');
  fSelectActionSql.Add('FROM Action_V');
  fSelectActionSql.Add('where 1=1');
  fWhereActionSql := TStringlistEx.Create();

  fSelectActionQuery := TADOQuery.Create(nil);
  fSelectActionQuery.Connection := fDB;

  // Table -> TodoAction
  fSelectToDoActionSql := TStringlistEx.Create();
  fSelectToDoActionSql.Add('SELECT TD.ID');
  fSelectToDoActionSql.Add(',TD.FK_Action');
  fSelectToDoActionSql.Add(',AC.Name');
  fSelectToDoActionSql.Add(',TD.Level1');
  fSelectToDoActionSql.Add(',TD.Level2');
  fSelectToDoActionSql.Add(',TD.Level3');
  fSelectToDoActionSql.Add(',TD.OptText');
  fSelectToDoActionSql.Add(',TD.OptNummer');
  fSelectToDoActionSql.Add('FROM ToDoAction_V TD');
  fSelectToDoActionSql.Add('join Action_V AC on AC.ID = TD.FK_Action');
  fSelectToDoActionSql.Add('where 1=1');

  fSelectTodoActionQuery := TADOQuery.Create(nil);
  fSelectTodoActionQuery.Connection := fDB;

  fWhereToDoActionSql := TStringlistEx.Create();
  fFehlerListe := TStringlistEx.Create();
end;

destructor TAutoActionManager.Destroy;
begin
  FreeAndNil(fFehlerListe);
  FreeAndNil(fWhereToDoActionSql);
  FreeAndNil(fWhereActionSql);
  FreeAndNil(fSelectTodoActionQuery);
  FreeAndNil(fSelectToDoActionSql);
  FreeAndNil(fDB);
  FreeAndNil(fSelectActionSql);
  FreeAndNil(fSelectActionQuery);
  inherited Destroy;
end;

procedure TAutoActionManager.AddFehler(const aText: string);
begin
  fFehlerListe.Add(aText);
end;

procedure TAutoActionManager.Execute;
var
  mCurrentActionTyp : TAutoAction;
  mCurrentAction : IAutoAction;
  mPara : TAutoActionPara;
begin
  mPara := TAutoActionPara.Create;
  try
    mCurrentAction := TAutoPruefbericht.Create;
    mCurrentAction.Execute(mPara);
    exit;

    LadeActionListe;
    fSelectActionQuery.First;
    while not fSelectActionQuery.Eof do begin
      try
        mCurrentActionTyp := ParseCurrentAction(fSelectActionQuery.FieldByName('Name').AsString);
        case mCurrentActionTyp of
          TAutoAction.Pruefbericht: mCurrentAction := TAutoPruefbericht.Create;
          else
          raise Exception.CreateFmt('TAutoActionManager.Execute -> Ungueltige Action: "%s"', [fSelectActionQuery.FieldByName('Name').AsString]);
        end; // case

        mCurrentAction.Execute(mPara);
        fSelectActionQuery.Delete;
      except
        on E : Exception do begin
          AddFehler(Format('ID %d --- %s',[fSelectActionQuery.FieldByName('ID').AsInteger, E.Message]));
          fSelectActionQuery.Next;
        end;
      end; // try
    end; //while
  finally
    mPara.Free;
    mCurrentAction := nil;
  end;
end;

procedure TAutoActionManager.LadeActionListe;
begin
  fSelectActionQuery.SQL.AddStrings(fSelectActionSql);
  fSelectActionQuery.Close;
  fSelectActionQuery.Open;
end;

function TAutoActionManager.ParseCurrentAction(const aActionText: string): TAutoAction;
begin
  result := TAutoAction.Ungueltig;

  if(GetEnumName(TypeInfo(TAutoAction),Ord(TAutoAction.Pruefbericht)) = aActionText)then
    result := TAutoAction.Pruefbericht;
end;

class procedure TAutoActionManager.StaticExecute(const aConnectionString: string);
var
  mAutoActionManager: TAutoActionManager;
begin
  mAutoActionManager := TAutoActionManager.Create(aConnectionString);
  try
    mAutoActionManager.Execute;
  finally
    mAutoActionManager.Free;
  end;
end;



end.
