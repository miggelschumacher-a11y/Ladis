unit uTcpServerManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uTcpManager, uTcpMessage, IdContext,uLkJson ;

type
  TTcpServerManager = class(TTcpManager)
  public
    procedure Init; stdcall;
    procedure MessageHeader(aJSON: TlkJSONobject);
  end;


implementation

uses
  IdSocketHandle, uMessages, IdGlobal, dTCP;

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

procedure TTcpServerManager.MessageHeader(aJSON: TlkJSONobject);
begin
//  aJSON.Add(cJSON_PC_Nr,IntToStr(PC_Nr));
//  aJSON.Add(cJSON_MitarbeiterNr,MitarbeiterNr);
//  aJSON.Add(cJSON_Vorname,MitarbeiterVorname);
//  aJSON.Add(cJSON_Nachname,MitarbeiterNachname);
end;



end.
