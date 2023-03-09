// Erstellt am 06.03.2019 von Michael Schumacher


unit dFTP;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent,
   IdFtpList, StrUtils, IdFTPCommon, Inifiles,
  IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase, IdFTP, Data.DB,
  Data.Win.ADODB;

type
  TFTP_Data = class;
  TFTP_ExecuteExternalVersandProc = procedure(aData : TObject; aFTP_Data : TFTP_Data) of object;
  TFTP_Data = class(TDataModule)
    IdFTP1: TIdFTP;
    DB: TADOConnection;
    qrFTP_VersandDtl: TADOQuery;
    qrFTP_Versand: TADOQuery;
    qrArbeit01: TADOQuery;
    qrLegi: TADOQuery;
    qrDel: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  public
    type
      TStatus = (nicht_versendet, versendet, fehler);
      TKategorie = ( Pruefbericht );
  private
    { Private-Deklarationen }
    type
      ELadisFTP = class(Exception)end;

      TVersandInfo = class
      public
        fOk : Boolean;
        fInfo : string;
      end;

      TKunde = class
      public
        fKunde : integer;
        fEmailAdressen : TStringlist;
        fDateiListe : TStringlist;
        constructor Create;reintroduce;
        destructor Destroy;override;
        procedure AddInfo(const aDatei, aInfo : string; aOk : Boolean);
        procedure SendeEmails(aIni : TInifile);
      end;
    var
      fKundenListe : TStringlist;
      fIni : TInifile;
    procedure FTP_HochladenPrim(aKategorie : TKategorie);
    procedure AddInfo(aKundeNr : Integer; const aDatei, aInfo : string; aOk : Boolean; aEmailAdressen : TStrings);
    procedure ClearKundenList();
    procedure SendeEmails();
    procedure PrepVersandQuery(aPara : TStringlist);
  public
    { Public-Deklarationen }
    procedure FTP_Hochladen(aKategorie : TKategorie);
    class function PruefenEx(const aNummer, aVersion : string; aKategorie : TKategorie; aResult : TStringlist):Boolean;
    function Pruefen(const aNummer, aVersion : string; aKategorie : TKategorie; aResult : TStringlist):Boolean;
    procedure InVersandListe(aKundeNr : integer; const aName : string; aKategorie : TKategorie; aDaten, aNummern, aResult : TStringlist);
    class procedure InVersandListeEx(aKundeNr : integer; const aName : string; aKategorie : TKategorie; aDaten, aNummern, aResult : TStringlist);
    class procedure Execute;
    procedure DoExecuteExternalVersandProc(aPB_Liste : TStringlist; aStatus : TStatus; aKategorie : TKategorie; aProc : TFTP_ExecuteExternalVersandProc);
    class procedure ExecuteExternalVersandProc(aPB_Liste : TStringlist; aStatus : TStatus; aKategorie : TKategorie; aProc : TFTP_ExecuteExternalVersandProc);
    procedure DoLoescheVersand(aID : Integer);
    class procedure LoescheVersand(aID : Integer);
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Sonstig, Auswert, System.IOUtils, Funktion, Calls, TypInfo, uEmail, Math;

procedure TFTP_Data.DataModuleCreate(Sender: TObject);
var
  mFilePath : string;
begin
  fKundenListe := TStringlist.Create;
  mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
  if not (FileExists(mFilePath))then
    Trace(Format('Ini-Datei "%s" nicht gefunden',[mFilePath]))
  else
    fIni := TIniFile.Create(mFilePath);
end;

procedure TFTP_Data.DataModuleDestroy(Sender: TObject);
begin
  ClearKundenList();
  fKundenListe.Free;
  if Assigned(fIni) then
    fIni.Free;
end;

procedure TFTP_Data.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;

procedure TFTP_Data.InVersandListe(aKundeNr : integer; const aName : string; aKategorie : TKategorie; aDaten, aNummern, aResult : TStringlist);
var
  mID : integer;
  I: Integer;
  mAnalyse : TStringlist;
