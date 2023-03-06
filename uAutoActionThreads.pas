unit uAutoActionThreads;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads, uAutoAction,
  SyncObjs, uAutoActionDB ;

type
  {{
  Es werden automatisch auszuführende Aktionen 
  sowohl aus der Datenbank als auch aus einer Textdatei verarbeitet.
  }
  TAutoActionThread = class(TBasisThread)
  private
    fAutoAction: TAutoAction;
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
      // Status in DB ändern
      fAutoActionDB.SetStatus(fAutoAction.ID, TAutoActionStatus.aasProcessing);
      SendMessage(Application.MainFormHandle, cOnAutoAction, Integer(fAutoAction),0);
      // Abbrechen falls der terminiert wurde
      if Terminated
      then break;
      fAutoActionDB.qrAction.Next;
    end;//while

    // 06.03.2023
    // Jetzt schauen, ob es Jobs in der Textdatei gibt
    // Derzeit sind in der Textdatei nur Rechnungs- beziehungsweise Gutschrifts-Nummern aus Lafaktu.
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;



end.
