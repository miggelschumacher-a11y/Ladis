unit uPA_DelThread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPA_BasisThread;

type
  TPA_DelThread = class(TPA_BasisThread)
  protected
    procedure ExecutePrim; override;
  end;


implementation

uses Typen;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TPA_DelThread *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPA_DelThread.ExecutePrim;
begin
  try
    try
      while (ProbenAnalysePA_ThreadDataList.Count > 0)
      do begin
        Lock.Acquire;
        try
          ProbeManager.DelProbenAnalysenPA(ProbenAnalysePA_ThreadDataList.First.ProbenAnalysePA_Liste)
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