begin
  if aKundeNr <= 0 then
  begin
    LadisMessage('TFTP_Data.InVersandListe -> Kunden-Nr. ist ' + IntToStr(aKundeNr));
    exit;
  end;

  aResult.Clear;
  if not DB.Connected then
    DB.Connected := true;

  DB.BeginTrans;
  try
    qrArbeit01.Close;
    qrArbeit01.Sql.Clear;
    qrArbeit01.Parameters.Clear;
    qrArbeit01.Sql.Add('INSERT INTO FTP_Versand');
    qrArbeit01.Sql.Add('( ');
    qrArbeit01.Sql.Add(' AngelegtVon');
    qrArbeit01.Sql.Add(',Kategorie_01');
    qrArbeit01.Sql.Add(',Name');
    qrArbeit01.Sql.Add(',Daten');
    qrArbeit01.Sql.Add(',KundeNr');
    qrArbeit01.Sql.Add(',Status');
    qrArbeit01.Sql.Add(' )');
    qrArbeit01.Sql.Add('VALUES');
    qrArbeit01.Sql.Add('( ');
    qrArbeit01.Sql.Add('  :AngelegtVon');
    qrArbeit01.Sql.Add(' ,:Kategorie_01');
    qrArbeit01.Sql.Add(' ,:Name');
    qrArbeit01.Sql.Add(' ,:Daten');
    qrArbeit01.Sql.Add(' ,:KundeNr');
    qrArbeit01.Sql.Add(' ,:Status');
    qrArbeit01.Sql.Add(' )');
    qrArbeit01.Sql.Add(' SELECT SCOPE_IDENTITY() as ID;');

    qrArbeit01.Parameters.ParamByName('AngelegtVon').Value := Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname));
    qrArbeit01.Parameters.ParamByName('Kategorie_01').Value := GetEnumName(TypeInfo(TKategorie),Ord(TKategorie.Pruefbericht));
    qrArbeit01.Parameters.ParamByName('Name').Value := aName;
    qrArbeit01.Parameters.ParamByName('Daten').Value := aDaten.Text;
    qrArbeit01.Parameters.ParamByName('KundeNr').Value :=  aKundeNr;
    qrArbeit01.Parameters.ParamByName('Status').Value :=  GetEnumName(TypeInfo(TStatus),Ord(TStatus.nicht_versendet));
    qrArbeit01.Open;
    mID := qrArbeit01.FieldByName('ID').AsInteger;

    qrArbeit01.Close;
    qrArbeit01.Sql.Clear;
    qrArbeit01.Parameters.Clear;
    qrArbeit01.Sql.Add('INSERT INTO FTP_Versand_Dtl');
    qrArbeit01.Sql.Add('( ');
    qrArbeit01.Sql.Add(' AngelegtVon');
    qrArbeit01.Sql.Add(' ,AnalyseNr');
    qrArbeit01.Sql.Add(' ,AnalyseText');
    qrArbeit01.Sql.Add(',Nummer');
    qrArbeit01.Sql.Add(',Version');
    qrArbeit01.Sql.Add(',FK_FTP_Versand');
    qrArbeit01.Sql.Add(' )');
    qrArbeit01.Sql.Add('VALUES');
    qrArbeit01.Sql.Add('( ');
    qrArbeit01.Sql.Add('  :AngelegtVon');
    qrArbeit01.Sql.Add(' ,:AnalyseNr');
    qrArbeit01.Sql.Add(' ,:AnalyseText');
    qrArbeit01.Sql.Add(' ,:Nummer');
    qrArbeit01.Sql.Add(' ,:Version');
    qrArbeit01.Sql.Add(' ,:FK_FTP_Versand');
    qrArbeit01.Sql.Add(' )');

    for I := 0 to aNummern.Count-1 do
    begin
      qrArbeit01.Parameters.ParamByName('AngelegtVon').Value := Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname));
      qrArbeit01.Parameters.ParamByName('Nummer').Value :=  aNummern[i];
      mAnalyse := TStringlist(aNummern.Objects[i]);
      qrArbeit01.Parameters.ParamByName('AnalyseNr').Value :=  mAnalyse.Values['AnalyseNr'];
      qrArbeit01.Parameters.ParamByName('AnalyseText').Value :=  mAnalyse.Values['AnalyseText'];
      qrArbeit01.Parameters.ParamByName('Version').Value :=  mAnalyse.Values['KorrNr'];
      qrArbeit01.Parameters.ParamByName('FK_FTP_Versand').Value := mID;
      qrArbeit01.ExecSQL;
    end;
    DB.CommitTrans;
  except
    on E : Exception do
    begin
      DB.RollbackTrans;
      LadisMessage('TFTP_Data.InVersandListe -> ' + E.Message);
    end;
  end;
