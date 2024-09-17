unit dTilkal;

interface

uses
  System.SysUtils, System.Classes, Web.Win.Sockets, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdContext, IdCustomTCPServer, IdTCPServer,
  IDSync, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdServerIOHandler, IdServerIOHandlerSocket, IdServerIOHandlerStack, IdHTTP, Web.HTTPApp, Web.HTTPProd, IdSimpleServer, IdIOHandlerStream, IdSSL, IdSSLOpenSSL;

type
  TTilkalSync = class(TIDSync)
  protected
    procedure DoSynchronize; override;
  public

  end;

  TTilkatData = class(TDataModule)
    HTTP: TIdHTTP;
    IdSSLIOHandlerSocketOpenSSL1: TIdSSLIOHandlerSocketOpenSSL;
    IdTCPClient1: TIdTCPClient;
    procedure Post();
    procedure TestPost();
    procedure IdServerIOHandlerStack1Status(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
    procedure cliTilkalStatus(ASender: TObject; const AStatus: TIdStatus; const AStatusText: string);
  private
  public
    procedure SendPDF;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTilkatData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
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
//      ResponseBody := HTTP.Post('https://intertek.test.tilkal.net/api/documents', RequestBody);
//      WriteLn(ResponseBody);
//      WriteLn('');
//      WriteLn(HTTP.ResponseText);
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
   const cHost = 'https://intertek.test.tilkal.net/api/documents';

//const cPort = 30000;
//  const cPort = 0;
var
  I: Integer;
  mPara: TStringList;
  s: string;
begin
  try
    try
      Http.Request.ContentType := 'application/json';
      Http.Request.Username := 'michael.schumacher@intertek.com';
      Http.Request.Password := 'Milkyway4711!';
      Http.Request.CharSet := 'UTF-8';
      s := Http.Post(cHost,'C:\Temp\OUT-995\PI2408280043-PB2409030001 #1.pdf');
      //https://intertek-suppliers.test.tilkal.net/suite/auth/login
  //    https://entity.network.tilkal.com/api/documents
  // https://intertek.test.tilkal.net/api/documents
//    srvTilkal.Active := True;
//    srvTilkal.StartListening;
//
//    cliTilkal.Host := cHost;
//    cliTilkal.Port := cPort;
//  //   TIdContext(list[i]).Connection.IOHandler.WriteLn(str);//Sent
//    cliTilkal.Connect;
//    cliTilkal.Socket.WriteLn('Hallo');
//    srvTilkal.StopListening;

//    IdHTTP1.Request.Referer :=

   //   cliTilkal.Host := '';
  //    cliTilkal.Connect;
  //    cliTilkal.Socket.WriteLn('Hallo Welt!');
  //    cliTilkal.SendCmd
    except
      on E:Exception
      do begin
        raise Exception.Create(E.Message);
      end;
    end;
  finally
    mPara.Free;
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

