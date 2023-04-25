unit uAutoActionDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uAutoAction;

type
  TAutoActionDB = class(TDataModule)
    prcIU_Action: TADOStoredProc;
    prcU_ActionStatus: TADOStoredProc;
    qrAction: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(aMitarbeiterNr: Integer; aStatus: TAutoActionStatus; aQuery: TADOQuery = nil): Boolean;
    procedure MakeSql(aQuery: TADOQuery);
    procedure PrepMitarbeiterWhereSql;
    procedure PrepStatusWhereSql;
  public
    procedure FuellAutoAction(out aAutoAction: TAutoAction; aQuery: TADOQuery = nil);
    function LadeMitarbeiterActions(aMitarbeiterNr: Integer; aStatus: TAutoActionStatus): Boolean;
    procedure SetStatus(aID: Integer; aStatus: TAutoActionStatus);
    class procedure StaticSetStatus(aID: Integer; aStatus: TAutoActionStatus); static;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException, Calls, JclStrings;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************** TAutoActionDB ***************************************************************************************************************************************************************************************************************************************************
}
procedure TAutoActionDB.DataModuleCreate(Sender: TObject);
begin
  qrAction.ConnectionString := Main.CurrentConString;

  prcIU_Action.ConnectionString := Main.CurrentConString;
  prcIU_Action.Parameters.Refresh;

  prcU_ActionStatus.ConnectionString := Main.CurrentConString;
  prcU_ActionStatus.Parameters.Refresh;

  fWhereSql := TStringlist.Create;
end;

procedure TAutoActionDB.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

procedure TAutoActionDB.FuellAutoAction(out aAutoAction: TAutoAction; aQuery: TADOQuery = nil);
var
  mPtrQuery: TADOQuery;
  mPara : TParameter;
begin
  try
    if Assigned(aQuery)
    then mPtrQuery := aQuery
    else mPtrQuery := qrAction;

    aAutoAction.Clear;
    aAutoAction.ID := mPtrQuery.FieldByName('ID').AsInteger;
    aAutoAction.AngelegtAm := mPtrQuery.FieldByName('AngelegtAm').AsDateTime;
    aAutoAction.AngelegtVon := mPtrQuery.FieldByName('AngelegtVon').AsString;
    aAutoAction.Kategorie := TAutoActionKategorie(mPtrQuery.FieldByName('Kategorie').AsInteger);
    aAutoAction.PI := mPtrQuery.FieldByName('PI').AsLargeInt;
    aAutoAction.PB := mPtrQuery.FieldByName('PB').AsString;
    aAutoAction.KorrekturNr := mPtrQuery.FieldByName('PB_KorrekturNr').AsInteger;
    aAutoAction.AnalyseNr := mPtrQuery.FieldByName('AnalyseNr').AsInteger;
    aAutoAction.Status := TAutoActionStatus(mPtrQuery.FieldByName('Status').AsInteger);
    aAutoAction.ulfd := mPtrQuery.FieldByName('ulfd').AsInteger;
    aAutoAction.LadisMitArbeiterNr := mPtrQuery.FieldByName('LadisMitArbeiterNr').AsInteger;
    aAutoAction.PA := mPtrQuery.FieldByName('PA').AsInteger;
  except
    on E : Exception
    do raise ELadisException.Create('TAutoActionDB.FuellAutoAction -> '+E.Message);
  end;
end;

function TAutoActionDB.LadeDaten(aMitarbeiterNr: Integer; aStatus: TAutoActionStatus; aQuery: TADOQuery = nil): Boolean;
var
  mPtrQuery: TADOQuery;
  mPara : TParameter;
begin
  result := false;
  if Assigned(aQuery)
  then mPtrQuery := aQuery
  else mPtrQuery := qrAction;

  mPtrQuery.Close;
  try
    MakeSql(mPtrQuery);
    mPtrQuery.Sql.AddStrings(fWhereSql);
    mPtrQuery.Prepared := true;

    mPara := mPtrQuery.Parameters.FindParam('MitarbeiterNr');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aMitarbeiterNr;
    end;

    mPara := mPtrQuery.Parameters.FindParam('Status');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aStatus;
    end;

 //   LadisSaveToFile(mPtrQuery.SQL);
    mPtrQuery.Open;
    result := not mPtrQuery.IsEmpty;
  except
    on E : Exception
    do begin
      if(JclStrings.StrFind('Fehler beim Verbinden',E.Message) > 0)
      then raise EConnectionErrorDB.CreateFmt('TAutoActionDB.LadeDaten'+#13#10+'%s',[E.Message])
      else raise ELadisException.CreateFmt('TAutoActionDB.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  end;
end;

function TAutoActionDB.LadeMitarbeiterActions(aMitarbeiterNr: Integer; aStatus: TAutoActionStatus): Boolean;
begin
  fWhereSql.Clear;
  PrepMitarbeiterWhereSql;
  PrepStatusWhereSql;
  result := LadeDaten(aMitarbeiterNr,aStatus);
end;

procedure TAutoActionDB.MakeSql(aQuery: TADOQuery);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.Add('SELECT');
  aQuery.Sql.Add('a.ID');
  aQuery.Sql.Add(',a.AngelegtAm');
  aQuery.Sql.Add(',a.AngelegtVon');
  aQuery.Sql.Add(',a.Kategorie');
  aQuery.Sql.Add(',a.PI');
  aQuery.Sql.Add(',a.PB');
  aQuery.Sql.Add(',a.PB_KorrekturNr');
  aQuery.Sql.Add(',a.AnalyseNr');
  aQuery.Sql.Add(',a.PBmitKorrektur');
  aQuery.Sql.Add(',a.Status');
  aQuery.Sql.Add(',a.ulfd');
  aQuery.Sql.Add(',a.LadisMitArbeiterNr');
  aQuery.Sql.Add(',a.PA');
  aQuery.Sql.Add('FROM Action_V a');
  aQuery.Sql.Add('where 1=1');
end;

procedure TAutoActionDB.PrepMitarbeiterWhereSql;
begin
  fWhereSql.Add('and a.LadisMitArbeiterNr = :MitarbeiterNr');
end;

procedure TAutoActionDB.PrepStatusWhereSql;
begin
  fWhereSql.Add('and a.Status = :Status');
end;

procedure TAutoActionDB.SetStatus(aID: Integer; aStatus: TAutoActionStatus);
begin
  try
    prcU_ActionStatus.Parameters.ParamByName('@ID').Value := aID;
    prcU_ActionStatus.Parameters.ParamByName('@Status').Value := Integer(aStatus);
    prcU_ActionStatus.ExecProc;
  except
    on E: Exception
    do raise ELadisException.CreateFmt('TAutoActionDB.SetStatus'+#13#10+'%s',[E.Message]);
  end;
end;

class procedure TAutoActionDB.StaticSetStatus(aID: Integer; aStatus: TAutoActionStatus);
var
  mAutoActionDB: TAutoActionDB;
begin
  mAutoActionDB := TAutoActionDB.Create(nil);
  try
    mAutoActionDB.SetStatus(aID,aStatus);
  finally
    mAutoActionDB.Free;
  end;
end;

end.












