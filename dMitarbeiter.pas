unit dMitarbeiter;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, dDB;

type
  TMitarbeiterData = class(TDataModule)
    Conn: TADOConnection;
    qrMitarbeiter: TADOQuery;
    IU_Mitarbeiter: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(aQuery: TADOQuery; aRec_ID, aNummer: Integer; aAfterLoadPrc: TAfterLoad = nil): Boolean;
    function MakeSql: string;
    procedure PrepWhereMitArbeiterNr;
    procedure PrepWhereRecID;
  public
    function LadePerMitarbeiterNr(aMitarbeiterNr: Integer; aAfterLoadPrc: TAfterLoad = nil): Boolean;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls;

{$R *.dfm}

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TMitarbeiterData ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TMitarbeiterData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TMitarbeiterData.DataModuleCreate(Sender: TObject);
begin
  fWhereSql := TStringList.Create;
end;

procedure TMitarbeiterData.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TMitarbeiterData.LadeDaten(aQuery: TADOQuery; aRec_ID, aNummer: Integer; aAfterLoadPrc: TAfterLoad = nil): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      aQuery.Sql.Text := MakeSql;
      aQuery.Sql.AddStrings(fWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('REC_ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aRec_ID;
      end;

      mPara := aQuery.Parameters.FindParam('Nummer');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end;

//      LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := not aQuery.IsEmpty;

      if result
      and Assigned(aAfterLoadPrc)
      then aAfterLoadPrc(aQuery);
    except
      on E : Exception
      do raise Exception.CreateFmt('TMitarbeiterData.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TMitarbeiterData.LadePerMitarbeiterNr(aMitarbeiterNr: Integer; aAfterLoadPrc: TAfterLoad = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepWhereMitArbeiterNr;
  result := LadeDaten( qrMitarbeiter
                      ,0 // Rec_ID
                      ,aMitarbeiterNr
                      ,aAfterLoadPrc);
end;

function TMitarbeiterData.MakeSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('select');
    mSql.Add(' REC_ID');
    mSql.Add(',Nummer');
    mSql.Add(',AenderungsDat');
    mSql.Add(',Kuerzel');
    mSql.Add(',Kurzname');
    mSql.Add(',Vorname');
    mSql.Add(',Nachname');
    mSql.Add(',Strasse');
    mSql.Add(',Plz');
    mSql.Add(',Ort');
    mSql.Add(',Telefon');
    mSql.Add(',Telefax');
    mSql.Add(',Handy');
    mSql.Add(',Email');
    mSql.Add(',Eintritt');
    mSql.Add(',Austritt');
    mSql.Add(',Selektion');
    mSql.Add(',PersonalFoto');
    mSql.Add(',Kennwort');
    mSql.Add(',UnterschriftDatei');
    mSql.Add(',Laborleiter');
    mSql.Add(',TaetigkeitKz');
    mSql.Add(',PersonalNummer');
    mSql.Add(',Funktion');
    mSql.Add(',Bemerkung');
    mSql.Add(',FunktionE');
    mSql.Add(',Laborant');
    mSql.Add('from Zugriff');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TMitarbeiterData.PrepWhereMitArbeiterNr;
begin
  fWhereSql.Add('and Nummer = :Nummer');
end;

procedure TMitarbeiterData.PrepWhereRecID;
begin
  fWhereSql.Add('and Rec_ID = :Rec_ID');
end;

end.









