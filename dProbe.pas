unit dProbe;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TAfterDelDup = reference to procedure(aDelProc: TADOStoredProc);

  TProbeData = class(TDataModule)
    qrArbeit: TADOQuery;
    prcD_ProbePruefauftragDuplikate: TADOStoredProc;
    prcD_PruefDuplikate: TADOStoredProc;
    prcD_ProbenDuplikate: TADOStoredProc;
    qrProbeDup: TADOQuery;
    qrProbepruefAuftragDup: TADOQuery;
    qrPruef: TADOQuery;
    Connection: TADOConnection;
    prcIU_SafePA: TADOStoredProc;
    prcD_SafePA: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure ConnectionBeforeConnect(Sender: TObject);
    procedure LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fPruefWhere: TStringList;
    function MakePruefSql: string;
    procedure PrepPruefWherePbMitVersion;
    procedure PrepPruefWherePI;
    procedure PrepPruefWhereUlfd;

  public
    aAfterDelDup: TAfterDelDup;
    aAbDatum: TDateTime;
    procedure LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    procedure LoeschePro;
    procedure LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
    function LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    function LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
    procedure LoeschePA_ID(aID: Integer);
    procedure LoeschePA_Nr(aPA_Nr: Integer);
    function SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
    function LadePruef(const aPI: string; aUlfd: Integer; const aPbMitVersion: string): Boolean;
    function LadePruef_PBmitVersion(const aPbMitVersion: string): Boolean;
    function LadePruef_PU(const aPI: string; aUlfd: Integer): Boolean;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException, uProbe, dDB;

{$R *.dfm}