end;

class procedure TFTP_Data.InVersandListeEx(aKundeNr : integer; const aName : string; aKategorie : TKategorie; aDaten, aNummern, aResult : TStringlist);
var
  mFTP_Data : TFTP_Data;
begin
  mFTP_Data := TFTP_Data.Create(nil);
  try
    mFTP_Data.InVersandListe(aKundeNr, aName, aKategorie, aDaten, aNummern, aResult);
  finally
    mFTP_Data.Free;
  end;
end;

class procedure TFTP_Data.LoescheVersand(aID : Integer);
var
  mFTP_Data : TFTP_Data;
begin
  mFTP_Data := TFTP_Data.Create(nil);
  try
    mFTP_Data.DoLoescheVersand(aID);
  finally
    mFTP_Data.Free;
  end;
end;

class procedure TFTP_Data.Execute;
var
  mFTP_Data : TFTP_Data;
begin
  mFTP_Data := TFTP_Data.Create(nil);
  try
    mFTP_Data.FTP_Hochladen(TKategorie.Pruefbericht);
  finally
    mFTP_Data.Free;
  end;
end;

class procedure TFTP_Data.ExecuteExternalVersandProc(aPB_Liste : TStringlist; aStatus: TStatus;
  aKategorie: TKategorie; aProc: TFTP_ExecuteExternalVersandProc);
var
  mFTP_Data : TFTP_Data;
begin
  mFTP_Data := TFTP_Data.Create(nil);
  try
    mFTP_Data.DoExecuteExternalVersandProc(aPB_Liste, aStatus,aKategorie,aProc);
  finally
    mFTP_Data.Free;
  end;
end;

procedure TFTP_Data.DoExecuteExternalVersandProc(aPB_Liste : TStringlist; aStatus : TStatus; aKategorie : TKategorie; aProc: TFTP_ExecuteExternalVersandProc);
var
  mSqlPara : TStringlist;
begin
  if not Assigned(aProc) then
  begin
    LadisMessage('TFTP_Data.ExecuteExternalVersandFunc -> aProc ist zugewiesen!');
    exit;
  end;

  mSqlPara := TStringlist.Create;
  try
    mSqlPara.Values['Status'] := GetEnumName(TypeInfo(TStatus),Ord(aStatus));
    mSqlPara.Values['Kategorie_01'] := GetEnumName(TypeInfo(TKategorie),Ord(aKategorie));
    PrepVersandQuery(mSqlPara);
    qrFTP_Versand.Open;
    while not qrFTP_Versand.eof do
    begin
      aProc(aPB_Liste, self);
      qrFTP_Versand.Next;
    end;
    qrFTP_Versand.Close;
  finally
    mSqlPara.Free;
  end;
end;

procedure TFTP_Data.DoLoescheVersand(aID : Integer);
begin
  qrDel.Parameters.ParamByName('ID').Value := aID;
  qrDel.ExecSQL;
end;

Procedure TFTP_Data.FTP_Hochladen(aKategorie : TKategorie);
var
  mSearchResult: TSearchRec;
begin
  Trace('FTP PB-Upload gestartet');
  FTP_HochladenPrim(aKategorie);
  Trace('FTP beendet');
end;

procedure TFTP_Data.FTP_HochladenPrim(aKategorie : TKategorie);//; aSearchResult: TSearchRec);
var
  mSendFilename : string;
  mDaten : TStringlist;
  mInfo : TStringlist;
  mEmailPara : TStringlist;
  mEmailAdressen : TStringlist;
  mSqlPara : TStringlist;
  mHost,
  mUsername,
  mPassword : string;
  mOk : Boolean;
  mMaxVersuche,
  mWarteMinuten,
  mTransferVersuche : integer;
