unit dTilkal;

interface

uses
  System.SysUtils, System.Classes, Web.Win.Sockets, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdContext, IdCustomTCPServer, IdTCPServer,
  IDSync, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, IdHTTP, Web.HTTPApp, Web.HTTPProd, IdSimpleServer, IdIOHandlerStream, IdSSL, IdSSLOpenSSL,
  dProbe, uProtokoll, IdIntercept, IdLogBase, IdLogFile, uBasisList, System.Generics.Collections, System.Generics.Defaults ;

type
  TSaveResponseData = reference to procedure(const aJSON: string);

  TTilkatData = class(TDataModule)
      AuthHTTP: TIdHTTP;
      AuthIdSSLIOHandler: TIdSSLIOHandlerSocketOpenSSL;
      Base64PdfHTTP: TIdHTTP;
      Base64PfdIdSSLIOHandler: TIdSSLIOHandlerSocketOpenSSL;
      JsonHTTP: TIdHTTP;
      JsonIdSSLIOHandler: TIdSSLIOHandlerSocketOpenSSL;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    const
      cAccessToken = 'access_token';
      cExpiresIn = 'expires_in';
      cTokenType = 'token_type';
      cID = 'id';
      cHash = 'hash';
    var
      fProbeData: TProbeData;
      fProtokoll: TProtokoll;
    function GetClientID(aIsTest: Boolean): string;
    function GetPassword(aIsTest: Boolean): string;
    function GetScope(aIsTest: Boolean): string;
    function GetAuthURL(aIsTest: Boolean): string;
  public
    procedure SendToTilkal;
    procedure GetAuthorization(aIsTest: Boolean; aAuthorization: TStrings);
    procedure SendBase64PDF(const aToken, aPDF: string; aResponse: TStrings);
    procedure SendJSON(const aToken, aJson: string; aResponse: TStrings);
    procedure SetResponseDataInJson(const aTilkalID, aTilkalHash: string);
    procedure SetResponseDataInJsonPrim(const aTilkalID, aTilkalHash, aPDF_Name, aJson: string; aSaveResponseData: TSaveResponseData);
    {{
    Das Bearer-Token bei Tilkal funktioniert nur ohne Zeilenumbrüche.
    }
    function PrepToken(aData: TBytes): string;
    property ProbeData: TProbeData read fProbeData write fProbeData;
    property Protokoll: TProtokoll read fProtokoll write fProtokoll;
  end;


implementation

uses
  uException, uHoneytrace, uBase64, IdAuthentication, uEmail, uDatei,
  IdGlobalProtocols,IdHeaderList, JclStrings, uLkJSON, dKonfig;


{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTilkatData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTilkatData.DataModuleCreate(Sender: TObject);
begin
  fProbeData := TProbeData.Create(nil);
  fProtokoll:= TProtokoll.Create(ExtractFilePath(ParamStr(0)) +'Tilkal-Versand-Protokolle' //Ordner
                                 ,'Tilkal-Versand' // Dateiname,
                                 ,'.prot' // Prot-Datei-Extension
                                 ,30 // TageZurueck
                                 ,10000 // MaxProtZeilen
                                 ,uqfTag
                                 ,' --- Tilkal-Versand-Start' // HeaderSuffix,
                                 ,' --- Tilkal-Versand-Ende' // FooterSuffix
                                 ,TEmail.TEmailTyp.OhneBefund
                                 ,'Fehler bei Prüfen auf "Tilkal-Versand"');
end;

procedure TTilkatData.DataModuleDestroy(Sender: TObject);
begin
  FreeAndNil(fProbeData);
  FreeAndNil(fProtokoll);
end;

procedure TTilkatData.GetAuthorization(aIsTest: Boolean; aAuthorization: TStrings);
var
  s: string;
  mRequestBody: TStringlist;
  mDocumentBase: TlkJSONbase;
  mFeld,
  mDocument: TlkJSONobject;
begin
  aAuthorization.Clear;
  mRequestBody:= TStringlist.Create;
  try
    try
      mRequestBody.Values['grant_type'] := 'client_credentials';
      mRequestBody.Values['scope'] := GetScope(aIsTest);
      AuthHTTP.Request.Clear;
      AuthHTTP.Request.BasicAuthentication := true;
      AuthHTTP.Request.ContentType := 'application/x-www-form-urlencoded';
      AuthHTTP.Request.Username := GetClientID(aIsTest);
      AuthHTTP.Request.Password := GetPassword(aIsTest);
      s := AuthHTTP.Post(GetAuthURL(aIsTest),mRequestBody);
      mDocumentBase:= TlkJSON.ParseText(s);
      try
        if(mDocumentBase.Count = 0)
        { TODO -cFehlerbeschreibung : Fehlerbeschreibung }
        then exit;
        //raise ELadisException.CreateFmt('TTilkatData.GetAuthorization'+#13#10+'Antwort von Tilal');

        mDocument := TlkJSONobject(mDocumentBase.Child[0]);
        mFeld := TlkJSONobject(mDocumentBase.Field[cAccessToken]);
        aAuthorization.Values[cAccessToken] := mFeld.Value;
        mFeld := TlkJSONobject(mDocumentBase.Field[cExpiresIn]);
        aAuthorization.Values[cExpiresIn] := mFeld.Value;
        mFeld := TlkJSONobject(mDocumentBase.Field[cTokenType]);
        aAuthorization.Values[cTokenType] := mFeld.Value;
      finally
        mDocumentBase.Free;
      end;
    except
      on E:Exception
      do begin
        raise ELadisException.Create(E.Message);
      end;
    end;
  finally
    mRequestBody.Free;
  end;
end;

function TTilkatData.GetAuthURL(aIsTest: Boolean): string;
begin
  if aIsTest
  then result := 'https://tilkal-intertek-test.auth.eu-central-1.amazoncognito.com/oauth2/token'
  else result := 'https://tilkal-intertek-n0001.auth.eu-central-1.amazoncognito.com/oauth2/token';
//  https://entity.network.tilkal.com/api/documents
//  else raise ELadisException.Create('TTilkatData.GetURL'+#13+#10+'Keine URL für Produktion vorhanden!');
end;

function TTilkatData.GetClientID(aIsTest: Boolean): string;
begin
  if aIsTest
  then result := '403uiok67vq318am9kcpsonftp'
  else raise ELadisException.Create('TTilkatData.GetClientID'+#13+#10+'Keine ClientID für Produktion vorhanden!');
end;

function TTilkatData.GetPassword(aIsTest: Boolean): string;
begin
  if aIsTest
  then result := 'fblgd91qui10afigvleaithlq7bb28djtrpr1pltfci82uptpj9'
  else raise ELadisException.Create('TTilkatData.GetPassword'+#13+#10+'Keine Password für Produktion vorhanden!');
end;

function TTilkatData.GetScope(aIsTest: Boolean): string;
begin
  if aIsTest
  then result := 'intertek-test/user'
  else result := 'intertek-n0001/user';
end;

{{
Das Bearer-Token bei Tilkal funktioniert nur ohne Zeilenumbrüche.
}
function TTilkatData.PrepToken(aData: TBytes): string;
var
  i: Integer;
  mBase64: TStringlist;
begin
  result := '';
  mBase64:= TStringlist.Create;
  try
    mBase64.Text := TRTLBase64.Encode(aData);

    for I := 0 to mBase64.Count - 1
    do result := result + mBase64[i];

    result := StrRemoveChars(result,[#13,#10]);
  finally
    mBase64.Free;
  end;
end;

procedure TTilkatData.SendBase64PDF(const aToken, aPDF: string; aResponse: TStrings);
var
  mRequestBodyStream: TStringStream;
  s: string;
  mDocumentBase: TlkJSONbase;
  mDocument,mFeld: TlkJSONobject;
begin
  aResponse.Clear;
  mRequestBodyStream:= TStringStream.Create;
  try
    try
      Base64PdfHTTP.Request.Clear;
      Base64PdfHTTP.HandleRedirects := true;
      Base64PdfHTTP.Request.BasicAuthentication := false;
      Base64PdfHTTP.Request.ContentType := 'application/json';
      Base64PdfHTTP.Request.CustomHeaders.FoldLines := false;
      Base64PdfHTTP.Request.CustomHeaders.Values['Authorization'] := 'Bearer ' + aToken;
      mRequestBodyStream.WriteString(Format('{ "document": "%s", "contentType": "application/pdf"}',[aPDF]));
      s := Base64PdfHTTP.Post('https://intertek.test.tilkal.net/api/documents', mRequestBodyStream);
      mDocumentBase:= TlkJSON.ParseText(s);
      try
        mDocument := TlkJSONobject(mDocumentBase.Child[0]);
        mFeld := TlkJSONobject(mDocumentBase.Field[cID]);
        aResponse.Values[cID] := mFeld.Value;
        mFeld := TlkJSONobject(mDocumentBase.Field[cHash]);
        aResponse.Values[cHash] := mFeld.Value;
      finally
        mDocumentBase.Free;
      end;
    except
      on E:EIdHTTPProtocolException
      do raise ELadisException.Create(E.Message);
    end;
  finally
    mRequestBodyStream.Free;
  end;
end;

procedure TTilkatData.SendJSON(const aToken, aJson: string; aResponse: TStrings);
var
  mRequestBodyStream: TStringStream;
  s: string;
  mDocumentBase: TlkJSONbase;
  mDocument,mFeld: TlkJSONobject;
begin
  aResponse.Clear;
  mRequestBodyStream:= TStringStream.Create;
  try
    try
        JsonHTTP.Request.Clear;
        JsonHTTP.HandleRedirects := true;
        JsonHTTP.Request.BasicAuthentication := false;
        JsonHTTP.Request.ContentType := 'application/json';
        JsonHTTP.Request.CustomHeaders.FoldLines := false;
        JsonHTTP.Request.CustomHeaders.Values['Authorization'] := 'Bearer ' + aToken;
        mRequestBodyStream.WriteString(Format('{ "document": "%s", "contentType": "application/pdf"}',[aJson]));
        s := JsonHTTP.Post('https://intertek.test.tilkal.net/api/documents', mRequestBodyStream);
        mDocumentBase:= TlkJSON.ParseText(s);
        try
          mDocument := TlkJSONobject(mDocumentBase.Child[0]);
          mFeld := TlkJSONobject(mDocumentBase.Field[cID]);
          aResponse.Values[cID] := mFeld.Value;
          mFeld := TlkJSONobject(mDocumentBase.Field[cHash]);
          aResponse.Values[cHash] := mFeld.Value;
        finally
          mDocumentBase.Free;
        end;
    except
      on E:EIdHTTPProtocolException
      do raise ELadisException.Create(E.Message);
    end;
  finally
    mRequestBodyStream.Free;
  end;
end;

procedure TTilkatData.SendToTilkal;
var
  mAuthorization,
  mTilkalReponsePDF,
  mTilkalReponseJSON: TStringlist;
  mIsTest: Boolean;
  I: Integer;
  mKonfigData: TKonfigData;
  mPDF_Names: TStringlist;
begin
  mKonfigData:= TKonfigData.Create(nil);
  mAuthorization:= TStringlist.Create;
  mTilkalReponsePDF:= TStringlist.Create;
  mTilkalReponseJSON:= TStringlist.Create;
  mPDF_Names:= TStringlist.Create;
  try
    if not ProbeData.LadeHoneytraceForTilkal
    then exit;

    Protokoll.ProtokollStart();
    try
      try
        if not mKonfigData.LadeKonfig()
        then raise ELadisException.Create('Konfigurations-Tabelle konnte nicht geöffnet werden!');

        if (THoneytraceModus(mKonfigData.qrKonfig.FieldByName('Honeytrace').AsInteger) = THoneytraceModus.htmNoCreate)
        then raise ELadisException.Create('Honeytrace ist in Konfiguration abgeschaltet!');

        ProbeData.qrHoneytrace.First;
        while not ProbeData.qrHoneytrace.Eof
        do begin
          try
            // Da jede PDF-Datei nur einmal hochgeladen wird, prüfen, ob sie schon in mPDF_Names ist.
            if(mPDF_Names.IndexOf(ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString) < 0)
            then begin
              // Die PDF-Datei ist schon in der Versand-Liste.
              mPDF_Names.Add(ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString);
              // Versand durchführen.
              Protokoll.AddProtokollEintrag(Format('Datei "%s" wird vorbereitet',[ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString]));
              mIsTest := (THoneytraceModus(mKonfigData.qrKonfig.FieldByName('Honeytrace').AsInteger) = htmCreateTest);
              GetAuthorization(mIsTest,mAuthorization);
              SendBase64PDF(mAuthorization.Values[cAccessToken],
                            PrepToken(ProbeData.qrHoneytrace.FieldByName('PB_PDF').AsBytes),
                            mTilkalReponsePDF);
            end;//if
            // JSON an Tilkal-Server senden
            // Wert des Tilkal-Versand-Objekts in die JSON-Datei eintragen
            SetResponseDataInJson(mTilkalReponsePDF.Values[cID],
                                  mTilkalReponsePDF.Values[cHash]);

            GetAuthorization(mIsTest,mAuthorization);
            SendJSON(mAuthorization.Values[cAccessToken],
                     PrepToken(ProbeData.qrHoneytrace.FieldByName('PB_JSON').AsBytes),
                     mTilkalReponseJSON);

            ProbeData.U_HoneytraceResponseFields(ProbeData.qrHoneytrace.FieldByName('ID').AsInteger,
                                                 mTilkalReponseJSON.Values[cID],
                                                 mTilkalReponseJSON.Values[cHash]
                                                );


            Protokoll.AddProtokollEintrag(Format('Datei "%s" ist versendet',[ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString]));
          finally
            ProbeData.qrHoneytrace.Next;
          end;
        end;//while
      except
        on E:Exception
        do Protokoll.AddProtokollEintrag(E.Message);
      end;
    finally
      Protokoll.ProtokollEnde();
    end;
  finally
    mPDF_Names.Free;
    mKonfigData.Free;
    mAuthorization.Free;
    mTilkalReponsePDF.Free;
    mTilkalReponseJSON.Free;
  end;
end;

procedure TTilkatData.SetResponseDataInJson(const aTilkalID, aTilkalHash: string);
var
  mJson: TStringlist;
  mDatei: string;
begin
  mJson:= TStringlist.Create;
  try
    mDatei := ProbeData.qrHoneytrace.FieldByName('DateiPfad').AsString + ProbeData.qrHoneytrace.FieldByName('JsonName').AsString;
    // Ist die Json-Datei im Verzeichnis vorhanden?
    if FileExists(mDatei)
    then begin
      mJson.LoadFromFile(mDatei);
      SetResponseDataInJsonPrim(aTilkalID,
                                aTilkalHash,
                                ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString,
                                mJson.Text,
                                procedure(const aJson: string)
                                begin
                                  mJson.Text := aJson;
                                  mJson.SaveToFile(mDatei);
                                end );
      mJson.SaveToFile(mDatei);
    end;//if

    // Die Json-Datei ist in der Datenbank Tabelle „Honeytrace“ als Blobfeld vorhanden.
    SetResponseDataInJsonPrim(aTilkalID,
                              aTilkalHash,
                              ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString,
                              ProbeData.qrHoneytrace.FieldByName('PB_Json').AsString,
                              procedure(const aJson: string)
                              begin
                                ProbeData.qrHoneytrace.Edit;
                                ProbeData.qrHoneytrace.FieldByName('PB_Json').AsString := aJson;
                                ProbeData.qrHoneytrace.Post;
                              end);
  finally
    mJson.Free;
  end;
end;

procedure TTilkatData.SetResponseDataInJsonPrim(const aTilkalID, aTilkalHash, aPDF_Name, aJson: string; aSaveResponseData: TSaveResponseData);
var
  s: string;
begin
  s := aJson;
  s := StringReplace(s,'###DOCUMENT_HASH###',aTilkalHash,[rfReplaceAll]);
  s := StringReplace(s,'###DOCUMENT_ID###',aTilkalID,[rfReplaceAll]);
  s := StringReplace(s,'###PDF_NAME###',aPDF_Name,[rfReplaceAll]);
  aSaveResponseData(s);
end;

end.



























































