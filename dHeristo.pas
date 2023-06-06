unit dHeristo;
{ TODO -cHeristo : Kunden initialisieren }
{ TODO -cHeristo : Analysen initialisieren }

interface

uses
  System.SysUtils, System.Classes, TypInfo, JclAnsiStrings, uVonHeristo, uAnHeristo, uHeristo,
  Data.DB, Data.Win.ADODB, Typen;

type
  THeristoVorgang = (AnHeristo,VonHeristo);
  THeristoStatus = (nicht_abgeschlossen, nicht_versendet, versendet, fehler);
  THeristoParaKetegorie = (AnalysePara, FixPara, VariPara);

  ExcHeristo = class(Exception)
  end;

  THeristoData = class(TDataModule)
    DB: TADOConnection;
    qrHeristo: TADOQuery;
    qrPara: TADOQuery;
    qrTmp: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure DBBeforeConnect(Sender: TObject);
    procedure qrHeristoNewRecord(DataSet: TDataSet);
  private
    FImportListe: TStringList;
    procedure ClearImportListe;
    procedure HeristoNrChange(Sender: TField);
  public
    function AddtoImpListe(aAnHeristo: TAnHeristo): Integer;
    class procedure AendereStatus(aPI, aAnalyseNr, aLldNr: Integer; aVorgang: THeristoVorgang; aAltStatus, aNeuStatus: THeristoStatus);
    class function AnalysePara2Heristo(const aParaName: string; aSprache : TSprache): Integer;
    procedure DB_AendereStatus(aPI, aAnalyseNr, aLfdNr: Integer; aVorgang: THeristoVorgang; aAltStatus, aNeuStatus: THeristoStatus);
    function DB_LoescheHeristo(aAnHeristo: TAnHeristo; aVorgang: THeristoVorgang; aStatus: THeristoStatus): Integer;
    function DB_NeuHeristo(aVersandDaten: TStringList; aAnHeristo: TAnHeristo; aVorgang: THeristoVorgang): Integer;
    function DoLadeParameter(aPara : TStringlist; aDataSource : TDataSource; aBeforePost : TDataSetNotifyEvent = nil): Boolean;
    procedure DoPruefeParameter(aParaNamenListe, aFehlerListe: TStringlist);
    procedure DoVersendeAnKunde(aKundeNr : Integer);
    procedure DoVersenden;
    procedure ErstelleVersandDaten;
    function LadeHeristo(aPara : TStringlist): Boolean;
    class procedure PruefeHeristoParameter(aULfd, aAnalyseNr: Integer; const aParaName: string; aFehlerListe: TStringlist); overload;
    class procedure PruefeHeristoParameter(const aParaName: string; aFehlerListe: TStringlist); overload;
    class function PruefeHeristoParameter(aData: ProbenType; aIndex: Integer = -1): Boolean; overload;
    class function PruefeHeristoParameter(aData: ProbenType; aFehlerListe: TStringlist; aIndex: Integer = -1): Boolean; overload;
    class procedure PruefeParameter(aParaNamenListe, aFehlerListe: TStringlist);
    class procedure Versenden;
    property ImportListe: TStringList read FImportListe;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Funktion, Sonstig, Auswert, uEMail, Calls;

{
********************************************************************************************* THeristoData *********************************************************************************************
}
function THeristoData.AddtoImpListe(aAnHeristo: TAnHeristo): Integer;
begin
  // Jede Heristo-Nr nur einmal in Liste aufnehmen.
  if(Trim(aAnHeristo.HeristoNr) = '')then
    raise ExcHeristo.Create('THeristoData.AddtoImpListe -> HeristoNr ist ungültig!');

  result := ImportListe.IndexOf(aAnHeristo.HeristoNr + IntToStr(aAnHeristo.LfdNr));
  if result = -1 then
  begin
    ImportListe.AddObject(aAnHeristo.HeristoNr + IntToStr(aAnHeristo.LfdNr), aAnHeristo);
    result := ImportListe.Count-1;
  end;
