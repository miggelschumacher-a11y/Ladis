unit dKonfig;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TKonfigData = class(TDataModule)
      DB: TADOConnection;
      qrKonfig: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
  public
    type
      TKlassifikation01 = (Keine, CEO);
  public
    const
      cKlassifikation01: Array[TKlassifikation01] of string[20] = ('Keine','CEO');
    function LadeCEO(aBisDatum: TDateTime = 0): string;
    function LadeDaten(aBisDatum: TDateTime; aKlassifikation01: TKlassifikation01; aLadeAktuellenCEO: Boolean; aQuery: TADOQuery = nil): Boolean;
    class function StaticLadeCEO(aBisDatum: TDateTime = 0): string;
    class function StaticLadeVisioOrdner: string;
    procedure MakeSql(aQuery: TADOQuery; aLadeAktuellenCEO: Boolean);
    function LadeVisioOrdner: string;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Funktion, Calls;

{
*************************************************************************************************************************************************************************************************************************************************** TKonfigData ****************************************************************************************************************************************************************************************************************************************************
}
procedure TKonfigData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;

function TKonfigData.LadeCEO(aBisDatum: TDateTime = 0): string;
begin
  LadeDaten(aBisDatum,
            TKlassifikation01.CEO,
            aBisDatum <= 0 // Lade aktuellen CEO
            );
  result := Trim(qrKonfig.FieldByName('BezDE').AsString);
  qrKonfig.Close;
end;

function TKonfigData.LadeDaten(aBisDatum: TDateTime; aKlassifikation01: TKlassifikation01; aLadeAktuellenCEO: Boolean; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mQuery := aQuery
  else mQuery := qrKonfig;

  MakeSql(mQuery,aLadeAktuellenCEO);

  mPara := mQuery.Parameters.FindParam('Klassifikation01');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftString;
    mPara.Size := Length(cKlassifikation01[aKlassifikation01]);
    mPara.Value := cKlassifikation01[aKlassifikation01];
  end;

  mPara := mQuery.Parameters.FindParam('BisDatum');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftDateTime;

    if aLadeAktuellenCEO
    then mPara.Value := now
    else mPara.Value := aBisDatum;
  end;

//  LadisSaveToFile(mQuery.Sql.Text);
  mQuery.Open;
  result := not mQuery.IsEmpty;
end;

function TKonfigData.LadeVisioOrdner: string;
begin
end;

procedure TKonfigData.MakeSql(aQuery: TADOQuery; aLadeAktuellenCEO: Boolean);
begin
  aQuery.Sql.Clear;
  if (aLadeAktuellenCEO = true)
  then aQuery.Sql.Add('select top 1')
  else aQuery.Sql.Add('select');

  aQuery.Sql.Add('ID');
  aQuery.Sql.Add(',BezDE');
  aQuery.Sql.Add(',BezEN');
  aQuery.Sql.Add(',Klassifikation01');
  aQuery.Sql.Add(',GueltigAb');
  aQuery.Sql.Add(',Klassifikation02');
  aQuery.Sql.Add('from  Label');
  aQuery.Sql.Add('where 1=1');

  if (aLadeAktuellenCEO = true)
  then begin
//    aQuery.Sql.Add('and id = (SELECT Max(id) ID');
//    aQuery.Sql.Add('            FROM Label');
//    aQuery.Sql.Add('           where Klassifikation01 = :Klassifikation01');
//    aQuery.Sql.Add('           and GueltigAb < :BisDatum)');
    aQuery.Sql.Add('and GueltigAb = (SELECT Max(GueltigAb)');
    aQuery.Sql.Add('                   FROM Label');
    aQuery.Sql.Add('                  where Klassifikation01 = :Klassifikation01');
    aQuery.Sql.Add('                    and GueltigAb < :BisDatum');
    aQuery.Sql.Add('                )');
    aQuery.Sql.Add('order by id desc');
  end;//if
end;

class function TKonfigData.StaticLadeCEO(aBisDatum: TDateTime = 0): string;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    result := mKonfigData.LadeCEO;
  finally
    mKonfigData.Free;
  end;
end;

class function TKonfigData.StaticLadeVisioOrdner: string;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    result := mKonfigData.LadeVisioOrdner;
  finally
    mKonfigData.Free;
  end;
end;

end.







