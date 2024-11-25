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
    procedure Init; override; stdcall;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************ TTcpServerManager *************************************************************************************************************************************************************************************************************************************************
}
procedure TTcpServerManager.Init;
begin
//  TCPdata.Server

  { TODO -cTCP-Server : Server-IP in DB schreiben }
end;



end.
