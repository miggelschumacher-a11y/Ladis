unit uPruefsatz;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, uKunde, uAnalyse,
  System.Generics.Collections, System.Generics.Defaults, Mvz, uMessageReceiver, uException,
  uBasisList;

const
  cPruefSatz = 'PruefSatz';

type
  EPruefsatzNichtGefunden = class(ELadisException)
  end;

  EPruefsatzUngueltig = class(ELadisException)
  end;

  TPA_Status = ( pasNochOffenNichtFertig,
                 pasFertigOffen,
                 pasFertigZu,
                 pasAbgerechnet,
                 pasOffen
               );

  TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
   //0=offen, 1=fertig+offen, 2=zu, 3=korr-alt
const
  cPruefStatus : array[TPruefStatus] of string[12] = ( 'Offen', 'Fertig', 'Geschlossen', 'Korrektur', 'Alle');


type
  TPruefErgebnis = (preOffen,
                    preOk,
                    preBestanden,
                    preNichtOk,
                    preUndef);

const
  cPruefErgebnis: array[TPruefErgebnis] of string[10] = ('offen','ok','bestanden','nicht ok','undef.');

type
  TAkkreditierStatus = (akkNichtAkkreditiert , akkAusAnalyse, akkUngueltig);
const
  cAkkStatusText : array[TAkkreditierStatus] of string[25]  = ('Nicht Akkreditiert', 'siehe Analyse-Art', 'Ungueltig');

