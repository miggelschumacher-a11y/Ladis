unit uTcpClientManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson, uTcpManager, uTcpMessage, dTCP, uBasisThreads;

type

  TTcpClientManager = class(TTcpManager)
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
    fClientIP: string;
    fPC_Nr: Integer;
    procedure DoThreadExecute;
  public
    constructor Create(aWinHandle: THandle; const aClientIP: string = '');
    destructor Destroy; override;
    procedure Abmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure LifeSignToServer;
    procedure MessageHeader(aJSON: TlkJSONobject);
    procedure ReplyToServerPing(aJSONbase: TlkJSONbase);
    property MitarbeiterNachname: string read fMitarbeiterNachname write fMitarbeiterNachname;
    property MitarbeiterNr: Integer read fMitarbeiterNr write fMitarbeiterNr;
    property MitarbeiterVorname: string read fMitarbeiterVorname write fMitarbeiterVorname;
    property ClientIP: string read fClientIP write fClientIP;
    property PC_Nr: Integer read fPC_Nr write fPC_Nr;
  end;

var
  gTcpClientManager: TTcpClientManager;

implementation

uses
  JclSysInfo, uMessages;

{
  ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpClientManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpClientManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpClientManager.Create(aWinHandle: THandle; const aClientIP: string = '');
begin
  inherited Create(aWinHandle);
  if (Trim(aClientIP) = '')
  then ClientIP := TCPdata.GetIP_of_PC(GetLocalComputerName)
  else ClientIP := aClientIP;

  TCPdata.Server.Active := false;
  TCPdata.Server.OnExecute := TCPdata.ClientExecute;
  TCPdata.onReplyToServerPing := ReplyToServerPing;
  TCPdata.Server.DefaultPort := ClientPort;
  try
    TCPdata.Server.Active := true;
  except
    TCPdata.Server.Active := false;
  end;

  if TCPdata.Server.Active then
  begin
    fThread := TTcpThread.Create();
    fThread.OnExecute := DoThreadExecute;
    fThread.ContinueWork;
  end; // if
end;

destructor TTcpClientManager.Destroy;
begin
  if Assigned(fThread)
  then FreeAndNil(fThread);

  inherited Destroy;
end;

procedure TTcpClientManager.Abmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
var
  mJSON: TlkJSONobject;
begin
  mJSON := TlkJSONobject.Create();
  try
    MessageHeader(mJSON);
    mJSON.Add(cJSON_MessageKategorie, Integer(TMessageKategorie.mkgAbmelden));
    TCPdata.Senden(mJSON,
                   HostIP,
                   ServerPort,
                   ClientIP,
                   ClientPort,
                   cDisconnect);
  finally
    mJSON.Free;
  end;
end;

procedure TTcpClientManager.Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
var
  mJSON: TlkJSONobject;
begin
  MitarbeiterNr := aMitarbeitNr;
  MitarbeiterVorname := aVorname;
  MitarbeiterNachname := aNachname;
  PC_Nr := aPC_Nr;
  mJSON := TlkJSONobject.Create();
  try
    MessageHeader(mJSON);
    mJSON.Add(cJSON_MessageKategorie, Integer(TMessageKategorie.mkgAnmelden));
    TCPdata.Senden(mJSON,
                   HostIP,
                   ServerPort,
                   ClientIP,
                   ClientPort,
                   not cDisconnect);
  finally
    mJSON.Free;
  end;
end;

procedure TTcpClientManager.DoThreadExecute;
var
  mJSON: TlkJSONobject;
begin
  mJSON := TlkJSONobject.Create();
  try
    MessageHeader(mJSON);
    mJSON.Add(cJSON_MessageKategorie,Integer(TMessageKategorie.mkgClientLifeSign));
    TCPdata.Senden(mJSON,
                   HostIP,
                   ServerPort,
                   ClientIP,
                   ClientPort,
                   not cDisconnect);
  finally
    mJSON.Free;
  end;
end;

procedure TTcpClientManager.LifeSignToServer;
begin
//  fThread.ContinueWork;
  try
    DoThreadExecute
  finally
  //  fThread.SuspendWork;
  end;
end;

procedure TTcpClientManager.MessageHeader(aJSON: TlkJSONobject);
begin
  aJSON.Add(cJSON_PC_Nr, IntToStr(PC_Nr));
  aJSON.Add(cJSON_MitarbeiterNr, MitarbeiterNr);
  aJSON.Add(cJSON_Vorname, MitarbeiterVorname);
  aJSON.Add(cJSON_Nachname, MitarbeiterNachname);
  aJSON.Add(cJSON_ClientIP, ClientIP);
  aJSON.Add(cJSON_ClientPort, ClientPort);
end;

procedure TTcpClientManager.ReplyToServerPing(aJSONbase: TlkJSONbase);
var
  mJSON: TlkJSONobject;
begin
  mJSON := TlkJSONobject.Create;
  try
    mJSON.Add(cJSON_MessageKategorie,Integer(TMessageKategorie.mkgClientReplyToServerPing));
    mJSON.Add(cJSON_PC_Nr, PC_Nr);
    mJSON.Add(cJSON_ClientIP, ClientIP);
    TCPdata.Senden(mJSON,
                  TlkJSONstring(aJSONbase.Field[cJSON_HostIP]).Value,
                  StrToInt(TlkJSONstring(aJSONbase.Field[cJSON_HostPort]).Value),
                  ClientIP,
                  ClientPort,
                  not cDisconnect);
  finally
    mJSON.Free;
  end;
end;

end.
