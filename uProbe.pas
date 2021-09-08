unit uProbe;

interface

uses
  {$ifdef UnitTestActive }
  uUnitTestHelper,
  {$endif}
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, Mvz,uException,
  uPruefSatz, uKunde, System.Generics.Collections, Generics.Collections, uObjectList, uProbeConst,
  System.Generics.Defaults, uAnalyseDB;

type
  TVorgabeTageFn = function (out aVorgabeTage : integer): Boolean of object;
  EUngueltigesDatum = class(ELadisException)
  end;

  {{
  Besteht aus "PI" und "Ulfd" des Ladis-Pruefsatzes.
  }
  TProbenIdent = class(TObject)
  private
    fPI: Integer;
    fUlfd: Integer;
  public
    property PI: Integer read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
  end;

  {{
  Anders als "TProbenListe" besteht die Liste aus
  "TProbenIdent"-Objekten, die nur aus der PI
  und "Ulfd" des Ladis-Pruesatzes bestehen.
  "TProbenIdentListe" wird in "TGlimsMesswert" verwendet.
  }
  TProbenIdentListe = class(TObjectList<TProbenIdent>)
  strict private
    type
      TSortPiUlfd = class(TComparer<TProbenIdent>)
        function Compare(const aIdent1, aIdent2: TProbenIdent): Integer; override;
      end;

      TSortPi = class(TComparer<TProbenIdent>)
        function Compare(const aIdent1, aIdent2: TProbenIdent): Integer; override;
      end;

  public
    function FindPI(aPI: Integer; aIsSorted: Boolean = false): Boolean;
    function FindSatz(aPI, aULfd: Integer; aIsSorted: Boolean = false): Boolean;
    procedure SortByPi;
    procedure SortByPiUlfd;
  end;


  TProbe = class(TInterfacedObject)
  private
    fAktion: TProbeConst.TStatus;
    fKundenAuftrag: string;
    fKundenListe: TKundenListe;
    fLadisProbe: ProbenType;
    fMonatJahr: Word;
    fPruefsatzListe: TPruefsatzListe;
    fSatzNr: Integer;
    fDatei: string;
    fAnalyseDB: TAnalyseDB;
    procedure DateiSpeicherReservieren;
    function GetProbePruefauftraege(Index: Integer): TPruefAuftrag;
    procedure SetProbePruefauftraege(Index: Integer; Value: TPruefAuftrag);
    procedure SetLadisProbe(Value: ProbenType);
  public
    constructor Create(const aConString: string = ''); reintroduce;
    destructor Destroy; override;
    procedure FuellePruefauftragsListe; overload;
    procedure FuellePruefauftragsListe(aPruefArr: PPruefArrayType); overload;
    procedure AddAnalyse(aPruefSatz: TPruefsatz);
    function Copy: TProbe;
    procedure DatenDateiSchluesselErzeugen;
    function GetPI: string;
    procedure IndexDateiSchluesselErzeugen;
    function LoadProbe(const aPI: string; aMitPruefsaetze: Boolean = true): Boolean;
    procedure RemoveAnalyse(aPruefSatz: TPruefsatz);
    function SaveProbe: TSaveAction;
    procedure SaveProbeInDatei;
    procedure SetKunden(aQuelle: TKundenListe);
    class function Static_GetPI(aProbe: ProbenType): string; overload;
    class function Static_GetPI(aPiDat: TTag; aPiLfd: integer): string; overload;
    function ProbeExists(const aPI: string): Boolean;
    class function StaticProbeExists(const aPI: string): Boolean; static;
    //1 Vorbereiten zum Probenbegleitschein-Druck
    procedure SortTermin;
    procedure SetProbePruefauftraegeByTermin;
    {{
    Kopiert die Werte aus dem ProbePruefauftraege-Array "fLadisProbe"
    in das ProbePruefauftraege-Array von "aLadisProbe".
    }
    procedure CopyProbePruefauftraege(var aLadisProbe: ProbenType); overload;
    procedure FuelleProbePruefauftraege(const aLadisProbe: ProbenType);
    class function StaticExtractPiDat(const aPI: string): Integer; static;
    class function StaticExtractPiJahr(const aPI: string): Integer; static;
    class function StaticExtractPiLfd(const aPI: string): Integer; static;
    class function StaticExtractPiMonat(const aPI: string): Integer; static;
    class function StaticExtractPiTag(const aPI: string): Integer; static;
    function HolePruefauftragKundeNr(aIndex: Integer): Integer;
    function LoadProbePerPB(const aPbNr: string; aMitPruefSatz: Boolean = true; aMonateZurueck: Integer = 11): Boolean;
    function FindPruefAuftragPerPbNr(const aPbNr: string): Integer;
    class function StaticSucheLetztenTermin(aLadisProbe: ProbenType): TDateTime; static;
    function SucheLetztenTermin(aLadisProbe: ProbenType): TDateTime;
    procedure EvalLetztenTermin(var aLadisProbe: ProbenType);
    procedure KeinProbenbegleitschein(aLadisProbe: ProbenType);
    class procedure StaticEvalLetztenTermin(const aConString: string; var aLadisProbe: ProbenType); static;
    function PruefDruckPBG(aLadisProbe: ProbenType): Boolean;
    class function StaticPruefDruckPBG(const aConString: string; aLadisProbe: ProbenType): Boolean; static;
    class procedure StaticSetzeAlleTermine(const aConString: string; var aLadisProbe: ProbenType; aHeute: TTag; aStandardTerminTage: Integer); static;
    procedure SetzeTermin(aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag);
    class procedure StaticSetzeTermin(const aConString: string; aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag); static;
    class function StaticErmittleTerminTage(aVorgabeTageFn: TVorgabeTageFn = nil): Integer; static;
    property KundenAuftrag: string read fKundenAuftrag write fKundenAuftrag;
    property LadisProbe: ProbenType read fLadisProbe write SetLadisProbe;
    property MonatJahr: Word read fMonatJahr;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property SatzNr: Integer read fSatzNr write fSatzNr;
    property Status: TProbeConst.TStatus read fAktion write fAktion;
    property KundenListe: TKundenListe read fKundenListe write fKundenListe;
    property ProbePruefauftraege[Index: Integer]: TPruefAuftrag read GetProbePruefauftraege write SetProbePruefauftraege;
    property Datei: string read fDatei write fDatei;
  end;

  TProbenListe = class(TObjectList<TProbe>)
  private
    procedure FuelleAusArchivPrim(aMvz: TMVerz; aLoadProbeProc : TLoadProbeProc; aMitPruefsaetze: Boolean = true);
  public
    type
      TSortPi = class(TComparer<TProbe>)
        function Compare(const aProbe1, aProbe2: TProbe): Integer; override;
      end;

    function Find(const aPI: string; aIsSorted: Boolean = false): Integer; overload;
    function Find(const aPI: string; aFindList: TProbenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0; aCount: Integer = 0): Boolean; overload;
    procedure FuelleAusArchiv(aMonatJahrListe: TList<Integer>; aMitPruefsaetze: Boolean = true);
  end;

implementation

uses
  NetzIO, Sonstig, Calls, uAnalyse, uGlimsProbePruefauftrag, Math, uConvertDatum,
  dKalender;

{
************************************************************************************************************************************************************************************************************************************************ TProbenIdentListe *************************************************************************************************************************************************************************************************************************************************
}
function TProbenIdentListe.FindPI(aPI: Integer; aIsSorted: Boolean = false): Boolean;
var
  mDummy : integer;
  mSuchMesswertIdent : TProbenIdent;
begin
  result := false;
  mSuchMesswertIdent := TProbenIdent.Create;
  try
    mSuchMesswertIdent.PI := aPI;

    if not aIsSorted then
      SortByPi;

    result := self.BinarySearch(mSuchMesswertIdent,mDummy,TSortPi.Create);
  finally
    FreeAndNil(mSuchMesswertIdent);
  end;
end;

function TProbenIdentListe.FindSatz(aPI, aULfd: Integer; aIsSorted: Boolean = false): Boolean;
var
  mDummy : integer;
  mMesswertIdent : TProbenIdent;
begin
  result := false;
  mMesswertIdent := TProbenIdent.Create;
  try
    mMesswertIdent.PI := aPI;
    mMesswertIdent.ULfd:= aUlfd;

    if aIsSorted then
      SortByPiUlfd;

    result := self.BinarySearch(mMesswertIdent,mDummy,TSortPiUlfd.Create);
  finally
    FreeAndNil(mMesswertIdent);
  end;
end;

procedure TProbenIdentListe.SortByPi;
begin
  Sort(TProbenIdentListe.TSortPi.Create);
end;

procedure TProbenIdentListe.SortByPiUlfd;
begin
  Sort(TProbenIdentListe.TSortPiUlfd.Create);
end;

{
******************************************************************************************************************************************************************************************************************************************** TProbenIdentListe.TSortPi *********************************************************************************************************************************************************************************************************************************************
}
function TProbenIdentListe.TSortPi.Compare(const aIdent1, aIdent2: TProbenIdent): Integer;
begin
  result := aIdent1.PI - aIdent2.PI;
end;

{
****************************************************************************************************************************************************************************************************************************************** TProbenIdentListe.TSortPiUlfd *******************************************************************************************************************************************************************************************************************************************
}
function TProbenIdentListe.TSortPiUlfd.Compare(const aIdent1, aIdent2: TProbenIdent): Integer;
begin
  result := aIdent1.PI - aIdent2.PI;
  if (result = 0) then
    result := aIdent1.Ulfd - aIdent2.Ulfd;
end;

{
****************************************************************************************************************************************************************************************************************************************************** TProbe ******************************************************************************************************************************************************************************************************************************************************
}
constructor TProbe.Create(const aConString: string = '');
begin
  inherited Create;
  FPruefsatzListe:= TPruefsatzListe.Create;
  FKundenListe := TKundenListe.Create;
  if(Trim(aConString) <> '')
  then fAnalyseDB := TAnalyseDB.Create(aConString);
end;

destructor TProbe.Destroy;
begin
  if Assigned(fAnalyseDB)
  then FreeAndNil(fAnalyseDB);
  PruefsatzListe.Free;
  KundenListe.Free;
  inherited Destroy;
end;

procedure TProbe.AddAnalyse(aPruefSatz: TPruefsatz);
begin
  PruefsatzListe.Add(aPruefSatz);
end;

function TProbe.Copy: TProbe;
var
  I: Integer;
  mPruefSatz : TPruefSatz;
begin
  result := TProbe.Create;
  result.LadisProbe := LadisProbe;
  result.FKundenAuftrag := FKundenAuftrag;
  result.FMonatJahr := FMonatJahr;
  result.FSatzNr := FSatzNr;
  result.Status := Status;

  for I := 0 to FKundenListe.Count-1 do
    result.FKundenListe.Add(FKundenListe[i].Copy);

  for I := 0 to FPruefsatzListe.Count-1 do
  begin
    mPruefSatz := FPruefsatzListe[i];
    result.FPruefsatzListe.Add(TPruefsatz.Create(mPruefSatz.LadisPruefsatz, TAnalyse.Create(mPruefSatz.Analyse.LadisAnalyse)));
  end;
end;

{{
Kopiert die Werte aus dem ProbePruefauftraege-Array "fLadisProbe"
in das ProbePruefauftraege-Array von "aLadisProbe".
}
procedure TProbe.CopyProbePruefauftraege(var aLadisProbe: ProbenType);
var
  I: Integer;
begin
  for I := 1 to Length(fLadisProbe.PruefAuftrag) do
  begin
    aLadisProbe.PruefAuftrag[i] := fLadisProbe.PruefAuftrag[i];
  end; //for
end;

procedure TProbe.DateiSpeicherReservieren;
begin
  InsertIntegerSatz(Sonstig.fProben,
                    FLadisProbe.KundenNummer0,
                    fSatzNr);
end;

procedure TProbe.DatenDateiSchluesselErzeugen;
begin
  ProbenVz.Lock;
  try
    ProbenVz.InsertStrTemp(GetProbenKey(fLadisProbe.KundenNummer0, fLadisProbe.PIDat, fLadisProbe.PILfd),fSatzNr);
    ProbenVz.Save;
  finally
    ProbenVz.UnLock;
  end;
end;

procedure TProbe.EvalLetztenTermin(var aLadisProbe: ProbenType);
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

function TProbe.FindPruefAuftragPerPbNr(const aPbNr: string): Integer;
var
  i : integer;
begin
  result := 0;
  for I := 1 to Length(fLadisProbe.PruefAuftrag) do begin
    if(GetPiKey(fLadisProbe.PruefAuftrag[i].PbDat,fLadisProbe.PruefAuftrag[i].PbLfd) = aPbNr) then begin
      result := i;
      exit;
    end;
  end;//for
end;

procedure TProbe.FuelleProbePruefauftraege(const aLadisProbe: ProbenType);
var
  I: Integer;
begin
  for I := 1 to Length(aLadisProbe.PruefAuftrag) do
  begin
    fLadisProbe.PruefAuftrag[i] := aLadisProbe.PruefAuftrag[i];
  end; //for
end;

procedure TProbe.FuellePruefauftragsListe;
var
  mPruefArr : PPruefArrayType;
  i : integer;
begin
  New(mPruefArr);
  try
    self.PruefsatzListe.Clear;
    Clear(mPruefArr^,Sizeof(mPruefArr^));
    Calls.LoadPruefArr(FLadisProbe, mPruefArr);
    {$ifdef UnitTestActive }
    gUnitTestHelper.CallCountLoadPruefArr := gUnitTestHelper.CallCountLoadPruefArr + 1;
    {$endif}

    FuellePruefauftragsListe(mPruefArr);
  finally
    Dispose(mPruefArr);
  end;
end;

procedure TProbe.FuellePruefauftragsListe(aPruefArr: PPruefArrayType);
var
  i : integer;
  mPruefSatz : TPruefsatz;
  mAnalyse : AnalyseType;
begin
  self.PruefsatzListe.Clear;
  for I := 1 to Length(aPruefArr^) do
  begin
    if (aPruefArr^[i].Analyseart > 0) then
    begin
      GetAnalyseart(aPruefArr^[i].Analyseart,mAnalyse);
      mPruefSatz := TPruefsatz.Create(aPruefArr^[i], TAnalyse.Create(mAnalyse));
      mPruefSatz.LadisTermin := FLadisProbe.PruefAuftrag[i].TerminDat;
      self.PruefsatzListe.Add(mPruefSatz);
      FLadisProbe.PruefAuftrag[i].ULfd := aPruefArr^[i].ULfd;
      FLadisProbe.PruefAuftrag[i].Art := aPruefArr^[i].Analyseart;
    end;
  end;
end;

function TProbe.GetPI: string;
begin
  result := GetPiKey(FLadisProbe.PIDat, FLadisProbe.PILfd);
end;

function TProbe.GetProbePruefauftraege(Index: Integer): TPruefAuftrag;
begin
  if not Math.InRange(Index,1, Length(fLadisProbe.PruefAuftrag))then
    raise Exception.CreateFmt('TProbe.GetProbePruefauftraege -> aIndex (%d) ist außerhalb des erlaubten Bereichs (Min: 1 -- Max: %d)',[Index, Length(fLadisProbe.PruefAuftrag)]);

  result := fLadisProbe.PruefAuftrag[Index];
end;

function TProbe.HolePruefauftragKundeNr(aIndex: Integer): Integer;
var
  mPruefAuftrag : TPruefAuftrag;
begin
  mPruefAuftrag := ProbePruefauftraege[aIndex];
  case mPruefAuftrag.FuerKunde of
    0 : result := fLadisProbe.KundenNummer0;
    1 : result := fLadisProbe.KundenNummer1;
    2 : result := fLadisProbe.KundenNummer2;
    else
      result := 0;
  end;
end;

procedure TProbe.IndexDateiSchluesselErzeugen;
begin
  ProbPiVz.SetQuickFlag(true);
  ProbPiVz.Lock;
  try
    ProbPiVz.InsertStrTemp(GetPiKey(FLadisProbe.PIDat,fLadisProbe.PILfd),fSatzNr);
    ProbPiVz.Save;
  finally
    ProbPiVz.UnLock;
    ProbPiVz.SetQuickFlag(false);
  end;
end;

procedure TProbe.KeinProbenbegleitschein(aLadisProbe: ProbenType);
begin
end;

function TProbe.LoadProbe(const aPI: string; aMitPruefsaetze: Boolean = true): Boolean;
begin
  result := false;
  Clear(FLadisProbe,Sizeof(FLadisProbe));

  if (SuchPiEintrag(aPI, FSatzNr, FMonatJahr)) then
  begin
    if (FMonatJahr = 0)then
      Calls.LoadProbe(FSatzNr ,FLadisProbe)
    else
    begin
      // Archiv-Datei wird in "SuchPiEintrag" geoeffnet
      Calls.LoadArProbe(FSatzNr ,FLadisProbe);
    end;

    {$ifdef UnitTestActive }
    gUnitTestHelper.CallCountLoadProbe := gUnitTestHelper.CallCountLoadProbe + 1;
    {$endif}

    if aMitPruefSaetze then
      FuellePruefauftragsListe();
    result := true;
  end;
end;

function TProbe.LoadProbePerPB(const aPbNr: string; aMitPruefSatz: Boolean = true; aMonateZurueck: Integer = 11): Boolean;
var
  mMonatJahr,i: Integer;
  mFehlerText: TStringlist;
begin
  mFehlerText:= TStringlist.Create;
  try
    result := false;
    Clear(FLadisProbe,Sizeof(fLadisProbe));
    fSatzNr := ProbPbVz.ReadStr(aPbNr);
    if (fSatzNr > 0) then begin
      Calls.LoadProbe(fSatzNr, fLadisProbe);

      if (GetPI = '0000000000')
      then exit;

      result := self.LoadProbe(GetPI, aMitPruefsatz);
    end else begin
      mMonatJahr := GetMJ(TProbe.StaticExtractPiMonat(aPbNr), 2000 + TProbe.StaticExtractPiJahr(aPbNr));
      // max 1 Jahr rückwärts durchsuchen
      for i := 0 to aMonateZurueck do begin
        if ArchivExists(mMonatJahr-i) then begin
          OpenArchiv(mMonatJahr-i);
          fSatzNr := ArProbPbVz.ReadStr(aPbNr);
          if (fSatzNr > 0) then begin
            Calls.LoadArProbe(fSatzNr, fLadisProbe);

            if (GetPI = '0000000000')
            then exit;

            result := self.LoadProbe(GetPI, aMitPruefsatz);
            exit;
          end;//if
        end;//if
      end;//for
    end; //else
  finally
    mFehlerText.Free;
  end;
end;

function TProbe.ProbeExists(const aPI: string): Boolean;
begin
  result := SuchPiEintrag(aPI, fSatzNr, fMonatJahr);
end;

function TProbe.PruefDruckPBG(aLadisProbe: ProbenType): Boolean;
var
  I: Integer;
begin
  result := true;
  for i:=1 to MaxPruefAuftrag
  do begin
    if (aLadisProbe.PruefAuftrag[i].Art > 0)
    and not fAnalyseDB.ProbenPBG(aLadisProbe.PruefAuftrag[i].Art)
    then begin
      result := false;
      exit;
    end; //for
  end;//for
end;

procedure TProbe.RemoveAnalyse(aPruefSatz: TPruefsatz);
begin
  PruefsatzListe.Remove(aPruefSatz);
end;

function TProbe.SaveProbe: TSaveAction;
begin
  result := TSaveAction.svaUeberschrieben;
  if not ProbeExists(GetPi) then
  begin
    DateiSpeicherReservieren();
    IndexDateiSchluesselErzeugen();
    DatenDateiSchluesselErzeugen();
    result := TSaveAction.svaNeu;
  end;
  SaveProbeInDatei();
end;

procedure TProbe.SaveProbeInDatei;
begin
  if( MonatJahr = 0) then
    Calls.SaveProbe(fSatzNr, fLadisProbe)
  else
    Calls.SaveArProbe(fSatzNr, fLadisProbe);
end;

procedure TProbe.SetKunden(aQuelle: TKundenListe);
var
  I: Integer;
begin
  KundenListe.Clear;
  for I := 0 to aQuelle.Count-1 do
    KundenListe.Add(aQuelle[i].Copy);
end;

procedure TProbe.SetLadisProbe(Value: ProbenType);
begin
  fLadisProbe := Value;
  FuelleProbePruefauftraege(Value);
end;

procedure TProbe.SetProbePruefauftraege(Index: Integer; Value: TPruefAuftrag);
begin
  fLadisProbe.PruefAuftrag[Index] := Value;
end;

procedure TProbe.SetProbePruefauftraegeByTermin;
var
  mTmpLadisProbe : ProbenType;
  mPruefSatz : TPruefSatz;
  I: Integer;
begin
  mTmpLadisProbe := LadisProbe;
  FillChar(fLadisProbe.PruefAuftrag,SizeOf(fLadisProbe.PruefAuftrag),0);
  PruefsatzListe.Sort(TPruefsatzListe.TSortTermin.Create);
  for I := 0 to PruefsatzListe.Count-1 do
  begin
    mPruefSatz := PruefsatzListe[i];
    fLadisProbe.PruefAuftrag[i+1] := mTmpLadisProbe.PruefAuftrag[mPruefSatz.LadisPruefsatz.ULfd];
  end; //for
end;

procedure TProbe.SetzeTermin(aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag);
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

//1 Vorbereiten zum Probenbegleitschein-Druck
procedure TProbe.SortTermin;
begin
  PruefsatzListe.Sort(TPruefsatzListe.TSortTermin.Create);
end;

class function TProbe.StaticErmittleTerminTage(aVorgabeTageFn: TVorgabeTageFn = nil): Integer;
var
  mVorgabeTage : integer;
begin
  if Assigned(aVorgabeTageFn)
  and aVorgabeTageFn(mVorgabeTage)
  then result := mVorgabeTage
  else result := cStandardTerminTage;
end;

class procedure TProbe.StaticEvalLetztenTermin(const aConString: string; var aLadisProbe: ProbenType);
var
  mProbe: TProbe;
begin
  mProbe := TProbe.Create(aConString);
  try
    mProbe.EvalLetztenTermin(aLadisProbe);
  finally
    mProbe.Free;
  end;
end;

class function TProbe.StaticExtractPiDat(const aPI: string): Integer;
var
  mLaenge : integer;
  mJahr, mMonat, mTag : integer;
  s : string;
  mDatum : TDateTime;
begin
  mLaenge := System.Length(aPI);
  if(mLaenge <> 10)then
    raise Exception.CreateFmt('Fehler in "TProbe.StaticExtractPiDat" -> Länge des Parameters "aPI" ("%s") muss 10 sein und nicht %d',[aPI,mLaenge]);

  // Jahr aus PI
  s := System.Copy(aPi,1,2);
  TryStrToInt(s,mJahr);
  mJahr := mJahr + 2000;
  // Monat aus PI
  s := System.Copy(aPi,3,2);
  TryStrToInt(s,mMonat);
  // Tag aus PI
  s := System.Copy(aPi,5,2);
  TryStrToInt(s,mTag);
  try
    mDatum := EncodeDate(mJahr,mMonat,mTag);
    result := TConvertDatum.Static_DbDateStrToInt(FormatDateTime('yyyy-mm-dd',mDatum));
  except
    on E : Exception do
    raise EUngueltigesDatum.Create(E.Message);
  end;
end;

class function TProbe.StaticExtractPiJahr(const aPI: string): Integer;
var
  mLaenge,
  mJahr : integer;
  s : string;
begin
  mLaenge := System.Length(aPI);
  if(mLaenge <> 10)then
    raise Exception.CreateFmt('Fehler in "TProbe.StaticExtractPiJahr" -> Länge des Parameters "aPI" ("%s") muss 10 sein und nicht %d',[aPI,mLaenge]);

  s := System.Copy(aPi,1,2);
  TryStrToInt(s,mJahr);
  result := mJahr;
end;

class function TProbe.StaticExtractPiLfd(const aPI: string): Integer;
var
  mLaenge,
  mLfd : integer;
  s : string;
begin
  mLaenge := System.Length(aPI);
  if(mLaenge <> 10)then
    raise Exception.CreateFmt('Fehler in "TProbe.StaticExtractPiDat" -> Länge des Parameters "aPI" ("%s") ist muss 10 sein und nicht %d',[aPI,mLaenge]);

  s := System.Copy(aPi,7,Length(aPi));
  TryStrToInt(s,mLfd);
  result := mLfd;
end;

class function TProbe.StaticExtractPiMonat(const aPI: string): Integer;
var
  mLaenge,
  mJahr : integer;
  s : string;
begin
  mLaenge := System.Length(aPI);
  if(mLaenge <> 10)then
    raise Exception.CreateFmt('Fehler in "TProbe.StaticExtractPiMonat" -> Länge des Parameters "aPI" ("%s") ist muss 10 sein und nicht %d',[aPI,mLaenge]);

  s := System.Copy(aPi,3,2);
  TryStrToInt(s,mJahr);
  result := mJahr;
end;

class function TProbe.StaticExtractPiTag(const aPI: string): Integer;
var
  mLaenge,
  mJahr : integer;
  s : string;
begin
  mLaenge := System.Length(aPI);
  if(mLaenge <> 10)then
    raise Exception.CreateFmt('Fehler in "TProbe.StaticExtractPiTag" -> Länge des Parameters "aPI" ("%s") ist muss 10 sein und nicht %d',[aPI,mLaenge]);

  s := System.Copy(aPi,5,2);
  TryStrToInt(s,mJahr);
  result := mJahr;
end;

class function TProbe.StaticProbeExists(const aPI: string): Boolean;
var
  mDummy1 : integer;
  mDummy2 : word;
begin
  mDummy1 := 0;
  mDummy2 := 0;
  result := SuchPiEintrag(aPI, mDummy1, mDummy2);
end;

class function TProbe.StaticPruefDruckPBG(const aConString: string; aLadisProbe: ProbenType): Boolean;
var
  i : Integer;
  mProbe : TProbe;
begin
  mProbe := TProbe.Create(aConString);
  try
    result := mProbe.PruefDruckPBG(aLadisProbe);
  finally
    mProbe.Free;
  end;
end;

class procedure TProbe.StaticSetzeAlleTermine(const aConString: string; var aLadisProbe: ProbenType; aHeute: TTag; aStandardTerminTage: Integer);
var
  i : Integer;
  mLadisPruefsatz: PruefType;
  mLetzterTermin : TDateTime;
  mPruefauftrag : PPruefauftrag;
  mProbe : TProbe;
begin
  mProbe := TProbe.Create(aConString);
  try
    // Letzten Termin aus den Proben-Analysen suchen
    mLetzterTermin := mProbe.SucheLetztenTermin(aLadisProbe);

    for i:=1 to MaxPruefAuftrag
    do begin
      if (aLadisProbe.PruefAuftrag[i].Art > 0)
      then begin
        mPruefauftrag := @aLadisProbe.PruefAuftrag[i];
        mProbe.SetzeTermin(aLadisProbe.TerminDat,
                           aLadisProbe.TerminZeit,
                           aHeute,
                           aLadisProbe.PruefAuftrag[i].Art,
                           aStandardTerminTage,
                           mLetzterTermin,
                           mPruefAuftrag);
      end;
    end;//for
  finally
    mProbe.Free;
  end;
end;

class procedure TProbe.StaticSetzeTermin(const aConString: string; aProbeTermin, aTerminZeit: Integer; aHeute: TTag; aAnalyseNr, aStandardTerminTage: Integer; aLetzterTermin: TDateTime; aPruefAuftrag: PPruefAuftrag);
var
  mProbe : TProbe;
begin
  mProbe := TProbe.Create;
  try
    mProbe.SetzeTermin(aProbeTermin,
                       aTerminZeit
                       ,aHeute
                       ,aAnalyseNr
                       ,aStandardTerminTage
                       ,aLetzterTermin
                       ,aPruefAuftrag);
  finally
    mProbe.Free;
  end;
end;

class function TProbe.StaticSucheLetztenTermin(aLadisProbe: ProbenType): TDateTime;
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

class function TProbe.Static_GetPI(aProbe: ProbenType): string;
var
  mProbe : TProbe;
begin
  mProbe := TProbe.Create;
  try
    mProbe.LadisProbe := aProbe;
    result := mProbe.GetPI;
  finally
    mProbe.Free;
  end;
end;

class function TProbe.Static_GetPI(aPiDat: TTag; aPiLfd: integer): string;
var
  mLadisProbe : ProbenType;
begin
  FillChar(mLadisProbe, SizeOf(mLadisProbe),0);
  mLadisProbe.PiDat := aPiDat;
  mLadisProbe.PiLfd := aPiLfd;
  result := Static_GetPI(mLadisProbe);
end;

function TProbe.SucheLetztenTermin(aLadisProbe: ProbenType): TDateTime;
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


{
*************************************************************************************************************************************************************************************************************************************************** TProbenListe ***************************************************************************************************************************************************************************************************************************************************
}
function TProbenListe.Find(const aPI: string; aIsSorted: Boolean = false): Integer;
var
  mProbenListe : TProbenListe;
begin
  result := -1;
  mProbenListe := TProbenListe.create;
  try
    Find(aPI, mProbenListe, aIsSorted);
    if(mProbenListe.count > 0)then
      result := 0;
  finally
    FreeAndNil(mProbenListe);
  end;
end;

function TProbenListe.Find(const aPI: string; aFindList: TProbenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0; aCount: Integer = 0): Boolean;
var
  mIndex : integer;
  mSuchProbe : TProbe;
  mLadisProbe : ProbenType;
begin
  result := false;
  mSuchProbe := TProbe.Create;
  try
    FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
    if(not aIsSorted)then
      Sort(TSortPi.Create);

    mLadisProbe.PiDat := TProbe.StaticExtractPiDat(aPI);
    mLadisProbe.PiLfd := TProbe.StaticExtractPiLfd(aPI);
    mSuchProbe.LadisProbe := mLadisProbe;

    if  TArray.BinarySearch<TProbe>(self.ToArray, mSuchProbe, mIndex, TSortPi.Create, 0, self.count) then
//    if self.BinarySearch (mProbe,mIndex,TSortPi.Create) then
    begin
      aFindList.Add(Self.Extract(self.Items[mIndex]));
      Find(aPI, aFindList, cIsSorted, mIndex, self.Count);
    end;
    result := (aFindList.Count > 0);
  finally
    FreeAndNil(mSuchProbe);
  end;
end;

procedure TProbenListe.FuelleAusArchiv(aMonatJahrListe: TList<Integer>; aMitPruefsaetze: Boolean = true);
var
  i : integer;
begin
  for i := 0 to aMonatJahrListe.Count -1 do
  begin
    OpenArchiv(aMonatJahrListe[i]);
    if(aMonatJahrListe[i] = 0)then
      FuelleAusArchivPrim(ProbenVz, @LoadProbe, aMitPruefsaetze)
    else
      FuelleAusArchivPrim(ArProbenVz, @LoadArProbe, aMitPruefsaetze);
  end;//for
end;

procedure TProbenListe.FuelleAusArchivPrim(aMvz: TMVerz; aLoadProbeProc : TLoadProbeProc; aMitPruefsaetze: Boolean = true);
var
  sn : integer;
  mPiSatz : ProbenType;
  mProbe : TProbe;
  mFound : Boolean;
  mPiStr : aString;
begin
  aMvz.FirstStr(mPiStr,sn,mFound);
  while mFound do
  begin
    aLoadProbeProc(sn, mPiSatz);
    mProbe := TProbe.Create;
    mProbe.LadisProbe := mPiSatz;
    mProbe.Datei := aMvz.FileName;
    mProbe.SatzNr := sn;
    if aMitPruefsaetze then
      mProbe.FuellePruefauftragsListe;
    Add(mProbe);
    aMvz.NextStr(mPiStr,sn,mFound);
  end;//while
end;

{
*********************************************************************************************************************************************************************************************************************************************** TProbenListe.TSortPi ***********************************************************************************************************************************************************************************************************************************************
}
function TProbenListe.TSortPi.Compare(const aProbe1, aProbe2: TProbe): Integer;
begin
  result := StrToInt(aProbe1.GetPI) - StrToInt(aProbe2.GetPI);
end;




end.