type
  TVersion = class(TObject)
  private
    fPbVersion: string;
    fPbVersionInt: Integer;
    procedure SetPbVersion(const Value: string);
    procedure SetPbVersionInt(const Value: Integer);
  public
    property PbVersion: string read fPbVersion write SetPbVersion;
    property PbVersionInt: Integer read fPbVersionInt write SetPbVersionInt;
  end;

  IPruefsatz = interface(IInterface)
    function GetMesswerte(Index: Integer): TLadisMesswerte;
    procedure SetMesswerte(Index: Integer; Value: TLadisMesswerte);
    function GetBestGrenzen(Index: Integer): TLadisBestGrenzen;
    procedure SetBestGrenzen(Index: Integer; Value: TLadisBestGrenzen);
    function GetPruefKey: string;
    function GetPruefberichtNr: Int64;
    procedure UnLockExclusiv;
    procedure UnLockRecord;
    function SuchePruefSatzArchiv(const aPruefKey: string; aMsgReceiver: THandle = 0): Integer;
    function SuchePruefSatzLaufend(const aPruefKey: string; aMsgReceiver: THandle = 0): Integer;
    function GetAnalyse: TAnalyse; stdcall;
    function GetDatei: string; stdcall;
    function GetKunde: TKunde; stdcall;
    function GetLadisPruefsatz: PruefType; stdcall;
    function GetLadisTermin: Integer; stdcall;
    function GetLaufend: Boolean; stdcall;
    function GetMonatJahr: Integer; stdcall;
    function GetMsgReceiverHandle: THandle; stdcall;
    function GetNachuntersuchNr: Integer; stdcall;
    function GetSatzNr: Integer; stdcall;
    function GetWennDannNr: Integer; stdcall;
    function GetWurdeGeloescht: Boolean; stdcall;
    procedure SetDatei(Value: string); stdcall;
    procedure SetLadisPruefsatz(Value: PruefType); stdcall;
    procedure SetLadisTermin(Value: Integer); stdcall;
    procedure SetLaufend(Value: Boolean); stdcall;
    procedure SetMonatJahr(Value: Integer); stdcall;
    procedure SetMsgReceiverHandle(Value: THandle); stdcall;
    procedure SetNachuntersuchNr(Value: Integer); stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    procedure SetWennDannNr(Value: Integer); stdcall;
    procedure SetWurdeGeloescht(Value: Boolean); stdcall;
    property Analyse: TAnalyse read GetAnalyse;
    property BestGrenzen[Index: Integer]: TLadisBestGrenzen read GetBestGrenzen write SetBestGrenzen;
    property Kunde: TKunde read GetKunde;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property LadisPruefsatz: PruefType read GetLadisPruefsatz write SetLadisPruefsatz;
    property Messwerte[Index: Integer]: TLadisMesswerte read GetMesswerte write SetMesswerte;
    property LadisTermin: Integer read GetLadisTermin write SetLadisTermin;
    property MsgReceiverHandle: THandle read GetMsgReceiverHandle write SetMsgReceiverHandle;
    property PruefKey: string read GetPruefKey;
    property PruefberichtNr: Int64 read GetPruefberichtNr;
    property Laufend: Boolean read GetLaufend write SetLaufend;
    property MonatJahr: Integer read GetMonatJahr write SetMonatJahr;
    property WennDannNr: Integer read GetWennDannNr write SetWennDannNr;
    property NachuntersuchNr: Integer read GetNachuntersuchNr write SetNachuntersuchNr;
    property Datei: string read GetDatei write SetDatei;
    property WurdeGeloescht: Boolean read GetWurdeGeloescht write SetWurdeGeloescht;
  end;

  TPruefsatz = class(TInterfacedObject, IPruefsatz)
  private
    fAnalyse: TAnalyse;
    fKunde: TKunde;
    fLadisPruefsatz: PruefType;
    fSatzNr: Integer;
    fLadisTermin: Integer;
    fPruefVzPtr: TMVerz;
    fNetJobNr: Integer;
    fMsgReceiverHandle: THandle;
    fLaufend: Boolean;
    fMonatJahr: Integer;
    fWurdeGeloescht: Boolean;
    fDatei: string;
    fWennDannNr: Integer;
    fNachuntersuchNr: Integer;
    fOriginalPA: Integer;
    function GetMesswerte(Index: Integer): TLadisMesswerte;
    procedure SetMesswerte(Index: Integer; Value: TLadisMesswerte);
    function GetBestGrenzen(Index: Integer): TLadisBestGrenzen;
    procedure SetBestGrenzen(Index: Integer; Value: TLadisBestGrenzen);
    function GetPruefKey: string;
    function GetPruefberichtNr: Int64;
    procedure LoeschePruefsatzPrim(aMVerz: TMVerz; aDateiNr: Integer; const aDelKey: string; aSatzNr: Integer);
  public
    constructor Create(aPruefsatz: PruefType; aAnalyse: TAnalyse; aKunde: TKunde = nil); reintroduce; overload;
    constructor CreateSimple;
    function Copy: TPruefsatz;
    class function StaticGetPI(aLadisPruefsatz: PruefType): string; overload; static;
    function GetPI: string; overload;
    class function StaticGetPI(aPruefsatz: TPruefsatz): string; overload; static;
    function LoadPruefsatz(const aPruefKey: string; aMsgReceiver: THandle = 0): Boolean;
    function LoadPruefsatzPerPbNr(const aPbNr: string): Boolean;
    function PruefSatzExists(aMsgReceiver: THandle = 0): Boolean; overload;
    function PruefSatzExists(const aPruefKey: string; aMsgReceiver: THandle = 0): Boolean; overload;
    function SavePruefSatz(aMsgReceiver: THandle = 0): TSaveAction; overload;
    function SavePruefSatz(aPruefSatz: PruefType; aMsgReceiver: THandle = 0): TSaveAction; overload;
    class function StaticLoadPruefsatz(const aPruefKey: string; out aLadisPruefsatz: PruefType; aMsgReceiver: THandle = 0): Boolean; static;
    class function StaticPruefSatzExists(const aPruefKey: string; aMsgReceiver: THandle = 0): Boolean; static;
    procedure LockExclusiv(aMsgReceiver: THandle = 0); overload;
    function LockRecord(aMsgReceiver: THandle = 0): Boolean; overload;
    procedure LockExclusiv(aPruefSatz: PruefType; aMsgReceiver: THandle = 0); overload;
    function LockRecord(aPruefSatz: PruefType; aMsgReceiver: THandle = 0): Boolean; overload;
    procedure UnLockExclusiv;
    procedure UnLockRecord;
    function SuchePruefSatzArchiv(const aPruefKey: string; aMsgReceiver: THandle = 0): Integer;
    function SuchePruefSatzLaufend(const aPruefKey: string; aMsgReceiver: THandle = 0): Integer;
    function AddJob(const aName: string): Integer;
    class function StaticGetPruefKey(aLadisPruefsatz: PruefType): string; overload; static;
    class function StaticGetPruefKey(aPiDat: TTag; aPiLfd, aULfd: integer): string; overload; static;
    class procedure StaticFuellStatusListe(aList: TStrings; aExclude: array of TPruefStatus); static;
    class function StaticExtractPbDat(const aPbNr: string): Integer; static;
    class function StaticExtractPbLfd(const aPbNr: string): Integer; static;
    class function StaticEvalAkkreditierung(const aAkkText: string): TAkkreditierStatus; static;
    class function StaticGetPB(aPbDat, aPbLfd: Integer; aKorrekturNr: Integer = 0): string; overload;
    class function StaticGetPB(aLadisPruefsatz: PruefType; aMitVersion: Boolean = true): string; overload;
    class procedure StaticFuelleAkkListe(aAkkListe : TStrings); static;
    class function StaticGetStatusEnum(const aStatusText: string; var aPruefStatus: TPruefStatus): Boolean; static;
    procedure LoeschePruefsatz;
    function Repair(aProtokoll: TStringlist = nil): Boolean;
    function GetAnalyse: TAnalyse; stdcall;
    function GetDatei: string; stdcall;
    function GetKunde: TKunde; stdcall;
    function GetLadisPruefsatz: PruefType; stdcall;
    function GetLadisTermin: Integer; stdcall;
    function GetLaufend: Boolean; stdcall;
    function GetMonatJahr: Integer; stdcall;
    function GetMsgReceiverHandle: THandle; stdcall;
    function GetNachuntersuchNr: Integer; stdcall;
    function GetSatzNr: Integer; stdcall;
    function GetWennDannNr: Integer; stdcall;
    function GetWurdeGeloescht: Boolean; stdcall;
    procedure SetDatei(Value: string); stdcall;
    procedure SetLadisPruefsatz(Value: PruefType); stdcall;
    procedure SetLadisTermin(Value: Integer); stdcall;
    procedure SetLaufend(Value: Boolean); stdcall;
    procedure SetMonatJahr(Value: Integer); stdcall;
    procedure SetMsgReceiverHandle(Value: THandle); stdcall;
    procedure SetNachuntersuchNr(Value: Integer); stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    procedure SetWennDannNr(Value: Integer); stdcall;
    procedure SetWurdeGeloescht(Value: Boolean); stdcall;
    property Analyse: TAnalyse read GetAnalyse;
    property BestGrenzen[Index: Integer]: TLadisBestGrenzen read GetBestGrenzen write SetBestGrenzen;
    property Kunde: TKunde read GetKunde;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
    property LadisPruefsatz: PruefType read GetLadisPruefsatz write SetLadisPruefsatz;
    property Messwerte[Index: Integer]: TLadisMesswerte read GetMesswerte write SetMesswerte;
    property LadisTermin: Integer read GetLadisTermin write SetLadisTermin;
    property MsgReceiverHandle: THandle read GetMsgReceiverHandle write SetMsgReceiverHandle;
    property PruefKey: string read GetPruefKey;
    property PruefberichtNr: Int64 read GetPruefberichtNr;
    property Laufend: Boolean read GetLaufend write SetLaufend;
    property MonatJahr: Integer read GetMonatJahr write SetMonatJahr;
    property WennDannNr: Integer read GetWennDannNr write SetWennDannNr;
    property NachuntersuchNr: Integer read GetNachuntersuchNr write SetNachuntersuchNr;
    property Datei: string read GetDatei write SetDatei;
    property WurdeGeloescht: Boolean read GetWurdeGeloescht write SetWurdeGeloescht;
    {{
    Die originale PA-Nr, die beim Laden des Datensatz vorliegt.
    Sie wird beim Prüfen des PAs gebraucht.
    }
    property OriginalPA: Integer read fOriginalPA write fOriginalPA;
  end;

  TPruefsatzListe = class(TBasisList<TPruefSatz>)
  private
    fMitInfo: Boolean;
    fAbbruch: Boolean;
    fNurLaufende: Boolean;
    fonAbbruch: TNotifyEvent;
  public
    type
      TSortTermin = class(TComparer<TPruefsatz>)
      public
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortUlfd = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortPi = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortKundeNr = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortPB_Datum = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortAnalyseNr = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortPA = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortPB = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

      TSortLaufend = class(TComparer<TPruefsatz>)
        function Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer; override;
      end;

    function FindKundeNr(aKundeNr: Integer; aIsSorted: Boolean = false): TPruefsatz;
    {{
    <param name="aPruefberichtNr"> (LongWord) </param>
    <param name="aIsSorted"> (Boolean) </param>
    Sucht den Pruefsatz mit der PruefberichtsNr aus den Parametern.
    }
    function FindPB(aPruefberichtNr: LongWord; aIsSorted: Boolean = false): TPruefsatz;
    {{
    <param name="aPruefberichtNr"> (LongWord) </param>
    <param name="aIsSorted"> (Boolean) </param>
    Sucht den Pruefsatz mit der PruefberichtsNr aus den Parametern.
    }
    function FindPB_Datum(aPBintDatum: Integer; aIsSorted: Boolean = false): TPruefsatz;
    function FindAnalyseNr(aAnalyseNr: Integer; aIsSorted: Boolean = false): TPruefsatz;
    function FindPA(const aPA: Integer; aIsSorted: Boolean = false): TPruefsatz;
    function FindPI(const aPI: string): TPruefsatz;
    {{
    <param name="aPI"> (string) </param>
    <param name="aULfd"> (Integer) </param>
    <param name="aIsSorted"> (Boolean) </param>
    Sucht den Pruefsatz mit der PI und ULfd aus den Parametern.
    }
    function FindPI_Ulfd(const aPI: string; aULfd: Integer; aIsSorted: Boolean = false): TPruefsatz; overload;
    {{
    <param name="aPI"> (string) </param>
    <param name="aULfd"> (Integer) </param>
    <param name="aIsSorted"> (Boolean) </param>
    Sucht den Pruefsatz mit der PI und ULfd aus den Parametern.
    }
    procedure FindPI_Ulfd(const aPI: string; aULfd: Integer; aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false); overload;
    procedure ExtractLaufend(aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false); overload;
    procedure ExtractPI(const aPI: string; aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false);
    procedure ExtractArchiv(aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false); overload;
    procedure FuelleAusLadis(aVonDatum, aBisDatum: TDateTime); overload;
    function GetAnzRecords(aFileStream: TFileStream = nil): Integer;
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aPruefsatz: PruefType): Boolean; overload;
    function AddEinenPruefauftrag(const aPI: string; aUlfd: Integer; out aPruefsatz: TPruefsatz; aCheckPruefSatz: Boolean = true): Boolean;
    procedure SortPI_ULfd;
    property Abbruch: Boolean read fAbbruch write fAbbruch;
    property MitInfo: Boolean read fMitInfo write fMitInfo;
    property NurLaufende: Boolean read fNurLaufende write fNurLaufende;
    property onAbbruch: TNotifyEvent read fonAbbruch write fonAbbruch;
  end;

implementation

uses
  Calls, NetzIO, Sonstig, uProbe, uUnilabSql, dKalender,   TypInfo, JclStrings,
  DateUtils, uDatei, uConvertDatum, Math, System.IOUtils, uInfoTextManager;


{ TPruefsatz }

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TVersion ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TVersion.SetPbVersion(const Value: string);
begin
  fPbVersion := Value;
  if(length(Value) > 0)
  then fPbVersionInt := Ord(Value[1]) - 64
  else fPbVersionInt := 0;
end;

procedure TVersion.SetPbVersionInt(const Value: Integer);
begin
  fPbVersionInt := Value;
  if(Value > 0)
  then fPbVersion := Chr(Value + 64)
  else fPbVersion := '';
end;




{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatz **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefsatz.Create(aPruefsatz: PruefType; aAnalyse: TAnalyse; aKunde: TKunde = nil);
begin
  CreateSimple;
  fLadisPruefsatz := aPruefsatz;
  fAnalyse := aAnalyse;
  fKunde := aKunde;
end;

constructor TPruefsatz.CreateSimple;
begin
  inherited Create;
  Fillchar(fLadisPruefsatz, SizeOf(fLadisPruefsatz),0);
  fMonatJahr := 0;
end;

function TPruefsatz.AddJob(const aName: string): Integer;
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

function TPruefsatz.Copy: TPruefsatz;
begin
  if Assigned(fKunde) then
    result := TPruefsatz.Create(self.fLadisPruefsatz, TAnalyse(self.fAnalyse), TKunde.Create( fKunde.LadisKunde))
  else
    result := TPruefsatz.Create(self.fLadisPruefsatz, TAnalyse(self.fAnalyse));
end;

function TPruefsatz.GetAnalyse: TAnalyse;
begin
  result := fAnalyse;
end;

function TPruefsatz.GetBestGrenzen(Index: Integer): TLadisBestGrenzen;
begin
  result := fLadisPruefsatz.BestGrenzen[Index];
end;

function TPruefsatz.GetDatei: string;
begin
  result := fDatei;
end;

function TPruefsatz.GetKunde: TKunde;
begin
  result := fKunde;
end;

function TPruefsatz.GetLadisPruefsatz: PruefType;
begin
  result := fLadisPruefsatz;
end;

function TPruefsatz.GetLadisTermin: Integer;
begin
  result := fLadisTermin;
end;

function TPruefsatz.GetLaufend: Boolean;
begin
  result := fLaufend;
end;

function TPruefsatz.GetMesswerte(Index: Integer): TLadisMesswerte;
begin
  result := fLadisPruefsatz.Messwert[Index];
end;

function TPruefsatz.GetMonatJahr: Integer;
begin
  result := fMonatJahr;
end;

function TPruefsatz.GetMsgReceiverHandle: THandle;
begin
  result := fMsgReceiverHandle;
end;

function TPruefsatz.GetNachuntersuchNr: Integer;
begin
  result := fNachuntersuchNr;
end;

function TPruefsatz.GetPI: string;
begin
  result := TPruefsatz.StaticGetPI(LadisPruefsatz);
end;

function TPruefsatz.GetPruefberichtNr: Int64;
var
  mPI64: Int64;
begin
  TryStrToInt64(GetPiKey(LadisPruefsatz.PBDat,LadisPruefsatz.PBLfd), mPI64);
  result := mPi64;
end;

function TPruefsatz.GetPruefKey: string;
begin
  result := Calls.GetPruefKey(fLadisPruefsatz.PIDat,
                              fLadisPruefsatz.PILfd,
                              fLadisPruefsatz.Ulfd);
end;

function TPruefsatz.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TPruefsatz.GetWennDannNr: Integer;
begin
  result := fWennDannNr;
end;

function TPruefsatz.GetWurdeGeloescht: Boolean;
begin
  result := fWurdeGeloescht;
end;

function TPruefsatz.LoadPruefsatz(const aPruefKey: string; aMsgReceiver: THandle = 0): Boolean;
begin
  result := false;

  if PruefSatzExists(aPruefKey, aMsgReceiver) then
  begin
    if Laufend then
    begin
      ReadDatenSatz(fPruef, fSatzNr, fLadisPruefsatz);
      result := true;
    end
    else
    begin
      if (fSatzNr <= 0) then
        exit;

      if (fSatzNr < fFilesize(fArPruef)) then
      begin
        fSeek(fArPruef,fSatzNr);
        fRead(fArPruef, fLadisPruefsatz);
        result := true;
      end;
    end;
  end;
end;

function TPruefsatz.LoadPruefsatzPerPbNr(const aPbNr: string): Boolean;
begin
  result := false;
  fSatzNr :=ProbPbVz.ReadStr(aPbNr);

  if (fSatzNr > 0)
  then Laufend := true
  else begin
    fSatzNr := ArProbPbVz.ReadStr(aPbNr);
    Laufend := false;
  end;

  if (fSatzNr > 0)
  then begin
    if Laufend
    then begin
      ReadDatenSatz(fPruef, fSatzNr, fLadisPruefsatz);
      result := true;
    end
    else begin
      if (fSatzNr <= 0)
      then exit;

      if (fSatzNr < fFilesize(fArPruef))
      then begin
        fSeek(fArPruef,fSatzNr);
        fRead(fArPruef, fLadisPruefsatz);
        result := true;
      end;
    end;
  end;
end;

procedure TPruefsatz.LockExclusiv(aPruefSatz: PruefType; aMsgReceiver: THandle = 0);
begin
  LadisPruefSatz := aPruefSatz;
  // "fSatzNr", "MonatJahr", "fPruefVzAktuell" und "Laufend" werden in "PruefSatzExists" gesetzt.
  PruefSatzExists(aMsgReceiver);

  if(not Assigned(fPruefVzPtr))then
    raise Exception.Create('TPruefsatz.Lock -> "fPruefVzAktuell" ist nicht zugewiesen!');

  fPruefVzPtr.Lock;
end;

procedure TPruefsatz.LockExclusiv(aMsgReceiver: THandle = 0);
begin
  LockExclusiv(fLadisPruefSatz, aMsgReceiver);
end;

function TPruefsatz.LockRecord(aPruefSatz: PruefType; aMsgReceiver: THandle = 0): Boolean;
begin
  result := false;
  LadisPruefSatz := aPruefSatz;
  // "fSatzNr", "MonatJahr", "fPruefVzAktuell" und "Laufend" werden in "PruefSatzExists" gesetzt.
  if PruefSatzExists(aMsgReceiver)
  then begin
//    fNetJobNr := AddJob('TPruefsatz.LockRecord');
    fNetJobNr := AddJob('Erfassung von Prüfergebnissen');
    if self.Laufend
    then result := NetLock(fPruef, fSatznr , fNetJobNr, aMsgReceiver)
    else result := NetLock(fArPruef, fSatznr , fNetJobNr, aMsgReceiver);
  end;
end;

function TPruefsatz.LockRecord(aMsgReceiver: THandle = 0): Boolean;
begin
  result := LockRecord(fLadisPruefSatz, aMsgReceiver);
end;

procedure TPruefsatz.LoeschePruefsatz;
var
  mSatzLocked : Boolean;
begin
  if (Laufend)
  then LoeschePruefsatzPrim(PruefVz,
                            fPruef,
                            PruefKey,
                            SatzNr)
  else begin
    OpenArchiv(fMonatJahr);
    try
      LoeschePruefsatzPrim(ArPruefVz,
                           fArPruef,
                           PruefKey,
                           SatzNr);
    finally
      CloseArchiv;
    end; //finally
  end;
// TODO -cLoeschePruefsatz: Muss hier noch was gemacht werden?
//if (Laufend)
//then begin
//  PruefVz.Lock;
//  try
//    mSatzLocked := NetLock(fPruef,SatzNr,0);
//    if (not mSatzLocked)
//    then exit;
//
//    DeleteDatenSatz(fPruef,SatzNr);
//    PruefVz.DeleteStr(PruefKey,SatzNr);
//  finally
//    if mSatzLocked
//    then NetUnLock(fPruef,SatzNr,NetJobNr);
//
//    PruefVz.UnLock;
//  end; //finally
//end
//else begin
//  OpenArchiv(fMonatJahr);
//  ArPruefVz.Lock;
//  try
//    mSatzLocked := NetLock(fArPruef,SatzNr,0);
//    if (not not mSatzLocked)
//    then exit;
//
//    DeleteDatenSatz(fArPruef,SatzNr);
//    ArPruefVz.DeleteStr(PruefKey,SatzNr);
//  finally
//    if mSatzLocked
//    then NetUnLock(fPruef,SatzNr,NetJobNr);
//
//    ArPruefVz.UnLock;
//    CloseArchiv;
//  end;
//end; //if

//  FillChar(fLadisPruefsatz,SizeOf(fLadisPruefsatz),0);
//
//  if Assigned(fKunde)
//  then fKunde.ClearKunde();
//
//  if Assigned(fAnalyse)
//  then fAnalyse.Clear();
//
//  fPruefVzPtr := nil;
//  Datei := '';
//  SatzNr := 0;
//  MonatJahr := 0;
end;

procedure TPruefsatz.LoeschePruefsatzPrim(aMVerz: TMVerz; aDateiNr: Integer; const aDelKey: string; aSatzNr: Integer);
begin
  if (not NetLock(aDateiNr,aSatzNr,0))
  then exit;

  try
    DeleteDatenSatz(aDateiNr,aSatzNr);
    aMVerz.DeleteStr(PruefKey, aSatzNr);
  finally
    NetUnLock(aDateiNr,aSatzNr,0);
  end; //finally

  FillChar(fLadisPruefsatz,SizeOf(fLadisPruefsatz),0);

  if Assigned(fKunde)
  then fKunde.ClearKunde();

  if Assigned(fAnalyse)
  then fAnalyse.Clear();

  fPruefVzPtr := nil;
  Datei := '';
  SatzNr := 0;
  MonatJahr := 0;
end;

function TPruefsatz.PruefSatzExists(const aPruefKey: string; aMsgReceiver: THandle = 0): Boolean;
var
  s : string;
begin
  result := false;
  try
    Laufend := true;
    s := StrLeft(aPruefKey,10);
    MonatJahr := GetMJ(TProbe.StaticExtractPiMonat(s),
                       TProbe.StaticExtractPiJahr(s));

    fSatzNr := SuchePruefSatzLaufend(aPruefKey, aMsgReceiver);
    if (fSatzNr > 0)
    and (fSatzNr < fFilesize(fPruef))
    then begin
      result := true;
      fPruefVzPtr := PruefVZ;
      exit;
    end;

    fSatzNr := SuchePruefSatzArchiv(aPruefKey, aMsgReceiver);
    if (fSatzNr > 0)
    and (fSatzNr < fFilesize(fArPruef))
    then begin
      Laufend := false;
      result := true;
      fPruefVzPtr := ArPruefVZ;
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

function TPruefsatz.PruefSatzExists(aMsgReceiver: THandle = 0): Boolean;
begin
  result :=  PruefSatzExists(GetPruefKey, aMsgReceiver);
end;

function TPruefsatz.Repair(aProtokoll: TStringlist = nil): Boolean;
begin
end;

function TPruefsatz.SavePruefSatz(aPruefSatz: PruefType; aMsgReceiver: THandle = 0): TSaveAction;
var
  mNeu : Boolean;
begin
  result := TSaveAction.svaNone;
  if (aPruefSatz.Analyseart <= 0)
  then exit;

  LadisPruefSatz := aPruefSatz;

  // "fSatzNr", "MonatJahr" und "Laufend" werden in "PruefSatzExists" gesetzt.
  mNeu := not PruefSatzExists(aMsgReceiver);

  if mNeu
  then fPruefVzPtr := PruefVZ;

  fPruefVzPtr.Lock;
  try
    if (mNeu) then
    begin
      InsertIntegerSatz(fPruef, aPruefSatz.ULfd , fSatzNr);
      PruefVz.InsertStrTemp(GetPruefKey,fSatzNr);
      PruefVz.Save;
      result := TSaveAction.svaNeu;
    end
    else
      result := TSaveAction.svaUeberschrieben;

    if(Laufend)then
    begin
        fSeek(fPruef,fSatzNr);
        fWrite(fPruef,aPruefSatz);
    end
    else
    begin
      if(not Assigned(ArPruefVz))then
        raise Exception.Create('TPruefsatz.SavePruefSatz -> Daten können nicht gesichert werden!'+#13#10+'"ArPruefVz" ist nicht zugewiesen!');

      fSeek(fArPruef,fSatzNr);
      fWrite(fArPruef,aPruefSatz);
    end;
  finally
    fPruefVzPtr.UnLock;
  end;
end;

function TPruefsatz.SavePruefSatz(aMsgReceiver: THandle = 0): TSaveAction;
begin
  result := SavePruefSatz(fLadisPruefsatz, aMsgReceiver);
end;

procedure TPruefsatz.SetBestGrenzen(Index: Integer; Value: TLadisBestGrenzen);
begin
  fLadisPruefsatz.BestGrenzen[Index] := Value;
end;

procedure TPruefsatz.SetDatei(Value: string);
begin
  fDatei := Value;
end;

procedure TPruefsatz.SetLadisPruefsatz(Value: PruefType);
begin
  fLadisPruefsatz := Value;
end;

procedure TPruefsatz.SetLadisTermin(Value: Integer);
begin
  fLadisTermin := Value;
end;

procedure TPruefsatz.SetLaufend(Value: Boolean);
begin
  fLaufend := Value;
end;

procedure TPruefsatz.SetMesswerte(Index: Integer; Value: TLadisMesswerte);
begin
  fLadisPruefsatz.Messwert[Index] := Value;
end;

procedure TPruefsatz.SetMonatJahr(Value: Integer);
begin
  fMonatJahr := Value;
end;

procedure TPruefsatz.SetMsgReceiverHandle(Value: THandle);
begin
  fMsgReceiverHandle := Value;
end;

procedure TPruefsatz.SetNachuntersuchNr(Value: Integer);
begin
  fNachuntersuchNr := Value;
end;

procedure TPruefsatz.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;

procedure TPruefsatz.SetWennDannNr(Value: Integer);
begin
  fWennDannNr := Value;
end;

procedure TPruefsatz.SetWurdeGeloescht(Value: Boolean);
begin
  fWurdeGeloescht := Value;
end;

class function TPruefsatz.StaticEvalAkkreditierung(const aAkkText: string): TAkkreditierStatus;
var
  i : TAkkreditierStatus;
begin
  result := TAkkreditierStatus.akkUngueltig;
  for I := Low(TAkkreditierStatus) to High(TAkkreditierStatus) do begin
    if(i <> TAkkreditierStatus.akkUngueltig)
    and SameText(cAkkStatusText[i],aAkkText) then begin
      result := i;
      exit;
    end;
  end;
end;

class function TPruefsatz.StaticExtractPbDat(const aPbNr: string): Integer;
begin
  // Die Vorgehensweise zum Ermitteln des PB-Datums ist gleich der zum Ermitteln des PI-Datums.
  result := TProbe.StaticExtractPiDat(aPbNr);
end;

class function TPruefsatz.StaticExtractPbLfd(const aPbNr: string): Integer;
begin
  // Die Vorgehensweise zum Ermitteln des PB-Lfd ist gleich der zum Ermitteln des PI-Lfd.
  result := TProbe.StaticExtractPiLfd(aPbNr);
end;

class procedure TPruefsatz.StaticFuelleAkkListe(aAkkListe : TStrings);
begin
  aAkkListe.Clear;
  aAkkListe.Add(cAkkStatusText[TAkkreditierStatus.akkAusAnalyse]);
  aAkkListe.Add(cAkkStatusText[TAkkreditierStatus.akkNichtAkkreditiert]);
end;

class procedure TPruefsatz.StaticFuellStatusListe(aList: TStrings; aExclude: array of TPruefStatus);
var
  I: TPruefStatus;
  mIndex : Integer;
begin
  aList.Clear;
  TArray.Sort<TPruefStatus>(aExclude);
  for I := Low(TPruefStatus) to High(TPruefStatus) do begin
    if TArray.BinarySearch<TPruefStatus>(aExclude, i, mIndex) then
      continue;

    aList.Add(cPruefStatus[i]);
  end;
end;

class function TPruefsatz.StaticGetPB(aPbDat, aPbLfd: Integer; aKorrekturNr: Integer = 0): string;
var
  i: integer;
begin
  result := GetPiKey(aPbDat,aPbLfd);
  if (aKorrekturNr = 0)
  then exit;

  i :=((aKorrekturNr-1) div 26);  // 0=1..26, 1=27..52 usw
  if (aKorrekturNr in [1..26])
  then result := result + Chr(64 + i + aKorrekturNr)
  else result := result + Chr(64 + i) + Chr(96 + ((aKorrekturNr-1) mod 26)+1)
end;

class function TPruefsatz.StaticGetPB(aLadisPruefsatz: PruefType; aMitVersion: Boolean = true): string;
var
  i: integer;
begin
  result := GetPiKey(aLadisPruefsatz.PbDat,aLadisPruefsatz.PbLfd);
  if (aLadisPruefsatz.PbKorrNr = 0)
  or( not aMitVersion)
  then exit;

  i :=((aLadisPruefsatz.PbKorrNr-1) div 26);  // 0=1..26, 1=27..52 usw
  if (aLadisPruefsatz.PbKorrNr in [1..26])
  then result := result + Chr(64 + i + aLadisPruefsatz.PbKorrNr)
  else result := result + Chr(64 + i) + Chr(96 + ((aLadisPruefsatz.PbKorrNr-1) mod 26)+1)
end;

class function TPruefsatz.StaticGetPI(aLadisPruefsatz: PruefType): string;
begin
  result := GetPiKey(aLadisPruefsatz.PIDat,aLadisPruefsatz.PiLfd);
end;

class function TPruefsatz.StaticGetPI(aPruefsatz: TPruefsatz): string;
begin
  result := TPruefsatz.StaticGetPI(aPruefsatz.LadisPruefsatz);
end;

class function TPruefsatz.StaticGetPruefKey(aLadisPruefsatz: PruefType): string;
var
  mPruefsatz: TPruefsatz;
begin
  mPruefsatz := TPruefsatz.CreateSimple;
  try
    mPruefsatz.LadisPruefSatz := aLadisPruefSatz;
    result := mPruefsatz.GetPruefKey;
  finally
    mPruefsatz.Free;
  end;
end;

class function TPruefsatz.StaticGetPruefKey(aPiDat: TTag; aPiLfd, aULfd: integer): string;
var
  mLadisPruefSatz : PruefType;
begin
  FillChar(mLadisPruefSatz, SizeOf(mLadisPruefSatz),0);
  mLadisPruefSatz.PiDat := aPiDat;
  mLadisPruefSatz.PiLfd := aPiLfd;
  mLadisPruefSatz.ULfd := aULfd;
  result := TPruefsatz.StaticGetPruefKey(mLadisPruefSatz);
end;

class function TPruefsatz.StaticGetStatusEnum(const aStatusText: string; var aPruefStatus: TPruefStatus): Boolean;
var
   i : TPruefStatus;
begin
  aPruefStatus := TPruefStatus.psOffen;
  result := false;

  for I := Low(TPruefStatus) to High(TPruefStatus)
  do begin
    if (SameText(aStatusText, cPruefStatus[i]))
    then begin
      result := true;
      aPruefStatus := i;
      exit;
    end;//if
  end;//for
end;

class function TPruefsatz.StaticLoadPruefsatz(const aPruefKey: string; out aLadisPruefsatz: PruefType; aMsgReceiver: THandle = 0): Boolean;
var
  mPruefsatz : TPruefsatz;
begin
  result := false;
  mPruefsatz := TPruefsatz.CreateSimple;
  try
    Fillchar(aLadisPruefsatz, SizeOf(aLadisPruefsatz), 0);
    if mPruefsatz.LoadPruefsatz(aPruefKey, aMsgReceiver) then
    begin
      aLadisPruefsatz := mPruefsatz.LadisPruefsatz;
      result := true;
    end;
  finally
    mPruefsatz.Free;
  end;
end;

class function TPruefsatz.StaticPruefSatzExists(const aPruefKey: string; aMsgReceiver: THandle = 0): Boolean;
var
  mPruefsatz : TPruefsatz;
begin
  mPruefsatz := TPruefsatz.CreateSimple;
  try
    result := mPruefsatz.PruefSatzExists(aPruefKey, aMsgReceiver);
  finally
    mPruefsatz.Free;
  end;
end;

function TPruefsatz.SuchePruefSatzArchiv(const aPruefKey: string; aMsgReceiver: THandle = 0): Integer;
var
  mLadisDatum: TTag;
begin
  mLadisDatum := TProbe.StaticExtractPiDat(System.Copy(aPruefKey,1,10));
  fMonatJahr := GetMJausDat(mLadisDatum);
  OpenArchiv(fMonatJahr);
  ArPruefVZ.MsgReceiver := aMsgReceiver;
  result := ArPruefVZ.ReadStr(aPruefKey);
end;

function TPruefsatz.SuchePruefSatzLaufend(const aPruefKey: string; aMsgReceiver: THandle = 0): Integer;
begin
  // Wird in Unit Mvz durchgereicht und verhindert, dass das Pop-Up-Fenster bei Lock-TimeOut aufgeht.
  PruefVZ.MsgReceiver:= aMsgReceiver;
  result := PruefVZ.ReadStr(aPruefKey);
end;

procedure TPruefsatz.UnLockExclusiv;
begin
  if(not Assigned(fPruefVzPtr))then
    raise Exception.Create('TPruefsatz.UnLock -> "fPruefVzAktuell" ist nicht zugewiesen!');

  fPruefVzPtr.UnLock;
end;

procedure TPruefsatz.UnLockRecord;
begin
//  if Laufend then
//    NetUnLock(fPruef, fSatzNr,  fNetJobNr)
//  else
//    NetUnLock(fArPruef, fSatzNr,  fNetJobNr);

  DelJob (fNetJobNr);
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.AddEinenPruefauftrag(const aPI: string; aUlfd: Integer; out aPruefsatz: TPruefsatz; aCheckPruefSatz: Boolean = true): Boolean;
var
  mLadisPruefsatz: PruefType;
  mPruefSatz: TPruefSatz;
begin
  result := false;
  mPruefSatz := FindPI_Ulfd( aPI, aULfd);
  if not(Assigned(mPruefSatz))
  then begin
    FillChar(mLadisPruefsatz, SizeOf(mLadisPruefsatz),0);
    mLadisPruefsatz.PiDat := TProbe.StaticExtractPiDat(aPI);
    mLadisPruefsatz.PiLfd := TProbe.StaticExtractPiLfd(aPI);
    mLadisPruefsatz.ULfd := aUlfd;
    try
      aPruefsatz := TPruefSatz.CreateSimple;
      aPruefsatz.LadisPruefsatz := mLadisPruefsatz;

      if not aPruefsatz.PruefSatzExists(TPruefSatz.StaticGetPruefKey(mLadisPruefsatz))
      then raise EPruefsatzUngueltig.Create('');

      if not aPruefsatz.LoadPruefsatz(TPruefSatz.StaticGetPruefKey(mLadisPruefsatz))
      then raise EPruefsatzUngueltig.Create('');

      if(aPruefsatz.LadisPruefsatz.AnalyseArt <= 0)
      then raise EPruefsatzUngueltig.Create('');

      Add(aPruefsatz);
      result := true;
    except
      on E: EPruefsatzUngueltig
      do aPruefsatz.Free;
    end;
  end;
//
//
//
//  or aPruefsatz.PruefSatzExists(TPruefSatz.StaticGetPruefKey(mLadisPruefsatz))
//  then begin
//    aPruefsatz.LoadPruefsatz(TPruefSatz.StaticGetPruefKey(mLadisPruefsatz));
//    if(aPruefsatz.LadisPruefsatz.AnalyseArt > 0)
//    then begin
//      Add(aPruefsatz);
//      result := true;
//    end;
//  end
//  else aPruefsatz.Free;
end;

procedure TPruefsatzListe.ExtractArchiv(aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false);
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mAnalyse: TAnalyse;
  mSorter: TPruefsatzListe.TSortLaufend;
begin
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSuchPruefsatz.Laufend := false;
  mSorter := TPruefsatzListe.TSortLaufend.Create;
  try
    // Suche mit der Instanz von TSortLaufend durchfuehren
    Find(mSuchPruefsatz, aSuchListe, mSorter, aIsSorted);
  finally
    mSorter.Free;
    mAnalyse.Free;
    mSuchPruefsatz.Free;
  end;
end;

procedure TPruefsatzListe.ExtractLaufend(aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false);
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mAnalyse: TAnalyse;
  mSorter: TPruefsatzListe.TSortLaufend;
begin
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSuchPruefsatz.Laufend := true;
  mSorter := TPruefsatzListe.TSortLaufend.Create;
  try
    // Suche mit der Instanz von TSortLaufend durchfuehren
    Find(mSuchPruefsatz, aSuchListe, mSorter, aIsSorted);
  finally
    mSorter.Free;
    mAnalyse.Free;
    mSuchPruefsatz.Free;
  end;
end;

procedure TPruefsatzListe.ExtractPI(const aPI: string; aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false);
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mSorter : TPruefsatzListe.TSortPI;
  mAnalyse: TAnalyse;
begin
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  mLadisPruefSatz.PiDat := TProbe.StaticExtractPiDat(aPI);
  mLadisPruefSatz.PiLfd := TProbe.StaticExtractPiLfd(aPI);
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSorter := TPruefsatzListe.TSortPI.Create;
  try
    // Suche mit der Instanz von TSortPI durchfuehren
    Find(mSuchPruefsatz,
         aSuchListe,
         mSorter,
         aIsSorted
         );
  finally
    mAnalyse.Free;
    mSorter.Free;
    mSuchPruefsatz.Free;
  end;
end;

function TPruefsatzListe.FindAnalyseNr(aAnalyseNr: Integer; aIsSorted: Boolean = false): TPruefsatz;
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mSuchListe: TPruefsatzListe;
  mAnalyse: TAnalyse;
  mSorter: TPruefsatzListe.TSortAnalyseNr;
begin
  result := nil;
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  mLadisAnalyse.Nummer := aAnalyseNr;
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSorter := TPruefsatzListe.TSortAnalyseNr.Create;
  mSuchListe:= TPruefsatzListe.Create;
  try
    // Suche mit der Instanz von TSortAnalyseNr durchfuehren
    if Find(mSuchPruefsatz, mSuchListe, mSorter, aIsSorted)
    then result := mSuchListe[0]
  finally
    mSorter.Free;
    mAnalyse.Free;
    mSuchListe.Free;
    mSuchPruefsatz.Free;
  end;
end;

function TPruefsatzListe.FindKundeNr(aKundeNr: Integer; aIsSorted: Boolean = false): TPruefsatz;
var
  mKunde: TKunde;
  mLadisKunde: KundenType;
  mDummyLadisPruefSatz: PruefType;
  mDummyLadisAnalyse: AnalyseType;
  mSuchPruefsatz: TPruefsatz;
  I: Integer;
  mSuchListe: TPruefsatzListe;
  mAnalyse: TAnalyse;
  mSorter: TPruefsatzListe.TSortKundeNr;
begin
  result := nil;
  FillChar(mDummyLadisPruefSatz,SizeOf(mDummyLadisPruefSatz),0);
  FillChar(mDummyLadisAnalyse,SizeOf(mDummyLadisAnalyse),0);

  FillChar(mLadisKunde, SizeOf(mLadisKunde),0);
  mLadisKunde.Nummer := aKundeNr;

  mSuchListe:= TPruefsatzListe.Create;
  mKunde:= TKunde.Create(mLadisKunde);
  mAnalyse := TAnalyse.Create(mDummyLadisAnalyse);
  mSorter := TPruefsatzListe.TSortKundeNr.Create;
  mSuchPruefsatz := TPruefsatz.Create(mDummyLadisPruefSatz, mAnalyse, mKunde);
  try
    // Suche mit der Instanz von TSortKundeNr durchfuehren
    if Find(mSuchPruefsatz, mSuchListe, mSorter, aIsSorted)
    then result := mSuchListe[0];
  finally
    mSorter.Free;
    mAnalyse.Free;
    mSuchListe.Free;
    mSuchPruefsatz.Free;
  end;
end;

function TPruefsatzListe.FindPA(const aPA: Integer; aIsSorted: Boolean = false): TPruefsatz;
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mSuchListe: TPruefsatzListe;
  mSorter: TPruefsatzListe.TSortPA;
  mAnalyse: TAnalyse;
begin
  result := nil;
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mLadisPruefSatz.PaNr := aPA;
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSuchListe:= TPruefsatzListe.Create;
  mSorter := TPruefsatzListe.TSortPA.Create;
  try
    // Suche mit der Instanz von TSortPA durchfuehren
    if Find(mSuchPruefsatz, mSuchListe, mSorter, aIsSorted)
    then result := mSuchListe[0]
  finally
    mAnalyse.Free;
    mSorter.Free;
    mSuchListe.Free;
    mSuchPruefsatz.Free;
  end;
end;

{{
<param name="aPruefberichtNr"> (LongWord) </param>
<param name="aIsSorted"> (Boolean) </param>
Sucht den Pruefsatz mit der PruefberichtsNr aus den Parametern.
}
function TPruefsatzListe.FindPB(aPruefberichtNr: LongWord; aIsSorted: Boolean = false): TPruefsatz;
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mSuchListe: TPruefsatzListe;
  mSorter : TPruefsatzListe.TSortPB;
  mAnalyse : TAnalyse;
begin
  result := nil;
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  // Das PB-Datum, nach dem gesucht wird.
  mLadisPruefSatz.PbDat := TPruefsatz.StaticExtractPbDat(IntToStr(aPruefberichtNr));
  mLadisPruefSatz.PbLfd :=  TPruefsatz.StaticExtractPbLfd(IntToStr(aPruefberichtNr));
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchListe:= TPruefsatzListe.Create;
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSorter := TPruefsatzListe.TSortPB.Create;
  try
    // Suche mit der Instanz von TSortPB durchfuehren
    if Find(mSuchPruefsatz, mSuchListe, mSorter, aIsSorted)
    then result := mSuchListe[0];
  finally
    mAnalyse.Free;
    mSorter.Free;
    mSuchListe.Free;
    mSuchPruefsatz.Free;
  end;
end;

{{
<param name="aPruefberichtNr"> (LongWord) </param>
<param name="aIsSorted"> (Boolean) </param>
Sucht den Pruefsatz mit der PruefberichtsNr aus den Parametern.
}
function TPruefsatzListe.FindPB_Datum(aPBintDatum: Integer; aIsSorted: Boolean = false): TPruefsatz;
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mSuchListe: TPruefsatzListe;
  mSorter : TPruefsatzListe.TSortPB_Datum;
  mAnalyse: TAnalyse;
begin
  result := nil;
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  // Das PB-Datum, nach dem gesucht wird.
  mLadisPruefSatz.PbDat := aPBintDatum;
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchListe:= TPruefsatzListe.Create;
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSorter := TPruefsatzListe.TSortPB_Datum.Create;
  try
    // Suche mit der Instanz von TSortPB_Datum  durchfuehren
    if Find(mSuchPruefsatz, mSuchListe, mSorter, aIsSorted)
    then result := mSuchListe[0];
  finally
    mAnalyse.Free;
    mSorter.Free;
    mSuchListe.Free;
    mSuchPruefsatz.Free;
  end;
end;

function TPruefsatzListe.FindPI(const aPI: string): TPruefsatz;
var
  mSuchListe: TPruefsatzListe;
begin
  result := nil;
  mSuchListe:= TPruefsatzListe.Create;
  try
    ExtractPI(aPI, mSuchListe);
    if (mSuchListe.Count > 0)
    then result := mSuchListe[0]
  finally
    mSuchListe.Free;
  end;
end;

{{
<param name="aPI"> (string) </param>
<param name="aULfd"> (Integer) </param>
<param name="aIsSorted"> (Boolean) </param>
Sucht den Pruefsatz mit der PI und ULfd aus den Parametern.
}
function TPruefsatzListe.FindPI_Ulfd(const aPI: string; aULfd: Integer; aIsSorted: Boolean = false): TPruefsatz;
var
  mSuchListe: TPruefsatzListe;
begin
  mSuchListe:= TPruefsatzListe.Create;
  try
    FindPI_Ulfd(aPI, aULfd, mSuchListe, aIsSorted);
    if(mSuchListe.Count > 0)
    then result := mSuchListe[0]
    else result := nil;
  finally
    mSuchListe.Free;
  end;
end;

{{
<param name="aPI"> (string) </param>
<param name="aULfd"> (Integer) </param>
<param name="aIsSorted"> (Boolean) </param>
Sucht den Pruefsatz mit der PI und ULfd aus den Parametern.
}
procedure TPruefsatzListe.FindPI_Ulfd(const aPI: string; aULfd: Integer; aSuchListe: TPruefsatzListe; aIsSorted: Boolean = false);
var
  I: Integer;
  mSuchPruefsatz : TPruefsatz;
  // Dummy
  mLadisPruefSatz : PruefType;
  // Dummy
  mLadisAnalyse : AnalyseType;
  mAnalyse: TAnalyse;
  mSorter: TPruefsatzListe.TSortUlfd;
begin
  FillChar(mLadisPruefSatz,SizeOf(mLadisPruefSatz),0);
  Fillchar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);

  mLadisPruefSatz.PiDat := TProbe.StaticExtractPiDat(aPI);
  mLadisPruefSatz.PiLfd := TProbe.StaticExtractPiLfd(aPI);
  mLadisPruefSatz.ULfd := aUlfd;
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mSuchPruefsatz := TPruefsatz.Create(mLadisPruefSatz,mAnalyse);
  mSorter := TPruefsatzListe.TSortUlfd.Create;
  try
    // Suche mit der Instanz von TSortUlfd durchfuehren
    Find(mSuchPruefsatz, aSuchListe, mSorter, aIsSorted);
  finally
    mSorter.Free;
    mAnalyse.Free;
    mSuchPruefsatz.Free;
  end;
end;

procedure TPruefsatzListe.FuelleAusLadis(aVonDatum, aBisDatum: TDateTime);
var
  mSatzNr: Integer;
  mModuloWert: Integer;
  mAnzahlRecords: Integer;
  s,mDateiname: string;
  mFileStream: TFileStream;
  mPruefSatz: TPruefsatz;
  mLadisPruefSatz: PruefType;
  mPruefDateiListe: TStringlist;
  I: Integer;
  mPiDatum,
  mVonNurDatum,
  mBisNurDatum : TDateTime;
  mProgressbarHelper : TProgressbarHelper;
  mLaufend: Boolean;
begin
  mVonNurDatum := Trunc(aVonDatum);
  mBisNurDatum := Trunc(aBisDatum);

  mProgressbarHelper := TProgressbarHelper.Create(Integer(Self), fonAbbruch);
  mPruefDateiListe:= TStringlist.Create;
  try
    mPruefDateiListe.Add(NormDirVz + '\Samples\PRUEF.des');
    if not NurLaufende
    then TDatei.StaticErstelleArchivDateiListe(NormDirVz  + 'Samples\','Pruf','des', mPruefDateiListe, false, mVonNurDatum, mBisNurDatum);

    for I := 0 to mPruefDateiListe.Count - 1
    do begin
      if(Abbruch)
      then exit;

      mLaufend := (StrFind('PRUEF.des',mPruefDateiListe[i]) > 0);
      s := mPruefDateiListe[i];
      mFileStream := TFileStream.Create(s, fmOpenReadWrite or fmShareDenyNone);
      try
        mAnzahlRecords := GetAnzRecords(mFileStream);

        mModuloWert := Max(1, (mAnzahlRecords-1) div 100);
        if(MitInfo)
        then mProgressbarHelper.StepCount := mModuloWert;

        mDateiname := TPath.GetFileName(mFileStream.FileName);
        mSatzNr := 1;

        if(MitInfo)
        then begin
          mProgressbarHelper.Max := mAnzahlRecords;
          mProgressbarHelper.Info := Format('Durchsuche Prüf-Datei %s --- %d/%d',[TPath.GetFileName(s),i+1,mPruefDateiListe.Count]);
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarHelper));
        end;//if

        while (mSatzNr < mAnzahlRecords)
        do begin
          if(Abbruch)
          then exit;

          if LadisLoad(mSatzNr, mFileStream, mLadisPruefSatz)
          then begin
            if(MitInfo)
            then mProgressbarHelper.UntenText :=  Format('Prüfe Auftrags-Analyse #%d aus PI%',[mLadisPruefsatz.Ulfd, TPruefSatz.StaticGetPI(mLadisPruefsatz)]);

            mPiDatum := TConvertDatum.StaticIntDateToDateTime(mLadisPruefSatz.PiDat);
            if (mLaufend
            or DateTimeInRange(mPiDatum, mVonNurDatum, mBisNurDatum))
            then begin
              mPruefSatz := TPruefsatz.CreateSimple;
              mPruefSatz.LadisPruefsatz := mLadisPruefSatz;
              mPruefSatz.Datei := mDateiname;
              mPruefSatz.Laufend := mLaufend;
              mPruefSatz.MonatJahr := TProbe.StaticGetMonatJahr(mPruefSatz.GetPi);
              mPruefSatz.SatzNr := mSatzNr;
              Add(mPruefSatz);
            end;//if
          end;//if

          if (MitInfo)
          and (mSatzNr mod mModuloWert = 0)
          then begin
            SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarHelper));
            mProgressbarHelper.UntenText :=  '';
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
    mProgressbarHelper.Free;
    mPruefDateiListe.Free;
  end;
end;

function TPruefsatzListe.GetAnzRecords(aFileStream: TFileStream = nil): Integer;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TPruefsatzListe.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');
  result := aFileStream.Size div Sizeof(PruefType)
end;

function TPruefsatzListe.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aPruefsatz: PruefType): Boolean;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TPruefsatzListe.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= GetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(PruefType);
  aFileStream.Read(aPruefsatz,Sizeof(PruefType));
  EntschluesselnBuf(aPruefsatz,sizeOf(aPruefsatz));
  result :=     (aPruefsatz.PiDat > 0)
            and (aPruefsatz.PiLfd > 0)
            and (aPruefsatz.ULfd > 0);
end;

procedure TPruefsatzListe.SortPI_ULfd;
var
  mSortUlfd: TPruefsatzListe.TSortUlfd;
begin
  mSortUlfd:= TPruefsatzListe.TSortUlfd.Create;
  try
    Sort(mSortUlfd);
  finally
    mSortUlfd.Free;
  end;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe.TSortAnalyseNr ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortAnalyseNr.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  result := aPruefsatz1.LadisPruefSatz.AnalyseArt - aPruefsatz2.LadisPruefSatz.AnalyseArt;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe.TSortKundeNr *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortKundeNr.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  if ( Assigned(aPruefsatz1.Kunde)
  and  Assigned(aPruefsatz2.Kunde))
  then result := aPruefsatz1.Kunde.LadisKunde.Nummer - aPruefsatz2.Kunde.LadisKunde.Nummer
  else result := 0;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe.TSortLaufend *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortLaufend.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  result := Integer(aPruefsatz1.Laufend) - Integer(aPruefsatz2.Laufend);
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPruefsatzListe.TSortPA ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortPA.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  result := aPruefsatz1.LadisPruefSatz.PaNr - aPruefsatz2.LadisPruefSatz.PaNr;
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPruefsatzListe.TSortPB ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortPB.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  result := aPruefsatz1.PruefberichtNr - aPruefsatz2.PruefberichtNr;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe.TSortPB_Datum *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortPB_Datum.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  result := aPruefsatz1.LadisPruefSatz.PbDat - aPruefsatz2.LadisPruefSatz.PbDat;
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPruefsatzListe.TSortPi ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortPi.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
begin
  // PI mit der kleinsten Nummer zuerst.
  result := CompareText(aPruefsatz1.GetPi, aPruefsatz2.GetPi);
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe.TSortTermin ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortTermin.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
var
  mSortPi : TPruefsatzListe.TSortPi;
begin
  mSortPi := TPruefsatzListe.TSortPi.Create;
  try
    // PI mit der kleinsten Nummer zuerst.
    result := mSortPi.Compare(aPruefsatz1, aPruefsatz2);
    // Sind die PI gleich?
    if (result = 0) then
    begin
      // Die PI sind gleich.
      // Kuerzester Termin zuerst.
      result := aPruefsatz1.LadisTermin - aPruefsatz2.LadisTermin;
      // Sind die Termine gleich?
      if (result = 0) then
        // Die Termine sind gleich
        // Die kleinere LfdNr der Analyse zuerst nemhen.
        result := aPruefsatz1.fLadisPruefsatz.Ulfd - aPruefsatz2.fLadisPruefsatz.Ulfd;
    end;
  finally
    mSortPi.Free;
  end;
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefsatzListe.TSortUlfd *******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPruefsatzListe.TSortUlfd.Compare(const aPruefsatz1, aPruefsatz2 : TPruefsatz): Integer;
var
  mSortPi : TPruefsatzListe.TSortPi;
begin
  mSortPi := TPruefsatzListe.TSortPi.Create;
  try
    // PI mit der kleinsten Nummer zuerst.
    result := mSortPi.Compare(aPruefsatz1, aPruefsatz2);
    // Sind die PI gleich?
    if (result = 0) then
      // Die PI sind gleich.
      // Kleinste ULfd zuerst nehmen.
      result := aPruefsatz1.fLadisPruefsatz.Ulfd - aPruefsatz2.fLadisPruefsatz.Ulfd;
  finally
    mSortPi.Free;
  end;
end;


{ TPruefsatzListe.TSortLaufend }

end.
