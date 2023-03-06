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
end;

destructor TAutoActionThread.Destroy;
begin
  FreeAndNil(fAutoActionDB);
  inherited Destroy;
end;

procedure TAutoActionThread.ExecutePrim;
var
  mAutoAction: TAutoAction;
begin
  try
    mAutoAction:= TAutoAction.Create;
    with fAutoActionDB do
    try
      LadeMitarbeiterActions(fMitarbeiterNr, TAutoActionStatus.aasToDo);
      // Alle Daten aus der Query abarbeiten.
      while (not qrAction.Eof)
      do begin
        fAutoActionDB.FuellAutoAction(mAutoAction);
        fAutoActionDB.SetStatus(mAutoAction.ID, TAutoActionStatus.aasProcessing);
        SendMessage(Application.MainFormHandle, cOnAutoAction, Integer(mAutoAction),0);
        qrAction.Next;
      end;//while
    finally
      mAutoAction.Free;
      // Thread anhalten.
//      SuspendWork;
    end;
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;



end.
