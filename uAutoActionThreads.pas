unit uAutoActionThreads;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads, uAutoAction,
  SyncObjs ;

type
  TAutoActionThread = class(TBasisThread)
  private
    fAktuelleAction: TAutoAction;
    fAutoActionList: TAutoActionList;
    fLock: TCriticalSection;
    fMitarbeiterNr: Integer;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(aMitarbeiterNr: Integer); reintroduce;
    destructor Destroy; override;
    procedure AddAction(aAction: TAutoAction);
    procedure RemoveAction(aAction: TAutoAction);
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
  Priority := tpLower;
  fMitarbeiterNr := aMitarbeiterNr;
  fAutoActionList := TAutoActionList.Create();
  fLock := TCriticalSection.Create();
  ContinueWork;
end;

destructor TAutoActionThread.Destroy;
begin
  FreeAndNil(fLock);
  FreeAndNil(fAutoActionList);
  inherited Destroy;
end;

procedure TAutoActionThread.AddAction(aAction: TAutoAction);
begin
  fLock.Enter;
  try
    fAutoActionList.Add(aAction);
  finally
    fLock.Leave;
  end;
end;

procedure TAutoActionThread.ExecutePrim;
begin
  try
    try
      // Alle Date nder Liste abarbeiten.
      while (fAutoActionList.Count > 0)
      do begin
        fLock.Enter;
        try
          fAktuelleAction := fAutoActionList[0];
        finally
          fLock.Leave;
        end;
      end;//while

      RemoveAction(fAktuelleAction);
    finally
      // Thread anhalten.
      SuspendWork;
    end;
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;

procedure TAutoActionThread.RemoveAction(aAction: TAutoAction);
begin
  fLock.Enter;
  try
    fAutoActionList.Remove(aAction);
  finally
    fLock.Leave;
  end;
end;



end.
