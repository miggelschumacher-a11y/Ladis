unit uPA_Thread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads,SyncObjs, uProbenAnalysePA, uProbeManager, uPA_BasisThread;

type
  TPA_Thread = class(TPA_BasisThread)
  private
      fBenutzerNr: Integer;
    class var
      fStaticWorking: TCriticalSection;
  protected
    procedure DoAction(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData); override;
  public
    constructor Create(ABenutzerNr: Integer);
    destructor Destroy; override;
    class property StaticWorking: TCriticalSection read fStaticWorking write fStaticWorking;
  end;


implementation

uses Typen, uPA_DelThread;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPA_Thread **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPA_Thread.Create(ABenutzerNr: Integer);
begin
  inherited Create;
  fStaticWorking := TCriticalSection.Create;
  fBenutzerNr := aBenutzerNr;
end;

destructor TPA_Thread.Destroy;
begin
  FreeAndNil(fStaticWorking);
  inherited Destroy;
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



end.