end;

class procedure THeristoData.AendereStatus(aPI, aAnalyseNr, aLldNr: Integer; aVorgang: THeristoVorgang; aAltStatus, aNeuStatus: THeristoStatus);
var
  mHeristoData : THeristoData;
begin
  mHeristoData := THeristoData.Create(nil);
  try
    mHeristoData.DB_AendereStatus(aPI,aAnalyseNr, aLldNr, aVorgang, aAltStatus, aNeuStatus);
  finally
    mHeristoData.Free;
  end;
end;

class function THeristoData.AnalysePara2Heristo(const aParaName: string; aSprache : TSprache): Integer;
var
  mHeristoData : THeristoData;
  mPara : TStringlist;
begin
  result := 0;
  mHeristoData := THeristoData.Create(nil);
  mPara := TStringlist.Create;
  { DONE :  THeristoData.AnalysePara2Heristo}
  try

    if(aSprache = TSprache.Deutsch)then
      mPara.Values['ParaName'] := aParaName
    else if(aSprache = TSprache.Englisch)then
      mPara.Values['ParaNameEN'] := aParaName
    else
     raise ExcHeristo.CreateFmt('THeristoData.AnalysePara2Heristo'+#13#10+'Sprache %d ist ungültig!',[Integer(aSprache)]);

    if not mHeristoData.DoLadeParameter(mPara, nil, nil) then
      raise ExcHeristo.CreateFmt('THeristoData.AnalyseNr2Heristo'+#13#10+'Konnte für Parameter "%s" keine Heristo-Nr. finden!',[aParaName]);
    result := mHeristoData.qrPara.FieldByName('HeristoNr').AsInteger;
  finally
    mPara.Free;
    mHeristoData.Free;
  end;
end;

procedure THeristoData.ClearImportListe;
var
  i : integer;
begin
  for I := 0 to FImportListe.Count-1 do
  begin
    if Assigned(FImportListe.Objects[i]) then
      FImportListe.Objects[i].Free;
  end;

  FImportListe.Clear;
end;

procedure THeristoData.DataModuleCreate(Sender: TObject);
begin
  FImportListe := TStringlist.Create;
end;

procedure THeristoData.DataModuleDestroy(Sender: TObject);
begin
  ClearImportListe;
  FImportListe.Free;
end;

procedure THeristoData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;

procedure THeristoData.DB_AendereStatus(aPI, aAnalyseNr, aLfdNr: Integer; aVorgang: THeristoVorgang; aAltStatus, aNeuStatus: THeristoStatus);
begin
  qrTmp.Close;
  qrTmp.SQL.Clear;
  qrTmp.SQL.Add('update Heristo_V set Status = :NeuStatus');
  qrTmp.SQL.Add('where PI = :PI');
  qrTmp.SQL.Add('and AnalyseNr = :AnalyseNr');
  qrTmp.SQL.Add('and LfdNr = :LfdNr');
  qrTmp.SQL.Add('and Status = :Status');
  qrTmp.SQL.Add('and Kategorie01 = :Kategorie01');

  qrTmp.Parameters.ParamByName('PI').Value := aPI;
  qrTmp.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrTmp.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(THeristoStatus),Ord(aAltStatus));
  qrTmp.Parameters.ParamByName('NeuStatus').Value := GetEnumName(TypeInfo(THeristoStatus),Ord(aNeuStatus));
  qrTmp.Parameters.ParamByName('Kategorie01').Value := GetEnumName(TypeInfo(THeristoVorgang),Ord(aVorgang));
  qrTmp.Parameters.ParamByName('LfdNr').Value := aLfdNr;
  qrTmp.ExecSQL;
end;

function THeristoData.DB_LoescheHeristo(aAnHeristo: TAnHeristo; aVorgang: THeristoVorgang; aStatus: THeristoStatus): Integer;
begin
  qrTmp.Close;
  qrTmp.SQL.Clear;
  qrTmp.SQL.Add('Delete from Heristo_V');
  qrTmp.SQL.Add('where ID =');
  qrTmp.SQL.Add('(');
  qrTmp.SQL.Add('SELECT id');
  qrTmp.SQL.Add('FROM Heristo_V');
  qrTmp.SQL.Add('where PI = :PI');
  qrTmp.SQL.Add('and AnalyseNr = :AnalyseNr');
  qrTmp.SQL.Add('and Status = :Status');
  qrTmp.SQL.Add('and Kategorie01 = :Kategorie01');
  qrTmp.SQL.Add('and LfdNr = :LfdNr');
  qrTmp.SQL.Add(')');

  qrTmp.Parameters.ParamByName('PI').Value := aAnHeristo.PI;
  qrTmp.Parameters.ParamByName('AnalyseNr').Value := aAnHeristo.AnalyseNr;
  qrTmp.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(THeristoStatus),Ord(aStatus));
  qrTmp.Parameters.ParamByName('Kategorie01').Value := GetEnumName(TypeInfo(THeristoVorgang),Ord(aVorgang));
  qrTmp.Parameters.ParamByName('LfdNr').Value := aAnHeristo.LfdNr;
  qrTmp.ExecSQL;
