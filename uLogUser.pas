unit uLogUser;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uStringlistEx,
  IdBaseComponent, IdComponent, IdRawBase, IdRawClient, IdIcmpClient;

type
  TLogUserData = class(TDataModule)
    LogUserDB: TADOConnection;
    qrLog: TADOQuery;
    qrLogid: TAutoIncField;
    qrLogzugriffNummer: TBCDField;
    qrLogdateIn: TDateTimeField;
    qrLogdateOut: TDateTimeField;
    qrLogPcNr: TIntegerField;
    qrLogPcName: TWideStringField;
    qrLogUserName: TWideStringField;
    qrLogUserVorname: TWideStringField;
    excDelete: TADOQuery;
    AutoIncField1: TAutoIncField;
    BCDField1: TBCDField;
    DateTimeField1: TDateTimeField;
    DateTimeField2: TDateTimeField;
    WideStringField1: TWideStringField;
    IntegerField1: TIntegerField;
    WideStringField2: TWideStringField;
    WideStringField3: TWideStringField;
    WideStringField4: TWideStringField;
    qrPcName: TADOQuery;
    qrLogIP: TStringField;
    IdIcmpClient1: TIdIcmpClient;
    procedure LogUserDBBeforeConnect(Sender: TObject);
    procedure IdIcmpClient1Reply(ASender: TComponent;
      const AReplyStatus: TReplyStatus);
  private
    FID: Integer;
    fDeleteSql: TStringlistEx;
    fSelectSql: TStringlistEx;
    fSelectWhere: TStringlistEx;
    fDeleteWhere: TStringlistEx;
    function OpenLog(aLadisPcNr: Integer; const aComputerName: string): Boolean;
    procedure PrepDeleteWherePcName;
    procedure PrepSelectWhereLadisPcNr;
    procedure PrepSelectWherePcName(aGleicherName: Boolean = True);
  public
    constructor Create(aOwner: TComponent); reintroduce;
    destructor Destroy; override;
    function LogUser(aZugriffnummer, aPcNr: integer; const aPcName, aUserName, aUserVorname, aIP: string): Integer;
    procedure UnlogUser(aID : integer = 0);
    procedure LoeschePcName(const aPcName : string);
    procedure SyncLogs;
    class procedure StaticLoeschePcName(const aPcName : string); static;
    procedure Loesche(const aPcName: string);
    procedure LoeschAlleLogs;
    {{
    MS 03.11.2020
    Prueft, ob Ladis mit der PC-Nummer, die in den Ladis-Verknuepfungen ( // pcnr=? ) hinterlegt ist,
    bereits auf einem anderen PC gestartet wurde.
    }
    function PruefMehrfachAnmeldung(aLadisPcNr: Integer; const aComputerName: string): Boolean;
  end;

implementation

uses
  Funktion, Calls, Dialogs, NetzIO;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************** TLogUserData ***************************************************************************************************************************************************************************************************************************************************
}
constructor TLogUserData.Create(aOwner: TComponent);
begin
  inherited Create(aOwner);
  fDeleteSql := TStringlistEx.Create();
  fDeleteSql.Add('delete FROM login_log where 1=1');
  fDeleteWhere := TStringlistEx.Create();
  fSelectWhere := TStringlistEx.Create();

  fSelectSql := TStringlistEx.Create();
  fSelectSql.Add('SELECT id');
  fSelectSql.Add(',zugriffNummer');
  fSelectSql.Add(',dateIn');
  fSelectSql.Add(',dateOut');
  fSelectSql.Add(',PcNr');
  fSelectSql.Add(',PcName');
  fSelectSql.Add(',UserName');
  fSelectSql.Add(',UserVorname');
  fSelectSql.Add(',IP');
  fSelectSql.Add('FROM login_log');
  fSelectSql.Add('where 1=1');
end;

destructor TLogUserData.Destroy;
begin
  FreeAndNil(fSelectSql);
  FreeAndNil(fSelectWhere);
  FreeAndNil(fDeleteSql);
  FreeAndNil(fDeleteWhere);
  inherited Destroy;
end;

procedure TLogUserData.IdIcmpClient1Reply(ASender: TComponent;
  const AReplyStatus: TReplyStatus);
begin
//  ShowMessage('Received ' + IntToStr(AReplyStatus.BytesReceived) + ' ' +
//               'Bytes from ' + AReplyStatus.FromIpAddress + ' ' +
//               'after ' + IntToStr(AReplyStatus.MsRoundTripTime) + ' ms.');
end;

procedure TLogUserData.LoeschAlleLogs;
begin
  fDeleteWhere.Clear;
  Loesche('');
end;

procedure TLogUserData.Loesche(const aPcName: string);
var
  mPara : TParameter;
begin
  fDeleteWhere.Clear;
  PrepDeleteWherePcName;
  excDelete.SQL.Clear;
  excDelete.SQL.AddStrings(fDeleteSql);
  excDelete.SQL.AddStrings(fDeleteWhere);
  PrepSelectWherePcName();

  mPara := excDelete.Parameters.FindParam('PcName');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftString;
    mPara.Value := aPcName;
  end;

  excDelete.ExecSQL;
end;

procedure TLogUserData.LoeschePcName(const aPcName : string);
begin
  fDeleteWhere.Clear;
  PrepDeleteWherePcName;
  Loesche(aPcName);
end;

function TLogUserData.LogUser(aZugriffnummer, aPcNr: integer; const aPcName, aUserName, aUserVorname, aIP: string): Integer;
begin
  fSelectWhere.Clear;
  PrepDeleteWherePcName;
  OpenLog(aPcNr,aPcName);
  qrLog.Insert;
  qrLog['Zugriffnummer'] := aZugriffnummer;
  qrLog['PcNr'] := aPcNr;
  qrLog['PcName'] := aPcName;
  qrLog['UserName'] := Trim(aUserName);
  qrLog['UserVorName'] := Trim(aUserVorName);
  qrLog['DateIn'] := now;
  qrLog['IP'] := aIP;
  qrLog.Post;
  FID := qrLog.FieldByName('ID').AsInteger;
  result := qrLog.FieldByName('ID').AsInteger;
//  IdIcmpClient1.Host := '172.31.131.44';
//  IdIcmpClient1.Ping();
end;

procedure TLogUserData.LogUserDBBeforeConnect(Sender: TObject);
begin
  LogUserDB.ConnectionString := Main.CurrentConString;
//  TMain.LogEvent('procedure TLogUserData.DBBeforeConnect -> Conn-String: ' +LogUserDB.ConnectionString);
end;

function TLogUserData.OpenLog(aLadisPcNr: Integer; const aComputerName: string): Boolean;
var
  mPara : TParameter;
begin
  qrLog.Close;
  qrLog.SQL.Clear;
  qrLog.SQL.AddStrings(fSelectSql);
  qrLog.SQL.AddStrings(fSelectWhere);

  mPara := qrLog.Parameters.FindParam('PcName');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftString;
    mPara.Value := aComputerName;
  end;

  mPara := qrLog.Parameters.FindParam('PcNr');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aLadisPcNr;
  end;

  qrLog.Open;
  result := not qrLog.IsEmpty;
end;

procedure TLogUserData.PrepDeleteWherePcName;
begin
  fDeleteWhere.Add('and PcName = :PcName');
end;

procedure TLogUserData.PrepSelectWhereLadisPcNr;
begin
  fSelectWhere.Add('and PcNr = :PcNr');
end;

procedure TLogUserData.PrepSelectWherePcName(aGleicherName: Boolean = True);
begin
  if aGleicherName then
    fSelectWhere.Add('and PcName = :PcName')
  else
    fSelectWhere.Add('and PcName <> :PcName')
end;

{{
MS 03.11.2020
Prueft, ob Ladis mit der PC-Nummer, die in den Ladis-Verknuepfungen ( // pcnr=? ) hinterlegt ist,
bereits auf einem anderen PC gestartet wurde.
}
function TLogUserData.PruefMehrfachAnmeldung(aLadisPcNr: Integer; const aComputerName: string): Boolean;
const
  cGleicherName = true;
var
  mPcName : string;
  mMeldung : TStringlist;
begin
  result := true;
  mMeldung := TStringlist.Create;
  try
    fSelectWhere.clear;
    PrepSelectWherePcName(not cGleichername);
    PrepSelectWhereLadisPcNr;
    if OpenLog(aLadisPcNr,aComputerName) then
    begin
      result := false;
      mMeldung.Add('Programm-Start nicht möglich!');
      mMeldung.Add('Folgende Benutzer haben Ladis mit Ihrer aktuellen');
      mMeldung.Add(Format('Ladis-PC-Nr. %d gestartet!',[aLadisPcNr]));
      qrLog.First;
      while (not qrLog.eof) do
      begin
        mMeldung.Add(Format('%s PC: %s',[Trim(Trim(qrLog.FieldByName('UserVorname').AsString)+ ' ' + Trim(qrLog.FieldByName('UserName').AsString)),
                                         Trim(qrLog.FieldByName('PcName').AsString)]));
        qrLog.Next;
      end;//while

      LadisMessage(mMeldung.Text);
    end;//if
  finally
    mMeldung.Free;
  end;
end;

class procedure TLogUserData.StaticLoeschePcName(const aPcName : string);
var
  mLogUserData : TLogUserData;
begin
  mLogUserData := TLogUserData.Create(nil);
  try
    mLogUserData.LoeschePcName(aPcName);
  finally
    mLogUserData.Free;
  end;
end;

procedure TLogUserData.SyncLogs;
const
  cNurName = true;
var
  I: Integer;
  mLoeschListe : TStringlistEx;
  mAktivePcListe : TStringlistEx;
  mDummy : integer;
begin
  mAktivePcListe := TStringlistEx.Create;
  mLoeschListe := TStringlistEx.Create;
  try
    // Die Liste der angemeldeten PC, wie sie in der Ladis-Datei stehen.
    GetAktivePCliste(mAktivePcListe, cNurName);
    // Ist die Liste leer?
    if mAktivePcListe.Count = 0 then
    begin
      // Die Liste ist leer.
      // Alle Eintraege aus der DB-Tabelle loeschen.
      LoeschAlleLogs;
      // Es gibt nicht nichts weiter zu tun.
      exit;
    end;

    // Die Liste ist nicht leer.
    // Jetzt die Eintraege fuer die eingeloggten Benutzer aus der DB holen
    // und pruefen, ob diese in mAktivePcListe vorhanden sind.
    // Wenn nicht in mLoeschListe aufnehmen.
    qrPcName.Close;
    qrPcName.Open;
    while not qrPcName.Eof do
    begin
      if not mAktivePcListe.Find(Trim(qrPcName.FieldByName('PcName').AsString), mDummy)
      then mLoeschListe.Add(Trim(qrPcName.FieldByName('PcName').AsString));
      qrPcName.Next;
    end;// while

    // Alles aus mLoeschListe in der DB loeschen
    for I := 0 to mLoeschListe.Count-1 do
      LoeschePcName(mLoeschListe[i]);
  finally
    FreeAndNil(mLoeschListe);
    FreeAndNil(mAktivePcListe);
  end;
end;

procedure TLogUserData.UnlogUser(aID : integer = 0);
var
  mOk : Boolean;
begin
  OpenLog(0,'');
  if aID > 0 then
    mOk := qrLog.Locate('ID',aID,[])
  else
    mOk := qrLog.Locate('ID',FID,[]);

  if not mOk then
  begin
  //  LadisMessage('Fehler User-Logout!', mtWarning);
    exit;
  end;

  qrLog.Edit;
  qrLog['DateOut'] := now;
  qrLog.Post;
end;


end.


