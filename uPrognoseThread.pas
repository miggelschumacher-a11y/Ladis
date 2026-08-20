unit uPrognoseThread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads, Typen, System.Generics.Collections, SyncObjs, uPrognose, uProbe;

type
  TPrognoseThread = class(TBasisThread)
  private
    type
      TData = class(TObject)
      public
        fProbe: TProbe;
        fAnwenderNr: Integer;
        fMitProtokoll: Boolean;
        constructor Create;
        destructor Destroy; override;
      end;

  private
      fDataList: TObjectList<TData>;
    class var
      fStaticLock: TCriticalSection;
      fStaticThread: TPrognoseThread;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure DoPrognose(aLadisProbe: ProbenType; aAnwenderNr: Integer; aMitProtokoll: Boolean);
    class property StaticLock: TCriticalSection read fStaticLock write fStaticLock;
    /// Statischer (globaler) Thread
    class property StaticThread: TPrognoseThread read fStaticThread write fStaticThread;
  end;


implementation

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognoseThread ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognoseThread.Create;
begin
  inherited Create;
  fDataList := TObjectList<TData>.Create();
end;

destructor TPrognoseThread.Destroy;
begin
  FreeAndNil(fDataList);
  inherited Destroy;
end;

procedure TPrognoseThread.DoPrognose(aLadisProbe: ProbenType; aAnwenderNr: Integer; aMitProtokoll: Boolean);
var
  mData: TData;
begin
  TPrognoseThread.StaticLock.Acquire;
  try
    mData:= TData.Create;
    mData.fProbe.LadisProbe := aLadisProbe;
    mData.fAnwenderNr := aAnwenderNr;
    mData.fMitProtokoll := aMitProtokoll;
    fDataList.Add(mData);
  finally
    TPrognoseThread.StaticLock.Release;
  end;
  ContinueWork;
end;

procedure TPrognoseThread.ExecutePrim;
begin
  try
    while fDataList.Count > 0 do
    begin
      TPrognoseThread.StaticLock.Acquire;
      try
        try
          TPrognose.StaticDoPrognose(fDataList.First.fProbe,
                                     fDataList.First.fAnwenderNr,
                                     fDataList.First.fMitProtokoll);
        finally
          fDataList.Delete(0);
        end;
      finally
        TPrognoseThread.StaticLock.Release;
      end;
    end;
  finally
    SuspendWork;
  end;
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognoseThread.TData *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognoseThread.TData.Create;
begin
  inherited Create;
  fProbe := TProbe.Create();
end;

destructor TPrognoseThread.TData.Destroy;
begin
  FreeAndNil(fProbe);
  inherited Destroy;
end;

initialization
  TPrognoseThread.StaticLock := TCriticalSection.Create;
  TPrognoseThread.StaticThread := TPrognoseThread.Create;

finalization
  if Assigned(TPrognoseThread.StaticThread)
  then begin
    TPrognoseThread.StaticThread.DoTerminate;
    FreeAndNil(TPrognoseThread.StaticThread);
  end;

  TPrognoseThread.StaticLock.Free;

end.
