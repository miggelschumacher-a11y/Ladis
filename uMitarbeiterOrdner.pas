unit uMitarbeiterOrdner;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  EMitarbeiterOrdner = class(Exception)
  end;

  TOrdnerTyp = ( otPruefbericht, otPollenanalyse );

  TMitarbeiterOrdnerData = class(TDataModule)
    qrOrdnerMA: TADOQuery;
    upOrdnerMA: TADOQuery;
    prcIU_MitarbeiterOrdner: TADOStoredProc;
  private
    fSelectSql: TStringList;
    fWhereSql: TStringList;
    function LadeOrdner(aQuery: TADOQuery; const aRefMitarbeiter: string; aLadisMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer): Boolean;
    procedure PrepGLIMS_MitarbeiterNrWhereSql;
    procedure PrepMitarbeiterNrWhereSql;
    procedure PrepRefMitarbeiterWhereSql;
    function BestimmeOrdner(aOrdnerTyp: TOrdnerTyp; out aOrdner: string): Boolean;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    function LadeAlleOrdner(aMitarbeiterNr: LongWord): Boolean;
    class procedure StaticSetzeOrdner(aMitarbeiterNr: LongWord; aOrdnerTyp: TOrdnerTyp; const aOrdner: string; aRefresh: Boolean = false); overload; static;
    class function StaticSucheOrdner(aMitarbeiterNr: LongWord; aOrdnerTyp: TOrdnerTyp; out aOrdner: string; aRefresh: Boolean = false): Boolean; overload; static;
    class function StaticSucheLadisMitarbeiterNr(aGLIMS_MitarbeiterNr: Integer; out aLadisMitarbeiterNr: Integer): Boolean; overload; static;
    function SucheLadisMitarbeiterNr(aGLIMS_MitarbeiterNr: Integer; out aLadisMitarbeiterNr: Integer): Boolean; overload;
    function SucheOrdner(aMitarbeiterNr: LongWord; aOrdnerTyp: TOrdnerTyp; out aOrdner: string; aRefresh: Boolean = false): Boolean; overload;
    function SucheOrdner(const aRefMitarbeiter: string; aOrdnerTyp: TOrdnerTyp; out aOrdner: string; aRefresh: Boolean = false): Boolean; overload;
    procedure SetzeOrdner(aOrdnerTyp: TOrdnerTyp; const aOrdner: string; aMitarbeiterNr: LongWord);
    function IU_MitarbeiterOrdner(const aRefMitarbeiter, aPOA_Pfad, aPB_Pfad, aVersendetPDF, aPF_Pfad_XML: string; aMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer; aID: Integer = 0): Integer;
    function InitMitarbeiterOrdner(aID, aMitarbeiterNr: Integer; const aRefMitarbeiter: string): Integer;
    function IU_MitarbeiterNr(aID, aMitarbeiterNr: Integer): Integer;
    function IU_PB_Pfad(aID: Integer; const aPB_Pfad: string): Integer;
    {{
    Sucht in der DB einen Eintrag mit der Mitarbeiternummer.
    Falls nichts gefunden werden konnte, wird ein Datensatz angelegt.
    }
    class function StaticInitMitarbeiterOrdner(aMitarbeiterNr: Integer; const aRefMitarbeiter: string): Integer; static;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses Funktion,Calls,Dialogs, dDB, uException;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TMitarbeiterOrdnerData ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TMitarbeiterOrdnerData.Create;
begin
  inherited Create(nil);
  fSelectSql := TStringList.Create();
  fSelectSql.add('select');
  fSelectSql.add(' ID');
  fSelectSql.add(',RefMitarbeiter');
  fSelectSql.add(',POA_Pfad');
  fSelectSql.add(',PB_Pfad');
  fSelectSql.add(',PF_Pfad_XML');
  fSelectSql.add(',VersendetPDF');
  fSelectSql.add(',MitarbeiterNr');
  fSelectSql.add(',GLIMS_MitarbeiterNr');
  fSelectSql.add('from MitarbeiterOrdner');
  fSelectSql.add('where 1=1');
  fWhereSql := TStringList.Create();
end;

destructor TMitarbeiterOrdnerData.Destroy;
begin
  FreeAndNil(fWhereSql);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

function TMitarbeiterOrdnerData.BestimmeOrdner(aOrdnerTyp: TOrdnerTyp; out aOrdner: string): Boolean;
begin
  result := true;
  aOrdner := '';
  if aOrdnerTyp = TOrdnerTyp.otPruefbericht
  then aOrdner := Trim(qrOrdnerMA.FieldByName('PB_Pfad').AsString)
  else if aOrdnerTyp = TOrdnerTyp.otPollenanalyse
  then aOrdner := Trim(qrOrdnerMA.FieldByName('POA_Pfad').AsString)
  else result := false;
end;

function TMitarbeiterOrdnerData.InitMitarbeiterOrdner(aID, aMitarbeiterNr: Integer; const aRefMitarbeiter: string): Integer;
begin
  try
    prcIU_MitarbeiterOrdner.Parameters.Refresh;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ID').Value := aID;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@RefMitarbeiter').Value := aRefMitarbeiter;
    prcIU_MitarbeiterOrdner.ExecProc;
    result := prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TMitarbeiterOrdnerData.InitMitarbeiterOrdner'+#13#10+E.Message) ;
  end;
