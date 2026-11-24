unit uBasisThreads;

interface

uses
  SysUtils, Windows, Messages, Classes;

type
  TThreadStatus = ( thrAngehalten, thrLaeuft );
  /// MS: 31.03.2020
  /// Laut Delphi-Hersteller sind die Methoden "Suspend" und "Resume" deprecated.
  /// Daher wird in dieser Klasse das "Anhalten" und das "Weitermachen"
  /// per Event gesteuert.
  /// Das Event wird �ber die Methoden "SuspendWork" und "ContinueWork" gesetzt.
  TBasisThread = class(TThread)
  private
    fEvent: THandle;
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
  end;


implementation

uses ActiveX;

{
*************************************************************************************************************************************************************************************************************************************************** TBasisThread ***************************************************************************************************************************************************************************************************************************************************
}
constructor TBasisThread.Create;
begin
  inherited Create(true);
  CoInitializeEx(nil,COINIT_MULTITHREADED);
  Priority := tpLowest;
  // Zum Anhalten (SuspendWork) bzw. zum Fortf�hren (ContinueWork)
  fEvent := CreateEvent(nil,true,true,nil);
  SuspendWork;
  // Wird NUR hier verwendet. (Laut Delphi-Hersteller deprecated!)
  Resume;
end;

destructor TBasisThread.Destroy;
begin
  Terminate;
  SetEvent(fEvent); // Thread aus WaitForSingleObject aufwecken, sonst haengt WaitFor unbegrenzt
  WaitFor;
  CloseHandle(fEvent);
  CoUnInitialize();
  inherited;
end;

procedure TBasisThread.ContinueWork;
begin
  SetEvent(fEvent);
  fStatus := TThreadStatus.thrLaeuft;
end;

procedure TBasisThread.DoTerminate;
begin
  SuspendWork;
  Terminate;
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
