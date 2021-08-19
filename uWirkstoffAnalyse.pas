unit uWirkstoffAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Variants;

type
  TWirkstoffAnalyse = class(TObject)
  private
    fDeleteProc: TADOStoredProc;
    fSaveProc: TADOStoredProc;
    fBrowSelectQuery: TADOQuery;
    fBrowSelectQuery1: TADOQuery;
    fDocSelectSql: TStringList;
    fDocWhereSql: TStringList;
    procedure PrepDocAnalyseWhereSql;
    procedure PrepDocFkWirkstoffWhereSql;
    procedure PrepDocIdWhereSql;
    procedure PrepSelectSql(aMitDokument: Boolean = false);
    procedure Delete(aID, aAnalyseNr: Integer);
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    function FindByAnalyseNr(aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean; overload;
    function FindByWirkstoffID(aFkWirkstoff: Integer; out aID, aAnalyseNr: Integer; out aName: string): Boolean; overload;
    class procedure StaticDeleteByAnalyseNr(const aConnectionString: string; aAnalyseNr: Integer); static;
    class procedure StaticDeleteByID(const aConnectionString: string; aID: Integer); static;
    class function StaticFindByAnalyseNr(const aConnectionString: string; aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean; static;
    class function StaticFindByWirkstoffID(const aConnectionString: string; aFkWirkstoff: Integer; out aID, aAnalyseNr: Integer; out aName: string): Boolean; static;
    function LadeDoc(aQuery: TADOQuery; aID, aAnalyseNr, aFkWirkstoff: Integer; aMitDokument: Boolean = false): Boolean;
    function Save(aID, aFkWirkstoff, aAnalyseNr: Integer; const aAngelegtVon: string): Integer;
    class function StaticSave(const aConnectionString: string; aID, aFkWirkstoff, aAnalyseNr: Integer; const aAngelegtVon: string): Integer; static;
    procedure DeleteByID(aID: Integer);
    procedure DeleteByAnalyseNr(aAnalyseNr: Integer);
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************ TWirkstoffAnalyse *************************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffAnalyse.Create(const aConnectionString: string);
begin
  inherited Create;
  fBrowSelectQuery := TADOQuery.Create(nil);
  fBrowSelectQuery.ConnectionString := aConnectionString;
  fBrowSelectQuery.Prepared := true;

  // Insert-Update-Procedure
  fSaveProc := TADOStoredProc.Create(nil);
  fSaveProc.ConnectionString := aConnectionString;
  fSaveProc.ProcedureName := 'prcWirkstoffAnalyse';
  fSaveProc.Parameters.Refresh;

  fDocWhereSql := TStringList.Create();
  fDocSelectSql := TStringList.Create();

  fDeleteProc := TADOStoredProc.Create(nil);
  fDeleteProc.ConnectionString := aConnectionString;
  fDeleteProc.ProcedureName := 'prcWirkstoffAnalyseDelete';
  fDeleteProc.Parameters.Refresh;
end;

destructor TWirkstoffAnalyse.Destroy;
begin
  FreeAndNil(fDeleteProc);
  FreeAndNil(fDocSelectSql);
  FreeAndNil(fDocWhereSql);
  FreeAndNil(fSaveProc);
  FreeAndNil(fBrowSelectQuery);
  inherited Destroy;
end;

procedure TWirkstoffAnalyse.Delete(aID, aAnalyseNr: Integer);
begin
  if(aID > 0)then begin
    fDeleteProc.Parameters.ParamByName('@ID').Value := aID;
    fDeleteProc.Parameters.ParamByName('@AnalyseNr').Value := null;
  end
  else begin
    fDeleteProc.Parameters.ParamByName('@ID').Value := null;
    fDeleteProc.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
  end;

  fDeleteProc.ExecProc;
end;

procedure TWirkstoffAnalyse.DeleteByAnalyseNr(aAnalyseNr: Integer);
begin
  Delete(0,aAnalyseNr);
end;

procedure TWirkstoffAnalyse.DeleteByID(aID: Integer);
begin
  Delete(aID, 0);
end;

function TWirkstoffAnalyse.FindByAnalyseNr(aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
begin
  fDocWhereSql.Clear;
  PrepDocAnalyseWhereSql;
  if LadeDoc(fBrowSelectQuery, 0, aAnalyseNr, 0) then begin
    result := true;
    aID := fBrowSelectQuery.FieldByName('ID').AsInteger;
    aFkWirkstoff := fBrowSelectQuery.FieldByName('FkWirkstoff').AsInteger;
    aName := fBrowSelectQuery.FieldByName('Name').AsString;
  end
  else begin
    result := false;
    aID := 0;
    aFkWirkstoff := 0;
    aName := '';
  end;
end;

function TWirkstoffAnalyse.FindByWirkstoffID(aFkWirkstoff: Integer; out aID, aAnalyseNr: Integer; out aName: string): Boolean;
begin
  fDocWhereSql.Clear;
  PrepDocAnalyseWhereSql;
  if LadeDoc(fBrowSelectQuery, 0, 0, aFkWirkstoff) then begin
    result := true;
    aID := fBrowSelectQuery.FieldByName('ID').AsInteger;
    aFkWirkstoff := fBrowSelectQuery.FieldByName('FkWirkstoff').AsInteger;
    aName := fBrowSelectQuery.FieldByName('Name').AsString;
  end
  else begin
    result := false;
    aID := 0;
    aFkWirkstoff := 0;
    aName := '';
  end;
end;

function TWirkstoffAnalyse.LadeDoc(aQuery: TADOQuery; aID, aAnalyseNr, aFkWirkstoff: Integer; aMitDokument: Boolean = false): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      PrepSelectSql(aMitDokument);
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fDocSelectSql);
      aQuery.Sql.AddStrings(fDocWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aID;
      end;

      mPara := aQuery.Parameters.FindParam('FkWirkstoff');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aFkWirkstoff;
      end;

      mPara := aQuery.Parameters.FindParam('AnalyseNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aAnalyseNr;
      end;

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TWirkstoffAnalyse.LadeDoc'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TWirkstoffAnalyse.PrepDocAnalyseWhereSql;
begin
  fDocWhereSql.Add('and A.Analyse = :AnalyseNr');
end;

procedure TWirkstoffAnalyse.PrepDocFkWirkstoffWhereSql;
begin
  fDocWhereSql.Add('and A.FkWirkstoff = :FkWirkstoff');
end;

procedure TWirkstoffAnalyse.PrepDocIdWhereSql;
begin
  fDocWhereSql.Add('and A.ID = :ID');
end;

procedure TWirkstoffAnalyse.PrepSelectSql(aMitDokument: Boolean = false);
begin
  fDocSelectSql.Clear;
  fDocSelectSql.Add('SELECT A.ID');
  fDocSelectSql.Add('    ,A.FkWirkstoff');
  fDocSelectSql.Add('    ,A.Analyse');
  fDocSelectSql.Add('    ,A.AngelegtAm');
  fDocSelectSql.Add('    ,A.AngelegtVon');
  fDocSelectSql.Add('    ,W.Name');

  if aMitDokument then
    fDocSelectSql.Add('    ,W.Document');

  fDocSelectSql.Add('FROM WirkstoffAnalyse_V A');
  fDocSelectSql.Add('join Wirkstoff_V W on W.ID = A.FkWirkstoff');

  fDocSelectSql.Add('where 1=1');
end;

function TWirkstoffAnalyse.Save(aID, aFkWirkstoff, aAnalyseNr: Integer; const aAngelegtVon: string): Integer;
begin
  if(aID > 0) then
    fSaveProc.Parameters.ParamByName('@ID').Value := aID
  else
    fSaveProc.Parameters.ParamByName('@ID').Value := Null;

  fSaveProc.Parameters.ParamByName('@FkWirkstoff').Value := aFkWirkstoff;
  fSaveProc.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
  fSaveProc.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
  fSaveProc.Parameters.ParamByName('@ReturnID').Value := null;

  fSaveProc.ExecProc;
  result := fSaveProc.Parameters.ParamByName('@ReturnID').Value;
end;

class procedure TWirkstoffAnalyse.StaticDeleteByAnalyseNr(const aConnectionString: string; aAnalyseNr: Integer);
var
  mWirkstoffAnalyse: TWirkstoffAnalyse;
begin
  mWirkstoffAnalyse := TWirkstoffAnalyse.Create(aConnectionString);
  try
    mWirkstoffAnalyse.DeleteByAnalyseNr(aAnalyseNr);
  finally
    mWirkstoffAnalyse.Free;
  end;
end;

class procedure TWirkstoffAnalyse.StaticDeleteByID(const aConnectionString: string; aID: Integer);
var
  mWirkstoffAnalyse: TWirkstoffAnalyse;
begin
  mWirkstoffAnalyse := TWirkstoffAnalyse.Create(aConnectionString);
  try
    mWirkstoffAnalyse.DeleteByID(aID);
  finally
    mWirkstoffAnalyse.Free;
  end;
end;

class function TWirkstoffAnalyse.StaticFindByAnalyseNr(const aConnectionString: string; aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
var
  mWirkstoffAnalyse: TWirkstoffAnalyse;
begin
  mWirkstoffAnalyse := TWirkstoffAnalyse.Create(aConnectionString);
  try
    result := mWirkstoffAnalyse.FindByAnalyseNr(aAnalyseNr, aID, aFkWirkstoff, aName);
  finally
    mWirkstoffAnalyse.Free;
  end;
end;

class function TWirkstoffAnalyse.StaticFindByWirkstoffID(const aConnectionString: string; aFkWirkstoff: Integer; out aID, aAnalyseNr: Integer; out aName: string): Boolean;
var
  mWirkstoffAnalyse: TWirkstoffAnalyse;
begin
  mWirkstoffAnalyse := TWirkstoffAnalyse.Create(aConnectionString);
  try
    result := mWirkstoffAnalyse.FindByWirkstoffID(aFkWirkstoff, aID, aAnalyseNr, aName);
  finally
    mWirkstoffAnalyse.Free;
  end;
end;

class function TWirkstoffAnalyse.StaticSave(const aConnectionString: string; aID, aFkWirkstoff, aAnalyseNr: Integer; const aAngelegtVon: string): Integer;
var
  mWirkstoffAnalyse: TWirkstoffAnalyse;
begin
  mWirkstoffAnalyse := TWirkstoffAnalyse.Create(aConnectionString);
  try
    result := mWirkstoffAnalyse.Save( aID, aFkWirkstoff, aAnalyseNr, aAngelegtVon);
  finally
    mWirkstoffAnalyse.Free;
  end;
end;



end.