begin
  mInfo := TStringlist.Create;
  mDaten := TStringlist.Create;
  mEmailAdressen := TStringlist.Create;
  mEmailPara := TStringlist.Create;
  mSqlPara := TStringlist.Create;
  try
    // Wie oft der Versand versucht werden soll
    // Kann in Ini-Datei geändert werden
    mMaxVersuche := 3;
    //Wieviel Minuten zwischen den Versuchen gewartet werden soll
    // Kann in Ini-Datei geändert werden
    mWarteMinuten := 5;
    if Assigned(fIni) then
    begin
      // Falls in der Ini nichts zu finden ist, oder der Wert kleiner 1 ist,
      // mMaxVersuche auf eins setzen.
      mMaxVersuche := Math.Max(fIni.ReadInteger('FTP-PB-Versand','MaxVersuche',mMaxVersuche),1);
      // Falls in der Ini nichts zu finden ist, oder der Wert kleiner 0 ist,
      // mWarteMinuten auf 0 setzen.
      mWarteMinuten := Math.Max(fIni.ReadInteger('FTP-PB-Versand','Warte-Minuten',mWarteMinuten),0);
    end;

    ClearKundenList();
    mSqlPara.Values['Status'] := GetEnumName(TypeInfo(TStatus),Ord(TStatus.nicht_versendet));
    mSqlPara.Values['Kategorie_01'] := GetEnumName(TypeInfo(TKategorie),Ord(aKategorie));
    mSqlPara.Values['order'] := 'KundeNr';
    PrepVersandQuery(mSqlPara);
