unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage, IdContext;

type
  TTcpServerManager = class(TTcpManager)
  public
    procedure Init; stdcall;
  end;


implementation

uses
  IdSocketHandle, uMessages, uLkJson, IdGlobal;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpServerManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TTcpServerManager.Init;
var mIdSocketHandle: TIdSocketHandle;
begin
  TCPdata.Server.Active := false;
  TCPdata.Server.DefaultPort := HostPort;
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
