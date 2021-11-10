unit uKonfig;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  Data.DB, Data.Win.ADODB;

type
  TKonfig = class(TObject)
  private
    fSelectSql: TStringList;
    fSelectQuery: TADOQuery;
    function LadeDaten(aQuery: TADOQuery): Boolean;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    function Oeffne: Boolean;
    class function StaticHoleArchivOrdner(const aConnectionString: string): string; static;
    class function StaticHoleBrukerOrdner(const aConnectionString: string): string; static;
    {{
    Gibt das Intervall für das Durchsuchen des Archivordners in Sekunden zurück
    }
    class function StaticHoleArchivOrdnerIntervall(const aConnectionString: string; aReturnMilliSek: Boolean = true): Integer; static;
    class function StaticHoleTemplateFile(const aConnectionString: string; aSprache: TSprache): string; static;
    procedure SetzeArchivOrdner(const aArchivOrdner: string);
    procedure SetzeEmailTemplateFileDE(const aEmailTemplateFile: string);
    procedure SetzeEmailTemplateFileEN(const aEmailTemplateFile: string);
    class procedure StaticSetzeArchivOrdner(const aConnectionString, aArchivOrdner: string); static;
    class procedure StaticSetzeEmailTemplateFile(const aConnectionString, aEmailTemplateFile: string; aSprache: TSprache); static;
    property SelectQuery: TADOQuery read fSelectQuery;
  end;


implementation

uses
  Math;

{
***************************************************************************************************************************************************************************************************************************************************** TKonfig ******************************************************************************************************************************************************************************************************************************************************
}
constructor TKonfig.Create(const aConnectionString: string);
begin
  inherited Create;
  fSelectSql := TStringList.Create();
  fSelectSql.Add('SELECT ID');
  fSelectSql.Add(',ArchivOrdner');
  fSelectSql.Add(',EmailTemplateFileDE');
  fSelectSql.Add(',EmailTemplateFileEN');
  fSelectSql.Add(',ArchivOrdnerIntervall');
  fSelectSql.Add(',BrukerOrdner');
  fSelectSql.Add('FROM Konfig');
  fSelectSql.Add('where 1=1');

  fSelectQuery := TADOQuery.Create(nil);
  fSelectQuery.ConnectionString := aConnectionString;
  fSelectQuery.Prepared := true;
  fSelectQuery.Sql.Assign(fSelectSql);
end;

destructor TKonfig.Destroy;
begin
  FreeAndNil(fSelectQuery);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

function TKonfig.LadeDaten(aQuery: TADOQuery): Boolean;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fSelectSql);
      aQuery.Prepared := true;

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TKonfig.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TKonfig.Oeffne: Boolean;
begin
  result := LadeDaten(fSelectQuery);
end;

procedure TKonfig.SetzeArchivOrdner(const aArchivOrdner: string);
begin
  fSelectQuery.Edit;
  fSelectQuery['ArchivOrdner'] := ExpandUNCFileName(aArchivOrdner);
  fSelectQuery.Post;
end;

procedure TKonfig.SetzeEmailTemplateFileDE(const aEmailTemplateFile: string);
begin
  fSelectQuery.Edit;
  fSelectQuery['EmailTemplateFileDE'] := ExpandUNCFileName(aEmailTemplateFile);
  fSelectQuery.Post;
end;

procedure TKonfig.SetzeEmailTemplateFileEN(const aEmailTemplateFile: string);
begin
  fSelectQuery.Edit;
  fSelectQuery['EmailTemplateFileEN'] := ExpandUNCFileName(aEmailTemplateFile);
  fSelectQuery.Post;
end;

class function TKonfig.StaticHoleArchivOrdner(const aConnectionString: string): string;
var
  mKonfig: TKonfig;
begin
  mKonfig := TKonfig.Create(aConnectionString);
  try
    mKonfig.Oeffne;
    result := ExpandUNCFileName(mKonfig.SelectQuery.FieldByname('ArchivOrdner').Asstring);
  finally
    mKonfig.Free;
  end;
end;

{{
Gibt das Intervall für das Durchsuchen des Archivordners in Sekunden zurück
}
class function TKonfig.StaticHoleArchivOrdnerIntervall(const aConnectionString: string; aReturnMilliSek: Boolean = true): Integer;
var
  mKonfig: TKonfig;
begin
  mKonfig := TKonfig.Create(aConnectionString);
  try
    mKonfig.Oeffne;
    result := Math.Max(mKonfig.SelectQuery.FieldByname('ArchivOrdnerIntervall').AsInteger, 1);
    if aReturnMilliSek then
      result := result * 1000;
  finally
    mKonfig.Free;
  end;
end;

class function TKonfig.StaticHoleBrukerOrdner(const aConnectionString: string): string;
var
  mKonfig: TKonfig;
begin
  mKonfig := TKonfig.Create(aConnectionString);
  try
    mKonfig.Oeffne;
    result := ExpandUNCFileName(mKonfig.SelectQuery.FieldByname('BrukerOrdner').Asstring);
  finally
    mKonfig.Free;
  end;
end;

class function TKonfig.StaticHoleTemplateFile(const aConnectionString: string; aSprache: TSprache): string;
var
  mKonfig: TKonfig;
begin
  mKonfig := TKonfig.Create(aConnectionString);
  try
    mKonfig.Oeffne;
    if (aSprache = TSprache.Deutsch)then
      result := mKonfig.SelectQuery.FieldByname('EmailTemplateFileDE').Asstring
    else
      result := mKonfig.SelectQuery.FieldByname('EmailTemplateFileEN').Asstring;
  finally
    mKonfig.Free;
  end;
end;

class procedure TKonfig.StaticSetzeArchivOrdner(const aConnectionString, aArchivOrdner: string);
var
  mKonfig: TKonfig;
begin
  mKonfig := TKonfig.Create(aConnectionString);
  try
    mKonfig.Oeffne;
    mKonfig.SetzeArchivOrdner(aArchivOrdner);
  finally
    mKonfig.Free;
  end;
end;

class procedure TKonfig.StaticSetzeEmailTemplateFile(const aConnectionString, aEmailTemplateFile: string; aSprache: TSprache);
var
  mKonfig: TKonfig;
begin
  mKonfig := TKonfig.Create(aConnectionString);
  try
    mKonfig.Oeffne;
    if (aSprache = TSprache.Deutsch) then
      mKonfig.SetzeEmailTemplateFileDE(aEmailTemplateFile)
    else
      mKonfig.SetzeEmailTemplateFileEN(aEmailTemplateFile)
  finally
    mKonfig.Free;
  end;
end;



end.
