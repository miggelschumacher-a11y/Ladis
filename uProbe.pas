unit uProbe;

interface

uses
  {$ifdef UnitTestActive }
  uUnitTestHelper,
  {$endif}
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, Mvz,uException,
  uPruefSatz, uKunde, System.Generics.Collections, Generics.Collections, uObjectList, uProbeConst,
  System.Generics.Defaults, uAnalyseDB, uNummernliste, uBasisList, uLadisProgressForm, uProbenAnalyse;

type
  TPbPruefResult = (pfrKeineSuche,
                    pfrKeineProbeGeladen,
                    pfrFalscheProbeGeladen,
                    pfrOk
                   );
  TVorgabeTageFn = function (out aVorgabeTage : integer): Boolean of object;
  EUngueltigesDatum = class(ELadisException)
  end;

  EUngueltigePI = class(ELadisException)
  end;


  //1 Pruefauftrag-Genehmigung
  TGenehmigung = class(TInterfacedObject)
  private
    fGenehmigt: Boolean;
    fPruefauftragIndex: Integer;
    fPruefauftragIstVorhanden: Boolean;
  public
    property Genehmigt: Boolean read fGenehmigt write fGenehmigt;
    property PruefauftragIndex: Integer read fPruefauftragIndex write fPruefauftragIndex;
    property PruefauftragIstVorhanden: Boolean read fPruefauftragIstVorhanden write fPruefauftragIstVorhanden;
  end;

  TGenehmigungsListe = class(TObjectList<TGenehmigung>)
  end;

  {{
  Besteht aus "PI" und "Ulfd" des Ladis-Pruefsatzes.
  }
  TProbenIdent = class(TObject)
  private
    fPI: Int64;
    fUlfd: Integer;
  public
    property PI: Int64 read fPI write fPI;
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
    function FindPI(aPI: int64; aIsSorted: Boolean = false): Boolean;
    function FindSatz(aPI: Int64; aULfd: Integer; aIsSorted: Boolean = false): Boolean;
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
    fLaufend: Boolean;
    fGenehmigungen: TGenehmigungsListe;
    fNetJobNr: Integer;
    fProbenVzPtr: TMVerz;
    fLocked: Boolean;
    procedure DateiSpeicherReservieren;
    function GetProbePruefauftraege(Index: Integer): TPruefAuftrag;
    procedure SetProbePruefauftraege(Index: Integer; Value: TPruefAuftrag);
    procedure SetLadisProbe(Value: ProbenType);
    {{
    Prueft und koorigiert gebenenfalls die Felder PBDat und PBLfd des ProbenPrueftrages und des Pruefsatzes.
    }
    function PruefePB(var aPbDat, aPbLfd: Integer; out aPI: string): TPbPruefResult; overload;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure FuellePruefauftragsListe; overload;
    procedure FuellePruefauftragsListe(aPruefArr: PPruefArrayType); overload;
    procedure AddAnalyse(aPruefSatz: TPruefsatz);
    function Copy: TProbe;
    procedure DatenDateiSchluesselErzeugen;
    function GetPI: string;
    procedure IndexDateiSchluesselErzeugen;
    function LoadProbe(const aPI: string; aMitPruefsaetze: Boolean = true): Boolean;
    function LoadProbePerPIundKunde(const aPI: string; aKundeNr: Integer; aMitPruefsaetze: Boolean = true): Boolean;
    procedure RemoveAnalyse(aPruefSatz: TPruefsatz);
    procedure SaveNeuProbe(aProbeAnalyseListe: TProbenAnalysenListe = nil);
    function SaveProbe(aProbeAnalyseListe: TProbenAnalysenListe = nil): TSaveAction;
    procedure SaveProbeInDatei(aProbeAnalyseListe: TProbenAnalysenListe = nil);
    procedure SetKunden(aQuelle: TKundenListe);
    class function Static_GetPI(aProbe: ProbenType): string; overload;
    class function Static_GetPI(aPiDat: TTag; aPiLfd: integer): string; overload;
    function ProbeExists(const aPI: string; aMsgReceiver: THandle = 0): Boolean;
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
    procedure UnLockRecord;
    {{
    Prüft zunächst, ob die Probe abgeschlossen ist.
    Wenn nicht, wird der Status aller Prüfaufträge, die eine Analyse-Nummer haben, geprüft.
    Wenn alle abgeschlossen sind, wird auch die Probe abgeschlossen.
    Der Parameter "aAbschlussWennKeineAnalysenVorhanden" entscheidet, ob die Probe abgeschlossen wird wenn sie keine Analysen enthält
    }
    function EvalAbschluss(aAbschlussWennKeineAnalysenVorhanden: Boolean; aLadisProgressForm: TLadisProgressForm = nil): Boolean;
    function LockRecord(aProbe: ProbenType; aMsgReceiver: THandle = 0): Boolean; overload;
    function LockRecord(aMsgReceiver: THandle = 0): Boolean; overload;
    class function StaticExtractPiDat(const aPI: string): Integer; static;
    class function StaticPIisValid(const aPI: string; aCheckPI_Datum: Boolean = true): Boolean; static;
    class function StaticGenehmigt(aLadisProbe: ProbenType; aUlfd: Integer): Boolean; static;
    class function StaticExtractPiJahr(const aPI: string): Integer; static;
    function SucheProbeArchiv(const aPI: string; aMsgReceiver: THandle = 0): Integer;
    class function StaticExtractPiLfd(const aPI: string): Integer; static;
    function SucheProbeLaufend(const aPI: string; aMsgReceiver: THandle = 0): Integer;
    function AddJob(const aName: string): Integer;
    class function StaticExtractPiMonat(const aPI: string): Integer; static;
    class function StaticExtractPiTag(const aPI: string): Integer; static;
    function HolePruefauftragKundeNr(aIndex: Integer): Integer;
    function LoadProbePerPB(const aPbNr: string; aMitPruefSatz: Boolean = true; aMonateZurueck: Integer = 11): Boolean;
    function FindPruefAuftragPerPbNr(const aPbNr: string): Integer;
    procedure KeinProbenbegleitschein(aLadisProbe: ProbenType);
    function PruefeEineGenehmigung(aPruefauftragIndex: Integer): Boolean;
    function PruefeGenehmigungen: Boolean;
    function Genehmigt(aUlfd: Integer): Boolean;
    procedure PruefauftragWiederOeffnen(const aPruefberichtsNr: string; aUlfd: integer);
    class procedure StaticPruefauftragWiederOeffnen(const aPruefberichtsNr: string; aUlfd: Integer); static;
    class function StaticGetMonatJahr(const aPI: string): Integer; static;
    class function StaticDateToPI(aDatum: TDateTime; aStartPI: Integer = 0): string; static;
    {{
    Die Routine prüft die gemeinsamen Felder der Proben-Prüfaufträge mit den Prüfaufträgen
    und passt die Prüfauftrags-Felder gegebenenfalls an.
    Wenn mindestens eine Anpassung vorgenommen wurde, wird true zurückgegeben.
    Wenn nichts angepasst werden musste, wird false zurückgegeben.
    }
    function Repair(aPruefSatzListe: TPruefsatzListe; aNurPruefen: Boolean; aProtokoll: TStringlist = nil): Boolean;
    {{
    Prueft und koorigiert gebenenfalls die Felder PBDat und PBLfd des des Pruefsatzes.
    }
    function PruefePB(var aPruefAuftrag: TPruefauftrag; aPruefSatz: TPruefsatz): Boolean; overload;
    function GetHistorie: string;
    function GetInfo: string;
    function GetPA_Bemerkung: string;
    class procedure StaticExtractPIundUlfd(const aText: string; var aPI: string; var aUlfd: Integer); static;
    procedure AlleKundenInKundenListe;
    procedure KundeInKundenListe(aKundeAuftragIndex: Integer);
    property KundenAuftrag: string read fKundenAuftrag write fKundenAuftrag;
    property LadisProbe: ProbenType read fLadisProbe write SetLadisProbe;
    property MonatJahr: Word read fMonatJahr write fMonatJahr;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property SatzNr: Integer read fSatzNr write fSatzNr;
    property Status: TProbeConst.TStatus read fAktion write fAktion;
    property KundenListe: TKundenListe read fKundenListe write fKundenListe;
    property Laufend: Boolean read fLaufend write fLaufend;
    property ProbePruefauftraege[Index: Integer]: TPruefAuftrag read GetProbePruefauftraege write SetProbePruefauftraege;
    property Datei: string read fDatei write fDatei;
    property Genehmigungen: TGenehmigungsListe read fGenehmigungen write fGenehmigungen;
    property Locked: Boolean read fLocked;
  end;

  TProbenListe = class(TBasisList<TProbe>)
  private
    fMitInfo: Boolean;
    fAbbruch: Boolean;
    fNurLaufende: Boolean;
    fonAbbruch: TNotifyEvent;
    procedure FuelleAusArchivPrim(aMvz: TMVerz; aLoadProbeProc : TLoadProbeProc; aMitPruefsaetze: Boolean = true);
  public
    type
      TSortPi = class(TComparer<TProbe>)
        function Compare(const aProbe1, aProbe2: TProbe): Integer; override;
      end;

    function FindFirst(const aPI: string; var aProbe: TProbe; aIsSorted: Boolean = false): Boolean; overload;
    function FindPI(const aPI: string; aFindList: TProbenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean; overload;
    procedure FuelleAusArchiv(aMonatJahrListe: TNummernListe; aMitPruefsaetze: Boolean = true);
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aProbe: ProbenType): Boolean; overload;
    procedure FuelleAusLadis(aVonDatum, aBisDatum: TDateTime);
    function GetAnzRecords(aFileStream: TFileStream = nil): Integer;
    function AddEineProbe(const aPI: string): Boolean;
    property Abbruch: Boolean read fAbbruch write fAbbruch;
    property MitInfo: Boolean read fMitInfo write fMitInfo;
    property NurLaufende: Boolean read fNurLaufende write fNurLaufende;
    property onAbbruch: TNotifyEvent read fonAbbruch write fonAbbruch;
  end;

implementation

uses
  NetzIO, Sonstig, Calls, uAnalyse, uGlimsProbePruefauftrag, Math, uConvertDatum, JclStrings,
  dKalender, DateUtils, uDatei, System.IOUtils, uInfoTextManager, Probe1, dSyncDB, uReturnCheck;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenIdentListe ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenIdentListe.FindPI(aPI: int64; aIsSorted: Boolean = false): Boolean;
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

function TProbenIdentListe.FindSatz(aPI: Int64; aULfd: Integer; aIsSorted: Boolean = false): Boolean;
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
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenIdentListe.TSortPi *******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenIdentListe.TSortPi.Compare(const aIdent1, aIdent2: TProbenIdent): Integer;
begin
  result := aIdent1.PI - aIdent2.PI;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenIdentListe.TSortPiUlfd *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenIdentListe.TSortPiUlfd.Compare(const aIdent1, aIdent2: TProbenIdent): Integer;
begin
  result := aIdent1.PI - aIdent2.PI;
  if (result = 0) then
    result := aIdent1.Ulfd - aIdent2.Ulfd;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbe ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbe.Create;
begin
  inherited Create;
  FPruefsatzListe:= TPruefsatzListe.Create;
  FKundenListe := TKundenListe.Create;
  fGenehmigungen := TGenehmigungsListe.Create();
end;

destructor TProbe.Destroy;
begin
  FreeAndNil(fGenehmigungen);
  PruefsatzListe.Free;
  KundenListe.Free;
  inherited Destroy;
end;

procedure TProbe.AddAnalyse(aPruefSatz: TPruefsatz);
begin
  PruefsatzListe.Add(aPruefSatz);
end;

function TProbe.AddJob(const aName: string): Integer;
var i : integer;
begin
  Result:=0;
  for i:=1 to 100 do
  begin
    if (Sonstig.JobList[i].Active = 0) then
    begin
      Sonstig.JobList[i].Active := 1;
      Sonstig.JobList[i].Name := aName;
      result := i;
      exit;
    end; //if
  end;//for
end;

procedure TProbe.AlleKundenInKundenListe;
begin
  KundenListe.Clear;
  KundeInKundenListe(LadisProbe.KundenNummer0);
  KundeInKundenListe(LadisProbe.KundenNummer1);
  KundeInKundenListe(LadisProbe.KundenNummer2);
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

{{
Prüft zunächst, ob die Probe abgeschlossen ist.
Wenn nicht, wird der Status aller Prüfaufträge, die eine Analyse-Nummer haben, geprüft.
Wenn alle abgeschlossen sind, wird auch die Probe abgeschlossen.
Der Parameter "aAbschlussWennKeineAnalysenVorhanden" entscheidet, ob die Probe abgeschlossen wird wenn sie keine Analysen enthält
}
function TProbe.EvalAbschluss(aAbschlussWennKeineAnalysenVorhanden: Boolean; aLadisProgressForm: TLadisProgressForm = nil): Boolean;
var
  i: integer;
  mAlleAbgeschlossen: Boolean;
  mAnalysenVorhanden: Boolean;
begin
  if (fLadisProbe.Abgeschlossen = 1)
  then begin
    result := false;
    exit;
  end;//if

  mAlleAbgeschlossen := true;
  mAnalysenVorhanden := false;

  for I := 1 to Length(fLadisProbe.PruefAuftrag)
  do begin
    if Assigned(aLadisProgressForm)
    and aLadisProgressForm.Abbruch
    then exit;

    if(fLadisProbe.PruefAuftrag[i].Art <= 0)
    then continue;

    mAnalysenVorhanden := true;

    //   TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
    if not (fLadisProbe.PruefAuftrag[i].Status = Integer(TPruefStatus.psZu))
    then begin
      mAlleAbgeschlossen := false;
      break;
    end;//if
  end;//for

  result :=   (aAbschlussWennKeineAnalysenVorhanden and mAlleAbgeschlossen)
            or(not aAbschlussWennKeineAnalysenVorhanden and mAnalysenVorhanden and mAlleAbgeschlossen);
end;

function TProbe.FindPruefAuftragPerPbNr(const aPbNr: string): Integer;
var
  i : integer;
begin
  result := 0;
  for I := 1 to Length(fLadisProbe.PruefAuftrag)
  do begin
    if(GetPiKey(fLadisProbe.PruefAuftrag[i].PbDat,fLadisProbe.PruefAuftrag[i].PbLfd) = aPbNr)
    then begin
      result := i;
      exit;
    end;//if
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

function TProbe.Genehmigt(aUlfd: Integer): Boolean;
var
  i : integer;
begin
  result := PruefeEineGenehmigung(aUlfd);

  // Falls die Prüfsatz-Liste geladen wurde, diese zuerst prüfen.
//for I := 0 to PruefsatzListe.Count - 1
//do begin
//  if (PruefsatzListe[i].LadisPruefsatz.ULfd = aUlfd)
//  then begin
//    result := PruefsatzListe[i].LadisPruefsatz.PBGenehmigung.Genehmigt = 1;
//    break;
//  end;
//end;//for

//for I := 1 to Length(LadisProbe.PruefAuftrag)
//do begin
//  if (i = aUlfd)
//  then begin
//    // Wenn result „true“ ist, wurde die Genehmigung bereits in der Prüfsatz-Liste gefunden
//    if(result = true)
//    // Den Genehmigungsstatus in den Prüfauftrag der Probe eintragen
//    then LadisProbe.PruefAuftrag[i].Genehmigt = 1
//    // result ist "false"
//    // In den Prüf-Sätzen wurde also kein Genehmigungsstatus mit dem Wert "true" gefunden.
//    // Der dazugehörige Prüfsatz wird hier jetzt nicht mit dem Status “Genehmigt“ versehen!
//    else result := (LadisProbe.PruefAuftrag[i].Genehmigt = 1);
//    exit;
//  end;
//end;//for
end;

function TProbe.GetHistorie: string;
var
  s: astring;
  mLadisProbe: ProbenType;
begin
  mLadisProbe := LadisProbe;

  GetStr(s,
         mLadisProbe.Historie,
         SizeOf(mLadisProbe.Historie));
  result := s;
end;

function TProbe.GetInfo: string;
var
  s: astring;
  mLadisProbe: ProbenType;
begin
  mLadisProbe := LadisProbe;
  GetStr(s,
         mLadisProbe.Infos,
         SizeOf(mLadisProbe.Infos));
  result := s;
end;

function TProbe.GetPA_Bemerkung: string;
var
  s: astring;
  mLadisProbe: ProbenType;
begin
  mLadisProbe := LadisProbe;
  GetStr(s,
         mLadisProbe.PaBemerkung,
         SizeOf(mLadisProbe.PaBemerkung));
  result := s;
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

procedure TProbe.KundeInKundenListe(aKundeAuftragIndex: Integer);
var
  mKusatz: KundenType;
begin
  if aKundeAuftragIndex<= 0
  then exit;

  GetKunde(aKundeAuftragIndex, mKusatz);
  if not Assigned(KundenListe.FindByKundeNr(mKuSatz.Nummer))
  then KundenListe.Add(TKunde.Create(mKusatz));
end;

function TProbe.LoadProbe(const aPI: string; aMitPruefsaetze: Boolean = true): Boolean;
begin
  result := false;
  Clear(FLadisProbe,Sizeof(FLadisProbe));

  if (SuchPiEintrag(aPI, FSatzNr, FMonatJahr))
  then begin
    if (FMonatJahr = 0)
    then Calls.LoadProbe(FSatzNr ,FLadisProbe)
    // Archiv-Datei wird in "SuchPiEintrag" geoeffnet
    else Calls.LoadArProbe(FSatzNr ,FLadisProbe);

    {$ifdef UnitTestActive }
    gUnitTestHelper.CallCountLoadProbe := gUnitTestHelper.CallCountLoadProbe + 1;
    {$endif}

    if aMitPruefSaetze
    then FuellePruefauftragsListe();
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
    if (fSatzNr > 0)
    then begin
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

function TProbe.LoadProbePerPIundKunde(const aPI: string; aKundeNr: Integer; aMitPruefsaetze: Boolean = true): Boolean;
var
  mProbenKey: string;
begin
  result := false;
  Clear(FLadisProbe,Sizeof(FLadisProbe));

  mProbenKey := GetProbenKey(aKundeNr,
                             TProbe.StaticExtractPiDat(aPI),
                             TProbe.StaticExtractPiLfd(aPI));

  fMonatJahr := Tprobe.StaticGetMonatJahr(aPI);

  if (fMonatJahr = 0)
  then begin
    fSatzNr :=ProbenVz.ReadStr(mProbenKey);
    Calls.LoadProbe(fSatzNr ,FLadisProbe);
    result := true;
  end else
  begin
    fSatzNr:= ArProbenVz.ReadStr(mProbenKey);
    OpenArchiv(fMonatJahr);
    Calls.LoadArProbe(fSatzNr ,FLadisProbe);
    result := true;
  end;//if

  if result
  and aMitPruefSaetze
  then FuellePruefauftragsListe();
end;

function TProbe.LockRecord(aProbe: ProbenType; aMsgReceiver: THandle = 0): Boolean;
begin
  result := false;
  fLadisProbe := aProbe;

  if ProbeExists(GetPI,aMsgReceiver)
  then begin
    fNetJobNr := AddJob('TProbe.LockRecord');

    if self.Laufend
    then fLocked := NetLock(fProben, fSatznr , fNetJobNr, aMsgReceiver)
    else fLocked := NetLock(fArProben, fSatznr , fNetJobNr, aMsgReceiver);

    result := Locked;
end;
end;

function TProbe.LockRecord(aMsgReceiver: THandle = 0): Boolean;
begin
  result := LockRecord(LadisProbe,aMsgReceiver);
end;

function TProbe.ProbeExists(const aPI: string; aMsgReceiver: THandle = 0): Boolean;
begin
  result := false;
  try
    Laufend := true;
    MonatJahr := GetMJ(TProbe.StaticExtractPiMonat(aPI),
                       TProbe.StaticExtractPiJahr(aPI));

    fSatzNr := SucheProbeLaufend(aPI, aMsgReceiver);
    if (fSatzNr > 0)
    and (fSatzNr < fFilesize(fPruef))
    then begin
      result := true;
      fProbenVzPtr := ProbenVZ;
      exit;
    end;

    fSatzNr := SucheProbeArchiv(aPI, aMsgReceiver);
    if (fSatzNr > 0)
    and (fSatzNr < fFilesize(fArPruef))
    then begin
      Laufend := false;
      result := true;
      fProbenVzPtr := ArProbenVZ;
      exit;
    end;
  except
    on E : Exception do
    begin
      LadisMessage(E.Message);
      exit;
    end;
  end;
end;

procedure TProbe.PruefauftragWiederOeffnen(const aPruefberichtsNr: string; aUlfd: integer);
var
  mLadisProbe: ProbenType;
  mLadisPruefSatz: PruefType;
  mDummyForm : TProbeAuswahl;
  mNetJobNr: Byte;
  mPruefSatz: TPruefsatz;
  mPruefKey: string;
  mMerkProbenSatz: ProbenType;
begin
  mMerkProbenSatz := fLadisProbe;
  if (Trim(aPruefberichtsNr) = '')
  then raise ELadisException.Create('TProbe.PruefauftragWiederOeffnen'+#13#10+'PB-Nr: "%s" ist nicht gesetzt!');

  mPruefSatz:= TPruefsatz.Create;;
  mDummyForm := TProbeAuswahl.Create(nil);
  try
    mNetJobNr:= mDummyForm.NetJobNr;
    // Probe laden
    if not LoadProbePerPB(aPruefberichtsNr)
    then raise ELadisException.CreateFmt('TProbe.PruefauftragWiederOeffnen'+#13#10+'Probe konnte nicht mit PB-Nr: "%s" geladen werden!',[aPruefberichtsNr]);

    // Sperren
    if NetLock(fProben,fSatzNr,mNetJobNr)=false
    then raise ELadisException.CreateFmt('PI: "%s" ist momentan in Arbeit!',[GetPI]);

    if (fMonatJahr > 0)
    then begin
      // hier alle PB-Analysen und PI-Rumpf aus dem Archiv holen und im laufenden Teil speichern und im Archiv löschen
      // und das Kennzeichen "abgeschlossen" wieder wegnehmen
      //OpenArchiv(fMonatJahr);
      //mLadisProbe := self.fLadisProbe;
      //SaveArProbe(fSatzNr,mLadisProbe);
      // einmal komplett ummodeln und neues snr+ArchivMJ merken
      // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
      // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
      if not (TReturnCheck.StaticCheck(MovePiArchivToLfd(fLadisProbe.PiDat,
                                       fLadisProbe.PiLfd,
                                       fSatzNr,
                                       fMonatJahr)))
      then begin
        fLadisProbe := mMerkProbenSatz;
        exit;
      end;//if

      LoadProbePerPB(aPruefberichtsNr);
      //trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' wurde wieder geöffnet, Analyse hinzugefügt.');
    end;//if

    mPruefKey := TPruefSatz.StaticGetPruefKey(LadisProbe.PIDat, LadisProbe.PILfd, aUlfd);
    // Pruefsatz laden
    if not mPruefSatz.LoadPruefsatz(mPruefKey)
    then raise ELadisException.CreateFmt( 'TProbe.PruefauftragWiederOeffnen'
                                          +#13#10+'PI:"%s" PB-Nr: "%s"'
                                          +#13#10+'Pruefsatz mit Ulfd: "%d" konnte nicht geladen werden!',
                                          [GetPI,aPruefberichtsNr,aUlfd]);

    mLadisPruefSatz := mPruefSatz.LadisPruefSatz;

    if LadisProbe.Abgeschlossen=1
    then begin
      fLadisProbe.Abgeschlossen:=0;
      fLadisProbe.Gesamtergebnis:=0;
      fLadisProbe.KopieNr := fLadisProbe.KopieNr+1;
    end; //if

    if fLadisProbe.PruefAuftrag[aUlfd].Art>0
    then begin
      if fLadisProbe.PruefAuftrag[aUlfd].Status=2
      then begin
        fLadisProbe.PruefAuftrag[aUlfd].Status:=1;  // fertig, entschieden, druckbar
        fLadisProbe.PruefAuftrag[aUlfd].FibuAusgegeben_:=0;
      end; //if

      if mLadisPruefSatz.Status=2
      then begin
        mLadisPruefSatz.Status:=1;
        mLadisPruefSatz.PbKorrNr:=mLadisPruefSatz.PbKorrNr+1;
        mPruefSatz.LadisPruefSatz := mLadisPruefSatz;
        mPruefSatz.SavePruefSatz();

//        TSyncData.StaticSetGenehmigt(GetPI,
//                                     aUlfd,
//                                     0, // aGenehmigt,
//                                     0, // aMitarbeiterNr,
//                                     0, // aDatum
//                                     );
      end; //if
    end; //if

//    StaticGenehmigungPruefAuftrag(fLadisProbe,
//                                            mPruefSatz,
//                                            true //aResetChangeStatus
//                                            );

    SaveProbe;
  finally
    NetUnlock(fProben,fSatzNr,mNetJobNr);
    mPruefSatz.Free;
    mDummyForm.Close;
  end;
end;

function TProbe.PruefeEineGenehmigung(aPruefauftragIndex: Integer): Boolean;
begin
  result := (fLadisProbe.PruefAuftrag[aPruefauftragIndex].Genehmigt = 1);
end;

function TProbe.PruefeGenehmigungen: Boolean;
var
  I : Integer;
  mGenehmigung : TGenehmigung;
begin
  Genehmigungen.Clear;
  for I := 1 to Length(fLadisProbe.PruefAuftrag)
  do begin
    mGenehmigung  := TGenehmigung.Create();
    mGenehmigung.PruefauftragIndex := i;
    Genehmigungen.Add(mGenehmigung);

    if (fLadisProbe.PruefAuftrag[i].Art <= 0)
    then Continue;

    mGenehmigung.PruefauftragIstVorhanden := true;
    if PruefeEineGenehmigung(i)
    then mGenehmigung.Genehmigt := true;
  end;//for
end;

{{
Prueft und koorigiert gebenenfalls die Felder PBDat und PBLfd des ProbenPrueftrages und des Pruefsatzes.
}
function TProbe.PruefePB(var aPbDat, aPbLfd: Integer; out aPI: string): TPbPruefResult;
var
  mArbeitsProbe: TProbe;
begin
  result := pfrKeineSuche;
  aPI := '';
  mArbeitsProbe := TProbe.Create();
  try
    if (aPbDat > 0)
    and(aPbLfd > 0)
    then begin
       if (not mArbeitsProbe.LoadProbePerPB(TPruefSatz.StaticGetPB(aPbDat,aPbLfd),
                                            false // aMitPruefSatz
                                           ))
       then begin
         result := pfrKeineProbeGeladen;
         aPbDat := 0;
         aPbLfd := 0;
         exit;
       end;//if

       if (mArbeitsProbe.GetPI <> GetPI)
       then begin
         result := pfrFalscheProbeGeladen;
         aPbDat := 0;
         aPbLfd := 0;
         aPI := GetPI;
         exit;
       end;//if

       aPI := mArbeitsProbe.GetPI;
       result := pfrOk;
    end;//if
  finally
    mArbeitsProbe.Free;
  end;
end;

{{
Prueft und koorigiert gebenenfalls die Felder PBDat und PBLfd des des Pruefsatzes.
}
function TProbe.PruefePB(var aPruefAuftrag: TPruefauftrag; aPruefSatz: TPruefsatz): Boolean;
var
  mArbeitsProbe: TProbe;
  mPBDat: Integer;
  mPBLfd: Integer;
  mPI: string;
begin
  mPBLfd := 0;
  mPBDat := 0;
  mArbeitsProbe := TProbe.Create();
  try
//    if PruefePbPrim(aPruefAuftrag.PBDat,
//                    aPruefAuftrag.PBLfd,
//                    mPI) = pfrOk
//    then begin
//
//    end; // if


//    if(aPruefSatzPtr.LadisPruefSatz.PBDat > 0)
//    and(aPruefSatzPtr.LadisPruefSatz.PBLfd > 0)
//    and not mArbeitsProbe.LoadProbePerPB(TPruefSatz.StaticGetPB(aPruefSatzPtr.LadisPruefSatz.PBDat,
//                                                                aPruefSatzPtr.LadisPruefSatz.PBLfd),
//                                        false // aMitPruefSatz
//                                        )
//    and(aArbeitsProbe.GetPI = GetPI)
//    then begin
//      mPBDat:= aPruefSatzPtr.LadisPruefSatz.PBDat;
//      mPBLfd:= aPruefSatzPtr.LadisPruefSatz.PBLfd;
//    end;//if
  finally
    mArbeitsProbe.Free;
  end;
end;

procedure TProbe.RemoveAnalyse(aPruefSatz: TPruefsatz);
begin
  PruefsatzListe.Remove(aPruefSatz);
end;

{{
Die Routine prüft die gemeinsamen Felder der Proben-Prüfaufträge mit den Prüfaufträgen
und passt die Prüfauftrags-Felder gegebenenfalls an.
Wenn mindestens eine Anpassung vorgenommen wurde, wird true zurückgegeben.
Wenn nichts angepasst werden musste, wird false zurückgegeben.
}
function TProbe.Repair(aPruefSatzListe: TPruefsatzListe; aNurPruefen: Boolean; aProtokoll: TStringlist = nil): Boolean;
var
  I: Integer;
  mPruefSatzPtr: TPruefSatz;
  mLadisPruefSatz: PruefType;
  mPruefSatzGeaendert: Boolean;
  mSortUlfd: TPruefsatzListe.TSortUlfd;
  mPBDat: Integer;
  mPBLfd: Integer;
  mPI: string;
  mPbPruefResult1,
  mPbPruefResult2 : TPbPruefResult;
  //-------
  procedure DoProtokoll(const aText: string);
  begin
    if Assigned(aProtokoll)
    then aProtokoll.Add(aText);
  end;
  //-------
begin
exit;
  result := false;
  mSortUlfd:= TPruefsatzListe.TSortUlfd.Create;
  try
    aPruefSatzListe.Sort(mSortUlfd);
  finally
    mSortUlfd.Free;
  end;

// Prüfsätze reparieren
  for I := 1 to Length(fLadisProbe.PruefAuftrag)
  do begin
    mPruefSatzGeaendert := false;
    mPruefSatzPtr := aPruefSatzListe.FindPI_Ulfd(GetPI,
                                                 i, // Ulfd
                                                 true // ist sortiert
                                                 );

    // Wurde der Prüfsatz gefunden?
    if not Assigned(mPruefSatzPtr)
    // Der Prüfsatz wurde nicht gefunden
    then Continue;

    mLadisPruefSatz := mPruefSatzPtr.LadisPruefSatz;

    if(fLadisProbe.PruefAuftrag[i].Art <> mPruefSatzPtr.LadisPruefSatz.AnalyseArt)
    then begin
      if not aNurPruefen
      then begin
        mPruefSatzGeaendert := true;
        DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.AnalysArt von %d zu ProbePruefauftrag.Art %d geändert.',
                    [GetPI,
                     mLadisPruefSatz.Ulfd,
                     fLadisProbe.PruefAuftrag[i].Art,
                     mLadisPruefSatz.AnalyseArt
                     ]));
        mLadisPruefSatz.AnalyseArt := fLadisProbe.PruefAuftrag[i].Art;
      end
      else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.AnalysArt %d und ProbePruefauftrag.Art %d sind ungleich.',
                       [GetPI,
                        mLadisPruefSatz.Ulfd,
                        fLadisProbe.PruefAuftrag[i].Art,
                        mLadisPruefSatz.AnalyseArt
                       ]));
    end;//if

    mPbDat := fLadisProbe.PruefAuftrag[i].PbDat;
    mPbLfd := fLadisProbe.PruefAuftrag[i].PbLfd;

    mPbPruefResult1 := PruefePB(mPbDat,
                                mPbLfd,
                                mPI);

    if(mPbPruefResult1 in [pfrFalscheProbeGeladen,pfrFalscheProbeGeladen])
    then begin
      mPbDat := mLadisPruefSatz.PbDat;
      mPbLfd := mLadisPruefSatz.PbLfd;
      mPbPruefResult1 := PruefePB(mPbDat,
                                  mPbLfd,
                                  mPI);
    end;//if

    if(mPbPruefResult1 in [pfrOk,pfrFalscheProbeGeladen,pfrFalscheProbeGeladen])
    then begin
      fLadisProbe.PruefAuftrag[i].PbDat := mPbDat;
      fLadisProbe.PruefAuftrag[i].PbLfd := mPbLfd;
      mLadisPruefSatz.PbDat := mPbDat;
      mLadisPruefSatz.PbLfd := mPbLfd;
    end;//if



  //  pfrKeineSuche,
  //                  pfrProbeNichtGeladen,
  //                  pfrFalscheProbeGeladen,
  //                  pfrOk
  //  if(mPbPruefResult1 = pfrOk)
  //  then begin
  //    if (fLadisProbe.PruefAuftrag[i].PBDat <> mPruefSatzPtr.PbDat)
  //    then begin
  //      if not aNurPruefen
  //      then begin
  //        mPruefSatzGeaendert := true;
  //        DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PBDat von %d zu ProbePruefauftrag.PBDat %d geändert.',
  //                          [GetPI,
  //                          mLadisPruefSatz.Ulfd,
  //                          fLadisProbe.PruefAuftrag[i].PBDat,
  //                          mLadisPruefSatz.PBDat
  //                          ]));
  //        mLadisPruefSatz.PBDat := fLadisProbe.PruefAuftrag[i].PbDat;
  //      end
  //      else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PBDat %d und ProbePruefauftrag.PBDat %d sind ungleich.',
  //                        [GetPI,
  //                        mLadisPruefSatz.Ulfd,
  //                        fLadisProbe.PruefAuftrag[i].PBDat,
  //                        mLadisPruefSatz.PBDat
  //                        ]));
  //
  //      if(fLadisProbe.PruefAuftrag[i].PBLfd <> mPruefSatzPtr.LadisPruefSatz.PBLfd)
  //      then begin
  //        if not aNurPruefen
  //        then begin
  //          mPruefSatzGeaendert := true;
  //          DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PBLfd von %d zu ProbePruefauftrag.PBLfd %d geändert.',
  //                            [GetPI,
  //                            mLadisPruefSatz.Ulfd,
  //                            fLadisProbe.PruefAuftrag[i].PBLfd,
  //                            mLadisPruefSatz.PBLfd
  //                            ]));
  //          mLadisPruefSatz.PBLfd := fLadisProbe.PruefAuftrag[i].PBLfd;
  //        end
  //        else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PBLfd %d und ProbePruefauftrag.PBLfd %d sind ungleich.',
  //                            [GetPI,
  //                            mLadisPruefSatz.Ulfd,
  //                            fLadisProbe.PruefAuftrag[i].PBLfd,
  //                            mLadisPruefSatz.PBLfd
  //                            ]));
  //  end
  //  else begin
  //    mPbPruefResult2 := PruefePB(mPruefSatzPtr.PbDat,
  //                                mPruefSatzPtr.PbLfd,
  //                                mPI);
  //
  //    if(mPbPruefResult2 = pfrOk)
  //    then begin
  //      if (fLadisProbe.PruefAuftrag[i].PBDat <> mPruefSatzPtr.PbDat)
  //      then begin
  //        if not aNurPruefen
  //        then begin
  //          DoProtokoll(Format('PI %s Ulfd %d -> ProbePruefauftrag.PBDat von %d zu mLadisPruefSatz.PBDat %d geändert.',
  //                            [GetPI,
  //                            mLadisPruefSatz.Ulfd,
  //                            mLadisPruefSatz.PBDat,
  //                            fLadisProbe.PruefAuftrag[i].PBDat
  //                            ]));
  //          mLadisPruefSatz.PBDat := fLadisProbe.PruefAuftrag[i].PbDat;
  //        end
  //        else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PBDat %d und ProbePruefauftrag.PBDat %d sind ungleich.',
  //                          [GetPI,
  //                          mLadisPruefSatz.Ulfd,
  //                          fLadisProbe.PruefAuftrag[i].PBDat,
  //                          mLadisPruefSatz.PBDat
  //                          ]));
  //
  //        if(fLadisProbe.PruefAuftrag[i].PBLfd <> mPruefSatzPtr.LadisPruefSatz.PBLfd)
  //        then begin
  //          if not aNurPruefen
  //          then begin
  //            DoProtokoll(Format('PI %s Ulfd %d -> ProbePruefauftrag.PBLfd von %d zu Pruefsatz.PBLfd %d geändert.',
  //                              [GetPI,
  //                              mLadisPruefSatz.Ulfd,
  //                              mLadisPruefSatz.PBLfd,
  //                              fLadisProbe.PruefAuftrag[i].PBLfd
  //                              ]));
  //            fLadisProbe.PruefAuftrag[i].PBLfd := mLadisPruefSatz.PBLfd;
  //          end
  //          else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PBLfd %d und ProbePruefauftrag.PBLfd %d sind ungleich.',
  //                              [GetPI,
  //                              mLadisPruefSatz.Ulfd,
  //                              fLadisProbe.PruefAuftrag[i].PBLfd,
  //                              mLadisPruefSatz.PBLfd
  //                              ]));
  //        end; //if
  //      end; //if
  //    end; //if
  //  end; //if

    if(fLadisProbe.PruefAuftrag[i].Status <> mPruefSatzPtr.LadisPruefSatz.Status)
    then begin
      if not aNurPruefen
      then begin
        mPruefSatzGeaendert := true;
        DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.Status von %d zu ProbePruefauftrag.Status %d geändert.',
                          [GetPI,
                          mLadisPruefSatz.Ulfd,
                          fLadisProbe.PruefAuftrag[i].Status,
                          mLadisPruefSatz.Status
                          ]));
        mLadisPruefSatz.Status := fLadisProbe.PruefAuftrag[i].Status;
      end
      else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.Status %d und ProbePruefauftrag.Status %d sind ungleich.',
                          [GetPI,
                          mLadisPruefSatz.Ulfd,
                          fLadisProbe.PruefAuftrag[i].Status,
                          mLadisPruefSatz.Status
                          ]));
    end;//if

    if (fLadisProbe.PruefAuftrag[i].PruefErgebnis <> mPruefSatzPtr.LadisPruefSatz.GesamtErgebnis)
    then begin
      if not aNurPruefen
      then begin
        mPruefSatzGeaendert := true;
        DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PruefErgebnis von %d zu ProbePruefauftrag.PruefErgebnis %d geändert.',
                          [GetPI,
                          mLadisPruefSatz.Ulfd,
                          fLadisProbe.PruefAuftrag[i].PruefErgebnis,
                          mLadisPruefSatz.GesamtErgebnis
                          ]));
        mLadisPruefSatz.GesamtErgebnis := fLadisProbe.PruefAuftrag[i].PruefErgebnis;
      end
      else DoProtokoll(Format('PI %s Ulfd %d -> Pruefsatz.PruefErgebnis %d und ProbePruefauftrag.PruefErgebnis %d sind ungleich.',
                          [GetPI,
                          mLadisPruefSatz.Ulfd,
                          fLadisProbe.PruefAuftrag[i].PruefErgebnis,
                          mLadisPruefSatz.GesamtErgebnis
                          ]));
    end;//if

    result := result or mPruefSatzGeaendert;

    if mPruefSatzGeaendert
    then begin
      mPruefSatzPtr.LadisPruefSatz := mLadisPruefSatz;
      mPruefSatzPtr.SavePruefSatz();
    end;
  // Art            : integer;  // Nr der Analyseart, 0=Leersatz
  //     PaNr           : integer;  // wird beim Anlegen vergeben
  //     PBDat          : TTag;
  //     PBLfd          : word;
  //     ULfd           : byte; // eindeutige Nr hochz�hlen, bleibt auch beim Verschieben bestehen
  //     Status         : byte; // 0=offen, 1=fertig+offen 2=zu 3=ung�ltig
  //     PruefErgebnis  : byte; // 0=offen, 1=gr�n,2=gelb,3=rot
  //     Abgesendet     : byte; // 1=Drucker, 2=Fax, 4=eMail
  //     FibuAusgegeben_: byte; // an 1=Fibu 2=Faktu ausgegeben
  //     FuerKunde      : byte; // 0,1,2 s.o.
  //     NachuntersuchNr: byte; // 0=Original, Zeiger in NU-Tabelle
  //     WennDannTabNr  : byte; // 0=Original, Zeiger in WD-Tabelle
  //     TerminDat      : TTag; // 17.07.06
  //     TerminZeit     : TTime;
  //     TempSnr        : integer; // f�r schnelle Zugriffe w�hrend der Arbeit
  //     ABSent         : byte; //MD 30.08.2012 ist f�r diese Anylyseart schon eine AB geschickt worden
  //     StatusLabor    : byte; // 0=nein, 1=Im Labor 2=Aus //XF 16.06.2014
  //     Genehmigt      : byte; // 0=nein, 1=Ja(freigegeben) //XF 27.06.2017
  //     ZusatzPB4KundNr: integer; // KundeNummer der auch PB bekommen darf  //XF 26.09.2017
  //     POA            : Cardinal; // Referenz-Pollenanalyse in SQL-DB -> Tabelle "PollenanalyseMst"

  end;//for
end;

procedure TProbe.SaveNeuProbe(aProbeAnalyseListe: TProbenAnalysenListe = nil);
begin
  DateiSpeicherReservieren();
  IndexDateiSchluesselErzeugen();
  DatenDateiSchluesselErzeugen();
  SaveProbeInDatei(aProbeAnalyseListe);
end;

function TProbe.SaveProbe(aProbeAnalyseListe: TProbenAnalysenListe = nil): TSaveAction;
begin
  if not ProbeExists(GetPi)
  then begin
    SaveNeuProbe;
    result := TSaveAction.svaNeu;
  end
  else begin
    SaveProbeInDatei(aProbeAnalyseListe);
    result := TSaveAction.svaUeberschrieben;
  end;
end;

procedure TProbe.SaveProbeInDatei(aProbeAnalyseListe: TProbenAnalysenListe = nil);
begin
  if( MonatJahr = 0)
  then Calls.SaveProbe(fSatzNr,
                       fLadisProbe,
                       aProbeAnalyseListe)
  else Calls.SaveArProbe(fSatzNr,fLadisProbe);
end;

procedure TProbe.SetKunden(aQuelle: TKundenListe);
var
  I: Integer;
begin
  KundenListe.Clear;
  for I := 0 to aQuelle.Count-1
  do KundenListe.Add(aQuelle[i].Copy);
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

//1 Vorbereiten zum Probenbegleitschein-Druck
procedure TProbe.SortTermin;
begin
  PruefsatzListe.Sort(TPruefsatzListe.TSortTermin.Create);
end;

class function TProbe.StaticDateToPI(aDatum: TDateTime; aStartPI: Integer = 0): string;
begin
  result :=  IntToStr(YearOf(aDatum) - 2000)
           + StrPadLeft(IntToStr(MonthOf(aDatum)),2, '0')
           + StrPadLeft(IntToStr(DayOf(aDatum)),2, '0')
           + StrPadLeft(IntToStr(aStartPI),4,  '0');
end;

class function TProbe.StaticExtractPiDat(const aPI: string): Integer;
var
  mLaenge : integer;
  mJahr, mMonat, mTag : integer;
  s : string;
  mDatum : TDateTime;
begin
  mLaenge := System.Length(aPI);
  if(mLaenge <> 10)
  then raise EUngueltigePI.CreateFmt('Fehler in "TProbe.StaticExtractPiDat" -> Länge des Parameters "aPI" ("%s") muss 10 sein und nicht %d',[aPI,mLaenge]);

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
  if(mLaenge <> 10)
  then raise EUngueltigePI.CreateFmt('Fehler in "TProbe.StaticExtractPiDat" -> Länge des Parameters "aPI" ("%s") ist muss 10 sein und nicht %d',[aPI,mLaenge]);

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

class procedure TProbe.StaticExtractPIundUlfd(const aText: string; var aPI: string; var aUlfd: Integer);
var
  mSplit: TStringlist;
begin
  if(Trim(aText) = '')
  then ELadisException.Create('TProbe.StaticExtractPIundUlfd'+#13#10+'Text ist leer!');

  mSplit:= TStringlist.Create;
  try
    mSplit.Delimiter := ';';
    mSplit.DelimitedText := aText;

    if(mSplit.Count < 2)
    then ELadisException.CreateFmt('TProbe.StaticExtractPIundUlfd'+#13#10+'Keine PI und Ulfd in "%s" gefunden ',[aText]);

    aPI := mSplit[0];
    aUlfd := StrToInt(mSplit[1]);
  finally
    mSplit.Free;
  end;
end;

class function TProbe.StaticGenehmigt(aLadisProbe: ProbenType; aUlfd: Integer): Boolean;

var
  mProbe: TProbe;
begin
  mProbe := TProbe.Create();
  try
    mProbe.LadisProbe := aLadisProbe;
    mProbe.Genehmigt(aUlfd);
  finally
    mProbe.Free;
  end;
end;

class function TProbe.StaticGetMonatJahr(const aPI: string): Integer;
begin
  result := GetMJ(ValNr(System.Copy(aPI,3,2)),ValNr(System.Copy(aPI,1,2))+2000);
end;

class function TProbe.StaticPIisValid(const aPI: string; aCheckPI_Datum: Boolean = true): Boolean;
var
  mPI64: int64;
  mDatum: TDatetime;
begin
  mDatum := TProbe.StaticExtractPiDat(aPI);
  result :=      (TryStrToInt64(aPI, mPI64))
             and (mPI64 > 0);

  // PI-Datum darf nicht größer sein als heute
  if aCheckPI_Datum
  then result := result and (TConvertDatum.StaticIntDateToDateTime(TProbe.StaticExtractPiDat(aPI)) < (Trunc(now)+1));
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

class procedure TProbe.StaticPruefauftragWiederOeffnen(const aPruefberichtsNr: string; aUlfd: Integer);
var
  mPrSatz: PruefType;
  mPruefSatzNr,j: integer;
  mProbe: TProbe;
begin
  mProbe:= TProbe.Create;
  try
    mProbe.PruefauftragWiederOeffnen(aPruefberichtsNr, aUlfd);
  finally
    mProbe.Free;
  end;
  exit;

//  if NetLock(fProben,aProbenSatzNr,aNetJobNr)=false
//  then exit;
//
//  try
//    Calls.LoadProbe(aProbenSatzNr,aProbe);
//
//    if aProbe.Abgeschlossen=1
//    then begin
//      aProbe.Abgeschlossen:=0;
//      aProbe.Gesamtergebnis:=0;
//      aProbe.KopieNr:=aProbe.KopieNr+1;
//    end; //if
//
//    if aProbe.PruefAuftrag[j].Art>0
//    then begin
//      if aProbe.PruefAuftrag[j].Status=2
//      then begin
//        aProbe.PruefAuftrag[j].Status:=1;  // fertig, entschieden, druckbar
//        aProbe.PruefAuftrag[j].FibuAusgegeben_:=0;
//      end; //if
//
//      mPruefSatzNr:=PruefVz.ReadStr(GetPruefKey(aProbe.PiDat,aProbe.PiLfd,j));
//
//      fSeek(fPruef,mPruefSatzNr);
//      fRead(fPruef,mPrSatz);
//      if mPrSatz.Status=2  // wirklich abgeschlossen ?
//      then begin
//        mPrSatz.Status:=1;  // von abgeschlossen auf fertig senken
//        mPrSatz.PbKorrNr:=mPrSatz.PbKorrNr+1; // soll raus am 9.10.03
//        fSeek(fPruef,mPruefSatzNr);
//        fWrite(fPruef,mPrSatz);
//      end; //if
//    end; //if
//
//    Calls.SaveProbe(aProbenSatzNr,aProbe);
//  finally
//    NetUnlock(fProben,aProbenSatzNr,aNetJobNr);
//  end;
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

function TProbe.SucheProbeArchiv(const aPI: string; aMsgReceiver: THandle = 0): Integer;
var
  mLadisDatum: TTag;
begin
  mLadisDatum := TProbe.StaticExtractPiDat(aPI);
  fMonatJahr := GetMJausDat(mLadisDatum);
  OpenArchiv(fMonatJahr);
  ArProbenVZ.MsgReceiver := aMsgReceiver;
  SuchPiEintrag(aPI, FSatzNr, FMonatJahr);
  result := FSatzNr;
//  result := ArProbenVZ.ReadStr(aPI);
end;

function TProbe.SucheProbeLaufend(const aPI: string; aMsgReceiver: THandle = 0): Integer;
begin
  // Wird in Unit Mvz durchgereicht und verhindert, dass das Pop-Up-Fenster bei Lock-TimeOut aufgeht.
  ProbPiVz.MsgReceiver:= aMsgReceiver;
  SuchPiEintrag(aPI, FSatzNr, FMonatJahr);
  result := FSatzNr;
//  result := ProbenVZ.ReadStr(aPI);
end;

procedure TProbe.UnLockRecord;
begin
//  if Laufend then
//    NetUnLock(fPruef, fSatzNr,  fNetJobNr)
//  else
//    NetUnLock(fArPruef, fSatzNr,  fNetJobNr);

  DelJob (fNetJobNr);
  fLocked := false;
end;

//1 Vorbereiten zum Probenbegleitschein-Druck
//1 Vorbereiten zum Probenbegleitschein-Druck
//1 Vorbereiten zum Probenbegleitschein-Druck
//1 Vorbereiten zum Probenbegleitschein-Druck
//1 Vorbereiten zum Probenbegleitschein-Druck
//1 Vorbereiten zum Probenbegleitschein-Druck
{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenListe *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenListe.AddEineProbe(const aPI: string): Boolean;
var
  mProbe: TProbe;
begin
  result := false;
  if TProbe.StaticProbeExists(aPI)
  then begin
    mProbe:= TProbe.Create;
    mProbe.LoadProbe(aPI);
    Add(mProbe);
    result := true;
  end;//if
end;

function TProbenListe.FindFirst(const aPI: string; var aProbe: TProbe; aIsSorted: Boolean = false): Boolean;
var
  mProbenListe : TProbenListe;
begin
  result := false;
  mProbenListe := TProbenListe.create;
  try
    FindPI(aPI, mProbenListe, aIsSorted);
    if(mProbenListe.count > 0)
    then begin
      result := true;
      aProbe := mProbenListe[0];
    end; //if
  finally
    FreeAndNil(mProbenListe);
  end;
end;

function TProbenListe.FindPI(const aPI: string; aFindList: TProbenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mIndex : integer;
  mSuchProbe : TProbe;
  mLadisProbe : ProbenType;
  mSorter: TSortPI;
begin
  result := false;
  mSuchProbe := TProbe.Create;
  mSorter:= TSortPI.Create;
  try
    FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
    mLadisProbe.PiDat := TProbe.StaticExtractPiDat(aPI);
    mLadisProbe.PiLfd := TProbe.StaticExtractPiLfd(aPI);
    mSuchProbe.LadisProbe := mLadisProbe;
    result := Find(mSuchProbe, aFindList, mSorter, aIsSorted, aStartIndex);
  finally
    FreeAndNil(mSorter);
    FreeAndNil(mSuchProbe);
  end;
end;

procedure TProbenListe.FuelleAusArchiv(aMonatJahrListe: TNummernListe; aMitPruefsaetze: Boolean = true);
var
  i : integer;
begin
  for i := 0 to aMonatJahrListe.Count -1 do
  begin
    OpenArchiv(aMonatJahrListe[i]);
    if(aMonatJahrListe[i] = 0)
    then FuelleAusArchivPrim(ProbenVz, @LoadProbe, aMitPruefsaetze)
    else FuelleAusArchivPrim(ArProbenVz, @LoadArProbe, aMitPruefsaetze);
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
    if aMitPruefsaetze
    then mProbe.FuellePruefauftragsListe;
    Add(mProbe);
    aMvz.NextStr(mPiStr,sn,mFound);
  end;//while
end;

procedure TProbenListe.FuelleAusLadis(aVonDatum, aBisDatum: TDateTime);
var
  mSatzNr: Integer;
  mModuloWert: integer;
  mMVerz: TMVerz;
  mAnzahlRecords: Integer;
  s,mDateiname: string;
  mFileStream: TFileStream;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
  mProbenDateiListe: TStringlist;
  I: Integer;
  mPiDatum,
  mVonNurDatum,
  mBisNurDatum : TDateTime;
  mProgressbarHelper : TProgressbarHelper;
begin
  mVonNurDatum := Trunc(aVonDatum);
  mBisNurDatum := Trunc(aBisDatum);

  mProgressbarHelper := TProgressbarHelper.Create(Integer(Self), fonAbbruch);
  mProbenDateiListe:= TStringlist.Create;
  try
    mProbenDateiListe.Add(NormDirVz + '\Samples\PROBEN.des');

    if not NurLaufende
    then TDatei.StaticErstelleArchivDateiListe(NormDirVz + 'Samples\','Prob','des', mProbenDateiListe, false, mVonNurDatum, mBisNurDatum);

    for I := 0 to mProbenDateiListe.Count - 1
    do begin
      if(Abbruch)
      then exit;

      s := mProbenDateiListe[i];
      mFileStream := TFileStream.Create(s, fmOpenReadWrite or fmShareDenyNone);
      try
        mAnzahlRecords := GetAnzRecords(mFileStream);

        if(MitInfo)
        then begin
          mModuloWert := Max(1, (mAnzahlRecords-1) div 100);
          mProgressbarHelper.StepCount := mModuloWert;
          mProgressbarHelper.Info := Format('Durchsuche Proben-Datei %s --- %d/%d',[TPath.GetFileName(mProbenDateiListe[i]),i+1,mProbenDateiListe.Count]);
          mProgressbarHelper.Max := mAnzahlRecords;
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarHelper));
        end;//if

        mDateiname := TPath.GetFileName(mFileStream.FileName);
        mSatzNr := 1;

        while (mSatzNr < mAnzahlRecords)
        do begin
          if(Abbruch)
          then exit;

          if LadisLoad(mSatzNr, mFileStream, mLadisProbe)
          then begin
            if(MitInfo)
            then mProgressbarHelper.UntenText :=  'Prüfe PI' + TProbe.Static_GetPI(mLadisProbe);

            mPiDatum := TConvertDatum.StaticIntDateToDateTime(mLadisProbe.PiDat);
            if DateTimeInRange(mPiDatum, mVonNurDatum, mBisNurDatum)
            // Laufende
            or(StrFind('PROBEN.des',mProbenDateiListe[i]) > 0)
            then begin
              mProbe := TProbe.Create;
              mProbe.LadisProbe := mLadisProbe;

              if(StrFind('PROBEN.des',mProbenDateiListe[i]) > 0)
              then mProbe.MonatJahr := 0
              else mProbe.MonatJahr := TProbe.StaticGetMonatJahr(mProbe.GetPi);

              mProbe.SatzNr := mSatzNr;
              mProbe.Datei := mDateiname;
              Add(mProbe);
            end;//if
          end;//if

          if(MitInfo)
          and (mSatzNr mod mModuloWert = 0)
          then begin
            mProgressbarHelper.UntenText := '';
            SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarHelper));
          end; //if

          Inc(mSatzNr);
        end; //while
      finally
        if(MitInfo)
        then begin
          mProgressbarHelper.Info := '';
          mProgressbarHelper.UntenText := '';
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarHelper));
        end;//if
        mFileStream.Free;
      end;
    end;//for
  finally
    mProbenDateiListe.Free;
    mProgressbarHelper.Free;
  end;
end;

function TProbenListe.GetAnzRecords(aFileStream: TFileStream = nil): Integer;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TProbenListe.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');
  result := aFileStream.Size div Sizeof(ProbenType)
end;

function TProbenListe.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aProbe: ProbenType): Boolean;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TProbenListe.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= GetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(aProbe);
  aFileStream.Read(aProbe,Sizeof(aProbe));
  EntschluesselnBuf(aProbe,sizeOf(aProbe));
  result :=     (aProbe.PiDat > 0)
            and (aProbe.PiLfd > 0);
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenListe.TSortPi *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenListe.TSortPi.Compare(const aProbe1, aProbe2: TProbe): Integer;
var
  mPI_1,mPI_2: Int64;
begin
  TryStrToInt64(aProbe1.GetPI, mPi_1);
  TryStrToInt64(aProbe2.GetPI, mPi_2);
  result := mPI_1 - mPI_2;
end;

end.