end;

function THeristoData.DB_NeuHeristo(aVersandDaten: TStringList; aAnHeristo: TAnHeristo; aVorgang: THeristoVorgang): Integer;
begin
  qrTmp.Close;
  qrTmp.SQL.Clear;
  qrTmp.SQL.Add('INSERT INTO Heristo_V');
  qrTmp.SQL.Add('(');
  qrTmp.SQL.Add('AngelegtVon');
  qrTmp.SQL.Add(',Data');
  qrTmp.SQL.Add(',PI');
  qrTmp.SQL.Add(',AnalyseNr');
  qrTmp.SQL.Add(',PB');
  qrTmp.SQL.Add(',HeristoNr');
  qrTmp.SQL.Add(',Kategorie01');
  qrTmp.SQL.Add(',KundeNr');
  qrTmp.SQL.Add(',Status');
  qrTmp.SQL.Add(',LfdNr');
  qrTmp.SQL.Add(')');
  qrTmp.SQL.Add('VALUES');
  qrTmp.SQL.Add('(');
  qrTmp.SQL.Add(':AngelegtVon');
  qrTmp.SQL.Add(',:Data');
  qrTmp.SQL.Add(',:PI');
  qrTmp.SQL.Add(',:AnalyseNr');
  qrTmp.SQL.Add(',:PB');
  qrTmp.SQL.Add(',:HeristoNr');
  qrTmp.SQL.Add(',:Kategorie01');
  qrTmp.SQL.Add(',:KundeNr');
  qrTmp.SQL.Add(',:Status');
  qrTmp.SQL.Add(',:LfdNr');
  qrTmp.SQL.Add(')');
  qrTmp.SQL.Add('SELECT SCOPE_IDENTITY() as ID;');

  qrTmp.Parameters.ParamByName('AngelegtVon').Value := Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname));
  qrTmp.Parameters.ParamByName('Kategorie01').Value := GetEnumName(TypeInfo(THeristoVorgang),Ord(aVorgang));
  qrTmp.Parameters.ParamByName('Data').Value := aVersandDaten.Text;
  qrTmp.Parameters.ParamByName('PI').Value := aAnHeristo.PI;
  qrTmp.Parameters.ParamByName('AnalyseNr').Value := aAnHeristo.AnalyseNr;
  qrTmp.Parameters.ParamByName('PB').Value := IntToStr(aAnHeristo.PB_Nr);
  qrTmp.Parameters.ParamByName('HeristoNr').Value := aAnHeristo.HeristoNr;
  qrTmp.Parameters.ParamByName('KundeNr').Value := IntToStr(aAnHeristo.KundeNr);
  qrTmp.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(THeristoStatus),Ord(THeristoStatus.nicht_abgeschlossen));
  qrTmp.Parameters.ParamByName('LfdNr').Value := aAnHeristo.LfdNr;
  qrTmp.Open;
  result := qrTmp.FieldByName('ID').AsInteger;
