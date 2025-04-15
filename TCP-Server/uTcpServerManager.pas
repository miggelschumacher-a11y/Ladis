unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage, IdContext,uLkJson, uClientList ;

type
  TTcpServerManager = class(TTcpManager)
  public
    constructor Create(aWinHandle: THandle);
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
var
  mJSON: TlkJSONobject;
begin
   mJSON:= TlkJSONobject.Create;
  try
    mJSON.Add(cJSON_MessageKategorie,Integer(TMessageKategorie.mkgServerPingToClient));
    mJSON.Add(cJSON_HostIP, HostIP);
    mJSON.Add(cJSON_HostPort, ServerPort);
    TcpData.Senden(mJSON,
                   aClient.IP,
                   aClient.Port,
                   HostIP,
                   ServerPort
                   );
  finally
    mJSON.Free;
  end;
end;



end.
