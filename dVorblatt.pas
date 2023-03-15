unit dVorblatt;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type

  TAfterLoadVorblatt = reference to procedure(aVorblattDataset: TDataset);

  {{
  Vorblatt-Stammdaten
  }
  TVorblattDB = class(TDataModule)
    qrVorblatt: TADOQuery;
    prcIU_Vorblatt: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(aID, aVorblattNr: Integer; aLoadImg: Boolean; aQuery: TADOQuery = nil): Boolean;
    procedure MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
    procedure PrepID_WhereSql;
    procedure PrepNameWhereSql;
  public
    function LadeVorblaetter(aAfterLoadVorblatt: TAfterLoadVorblatt = nil): Boolean;
    function IU_Vorblatt(const aVorblattBez: string; aImage: TStream; aID: Integer = 0): Integer;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException;

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************** TVorblattDB ****************************************************************************************************************************************************************************************************************************************************
}
procedure TVorblattDB.DataModuleCreate(Sender: TObject);
begin
  qrVorblatt.ConnectionString := Main.CurrentConString;
  prcIU_Vorblatt.ConnectionString := Main.CurrentConString;
  prcIU_Vorblatt.Parameters.Refresh;
  fWhereSql := TStringlist.Create;
end;

procedure TVorblattDB.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TVorblattDB.IU_Vorblatt(const aVorblattBez: string; aImage: TStream; aID: Integer = 0): Integer;
begin
  try
    prcIU_Vorblatt.Parameters.ParamByName('@ID').Value := aID;
    prcIU_Vorblatt.Parameters.ParamByName('@Img').LoadFromStream(aImage, TFieldType.ftGraphic);
    prcIU_Vorblatt.Parameters.ParamByName('@Name').Value := aVorblattBez;
    prcIU_Vorblatt.ExecProc;
    result := prcIU_Vorblatt.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TVorblattDB.IU_Vorblatt'+#13#10+E.Message);
  end;
end;

function TVorblattDB.LadeDaten(aID, aVorblattNr: Integer; aLoadImg: Boolean; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mPtrQuery := aQuery
  else mPtrQuery := qrVorblatt;

  try
    MakeSelectSql(mPtrQuery);
    mPtrQuery.Sql.AddStrings(fWhereSql);
    mPtrQuery.Prepared := true;

    mPara := mPtrQuery.Parameters.FindParam('ID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := mPtrQuery.Parameters.FindParam('Name');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aVorblattNr;
    end;

 //   LadisSaveToFile(aQuery.SQL);
    mPtrQuery.Open;
    result := not mPtrQuery.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TVorblattDB.LadeDaten'+#13#10+'%s',[E.Message]);
  end;
end;

function TVorblattDB.LadeVorblaetter(aAfterLoadVorblatt: TAfterLoadVorblatt = nil): Boolean;
begin
  result := LadeDaten( 0, //aID -- Wird hier nicht verwendet
                       0, // aVorblattNr -- Wird hier nicht verwendet
                       true // aLoadImg -- Bilddaten laden
                       );
  if Assigned(aAfterLoadVorblatt)
  then aAfterLoadVorblatt(qrVorblatt);
end;

procedure TVorblattDB.MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
begin
  aQuery.Close;
  aQuery.Sql.Clear;
  aQuery.Sql.Add('SELECT');
  aQuery.Sql.Add('v.ID');
  aQuery.Sql.Add(',v.name');

  if aLoadImg
  then aQuery.Sql.Add(',v.VorblattImg');

  aQuery.Sql.Add('FROM Vorblatt v');
  aQuery.Sql.Add('where 1=1');
end;

procedure TVorblattDB.PrepID_WhereSql;
begin
  fWhereSql.Add('and v.ID = :ID');
end;

procedure TVorblattDB.PrepNameWhereSql;
begin
  fWhereSql.Add('and v.Name= :Name');
end;

end.













