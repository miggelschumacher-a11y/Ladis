unit uTcpClientManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage;

type
  TTcpClientMessage = class(TTcpMessage, ITcpMessage)
  end;

  ITcpClientManager = interface(ITcpManager)
    function GetServerIP: string; stdcall;
  end;

  TTcpClientManager = class(TTcpManager, ITcpClientManager)
  public
    procedure Init; override; stdcall;
    function GetServerIP: string; stdcall;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************ TTcpClientManager *************************************************************************************************************************************************************************************************************************************************
}
function TTcpClientManager.GetServerIP: string;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

procedure TTcpClientManager.Init;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;



end.
