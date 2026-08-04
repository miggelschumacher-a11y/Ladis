unit uProbenAnalysenPA_Thread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads,System.Generics.Collections, SyncObjs, Typen, uProbeManager,
  uProbenAnalysePA;

type
  TProbenAnalysenPA_Thread = class(TBasisThread)
  private
    type
      TData = class(TObject)
      public
        fProbenAnalysePA_Liste: TProbenAnalysePA_Liste;
        fAnwenderNr: Integer;
        fMessageWin: THandle;
        fPI: string;
        destructor Destroy; override;
      end;

  private
      fDataList: TObjectList<TData>;
    class var
      fLock: TCriticalSection;
      fStaticThread: TProbenAnalysenPA_Thread;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure SaveProbenAnalysenPA(aProbenAnalysePA_Liste: TProbenAnalysePA_Liste; aAnwenderNr: Integer; const aPI: string; aMessageWin: THandle);
    class property StaticLock: TCriticalSection read fLock write fLock;
    /// <summary>
    /// Statischer (globaler Thread)
    /// </summary>
    class property StaticThread: TProbenAnalysenPA_Thread read fStaticThread write fStaticThread;
  end;


implementation


{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenPA_Thread *******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalysenPA_Thread.Create;
begin
  inherited Create;
  fDataList := TObjectList<TData>.Create;
  SuspendWork;
end;

destructor TProbenAnalysenPA_Thread.Destroy;
begin
  fDataList.Free;
  inherited Destroy;
end;

procedure TProbenAnalysenPA_Thread.ExecutePrim;
begin
  try
    while fDataList.Count > 0 do
    begin
      TProbenAnalysenPA_Thread.StaticLock.Acquire;
      try
        try
          TProbeManager.StaticDoProbenAnalysenPA(fDataList.First.fProbenAnalysePA_Liste,
                                                 fDataList.First.fAnwenderNr,
                                                 fDataList.First.fPI,
                                                 fDataList.First.fMessageWin);
        finally
          fDataList.Delete(0);
        end;
      finally
        TProbenAnalysenPA_Thread.StaticLock.Release;
      end;
    end;
  finally
    SuspendWork;
  end;
end;

procedure TProbenAnalysenPA_Thread.SaveProbenAnalysenPA(aProbenAnalysePA_Liste: TProbenAnalysePA_Liste; aAnwenderNr: Integer; const aPI: string; aMessageWin: THandle);
var
  mData: TData;
  i: integer;
begin
  mData:= TData.Create;
  mData.fProbenAnalysePA_Liste := TProbenAnalysePA_Liste.Create;

  TProbenAnalysenPA_Thread.StaticLock.Acquire;
  try
    for I := 0 to aProbenAnalysePA_Liste.Count-1
    do mData.fProbenAnalysePA_Liste.Add(aProbenAnalysePA_Liste[i]);

    mData.fAnwenderNr := aAnwenderNr;
    mData.fMessageWin := aMessageWin;
    mData.fPI := aPI;
    fDataList.Add(mData);
  finally
    TProbenAnalysenPA_Thread.StaticLock.Release;
  end;

  ContinueWork;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenPA_Thread.TData ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
destructor TProbenAnalysenPA_Thread.TData.Destroy;
begin
  FreeAndNil(fProbenAnalysePA_Liste);
  inherited Destroy;
end;



end.
