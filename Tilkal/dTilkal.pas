unit dTilkal;

interface

uses
  System.SysUtils, System.Classes, Web.Win.Sockets, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdContext, IdCustomTCPServer, IdTCPServer,
  IDSync, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, IdHTTP, Web.HTTPApp, Web.HTTPProd, IdSimpleServer, IdIOHandlerStream, IdSSL, IdSSLOpenSSL,
  dProbe, uProtokoll;

type
  TTilkalSync = class(TIDSync)
  protected
    procedure DoSynchronize; override;
  end;

  TTilkatData = class(TDataModule)
      HTTP: TIdHTTP;
      IdSSLIOHandlerSocketOpenSSL1: TIdSSLIOHandlerSocketOpenSSL;
    procedure Post;
    procedure TestPost;
    procedure srvTilkalExecute(AContext: TIdContext);
    procedure srvTilkalConnect(AContext: TIdContext);
    procedure srvTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure IdServerIOHandlerStack1Status(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure cliTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    const
      cAccessToken = 'access_token';
      cExpiresIn = 'expires_in';
      cTokenType = 'token_type';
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
    procedure SendPDF(aIsTest: Boolean; const aToken, aPDF: string; aResponse: TStrings);
    property ProbeData: TProbeData read fProbeData write fProbeData;
    property Protokoll: TProtokoll read fProtokoll write fProtokoll;
  end;


implementation

uses
  uException, uLkJSON, uHoneytrace, uBase64, IdAuthentication, uEmail, uDatei;


{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTilkatData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTilkatData.cliTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;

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
      Http.Request.Clear;
      Http.Request.BasicAuthentication := true;
      Http.Request.ContentType := 'application/x-www-form-urlencoded';
      Http.Request.Username := GetClientID(aIsTest);
      Http.Request.Password := GetPassword(aIsTest);
      s := Http.Post(GetAuthURL(aIsTest),mRequestBody);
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

procedure TTilkatData.IdServerIOHandlerStack1Status(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;

procedure TTilkatData.Post;
var
  RequestBody: TStringStream;
  ResponseBody: string;
begin
  HTTP.Request.Accept := 'application/json';
  HTTP.Request.ContentType := 'application/json';
//  RequestBody := TStringStream.Create('{"日本語":42}', TEncoding.UTF8);
  RequestBody := TStringStream.Create('https://intertek.test.tilkal.net', TEncoding.UTF8);
  try
    try
      ResponseBody := HTTP.Post('https://intertek.test.tilkal.net/api/documents', RequestBody);
      WriteLn(ResponseBody);
      WriteLn('');
      WriteLn(HTTP.ResponseText);
    except
      on E: EIdHTTPProtocolException do
      begin
        WriteLn(E.Message);
        WriteLn('');
        WriteLn(E.ErrorMessage);
      end;
      on E: Exception do
      begin
        WriteLn(E.Message);
      end;
    end;
  finally
    RequestBody.Free;
    ReadLn;
  end;
end;

procedure TTilkatData.SendPDF(aIsTest: Boolean; const aToken, aPDF: string; aResponse: TStrings);
var
  mJSON: TStringList;
  mIdAuthentication: TIdAuthentication;
begin
  aResponse.Clear;
  mIdAuthentication:= TIdAuthentication.Create;
  mJSON:= TStringList.Create;
//  mRequestBody:= TStringlist.Create;
  try
    //mIdAuthentication.AuthParams.AddValue('Authorization',);
    try
      mJSON.Add('{');
      mJSON.Add('"document":'+aPDF);
  //    mJSON.Add('"contentType": application/json');
      mJSON.Add('}');

  //    mRequestBody.Values['grant_type'] := 'client_credentials';
  //    mRequestBody.Values['scope'] := GetScope(aIsTest);
      Http.Request.Clear;
  //    Http.Request.Authentication. := TIdAuthentication. .BasicAuthentication := true;
      Http.Request.ContentType := 'application/json';
      Http.Request.Username := GetClientID(aIsTest);
      Http.Request.Password := GetPassword(aIsTest);
      //  https://entity.network.tilkal.com/api/documents
      //https://intertek.test.tilkal.net/api/documents
    except
      on E:Exception
      do raise ELadisException.Create(E.Message);
    end;
  finally
    mIdAuthentication.Free;
    mJSON.Free;
  end;
  {
2 "id": "<the document id>",
3 "hash": "<the document fingerprint>"
4 }
end;

procedure TTilkatData.SendToTilkal;
var
  mAuthorization,
  mReponseSendPDF: TStringlist;
  s: string;
  mIsTest: Boolean;
begin
  mAuthorization:= TStringlist.Create;
  mReponseSendPDF:= TStringlist.Create;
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
          mReponseSendPDF.Text := TRTLBase64.Encode(ProbeData.qrHoneytrace.FieldByName('PB_PDF').AsBytes);
          mReponseSendPDF.SaveToFile('PDF_Base64.text');
    //      SendPDF(mIsTest,
    //              mAuthorization.Values[cAccessToken],
    //              TRTLBase64.Encode(ProbeData.qrHoneytrace.FieldByName('PB_PDF').AsBytes),
    //              mReponseSendPDF);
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
    mAuthorization.Free;
    mReponseSendPDF.Free;
  end;
end;

procedure TTilkatData.srvTilkalConnect(AContext: TIdContext);
begin
    AContext.Connection.IOHandler.WriteLn('Conectado');//Sends a message to the client
  //If at least a client is connected to the server, then the server can communicate
  //Enables the Send button and the edit box
//  TThread.Queue(nil, UpdateButtons);
end;

procedure TTilkatData.srvTilkalExecute(AContext: TIdContext);
var
  s: string;
begin
  s := AContext.Connection.Socket.ReadLn;
  s := s + '';
end;

procedure TTilkatData.srvTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;

procedure TTilkatData.TestPost;
var
  RequestBody: TStringStream;
  ResponseBody: string;
begin
  HTTP.Request.Accept := 'application/json';
  HTTP.Request.ContentType := 'application/json';
  RequestBody := TStringStream.Create('{"日本語":42}', TEncoding.UTF8);
  try
    try
      ResponseBody := HTTP.Post('https://httpbin.org/post', RequestBody);
      WriteLn(ResponseBody);
      WriteLn(HTTP.ResponseText);
    except
      on E: EIdHTTPProtocolException do
      begin
        WriteLn(E.Message);
        WriteLn(E.ErrorMessage);
      end;
      on E: Exception do
      begin
        WriteLn(E.Message);
      end;
    end;
    ReadLn;
  finally
    RequestBody.Free;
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
























