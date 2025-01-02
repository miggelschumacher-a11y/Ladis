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
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddData(aProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData);
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
    property Lock: TCriticalSection read fLock;
    property ProbenAnalysePA_ThreadDataList: TProbenAnalysePA_ThreadDataList read fProbenAnalysePA_ThreadDataList;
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


end.
