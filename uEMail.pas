unit uEMail;

interface

uses
  System.SysUtils, System.Classes, IdBaseComponent, IdComponent,Forms,
  IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase, IdMessageClient,
  IdSMTPBase, IdSMTP, IdMessage, IdAttachment,IdAttachmentFile,IdEMailAddress,
  IdText,Controls,Data.DB, Data.Win.ADODB, TypInfo, Typen;

type
  EKeineEmailAdresseVorhanden = class(Exception)
  end;

  TEmail = class(TDataModule)
      IdSMTP1: TIdSMTP;
      IdMessage1: TIdMessage;
      qrEmail: TADOQuery;
      DB: TADOConnection;
      exInsert: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
  private
    const
      cEmailRegex = '^((?>[a-zA-Z\d!#$%&''*+\-/=?^_`{|}~]+\x20*|"((?=[\x01-\x7f])' +'[^"\\]|\\[\x01-\x7f])*"\x20*)*(?<angle><))?((?!\.)' +'(?>\.?[a-zA-Z\d!#$%&''*+\-/=?^_`{|}~]+)+|"((?=[\x01-\x7f])' +'[^"\\]|\\[\x01-\x7f])*")@(((?!-)[a-zA-Z\d\-]+(?<!-)\.)+[a-zA-Z]' +'{2,}|\[(((?(?<!\[)\.)(25[0-5]|2[0-4]\d|[01]?\d?\d))' +'{4}|[a-zA-Z\d\-]*[a-zA-Z\d]:((?=[\x01-\x7f])[^\\\[\]]|\\' +'[\x01-\x7f])+)\])(?(angle)>)$';
  public
    type
      TEmailStatus = (Aktiv, Inaktiv);
      TEmailTyp = ( VersandAnKunde,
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
                Bruker // Kennzeichnet die Email-Adresse, die bei Fehlern im Zusammenhang mir den Bruker-PDF-Dateien aufgetreten sind.
                       // Sollte nur intern versendet werden!
              );
  public
    const
      cParaKundeNummer = 'KUNDE_NUMMER';
      cParaKundeID = 'KUNDE_ID';
      cParaEmailTyp = 'EMAIL_TYP';
      cParaAktiv = 'AKTIV';
      cParaEmailAdresse = 'EMAIL_ADRESSE';
      cEmailTyp: array[TEmailTyp] of string[30] = ('Versand an Kunde', 'Versand-Intern', 'FTP an Kunde', 'PB-Versand', 'AnHeristoKunde', 'ParaCheckFehler', 'Prognose', 'ImportVonGLIMS', 'Bruker' );
    function SendeEmailSMTP(aMail: TStrings): Boolean;
    class function SendeEmailSMTP_Ex(aMail: TStrings): Boolean;
    class function EmailSMTP(aMail: TStrings): Boolean; static;
    function LadeEmailAdressen(aPara: TStrings): Integer; overload;
    class function LadeEmailAdressen(aPara: TStrings; aAdressen : TStringlist): Boolean; overload;
    function NeueEmailAdresse(aPara: TStrings): Integer;
    class function NeueEmailAdresseEx(aPara: TStrings): Integer;
    class procedure AddFileAttachment(var aEmailPara: TStringlist; const aFileName: string);
    class function StaticIsEmailValid(const aEmailAdresse: string): Boolean; static;
    class function StaticExtractEmailAdressen(const aQuelle: string; aEmailAdressen: TStringList): Boolean; static;
    function ExtractEmailAdressen(const aQuelle: string; aEmailAdressen: TStringList; aDelimiter: ansichar): Boolean;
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
    class procedure StaticAddAdressToPara(aParaList: TStringlist; const aAdress: string; aNr: integer); static;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
 Funktion, JclAnsiStrings,JclStrings, Calls, System.RegularExpressions, Sonstig;

{ TdEmail }

{
****************************************************************************************************************************************************************************************************************************************************** TEmail ******************************************************************************************************************************************************************************************************************************************************
}
class procedure TEmail.AddFileAttachment(var aEmailPara: TStringlist; const aFileName: string);
var
  I: Integer;
  mAnz : Integer;
