unit uTcpClientManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,  uTcpManager, uTcpMessage, uTCP, dClientTCP;

type

  TTcpClientManager = class(TTcpManager)
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
    fClientIP: string;
    fClientTCP: TClientTCP;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    procedure Abmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure MessageHeader(aJSON: TlkJSONobject); override;
    procedure Init; stdcall;
    property MitarbeiterNachname: string read fMitarbeiterNachname write fMitarbeiterNachname;
    property MitarbeiterNr: Integer read fMitarbeiterNr write fMitarbeiterNr;
    property MitarbeiterVorname: string read fMitarbeiterVorname write fMitarbeiterVorname;
    property ClientIP: string read fClientIP write fClientIP;
    property ClientTCP: TClientTCP read fClientTCP;
  end;

  var
    gTcpClientManager: TTcpClientManager;

implementation

uses
  JclSysInfo, uMessages;


{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpClientManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpClientManager.Create(aWinHandle: THandle);
begin
  inherited Create(aWinHandle);
  ClientIP := GetIP_of_PC(GetLocalComputerName);
  fClientTCP := TClientTCP.Create(nil);
  fClientTCP.Server.OnExecute := ServerExecute;
end;

destructor TTcpClientManager.Destroy;
begin
  FreeAndNil(fClientTCP);
  inherited Destroy;
end;

procedure TTcpClientManager.Abmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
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
    mJSON.Add('MessageKategorie',Integer(TMessageKategorie.mkgAbmelden));
    ClientTCP.Senden(mJSON,
                     HostIP,
                     HostPort,
                     ClientIP,
                     ClientPort);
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
    mJSON.Add('MessageKategorie',Integer(TMessageKategorie.mkgAnmelden));
    ClientTCP.Senden(mJSON,
                     HostIP,
                     HostPort,
                     ClientIP,
                     ClientPort);
  finally
    mJSON.Free;
  end;
end;

procedure TTcpClientManager.Init;
begin
  ClientTCP.Server.DefaultPort := ClientPort;
  ClientTCP.Server.StartListening;
end;

procedure TTcpClientManager.MessageHeader(aJSON: TlkJSONobject);
begin
  inherited MessageHeader(aJSON);
  aJSON.Add('ClientIP',ClientIP);
  aJSON.Add('MitarbeitNr',MitarbeiterNr);
  aJSON.Add('Vorname',MitarbeiterVorname);
  aJSON.Add('Nachname',MitarbeiterNachname);
end;



end.
