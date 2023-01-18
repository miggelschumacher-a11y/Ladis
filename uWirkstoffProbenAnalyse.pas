unit uWirkstoffProbenAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Variants, Typen, System.Generics.Collections,
  System.Generics.Defaults, uWirkstoffDocManager,
  uProbenAnalyse, uProbenAnalysePDF, uInterfaces;

type
  TCopyModeWS = (cmwsAlle, cmwsInPbEingebundene, cmwsSeparatePDF);

  TWirkstoffProbenAnalyse = class(TObject)
  private
    fDeleteProc: TADOStoredProc;
    fSaveProc: TADOStoredProc;
    fBrowSelectQuery: TADOQuery;
    fDocSelectSql: TStringList;
    fDocWhereSql: TStringList;
    procedure PrepSelectSql(aMitDokument: TWirkstoffLoadMode = wslOhneDoc);
    procedure PrepDocFkWirkstoffWhereSql;
    procedure PrepDocUlfdWhereSql;
    procedure PrepDocIdWhereSql;
    procedure PrepDocPIWhereSql;
    procedure Delete(aID: Integer; aPI: Int64; aUlfd: Integer);
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    procedure DeleteByID(aID: int64);
    procedure DeleteBy_PI_Ulfd(aPI: Int64; aUlfd: Integer);
    function LadeDoc(aQuery: TADOQuery; aID: Integer; aPI: Int64; aUlfd, aFkWirkstoff: Integer; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
    function FindByPIandUlfd(aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
    class procedure StaticDeleteByID(const aConnectionString: string; aID: Int64); static;
    class procedure StaticDeleteBy_PI_Ulfd(const aConnectionString: string; aPI: Int64; aUlfd: Integer); static;
    class function StaticFindByPIandUlfd(const aConnectionString: string; aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean; static;
    class function StaticSave(const aConnectionString: string; aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string): Integer; static;
    function Save(aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string): Integer;
  end;

  {{
  11.02.2021
  Basis-Daten fuer die Wirkstoff-Proben-Analyse (WPA)
  Wird im Augenblick zur Erstellung der PDF verwendet.
  }
  TDataWPA = class(TProbenAnalyse, IBasisProbenAnalyse)
  private
    fInPBeinbinden: Boolean;
    fName: string;
  public
    constructor Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB: LongWord; aPI: Int64; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
    function Copy: TDataWPA;
    {{
    True -> Das Wirkstoff-PDF soll in das PB-PDF eingebunden werden.
    False -> Fuer das Wirkstoff-PDF wird eine eigene Datei erzeugt.
    }
    property InPBeinbinden: Boolean read fInPBeinbinden write fInPBeinbinden;
    property Name: string read fName write fName;
  end;

  TDataListWPA = class(TList<TDataWPA>)
  public
    procedure Copy(aDest: TDataListWPA; aCopyMode: TCopyModeWS = cmwsAlle);
    function Find(aWirkstoffID: Integer): Boolean;
  end;

  {{
  11.02.2021
  PBA -> Proben-Analyse
  Wird im Augenblick zur Erstellung der PDF verwendet.
  }
  TWirkstoffPBA = class(TProbenAnalysePDF, IProbenAnalysePDF)
  public
    constructor Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB: LongWord; aPI: int64; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
    function CopyAnalysePDF: IProbenAnalysePDF; override;
    function GetPrintTitel(aSprache: TSprache): string;
  end;

implementation

{
  ********************************************************************************************************************************************************************************************************************************************* TWirkstoffProbenAnalyse **********************************************************************************************************************************************************************************************

uses uInterfaces;************************************************
}
{
********************************************************************************************************************************************************************************************************************************************* TWirkstoffProbenAnalyse **********************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffProbenAnalyse.Create(const aConnectionString: string);
begin
  inherited Create;
  fDeleteProc := TADOStoredProc.Create(nil);
  fDeleteProc.ConnectionString := aConnectionString;
  fDeleteProc.ProcedureName := 'prcWirkstoffProbenAnalyseDelete';
  fDeleteProc.Parameters.Refresh;
  fDeleteProc.Prepared := true;

  fSaveProc := TADOStoredProc.Create(nil);
  fSaveProc.ConnectionString := aConnectionString;
  fSaveProc.ProcedureName := 'prcWirkstoffProbenAnalyse';
  fSaveProc.Parameters.Refresh;
  fSaveProc.Prepared := true;

  fBrowSelectQuery := TADOQuery.Create(nil);
  fBrowSelectQuery.ConnectionString := aConnectionString;
  fBrowSelectQuery.Prepared := true;

  fDocSelectSql := TStringList.Create();
  fDocWhereSql := TStringList.Create();
end;

destructor TWirkstoffProbenAnalyse.Destroy;
begin
  FreeAndNil(fDocWhereSql);
  FreeAndNil(fDocSelectSql);
  FreeAndNil(fBrowSelectQuery);
  FreeAndNil(fDeleteProc);
  FreeAndNil(fSaveProc);
  inherited Destroy;
end;

procedure TWirkstoffProbenAnalyse.Delete(aID: Integer; aPI: Int64; aUlfd: Integer);
begin
  if (aID > 0) then
  begin
    fDeleteProc.Parameters.ParamByName('@ID').Value := aID;
    fDeleteProc.Parameters.ParamByName('@PI').Value := null;
    fDeleteProc.Parameters.ParamByName('@Ulfd').Value := null;
  end
  else
  begin
    fDeleteProc.Parameters.ParamByName('@ID').Value := null;
    fDeleteProc.Parameters.ParamByName('@PI').Value := aPI;
    fDeleteProc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  end;

  fDeleteProc.ExecProc;
end;

procedure TWirkstoffProbenAnalyse.DeleteByID(aID: int64);
begin
  Delete(aID, 0, 0);
end;

procedure TWirkstoffProbenAnalyse.DeleteBy_PI_Ulfd(aPI: Int64; aUlfd: Integer);
begin
  Delete(0, aPI, aUlfd);
end;

function TWirkstoffProbenAnalyse.FindByPIandUlfd(aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
begin
  fDocWhereSql.Clear;
  PrepDocPIWhereSql;
  PrepDocUlfdWhereSql;
  PrepSelectSql(TWirkstoffLoadMode.wslOhneDoc);
  if LadeDoc(fBrowSelectQuery, 0, aPI, aUlfd, 0, TWirkstoffLoadMode.wslOhneDoc)
  then
  begin
    result := true;
    aID := fBrowSelectQuery.FieldByName('ID').AsInteger;
    aFkWirkstoff := fBrowSelectQuery.FieldByName('FkWirkstoff').AsInteger;
    aName := fBrowSelectQuery.FieldByName('Name').AsString;
  end
  else
  begin
    result := false;
    aID := 0;
    aFkWirkstoff := 0;
    aName := '';
  end;
end;

function TWirkstoffProbenAnalyse.LadeDoc(aQuery: TADOQuery; aID: Integer; aPI: Int64; aUlfd, aFkWirkstoff: Integer; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
var
  mPara: TParameter;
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

      mPara := aQuery.Parameters.FindParam('PI');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftLargeint;
        mPara.Value := aPI;
      end;

      mPara := aQuery.Parameters.FindParam('Ulfd');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aUlfd;
      end;

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E: Exception do
        raise Exception.CreateFmt('TWirkstoffAnalyse.LadeDoc' + #13#10 + '%s',
          [E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TWirkstoffProbenAnalyse.PrepDocFkWirkstoffWhereSql;
begin
  fDocWhereSql.Add('and P.FkWirkstoff = :FkWirkstoff');
end;

procedure TWirkstoffProbenAnalyse.PrepDocIdWhereSql;
begin
  fDocWhereSql.Add('and P.ID = :ID');
end;

procedure TWirkstoffProbenAnalyse.PrepDocPIWhereSql;
begin
  fDocWhereSql.Add('and P.PI = :PI');
end;

procedure TWirkstoffProbenAnalyse.PrepDocUlfdWhereSql;
begin
  fDocWhereSql.Add('and P.Ulfd = :Ulfd');
end;

procedure TWirkstoffProbenAnalyse.PrepSelectSql(aMitDokument: TWirkstoffLoadMode = wslOhneDoc);
begin
  fDocSelectSql.Clear;
  fDocSelectSql.Add('SELECT P.ID');
  fDocSelectSql.Add('    ,P.FkWirkstoff');
  fDocSelectSql.Add('    ,P.PI');
  fDocSelectSql.Add('    ,P.ULfd');
  fDocSelectSql.Add('    ,P.AngelegtAm');
  fDocSelectSql.Add('    ,P.AngelegtVon');
  fDocSelectSql.Add('    ,W.Name');
  fDocSelectSql.Add('    ,W.DocumentVorhanden');

  if (aMitDokument = wslMitDoc) then
    fDocSelectSql.Add('    ,W.Document');

  fDocSelectSql.Add('FROM WirkstoffProbenAnalyse_V P');
  fDocSelectSql.Add('join Wirkstoff_V W on W.ID = P.FkWirkstoff');
  fDocSelectSql.Add('where 1=1');
end;

function TWirkstoffProbenAnalyse.Save(aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string): Integer;
begin
  if (aID > 0) then
    fSaveProc.Parameters.ParamByName('@ID').Value := aID
  else
    fSaveProc.Parameters.ParamByName('@ID').Value := null;

  fSaveProc.Parameters.ParamByName('@FKWirkstoff').Value := aFkWirkstoff;
  fSaveProc.Parameters.ParamByName('@PI').Value := aPI;
  fSaveProc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fSaveProc.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
  fSaveProc.Parameters.ParamByName('@ReturnID').Value := null;

  fSaveProc.ExecProc;
  result := fSaveProc.Parameters.ParamByName('@ReturnID').Value;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeleteByID(const aConnectionString: string; aID: Int64);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString);
  try
    mWirkstoffProbenAnalyse.DeleteByID(aID);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeleteBy_PI_Ulfd(const aConnectionString: string; aPI: Int64; aUlfd: Integer);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString);
  try
    mWirkstoffProbenAnalyse.DeleteBy_PI_Ulfd(aPI, aUlfd);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticFindByPIandUlfd(const aConnectionString: string; aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString);
  try
    result := mWirkstoffProbenAnalyse.FindByPIandUlfd(aPI, aUlfd, aID, aFkWirkstoff, aName);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticSave(const aConnectionString: string; aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string): Integer;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString);
  try
    result := mWirkstoffProbenAnalyse.Save(aID, aFkWirkstoff, aPI, aUlfd,
      aAngelegtVon);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

{
  ***************************************************************************************************************************************************************************************************************************************************** TDataWPA *****************************************************************************************************************************************************************************************************************************************************
}
{
***************************************************************************************************************************************************************************************************************************************************** TDataWPA *****************************************************************************************************************************************************************************************************************************************************
}
constructor TDataWPA.Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB: LongWord; aPI: Int64; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
begin
  inherited Create(aPB,aPbVersion,aPI,IntToStr(aAnalyseNr),'',aKundenr,'',0,aUlfd,aPA, false, '');
  fInPBeinbinden := aInPBeinbinden;
  fName := aName;
  ID := aID;
end;

function TDataWPA.Copy: TDataWPA;
var
  mTmp : integer;
begin
  TryStrToInt(Analyse,mTmp);
  result := TDataWPA.Create(ID, InPBeinbinden, Name, mTmp, PB, PI, PbVersion, Ulfd, KundeNr, PA );
end;

{
  *************************************************************************************************************************************************************************************************************************************************** TDataListWPA ***************************************************************************************************************************************************************************************************************************************************
}
{
*************************************************************************************************************************************************************************************************************************************************** TDataListWPA ***************************************************************************************************************************************************************************************************************************************************
}
procedure TDataListWPA.Copy(aDest: TDataListWPA; aCopyMode: TCopyModeWS = cmwsAlle);
var
  I: Integer;
begin
  aDest.Clear;
  for I := 0 to Count - 1 do
  begin
    case aCopyMode of
      cmwsInPbEingebundene:
        begin
          if Items[I].InPBeinbinden
          then aDest.Add(Items[I].Copy);
        end; // cmwsInPbEingebundene

      cmwsSeparatePDF:
        begin
          if not Items[I].InPBeinbinden
          then aDest.Add(Items[I].Copy);
        end; // cmwsSeparatePDF

    else
      aDest.Add(Items[I].Copy);
    end; // case
  end;
end;

function TDataListWPA.Find(aWirkstoffID: Integer): Boolean;
var
  I: Integer;
begin
  result := false;
  for I := 0 to Count - 1 do
  begin
    if (Items[I].ID = aWirkstoffID) then
    begin
      result := true;
      exit;
    end;
  end; // for
end;

{ TWirkstoffPBA }

{
************************************************************************************************************************************************************************************************************************************************** TWirkstoffPBA ***************************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffPBA.Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB: LongWord; aPI: int64; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
begin
  inherited Create(aID, aInPBeinbinden, aName, aAnalyseNr, aPB, aPI, aPbVersion, aUlfd, aKundeNr, PA);
  fonPrinterTitelFn := GetPrintTitel;
end;

function TWirkstoffPBA.CopyAnalysePDF: IProbenAnalysePDF;
begin
  result := TWirkstoffPBA.Create(ID, InPBeinbinden, Name, AnalyseAsInt, PB, PI, PbVersion, Ulfd, KundeNr, PA );
end;

function TWirkstoffPBA.GetPrintTitel(aSprache: TSprache): string;
begin
  if aSprache = TSprache.Englisch
  then result := Format('PI%s - PB%s - %s',[IntToStr(PI), IntToStr(PB), cWirkstoffDateinameTeilEN ])
  else result := Format('PI%s - PB%s - %s',[IntToStr(PI), IntToStr(PB), cWirkstoffDateinameTeilDE ]);
end;


end.