end;

function TMitarbeiterOrdnerData.IU_MitarbeiterNr(aID, aMitarbeiterNr: Integer): Integer;
begin
  try
    prcIU_MitarbeiterOrdner.Parameters.Refresh;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ID').Value := aID;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
    prcIU_MitarbeiterOrdner.ExecProc;
    result := prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TMitarbeiterOrdnerData.IU_MitarbeiterNr'+#13#10+E.Message) ;
  end;
end;

function TMitarbeiterOrdnerData.IU_MitarbeiterOrdner(const aRefMitarbeiter, aPOA_Pfad, aPB_Pfad, aVersendetPDF, aPF_Pfad_XML: string; aMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer; aID: Integer = 0): Integer;
begin
  try
    prcIU_MitarbeiterOrdner.Parameters.Refresh;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ID').Value := aID;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@RefMitarbeiter').Value := aRefMitarbeiter;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@POA_Pfad').Value := aPOA_Pfad;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@PB_Pfad').Value := aPB_Pfad;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@VersendetPDF').Value := aVersendetPDF;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@PF_Pfad_XML').Value := aPF_Pfad_XML;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@GLIMS_MitarbeiterNr').Value := aGLIMS_MitarbeiterNr;
    prcIU_MitarbeiterOrdner.ExecProc;
    result := prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TMitarbeiterOrdnerData.IU_MitarbeiterOrdner'+#13#10+E.Message) ;
  end;
end;

function TMitarbeiterOrdnerData.IU_PB_Pfad(aID: Integer; const aPB_Pfad: string): Integer;
begin
  try
    prcIU_MitarbeiterOrdner.Parameters.Refresh;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ID').Value := aID;
    prcIU_MitarbeiterOrdner.Parameters.ParamByName('@PB_Pfad').Value := aPB_Pfad;
    prcIU_MitarbeiterOrdner.ExecProc;
    result := prcIU_MitarbeiterOrdner.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TMitarbeiterOrdnerData.IU_PB_Pfad'+#13#10+E.Message) ;
  end;
end;

function TMitarbeiterOrdnerData.LadeAlleOrdner(aMitarbeiterNr: LongWord): Boolean;
begin
  fWhereSql.Clear;
  PrepMitarbeiterNrWhereSql;
  result := LadeOrdner( qrOrdnerMA,
                        '', // RefMitarbeiter,
                        aMitarbeiterNr, // MitarbeiterNr,
                        0 //aGLIMS_MitarbeiterNr
                        );
end;