end;

function THeristoData.DoLadeParameter(aPara : TStringlist; aDataSource : TDataSource; aBeforePost : TDataSetNotifyEvent = nil): Boolean;
var
  mTmpNr : integer;
  I: Integer;
  mParanamenListe : TStringList;
  s : string;
begin
  qrPara.BeforePost := aBeforePost;
  qrPara.Close;
  qrPara.Sql.Clear;
  qrPara.Sql.Add('Select * from Heristo_Parameter_V');
  qrPara.Sql.Add('where 1=1');

  if Assigned(aPara) then
  begin
    if(Trim(aPara.Values['ID']) <> '')then
    begin
      qrPara.Sql.Add('and ID = :ID');
      qrPara.Parameters.ParamByName('ID').Value := Trim(aPara.Values['ID']);
    end
    else if(Trim(aPara.Values['HeristoNr']) <> '')then
    begin
      qrPara.Sql.Add('and HeristoNr = :HeristoNr');
      TryStrToInt(aPara.Values['HeristoNr'],mTmpNr);
      qrPara.Parameters.ParamByName('HeristoNr').Value := mTmpNr;
    end
    else if(Trim(aPara.Values['ParaName']) <> '')then
    begin
      qrPara.Sql.Add('and ParaName = :ParaName');
      qrPara.Parameters.ParamByName('ParaName').Value := Trim(aPara.Values['ParaName']);
    end
    else if(Trim(aPara.Values['ParaNameEN']) <> '')then
    begin
      qrPara.Sql.Add('and ParaNameEN = :ParaNameEN');
      qrPara.Parameters.ParamByName('ParaNameEN').Value := Trim(aPara.Values['ParaNameEN']);
    end;
  end;

  if(Trim(aPara.Values['Order01']) <> '')then
  begin
    qrPara.Sql.Add('order by ' + aPara.Values['Order01']);
  end;

  qrPara.Open;
  if Assigned(aDataSource) then
    aDataSource.DataSet := qrPara;
  result := not qrPara.IsEmpty;
end;

procedure THeristoData.DoPruefeParameter(aParaNamenListe, aFehlerListe: TStringlist);
var
  mSqlPara : TStringList;
  s : string;
  i : Integer;
begin
  aFehlerListe.Clear;
  if aParaNamenListe.Count < 1 then
    exit;
  qrPara.BeforePost := nil;
  qrPara.Close;
  qrPara.Sql.Clear;
  qrPara.Sql.Add('Select * from Heristo_Parameter_V');
  qrPara.Sql.Add('where 1=1');
  mSqlPara := TStringList.Create;
  try
    s := 'and ParaName in (';
    for I := 0 to aParaNamenListe.Count-1 do
    begin
      s := s + StrSingleQuote(aParaNamenListe[i]);
      if i < aParanamenListe.Count-1 then
        s := s + ',' ;
    end;
    s := s + ')';
    qrPara.Sql.Add(s);
    qrPara.Open;

    for I := 0 to aParaNamenListe.Count-1 do
    begin
      if not qrPara.Locate('ParaName',aParaNamenListe[i],[loCaseInsensitive]) then
      begin
        aFehlerListe.Add(Format('Parameter "%s" hat keine Heristo-Nr!',[aParaNamenListe[i]]));
      end;
    end;
  finally
    mSqlPara.Free;
  end;
end;

