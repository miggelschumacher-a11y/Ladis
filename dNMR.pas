unit dNMR;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen, uMesswerte;

type
  TMesswertFn = procedure (const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil) of object;
  TNMR_Data = class(TDataModule)
    DB: TADOConnection;
    qrMessErgebnis: TADOQuery;
    qrParaName: TADOQuery;
    qrAnalyse: TADOQuery;
    srcAnalyse: TDataSource;
    srcMessung: TDataSource;
    qrMail: TADOQuery;
    qrMessung: TADOQuery;
    upStatus: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
    procedure qrAnalyseAfterOpen(DataSet: TDataSet);
    procedure qrMessungAfterOpen(DataSet: TDataSet);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    procedure PrepAnalyseWhereSql;
    procedure PruefenPrim(var aPrSatz: PruefType; aMesswertFn: TMesswertFn; aResult: TStrings = nil);
    procedure PrepIdWhereSql;
    procedure SetzeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
    procedure PrepPiWhereSql;
    procedure PruefeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
    procedure PrepStatusWhereSql;
    procedure MakeSql(aQuery: TADOQuery; aHolMaxID: Boolean = true);
  public
    type
      TStatus = (NichtUebernommen, Uebernommen, In_Ladis_Geaendert);
    procedure SetzeStatus(aID: Integer; aStatus: TStatus);
    class procedure SetzeStatusEx(aID: Integer; aStatus: TStatus);
    class function StaticFindeAenderungen(aPI: Int64; aPrSatz: PruefType; aAenderungen: TStrings): Integer; static;
    function PruefeAenderungen(const aPI: string; var aPrSatz: PruefType; aAenderungen: TStrings): Boolean;
    function FindAnalyseInMessung(const aPI: string; aAnalyseNr: Integer): Integer;
    function LadePI(aPI: Int64): Boolean;
    function NMR_Pruefen(const aPI: string; var aPrSatz: PruefType): Boolean;
    class function NMR_PruefenEx(aPI: Int64; var aPrSatz: PruefType): Boolean;
    function LadeDaten(aID: Integer; aPI: Int64; aAnalyseNr: Integer; aStatus: TStatus; aQuery: TADOQuery; aHolMaxID: Boolean): Boolean;
    procedure SendMail(aMail: TStrings);
    class procedure SendMailEx(aMail: TStrings);
  end;

implementation

{ %CLASSGROUP 'System.Classes.TPersistent' }

{$R *.dfm}

uses
  Funktion, Calls, Sonstig, TypInfo, Data.FmtBcd, StrUtils, uEMail, uException;

{
**************************************************************************************************************************************************************************************************************************************************** TNMR_Data *****************************************************************************************************************************************************************************************************************************************************
}
procedure TNMR_Data.DataModuleCreate(Sender: TObject);
begin
  fWhereSql:= TStringList.Create;
end;

procedure TNMR_Data.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

procedure TNMR_Data.DBBeforeConnect(Sender: TObject);
begin
  DB.ConnectionString := Main.CurrentConString;
end;

function TNMR_Data.FindAnalyseInMessung(const aPI: string; aAnalyseNr: Integer): Integer;
var
  mPI64: int64;
begin
  if not qrMessung.Active
  then begin
    TryStrToInt64(aPI, mPI64);
    LadePI(mPI64);
  end;

  if Assigned(qrMessung.FindField('AnalyseNr'))
  and qrMessung.Locate('AnalyseNr',aAnalyseNr,[])
  then result := qrMessung.FieldByName('ID').AsInteger
  else result := 0;
end;

function TNMR_Data.LadeDaten(aID: Integer; aPI: Int64; aAnalyseNr: Integer; aStatus: TStatus; aQuery: TADOQuery; aHolMaxID: Boolean): Boolean;
var
  mPara : TParameter;
