unit uPA_Thread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads,SyncObjs, uProbenAnalysePA, uProbeManager, uPA_BasisThread;

type
  TPA_Thread = class(TPA_BasisThread)
  private
    fBenutzerNr: Integer;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(ABenutzerNr: Integer);
  end;


implementation

uses Typen;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPA_Thread **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_Thread.Create(ABenutzerNr: Integer);
begin
  inherited Create;
  fBenutzerNr := aBenutzerNr;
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