procedure THeristoData.DoVersendeAnKunde(aKundeNr : Integer);
var
  mPara : TStringlist;
  mVersandDateiListe : TStringlist;
  mVersandDaten : TStringlist;
  mEmailPara : TStringlist;
  mEmailAdressen : TStringlist;
  mVersandInfo : TStringlist;
  s,mSendFilename : string;
  i : integer;
begin
  if aKundeNr <= 0 then
    raise ExcHeristo.CreateFmt('THeristoData.DoVersendeAnKunde -> aKundeNr (%d) muss größer 0 sein!',[aKundeNr]);

  mPara := TStringlist.Create;
  mVersandDateiListe := TStringlist.Create;
  mVersandDaten := TStringlist.Create;
  mEmailPara := TStringlist.Create;
  mEmailAdressen := TStringlist.Create;
  try
    // Alle Email-Adressen laden, die für den Kunden für den Heristo-Versand hinterlegt sind.
    mEmailPara.Values[TEmail.cParaKundeNummer] := IntToStr(aKundeNr);
    mEmailPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.AnHeristoKunde];
    TEmail.LadeEmailAdressen(mEmailPara,mEmailAdressen);
    // Gibt es für den Kunden KEINE Email-Adressen, die für den Heristo-Vesrand hinterlegt sind.
    if mEmailAdressen.Count <= 0 then
      // Es für den Kunden KEINE Email-Adressen, die für den Heristo-Vesrand hinterlegt sind.
      raise ExcHeristo.CreateFmt('THeristoData.DoVersendeAnKunde -> Keine Email-Adresse für Kunde (%d) gefunden!',[aKundeNr]);

    for I := 0 to mEmailAdressen.Count-1 do
      mEmailPara.Values['to'+StrPadLeft(IntToStr(i+1),2,'0')] := mEmailAdressen[i];

    // Alle Heristo-Daten laden, die den Status "nicht versendet" haben.
    mPara.Values['KundeNr'] := IntToStr(aKundeNr);
    mPara.Values['Status'] := GetEnumName(TypeInfo(THeristoStatus),Ord(THeristoStatus.nicht_versendet));
    LadeHeristo(mPara);
    i := 1;
    while not qrHeristo.Eof do
    begin
      // Temporären Dateinamen für den Versand erstellen.
      mSendFilename := IncludeTrailingPathDelimiter(NormDirVz) + IncludeTrailingPathDelimiter(AusWert.cHeristo_TransferOrdner);
      ForceDirectories(mSendFilename);
      mSendFilename := mSendFilename + 'PB' + qrHeristo.FieldByName('PB').AsString + '.txt';
      mVersandDaten.Clear;
      mVersandDaten.Add(qrHeristo.FieldByName('Data').AsString);
      mVersandDaten.SaveToFile(mSendFilename);
      // Speicher wird im Finally-Block freigegeben
      mVersandInfo := TStringlist.Create;
      mVersandInfo.Values['ID'] := qrHeristo.FieldByName('ID').AsString;
      mVersandInfo.Values['Datei'] := mSendFilename;
      mVersandInfo.Values['HeristoNr'] := Trim(qrHeristo.FieldByName('HeristoNr').AsString);
      mVersandInfo.Values['PI'] := Trim(qrHeristo.FieldByName('PI').AsString);
      mVersandInfo.Values['LfdNr in PI'] := Trim(qrHeristo.FieldByName('LfdNr').AsString);
      mVersandInfo.Values['AnalyseNr'] := Trim(qrHeristo.FieldByName('AnalyseNr').AsString);
      mVersandDateiListe.AddObject(qrHeristo.FieldByName('PB').AsString, mVersandInfo);
      mEmailPara.Values['attachment'+StrPadLeft(IntToStr(i),2,'0')] := mSendFilename;
      Inc(i);
      qrHeristo.Next;
    end;

    if mVersandDateiListe.Count > 0 then
    begin
      mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + '<h1>Noreply E-Mail</h1>';
      mEmailPara.Values['Subject'] := 'Prüfbericht -- Intertek Bremen';
      mEmailPara.Values['fuss'] := 'true';

      for I := 0 to mVersandDateiListe.Count-1 do
      begin
        mVersandInfo := TStringlist(mVersandDateiListe.Objects[i]);
        mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + Format('Prüfbericht-Nr: <strong>%s</strong> <br>',[mVersandDateiListe[i]]);
        mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + Format('Heristo - Nr: %s <br>',[mVersandInfo.Values['HeristoNr']]);
        mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + Format('Intertek - PI: %s <br>',[mVersandInfo.Values['PI']]);
        mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + Format('Intertek - LfdNr in PI: %s <br>',[mVersandInfo.Values['LfdNr in PI']]);
        mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + Format('Intertek - Analyse: %s <br>',[mVersandInfo.Values['AnalyseNr']]);
        mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + '<br>';
      end;

      mEmailPara.Values['Body'] := mEmailPara.Values['Body'] + '<br>';
      TEmail.StaticSendeEmailSMTP(mEmailPara);

      for I := 0 to mVersandDateiListe.Count-1 do
      begin
        mVersandInfo := TStringlist(mVersandDateiListe.Objects[i]);
        if not qrHeristo.Locate('ID',ValI(mVersandInfo.Values['ID']),[]) then
          raise ExcHeristo.CreateFmt('THeristoData.DoVersendeAnKunde -> Datensatz mit ID = %s nicht gefunden!',[mVersandInfo.Values['ID']]);
        qrHeristo.Edit;
        qrHeristo['Status'] := GetEnumName(TypeInfo(THeristoStatus),Ord(THeristoStatus.versendet));
        s := ExtractFileName(mSendFilename);
        qrHeristo['VersandDatei'] := s;
        qrHeristo['VersendetAm'] := now;
        qrHeristo.Post;
        DeleteFile(mVersandInfo.Values['Datei']);
      end;

    end;
  finally
    mEmailAdressen.Free;
    mEmailPara.Free;
    for I := 0 to mVersandDateiListe.Count-1 do
    begin
      mVersandDateiListe.Objects[i].Free;
    end;
    mVersandDaten.Free;
    mVersandDateiListe.Free;
    mPara.Free;
  end;