function TMitarbeiterOrdnerData.LadeOrdner(aQuery: TADOQuery; const aRefMitarbeiter: string; aLadisMitarbeiterNr, aGLIMS_MitarbeiterNr: Integer): Boolean;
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

      mPara := aQuery.Parameters.FindParam('MitArbeiterNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aLadisMitArbeiterNr;
      end;

      mPara := aQuery.Parameters.FindParam('GLIMS_MitarbeiterNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aGLIMS_MitarbeiterNr;
      end;

      mPara := aQuery.Parameters.FindParam('RefMitarbeiter');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aRefMitarbeiter;
      end;

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TMitarbeiterOrdnerData.LadeOrdner'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TMitarbeiterOrdnerData.PrepGLIMS_MitarbeiterNrWhereSql;
begin
  fWhereSql.Add('and GLIMS_MitarbeiterNr = :GLIMS_MitarbeiterNr');
end;

procedure TMitarbeiterOrdnerData.PrepMitarbeiterNrWhereSql;
begin
  fWhereSql.Add('and MitarbeiterNr = :MitarbeiterNr');
end;

procedure TMitarbeiterOrdnerData.PrepRefMitarbeiterWhereSql;
begin
  fWhereSql.Add('and RefMitarbeiter = :RefMitarbeiter');
end;

procedure TMitarbeiterOrdnerData.SetzeOrdner(aOrdnerTyp: TOrdnerTyp; const aOrdner: string; aMitarbeiterNr: LongWord);
begin
  upOrdnerMA.Close;
  upOrdnerMA.SQL.Clear;
  upOrdnerMA.SQL.Add('update MitarbeiterOrdner set');

   if (aOrdnerTyp = TOrdnerTyp.otPruefbericht) then
    upOrdnerMA.SQL.Add('PB_PFAD = :PFAD')
  else if (aOrdnerTyp = TOrdnerTyp.otPollenanalyse) then
    upOrdnerMA.SQL.Add('POA_PFAD = :PFAD');

   upOrdnerMA.SQL.Add('where MitarbeiterNr = :MitarbeiterNr');

   upOrdnerMA.Parameters.ParamByName('PFAD').Value := aOrdner;
   upOrdnerMA.Parameters.ParamByName('MitarbeiterNr').Value := aMitarbeiterNr;
   upOrdnerMA.Prepared := true;
   upOrdnerMA.ExecSQL;
end;

{{
Sucht in der DB einen Eintrag mit der Mitarbeiternummer.
Falls nichts gefunden werden konnte, wird ein Datensatz angelegt.
}
class function TMitarbeiterOrdnerData.StaticInitMitarbeiterOrdner(aMitarbeiterNr: Integer; const aRefMitarbeiter: string): Integer;
var
  mMitarbeiterOrdnerData: TMitarbeiterOrdnerData;
begin
  mMitarbeiterOrdnerData := TMitarbeiterOrdnerData.Create();
  try
    // Falls es für den Mitarbeiter noch keinen Eintrag gibt, wird einer angelegt.
    if mMitarbeiterOrdnerData.LadeAlleOrdner(aMitarbeiterNr)
    then result := mMitarbeiterOrdnerData.qrOrdnerMA.FieldByName('ID').AsInteger
    else result := mMitarbeiterOrdnerData.InitMitarbeiterOrdner(0,//ID -> Neuanlage
                                                                aMitarbeiterNr,
                                                                aRefMitarbeiter);
  finally
    mMitarbeiterOrdnerData.Free;
  end;
end;

class procedure TMitarbeiterOrdnerData.StaticSetzeOrdner(aMitarbeiterNr: LongWord; aOrdnerTyp: TOrdnerTyp; const aOrdner: string; aRefresh: Boolean = false);
var
  mMitarbeiterOrdnerData: TMitarbeiterOrdnerData;
begin
  mMitarbeiterOrdnerData := TMitarbeiterOrdnerData.Create();
  try
    mMitarbeiterOrdnerData.SetzeOrdner(aOrdnerTyp, aOrdner, aMitarbeiterNr);
  finally
    mMitarbeiterOrdnerData.Free;
  end;
end;

class function TMitarbeiterOrdnerData.StaticSucheLadisMitarbeiterNr(aGLIMS_MitarbeiterNr: Integer; out aLadisMitarbeiterNr: Integer): Boolean;
var
  mMitarbeiterOrdnerData: TMitarbeiterOrdnerData;
begin
  mMitarbeiterOrdnerData := TMitarbeiterOrdnerData.Create();
  try
    result := mMitarbeiterOrdnerData.SucheLadisMitarbeiterNr(aGLIMS_MitarbeiterNr,aLadisMitarbeiterNr);
  finally
    mMitarbeiterOrdnerData.Free;
  end;
end;

class function TMitarbeiterOrdnerData.StaticSucheOrdner(aMitarbeiterNr: LongWord; aOrdnerTyp: TOrdnerTyp; out aOrdner: string; aRefresh: Boolean = false): Boolean;
var
  mMitarbeiterOrdnerData: TMitarbeiterOrdnerData;
begin
  mMitarbeiterOrdnerData := TMitarbeiterOrdnerData.Create();
  try
    result :=  mMitarbeiterOrdnerData.SucheOrdner(aMitarbeiterNr, aOrdnerTyp, aOrdner, aRefresh);
  finally
    mMitarbeiterOrdnerData.Free;
  end;
end;

function TMitarbeiterOrdnerData.SucheLadisMitarbeiterNr(aGLIMS_MitarbeiterNr: Integer; out aLadisMitarbeiterNr: Integer): Boolean;
begin
  result := false;
  if(aGLIMS_MitarbeiterNr <= 0)
  then exit;

  fWhereSql.clear;
  PrepGLIMS_MitarbeiterNrWhereSql;
  if LadeOrdner(qrOrdnerMA,
                '', // RefMitarbeiter,
                0, // Ladis-MitarbeiterNr,
                aGLIMS_MitarbeiterNr
                )
  then begin
    result := true;
    aLadisMitarbeiterNr := qrOrdnerMA.FieldByname('MitarbeiterNr').AsInteger;
  end; //if
end;

function TMitarbeiterOrdnerData.SucheOrdner(aMitarbeiterNr: LongWord; aOrdnerTyp: TOrdnerTyp; out aOrdner: string; aRefresh: Boolean = false): Boolean;
begin
  result := false;
  aOrdner := '';
  fWhereSql.clear;
  PrepMitarbeiterNrWhereSql;
  if LadeOrdner(qrOrdnerMA,
                '', // RefMitarbeiter,
                aMitarbeiterNr,
                0 // GLIMS_MitarbeiterNr
                )
  then result := BestimmeOrdner(aOrdnerTyp, aOrdner);
end;

function TMitarbeiterOrdnerData.SucheOrdner(const aRefMitarbeiter: string; aOrdnerTyp: TOrdnerTyp; out aOrdner: string; aRefresh: Boolean = false): Boolean;
begin
  result := false;
  aOrdner := '';
  fWhereSql.clear;
  PrepRefMitarbeiterWhereSql;
  if LadeOrdner(qrOrdnerMA,
                aRefMitarbeiter,
                0, // LadisMitarbeiterNr
                0 // GLIMS_MitarbeiterNr
                )
  then result := BestimmeOrdner(aOrdnerTyp, aOrdner);
end;

end.







