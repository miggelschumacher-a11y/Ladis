unit dClientTCP;

interface

uses
  System.SysUtils, System.Classes, IdContext, IdIOHandler, IdIOHandlerSocket, IdIOHandlerStack, IdCustomTCPServer, IdTCPServer,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, uLkJson, uTcpMessage, IdGlobal;

type
  TClientTCP = class(TDataModule)
    Client: TIdTCPClient;
    Server: TIdTCPServer;
    IO: TIdIOHandlerStack;
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
    fClientIP: string;
    fPC_Nr: Integer;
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

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TClientTCP **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TClientTCP.Init;
begin
//  TCPData.Server.DefaultPort := ClientPort;
//  TCPData.Server.StartListening;
end;

procedure TClientTCP.Senden(aJSON: TlkJSONobject; aHostIP: string; aHostPort: Integer; aClientIP: string; aClientPort: Integer);
var
  mSendList: TStringlist;
  i: integer;
  s: string;
  mSendBuffer: TIdBytes;
begin
  mSendList:= TStringlist.Create();
  try
//    Client.BoundIP := aHostIP;
//    Client.BoundPort := aHostPort;
//    Client.BoundIP := aClientIP;
//    Client.BoundPort := aClientPort;
    Client.ConnectTimeout := 10000;
    Client.Host := aHostIP;
    Client.Port := aHostPort;
    Client.Connect;
//    mSendList.Add(aJSON );
    i := 0;
    s := GenerateReadableText(aJSON , i);
    mSendList.Text := s;
    SetLength(mSendBuffer,Length(s));
    Move(s, mSendBuffer[0],Length(s));
//    IdGlobal.RawToBytesF(mSendBuffer,s,length(mSendBuffer));
//    Client.IOHandler.WriteRFCStrings(mSendBuffer,length(mSendBuffer));
    Client.IOHandler.WriteRFCStrings(mSendList)
  finally
    mSendList.Free;
  end;
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.





