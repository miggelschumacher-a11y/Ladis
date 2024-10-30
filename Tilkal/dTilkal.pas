unit dTilkal;

interface

uses
  System.SysUtils, System.Classes, Web.Win.Sockets, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdContext, IdCustomTCPServer, IdTCPServer,
  IDSync, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, IdHTTP, Web.HTTPApp, Web.HTTPProd, IdSimpleServer, IdIOHandlerStream, IdSSL, IdSSLOpenSSL,
  dProbe, uProtokoll, IdIntercept, IdLogBase, IdLogFile;

type
  TTilkalSync = class(TIDSync)
  protected
    procedure DoSynchronize; override;
  end;

  TTilkatData = class(TDataModule)
      AuthHTTP: TIdHTTP;
      AuthIdSSLIOHandler: TIdSSLIOHandlerSocketOpenSSL;
      PdfHTTP: TIdHTTP;
      PfdIdSSLIOHandler: TIdSSLIOHandlerSocketOpenSSL;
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
    procedure SendJsonPDF(aHTTP: TIdHTTP; aIsTest: Boolean; const aToken, aPDF: string; aResponse: TStrings);
    property ProbeData: TProbeData read fProbeData write fProbeData;
    property Protokoll: TProtokoll read fProtokoll write fProtokoll;
  end;


implementation

uses
  uException, uLkJSON, uHoneytrace, uBase64, IdAuthentication, uEmail, uDatei,
  IdGlobalProtocols,IdHeaderList, JclStrings;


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

procedure TTilkatData.SendJsonPDF(aHTTP: TIdHTTP; aIsTest: Boolean; const aToken, aPDF: string; aResponse: TStrings);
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
      aHTTP.Request.Clear;
      aHTTP.HandleRedirects := true;
      aHTTP.Request.BasicAuthentication := false;
      aHTTP.Request.ContentType := 'application/json';
      aHTTP.Request.CustomHeaders.FoldLines := false;
      aHTTP.Request.CustomHeaders.Values['Authorization'] := 'Bearer ' + aToken;
      mRequestBodyStream.WriteString(Format('{ "document": "%s", "contentType": "application/pdf"}',[aPDF]));
      s := aHTTP.Post('https://intertek.test.tilkal.net/api/documents', mRequestBodyStream);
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
  mPDFasBase64: TStringlist;
  mReponseSendPDF: TStringlist;
  mBearerToken: string;
  mIsTest: Boolean;
  I: Integer;
begin
  mAuthorization:= TStringlist.Create;
  mReponseSendPDF:= TStringlist.Create;
  mPDFasBase64:= TStringlist.Create;
  try
    if not ProbeData.LadeHoneytraceForTilkal
    then exit;

    Protokoll.ProtokollStart();
    ProbeData.qrHoneytrace.First;
    while not ProbeData.qrHoneytrace.Eof
    do begin
      try
        try
          Protokoll.AddProtokollEintrag(Format('Datei "%s" wird vorbereitet',[ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString]));
          mIsTest := (THoneytraceModus(ProbeData.qrHoneytrace.FieldByName('Honeytrace').AsInteger) = htmCreateTest);
          GetAuthorization(mIsTest,mAuthorization);
          mPDFasBase64.Text := TRTLBase64.Encode(ProbeData.qrHoneytrace.FieldByName('PB_PDF').AsBytes);
          // Das Bearer-Token bei Tilkal funktioniert nur ohne Zeilenumbrüche.
          mBearerToken  := '';
          for I := 0 to mPDFasBase64.Count - 1
          do mBearerToken := mBearerToken + mPDFasBase64[i];

          mBearerToken := StrRemoveChars(mBearerToken,[#13,#10]);

          SendJsonPDF(PdfHTTP,
                      mIsTest,
                      mAuthorization.Values[cAccessToken],
                      mBearerToken,
                      mReponseSendPDF);

          ProbeData.U_HoneytraceResponseFields(ProbeData.qrHoneytrace.FieldByName('ID').AsInteger,
                                               mReponseSendPDF.Values[cID],
                                               mReponseSendPDF.Values[cHash]
                                               );
          Protokoll.AddProtokollEintrag(Format('Datei "%s" ist versendet',[ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString]));
        except
//          on E: ELadisException
//          do Protokoll.AddFehlerEintrag(Format('Datei "%s"'+#13#10+E.Message,[ProbeData.qrHoneytrace.FieldByName('PB_PDF_NAME').AsString]));

          on E: Exception
          do begin
            Protokoll.AddFehlerEintrag(E.Message);
            // Wenn eine Exception bis hierher durchkommt, kann abgebrochen werden.
            break;
          end;
        end;
      finally
        ProbeData.qrHoneytrace.Next;
      end;
    end;//while
    Protokoll.ProtokollEnde();
  finally
    mPDFasBase64.Free;
    mAuthorization.Free;
    mReponseSendPDF.Free;
  end;
end;

// https://tilkal-intertek-test.auth.eu-central-1.amazoncognito.com/oauth2/token

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{ TTilkalSync }

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTilkalSync **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTilkalSync.DoSynchronize;
begin
  inherited;

end;

end.