begin
  try
    aQuery.Close;
    MakeSql(aQuery,aHolMaxID);
    aQuery.Sql.AddStrings(fWhereSql);

    if(aHolMaxID)
    then aQuery.Sql.Add('group by PI, AnalyseNr, Status');

    mPara := aQuery.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := aQuery.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeInt;
      mPara.Value := aPI;
    end;

    mPara := aQuery.Parameters.FindParam('AnalyseNr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseNr;
    end;

    mPara := aQuery.Parameters.FindParam('Status');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := GetEnumName(TypeInfo(TStatus), ord(aStatus));
    end;

    aQuery.Open;
    result := not aQuery.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TNMRdata.LadeDaten'+#13#10+ E.Message);
  end;
end;

function TNMR_Data.LadePI(aPI: Int64): Boolean;
begin
  fWhereSql.Clear;
  PrepPiWhereSql;
  result := LadeDaten(0, // ID
                      aPI,
                      0, // AnalyseNr
                      TStatus.NichtUebernommen, // Wert ist hier nur Dummy
                      qrMessung,
                      true // HoleMaxID
                      );
end;

procedure TNMR_Data.MakeSql(aQuery: TADOQuery; aHolMaxID: Boolean = true);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.add('select');

  if(aHolMaxID)
  then begin
    aQuery.Sql.add(' Max(ID) ID');
    aQuery.Sql.add(',Max(Version) MaxVersion');
  end else
  begin
    aQuery.Sql.add('ID');
    aQuery.Sql.add(',Version');
  end;

  aQuery.Sql.add(',PI');
  aQuery.Sql.add(',Status');
  aQuery.Sql.add('from NMR_Messung_V');
  aQuery.Sql.add('where 1=1');
end;

function TNMR_Data.NMR_Pruefen(const aPI: string; var aPrSatz: PruefType): Boolean;
var
  i: Integer;
  mAnsatz: AnalyseType;
  mBez: string;
begin
  result := false;
  if (FindAnalyseInMessung(aPI,aPrSatz.Analyseart) > 0)
  and (qrMessung.FieldByName('Status').AsString = GetEnumName(TypeInfo(TStatus), ord(TStatus.NichtUebernommen)))
  then begin
    result := true;
    // Die Methoden "SetzeMesswert" wird, um Code-Redundanz zu vermeiden,
    // als Delegate an "PruefenPrim" übergeben werden.
    PruefenPrim(aPrSatz, self.SetzeMesswert);
    qrMessung.Edit;
    qrMessung['Status'] := GetEnumName(TypeInfo(TStatus), ord(TStatus.Uebernommen));
    qrMessung.Post;
  end;
end;

class function TNMR_Data.NMR_PruefenEx(aPI: Int64; var aPrSatz: PruefType): Boolean;
var
  mNRM_Data: TNMR_Data;
begin
  mNRM_Data := TNMR_Data.Create(nil);
  try
    result := mNRM_Data.NMR_Pruefen(IntToStr(aPI),aPrSatz);
  finally
    mNRM_Data.Free;
  end;
end;

procedure TNMR_Data.PrepAnalyseWhereSql;
begin
  fWhereSql.Add('and Status = :Status');
end;

procedure TNMR_Data.PrepIdWhereSql;
begin
  fWhereSql.Add('and ID = :ID');
end;

procedure TNMR_Data.PrepPiWhereSql;
begin
  fWhereSql.Add('and PI = :PI');
end;

procedure TNMR_Data.PrepStatusWhereSql;
begin
  fWhereSql.Add('and AnalyseNr = :AnalyseNr');
end;

function TNMR_Data.PruefeAenderungen(const aPI: string; var aPrSatz: PruefType; aAenderungen: TStrings): Boolean;
begin
  aAenderungen.Clear;
  if ((FindAnalyseInMessung(aPI, aPrSatz.Analyseart) > 0)
  and (  (qrMessung.FieldByName('Status').AsString = GetEnumName(TypeInfo(TStatus), ord(TStatus.Uebernommen)))
       or(qrMessung.FieldByName('Status').AsString = GetEnumName(TypeInfo(TStatus), ord(TStatus.NichtUebernommen)))))
  then begin
    // Die Methoden "PruefeMesswert" wird, um Code-Redundanz zu vermeiden,
    // als Delegate an "PruefenPrim" übergeben werden.
    PruefenPrim(aPrSatz, self.PruefeMesswert, aAenderungen);
  end;
  result := (aAenderungen.Count > 0);
end;

procedure TNMR_Data.PruefeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
begin
  TMesswert.PruefeMesswert(aWertName, aWert, aPrSatz, aMesswertIndex, aResult);
end;

procedure TNMR_Data.PruefenPrim(var aPrSatz: PruefType; aMesswertFn: TMesswertFn; aResult: TStrings = nil);
var
  i: Integer;
  mAnsatz: AnalyseType;
  mBez: string;
  mFehler : TStringlist;
begin
  mFehler := TStringlist.Create;
  try
    GetAnalyseart(aPrSatz.Analyseart, mAnsatz);
    // Erst ab dem siebten Eintrag prüfen
    for i := 7 to Length(aPrSatz.Messwert) do
    begin
      mBez := Trim(Strip(mAnsatz.Teil[i].BezeichnungE));
      // MS 18.07.2019
      // Laut Herrn Schaal Parameter 'leptospermum marker' ignorieren.
      if (mBez = '')or SameText(mBez,'leptospermum marker') then
        continue;
      if qrMessErgebnis.Locate('ParaName', mBez, [LoCaseInsensitive]) then
      begin
        aMesswertFn(mBez, qrMessErgebnis.FieldByName('Wert').AsString, aPrSatz, i, aResult);
      end
      else
      begin
        if Assigned(aResult) then
        begin
          // mFehler.Values['from'] := 'NoReply@intertek.com';
          mFehler.Values['body'] := Format('Fehler bei NMR-Datenübernahme für PI {%s} -> Kann Parameter: "%s" nicht in NMR-Analyse: "%d" finden!', [GetPiKey(aPrSatz.PiDat, aPrSatz.PiLfd), mBez, aPrSatz.Analyseart]);
          SendMail(mFehler);
        end;
        break;
      end;
    end;
  finally
    mFehler.Free;
  end;
end;

procedure TNMR_Data.qrAnalyseAfterOpen(DataSet: TDataSet);
begin
  qrParaName.Open;
end;

procedure TNMR_Data.qrMessungAfterOpen(DataSet: TDataSet);
begin
  qrMessErgebnis.Open;
end;

procedure TNMR_Data.SendMail(aMail: TStrings);
var
  i: Integer;
begin
  qrMail.Close;
  qrMail.Open;
  i := 0;
  while not qrMail.eof do
  begin
    aMail.Values[Format('to%.2d', [i + 1])] :=
      qrMail.FieldByName('Mail').AsString;
    Inc(i);
    qrMail.Next;
  end;
  TEmail.StaticSendeEmailSMTP(aMail);
end;

class procedure TNMR_Data.SendMailEx(aMail: TStrings);
var
  mNMR_Data: TNMR_Data;
begin
  mNMR_Data := TNMR_Data.Create(nil);
  try
    mNMR_Data.SendMail(aMail);
  finally
    mNMR_Data.Free;
  end;
end;

procedure TNMR_Data.SetzeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
begin
  TMesswert.SetzeMesswert(aWert, aPrSatz, aMesswertIndex);
end;

procedure TNMR_Data.SetzeStatus(aID: Integer; aStatus: TStatus);
begin
  upStatus.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TStatus), ord(aStatus));
  upStatus.Parameters.ParamByName('ID').Value := aID;
  upStatus.ExecSQL;
end;

class procedure TNMR_Data.SetzeStatusEx(aID: Integer; aStatus: TStatus);
var
  mNMR_Data: TNMR_Data;
begin
  mNMR_Data := TNMR_Data.Create(nil);
  try
    mNMR_Data.SetzeStatus(aID, aStatus);
  finally
    mNMR_Data.Free;
  end;
end;

class function TNMR_Data.StaticFindeAenderungen(aPI: Int64; aPrSatz: PruefType; aAenderungen: TStrings): Integer;
var
  mDB: TNMR_Data;
begin
  mDB := TNMR_Data.Create(nil);
  try
    mDB.PruefeAenderungen(IntToStr(aPI),aPrSatz, aAenderungen);
    result := mDB.qrMessung.FieldByName('ID').AsInteger;
  finally
    mDB.Free;
  end;
end;

end.
