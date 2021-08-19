unit uEmailDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Typen;

type
  TEmailDB = class(TObject)
  private
    type
      TLadeTyp = ( OhneTemplate, MitTemplate );
      TKategorie = ( EmailBody );
  private
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    fSelectAktuellQuery: TADOQuery;
    fSelectQuery: TADOQuery;
    procedure PrepAktuellesWhereSql;
    procedure PrepGueltigAbWhereSql;
    procedure PrepKategorieWhereSql;
    procedure PrepIdWhereSql;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aKategorie: TKategorie; aGueltigAb: TDatetime): Boolean;
    procedure MakeSelectSql(aAktuellesTemplate: Boolean; aLadeTyp: TLadeTyp);
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    function LadeAktuellesEmailTemplate: string;
    class function StaticLadeAktuellesEmailTemplate(const aConnectionString: string; aSprache: TSprache): string; static;
    property SelectQuery: TADOQuery read fSelectQuery;
  end;


implementation


uses Calls;
{
***************************************************************************************************************************************************************************************************************************************************** TEmailDB *****************************************************************************************************************************************************************************************************************************************************
}
constructor TEmailDB.Create(const aConnectionString: string);
begin
  inherited Create;
  fSelectSql := TStringList.Create();

  fSelectQuery := TADOQuery.Create(nil);
  fSelectQuery.Prepared := true;

  fSelectAktuellQuery := TADOQuery.Create(nil);
  fSelectAktuellQuery.ConnectionString := aConnectionString;
  fSelectAktuellQuery.Prepared := true;

  fWhereSql := TStringList.Create();
end;

destructor TEmailDB.Destroy;
begin
  FreeAndNil(fSelectAktuellQuery);
  FreeAndNil(fSelectQuery);
  FreeAndNil(fWhereSql);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

function TEmailDB.LadeAktuellesEmailTemplate: string;
begin
  fWhereSql.Clear;
  MakeSelectSql(true,MitTemplate);
  PrepAktuellesWhereSql;
  PrepKategorieWhereSql;
  LadeDaten(fSelectAktuellQuery, 0, EmailBody, now);
  result := fSelectAktuellQuery.FieldByName('Template').AsString;
end;

function TEmailDB.LadeDaten(aQuery: TADOQuery; aID: Integer; aKategorie: TKategorie; aGueltigAb: TDatetime): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fSelectSql);
      aQuery.Sql.AddStrings(fWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aID;
      end;

      mPara := aQuery.Parameters.FindParam('GueltigAb');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftdateTime;
        mPara.Value := aGueltigAb;
      end;

      mPara := aQuery.Parameters.FindParam('Kategorie');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := Integer(aKategorie);
      end;

//      LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TEmailDB.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TEmailDB.MakeSelectSql(aAktuellesTemplate: Boolean; aLadeTyp: TLadeTyp);
begin
  fSelectSql.Clear;
  fSelectSql.Add('SELECT ID');
  fSelectSql.Add(',AngelegtAm');
  fSelectSql.Add(',AngelegtVon');
  fSelectSql.Add(',GueltigAb');

  if (aLadeTyp = MitTemplate)  then
    fSelectSql.Add(',Template');

  fSelectSql.Add(',Kategorie');
  fSelectSql.Add('FROM EmailTemplate_V');
  fSelectSql.Add('where 1=1');

//
//SELECT ID
//    ,AngelegtAm
//    ,AngelegtVon
//    ,GueltigAb
//    ,Template
//    ,Kategorie
//FROM EmailTemplate_V
//where Cast(GueltigAb as date) = (select cast(max(m.GueltigAb) as date)
//                 from EmailTemplate_V m
//                where 1=1
//                    and m.GueltigAb <= cast('2021-04-05' as date)
//                and m.Kategorie = Kategorie)
end;

procedure TEmailDB.PrepAktuellesWhereSql;
begin
  fWhereSql.Add('and Cast(GueltigAb as date) = (select cast(max(m.GueltigAb) as date)');
  fWhereSql.Add('                                 from EmailTemplate_V m');
  fWhereSql.Add('                                where m.GueltigAb <= cast(:GueltigAb as date)');
  fWhereSql.Add('                                  and m.Kategorie = Kategorie)');
end;

procedure TEmailDB.PrepGueltigAbWhereSql;
begin
  fWhereSql.Add('and GueltigAb = :GueltigAb');
end;

procedure TEmailDB.PrepIdWhereSql;
begin
  fWhereSql.Add('and ID = :ID');
end;

procedure TEmailDB.PrepKategorieWhereSql;
begin
  fWhereSql.Add('and Kategorie = :Kategorie');
end;

class function TEmailDB.StaticLadeAktuellesEmailTemplate(const aConnectionString: string; aSprache: TSprache): string;
var
  mEmailDB: TEmailDB;
begin
  mEmailDB := TEmailDB.Create(aConnectionString);
  try
    result := '<HTML><H2>PI</H2><BODY>Type the message text here. </BODY></HTML>';
  finally
    mEmailDB.Free;
  end;
end;



end.
