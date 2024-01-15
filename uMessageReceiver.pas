unit uMessageReceiver;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TMessageReceiverPrc = procedure (var aMsg: TMessage) of object;
  {{
  Diese Klasse stellt ein unsichtbares Fenster dar, das lediglich zum Empfang von Nachrichten dient,
  und in Kompositionen mit anderen Klassen verwendet wird.
  }
  TMessageReceiver = class(TComponent)
  private
    fMessageReceiverPrc: TMessageReceiverPrc;
    fMsgReceiver: THandle;
  public
    constructor Create(aMessageReceiverPrc: TMessageReceiverPrc); reintroduce;
    destructor Destroy; override;
    property MsgReceiver: THandle read fMsgReceiver;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TMessageReceiver *************************************************************************************************************************************************************************************************************************************************
}
constructor TMessageReceiver.Create(aMessageReceiverPrc: TMessageReceiverPrc);
begin
  inherited Create(nil);
  fMessageReceiverPrc := aMessageReceiverPrc;
  fMsgReceiver := AllocateHWnd(aMessageReceiverPrc);
end;

destructor TMessageReceiver.Destroy;
begin
  DeallocateHWnd(fMsgReceiver);
  inherited Destroy;
end;



end.
