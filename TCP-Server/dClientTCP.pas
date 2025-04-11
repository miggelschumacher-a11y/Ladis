unit dClientTCP;

interface

uses
  System.SysUtils, System.Classes, IdContext, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdCustomTCPServer, IdTCPServer,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, uLkJson, uTcpMessage, IdGlobal, Web.Win.Sockets;

type
  TClientTCP = class(TDataModule)
    Client: TIdTCPClient;
    Server: TIdTCPServer;
    IO: TIdIOHandlerStack;
    TcpServer1: TTcpServer;
    TcpClient1: TTcpClient;
    procedure TcpClient1Receive(Sender: TObject; Buf: PAnsiChar; var DataLen: Integer);
    procedure TcpServer1Listening(Sender: TObject);
    procedure TcpServer1Accept(Sender: TObject; ClientSocket: TCustomIpClient);
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
    fClientIP: string;
    fPC_Nr: Integer;
    procedure PrepSendData(aJSON: TlkJSONbase; aData: TStrings);
  public
    procedure Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
    procedure Init; stdcall;
    property MitarbeiterNachname: string read fMitarbeiterNachname write fMitarbeiterNachname;
    property MitarbeiterNr: Integer read fMitarbeiterNr write fMitarbeiterNr;
    property MitarbeiterVorname: string read fMitarbeiterVorname write fMitarbeiterVorname;
    property ClientIP: string read fClientIP write fClientIP;
    property PC_Nr: Integer read fPC_Nr write fPC_Nr;
  end;


implementation

uses
  JclStrings;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TClientTCP **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TClientTCP.Init;
begin
//  TCPData.Server.DefaultPort := ClientPort;
//  TCPData.Server.StartListening;
end;

procedure TClientTCP.PrepSendData(aJSON: TlkJSONbase; aData: TStrings);
var
  s: string;
  i: integer;
begin
  i :=  0;
  s := GenerateReadableText(aJSON, i);
  StrReplace(s,#13,'',[rfReplaceAll]);
  StrReplace(s,#10,'',[rfReplaceAll]);
  aData.Text := s;
end;

procedure TClientTCP.Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
var
  mSendList: TStringlist;
begin
  mSendList:= TStringlist.Create();
  try
    try
      Client.ConnectTimeout := 10000;
      Client.Host := aHostIP;
      Client.Port := aHostPort;
      Client.Connect;
      PrepSendData(aJSON, mSendList);
      Client.IOHandler.WriteRFCStrings(mSendList);
    except
      exit;
    end;
  finally
    mSendList.Free;
  end;
end;

procedure TClientTCP.TcpClient1Receive(Sender: TObject; Buf: PAnsiChar; var DataLen: Integer);
var
  s: string;
begin
  s := '';
  s := Buf;
end;

procedure TClientTCP.TcpServer1Accept(Sender: TObject; ClientSocket: TCustomIpClient);
var
  s: string;
begin
  s := '';
end;

procedure TClientTCP.TcpServer1Listening(Sender: TObject);
begin

end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.







