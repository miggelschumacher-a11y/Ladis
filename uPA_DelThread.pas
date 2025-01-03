unit uPA_DelThread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  SyncObjs, uPA_BasisThread, uProbenAnalysePA;

type
  TPA_DelThread = class(TPA_BasisThread)
  private
    class var
      fStaticWorking: TCriticalSection;
  protected
    procedure DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData); override;
  public
    constructor Create;
    destructor Destroy; override;
    class property StaticWorking: TCriticalSection read fStaticWorking write fStaticWorking;
  end;


implementation

uses Typen, uPA_Thread;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TPA_DelThread *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_DelThread.Create;
begin
  inherited Create;
  fStaticWorking := TCriticalSection.Create;
end;

destructor TPA_DelThread.Destroy;
begin
  FreeAndNil(fStaticWorking);
  inherited Destroy;
end;

procedure TPA_DelThread.DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
begin
 try
    ProbeManager.DelProbenAnalysenPA(aProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste)
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TPA_DelThread-> '+E.Message)),0);
  end
end;



end.
