unit dNMR;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen, uMesswerte;

type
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

  public type
    TStatus = (NichtUebernommen, Uebernommen, In_Ladis_Geaendert);
    MesswertFn = procedure(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil) of object;
  private
    // Die Methoden "SetzeMesswert" und "PruefeMesswert" werden, um Code-Redundanz zu vermeiden,
    // als Delegate an "PruefenPrim" übergeben werden.
    procedure PruefenPrim(var aPrSatz: PruefType; aMesswertFn: MesswertFn; aResult: TStrings = nil);
    procedure SetzeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
    procedure PruefeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
  public
    { Public-Deklarationen }
    procedure SetzeStatus(aID: Integer; aStatus: TStatus);
    class procedure SetzeStatusEx(aID: Integer; aStatus: TStatus);
    class function FindeAenderungenEx(aPI: LongInt; aPrSatz: PruefType; aAenderungen: TStrings): Integer; static;
    function PruefeAenderungen(aPI: LongInt; var aPrSatz: PruefType; aAenderungen: TStrings): Boolean;
    function FindPIinMessung(aPI: LongInt; aAnalyseNr: Integer; aStatus: TStatus): Integer; overload;
    function FindPIinMessung(aPI: LongInt; aAnalyseNr: Integer; aStatus: array of TStatus): Integer; overload;
    class function LadePI(aPI: LongInt; aAnalyseNr: Integer; aStatus: array of TStatus): Integer;
    function NMR_Pruefen(aPI: LongInt; var aPrSatz: PruefType): Boolean;
    class function NMR_PruefenEx(aPI: LongInt; var aPrSatz: PruefType): Boolean;
    procedure SendMail(aMail: TStrings);
    class procedure SendMailEx(aMail: TStrings);
  end;

implementation

{ %CLASSGROUP 'System.Classes.TPersistent' }

{$R *.dfm}

uses
  Funktion, Calls, Sonstig, TypInfo, Data.FmtBcd, StrUtils, uEMail;

procedure TNMR_Data.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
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

function TNMR_Data.NMR_Pruefen(aPI: LongInt; var aPrSatz: PruefType): Boolean;
var
  i: Integer;
  mAnsatz: AnalyseType;
  mBez: string;
begin
  result := false;
  if (FindPIinMessung(aPI, aPrSatz.Analyseart, TStatus.NichtUebernommen) > 0) then
  begin
    result := true;
    // Die Methoden "SetzeMesswert" wird, um Code-Redundanz zu vermeiden,
    // als Delegate an "PruefenPrim" übergeben werden.
    PruefenPrim(aPrSatz, self.SetzeMesswert);
    qrMessung.Edit;
    qrMessung['Status'] := GetEnumName(TypeInfo(TStatus), ord(TStatus.Uebernommen));
    qrMessung.Post;
  end;
end;

class function TNMR_Data.FindeAenderungenEx(aPI: LongInt; aPrSatz: PruefType;
  aAenderungen: TStrings): Integer;
var
  mDB: TNMR_Data;
begin
  mDB := TNMR_Data.Create(nil);
  try
    mDB.PruefeAenderungen(aPI, aPrSatz, aAenderungen);
    result := mDB.qrMessung.FieldByName('ID').AsInteger;
  finally
    mDB.Free;
  end;
end;

function TNMR_Data.FindPIinMessung(aPI, aAnalyseNr: Integer;
  aStatus: array of TStatus): Integer;
var
  i: Integer;
begin
  result := 0;
  for i := 0 to Length(aStatus) - 1 do
  begin
    result := FindPIinMessung(aPI, aAnalyseNr, aStatus[i]);
    if result > 0 then
      break;
  end;
end;

class function TNMR_Data.LadePI(aPI, aAnalyseNr: Integer; aStatus: array of TStatus): Integer;
var
  mNMR_Data : TNMR_Data;
begin
  mNMR_Data := TNMR_Data.Create(nil);
  try
    result := mNMR_Data.FindPIinMessung(aPI,aAnalyseNr, aStatus);
  finally
    mNMR_Data.Free;
  end;
end;

function TNMR_Data.PruefeAenderungen(aPI: LongInt; var aPrSatz: PruefType; aAenderungen: TStrings): Boolean;
var
  mFehler: TStringlist;
begin
  aAenderungen.Clear;
  mFehler := TStringlist.Create;
  try
    if (FindPIinMessung(aPI, aPrSatz.Analyseart, [TStatus.Uebernommen,TStatus.NichtUebernommen]) > 0) then
    begin
      // Die Methoden "PruefeMesswert" wird, um Code-Redundanz zu vermeiden,
      // als Delegate an "PruefenPrim" übergeben werden.
      PruefenPrim(aPrSatz, self.PruefeMesswert, aAenderungen);
    end;
    result := (aAenderungen.Count > 0);
  finally
    mFehler.Free;
  end;
end;

procedure TNMR_Data.PruefeMesswert(const aWertName, aWert: String; var aPrSatz: PruefType; aMesswertIndex: Integer; aResult: TStrings = nil);
begin
  TMesswert.PruefeMesswert(aWertName, aWert, aPrSatz, aMesswertIndex, aResult);
end;

function TNMR_Data.FindPIinMessung(aPI: LongInt; aAnalyseNr: Integer;
  aStatus: TStatus): Integer;
begin
  qrMessung.Close;
  qrMessung.Parameters.Clear;
  qrMessung.Parameters.CreateParameter('PI', ftLargeint, pdInput, 8, aPI);
  qrMessung.Parameters.CreateParameter('AnalyseNr', ftInteger, pdInput, 4, aAnalyseNr);
  qrMessung.Parameters.CreateParameter('Status', ftString, pdInput, 25, GetEnumName(TypeInfo(TStatus), ord(aStatus)));
  qrMessung.Open;
  result := qrMessung.FieldByName('ID').AsInteger;
end;

class function TNMR_Data.NMR_PruefenEx(aPI: LongInt;
  var aPrSatz: PruefType): Boolean;
var
  mNRM_Data: TNMR_Data;
begin
  mNRM_Data := TNMR_Data.Create(nil);
  try
    result := mNRM_Data.NMR_Pruefen(aPI, aPrSatz);
  finally
    mNRM_Data.Free;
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
  TEmail.SendeEmailSMTP_Ex(aMail);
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

procedure TNMR_Data.PruefenPrim(var aPrSatz: PruefType; aMesswertFn: MesswertFn; aResult: TStrings = nil);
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

end.
