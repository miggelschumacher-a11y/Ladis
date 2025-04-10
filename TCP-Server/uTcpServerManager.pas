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
  IdSocketHandle, uMessages, uLkJson;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpServerManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTcpServerManager.Init;
var mIdSocketHandle: TIdSocketHandle;
begin
  TCPData.Server.Active := false;
  TCPData.Server.DefaultPort := HostPort;
  TCPData.Server.Active := true;
//  mIdSocketHandle := TCPData.Server.Bindings.Add();
//  mIdSocketHandle.IP := '127.0.0.1';
//  mIdSocketHandle.Port := 51021;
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