//    qrFTP_Versand.Close;
//    qrFTP_Versand.Sql.Clear;
//    qrFTP_Versand.Parameters.Clear;
//    qrFTP_Versand.Sql.Add('select ID ' +
//                          ',Daten ' +
//                          ',KundeNr ' +
//                          ',Name ' +
//                          ',Status ' +
//                          ',VersendetAm ' +
//                          'FROM FTP_Versand ' +
//                          'where Status = :Status ' +
//                          'and Kategorie_01 = :Kategorie_01 ' +
//                          'order by KundeNr');
//
//    qrFTP_Versand.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TStatus),Ord(TStatus.nicht_versendet));
//    qrFTP_Versand.Parameters.ParamByName('Kategorie_01').Value := GetEnumName(TypeInfo(TKategorie),Ord(aKategorie));
    mTransferVersuche := 1;
    // Der Transfervorgang wird in zwei Schleifen abgewickelt.
    // Die äußere ist eine Repeat-Schleife, die höchstens "cMaxVersuche"-mal durchlaufen wird.
    // Die innere ist eine While-Schleife, die über eine Query mit den zu übertragenden Daten iteriert.
    // Die Query lädt alle Daten mit dem Status "nicht_versendet".
    // Wenn der Transfer geklappt hat, wird der Status des entsprechenden Datensatzes
    // auf "versendet" gesetzt und in die DB geschrieben.
    // Falls ein Fehler beim FTP-Login oder beim Transfer auftritt, wird mOk auf false gesetzt
    // und mTransferVersuche um eins hochgezählt.
    // Dann wird weiter versucht alle anderen Datensätze der Query zu senden.
    // Wenn die Query durchlaufen ist, wird geprüft, ob mOk auf false steht
    // und mTransferVersuche <= cMaxVersuche ist.
    // Sollte beides zutreffen, wird die Repeat-Schleife wiederholt.
    repeat
      // Zunächst davon ausgehen, dass alles klappt.
      mOk := true;
      // Query muss innerhalb der Repeat-Schleife bei jedem Durchlauf neu geöffnet werden,
      // damit nur die Daten geladen werden, die den Status "nicht_versendet" haben.
      qrFTP_Versand.Close;
      qrFTP_Versand.Open;
      while not qrFTP_Versand.eof do
      begin
        DB.BeginTrans;
        try
          mDaten.Clear;
          // Daten aus Datensatz in Stringlist kopieren.
          mDaten.Text := qrFTP_Versand.FieldByName('Daten').AsString;
          // Temporären Dateinamen für den Versand erstellen.
          mSendFilename := IncludeTrailingPathDelimiter(NormDirVz);
          mSendFilename := mSendFilename +
                           IncludeTrailingPathDelimiter(AusWert.cFTP_TransferOrdner) +
                           qrFTP_Versand.FieldByName('Name').AsString;
          // Daten in Versand-Datei speichern
          mDaten.SaveToFile(mSendFilename);
          try
            // FTP-Zugangsdaten zum Ziel-Server laden.
            // Ist qrLegi geschlossen
            // oder ist die Kunden-Nr der Zugangs-Daten ungleich der Kunden-Nr aus den Versand-Daten?
            if not qrLegi.Active
            or (qrLegi.Parameters.ParamByName('KundeNr').value <> qrFTP_Versand.FieldByName('KundeNr').AsInteger) then
            begin
              // Entweder ist qrLegi geschlossen oder
              // die Kunden-Nr der Zugangs-Daten ist ungleich der Kunden-Nr aus den Versand-Daten
              // Auf jeden Falls schliessen
              qrLegi.Close;
              qrLegi.Parameters.ParamByName('KundeNr').value := qrFTP_Versand.FieldByName('KundeNr').AsInteger;
              qrLegi.Open;
              mHost := Trim(qrLegi.FieldByName('Host').AsString);
              mUsername := Trim(qrLegi.FieldByName('Username').AsString);
              mPassword := Trim(qrLegi.FieldByName('Password').AsString);
              mEmailPara.Clear;
              mEmailPara.Values[TEmail.cParaKundeNummer] := qrFTP_Versand.FieldByName('KundeNr').AsString;
              mEmailPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.FTP_VersandAnkunde];
              TEmail.LadeEmailAdressen(mEmailPara,mEmailAdressen);
            end;

            // Haben sich die Zugangsdaten geändert oder ist die FTP-Connection geschlossen?
            if(IdFTP1.Host <> mHost)
            or(IdFTP1.Username <> mUsername)
            or(IdFTP1.Password <> mPassword)
            or not IdFTP1.Connected then
            begin
               // Die Zugangsdaten habe sich geändert oder die FTP-Connection ist geschlossen.
               // Auf jeden Fall die FTP-Connection schliessen.
              IdFtp1.Disconnect;
              try
                IdFTP1.Host := mHost;
                IdFtp1.Username := mUsername;
                IdFtp1.Password := mPassword;
                IdFtp1.Connect;
                IdFtp1.Login;
              except
                // Login hat nicht geklappt.
                on E : Exception do
                begin
                  mInfo.Clear;
                  mInfo.Add('Anmeldung an FTP-Server fehlgeschlagen!');
                  mInfo.Add('Kunde-Nr: '+ Trim(qrLegi.FieldByName('KundeNr').AsString));
                  mInfo.Add('Host: '+ mHost);
                  mInfo.Add('Username: ' +  mUsername);
                  mInfo.Add('Password: ' + mPassword);
                  mInfo.Add(E.Message);
                  Trace(mInfo.Text);
                  // Eigene Exception werfen, die weiter unten ausgewertet wird.
                  raise ELadisFTP.Create(E.Message);
                end;
              end;
            end;

            IdFTP1.TransferType := ftASCII;
            Trace('FTP Done...(IdFTP1.TransferType)');

            IdFtp1.ChangeDir('/');                                  //Ins ROOT- Verzeichnis wechseln
            Trace('FTP Done...(IdFtp1.ChangeDir /)');

            IdFtp1.ChangeDir(Trim(qrLegi.FieldByName('ZielOrdner').AsString));
            Trace('FTP Done...(IdFtp1.ChangeDir ('+Trim(qrLegi.FieldByName('ZielOrdner').AsString)+')');

            Trace(Format('FTP IdFtp1.Put %d Versuch (%s ,%s) ',[mTransferVersuche, mSendFilename,ExtractFileName(mSendFilename)]));
            try
              IdFTP1.Put(mSendFilename, ExtractFileName(mSendFilename));      //Datei hochladen
            except
              // Transfer hat nicht geklappt.
              on E : Exception do
              begin
                // Eigene Exception werfen, die weiter unten ausgewertet wird.
                if mTransferVersuche > mMaxVersuche then
                  raise ELadisFTP.CreateFmt('FTP-Transer nach %d Versuchen abgebrochen. (%s ,%s) ' + E.Message,[mMaxVersuche, mSendFilename,ExtractFileName(mSendFilename)])
                else
                  raise ELadisFTP.CreateFmt('FTP-Transer-Versuch %d von %d hat nicht geklappt.(%s ,%s) ' + E.Message,[mTransferVersuche, mMaxVersuche, mSendFilename,ExtractFileName(mSendFilename)]);
              end;
            end;
            AddInfo(qrFTP_Versand.FieldByName('KundeNr').AsInteger,ExtractFileName(mSendFilename),'Versendet',true,mEmailAdressen);

            qrFTP_Versand.Edit;
            qrFTP_Versand['Status'] := GetEnumName(TypeInfo(TStatus),Ord(TStatus.versendet));
            qrFTP_Versand['VersendetAm'] := now;
            qrFTP_Versand.Post;
            Trace('FTP Done...(IdFTP1.Put)');
            DB.CommitTrans;
          finally
            DeleteFile(mSendFilename);
          end;
        except
          // Liegt ein Login-Fehler zum FTP-Server oder ein Transfer-Fehler vor?
          on E : ELadisFTP do
          begin
            DB.RollbackTrans;
            // Es liegt ein Login-Fehler zum FTP-Server oder ein Transfer-Fehler vor.
            // mOk auf false setzen. (Wird weiter unten abgefragt.)
            mOk := false;
            AddInfo(qrFTP_Versand.FieldByName('KundeNr').AsInteger,ExtractFileName(mSendFilename),'Versendet',false,mEmailAdressen);
            Trace('TFTP_Data.FTP_HochladenPrim -> ' + E.Message);
          end;

          // Es liegt KEIN Login-Fehler zum FTP-Server und auch KEIN Transfer-Fehler vor.
          // Es handelt sich vermutlich um einen Programmfehler.
          // Daher wird sofort abgebrochen, denn sehr wahrscheinlich wird diese
          // Exception beim nächsten Versuch wieder auftreten.
          on E : Exception do
          begin
            DB.RollbackTrans;
            Trace('TFTP_Data.FTP_HochladenPrim -> ' + E.Message);
            Exit;
          end;
        end;
        qrFTP_Versand.Next;
      end;//while

      if not mOk then
      begin
        // Irgendwas hat nicht funktioniert. (Siehe Trace)
        // Transferzähler erhöhen.
        Inc(mTransferVersuche);
        // Ist die maximale Versuchanzahl überschritten?
        if mTransferVersuche > mMaxVersuche then
          // Die maximale Versuchanzahl ist überschritten.
          // Repeat-Schleife verlassen.
          break;
        // Die maximale Versuchanzahl ist noch nicht überschritten.
        // x Minuten warten
        Sleep(1000 * 60 * mWarteMinuten);
      end;
    until mOk;
    // Email an Kunden senden
    SendeEmails();
  finally
    mSqlPara.Free;
    mEmailPara.Free;
    mEmailAdressen.Free;
    mDaten.Free;
    mInfo.Free;
    qrFTP_Versand.Close;
    qrLegi.Close;
  end;
