unit dServerTCP;

interface

uses
  System.SysUtils, System.Classes, IdContext, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdCustomTCPServer, IdTCPServer, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, Web.Win.Sockets;

type
  TServerTCP = class(TDataModule)
    Client: TIdTCPClient;
    Server: TIdTCPServer;
    IO: TIdIOHandlerStack;
    TcpServer1: TTcpServer;
    TcpClient1: TTcpClient;
    procedure TcpServer1Accept(Sender: TObject; ClientSocket: TCustomIpClient);
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

procedure TServerTCP.TcpServer1Accept(Sender: TObject; ClientSocket: TCustomIpClient);
var
  s: array[0..499] of char;
begin
  FillChar(s,Length(s),0);
  ClientSocket.ReceiveBuf(s,Length(s));
  FillChar(s,Length(s),0);
end;

end.