end;

procedure THeristoData.DoVersenden;
begin
  qrTmp.Close;
  try
    qrTmp.SQL.Clear;
    qrTmp.SQL.add('Select KundeNr from Heristo_V');
    qrTmp.SQL.add('where Status = :Status');
    qrTmp.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(THeristoStatus),Ord(THeristoStatus.nicht_versendet));
    qrTmp.SQL.add('group by KundeNr');
    qrTmp.Open;
    while not qrTmp.Eof do
    begin
      DoVersendeAnKunde(qrTmp.FieldByName('KundeNr').AsInteger);
      qrTmp.Next;
    end;
  finally
    qrTmp.Close;
  end;
end;

procedure THeristoData.ErstelleVersandDaten;
var
  I: Integer;
  mAnHeristo : TAnHeristo;
  mVersandDaten : TStringlist;
  mZeilen: TStringlist;
begin
   { DONE : Dateien für Import in Heristo erstellen. }
  mVersandDaten := TStringlist.Create;
  mZeilen := TStringlist.Create;
  try
    for I := 0 to ImportListe.Count-1 do
    begin
      mAnHeristo := TAnHeristo(ImportListe.Objects[i]);
      mAnHeristo.HeristoImpHeader.GetZeilen(mZeilen);
      mVersandDaten.AddStrings(mZeilen);
      mAnHeristo.HeristoImpSatzart2.GetZeilen(mZeilen);
      mVersandDaten.AddStrings(mZeilen);
      // Unversendete Daten löschen
      // Der Prüfbericht ist noch nicht versendet.
      // Das heißt, der Anwender hat vermutlich den Button "PDF erstellen" in prob2.pas geklickt.
      // Vielleicht gab es eine Änderung?
      // Deswegen die entsprechenden nicht abgeschlossenen oder unversendeten Heristo-PB-Daten löschen.
      DB_LoescheHeristo(mAnHeristo,THeristoVorgang.AnHeristo,THeristoStatus.nicht_abgeschlossen);
      DB_LoescheHeristo(mAnHeristo,THeristoVorgang.AnHeristo,THeristoStatus.nicht_versendet);
      // Heristo-PB-Daten mit dem Status "nicht_versendet" neu anlegen.
      DB_NeuHeristo(mVersandDaten, mAnHeristo, THeristoVorgang.AnHeristo);
      mVersandDaten.Clear;
    end; //for
  finally
    mZeilen.Free;
    mVersandDaten.Free;
  end;