end;

procedure TFTP_Data.AddInfo(aKundeNr : Integer; const aDatei, aInfo : string; aOk : Boolean; aEmailAdressen : TStrings);
var
  mIndex : integer;
  mKunde : TFTP_Data.TKunde;
begin
  mIndex := fKundenListe.IndexOf(IntToStr(aKundeNr));
  if mIndex > -1 then
    mKunde := TFTP_Data.TKunde(fKundenListe.Objects[mIndex])
  else
  begin
    mKunde := TFTP_Data.TKunde.Create;
    mKunde.fKunde := aKundeNr;
    mKunde.fEmailAdressen.Assign(aEmailAdressen);
    fKundenListe.AddObject(IntToStr(aKundeNr),mKunde);
  end;

  mKunde.AddInfo(aDatei,aInfo,aOk);
end;

procedure TFTP_Data.ClearKundenList();
var
  I: Integer;
begin
  for I := 0 to fKundenListe.Count-1 do
  begin
    if Assigned(fKundenListe.Objects[i]) then
      fKundenListe.Objects[i].Free;
  end;
  fKundenListe.Clear;
end;


procedure TFTP_Data.PrepVersandQuery(aPara : TStringlist);
begin
// aStatus : TStatus; aKategorie : TKategorie
  qrFTP_Versand.Close;
  qrFTP_Versand.Sql.Clear;
  qrFTP_Versand.Parameters.Clear;
  qrFTP_Versand.Sql.Add('select ID ' +
                        ',Daten ' +
                        ',KundeNr ' +
                        ',Name ' +
                        ',Status ' +
                        ',VersendetAm ' +
                        'FROM FTP_Versand ' +
                        'where 1=1');

  if Trim(aPara.Values['Status']) <> '' then
  begin
    qrFTP_Versand.Sql.Add('and Status = :Status');
    qrFTP_Versand.Parameters.ParamByName('Status').Value := Trim(aPara.Values['Status']);
  end;

  if Trim(aPara.Values['Kategorie_01']) <> '' then
  begin
    qrFTP_Versand.Sql.Add('and Kategorie_01 = :Kategorie_01');
    qrFTP_Versand.Parameters.ParamByName('Kategorie_01').Value := Trim(aPara.Values['Kategorie_01']);
  end;

  if Trim(aPara.Values['KundeNr']) <> '' then
  begin
    qrFTP_Versand.Sql.Add('and KundeNr = :KundeNr');
    qrFTP_Versand.Parameters.ParamByName('KundeNr').Value := Trim(aPara.Values['KundeNr']);
  end;

  if Trim(aPara.Values['order']) <> '' then
    qrFTP_Versand.Sql.Add('order by ' + aPara.Values['order']);
