unit uEMail;
// 21.08.2025
// SMTP-IP von 172.31.100.8 zu 10.135.26.8
interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent,Forms,
  IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase, IdMessageClient,
  IdSMTPBase, IdSMTP, IdMessage, IdAttachment,IdAttachmentFile,IdEMailAddress,
  IdText,Controls,Data.DB, Data.Win.ADODB, TypInfo, dDb, Typen;

type
  EKeineEmailAdresseVorhanden = class(Exception)
  end;


  TEmail = class(TDataModule)
      exInsert: TADOQuery;
      IdMessage1: TIdMessage;
      IdSMTP1: TIdSMTP;
      prcD_EmailAdresse: TADOStoredProc;
      prcIU_EmailAdresse: TADOStoredProc;
      qrEmail: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    const
      cEmailRegex = '^((?>[a-zA-Z\d!#$%&''*+\-/=?^_`{|}~]+\x20*|"((?=[\x01-\x7f])' +'[^"\\]|\\[\x01-\x7f])*"\x20*)*(?<angle><))?((?!\.)' +'(?>\.?[a-zA-Z\d!#$%&''*+\-/=?^_`{|}~]+)+|"((?=[\x01-\x7f])' +'[^"\\]|\\[\x01-\x7f])*")@(((?!-)[a-zA-Z\d\-]+(?<!-)\.)+[a-zA-Z]' +'{2,}|\[(((?(?<!\[)\.)(25[0-5]|2[0-4]\d|[01]?\d?\d))' +'{4}|[a-zA-Z\d\-]*[a-zA-Z\d]:((?=[\x01-\x7f])[^\\\[\]]|\\' +'[\x01-\x7f])+)\])(?(angle)>)$';
    var
      fShowSMTP_Error: Boolean;
    procedure AfterOpen(aDataset: TDataset);
    procedure AktivGetText(Sender: TField; var Text: String;DisplayText: Boolean);
  public
    type
      TEmailStatus = (Aktiv, Inaktiv, Alle);
      TEmailTyp = (
                VersandAnKunde,
                VersandIntern, // Kennzeichnet die Email-Adresse des zuständigen Intertek-Mitarbeiters,
                               // der bei Fehlern z.B. im CSV-Import von CSM Daten zu informieren ist.
                FTP_VersandAnkunde, // Für die Info einem Kunden-EmailAdressen, die nach einem FTP-Versand an ihm gesendet wird.
                KundePB, // Kennzeichnet die Email-Adressen, die für den Versand der PB-Daten im Heristo-Format verwendet werden.
                AnHeristoKunde, // Kennzeichnet die Email-Adressen, die für den Versand der PB-Daten im SAP-Heristo-Format verwendet werden.
                ParaCheckFehler, // Kennzeichnet die Email-Adresse, die bei Fehlern beim Prüfen von Parametern aufgetreten sind.
                                 // Z.B. bei der Excel-Schnittstelle "Apisol-Nevis"
                Prognose,  // Kennzeichnet die Email-Adresse, die bei Fehlern bei der Prognose aufgetreten sind.
                          // Sollte nur intern versendet werden!
                ImportVonGLIMS, // Kennzeichnet die Email-Adresse, die bei Fehlern aus dem Import von GLIMS-Daten aufgetreten sind.
                                // Sollte nur intern versendet werden!
                Bruker, // Kennzeichnet die Email-Adresse, die bei Fehlern im Zusammenhang mir den Bruker-PDF-Dateien aufgetreten sind.
                       // Sollte nur intern versendet werden!
                VersandBCC, // Blind-Copy für den Versand.
                LafaktuImport,
                VisioImport,
                OhneBefund,
                FaktuPaCheck,
                TilkalVersand,
                WIP, // Work in Progress
                Kein,
                RechnungErstellen,
                ProbenCheck,
                CheckPA_Gedruckt,
                PA_Check
              );
  public
    const
      cEmailTyp: array[TEmailTyp] of string[30] = ( 'Versand an Kunde', 'Versand-Intern', 'FTP an Kunde', 'PB-Versand', 'AnHeristoKunde', 'ParaCheckFehler', 'Prognose', 'ImportVonGLIMS', 'Bruker', 'Versand-BCC', 'Lafaktu-Import', 'Visio-Import', 'OhneBefund', 'FaktuPaCheck','Tilkal-Versand', 'WIP', 'Keine Email', 'Rechnung erstellen', 'Proben-Check', 'Check PA Gedruckt', 'PA-Check');
      cOrderBy = 'orderby';
      cParaAktiv = 'AKTIV';
      cParaEmailAdresse = 'EMAIL_ADRESSE';
      cParaEmailTyp = 'EMAIL_TYP';
      cParaKundeID = 'KUNDE_ID';
      cParaKundeNummer = 'KUNDE_NUMMER';
    class procedure AddFileAttachment(var aEmailPara: TStringlist; const aFileName: string);
    class function EmailSMTP(aMail: TStrings): Boolean; static;
    function ExtractEmailAdressen(const aQuelle: string; aEmailAdressen: TStringList; aDelimiter: ansichar): Boolean;
    function IU_Versand(const aEmailTyp, aEmailAdresse: string; aAktiv, aKundeNr: Integer; aAngelegtAm: TDatetime; const aAngelegtVon: string; aID: Integer = 0): Integer;
    function LadeAdressenVersandBCC(aAfterLoadEmailAdress: TAfterLoad): Boolean;
    function LadeEmailAdressen(aPara: TStrings): Integer; overload;
    class function LadeEmailAdressen(aPara: TStrings; aAdressen : TStringlist): Boolean; overload;
    procedure LoescheAdresse(aID: Integer);
    function NeueEmailAdresse(aPara: TStrings): Integer;
    class function NeueEmailAdresseEx(aPara: TStrings): Integer;
    function SendeEmailSMTP(const aMessage, aSubject: string; aEmailTyp: TEmailTyp; const aFrom: string = 'Ladis@intertek.com'): Boolean; overload;
    function SendeEmailSMTP(aMail: TStrings): Boolean; overload;
    function SendeEmailMapi(aBody: TStrings; const aSubject: string; aRecipients: TStringList): Boolean;
    class function StaticSendeEmailMapi(aBody: TStrings; const aSubject: string; aRecipients: TStringList): Boolean; static;
    class function StaticSendeEmailSMTP(const aMessage, aSubject: string; aEmailTyp: TEmailTyp; const aFrom: string = 'Ladis@intertek.com'): Boolean; overload;
    class function StaticSendeEmailSMTP(aMail: TStrings; aShowSMTP_Error: Boolean = true): Boolean; overload;
    class procedure StaticAddAdressToPara(aParaList: TStringlist; const aAdress: string; aNr: integer); static;
    {{
    In den Ladis-Daten werden die E-Mail-Adressen für die PB unter
    anderen auch in Frei-Text-Feldern gespeichert, in denen manchmal
    zum Ende des Textes unleserliche Zeichen enthalten sind.
    Deshalb haben wir beschlossen, wenn fuenf Leerzeichen hintereinander
    folgen, den Text nur bis hier zu nutzen.
    Das bedeutet also, die Routine sucht im Tex nach den ersten
    fuenf hintereinander folgenden Leerzeichen und gibt in „aText“
    alles was davor steht zurueck.
    }
    class procedure StaticClean(var aText: string); static;
    class function StaticExtractEmailAdressen(const aQuelle: string; aEmailAdressen: TStringList): Boolean; static;
    class function StaticIsEmailValid(const aEmailAdresse: string): Boolean; static;
    class procedure StaticFuelleKategorienListe(aKategorienListe: TStrings); static;
    class function StaticLadeAdressenVersandBCC(aAfterLoadEmailAdress: TAfterLoad): Boolean; static;
    {{
    Bestimmt, ob eine Fehlernachricht ausgegeben wird, wenn die SMTP-Verbindung nicht funktioniert hat. Bei Server-Task darf keine erzeugt werden.
    }
    property ShowSMTP_Error: Boolean read fShowSMTP_Error write fShowSMTP_Error;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
 Funktion, JclAnsiStrings,JclStrings, Calls, System.RegularExpressions, Sonstig, variants, uException,
 outlook2000, dKonfig, Inifiles;

{ TdEmail }

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TEmail ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
class procedure TEmail.AddFileAttachment(var aEmailPara: TStringlist; const aFileName: string);
var
  I: Integer;
  mAnz : Integer;
begin
  if not FileExist(aFilename)
  then exit;

  mAnz := 0;
  for I := 0 to aEmailPara.Count-1
  do begin
    if (Pos('attachment', aEmailPara[i]) > 0)
    then Inc(mAnz);
  end;

  if (mAnz = 0)
  then aEmailPara.Values['attachment'] := aFileName
  else aEmailPara.Values['attachment' + StrPadLeft(IntToStr(i),2,'0')] := aFilename;
end;

procedure TEmail.AfterOpen(aDataset: TDataset);
begin
  aDataset.FieldByName('Aktiv').OnGetText := AktivGetText;
end;

procedure TEmail.AktivGetText(Sender: TField; var Text: String;DisplayText: Boolean);
begin
  Text := '';
end;

procedure TEmail.DataModuleCreate(Sender: TObject);
var
  mInifile: TIniFile;
begin
  ShowSMTP_Error := true;

  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    IdSMTP1.Host := mInifile.ReadString('SMTP','Host','10.135.26.8');
    IdSMTP1.Port := mInifile.ReadInteger('SMTP','Port',25);
  finally
    mInifile.Free;
  end;

  qrEmail.AfterOpen := AfterOpen;
end;

class function TEmail.EmailSMTP(aMail: TStrings): Boolean;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    mEmail.SendeEmailSMTP(aMail);
  finally
    mEmail.Free;
  end;
end;

function TEmail.ExtractEmailAdressen(const aQuelle: string; aEmailAdressen: TStringList; aDelimiter: ansichar): Boolean;
var
  mTmp : TJclAnsiStringList;
  I: Integer;
  s : ansistring;
  mQuelle : string;
begin
  result := false;
  mQuelle := aQuelle;
  mTmp := TJclAnsiStringList.Create;
  try
    TEmail.StaticClean(mQuelle);
    mTmp.Delimiter := aDelimiter;
    mTmp.DelimitedText := mQuelle;
    for I := 0 to mTmp.Count-1 do begin
      s := Trim(mTmp[i]);
      s := StrRemoveChars(s,[';',',','!','?',':','+','\','/']);
      if TEmail.StaticIsEmailValid(s) then begin
        aEmailAdressen.Add(s);
        result := true;
      end;
    end;
  finally
    mTmp.Free;
  end;
end;

function TEmail.IU_Versand(const aEmailTyp, aEmailAdresse: string; aAktiv, aKundeNr: Integer; aAngelegtAm: TDatetime; const aAngelegtVon: string; aID: Integer = 0): Integer;
begin
  if (Trim(aEmailAdresse) = '')
  then raise ELadisException.Create('Email ist nicht gesetzt!');

  if not TEmail.StaticIsEmailValid(aEmailAdresse)
  then raise ELadisException.CreateFmt('"%s" ist keine gültige Email-Adresse!',[aEmailAdresse]);

  try
    TDataDB.StaticSetStringProcPara(prcIU_EmailAdresse.Parameters.ParamByName('@EmailTyp'),aEmailTyp);
    TDataDB.StaticSetStringProcPara(prcIU_EmailAdresse.Parameters.ParamByName('@Email'), aEmailAdresse);
    prcIU_EmailAdresse.Parameters.ParamByName('@Aktiv').value := aAktiv;
    prcIU_EmailAdresse.Parameters.ParamByName('@KundeNummer').value := aKundeNr;
    prcIU_EmailAdresse.Parameters.ParamByName('@AngelegtAm').value := aAngelegtAm;
    prcIU_EmailAdresse.Parameters.ParamByName('@ID').value := aID;
    TDataDB.StaticSetStringProcPara(prcIU_EmailAdresse.Parameters.ParamByName('@AngelegtVon'),aAngelegtVon);
    prcIU_EmailAdresse.ExecProc;
    result := prcIU_EmailAdresse.Parameters.ParamByName('@ReturnID').value;
  except
    on E: System.SysUtils.Exception
    do raise ELadisException.Create('TEmail.IU_VersandBCC' + #13#10 + E.Message);
  end;
end;

function TEmail.LadeAdressenVersandBCC(aAfterLoadEmailAdress: TAfterLoad): Boolean;
var
  mPara : TStringlist;
begin
  mPara := TStringlist.Create;
  try
    mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.VersandBCC];
    LadeEmailAdressen(mPara);
    aAfterLoadEmailAdress(qrEmail);
  finally
    mPara.Free;
  end;
end;

function TEmail.LadeEmailAdressen(aPara: TStrings): Integer;
var
  mAktivInt: integer;
begin
  qrEmail.Close;
  qrEmail.SQL.Clear;
  qrEmail.Parameters.Clear;
  qrEmail.SQL.Add('select e.* from kundeEmail e');

  if(Trim(aPara.Values[cParaKundeNummer]) <> '')
  then qrEmail.SQL.Add('join kunden k on k.Nummer = e.KundeNummer');

  qrEmail.SQL.Add('where 1=1');

  if(Trim(aPara.Values[cParaKundeNummer]) <> '')
  then begin
    qrEmail.SQL.Add('and k.Nummer = :' + cParaKundeNummer);
    qrEmail.Parameters.ParamByName(cParaKundeNummer).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaKundeNummer).Value := aPara.Values[cParaKundeNummer];
  end;

  if(Trim(aPara.Values[cParaKundeID]) <> '')
  then begin
    qrEmail.SQL.Add('and e.FK_KUNDE = :' + cParaKundeID);
    qrEmail.Parameters.ParamByName(cParaKundeID).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaKundeID).Value := aPara.Values[cParaKundeID];
  end;

  if(Trim(aPara.Values[cParaEmailTyp]) <> '')
  then begin
    qrEmail.SQL.Add('and e.EmailTyp = :' + cParaEmailTyp);
    qrEmail.Parameters.ParamByName(cParaEmailTyp).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaEmailTyp).Value :=  aPara.Values[cParaEmailTyp];
  end;//if

  if(Trim(aPara.Values[cParaAktiv]) <> '')
  then begin
    mAktivInt := StrToInt(aPara.Values[cParaAktiv]);
    if(mAktivInt <> Integer(TEmail.TEmailStatus.Alle))
    then begin
      qrEmail.SQL.Add('and e.AKTIV = :' + cParaAktiv);
      qrEmail.Parameters.ParamByName(cParaAktiv).DataType := ftString;
      qrEmail.Parameters.ParamByName(cParaAktiv).Value := aPara.Values[cParaAktiv];
    end;
  end
  else begin
    qrEmail.SQL.Add('and e.AKTIV = :' + cParaAktiv);
    qrEmail.Parameters.ParamByName(cParaAktiv).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaAktiv).Value := '1';
  end;

  if(Trim(aPara.Values[cParaEmailAdresse]) <> '')then
  begin
    qrEmail.SQL.Add('Upper(and e.EMAIL) = Upper(:'+cParaEmailAdresse+')');
    qrEmail.Parameters.ParamByName(cParaEmailAdresse).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaEmailAdresse).Value := aPara.Values[cParaEmailAdresse];
  end;

  if(Trim(aPara.Values[cOrderBy]) <> '')
  then qrEmail.SQL.Add('order by ' + aPara.Values[cOrderBy]);

