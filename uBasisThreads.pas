unit uBasisThreads;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TThreadStatus = ( thrAngehalten, thrLaeuft );
  /// MS: 31.03.2020
  /// Laut Delphi-Hersteller sind die Methoden "Suspend" und "Resume" deprecated.
  /// Daher wird in dieser Klasse das "Anhalten" und das "Weitermachen"
  /// per Event gesteuert.
  /// Das Event wird über die Methoden "SuspendWork" und "ContinueWork" gesetzt.
  TBasisThread = class(TThread)
  private
    fEvent: THandle;
    fSendInfo: Boolean;
  protected
    fStatus: TThreadStatus;
    procedure ExecutePrim; virtual; abstract;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure ContinueWork;
    procedure DoTerminate; override;
    procedure Execute; override;
    procedure SuspendWork;
    property Status: TThreadStatus read fStatus;
    property SendInfo: Boolean read fSendInfo write fSendInfo;
  end;


implementation


{
*************************************************************************************************************************************************************************************************************************************************** TBasisThread ***************************************************************************************************************************************************************************************************************************************************
}
constructor TBasisThread.Create;
begin
  inherited Create(true);
  Priority := tpIdle;
  // Zum Anhalten (SuspendWork) bzw. zum Fortführen (ContinueWork)
  fEvent := CreateEvent(nil,true,true,'');
  SuspendWork;
  // Wird NUR hier verwendet. (Laut Delphi-Hersteller deprecated!)
  Resume;
end;

destructor TBasisThread.Destroy;
begin
  if not Terminated then
  begin
    Terminate;
    WaitFor;
  end;
end;

procedure TBasisThread.ContinueWork;
begin
  SetEvent(fEvent);
  fStatus := TThreadStatus.thrLaeuft;
end;

procedure TBasisThread.DoTerminate;
begin
  SuspendWork;
end;

procedure TBasisThread.Execute;
begin
  while not Terminated
  do begin
    if ( WaitForSingleObject( fEvent, INFINITE) = WAIT_OBJECT_0)
    and not Terminated
    then ExecutePrim;
  end;
end;

procedure TBasisThread.SuspendWork;
begin
  ResetEvent(fEvent);
  fStatus := TThreadStatus.thrAngehalten;
end;



end.