end;

function TFTP_Data.Pruefen(const aNummer, aVersion : string; aKategorie : TKategorie; aResult : TStringlist):Boolean;
begin
  aResult.Clear;
  qrArbeit01.Close;
  qrArbeit01.Sql.Clear;
  qrArbeit01.Parameters.Clear;
  qrArbeit01.Sql.Add('select v.ID,');
  qrArbeit01.Sql.Add('v.KundeNr,');
  qrArbeit01.Sql.Add('v.Name,');
  qrArbeit01.Sql.Add('v.VersendetAm,');
  qrArbeit01.Sql.Add('d.Nummer,');
  qrArbeit01.Sql.Add('d.Version,');
  qrArbeit01.Sql.Add('d.AnalyseNr,');
  qrArbeit01.Sql.Add('d.AnalyseText');
  qrArbeit01.Sql.Add('from FTP_Versand v');
  qrArbeit01.Sql.Add('join FTP_Versand_Dtl d on d.FK_FTP_Versand = v.id');
  qrArbeit01.Sql.Add('where d.Nummer = :Nummer');
  qrArbeit01.Sql.Add('and d.Version = :Version');
  qrArbeit01.Sql.Add('and v.Kategorie_01 = :Kategorie_01');

  qrArbeit01.Parameters.ParamByName('Nummer').Value := aNummer;
  qrArbeit01.Parameters.ParamByName('Version').Value := aVersion;
  qrArbeit01.Parameters.ParamByName('Kategorie_01').Value := GetEnumName(TypeInfo(TKategorie),Ord(aKategorie));
  qrArbeit01.Open;
  result := qrArbeit01.IsEmpty;
  while not qrArbeit01.Eof do
  begin
    aResult.Add(qrArbeit01.FieldByName('Nummer').AsString);
    qrArbeit01.Next;
  end;
  qrArbeit01.Close;
end;

class function TFTP_Data.PruefenEx(const aNummer, aVersion : string; aKategorie : TKategorie; aResult : TStringlist):Boolean;
var
  mFTP_Data : TFTP_Data;
begin
  mFTP_Data := TFTP_Data.Create(nil);
  try
    result := mFTP_Data.Pruefen(aNummer, aVersion,aKategorie,aResult);
  finally
    mFTP_Data.Free;
  end;
end;

procedure TFTP_Data.SendeEmails();
var
  I: Integer;
begin
  for I := 0 to fKundenListe.Count-1 do
  begin
    TKunde(fKundenListe.Objects[i]).SendeEmails(fIni);
  end;
end;

constructor TFTP_Data.TKunde.Create;
begin
  inherited Create;
  fDateiListe := TStringlist.Create;
  fEmailAdressen := TStringlist.Create;
end;

destructor TFTP_Data.TKunde.Destroy;
var
  I: Integer;
begin
  for I := 0 to fDateiListe.Count-1 do
  begin
    if Assigned(fDateiListe.Objects[i]) then
      fDateiListe.Objects[i].Free;
  end;
  fDateiListe.Free;
  fEmailAdressen.Free;
end;

