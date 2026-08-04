unit uProbenAnalyseThread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads,System.Generics.Collections, SyncObjs, uProbeManager, uProbenAnalyse;

type
  TProbenAnalyseThread = class(TBasisThread)
  private
    type
      TData = class(TObject)
      public
        fProbenAnalyseListe: TProbenAnalysenListe;
      end;

  private
      fDataList: TObjectList<TData>;
    class var
      fLock: TCriticalSection;
      fStaticLock: TCriticalSection;
      fStaticThread: TProbenAnalyseThread;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SaveProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe);
    class property StaticLock: TCriticalSection read fStaticLock write fStaticLock;
    /// <summary>
    /// Statischer (globaler) Thread
    /// </summary>
    class property StaticThread: TProbenAnalyseThread read fStaticThread write fStaticThread;
  end;

implementation

{ TThreadProbenAnalyse }

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalyseThread *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalyseThread.Create;
begin
  inherited Create;
  fDataList := TObjectList<TData>.Create();
end;

destructor TProbenAnalyseThread.Destroy;
begin
  FreeAndNil(fDataList);
  inherited Destroy;
end;

procedure TProbenAnalyseThread.ExecutePrim;
begin
  try
    while fDataList.Count > 0 do
    begin
      TProbenAnalyseThread.StaticLock.Acquire;
      try
        try
          TProbeManager.StaticSpeicherProbenAnalyse(fDataList.First.fProbenAnalyseListe);
        finally
          fDataList.Delete(0);
        end;
      finally
        TProbenAnalyseThread.StaticLock.Release;
      end;
    end;
  finally
    SuspendWork;
  end;
end;

procedure TProbenAnalyseThread.SaveProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe);
var
  mData: TData;
  i: integer;
begin
  mData:= TData.Create;
  mData.fProbenAnalyseListe := TProbenAnalysenListe.Create;

  TProbenAnalyseThread.StaticLock.Acquire;
  try
    for I := 0 to aProbenAnalyseListe.Count-1
    do mData.fProbenAnalyseListe.Add(aProbenAnalyseListe[i]);

    fDataList.Add(mData);
  finally
    TProbenAnalyseThread.StaticLock.Release;
  end;

  ContinueWork;
end;

initialization
  TProbenAnalyseThread.StaticLock := TCriticalSection.Create;
  TProbenAnalyseThread.StaticThread := TProbenAnalyseThread.Create;

finalization
  if Assigned(TProbenAnalyseThread.StaticThread)
  then begin
    TProbenAnalyseThread.StaticThread.DoTerminate;
    FreeAndNil(TProbenAnalyseThread.StaticThread);
  end;

  TProbenAnalyseThread.StaticLock.Free;

end.
