unit dMethode;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen;

{ TODO : Sprache übergeben }
type
  TMethodeData = class(TDataModule)
    MethodeQuery: TADOQuery;
    DB: TADOConnection;
  private
    fMethodeSelectSql: TStringlist;
    fMethodeWhereSql: TStringlist;
    procedure PrepBezeichnungWhereSql;
    procedure PrepIdWhereSql;
    procedure PrepNummerWhereSql;
    function LadeDaten(aREC_ID, aNummer: Integer; const aBezeichnung: string; aQuery: TADOQuery = nil): Boolean; overload;
    function ExtractVerfahrenEx(aNummer: Integer; aSprache: TSprache; aExtractDest: TStringList): Boolean;
  public
    constructor Create(aOwner: TComponent); reintroduce;
    destructor Destroy; override;
    function LadeDaten(aNummer: Integer; aQuery: TADOQuery = nil): Boolean; overload;
    //1 Lädt die Methoden-Daten und setzt das Dataset der Datasource
    function SetDatasource(aNummer: Integer; aDataSource: TDataSource): Boolean;
    function LadeDaten(const aBezeichnung: string; aQuery: TADOQuery = nil): Boolean; overload;
    function ExtractVerfahrenExDEU(aNummer: Integer; aExtractDest: TStringList): Boolean;
    function ExtractVerfahrenExEN(aNummer: Integer; aExtractDest: TStringList): Boolean;
    class function StaticExtractVerfahrenExDEU(aNummer: Integer; aExtractDest: TStringList): Boolean; static;
    class function StaticExtractVerfahrenExEN(aNummer: Integer; aExtractDest: TStringList): Boolean; static;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion;

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************** TMethodeData ***************************************************************************************************************************************************************************************************************************************************
}
constructor TMethodeData.Create(aOwner: TComponent);
begin
  inherited Create(aOwner);
  DB.Connected := false;
  DB.ConnectionString := Main.CurrentConString;
  fMethodeWhereSql := TStringlist.Create();
  fMethodeSelectSql := TStringlist.Create();
  fMethodeSelectSql.Add('SELECT REC_ID');
  fMethodeSelectSql.Add('    ,Nummer');
  fMethodeSelectSql.Add('    ,Bezeichnung');
  fMethodeSelectSql.Add('    ,Methode');
  fMethodeSelectSql.Add('    ,VerfahrenD');
  fMethodeSelectSql.Add('    ,VerfahrenE');
  fMethodeSelectSql.Add('    ,VerfahrenExD');
  fMethodeSelectSql.Add('    ,VerfahrenExE');
  fMethodeSelectSql.Add('    ,Aenderungsdat');
  fMethodeSelectSql.Add('    ,AccNac');
  fMethodeSelectSql.Add('    ,fixiert');
  fMethodeSelectSql.Add('    ,Selektion');
  fMethodeSelectSql.Add('FROM methode');
  fMethodeSelectSql.Add('where 1=1');
end;

destructor TMethodeData.Destroy;
begin
  FreeAndNil(fMethodeSelectSql);
  FreeAndNil(fMethodeWhereSql);
  inherited Destroy;
end;

function TMethodeData.ExtractVerfahrenEx(aNummer: Integer; aSprache: TSprache; aExtractDest: TStringList): Boolean;
begin
  result := false;
  aExtractDest.Clear;
  if LadeDaten(aNummer)
  then begin
    if(aSprache = TSprache.Englisch)
    then aExtractDest.Text := MethodeQuery.FieldByName('VerfahrenExE').AsString
    else aExtractDest.Text := MethodeQuery.FieldByName('VerfahrenExD').AsString;
    result := true;
  end;//if
end;

function TMethodeData.ExtractVerfahrenExDEU(aNummer: Integer; aExtractDest: TStringList): Boolean;
begin
  result := ExtractVerfahrenEx(aNummer, TSprache.Deutsch, aExtractDest);
end;

function TMethodeData.ExtractVerfahrenExEN(aNummer: Integer; aExtractDest: TStringList): Boolean;
begin
  result := ExtractVerfahrenEx(aNummer, TSprache.Englisch, aExtractDest);
end;

function TMethodeData.LadeDaten(aREC_ID, aNummer: Integer; const aBezeichnung: string; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mPtrQuery: TADOQuery;
begin
  result := false;
  if Assigned(aQuery)
  then mPtrQuery := aQuery
  else mPtrQuery := MethodeQuery;

  mPtrQuery.DisableControls;
  try
    mPtrQuery.Close;
    try
      mPtrQuery.Sql.Clear;
      mPtrQuery.Sql.AddStrings(fMethodeSelectSql);
      mPtrQuery.Sql.AddStrings(fMethodeWhereSql);
      mPtrQuery.Prepared := true;

      mPara := mPtrQuery.Parameters.FindParam('REC_ID');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aREC_ID;
      end;

      mPara := mPtrQuery.Parameters.FindParam('NUMMER');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end;

      mPara := mPtrQuery.Parameters.FindParam('Bezeichnung');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aBezeichnung;
      end;

 //     LadisSaveToFile(aQuery.SQL);
      mPtrQuery.Open;
      result := not mPtrQuery.IsEmpty;
    except
      on E : Exception
      do raise Exception.CreateFmt('TMethodeData.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    mPtrQuery.EnableControls;
  end;
end;

function TMethodeData.LadeDaten(aNummer: Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fMethodeWhereSql.Clear;
  PrepNummerWhereSql;
  result := LadeDaten(
                0,// aREC_ID,
                aNummer,
                '', // aBezeichnung
                aQuery
              );
end;

function TMethodeData.LadeDaten(const aBezeichnung: string; aQuery: TADOQuery = nil): Boolean;
begin
  fMethodeWhereSql.Clear;
  PrepBezeichnungWhereSql;
  result := LadeDaten(
                0,// aREC_ID,
                0, // aNummer,
                aBezeichnung,
                aQuery
              );
end;

procedure TMethodeData.PrepBezeichnungWhereSql;
begin
  fMethodeWhereSql.Add('and Bezeichnung = :Bezeichnung');
end;

procedure TMethodeData.PrepIdWhereSql;
begin
  fMethodeWhereSql.Add('and Rec_ID = :REC_ID');
end;

procedure TMethodeData.PrepNummerWhereSql;
begin
  fMethodeWhereSql.Add('and Nummer = :Nummer');
end;

//1 Lädt die Methoden-Daten und setzt das Dataset der Datasource
function TMethodeData.SetDatasource(aNummer: Integer; aDataSource: TDataSource): Boolean;
begin
  fMethodeWhereSql.Clear;
  PrepNummerWhereSql;
  result := LadeDaten(
                0,// aREC_ID,
                aNummer,
                '', // aBezeichnung
                MethodeQuery
              );
  aDataSource.DataSet := MethodeQuery;
end;

class function TMethodeData.StaticExtractVerfahrenExDEU(aNummer: Integer; aExtractDest: TStringList): Boolean;
var
  mMethodeData: TMethodeData;
begin
  mMethodeData:= TMethodeData.Create(nil);
  try
    result := mMethodeData.ExtractVerfahrenExDEU(aNummer,aExtractDest);
  finally
    mMethodeData.Free;
  end;
end;

class function TMethodeData.StaticExtractVerfahrenExEN(aNummer: Integer; aExtractDest: TStringList): Boolean;
var
  mMethodeData: TMethodeData;
begin
  mMethodeData:= TMethodeData.Create(nil);
  try
    result := mMethodeData.ExtractVerfahrenExEN(aNummer,aExtractDest);
  finally
    mMethodeData.Free;
  end;
end;

end.








