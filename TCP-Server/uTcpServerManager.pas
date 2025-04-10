unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage;

type
  TTcpServerMessage = class(TTcpMessage, ITcpMessage)
  end;

  TTcpServerManager = class(TTcpManager, ITcpManager)
  public
    procedure Init; stdcall;
  end;


implementation

uses
  uMessages, uLkJson;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpServerManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTcpServerManager.Init;
begin
  TCPData.Server.DefaultPort := HostPort;
  TCPData.Server.Active := true;
  SendMessage(WinHandle,
              cOnIPaddress,
              Integer(Pointer(HostIP)),
              0);
  SendMessage(WinHandle,
              cOnPort,
              Integer(Pointer(TCPData.Server.DefaultPort)),
              0);
end;



end.
