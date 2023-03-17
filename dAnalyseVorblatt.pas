unit dAnalyseVorblatt;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, dDB;

type
  TAnalyseVorblattDB = class(TDataModule)
    qrAnalyseVorblatt: TADOQuery;
    prcIU_AnalyseVorblatt: TADOStoredProc;
    prcD_AnalyseVorblatt: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(aNM_ID: Integer; const aVorblattBez: string; aLoadImg: Boolean; aAnalyseID: Integer; aAfterLoad: TAfterLoad; aQuery: TADOQuery = nil): Boolean;
    procedure MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
    procedure PrepID_WhereSql;
    procedure PrepAnalyseID_WhereSql;
    procedure PrepNameWhereSql;
  public
    function IU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer;
    class function StaticIU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer; static;
    procedure D_AnalyseVorblatt(aID, aAnalyseID, aVorblattID: Integer);
    function LadePerAnalyseID(aAnalyseID: Integer; aAfterLoad: TAfterLoad): Boolean;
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

  prcIU_AnalyseVorblatt.ConnectionString := Main.CurrentConString;
  prcIU_AnalyseVorblatt.Parameters.Refresh;

  prcD_AnalyseVorblatt.ConnectionString := Main.CurrentConString;
  prcD_AnalyseVorblatt.Parameters.Refresh;
end;

procedure TAnalyseVorblattDB.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

procedure TAnalyseVorblattDB.D_AnalyseVorblatt(aID, aAnalyseID, aVorblattID: Integer);
begin
  try
    if(aID > 0)
    then prcD_AnalyseVorblatt.Parameters.ParamByName('@ID').Value := aID;

    if(aAnalyseID > 0)
    then prcD_AnalyseVorblatt.Parameters.ParamByName('@AnalyseID').Value := aAnalyseID;

    if(aVorblattID > 0)
    then prcD_AnalyseVorblatt.Parameters.ParamByName('@VorblattID').Value := aVorblattID;

    prcD_AnalyseVorblatt.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TAnalyseVorblattDB.D_AnalyseVorblatt'+#13#10+E.Message);
  end;
end;

function TAnalyseVorblattDB.IU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer;
begin
  try
    prcIU_AnalyseVorblatt.Parameters.ParamByName('@ID').Value := aID;
    prcIU_AnalyseVorblatt.Parameters.ParamByName('@AnalyseID').Value := aAnalyseID;
    prcIU_AnalyseVorblatt.Parameters.ParamByName('@VorblattID').Value := aVorblattID;
    prcIU_AnalyseVorblatt.ExecProc;
    result := prcIU_AnalyseVorblatt.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TAnalyseVorblattDB.IU_AnalyseVorblatt'+#13#10+E.Message);
  end;
end;

function TAnalyseVorblattDB.LadeDaten(aNM_ID: Integer; const aVorblattBez: string; aLoadImg: Boolean; aAnalyseID: Integer; aAfterLoad: TAfterLoad; aQuery: TADOQuery = nil): Boolean;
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

    mPara := mPtrQuery.Parameters.FindParam('NM_ID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aNM_ID;
    end;

    mPara := mPtrQuery.Parameters.FindParam('AnalyseID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseID;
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
  result := LadeDaten(0, // aNM_ID
                      '', // aVorblattBez
                      true, // aLoadImg
                      aAnalyseID,
                      aAfterLoad
                      );
end;

procedure TAnalyseVorblattDB.MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
begin
  aQuery.Close;
  aQuery.Sql.Clear;
  aQuery.Sql.Add('SELECT');
  aQuery.Sql.Add('v.NM_ID');
  aQuery.Sql.Add(',v.AnalyseID');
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

procedure TAnalyseVorblattDB.PrepID_WhereSql;
begin
  fWhereSql.Add('and v.NM_ID = :NM_ID');
end;

procedure TAnalyseVorblattDB.PrepNameWhereSql;
begin
  fWhereSql.Add('and v.VorblattBez = :VorblattBez');
end;

class function TAnalyseVorblattDB.StaticIU_AnalyseVorblatt(aAnalyseID, aVorblattID: Integer; aID: Integer = 0): Integer;
var
  mAnalyseVorblattDB: TAnalyseVorblattDB;
begin
  mAnalyseVorblattDB := TAnalyseVorblattDB.Create(nil);
  try
    result := mAnalyseVorblattDB.IU_AnalyseVorblatt(aAnalyseID, aVorblattID, aID);
  finally
    mAnalyseVorblattDB.Free;
  end;
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.