begin
  if not FileExist(aFilename) then
    exit;

  mAnz := 0;
  for I := 0 to aEmailPara.Count-1 do
  begin
    if (Pos('attachment', aEmailPara[i]) > 0) then
      Inc(mAnz);
  end;

  if (mAnz = 0) then
    aEmailPara.Values['attachment'] := aFileName
  else
    aEmailPara.Values['attachment' + StrPadLeft(IntToStr(i),2,'0')] := aFilename;
end;

procedure TEmail.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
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

function TEmail.LadeEmailAdressen(aPara: TStrings): Integer;
begin
  qrEmail.Close;
  qrEmail.SQL.Clear;
  qrEmail.Parameters.Clear;
  qrEmail.SQL.Add('select e.* from kundeEmail e');
  if(Trim(aPara.Values[cParaKundeNummer]) <> '')then
    qrEmail.SQL.Add('join kunden k on k.Nummer = e.KundeNummer');
  qrEmail.SQL.Add('where 1=1');

  if(Trim(aPara.Values[cParaKundeNummer]) <> '')then
  begin
    qrEmail.SQL.Add('and k.Nummer = :' + cParaKundeNummer);
    qrEmail.Parameters.ParamByName(cParaKundeNummer).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaKundeNummer).Value := aPara.Values[cParaKundeNummer];
  end;

  if(Trim(aPara.Values[cParaKundeID]) <> '')then
  begin
    qrEmail.SQL.Add('and e.FK_KUNDE = :' + cParaKundeID);
    qrEmail.Parameters.ParamByName(cParaKundeID).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaKundeID).Value := aPara.Values[cParaKundeID];
  end;

  qrEmail.SQL.Add('and e.EmailTyp = :' + cParaEmailTyp);
  qrEmail.Parameters.ParamByName(cParaEmailTyp).DataType := ftString;
  qrEmail.Parameters.ParamByName(cParaEmailTyp).Value :=  aPara.Values[cParaEmailTyp];

  qrEmail.SQL.Add('and e.AKTIV = :' + cParaAktiv);
  qrEmail.Parameters.ParamByName(cParaAktiv).DataType := ftString;
  if(Trim(aPara.Values[cParaAktiv]) <> '')then
  begin
    qrEmail.Parameters.ParamByName(cParaAktiv).Value := aPara.Values[cParaAktiv];
  end
  else
    qrEmail.Parameters.ParamByName(cParaAktiv).Value := '1';

  if(Trim(aPara.Values[cParaEmailAdresse]) <> '')then
  begin
    qrEmail.SQL.Add('Upper(and e.EMAIL) = Upper(:'+cParaEmailAdresse+')');
    qrEmail.Parameters.ParamByName(cParaEmailAdresse).DataType := ftString;
    qrEmail.Parameters.ParamByName(cParaEmailAdresse).Value := aPara.Values[cParaEmailAdresse];
  end;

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

function TEmail.NeueEmailAdresse(aPara: TStrings): Integer;
begin
  exInsert.Parameters.ParamByName('FK_Kunde').Value := StrToInt(aPara.Values[cParaKundeID]);
  exInsert.Parameters.ParamByName('EmailTyp').Value := aPara.Values[cParaEmailTyp];
  exInsert.Parameters.ParamByName('Email').Value := aPara.Values[cParaEmailAdresse];
  exInsert.Parameters.ParamByName('Aktiv').Value := StrToInt(aPara.Values[cParaAktiv]);
  exInsert.ExecSQL;
  result := exInsert.Parameters.ParamByName('ID').Value;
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
        raise Exception.Create('Keine Empfänger-Emailadresse gefunden');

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
            Body.Add('Managing Director: Reinhold Gehling<br>');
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
      end;

    except
      on E: Exception do
      begin
        if IdSMTP1.Connected
        then IdSMTP1.Disconnect;
        LadisMessage(E.Message);
        //raise Exception.Create(E.Message);
      end;
    end;
  finally
    mAdressList.Free;
    Screen.Cursor := crDefault;
  end;
end;

class function TEmail.SendeEmailSMTP_Ex(aMail: TStrings): Boolean;
var
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  try
    result := mEmail.SendeEmailSMTP(aMail);
  finally
    mEmail.Free;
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
Das bedeutet also, die Routine sucht im Text nach den ersten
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

class function TEmail.StaticIsEmailValid(const aEmailAdresse: string): Boolean;
begin
  Result := TRegEx.IsMatch(aEmailAdresse, cEmailRegex);
end;



end.
