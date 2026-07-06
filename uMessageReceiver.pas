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
    fInfo: TStringlist;
  protected
    procedure DefaultMessageReceiverPrc(var aMsg: TMessage);
  public
    constructor CreateMessageReceiver(aMessageReceiverPrc: TMessageReceiverPrc = nil);
    destructor Destroy; override;
    property MsgReceiver: THandle read fMsgReceiver;
    property Info: TStringlist read fInfo write fInfo;
  end;


implementation

uses
  Typen;

{
************************************************************************************************************************************************************************************************************************************************* TMessageReceiver *************************************************************************************************************************************************************************************************************************************************
}
constructor TMessageReceiver.CreateMessageReceiver(aMessageReceiverPrc: TMessageReceiverPrc = nil);
begin
  inherited Create(nil);
  if Assigned(aMessageReceiverPrc)
  then fMessageReceiverPrc := aMessageReceiverPrc
  else fMessageReceiverPrc := DefaultMessageReceiverPrc;

  fMsgReceiver := AllocateHWnd(fMessageReceiverPrc);
  fInfo := TStringlist.Create;
end;

destructor TMessageReceiver.Destroy;
begin
  fInfo.Free;
  DeallocateHWnd(fMsgReceiver);
  inherited Destroy;
end;



procedure TMessageReceiver.DefaultMessageReceiverPrc(var aMsg: TMessage);
begin
  if(aMsg.Msg = cMsgInfo)
  then begin
    if(aMsg.LParam = Integer(TInfoTyp.Fehler))
    then Info.Add('Fehler');

    Info.AddStrings(TStringlist(Integer(aMsg.WParam)));
  end;
end;

end.