end;

procedure THeristoData.HeristoNrChange(Sender: TField);
begin
  Sender.OnChange := nil;
  if Sender.Value <= 0 then
    Sender.Clear;
  Sender.OnChange:= HeristoNrChange;
end;

function THeristoData.LadeHeristo(aPara : TStringlist): Boolean;
begin
  qrHeristo.Close;
  qrHeristo.Sql.Clear;
  qrHeristo.Sql.Add('Select * from Heristo_V');
  qrHeristo.Sql.Add('where 1=1');

  if(Trim(aPara.Values['ID']) <> '')then
  begin
    qrHeristo.Sql.Add('and ID = :ID');
    qrHeristo.Parameters.ParamByName('ID').Value := Trim(aPara.Values['ID']);
  end
  else
  begin
    if(Trim(aPara.Values['HeristoNr']) <> '')then
    begin
      qrHeristo.Sql.Add('and HeristoNr = :HeristoNr');
      qrHeristo.Parameters.ParamByName('HeristoNr').Value := aPara.Values['HeristoNr'];
    end;

    if(Trim(aPara.Values['PI']) <> '')then
    begin
      qrHeristo.Sql.Add('and PI = :PI');
      qrHeristo.Parameters.ParamByName('PI').Value := Trim(aPara.Values['PI']);
    end;

    if(Trim(aPara.Values['AnalyseNr']) <> '')then
    begin
      qrHeristo.Sql.Add('and AnalyseNr = :AnalyseNr');
      qrHeristo.Parameters.ParamByName('AnalyseNr').Value := Trim(aPara.Values['AnalyseNr']);
    end;

    if(Trim(aPara.Values['Kategorie']) <> '')then
    begin
      qrHeristo.Sql.Add('and Kategorie01 = :Kategorie01');
      qrHeristo.Parameters.ParamByName('Kategorie01').Value := Trim(aPara.Values['Kategorie']);
    end;

    if(Trim(aPara.Values['Status']) <> '')then
    begin
      qrHeristo.Sql.Add('and Status = :Status');
      qrHeristo.Parameters.ParamByName('Status').Value := Trim(aPara.Values['Status']);
    end;

    if(Trim(aPara.Values['KundeNr']) <> '')then
    begin
      qrHeristo.Sql.Add('and KundeNr = :KundeNr');
      qrHeristo.Parameters.ParamByName('KundeNr').Value := Trim(aPara.Values['KundeNr']);
    end;
  end;

  qrHeristo.Open;
  result := not qrHeristo.IsEmpty;
end;

class procedure THeristoData.PruefeHeristoParameter(aULfd, aAnalyseNr: Integer; const aParaName: string; aFehlerListe: TStringlist);
var
  mTmpListe: TStringlist;
begin
  mTmpListe := TStringlist.Create;
  try
    THeristoData.PruefeHeristoParameter(aParaName, mTmpListe);
    if(mTmpListe.Count > 0)then
    begin
      mTmpListe.Insert(0,Format('PI-Zeile: %d -- Analyse-Nr. "%d"',[aULfd,aAnalyseNr]));
      aFehlerListe.AddStrings(mTmpListe);
    end;
  finally
    mTmpListe.Free;
  end;
