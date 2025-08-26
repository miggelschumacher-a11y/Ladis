unit uWirkstoffProbenAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Variants, Typen, System.Generics.Collections,
  System.Generics.Defaults, uWirkstoffDocManager,
  uProbenAnalyse, uProbenAnalysePDF, uProtokollSharedTypes;

type
  TCopyModeWS = (cmwsAlle, cmwsInPbEingebundene, cmwsSeparatePDF);

  TWirkstoffProbenAnalyse = class(TObject)
  private
    fDeleteProc: TADOStoredProc;
    fSaveProc: TADOStoredProc;
    fBrowSelectQuery: TADOQuery;
    fDocSelectSql: TStringList;
    fDocWhereSql: TStringList;
    fConnection: TAdoConnection;
    procedure PrepSelectSql(aMitDokument: TWirkstoffLoadMode = wslOhneDoc);
    procedure PrepDocFkWirkstoffWhereSql;
    procedure PrepDocUlfdWhereSql;
    procedure PrepDocIdWhereSql;
    procedure PrepDocPIWhereSql;
    procedure Delete(aID: Integer; aPI: Int64; aUlfd, aAnalyseNr: Integer);
  public
    constructor Create(aConnection: TAdoConnection);
    destructor Destroy; override;
    procedure DeleteID(aID: int64);
    procedure DeletePiUlfdAnalyseNr(aPI: Int64; aUlfd, aAnalyseNr: Integer);
    procedure DeletePiUlfd(aPI: Int64; aUlfd: Integer);
    function LadeDoc(aQuery: TADOQuery; aID: Integer; aPI: Int64; aUlfd, aFkWirkstoff, aAnalyseNr: Integer; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
    function FindByPIandUlfd(aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
    function FindPiUlfdAnalyse(aPI: Int64; aUlfd, aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
    class procedure StaticDeleteByID(aID: Int64; aConnection: TAdoConnection); static;
    class procedure StaticDeletePiUlfd(aPI: Int64; aUlfd: Integer; aConnection: TAdoConnection); static;
    class procedure StaticDeletePiUlfdAnalyseNr(aPI: Int64; aUlfd, aAnalyseNr: Integer; aConnection: TAdoConnection); static;
    class function StaticFindByPIandUlfd(aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string; aConnection: TAdoConnection): Boolean; static;
    class function StaticFindPiUlfdAnalyse(aPI: Int64; aUlfd, aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string; aConnection: TAdoConnection): Boolean; static;
    class function StaticSave(aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string; aAnalyseNr: Integer; aConnection: TAdoConnection): Integer; static;
    function Save(aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string; aAnalyseNr: Integer): Integer;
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

uses dDB;
{
********************************************************************************************************************************************************************************************************************************************* TWirkstoffProbenAnalyse **********************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffProbenAnalyse.Create(aConnection: TAdoConnection);
begin
  inherited Create;
  fConnection := aConnection;

  fDeleteProc := TADOStoredProc.Create(nil);
  fDeleteProc.Connection := fConnection;
  fDeleteProc.ProcedureName := 'prcWirkstoffProbenAnalyseDelete';
  fDeleteProc.Parameters.Refresh;
  fDeleteProc.Prepared := true;

  fSaveProc := TADOStoredProc.Create(nil);
  fSaveProc.Connection := fConnection;
  fSaveProc.ProcedureName := 'prcWirkstoffProbenAnalyse';
  fSaveProc.Parameters.Refresh;
  fSaveProc.Prepared := true;

  fBrowSelectQuery := TADOQuery.Create(nil);
  fBrowSelectQuery.Connection := fConnection;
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

procedure TWirkstoffProbenAnalyse.Delete(aID: Integer; aPI: Int64; aUlfd, aAnalyseNr: Integer);
begin
  if (aID > 0)
  then fDeleteProc.Parameters.ParamByName('@ID').Value := aID
  else fDeleteProc.Parameters.ParamByName('@ID').Value := null;

  fDeleteProc.Parameters.ParamByName('@PI').Value := aPI;
  fDeleteProc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fDeleteProc.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;

  fDeleteProc.ExecProc;
end;

procedure TWirkstoffProbenAnalyse.DeleteID(aID: int64);
begin
  Delete(aID,
         0, //PI
         0, // Ulfd
         0 // AnalyseNr
         );
end;

procedure TWirkstoffProbenAnalyse.DeletePiUlfd(aPI: Int64; aUlfd: Integer);
begin
  Delete(0, //ID
         aPI,
         aUlfd,
         0 // AnalyseNr
         );
end;

procedure TWirkstoffProbenAnalyse.DeletePiUlfdAnalyseNr(aPI: Int64; aUlfd, aAnalyseNr: Integer);
begin
  Delete(0, //ID
         aPI,
         aUlfd,
         aAnalyseNr
         );
end;

function TWirkstoffProbenAnalyse.FindByPIandUlfd(aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
begin
  fDocWhereSql.Clear;
  PrepDocPIWhereSql;
  PrepDocUlfdWhereSql;
  PrepSelectSql(TWirkstoffLoadMode.wslOhneDoc);
  if LadeDoc(fBrowSelectQuery,
             0, //ID
             aPI,
             aUlfd,
             0, // FKWirkStoff
             0, // AnalyseNr
             TWirkstoffLoadMode.wslOhneDoc)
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

function TWirkstoffProbenAnalyse.FindPiUlfdAnalyse(aPI: Int64; aUlfd, aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
begin
  fDocWhereSql.Clear;
  PrepDocPIWhereSql;
  PrepDocUlfdWhereSql;
  PrepSelectSql(TWirkstoffLoadMode.wslOhneDoc);
  if LadeDoc(fBrowSelectQuery,
             0, //ID
             aPI,
             aUlfd,
             0, // FKWirkStoff
             aAnalyseNr,
             TWirkstoffLoadMode.wslOhneDoc)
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

function TWirkstoffProbenAnalyse.LadeDoc(aQuery: TADOQuery; aID: Integer; aPI: Int64; aUlfd, aFkWirkstoff, aAnalyseNr: Integer; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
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
  fDocSelectSql.Add('    ,P.AnalyseNr');

  if (aMitDokument = wslMitDoc)
  then fDocSelectSql.Add('    ,W.Document');

  fDocSelectSql.Add('FROM WirkstoffProbenAnalyse_V P');
  fDocSelectSql.Add('join Wirkstoff_V W on W.ID = P.FkWirkstoff');
  fDocSelectSql.Add('where 1=1');
end;

function TWirkstoffProbenAnalyse.Save(aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string; aAnalyseNr: Integer): Integer;
begin
  if (aID > 0)
  then fSaveProc.Parameters.ParamByName('@ID').Value := aID
  else fSaveProc.Parameters.ParamByName('@ID').Value := null;

  fSaveProc.Parameters.ParamByName('@FKWirkstoff').Value := aFkWirkstoff;
  fSaveProc.Parameters.ParamByName('@PI').Value := aPI;
  fSaveProc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fSaveProc.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
  fSaveProc.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
  fSaveProc.Parameters.ParamByName('@ReturnID').Value := null;

  fSaveProc.ExecProc;
  result := fSaveProc.Parameters.ParamByName('@ReturnID').Value;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeleteByID(aID: Int64; aConnection: TAdoConnection);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnection);
  try
    mWirkstoffProbenAnalyse.DeleteID(aID);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeletePiUlfd(aPI: Int64; aUlfd: Integer; aConnection: TAdoConnection);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnection);
  try
    mWirkstoffProbenAnalyse.DeletePiUlfd(aPI, aUlfd);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeletePiUlfdAnalyseNr(aPI: Int64; aUlfd, aAnalyseNr: Integer; aConnection: TAdoConnection);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnection);
  try
    mWirkstoffProbenAnalyse.DeletePiUlfdAnalyseNr(aPI, aUlfd, aAnalyseNr);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticFindByPIandUlfd(aPI: Int64; aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string; aConnection: TAdoConnection): Boolean;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnection);
  try
    result := mWirkstoffProbenAnalyse.FindByPIandUlfd(aPI, aUlfd, aID, aFkWirkstoff, aName);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticFindPiUlfdAnalyse(aPI: Int64; aUlfd, aAnalyseNr: Integer; out aID, aFkWirkstoff: Integer; out aName: string; aConnection: TAdoConnection): Boolean;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnection);
  try
    result := mWirkstoffProbenAnalyse.FindPiUlfdAnalyse(aPI, aUlfd, aAnalyseNr, aID, aFkWirkstoff, aName);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticSave(aID, aFkWirkstoff: Integer; aPI: Int64; aUlfd: Integer; const aAngelegtVon: string; aAnalyseNr: Integer; aConnection: TAdoConnection): Integer;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnection);
  try
    result := mWirkstoffProbenAnalyse.Save(aID, aFkWirkstoff, aPI, aUlfd,aAngelegtVon,aAnalyseNr);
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
  inherited Create(aPB,
                   aPbVersion,
                   aPI,
                   IntToStr(aAnalyseNr),
                   '',
                   aKundenr,
                   '',
                   0,
                   aUlfd,
                   aPA,
                   false,
                   '',
                   0 // Termindatum
                   );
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
