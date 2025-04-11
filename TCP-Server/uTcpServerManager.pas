unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage, dServerTCP, IdContext;

type
  TTcpServerManager = class(TTcpManager)
  private
    fServerTCP: TServerTCP;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    procedure Init; stdcall;
    property ServerTCP: TServerTCP read fServerTCP write fServerTCP;
  end;


implementation

uses
  IdSocketHandle, uMessages, uLkJson, IdGlobal;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTcpServerManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpServerManager.Create(aWinHandle: THandle);
begin
  inherited Create(aWinHandle);
  fServerTCP := TServerTCP.Create(nil);
  fServerTCP.Server.OnExecute := ServerExecute;
end;

destructor TTcpServerManager.Destroy;
begin
  FreeAndNil(fServerTCP);
  inherited Destroy;
end;

procedure TTcpServerManager.Init;
var mIdSocketHandle: TIdSocketHandle;
begin
  ServerTCP.Server.Active := false;
  ServerTCP.Server.DefaultPort := HostPort;
  ServerTCP.Server.Active := true;
//  ServerTCP.TcpServer1.Active := false;
//  ServerTCP.TcpServer1.LocalPort := IntToStr(HostPort);
//  ServerTCP.TcpServer1.Active := true;
//  mIdSocketHandle := TCPData.Server.Bindings.Add();
//  mIdSocketHandle.IP := '127.0.0.1';
//  mIdSocketHandle.Port := 51021;
  SendMessage(WinHandle,
              cOnIPaddress,
              Integer(Pointer(HostIP)),
              0);
  SendMessage(WinHandle,
              cOnPort,
              Integer(Pointer(ServerTCP.Server.DefaultPort)),
              0);
end;



end.
