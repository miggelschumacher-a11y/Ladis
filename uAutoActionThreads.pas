unit uAutoActionThreads;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads, uAutoAction,
  SyncObjs, uAutoActionDB;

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
    fLock: TCriticalSection;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(aMitarbeiterNr: Integer); reintroduce;
    destructor Destroy; override;
  end;


implementation

uses
  Typen, uLafaktu, JclStrings, DateUtils, System.IOUtils, uException;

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
  fLock:= TCriticalSection.Create;
end;

destructor TAutoActionThread.Destroy;
begin
  FreeAndNil(fAutoActionDB);
  FreeAndNil(fAutoAction);
  FreeAndNil(fLock);
  inherited Destroy;
end;

procedure TAutoActionThread.ExecutePrim;
begin
  try
    fLock.Enter;
    try
      fAutoActionDB.LadeMitarbeiterActions(fMitarbeiterNr, TAutoActionStatus.aasToDo);
    finally
      fLock.Release;
    end;
    fLock.Enter;
    try
      // Alle Daten aus der Query abarbeiten.
      while (not fAutoActionDB.qrAction.Eof)
      do begin
        // Abbrechen falls terminiert wurde
        if Terminated
        then exit;

        fAutoActionDB.FuellAutoAction(fAutoAction);
        // Status in DB ändern
        fAutoActionDB.SetStatus(fAutoAction.ID, TAutoActionStatus.aasProcessing);
        SendMessage(Application.MainFormHandle, cOnAutoAction, Integer(fAutoAction),0);

        fAutoActionDB.qrAction.Next;
      end;//while
    finally
      fLock.Release;
    end;
  except
    on E : EConnectionErrorDB
    // Die Verbindungsfehler zur DB kommen immer wieder vor.
    // Es liegt meistens an Timeouts.
    // Etwas warten und dann nochmal versuchen
    do Sleep(200);

    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;



end.