end;

class procedure THeristoData.PruefeHeristoParameter(const aParaName: string; aFehlerListe: TStringlist);
var
  mParaNamenListe : TStringlist;
begin
  mParaNamenListe := TStringlist.Create;
  try
    aFehlerListe.Clear;
    mParaNamenListe.Add(aParaName);
    THeristoData.PruefeParameter(mParaNamenListe, aFehlerListe);
  finally
    mParaNamenListe.Free;
  end;
end;

class function THeristoData.PruefeHeristoParameter(aData: ProbenType; aIndex: Integer = -1): Boolean;
var
  mFehlerListe: TStringlist;
begin
  result := true;
  mFehlerListe := TStringlist.Create;
  try
    THeristoData.PruefeHeristoParameter(aData, mFehlerListe, aIndex);
    if(mFehlerListe.Count > 0)then
    begin
      result := false;
      LadisMessage(mFehlerListe.Text);
    end;
  finally
    mFehlerListe.Free;
  end;
end;

class function THeristoData.PruefeHeristoParameter(aData: ProbenType; aFehlerListe: TStringlist; aIndex: Integer = -1): Boolean;
var
  i, m, mVon, mBis : integer;
  mAnSatz:AnalyseType;
  j: Integer;
  mParaNamenListe,
  mAnalyseFehlerListe: TStringlist;
begin
  result := true;
  mParaNamenListe := TStringlist.Create;
  mAnalyseFehlerListe := TStringlist.Create;
  try
    if aIndex = -1 then
    begin
      mVon := 1;
      mBis := Length(aData.PruefAuftrag);
    end
    else
    begin
      mVon := aIndex;
      mBis := aIndex;
    end;

    for i := mVon to mBis do
    begin
      if aData.PruefAuftrag[i].Art > 0 then
      begin

        mParaNamenListe.Clear;
        GetAnalyseart(aData.PruefAuftrag[i].Art,mAnSatz);
        m := Min(mAnSatz.AnzahlWerte,Length(mAnSatz.Teil));
        for j := 1 to m do
        begin
          if Trim(Trim(Strip(mAnSatz.Teil[j].BezeichnungD))) <> '' then
          begin
            mParaNamenListe.Add(Trim(Strip(mAnSatz.Teil[j].BezeichnungD)));
          end;
        end;

        if mParaNamenListe.Count > 0 then
        begin
          THeristoData.PruefeParameter(mParaNamenListe, mAnalyseFehlerListe);
          if mAnalyseFehlerListe.Count > 0 then
          begin
            mAnalyseFehlerListe.Insert(0,Format('Analyse-Nr. "%d"',[mAnSatz.Nummer]));
            aFehlerListe.AddStrings(mAnalyseFehlerListe);
            aFehlerListe.Add('');
            mAnalyseFehlerListe.Clear;
          end;
        end;

      end;
    end;

    if(aFehlerListe.Count > 0)then
    begin
      result := false;
    end;
  finally
    mAnalyseFehlerListe.Free;
    mParaNamenListe.Free;
  end;
end;

class procedure THeristoData.PruefeParameter(aParaNamenListe, aFehlerListe: TStringlist);
var
  mHeristoData : THeristoData;
begin
  mHeristoData := THeristoData.Create(nil);
  try
    mHeristoData.DoPruefeParameter(aParaNamenListe, aFehlerListe);
  finally
    mHeristoData.Free;
  end;
end;

procedure THeristoData.qrHeristoNewRecord(DataSet: TDataSet);
begin
  DataSet['AngelegtVon'] := Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname));
end;

class procedure THeristoData.Versenden;
var
 mHeristoData : THeristoData;
begin
  mHeristoData := THeristoData.Create(nil);
  try
    mHeristoData.DoVersenden();
  finally
    mHeristoData.Free;
  end;
end;



end.






































































