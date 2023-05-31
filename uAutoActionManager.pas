unit uAutoActionManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uStringlistEx, uAutoAction, uAutoActionDB;

type
  TAutoActionManager = class(TObject)
  private
    fAutoActionDB: TAutoActionDB;
    fFehlerListe: TStringlistEx;
    fSelectActionQuery: TADOQuery;
    fSelectActionSql: TStringlistEx;
    fSelectTodoActionQuery: TADOQuery;
    fSelectToDoActionSql: TStringlistEx;
    fWhereActionSql: TStringlistEx;
    fWhereToDoActionSql: TStringlistEx;
    procedure AddFehler(const aText: string);
  public
    constructor Create(); reintroduce;
    destructor Destroy; override;
    procedure Execute;
    procedure LadeActionListe;
    class procedure StaticExecute();
  end;


implementation

uses
  TypInfo, dDB;

{
************************************************************************************************************************************************************************************************************************************************ TAutoActionManager ************************************************************************************************************************************************************************************************************************************************
}
constructor TAutoActionManager.Create();
begin
  inherited Create;
  fAutoActionDB := TAutoActionDB.Create(nil);
//
//  // Table -> Action
//  fSelectActionSql := TStringlistEx.Create();
//  fSelectActionSql.Add('SELECT ID');
//  fSelectActionSql.Add(',Name');
//  fSelectActionSql.Add(',ActionDescription');
//  fSelectActionSql.Add(',Level1Description');
//  fSelectActionSql.Add(',Level2Description');
//  fSelectActionSql.Add(',Level3Description');
//  fSelectActionSql.Add(',AngelegtAm');
//  fSelectActionSql.Add(',AngelegtVon');
//  fSelectActionSql.Add('FROM Action_V');
//  fSelectActionSql.Add('where 1=1');
//  fWhereActionSql := TStringlistEx.Create();
//
//  fSelectActionQuery := TADOQuery.Create(nil);
//  fSelectActionQuery.Connection := DataDB.DB;
//
//  // Table -> TodoAction
//  fSelectToDoActionSql := TStringlistEx.Create();
//  fSelectToDoActionSql.Add('SELECT TD.ID');
//  fSelectToDoActionSql.Add(',TD.FK_Action');
//  fSelectToDoActionSql.Add(',AC.Name');
//  fSelectToDoActionSql.Add(',TD.Level1');
//  fSelectToDoActionSql.Add(',TD.Level2');
//  fSelectToDoActionSql.Add(',TD.Level3');
//  fSelectToDoActionSql.Add(',TD.OptText');
//  fSelectToDoActionSql.Add(',TD.OptNummer');
//  fSelectToDoActionSql.Add('FROM ToDoAction_V TD');
//  fSelectToDoActionSql.Add('join Action_V AC on AC.ID = TD.FK_Action');
//  fSelectToDoActionSql.Add('where 1=1');
//
//  fSelectTodoActionQuery := TADOQuery.Create(nil);
//  fSelectTodoActionQuery.Connection := DataDB.DB;

  fWhereToDoActionSql := TStringlistEx.Create();
  fFehlerListe := TStringlistEx.Create();
end;

destructor TAutoActionManager.Destroy;
begin
  FreeAndNil(fAutoActionDB);
  FreeAndNil(fFehlerListe);
  FreeAndNil(fWhereToDoActionSql);
  FreeAndNil(fWhereActionSql);
  FreeAndNil(fSelectTodoActionQuery);
  FreeAndNil(fSelectToDoActionSql);
  FreeAndNil(fSelectActionSql);
  FreeAndNil(fSelectActionQuery);
  inherited Destroy;
end;

procedure TAutoActionManager.AddFehler(const aText: string);
begin
  fFehlerListe.Add(aText);
end;

procedure TAutoActionManager.Execute;
begin
//  mPara := TAutoActionPara.Create;
//  try
//    mCurrentAction := TAutoPruefbericht.Create;
//    mCurrentAction.Execute(mPara);
//    exit;
//
//    LadeActionListe;
//    fSelectActionQuery.First;
//    while not fSelectActionQuery.Eof do begin
//      try
//        mCurrentActionTyp := ParseCurrentAction(fSelectActionQuery.FieldByName('Name').AsString);
//        case mCurrentActionTyp of
//          TAutoAction.Pruefbericht: mCurrentAction := TAutoPruefbericht.Create;
//          else
//          raise Exception.CreateFmt('TAutoActionManager.Execute -> Ungueltige Action: "%s"', [fSelectActionQuery.FieldByName('Name').AsString]);
//        end; // case
//
//        mCurrentAction.Execute(mPara);
//        fSelectActionQuery.Delete;
//      except
//        on E : Exception do begin
//          AddFehler(Format('ID %d --- %s',[fSelectActionQuery.FieldByName('ID').AsInteger, E.Message]));
//          fSelectActionQuery.Next;
//        end;
//      end; // try
//    end; //while
//  finally
//    mPara.Free;
//    mCurrentAction := nil;
//  end;
end;

procedure TAutoActionManager.LadeActionListe;
begin
  fSelectActionQuery.SQL.AddStrings(fSelectActionSql);
  fSelectActionQuery.Close;
  fSelectActionQuery.Open;
end;

class procedure TAutoActionManager.StaticExecute();
var
  mAutoActionManager: TAutoActionManager;
begin
  mAutoActionManager := TAutoActionManager.Create();
  try
    mAutoActionManager.Execute;
  finally
    mAutoActionManager.Free;
  end;
end;



end.