//  LadisSaveToFile(qrEmail.Sql);
  qrEmail.Open;
  result := qrEmail.RecordCount;
end;

class function TEmail.LadeEmailAdressen(aPara: TStrings; aAdressen : TStringlist): Boolean;
var
  mEmail : TEmail;
begin
  result := false;
  mEmail := TEmail.Create(nil);
  try
    aAdressen.Clear;
    result := mEmail.LadeEmailAdressen(aPara) > 0;
    while not mEmail.qrEmail.Eof do
    begin
      aAdressen.Add(mEmail.qrEmail.FieldByName('Email').AsString);
      mEmail.qrEmail.Next;
    end;
  finally
    mEmail.Free;
  end;
end;

procedure TEmail.LoescheAdresse(aID: Integer);
begin
  if(aID > 0)
  then begin
    prcD_EmailAdresse.Parameters.ParamByName('@ID').value := aID;
    prcD_EmailAdresse.ExecProc;
  end;//if
end;

function TEmail.NeueEmailAdresse(aPara: TStrings): Integer;
begin
  try
    exInsert.Parameters.ParamByName('FK_Kunde').Value := StrToInt(aPara.Values[cParaKundeID]);
    exInsert.Parameters.ParamByName('EmailTyp').Value := aPara.Values[cParaEmailTyp];
    exInsert.Parameters.ParamByName('Email').Value := aPara.Values[cParaEmailAdresse];
    exInsert.Parameters.ParamByName('Aktiv').Value := StrToInt(aPara.Values[cParaAktiv]);
    exInsert.ExecSQL;
    result := exInsert.Parameters.ParamByName('ID').Value;
  except
    on E: System.SysUtils.Exception
    do raise ELadisException.Create('TEmail.NeueEmailAdresse'+#13#10+E.Message) ;
  end; //except
end;

class function TEmail.NeueEmailAdresseEx(aPara: TStrings): Integer;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    result := mEmail.NeueEmailAdresse(aPara);
  finally
    mEmail.Free;
  end;
end;

function TEmail.SendeEmailMapi(aBody: TStrings; const aSubject: string; aRecipients: TStringList): Boolean;
var
  mMailItem: _MailItem;
  mMail : TMailItem;
  mOutlook: TOutlookApplication;
  mMapiNamespace: _NameSpace;
  mMustLogOff: Boolean;
  mSentFolder: outlook2000.MAPIFolder;
  mObjectInspector: _Inspector;
  mSignature: string;
  I: Integer;
begin
  mMustLogOff := false;
  mOutlook := TOutlookApplication.Create(Application);
  try
    if (mOutlook.ActiveWindow = nil)
    then begin
      mMustLogOff := true;
      mMapiNamespace := mOutlook.GetNamespace('MAPI');
      mMapiNamespace.Logon('', '', false, false);
      mSentFolder := mMapiNamespace.GetDefaultFolder(olFolderSentMail);
      mSentFolder.Display;
    end;//if

    mMailItem := mOutlook.CreateItem(olMailItem) as _MailItem;
    mMail := TMailItem.Create(Application);
    mMailItem.Subject := aSubject;
    // Email-Body mit Signatur erstellen
    // mMailItem.GetInspector laedt den Body mit Signatur.
    mObjectInspector := mMailItem.GetInspector;
    // Da die Email bis jetzt leer ist, kann sie nur aus der Signatur bestehen.
    mSignature := mMailItem.HTMLBody;
    mMailItem.HTMLBody := '<HTML>' + aBody.Text + mSignature + '</HTML>';

    if Main.prpDevMode
    // Im Entwicklungs-Modus
    // mMailItem.Recipients.Add('michael.schumacher@intertek.com')
    then mMailItem.Recipients.Add('michael.schumacher@intertek.com').Type_ := olTo
    else begin
      // Im Produktiv-Modus
      if (aRecipients.Count <= 0)
      then exit;

      for I := 0 to aRecipients.Count - 1
      do mMailItem.Recipients.Add(aRecipients[i]).Type_ := olTo
    end; //if

    mMail.ConnectTo(mMailItem);
    mMail.Display(false);
  finally
    if mMustLogOff
    then begin
      mMapiNamespace.Logoff;
      mOutlook.Quit;
    end;//if

    FreeAndNil(mOutlook);
  end;//finally
end;

function TEmail.SendeEmailSMTP(const aMessage, aSubject: string; aEmailTyp: TEmailTyp; const aFrom: string = 'Ladis@intertek.com'): Boolean;
var
  mPara, mAdressen : TStringlist;
  i : integer;
begin
  mPara := TStringlist.Create;
  mAdressen := TStringlist.Create;
  try
    try
      mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[aEmailTyp];
      if TEmail.LadeEmailAdressen(mPara, mAdressen)
      then begin
        mPara.Values['From'] := aFrom;
        mPara.Values['subject'] := aSubject;

        for I := 0 to mAdressen.Count-1
        do mPara.Values['to'+ StrPadLeft(IntToStr(i+1),2,'0')] := mAdressen[i];

        mPara.Values['Body'] := mPara.Values['Body'] + aMessage + '<br><br>';
        //TEmail.StaticSendeEmailSMTP(mPara);
        SendeEmailSMTP(mPara);
      end;
    except
      on E: System.SysUtils.Exception
      do trace('TEmail.SendeEmailSMTP ---> ' + E.Message);
    end;
  finally
    mPara.Free;
    mAdressen.Free;
  end;
end;

function TEmail.SendeEmailSMTP(aMail: TStrings): Boolean;
var
  i : integer;
  mSignatur : TStringlist;
  mAdressList : TStringlist;
  mIdAttachment : TIdAttachmentFile;
  mIdEMailAddressItem : TIdEMailAddressItem;
  s : string;
begin
  result := false;
  Screen.Cursor := crHourGlass;
  mAdressList := TStringlist.Create;
  mSignatur := TStringlist.Create;
  try
    try
      IdMessage1.Clear;
      // Absender
      IdMessage1.From.Address := aMail.Values['From'];
      // Ein oder mehrere Empfänger
      i := 1;
      s := Trim(aMail.Values['to']);
      repeat
        if (s <> '') then
        begin
          mIdEMailAddressItem := IdMessage1.Recipients.Add;
          mIdEMailAddressItem.Address := s;
        end;
        s := aMail.Values[Format('to%.2d',[i])];
        Inc(i);
      until (s = '')and(i > 2);

      // Ohne gültige Adresse war's das!
      if IdMessage1.Recipients.Count = 0 then
        raise System.SysUtils.Exception.Create('Keine Empfänger-Emailadresse gefunden');

      // Ein oder mehrere Anhänge
      i := 1;
      s := Trim(aMail.Values['attachment']);
      repeat
        if s <> '' then
        begin
          TIdAttachmentFile.Create (idmessage1.MessageParts,s);
        end;
        s := Trim(aMail.Values[Format('attachment%.2d',[i])]);
        Inc(i);
      until (s = '')and(i > 2);

      IdMessage1.Subject := aMail.Values['subject'];
      IdMessage1.ContentType := 'multipart/mixed';

      with TIdAttachmentFile.Create(IdMessage1.MessageParts, '.\intertek signature.jpg')do
      begin
        ContentType := 'image/jpg';
        ContentDisposition := 'inline';
        FileIsTempFile := False;
        ContentID := 'intertekLogo';
        DisplayName := 'intertek';
      end;

      { DONE : Email-Body als Parameter übergeben }
      if Trim(aMail.Values['body']) <> '' then
      begin
        with TIdText.Create(IdMessage1.MessageParts, nil) do
        begin
          ContentType := 'text/html';
          Body.Add('<html>');
          Body.Add('<head></head>');
          Body.Add('<body>');
          Body.Add(aMail.Values['body']);
          if Trim(aMail.Values['fuss']) <> '' then
          begin
            Body.Add('Intertek Food Services GmbH  <a href="http://www.intertek.com">www.intertek.com</a><br>');
            Body.Add('Olof-Palme-Str. 8<br>');
            Body.Add('28719 Bremen, Germany<br>');
            Body.Add('Place of Business: Bremen<br>');
//            Body.Add('Managing Director: Reinhold Gehling<br>');
            Body.Add('Managing Director: '+TKonfigData.StaticLadeCEO()+'<br>');
            Body.Add('Registration Office: Amtsgericht Bremen, HRB 28046<br><br>');
            Body.Add('<img src="cid:intertekLogo" />');
          end;
          Body.Add('</body>');
          Body.Add('</html>');
        end;
      end;
      // mit SMTP verbinden
      IdSMTP1.Connect;
      if IdSMTP1.Connected then
      begin
        IdSMTP1.Send(IdMessage1);
        IdSMTP1.Disconnect;
        result := true;
      end;//if
    except
      on E: System.SysUtils.Exception do
      begin
        if IdSMTP1.Connected
        then IdSMTP1.Disconnect;

        if ShowSMTP_Error
        then LadisMessage(E.Message);
        //raise Exception.Create(E.Message);
      end;
    end;
  finally
    mAdressList.Free;
    Screen.Cursor := crDefault;
  end;
end;

class procedure TEmail.StaticAddAdressToPara(aParaList: TStringlist; const aAdress: string; aNr: integer);
begin
  aParaList.Values[Format('to%.2d', [aNr + 1])] := Trim(aAdress);
end;

{{
In den Ladis-Daten werden die E-Mail-Adressen für die PB unter
anderen auch in Frei-Text-Feldern gespeichert, in denen manchmal
zum Ende des Textes unleserliche Zeichen enthalten sind.
Deshalb haben wir beschlossen, wenn fuenf Leerzeichen hintereinander
folgen, den Text nur bis hier zu nutzen.
Das bedeutet also, die Routine sucht im Tex nach den ersten
fuenf hintereinander folgenden Leerzeichen und gibt in „aText“
alles was davor steht zurueck.
}
class procedure TEmail.StaticClean(var aText: string);
var
  s : ansistring;
begin
  s := JclStrings.StrBefore('     ', aText);
  if(Trim(s) <> '') then
    aText := s;
end;

class function TEmail.StaticExtractEmailAdressen(const aQuelle: string; aEmailAdressen: TStringList): Boolean;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    {$B+}
    result := mEmail.ExtractEmailAdressen(aQuelle,aEmailAdressen,';')or mEmail.ExtractEmailAdressen(aQuelle,aEmailAdressen,' ');
    {$B-}
  finally
    mEmail.Free;
  end;
end;

class procedure TEmail.StaticFuelleKategorienListe(aKategorienListe: TStrings);
var
  i: TEmail.TEmailTyp;
begin
  aKategorienListe.Clear;
  for I := Low(TEmail.TEmailTyp) to High(TEmail.TEmailTyp)
  do begin
    if(i <> TEmail.TEmailTyp.Kein)
    then aKategorienListe.Add(TEmail.cEmailTyp[i]);
  end;//for

  aKategorienListe.Insert(0,'Keine');
end;

class function TEmail.StaticIsEmailValid(const aEmailAdresse: string): Boolean;
begin
  Result := TRegEx.IsMatch(aEmailAdresse, cEmailRegex);
end;

class function TEmail.StaticLadeAdressenVersandBCC(aAfterLoadEmailAdress: TAfterLoad): Boolean;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    result := mEmail.LadeAdressenVersandBCC(aAfterLoadEmailAdress)
  finally
    mEmail.Free;
  end;
end;

class function TEmail.StaticSendeEmailMapi(aBody: TStrings; const aSubject: string; aRecipients: TStringList): Boolean;
var
  mEmail: TEmail;
begin
  mEmail:= TEmail.Create(nil);
  try
    mEmail.SendeEmailMapi(aBody,aSubject,aRecipients);
  finally
    mEmail.Free;
  end;
end;

class function TEmail.StaticSendeEmailSMTP(const aMessage, aSubject: string; aEmailTyp: TEmailTyp; const aFrom: string = 'Ladis@intertek.com'): Boolean;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    result := mEmail.SendeEmailSMTP(aMessage,aSubject,aEmailTyp,aFrom);
  finally
    mEmail.Free;
  end;
end;

class function TEmail.StaticSendeEmailSMTP(aMail: TStrings; aShowSMTP_Error: Boolean = true): Boolean;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    mEmail.ShowSMTP_Error := aShowSMTP_Error;
    result := mEmail.SendeEmailSMTP(aMail);
  finally
    mEmail.Free;
  end;
end;



end.





