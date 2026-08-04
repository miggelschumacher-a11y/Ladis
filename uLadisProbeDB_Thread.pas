unit uLadisProbeDB_Thread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads,System.Generics.Collections, SyncObjs, Typen, uProbeManager;

type
  TLadisProbeDB_Thread = class(TBasisThread)
  private
    type
      TData = class(TObject)
      public
        fLadisProbe: ProbenType;
      end;

  private
      fDataList: TObjectList<TData>;
    class var
      fStaticThread: TLadisProbeDB_Thread;
      fLock: TCriticalSection;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SaveLadisProbe(Value: ProbenType);
    class property StaticLock: TCriticalSection read fLock write fLock;
    /// <summary>
    /// Statischer (globaler) Thread
    /// </summary>
    class property StaticThread: TLadisProbeDB_Thread read fStaticThread write fStaticThread;
  end;


implementation

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TLadisProbeDB_Thread *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TLadisProbeDB_Thread.Create;
begin
  inherited Create;
  fDataList := TObjectList<TData>.Create();
end;

destructor TLadisProbeDB_Thread.Destroy;
begin
  FreeAndNil(fDataList);
  inherited Destroy;
end;

procedure TLadisProbeDB_Thread.ExecutePrim;
begin
  try
    while fDataList.Count > 0 do
    begin
      try
        TProbeManager.StaticSpeicherProbeDB(fDataList.First.fLadisProbe);
      finally
        fDataList.Delete(0);
      end;
    end;
  finally
    SuspendWork;
  end;
end;

procedure TLadisProbeDB_Thread.SaveLadisProbe(Value: ProbenType);
var
  mData: TData;
begin
  TLadisProbeDB_Thread.StaticLock.Acquire;
  try
    mData:= TData.Create;
    mData.fLadisProbe := Value;
    fDataList.Add(mData);
  finally
    TLadisProbeDB_Thread.StaticLock.Release;
  end;
  ContinueWork;
end;

initialization
  TLadisProbeDB_Thread.StaticThread := TThreadLadisProbeDB.Create;
  TThreadLadisProbeDB.StaticLock := TCriticalSection.Create;

finalization
  if Assigned(TLadisProbeDB_Thread.StaticThread)
  then begin
    TLadisProbeDB_Thread.StaticThread.DoTerminate;
    FreeAndNil(TLadisProbeDB_Thread.StaticThread);
  end;

  TLadisProbeDB_Thread.StaticLock.Free;

end.
