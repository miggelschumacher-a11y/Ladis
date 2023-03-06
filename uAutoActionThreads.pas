unit uAutoActionThreads;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads, uAutoAction,
  SyncObjs, uAutoActionDB ;

type
  TAutoActionThread = class(TBasisThread)
  private
    fAutoActionDB: TAutoActionDB;
    fMitarbeiterNr: Integer;
    fAutoAction: TAutoAction;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(aMitarbeiterNr: Integer); reintroduce;
    destructor Destroy; override;
  end;


implementation

uses
  Typen;

{
************************************************************************************************************************************************************************************************************************************************ TAutoActionThread *************************************************************************************************************************************************************************************************************************************************
}
constructor TAutoActionThread.Create(aMitarbeiterNr: Integer);
begin
  inherited Create;
  Priority := tpIdle;
  fMitarbeiterNr := aMitarbeiterNr;
  fAutoActionDB := TAutoActionDB.Create(nil);
  fAutoAction:= TAutoAction.Create;
end;

destructor TAutoActionThread.Destroy;
begin
  FreeAndNil(fAutoActionDB);
  FreeAndNil(fAutoAction);
  inherited Destroy;
end;

procedure TAutoActionThread.ExecutePrim;
begin
  try
    fAutoActionDB.LadeMitarbeiterActions(fMitarbeiterNr, TAutoActionStatus.aasToDo);
    // Alle Daten aus der Query abarbeiten.
    while (not fAutoActionDB.qrAction.Eof)
    do begin
      fAutoActionDB.FuellAutoAction(fAutoAction);
      fAutoActionDB.SetStatus(fAutoAction.ID, TAutoActionStatus.aasProcessing);
      SendMessage(Application.MainFormHandle, cOnAutoAction, Integer(fAutoAction),0);
      if Terminated
      then break;
      fAutoActionDB.qrAction.Next;
    end;//while
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;



end.
