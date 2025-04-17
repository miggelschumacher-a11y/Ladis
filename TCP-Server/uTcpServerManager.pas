unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage, IdContext,uLkJson, uClientList, uBasisThreads;

type
  TTcpServerManager = class(TTcpManager)
  private
    procedure DoThreadExecute;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    procedure Init; stdcall;
    procedure SendServerPingToClient(aClient: TClient);
  end;


implementation

uses
  IdSocketHandle, uMessages, IdGlobal,JclSysInfo, dTCP;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpServerManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpServerManager.Create(aWinHandle: THandle);
begin
  inherited Create(aWinHandle);
  TCPdata.onSendServerPingToClient := SendServerPingToClient;
  HostIP := TcpData.GetIP_of_PC(GetLocalComputerName);
  fThread := TTcpThread.Create();
//  fThread.Priority := tpNormal;
  fThread.onExecute := TCPdata.DoTicker;
  fThread.ContinueWork();
end;

destructor TTcpServerManager.Destroy;
begin
  if Assigned(fThread)
  then FreeAndNil(fThread);

  inherited Destroy;
end;

procedure TTcpServerManager.DoThreadExecute;
var
  s: integer;
begin
  s :=  0;
end;

procedure TTcpServerManager.Init;
var mIdSocketHandle: TIdSocketHandle;
begin
  TCPdata.Server.Active := false;
  TCPdata.Server.DefaultPort := ServerPort;
  TCPdata.Server.OnExecute := TCPdata.ServerExecute;
  TCPdata.Server.Active := true;
  SendMessage(WinHandle,
              cOnIPaddress,
              Integer(Pointer(HostIP)),
              0);
  SendMessage(WinHandle,
              cOnPort,
              Integer(Pointer(TCPdata.Server.DefaultPort)),
              0);
end;

procedure TTcpServerManager.SendServerPingToClient(aClient: TClient);
begin
  if not TcpData.PingClient(aClient.IP,
                            aClient.Port)
  then TcpData.DoAbmelden(aClient,
                          Format('Konnte keine Verbindung zu Ladis-Instanz von %s %s aufbauen.'+#13+#10+'Aus Liste entfernt',
                                 [ TlkJSONstring(aClient.Message.Field[cJSON_Vorname]).Value
                                  ,TlkJSONstring(aClient.Message.Field[cJSON_Nachname]).Value]));
end;


end.
