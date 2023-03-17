unit dAnalyseVorblatt;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, dDB;

type
  TAnalyseVorblattDB = class(TDataModule)
    qrAnalyseVorblatt: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(const aVorblattBez: string; aLoadImg: Boolean; aAnalyseID, aVorblattID: Integer; aAfterLoad: TAfterLoad; aQuery: TADOQuery = nil): Boolean;
    procedure MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
    procedure PrepAnalyseID_WhereSql;
    procedure PrepVorblattID_WhereSql;
    procedure PrepNameWhereSql;
  public
    function LadePerAnalyseID(aAnalyseID: Integer; aAfterLoad: TAfterLoad): Boolean;
    function LadePerVorblattID(aVorblattID: Integer; aAfterLoad: TAfterLoad): Boolean;
  end;

implementation


uses Funktion, uException;
{
************************************************************************************************************************************************************************************************************************************************ TAnalyseVorblattDB ************************************************************************************************************************************************************************************************************************************************
}
procedure TAnalyseVorblattDB.DataModuleCreate(Sender: TObject);
begin
  fWhereSql:= TStringList.Create;
  qrAnalyseVorblatt.ConnectionString := Main.CurrentConString;
end;

procedure TAnalyseVorblattDB.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TAnalyseVorblattDB.LadeDaten(const aVorblattBez: string; aLoadImg: Boolean; aAnalyseID, aVorblattID: Integer; aAfterLoad: TAfterLoad; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mPtrQuery := aQuery
  else mPtrQuery := qrAnalyseVorblatt;

  try
    MakeSelectSql(mPtrQuery);
    mPtrQuery.Sql.AddStrings(fWhereSql);
    mPtrQuery.Prepared := true;

    mPara := mPtrQuery.Parameters.FindParam('AnalyseID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseID;
    end;

    mPara := mPtrQuery.Parameters.FindParam('VorblattID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aVorblattID;
    end;

    mPara := mPtrQuery.Parameters.FindParam('VorblattBez');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aVorblattBez;
    end;

 //   LadisSaveToFile(aQuery.SQL);
    mPtrQuery.Open;

    if Assigned(aAfterLoad)
    then aAfterLoad(mPtrQuery);

    result := not mPtrQuery.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TAnalyseVorblattDB.LadeDaten'+#13#10+'%s',[E.Message]);
  end;
end;

function TAnalyseVorblattDB.LadePerAnalyseID(aAnalyseID: Integer; aAfterLoad: TAfterLoad): Boolean;
begin
  fWhereSql.Clear;
  PrepAnalyseID_WhereSql;
  result := LadeDaten('', // aVorblattBez
                      true, // aLoadImg
                      aAnalyseID,
                      0, // aVorblattID
                      aAfterLoad
                      );
end;

function TAnalyseVorblattDB.LadePerVorblattID(aVorblattID: Integer; aAfterLoad: TAfterLoad): Boolean;
begin
  fWhereSql.Clear;
  PrepVorblattID_WhereSql;
  result := LadeDaten('', // aVorblattBez
                      false, // aLoadImg
                      0, //aAnalyseID,
                      aVorblattID,
                      aAfterLoad
                      );
end;

procedure TAnalyseVorblattDB.MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
begin
  aQuery.Close;
  aQuery.Sql.Clear;
  aQuery.Sql.Add('SELECT');
  aQuery.Sql.Add(' v.AnalyseID');
  aQuery.Sql.Add(',v.VorblattID');
  aQuery.Sql.Add(',v.AnalyseNr');
  aQuery.Sql.Add(',v.Oberbegriff');
  aQuery.Sql.Add(',v.DefanaRecID');
  aQuery.Sql.Add(',v.VorblattID');
  aQuery.Sql.Add(',v.VorblattBez');

  if aLoadImg
  then aQuery.Sql.Add(',v.VorblattImg');

  aQuery.Sql.Add('FROM AnalyseVorblatt_V v');
  aQuery.Sql.Add('where 1=1');
end;

procedure TAnalyseVorblattDB.PrepAnalyseID_WhereSql;
begin
  fWhereSql.Add('and v.AnalyseID = :AnalyseID');
end;

procedure TAnalyseVorblattDB.PrepNameWhereSql;
begin
  fWhereSql.Add('and v.VorblattBez = :VorblattBez');
end;

procedure TAnalyseVorblattDB.PrepVorblattID_WhereSql;
begin
  fWhereSql.Add('and v.VorblattID = :VorblattID');
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.















