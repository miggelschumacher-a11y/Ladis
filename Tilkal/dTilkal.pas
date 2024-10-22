unit dTilkal;

interface

uses
  System.SysUtils, System.Classes, Web.Win.Sockets, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdContext, IdCustomTCPServer, IdTCPServer,
  IDSync, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, IdHTTP, Web.HTTPApp, Web.HTTPProd, IdSimpleServer, IdIOHandlerStream, IdSSL, IdSSLOpenSSL
  ;

type
  TTilkalSync = class(TIDSync)
  protected
    procedure DoSynchronize; override;
  public

  end;

  TTilkatData = class(TDataModule)
    HTTP: TIdHTTP;
    IdSSLIOHandlerSocketOpenSSL1: TIdSSLIOHandlerSocketOpenSSL;
    procedure Post();
    procedure TestPost();
    procedure srvTilkalExecute(AContext: TIdContext);
    procedure srvTilkalConnect(AContext: TIdContext);
    procedure srvTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure IdServerIOHandlerStack1Status(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure cliTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
  public
    procedure SendPDF;
  end;


implementation


{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTilkatData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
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

procedure TTilkatData.cliTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;
procedure TTilkatData.IdServerIOHandlerStack1Status(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
var
  s: string;
begin
  s := AStatusText;
end;

// https://tilkal-intertek-test.auth.eu-central-1.amazoncognito.com/oauth2/token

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

procedure TTilkatData.SendPDF;
//const cHost = '127.0.0.1';
// const cHost = 'https://intertek.test.tilkal.net/api/documents';
// https://intertek.test.tilkal.net/
   const cEntity = 'intertek';
         cNetwork = 'intertek-test';
       //  cHost = 'https://' + cEntity + '.' + cNetwork +' .tilkal.com/api/documents';
         cClientID = '403uiok67vq318am9kcpsonftp';
         cPassword = 'fblgd91qui10afigvleaithlq7bb28djtrpr1pltfci82uptpj9';

//const cPort = 30000;
//  const cPort = 0;
var
  s: string;
  mRequestBody: TStringlist;
begin
  mRequestBody:= TStringlist.Create;
  try
    try
      mRequestBody.Values['grant_type'] := 'client_credentials';
      mRequestBody.Values['scope'] := 'intertek-test/user';
      Http.Request.Clear;
      Http.Request.BasicAuthentication := true;
      Http.Request.ContentType := 'application/x-www-form-urlencoded';
      Http.Request.Username := cClientID;
      Http.Request.Password := cPassword;
      s := Http.Post('https://tilkal-intertek-test.auth.eu-central-1.amazoncognito.com/oauth2/token',mRequestBody);
    except
      on E:Exception
      do begin
        raise Exception.Create(E.Message);
      end;
    end;
  finally
    mRequestBody.Free;
//    mPara.Free;
  end;
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{ TTilkalSync }

procedure TTilkalSync.DoSynchronize;
begin
  inherited;

end;

end.

