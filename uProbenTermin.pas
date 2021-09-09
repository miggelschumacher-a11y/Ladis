unit uProbenTermin;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbe, uAnalyseDB, Typen;

type
  TProbenTermin = class(TProbe)
  private
    fAnalyseDB: TAnalyseDB;
  public
    constructor Create(const aConString: string); reintroduce;
    destructor Destroy; override;
    class function StaticSucheLetztenTermin(aLadisProbe: ProbenType): TDateTime; static;
    function SucheLetztenTermin(aLadisProbe: ProbenType): TDateTime;
    procedure EvalLetztenTermin(var aLadisProbe: ProbenType);
    class procedure StaticEvalLetztenTermin(const aConString: string; var aLadisProbe: ProbenType); static;
    class procedure StaticSetzeAlleTermine(const aConString: string; var aLadisProbe: ProbenType; aHeute: TTag; aStandardTerminTage: Integer); static;
    procedure SetzeTermin(aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag);
    class procedure StaticSetzeTermin(const aConString: string; aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag); static;
    class function StaticErmittleTerminTage(aVorgabeTageFn: TVorgabeTageFn = nil): Integer; static;
  end;


implementation

uses Sonstig, dKalender, Math;

{
************************************************************************************************************************************************************************************************************************************************** TProbenTermin ***************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenTermin.Create(const aConString: string);
begin
  inherited Create();
  fAnalyseDB := TAnalyseDB.Create(aConString);
end;

destructor TProbenTermin.Destroy;
begin
  FreeAndNil(fAnalyseDB);
  inherited Destroy;
end;

procedure TProbenTermin.EvalLetztenTermin(var aLadisProbe: ProbenType);
var
  mLetzterTermin : TDateTime;
  i : integer;
begin
  // Letzten Termin aus den Proben-Analysen suchen
  mLetzterTermin := SucheLetztenTermin(aLadisProbe);

  for I := 1 to Length(aLadisProbe.Pruefauftrag)
  do begin
    if (aLadisProbe.Pruefauftrag[i].Art > 0)
    // Analyse aus den Stammdaten laden
    and fAnalyseDB.LadeAnalyseNummer(aLadisProbe.Pruefauftrag[i].Art)
    then begin
      // Ist das Flag "LetzterTermin" in den Stammdaten gesetzt?
      if(fAnalyseDB.SelectQuery.FieldByName('LetzterTermin').AsInteger = 1)
      then
        // Das Flag "LetzterTermin" ist in den Stammdaten gesetzt.
        // Daher für die Proben-Analyse den vorher ermittelten letzten Termin verwenden.
        aLadisProbe.Pruefauftrag[i].TerminDat := DatumVali(DateToStr(mLetzterTermin));
    end;//if
  end;//for
end;

procedure TProbenTermin.SetzeTermin(aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag);
begin
  // Analyse aus den Stammdaten laden
  if fAnalyseDB.LadeAnalyseNummer(aAnalyseNr)
  // Ist das Flag "LetzterTermin" in den Stammdaten gesetzt?
  and (fAnalyseDB.SelectQuery.FieldByName('LetzterTermin').AsInteger = 1)
  then
    // Das Flag "LetzterTermin" ist in den Stammdaten gesetzt.
    // Daher für die Proben-Analyse den letzten "aLetzterTermin" verwenden.
    aPruefAuftrag^.TerminDat := DatumVali(DateToStr(aLetzterTermin))
  else
    aPruefAuftrag^.TerminDat := TKalenderData.KalkTermin(aAnalyseNr,
                                                         aHeute,
                                                         aProbeTermin,
                                                         aStandardTerminTage);

  aPruefAuftrag^.TerminZeit := aTerminZeit;
end;

class function TProbenTermin.StaticErmittleTerminTage(aVorgabeTageFn: TVorgabeTageFn = nil): Integer;
var
  mVorgabeTage : integer;
begin
  if Assigned(aVorgabeTageFn)
  and aVorgabeTageFn(mVorgabeTage)
  then result := mVorgabeTage
  else result := cStandardTerminTage;
end;

class procedure TProbenTermin.StaticEvalLetztenTermin(const aConString: string; var aLadisProbe: ProbenType);
var
  mProbenTermin: TProbenTermin;
begin
  mProbenTermin := TProbenTermin.Create(aConString);
  try
    mProbenTermin.EvalLetztenTermin(aLadisProbe);
  finally
    mProbenTermin.Free;
  end;
end;

class procedure TProbenTermin.StaticSetzeAlleTermine(const aConString: string; var aLadisProbe: ProbenType; aHeute: TTag; aStandardTerminTage: Integer);
var
  i : Integer;
  mLadisPruefsatz: PruefType;
  mLetzterTermin : TDateTime;
  mPruefauftrag : PPruefauftrag;
  mProbenTermin : TProbenTermin;
begin
  mProbenTermin := TProbenTermin.Create(aConString);
  try
    // Letzten Termin aus den Proben-Analysen suchen
    mLetzterTermin := mProbenTermin.SucheLetztenTermin(aLadisProbe);

    for i:=1 to MaxPruefAuftrag
    do begin
      if (aLadisProbe.PruefAuftrag[i].Art > 0)
      then begin
        mPruefauftrag := @aLadisProbe.PruefAuftrag[i];
        mProbenTermin.SetzeTermin( aLadisProbe.TerminDat,
                                   aLadisProbe.TerminZeit,
                                   aHeute,
                                   aLadisProbe.PruefAuftrag[i].Art,
                                   aStandardTerminTage,
                                   mLetzterTermin,
                                   mPruefAuftrag);
      end;
    end;//for
  finally
    mProbenTermin.Free;
  end;
end;

class procedure TProbenTermin.StaticSetzeTermin(const aConString: string; aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag);
var
  mProbenTermin : TProbenTermin;
begin
  mProbenTermin := TProbenTermin.Create(aConString);
  try
    mProbenTermin.SetzeTermin( aProbeTermin,
                               aTerminZeit
                               ,aHeute
                               ,aAnalyseNr
                               ,aStandardTerminTage
                               ,aLetzterTermin
                               ,aPruefAuftrag);
  finally
    mProbenTermin.Free;
  end;
end;

class function TProbenTermin.StaticSucheLetztenTermin(aLadisProbe: ProbenType): TDateTime;
var
  I: Integer;
  mTempTermin : TDateTime;
begin
  result := 0;
  for I := 1 to Length(aLadisProbe.PruefAuftrag)
  do begin
    if(aLadisProbe.PruefAuftrag[i].Art > 0)
    then begin
      TryStrToDateTime(DatumStri(aLadisProbe.PruefAuftrag[i].TerminDat),mTempTermin);
      result := Math.Max(result, mTempTermin);
    end;
  end;
end;

function TProbenTermin.SucheLetztenTermin(aLadisProbe: ProbenType): TDateTime;
var
  I: Integer;
  mTempTermin : TDateTime;
begin
  result := 0;
  for I := 1 to Length(aLadisProbe.PruefAuftrag)
  do begin
    if(aLadisProbe.PruefAuftrag[i].Art > 0)
    // Analyse aus den Stammdaten laden
    and fAnalyseDB.LadeAnalyseNummer(aLadisProbe.Pruefauftrag[i].Art)
    // Den Termin nur berücksichtigen, wenn in den Analyse-Stammdaten das Flag "LetzterTermin" nicht gesetzt ist.
    and(fAnalyseDB.SelectQuery.FieldByName('LetzterTermin').AsInteger = 0)
    then begin
      TryStrToDateTime(DatumStri(aLadisProbe.PruefAuftrag[i].TerminDat),mTempTermin);
      result := Math.Max(result, mTempTermin);
    end;
  end;
end;



end.
