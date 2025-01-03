unit uPA_BasisThread;

interface

uses
  SysUtils, SyncObjs, Windows, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, uBasisThreads, uProbeManager, uProbenAnalysePA;

type
  TPA_BasisThread = class(TBasisThread)
  private
    fLock: TCriticalSection;
    fProbeManager: TProbeManager;
    fProbenAnalysePA_ThreadDataList: TProbenAnalysePA_ThreadDataList;
  protected
    procedure ExecutePrim; override;
    procedure DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData); virtual; abstract;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddData(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property Lock: TCriticalSection read fLock;
    property ProbenAnalysePA_ThreadDataList: TProbenAnalysePA_ThreadDataList read fProbenAnalysePA_ThreadDataList;
  end;


implementation

uses Typen, uPA_Thread, uPA_DelThread;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPA_BasisThread ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_BasisThread.Create;
begin
  inherited Create;
//  fWorking := CreateEvent(nil,true,true,nil);
  fProbeManager := TProbeManager.Create();
  fProbenAnalysePA_ThreadDataList := TProbenAnalysePA_ThreadDataList.Create();
  fLock := TCriticalSection.Create();
end;

destructor TPA_BasisThread.Destroy;
begin
  FreeAndNil(fLock);
  FreeAndNil(fProbenAnalysePA_ThreadDataList);
  FreeAndNil(fProbeManager);
  inherited Destroy;
end;

procedure TPA_BasisThread.AddData(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
var
  mThreadData: TProbenAnalysePA_ThreadData;
begin
  // Freigabe erfolgt mit dem Entfernen aus fProbenAnalysePA_ThreadDataList
  mThreadData:= TProbenAnalysePA_ThreadData.Create;
  mThreadData.ProbenAnalysePA_Liste.AddRange(aProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste);
  mThreadData.PruefAuftragDruckPI:= aProbenAnalysePA_ThreadData.PruefAuftragDruckPI;
  mThreadData.MessageWin:= aProbenAnalysePA_ThreadData.MessageWin;
  fProbenAnalysePA_ThreadDataList.Add(mThreadData);

  if (Status = TThreadStatus.thrAngehalten)
  then ContinueWork;
end;

procedure TPA_BasisThread.ExecutePrim;
begin
  try
    try
      TPA_DelThread.StaticWorking.Acquire;
      TPA_Thread.StaticWorking.Acquire;
      while (ProbenAnalysePA_ThreadDataList.Count > 0)
      do begin
        Lock.Acquire;
        try
          DoAction(ProbenAnalysePA_ThreadDataList.First);
        finally
          ProbenAnalysePA_ThreadDataList.Remove(ProbenAnalysePA_ThreadDataList.First);
          Lock.Release;
        end;
      end;//for

    finally
      TPA_Thread.StaticWorking.Release;
      TPA_DelThread.StaticWorking.Release;
      // Thread anhalten.
      SuspendWork;

      if Terminated
      then begin
        SendMessage(Application.MainFormHandle,
                    cWaitForThreadEnd,
                    Integer(PChar('')),
                    1);
      end;//if
    end;//finally
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TPA_BasisThread-> '+E.Message)),0);
  end;
end;


end.
