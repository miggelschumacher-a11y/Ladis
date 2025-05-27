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
      fWorkProbenListe: TProbenListe;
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
  fWorkProbenListe := TProbenListe.Create();
end;

destructor TProbeDelThread.Destroy;
begin
  FreeAndNil(fWorkProbenListe);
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
  i: integer;
  mProbenAnalysePA_ThreadData: TProbenAnalysePA_ThreadData;
  mPI64: Int64;
  mProbe: TProbe;
begin
  try
    try
      // Probenliste sperren.
      // Jetzt können keine neuen Proben in die Liste eingetragen werden.
      StaticListLock.Acquire;
      try
        // Probenliste in Arbeitsliste übertragen.
        fWorkProbenListe.AddRange(ProbenListe);
        ProbenListe.Clear;
      finally
        StaticListLock.Release;
      end;
      // Es können wieder neue Proben in Probenliste eingetragen werden.

      // Arbeitsliste abarbeiten.
      while (fWorkProbenListe.Count > 0)
      do begin
        // Während des Löschvorgangs ist die Arbeitsliste gesperrt.
        StaticExecuteLock.Acquire;
        try
          // Erste Probe aus der Arbeitsliste mit der entsprechenden PI löschen.
          ProbeData.LoescheProbeExPI(fWorkProbenListe.First.GetPI);
          // Jetzt alle Einträge aus den SAfePA-Tabellen der Probe löschen.
          // Speicher-Freigabe erfolgt in Message-Procedure "TMain.DelProbenAnalysePA"
          mProbenAnalysePA_ThreadData:= TProbenAnalysePA_ThreadData.Create;
          for I := 1 to Length(fWorkProbenListe.First.LadisProbe.PruefAuftrag)
          do begin
            // Wenn die PI nicht ermittelt werden kann oder die Analysen-Nummer <= 0 ist, mit dem nächsten Arrayelement fortfahren.
            if (fWorkProbenListe.First.LadisProbe.PruefAuftrag[i].Art <= 0)
            or not TryStrToInt64(fWorkProbenListe.First.GetPI,mPI64)
            then Continue;

            mProbe:= fWorkProbenListe.First;
            // Proben-Analyse erzeugen und in die Liste aufnehmen
            mProbenAnalysePA_ThreadData.ProbenAnalysePA_Liste.Add(TProbenAnalysePA.Create(fWorkProbenListe.First.LadisProbe.PruefAuftrag[i].PaNr,
                                                                                          mPI64,
                                                                                          i, // Ulfd
                                                                                          fWorkProbenListe.First.LadisProbe.PruefAuftrag[i].Art,
                                                                                          fWorkProbenListe.First.KundenListe.First.LadisKunde.Nummer
                                                                                          ));
          end;//for

          // Den Thread zum Löschen der SafePA-Daten per Message aufrufen.
          PostMessage(Application.MainFormHandle,
                      cDelProbenAnalysePA,
                      integer(mProbenAnalysePA_ThreadData), 0);
        finally
          StaticExecuteLock.Release;;
        end;
        // Das Listenelement aus der Arbeitsliste ist gelöscht und kann jetzt entfernt werden.
        // Probenliste sperren.
        StaticListLock.Acquire;
        try
          // Die Listenelement aus der Arbeitsliste löschen.
          fWorkProbenListe.Remove(fWorkProbenListe.First);
        finally
          StaticListLock.Release;
        end;
      end;//while
    finally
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
