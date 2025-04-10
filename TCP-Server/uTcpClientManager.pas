unit uTcpClientManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,  uTcpManager, uTcpMessage;

type
  TTcpClientMessage = class(TTcpMessage, ITcpMessage)
  end;

  ITcpClientManager = interface(ITcpManager)
  end;

  TTcpClientManager = class(TTcpManager, ITcpClientManager)
  private
    fMitarbeiterNachname: string;
    fMitarbeiterNr: Integer;
    fMitarbeiterVorname: string;
    fClientIP: string;
  public
    constructor Create(aWinHandle: THandle);
    procedure Anmelden(aMitarbeitNr: Integer; const aVorname, aNachname: string; aPC_Nr: Integer);
    procedure MessageHeader(aJSON: TlkJSONobject); override;
    procedure Init; stdcall;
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
  ClientIP := TCPdata. GetIP_of_PC(GetLocalComputerName);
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
                   ClientPort
                    );
  finally
    mJSON.Free;
  end;
end;

procedure TTcpClientManager.Init;
begin
  TCPData.Server.DefaultPort := ClientPort;
  TCPData.Server.StartListening;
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
