unit uAutoActionDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uAutoAction;

type
  TAutoActionDB = class(TDataModule)
    prcIU_Action: TADOStoredProc;
    qrAction: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(aMitarbeiterNr: Integer; aQuery: TADOQuery = nil): Boolean;
    procedure MakeSql(aQuery: TADOQuery);
    procedure PrepMitarbeiterWhereSql;
  public
    function LadeMitarbeiterActions(aMitarbeiterNr: Integer): Boolean;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************** TAutoActionDB ***************************************************************************************************************************************************************************************************************************************************
}
procedure TAutoActionDB.DataModuleCreate(Sender: TObject);
begin
  qrAction.ConnectionString := Main.CurrentConString;
  fWhereSql := TStringlist.Create;
end;

procedure TAutoActionDB.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TAutoActionDB.LadeDaten(aMitarbeiterNr: Integer; aQuery: TADOQuery = nil): Boolean;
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
    mPtrQuery.Prepared := true;

    mPara := mPtrQuery.Parameters.FindParam('MitarbeiterNr');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aMitarbeiterNr;
    end;

//     LadisSaveToFile(mPtrQuery.SQL);
    mPtrQuery.Open;
    result := not mPtrQuery.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TAutoActionDB.LadeDaten'+#13#10+'%s',[E.Message]);
  end;
end;

function TAutoActionDB.LadeMitarbeiterActions(aMitarbeiterNr: Integer): Boolean;
begin
  fWhereSql.Clear;
  result := LadeDaten(aMitarbeiterNr);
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
  fWhereSql.Add('a.LadisMitArbeiterNr = :MitarbeiterNr');
end;

end.




