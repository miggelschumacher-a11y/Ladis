unit uProbeDelThread;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads, SyncObjs, dProbe, uProbe;

type
  TProbeDelThreadExecuteProc = reference to procedure;
  TProbeDelThread = class(TBasisThread)
  private
      fProbeData: TProbeData;
      fProbenListe: TProbenListe;
    class var
      fStaticExecuteLock: TCriticalSection;
      fStaticListLock: TCriticalSection;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticExecuteWithLock(aExecuteProc: TProbeDelThreadExecuteProc); static;
    procedure AddProbe(aProbenListe: TProbenListe);
    {{
    Instanz wird im Initialization-Teil der Unit erzeugt.
    Freigabe erfolgt im Finalization-Teil.
    }
    class property StaticExecuteLock: TCriticalSection read fStaticExecuteLock write fStaticExecuteLock;
    property ProbeData: TProbeData read fProbeData;
    property ProbenListe: TProbenListe read fProbenListe write fProbenListe;
    {{
    Instanz wird im Initialization-Teil der Unit erzeugt.
    Freigabe erfolgt im Finalization-Teil.
    }
    class property StaticListLock: TCriticalSection read fStaticListLock write fStaticListLock;
  end;


implementation

uses
  uPA_Threads, uProbenAnalysePA,Typen, uKunde, System.Generics.Collections;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbeDelThread ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeDelThread.Create;
begin
  inherited Create;
  fProbeData := TProbeData.Create(nil);
  fProbenListe := TProbenListe.Create;
end;

destructor TProbeDelThread.Destroy;
begin
  FreeAndNil(fProbenListe);
  FreeAndNil(fProbeData);
  inherited Destroy;
end;

procedure TProbeDelThread.AddProbe(aProbenListe: TProbenListe);
begin
  StaticListLock.Acquire;
  try
    fProbenListe.AddRange(aProbenListe);
  finally
    StaticListLock.Release;
  end;

  if (Status = TThreadStatus.thrAngehalten)
  then ContinueWork;
end;

procedure TProbeDelThread.ExecutePrim;
var
  i,j: integer;
  mProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData;
  mPI64: Int64;
  mProbe: TProbe;
  mWorkProbenListe: TProbenListe;
begin
  mWorkProbenListe := TProbenListe.Create();
  try
    try
      // Probenliste sperren.
      // Jetzt können keine neuen Proben in die Liste eingetragen werden.
      StaticListLock.Acquire;
      try
        // Probenliste in Arbeitsliste übertragen.
        mWorkProbenListe.AddRange(ProbenListe);
        ProbenListe.Clear;
      finally
        StaticListLock.Release;
      end;
      // Es können wieder neue Proben in Probenliste eingetragen werden.

      // Arbeitsliste abarbeiten.
      for j := 0 to mWorkProbenListe.Count-1 do
      begin
        mProbe:= mWorkProbenListe[j];
        // Während des Löschvorgangs ist die Arbeitsliste gesperrt.
        // Probe aus der Arbeitsliste mit der entsprechenden PI löschen.
        ProbeData.LoescheProbeExPI(mProbe.GetPI);
        // Jetzt alle Einträge aus den SAfePA-Tabellen der Probe löschen.
        // Speicher-Freigabe erfolgt in Message-Procedure "TMain.DelProbenAnalysePA"
        mProbenAnalysePA_ThreadData:= TProbenAnalysePA_ThreadData.Create;
        for I := 1 to Length(mProbe.LadisProbe.PruefAuftrag)
        do begin
          // Wenn die PI nicht ermittelt werden kann oder die Analysen-Nummer <= 0 ist, mit dem nächsten Arrayelement fortfahren.
          if (mProbe.LadisProbe.PruefAuftrag[i].Art <= 0)
          or not TryStrToInt64(mProbe.GetPI,mPI64)
          then Continue;

          // Proben-Analyse erzeugen und in die Liste aufnehmen
          mProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste.Add(TProbenAnalysePA.Create(mProbe.LadisProbe.PruefAuftrag[i].PaNr,
                                                                                        mPI64,
                                                                                        i, // Ulfd
                                                                                        mProbe.LadisProbe.PruefAuftrag[i].Art,
                                                                                        mProbe.KundenListe.First.LadisKunde.Nummer
                                                                                        ));
        end;//for

        // Den Thread zum Löschen der SafePA-Daten per Message aufrufen.
        PostMessage(Application.MainFormHandle,
                    cDelProbenAnalysePA,
                    integer(mProbenAnalysePA_ThreadData), 0);
      end;//for
    finally
      if Assigned(mWorkProbenListe) then
        mWorkProbenListe.Free;

      // Thread anhalten.
      SuspendWork;
      // Sperre für andere Threads aufheben.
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
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TProbeDelThread-> '+E.Message)),0);
  end;
end;

class procedure TProbeDelThread.StaticExecuteWithLock(aExecuteProc: TProbeDelThreadExecuteProc);
begin
  TProbeDelThread.StaticExecuteLock.Acquire;
  try
    aExecuteProc;
  finally
    TProbeDelThread.StaticExecuteLock.Release;
  end;
end;

initialization
  TProbeDelThread.StaticExecuteLock := TCriticalSection.Create;
  TProbeDelThread.StaticListLock := TCriticalSection.Create;

finalization
  TProbeDelThread.StaticListLock.Free;
  TProbeDelThread.StaticExecuteLock.Free;


end.
