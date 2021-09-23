unit uWirkstoffProbenAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  gtCstPDFDoc, gtExPDFDoc,gtExProPDFDoc, gtPDFDoc,
  Data.DB, Data.Win.ADODB, Variants, Typen, System.Generics.Collections,  System.Generics.Defaults, uWirkstoffDocManager,
  uProbenAnalyse;

type
  TDataWPA = class;

  TWirkstoffProbenAnalyse = class(TObject)
  private
    fDeleteProc: TADOStoredProc;
    fSaveProc: TADOStoredProc;
    fBrowSelectQuery: TADOQuery;
    fDocSelectSql: TStringList;
    fDocWhereSql: TStringList;
    fDataWPA: TDataWPA;
    procedure PrepSelectSql(aMitDokument: TWirkstoffLoadMode = wslOhneDoc);
    procedure PrepDocFkWirkstoffWhereSql;
    procedure PrepDocUlfdWhereSql;
    procedure PrepDocIdWhereSql;
    procedure PrepDocPIWhereSql;
    procedure Delete(aID: Integer; aPI: LongWord; aUlfd: Integer);
  public
    constructor Create(const aConnectionString: string; aDataWPA: TDataWPA);
    destructor Destroy; override;
    procedure DeleteByID(aID: Integer);
    procedure DeleteBy_PI_Ulfd(aPI: LongWord; aULfd: Integer);
    function LadeDoc(aQuery: TADOQuery; aID, aPI, aUlfd, aFkWirkstoff: Integer; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
    function FindByPIandUlfd(aPI, aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
    class procedure StaticDeleteByID(const aConnectionString: string; aID: Integer); static;
    class procedure StaticDeleteBy_PI_Ulfd(const aConnectionString: string; aPI: LongWord; aULfd: Integer); static;
    class function StaticFindByPIandUlfd(const aConnectionString: string; aPI, aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean; static;
    class function StaticSave(const aConnectionString: string; aID, aFkWirkstoff, aPI, aUlfd: Integer; const aAngelegtVon: string): Integer; static;
    function Save(aID, aFkWirkstoff, aPI, aUlfd: Integer; const aAngelegtVon: string): Integer;
    property DataWPA: TDataWPA read fDataWPA write fDataWPA;
  end;

  TCopyModeWS = (cmwsAlle, cmwsInPbEingebundene, cmwsSeparatePDF );
  {{
  11.02.2021
  Basis-Daten fuer die Wirkstoff-Proben-Analyse (WPA)
  Wird im Augenblick zur Erstellung der PDF verwendet.
  }
  TDataWPA = class(TInterfacedObject, IBasisProbenAnalyse)
  private
    {{
    Wirkstoff-ID.
    Ist in der DB-Tabelle der WirkstoffProbenAnalyse das Feld "FkWirkstoffID"
    }
    fID: Integer;
    fInPBeinbinden: Boolean;
    fName: string;
    fPB: LongWord;
    fPI: LongWord;
    fKundeNr: Integer;
    fUlfd: Integer;
    fAnalyse: string;
    fAnalyseName: string;
    fKundeName: string;
  public
    constructor Create(aID: Integer; aInPBeinbinden: Boolean; const aName, aAnalyse: string; aPB, aPI: LongWord; aKundeNr, aUlfd: Integer);
    function Copy: TDataWPA;
    function GetAnalyse: string; stdcall;
    function GetAnalyseName: string; stdcall;
    function GetKundeName: string; stdcall;
    function GetKundeNr: Integer; stdcall;
    function GetPB: LongWord; stdcall;
    function GetPI: LongWord; stdcall;
    function GetUlfd: Integer; stdcall;
    procedure SetAnalyse(const Value: string); stdcall;
    procedure SetAnalyseName(Value: string); stdcall;
    procedure SetKundeName(Value: string); stdcall;
    procedure SetKundeNr(Value: Integer); stdcall;
    procedure SetPB(Value: LongWord); stdcall;
    procedure SetPI(Value: LongWord); stdcall;
    procedure SetUlfd(Value: Integer); stdcall;
    function GetID: Integer; stdcall;
    procedure SetID(Value: Integer); stdcall;
    property ID: Integer read GetID write SetID;
    {{
    True -> Das Wirkstoff-PDF soll in das PB-PDF eingebunden werden.
    False -> Fuer das Wirkstoff-PDF wird eine eigene Datei erzeugt.
    }
    property InPBeinbinden: Boolean read fInPBeinbinden write fInPBeinbinden;
    property Name: string read fName write fName;
    property PB: LongWord read GetPB write SetPB;
    property PI: LongWord read GetPI write SetPI;
    property KundeNr: Integer read GetKundeNr write SetKundeNr;
    property Ulfd: Integer read GetUlfd write SetUlfd;
    property Analyse: string read GetAnalyse write SetAnalyse;
    property AnalyseName: string read GetAnalyseName write SetAnalyseName;
    property KundeName: string read GetKundeName write SetKundeName;
  end;

  TDataListWPA = class(TList<TDataWPA>)
  public
    procedure Copy(aDest: TDataListWPA; aCopyMode: TCopyModeWS = cmwsAlle);
    function Find(aWirkstoffID: Integer): Boolean;
  end;


implementation


{
********************************************************************************************************************************************************************************************************************************************* TWirkstoffProbenAnalyse **********************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffProbenAnalyse.Create(const aConnectionString: string; aDataWPA: TDataWPA);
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
  fDataWPA := aDataWPA;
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

procedure TWirkstoffProbenAnalyse.Delete(aID: Integer; aPI: LongWord; aUlfd: Integer);
begin
  if(aID > 0)then begin
    fDeleteProc.Parameters.ParamByName('@ID').Value := aID;
    fDeleteProc.Parameters.ParamByName('@PI').Value := null;
    fDeleteProc.Parameters.ParamByName('@Ulfd').Value := null;
  end
  else begin
    fDeleteProc.Parameters.ParamByName('@ID').Value := null;
    fDeleteProc.Parameters.ParamByName('@PI').Value := aPI;
    fDeleteProc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  end;

  fDeleteProc.ExecProc;
end;

procedure TWirkstoffProbenAnalyse.DeleteByID(aID: Integer);
begin
  Delete(aID,0,0);
end;

procedure TWirkstoffProbenAnalyse.DeleteBy_PI_Ulfd(aPI: LongWord; aULfd: Integer);
begin
  Delete(0,aPI,aUlfd);
end;

function TWirkstoffProbenAnalyse.FindByPIandUlfd(aPI, aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
begin
  fDocWhereSql.Clear;
  PrepDocPIWhereSql;
  PrepDocUlfdWhereSql;
  PrepSelectSql(TWirkstoffLoadMode.wslOhneDoc);
  if LadeDoc(fBrowSelectQuery, 0, aPI, aUlfd, 0, TWirkstoffLoadMode.wslOhneDoc) then begin
    result := true;
    aID := fBrowSelectQuery.FieldByName('ID').AsInteger;
    aFkWirkstoff := fBrowSelectQuery.FieldByName('FkWirkstoff').AsInteger;
    aName := fBrowSelectQuery.FieldByName('Name').AsString;
  end else begin
    result := false;
    aID := 0;
    aFkWirkstoff := 0;
    aName := '';
  end;
end;

function TWirkstoffProbenAnalyse.LadeDoc(aQuery: TADOQuery; aID, aPI, aUlfd, aFkWirkstoff: Integer; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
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

      mPara := aQuery.Parameters.FindParam('PI');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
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
      on E : Exception do
        raise Exception.CreateFmt('TWirkstoffAnalyse.LadeDoc'+#13#10+'%s',[E.Message]);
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

function TWirkstoffProbenAnalyse.Save(aID, aFkWirkstoff, aPI, aUlfd: Integer; const aAngelegtVon: string): Integer;
begin
  if(aID > 0) then
    fSaveProc.Parameters.ParamByName('@ID').Value := aID
  else
    fSaveProc.Parameters.ParamByName('@ID').Value := Null;

  fSaveProc.Parameters.ParamByName('@FKWirkstoff').Value := aFkWirkstoff;
  fSaveProc.Parameters.ParamByName('@PI').Value := aPI;
  fSaveProc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fSaveProc.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
  fSaveProc.Parameters.ParamByName('@ReturnID').Value := null;

  fSaveProc.ExecProc;
  result := fSaveProc.Parameters.ParamByName('@ReturnID').Value;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeleteByID(const aConnectionString: string; aID: Integer);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString, nil);
  try
    mWirkstoffProbenAnalyse.DeleteByID(aID);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class procedure TWirkstoffProbenAnalyse.StaticDeleteBy_PI_Ulfd(const aConnectionString: string; aPI: LongWord; aULfd: Integer);
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString, nil);
  try
    mWirkstoffProbenAnalyse.DeleteBy_PI_Ulfd(aPI, aULfd);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticFindByPIandUlfd(const aConnectionString: string; aPI, aUlfd: Integer; out aID, aFkWirkstoff: Integer; out aName: string): Boolean;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString, nil);
  try
    result := mWirkstoffProbenAnalyse.FindByPIandUlfd(aPI, aUlfd, aID, aFkWirkstoff, aName);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

class function TWirkstoffProbenAnalyse.StaticSave(const aConnectionString: string; aID, aFkWirkstoff, aPI, aUlfd: Integer; const aAngelegtVon: string): Integer;
var
  mWirkstoffProbenAnalyse: TWirkstoffProbenAnalyse;
begin
  mWirkstoffProbenAnalyse := TWirkstoffProbenAnalyse.Create(aConnectionString, nil);
  try
    result := mWirkstoffProbenAnalyse.Save(aID, aFkWirkStoff, aPI,aUlfd,aAngelegtVon);
  finally
    mWirkstoffProbenAnalyse.Free;
  end;
end;

{
***************************************************************************************************************************************************************************************************************************************************** TDataWPA *****************************************************************************************************************************************************************************************************************************************************
}
constructor TDataWPA.Create(aID: Integer; aInPBeinbinden: Boolean; const aName, aAnalyse: string; aPB, aPI: LongWord; aKundeNr, aUlfd: Integer);
begin
  inherited Create;
  fID := aID;
  fInPBeinbinden := aInPBeinbinden;
  fName := aName;
  fAnalyse := aAnalyse;
  fPB := aPB;
  fPI := aPI;
  fKundeNr := aKundeNr;
  fUlfd := aUlfd;
end;

function TDataWPA.Copy: TDataWPA;
begin
  result := TDataWPA.Create(ID, InPBeinbinden, Name, Analyse, PB, PI, KundeNr, Ulfd);
end;

function TDataWPA.GetAnalyse: string;
begin
  result := fAnalyse;
end;

function TDataWPA.GetAnalyseName: string;
begin
  result := fAnalyseName
end;

function TDataWPA.GetID: Integer;
begin
  result := fID;
end;

function TDataWPA.GetKundeName: string;
begin
  result := fKundeName;
end;

function TDataWPA.GetKundeNr: Integer;
begin
  result := fKundeNr;
end;

function TDataWPA.GetPB: LongWord;
begin
  result := fPB;
end;

function TDataWPA.GetPI: LongWord;
begin
  result := fPI;
end;

function TDataWPA.GetUlfd: Integer;
begin
  result := fUlfd;
end;

procedure TDataWPA.SetAnalyse(const Value: string);
begin
  fAnalyse := Value;
end;

procedure TDataWPA.SetAnalyseName(Value: string);
begin
  fAnalyseName := Value;
end;

procedure TDataWPA.SetID(Value: Integer);
begin
  fID := Value;
end;

procedure TDataWPA.SetKundeName(Value: string);
begin
  fKundeName := Value;
end;

procedure TDataWPA.SetKundeNr(Value: Integer);
begin
  fKundeNr := Value;
end;

procedure TDataWPA.SetPB(Value: LongWord);
begin
  fPB := Value;
end;

procedure TDataWPA.SetPI(Value: LongWord);
begin
  fPI := Value;
end;

procedure TDataWPA.SetUlfd(Value: Integer);
begin
  fUlfd := Value;
end;

{
*************************************************************************************************************************************************************************************************************************************************** TDataListWPA ***************************************************************************************************************************************************************************************************************************************************
}
procedure TDataListWPA.Copy(aDest: TDataListWPA; aCopyMode: TCopyModeWS = cmwsAlle);
var
  i : integer;
begin
  aDest.Clear;
  for I := 0 to Count - 1 do begin
    case aCopyMode of
      cmwsInPbEingebundene : begin
        if Items[i].InPBeinbinden then
          aDest.Add(Items[i].Copy);
      end; // cmwsInPbEingebundene

      cmwsSeparatePDF : begin
        if not Items[i].InPBeinbinden then
          aDest.Add(Items[i].Copy);
      end; // cmwsInPbEingebundene

      else
        aDest.Add(Items[i].Copy);
    end;//case
  end;
end;

function TDataListWPA.Find(aWirkstoffID: Integer): Boolean;
var
  i : integer;
begin
  result := false;
  for I := 0 to Count - 1 do begin
    if (Items[i].ID = aWirkstoffID) then begin
      result := true;
      exit;
    end;
  end;//for
end;



end.