procedure TFTP_Data.TKunde.SendeEmails;
var
  I, mTmpIndex : Integer;
  mMail: TStringList;
  mBody : TStringList;
  mInfo : TFTP_Data.TVersandInfo;
  mFehlerDateien : TStringlist;
  mOkDateien : TStringlist;
  s,mFilePath : string;
begin
  if (fEmailAdressen.Count = 0)or(fDateiListe.Count = 0) then
    exit;

  mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
  if not (FileExists(mFilePath))then
  begin
    Trace(Format('Ini-Datei "%s" nicht gefunden',[mFilePath]));
    Exit;
  end;

  mMail := TStringList.Create;
  mBody := TStringList.Create;
  mFehlerDateien := TStringlist.Create;
  mOkDateien := TStringlist.Create;
  try
    { DONE : Welche Versender-Email-Adresse soll verwendet werden? }
    if Assigned(aIni) then
    begin
      s := Trim(aIni.ReadString('FTP-PB-Versand','Versender-Email-Adresse',''));
      if s <> '' then
        mMail.Values['From'] := s;
    end;

    for I := 0 to fEmailAdressen.Count-1 do
    begin
      mMail.Values[Format('to%.2d',[i+1])] := fEmailAdressen[i];
    end;

    // Alle Dateien, die ohne Probleme gesendet werden konnten,
    // in Liste aufnehmen.
    for I := 0 to fDateiListe.Count-1 do
    begin
      mInfo := TFTP_Data.TVersandInfo(fDateiListe.Objects[i]);
      // Problem?
      if(mInfo.fOk)then
        // Kein Problem!
        // Nur Index in Liste aufnehmen
        mOkDateien.Add(IntToStr(i));
    end;

    // Alle Dateien, die Probleme bereitet haben, in Liste aufnehmen.
    for I := 0 to fDateiListe.Count-1 do
    begin
      mInfo := TFTP_Data.TVersandInfo(fDateiListe.Objects[i]);
      // Problem?
      if(not mInfo.fOk)then
        // Problem!
        // Nur Index in Liste aufnehmen
        mFehlerDateien.Add(IntToStr(i));
    end;

    // Alle Dateien ohne Probleme
    if(mOkDateien.Count > 0)then
    begin
      mBody.Add('<br><br>');
      mBody.Add('<h1>Noreply E-Mail</h1>');
      mBody.Add('<br><br>');
      mBody.Add('The following files have been sent to you.<br><br>');
      for I := 0 to mOkDateien.Count-1 do
      begin
        // Die Liste "mOkDateien" hat nur die Indizes
        mTmpIndex := StrToInt(mOkDateien[i]);
        mInfo := TFTP_Data.TVersandInfo(fDateiListe.Objects[mTmpIndex]);
        mBody.Add(Format('%s <br>',[fDateiListe[mTmpIndex]]));
      end;
    end;

    // Alle Problem-Dateien
    if(mFehlerDateien.Count > 0)then
    begin
      mBody.Add('<br><br>');
      mBody.Add('The following errors occurred.<br><br>');
      for I := 0 to mFehlerDateien.Count-1 do
      begin
        // Die Liste "mFehlerDateien" hat nur die Indizes
        mTmpIndex := StrToInt(mFehlerDateien[i]);
        mInfo := TFTP_Data.TVersandInfo(fDateiListe.Objects[mTmpIndex]);
        mBody.Add(Format('%s --- %s <br>',[fDateiListe[mTmpIndex], mInfo.fInfo]));
      end;
    end;
    mBody.Add('<br><br>');
    mMail.Values['Body'] := mBody.Text;
    mMail.Values['fuss'] := 'true';
    TEmail.StaticSendeEmailSMTP(mMail);
  finally
    mFehlerDateien.Free;
    mOkDateien.Free;
    mBody.Free;
    mMail.Free;
  end;
end;

procedure TFTP_Data.TKunde.AddInfo(const aDatei, aInfo : string; aOk : Boolean);
var
  mVersandInfo : TFTP_Data.TVersandInfo;
begin
  mVersandInfo := TFTP_Data.TVersandInfo.Create;
  mVersandInfo.fOk := aOk;
  mVersandInfo.fInfo := aInfo;
  fDateiListe.AddObject(aDatei,mVersandInfo);
end;

end.
