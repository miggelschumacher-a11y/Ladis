unit dServerTCP;

interface

uses
  System.SysUtils, System.Classes, IdContext, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdCustomTCPServer, IdTCPServer, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient;

type
  TServerTCP = class(TDataModule)
    Client: TIdTCPClient;
    Server: TIdTCPServer;
    IO: TIdIOHandlerStack;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.

