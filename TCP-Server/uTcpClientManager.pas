unit uTcpClientManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,  uTcpManager, uTcpMessage, uTCP;

type

  TTcpClientManager = class(TTcpManager)
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
    fClientIP: string;
  public
    constructor Create(aWinHandle: THandle);
    procedure Abmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure MessageHeader(aJSON: TlkJSONobject); override;
    property MitarbeiterNachname: string read fMitarbeiterNachname write fMitarbeiterNachname;
    property MitarbeiterNr: Integer read fMitarbeiterNr write fMitarbeiterNr;
    property MitarbeiterVorname: string read fMitarbeiterVorname write fMitarbeiterVorname;
    property ClientIP: string read fClientIP write fClientIP;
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
  TCPdata.Server.Active := false;
  TCPdata.Server.DefaultPort := ClientPort;
  TCPdata.Server.Active := true;
  TCPdata.Server.OnExecute := ServerExecute;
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
    TcpData.Senden(mJSON,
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
    TCPdata.Senden(mJSON,
                   HostIP,
                   HostPort,
                   ClientIP,
                   ClientPort);
  finally
    mJSON.Free;
  end;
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
