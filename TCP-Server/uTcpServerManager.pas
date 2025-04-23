unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage, IdContext,uLkJson, uClientList, uBasisThreads;

type
  TTcpServerManager = class(TTcpManager)
  public
    constructor Create(aWinHandle: THandle);
    procedure Init; stdcall;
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
  TCPdata.Server.OnConnect := TcpData.ServerOnConnect;
  TCPdata.Server.OnDisconnect := TcpData.ServerOnDisConnect;
  HostIP := TcpData.GetIP_of_PC(GetLocalComputerName);
  fThread := TTcpThread.Create();
  fThread.SuspendWork();
  fThread.Priority := tpNormal;
  fThread.onExecute := TCPdata.DoTicker;
  fThread.ContinueWork();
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


end.
