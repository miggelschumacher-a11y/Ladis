unit uPA_Threads;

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
    class var
      fStaticWorking: TCriticalSection;
  protected
    procedure ExecutePrim; override;
    procedure DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData); virtual; abstract;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddData(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
    class property StaticWorking: TCriticalSection read fStaticWorking write fStaticWorking;
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property Lock: TCriticalSection read fLock;
    property ProbenAnalysePA_ThreadDataList: TProbenAnalysePA_ThreadDataList read fProbenAnalysePA_ThreadDataList;
  end;

  TPA_Thread = class(TPA_BasisThread)
  private
    fBenutzerNr: Integer;
  protected
    procedure DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData); override;
  public
    constructor Create(ABenutzerNr: Integer);
  end;

  TPA_DelThread = class(TPA_BasisThread)
  protected
    procedure DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData); override;
  end;


implementation

uses Typen;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPA_BasisThread ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_BasisThread.Create;
begin
  inherited Create;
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
      StaticWorking.Acquire;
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
      // Thread anhalten.
      SuspendWork;
      StaticWorking.Release;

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

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPA_Thread **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_Thread.Create(ABenutzerNr: Integer);
begin
  inherited Create;
  fBenutzerNr := aBenutzerNr;
end;

procedure TPA_Thread.DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
begin
 try
   ProbeManager.DoProbenAnalysenPA(aProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste,
                                   fBenutzernr,
                                   aProbenAnalysePA_ThreadData.PruefAuftragDruckPI,
                                   aProbenAnalysePA_ThreadData.MessageWin);

  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TPA_Thread-> '+E.Message)),0);
  end
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TPA_DelThread *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPA_DelThread.DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
begin
 try
    ProbeManager.DelProbenAnalysenPA(aProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste)
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TPA_DelThread-> '+E.Message)),0);
  end
end;

initialization
  TPA_BasisThread.StaticWorking := TCriticalSection.Create;

finalization
  TPA_BasisThread.StaticWorking.Free;

end.
