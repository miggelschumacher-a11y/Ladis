unit uPA_Thread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads,SyncObjs, uProbenAnalysePA, uProbeManager;

type
  TPA_Thread = class(TBasisThread)
  private
    fLock: TCriticalSection;
    fBenutzerNr: Integer;
    fProbeManager: TProbeManager;
    fProbenAnalysePA_ThreadDataList: TProbenAnalysePA_ThreadDataList;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(ABenutzerNr: Integer);
    destructor Destroy; override;
    procedure AddData(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property Lock: TCriticalSection read fLock;
    property ProbenAnalysePA_ThreadDataList: TProbenAnalysePA_ThreadDataList read fProbenAnalysePA_ThreadDataList;
  end;


implementation

uses Typen;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPA_Thread **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_Thread.Create(ABenutzerNr: Integer);
begin
  inherited Create;
  fProbeManager := TProbeManager.Create();
  fBenutzerNr := aBenutzerNr;
  fProbenAnalysePA_ThreadDataList := TProbenAnalysePA_ThreadDataList.Create();
  fLock := TCriticalSection.Create();
end;

destructor TPA_Thread.Destroy;
begin
  FreeAndNil(fLock);
  FreeAndNil(fProbenAnalysePA_ThreadDataList);
  FreeAndNil(fProbeManager);
  inherited Destroy;
end;

procedure TPA_Thread.AddData(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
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

procedure TPA_Thread.ExecutePrim;
begin
  try
    try
      while (ProbenAnalysePA_ThreadDataList.Count > 0)
      do begin
        Lock.Acquire;
        try
          ProbeManager.DoProbenAnalysenPA(ProbenAnalysePA_ThreadDataList.First.ProbenAnalysePA_Liste,
                                          fBenutzernr,
                                          ProbenAnalysePA_ThreadDataList.First.PruefAuftragDruckPI,
                                          ProbenAnalysePA_ThreadDataList.First.MessageWin);
        finally
          ProbenAnalysePA_ThreadDataList.Remove(ProbenAnalysePA_ThreadDataList.First);
          Lock.Release;
        end;
      end;//for

    finally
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
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TPA_Thread-> '+E.Message)),0);
  end;
end;



end.