{
**************************************************************************************************************************************************************************************************************************************************** TProbeData ****************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeData.ConnectionBeforeConnect(Sender: TObject);
begin
  Connection.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TProbeData.DataModuleCreate(Sender: TObject);
begin
  fPruefWhere:= TStringList.Create;
  prcD_ProbenDuplikate.Parameters.Refresh;
  prcD_ProbePruefauftragDuplikate.Parameters.Refresh;
  prcD_PruefDuplikate.Parameters.Refresh;
  prcIU_SafePA.Parameters.Refresh;
  prcD_SafePA.Parameters.Refresh;
end;

procedure TProbeData.DataModuleDestroy(Sender: TObject);
begin
  fPruefWhere.Free;
end;

function TProbeData.LadeProbenDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrProbeDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbenDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadeProbenPruefauftrgaDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
  try
    if Assigned(aQuery)
    then mQueryPtr := aQuery
    else mQueryPtr := qrProbepruefAuftragDup;

    mQueryPtr.Close;
    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
    mQueryPtr.Open;
    result := mQueryPtr.Active;
  except
    on E:Exception
    do raise ELadisException.Create('TProbeData.LadeProbenPruefauftrgaDupAllRows'+#13#10+E.Message);
  end;
end;

function TProbeData.LadePruef(const aPI: string; aUlfd: Integer; const aPbMitVersion: string): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  try
    qrPruef.Close;
    qrPruef.Parameters.Clear;
    qrPruef.Sql.Text := MakePruefSql;
    qrPruef.Sql.Add('where 1=1');
    qrPruef.Sql.AddStrings(fPruefWhere);

    mPara := qrPruef.Parameters.FindParam('PI');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Size := Length(aPI);
      mPara.Value := aPI;
    end;

    mPara := qrPruef.Parameters.FindParam('ULfd');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

//    for I := 0 to Length(aStatus)-1
//    do begin
//      mPara := qrPruef.Parameters.FindParam('Status' + IntToStr(i));
//      if (mPara <> nil)
//      then begin
//        mPara.Direction := TParameterDirection.pdInput;
//        mPara.DataType := TFieldType.ftInteger;
//        mPara.Value := Integer(aStatus[i]);
//      end;
//    end;//for

//    mPara := qrPruef.Parameters.FindParam('PbNr');
//    if (mPara <> nil)
//    then begin
//      mPara.Direction := TParameterDirection.pdInput;
//      mPara.DataType := TFieldType.ftLargeInt;
//      mPara.Value := aPB;
//    end;

      mPara := qrPruef.Parameters.FindParam('PbMitVersion');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Size := Length(aPbMitVersion);
        mPara.Value := aPbMitVersion;
      end;

    qrPruef.Open;
    result := not qrPruef.IsEmpty;
  except
    on E : Exception do
    raise Exception.CreateFmt('TProdeData.LadePruef'+#13#10+'%s',[E.Message]);
  end;
end;

function TProbeData.LadePruefDupAllRows(aAbDatum: TDateTime; aQuery: TAdOQuery = nil): Boolean;
var
  mQueryPtr: TADOQuery;
begin
//  try
//    if Assigned(aQuery)
//    then mQueryPtr := aQuery
//    else mQueryPtr := qrPruefDup;
//
//    mQueryPtr.Close;
//    mQueryPtr.Parameters.ParamByName('AbPI').Value := TProbe.StaticDateToPI(aAbDatum);
//    mQueryPtr.Open;
//    result := mQueryPtr.Active;
//  except
//    on E:Exception
//    do raise ELadisException.Create('TProbeData.LadePruefDupAllRows'+#13#10+E.Message);
//  end;
end;

function TProbeData.LadePruef_PBmitVersion(const aPbMitVersion: string): Boolean;
begin
  if(Trim(aPbMitVersion) = '')
  then begin
    result := false;
    exit;
  end;

  fPruefWhere.clear;
  PrepPruefWherePbMitVersion;
  result := LadePruef('', // PI
                      0, // aUlfd
                      aPbMitVersion
                      );
end;

function TProbeData.LadePruef_PU(const aPI: string; aUlfd: Integer): Boolean;
begin
  if(Trim(aPI) = '')
  then begin
    result := false;
    exit;
  end;

  fPruefWhere.clear;
  PrepPruefWherePI;
  PrepPruefWhereUlfd;
  result := LadePruef(aPI,
                      aUlfd,
                      '' // aPBmitVersion
                      );
end;

procedure TProbeData.LoeschePA_ID(aID: Integer);
begin
  try
    prcD_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aID;
    prcD_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_ID'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePA_Nr(aPA_Nr: Integer);
begin
  try
    prcD_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcD_SafePA.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePA_Nr'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePro;
begin
end;

procedure TProbeData.LoescheProbenDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_ProbenDuplikate.Close;
    prcD_ProbenDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbenDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_ProbenDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbenDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoescheProbePruefauftragDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_ProbePruefauftragDuplikate.Close;
    prcD_ProbePruefauftragDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_ProbePruefauftragDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_ProbePruefauftragDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoescheProbePruefauftragDuplikate'+#13#10+E.Message);
  end;
end;

procedure TProbeData.LoeschePruefDuplikate(aAbDatum: TDateTime; aAfterDelDup: TAfterDelDup = nil);
begin
  try
    prcD_PruefDuplikate.Close;
    prcD_PruefDuplikate.Parameters.ParamByName('@AbDatum').Value := aAbDatum;
    prcD_PruefDuplikate.Open;

    if Assigned(aAfterDelDup)
    then aAfterDelDup(prcD_PruefDuplikate);
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.LoeschePruefDuplikate'+#13#10+E.Message);
  end;
end;

function TProbeData.MakePruefSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('REC_ID');
    mSql.Add(',PiNr');
    mSql.Add(',PiDat');
    mSql.Add(',PiLfd');
    mSql.Add(',ULfd');
    mSql.Add(',PbDat');
    mSql.Add(',PbLfd');
    mSql.Add(',PbKorrNr');
    mSql.Add(',PaNr');
    mSql.Add(',Analyseart');
    mSql.Add(',UnterschriftNr');
    mSql.Add(',Status');
    mSql.Add(',GesamtErgebnis');
    mSql.Add(',Akkreditiert');
    mSql.Add(',Unterauftrag');
    mSql.Add(',UnterauftragWer');
    mSql.Add(',Beginn_Wer');
    mSql.Add(',Beginn_Dat');
    mSql.Add(',Beginn_Zeit');
    mSql.Add(',Ende_Wer');
    mSql.Add(',Ende_Dat');
    mSql.Add(',Ende_Zeit');
    mSql.Add(',Beurteilung');
    mSql.Add(',AbschlussDat');
    mSql.Add(',ErfassKz');
    mSql.Add(',KundenAuftrag');
    mSql.Add(',VersDatum');
    mSql.Add(',ErgebnisTextNrArr1');
    mSql.Add(',ErgebnisTextNrArr2');
    mSql.Add(',ErgebnisTextNrArr3');
    mSql.Add(',ErgebnisTextNrArr4');
    mSql.Add(',ErgebnisTextNrArr5');
    mSql.Add(',Historie');
    mSql.Add(',PBNr');
    mSql.Add(',Monat');
    mSql.Add(',Satz_Nr');
    mSql.Add(',PBGenehm_Genehmigt');
    mSql.Add(',PBGenehm_Wer');
    mSql.Add(',PBGenehm_Dat');
    mSql.Add(',PBGenehm_Zeit');
    mSql.Add(',PiInLabor_Status');
    mSql.Add(',PiInLabor_WerIn');
    mSql.Add(',PiInLabor_DatIn');
    mSql.Add(',PiInLabor_ZeitIn');
    mSql.Add(',PiInLabor_WerAus');
    mSql.Add(',PiInLabor_DatAus');
    mSql.Add(',PiInLabor_ZeitAus');
    mSql.Add(',POA');
    mSql.Add(',PbMitVersion');
    mSql.Add('FROM pruef');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TProbeData.PrepPruefWherePbMitVersion;
begin
   fPruefWhere.Add('and PbMitVersion = :PbMitVersion');
end;

procedure TProbeData.PrepPruefWherePI;
begin
   fPruefWhere.Add('and PiNr = :PI');
end;

procedure TProbeData.PrepPruefWhereUlfd;
begin
   fPruefWhere.Add('and ULfd = :ULfd');
end;

function TProbeData.SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
begin
  try
    prcIU_SafePA.Close;
    prcIU_SafePA.Parameters.ParamByName('@SafePA_ID').Value := aSafePA_ID;
    prcIU_SafePA.Parameters.ParamByName('@PANr').Value := aPA_Nr;
    prcIU_SafePA.Parameters.ParamByName('@PAVersion').Value := aPA_Version;
    prcIU_SafePA.Parameters.ParamByName('@Kundennummer').Value := aKundennummer;
    prcIU_SafePA.Parameters.ParamByName('@PABemerkung').Value := aPA_Bemerkung;
    prcIU_SafePA.Parameters.ParamByName('@CreatedOn').Value := aCreatedOn;
    prcIU_SafePA.Parameters.ParamByName('@CreatedByID').Value := aCreatedByID;
    prcIU_SafePA.Parameters.ParamByName('@isActive').Value := aIsActive;
    prcIU_SafePA.Parameters.ParamByName('@Rechnungsnummer').Value := aRechnungsnummer;
    prcIU_SafePA.Open;

    result := prcIU_SafePA.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TProbeData.SpeicherPA'+#13#10+E.Message);
  end;
end;

end.


















