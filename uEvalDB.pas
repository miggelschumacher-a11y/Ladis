unit uEvalDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uUniLabCsv, TypInfo,
  Typen, Sonstig, NetzIO, Windows, Forms, Controls, IdBaseComponent,  uProbeManager,
  IdComponent, IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase,uProbe,
  IdMessageClient, IdSMTPBase, Datasnap.DBClient, IniFiles, uLkJSON, Variants,uKunde,
  uBasisThreads, SyncObjs, uStringlistEx, uObjectList, System.Generics.Collections, uWirkstoffProbenAnalyse,
  uPbVersandDB, uPbVersandManager, uPruefsatz, uBasisList,  uPbVersand,dPerformanceInfo,
  System.Generics.Defaults, uProbenAnalysePA, uBarcode;

type
  EEvalDB = class(Exception)
  end;

  { TODO -cExtrafields : Extrafields }
//  TOnCmpPruefsaetze = function (aPruefsatz1, aPruefsatz2: PruefType): Boolean of object;
  TEvalEinenDatenDatensatzPrc = procedure of object;
  //1 Enthaelt die Probe und die Pr�fauftrage, die an den Synchronisations-Thread uebergeben werden.
  TEvalData = class(TObject)
  private
    fAnwender: string;
    fProbe: TProbe;
    fPruefsatz: TPruefsatzListe;
    fPruefListe: TStringList;
    fMessageType: LongWord;
    fMessageWin: THandle;
    fPbVersandListe: TPbVersandListe;
    fLoeschPruefsatzListe: TPruefsatzListe;
    fPA_DelProbenAnalyseListe: TProbenAnalysePA_Liste;
    fPA_ProbenAnalyseListe: TProbenAnalysePA_Liste;
    fMessageWinPA: THandle;
    fBarcode: TBarcode;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    function Copy: TEvalData;
    property Anwender: string read fAnwender write fAnwender;
    property Probe: TProbe read fProbe write fProbe;
    property PruefsatzListe: TPruefsatzListe read fPruefsatz write fPruefsatz;
    property PruefListe: TStringList read fPruefListe write fPruefListe;
    property MessageType: LongWord read fMessageType write fMessageType;
    property MessageWin: THandle read fMessageWin write fMessageWin;
    property PbVersandListe: TPbVersandListe read fPbVersandListe write fPbVersandListe;
    property LoeschPruefsatzListe: TPruefsatzListe read fLoeschPruefsatzListe write fLoeschPruefsatzListe;
    property PA_DelProbenAnalyseListe: TProbenAnalysePA_Liste read fPA_DelProbenAnalyseListe write fPA_DelProbenAnalyseListe;
    property PA_ProbenAnalyseListe: TProbenAnalysePA_Liste read fPA_ProbenAnalyseListe write fPA_ProbenAnalyseListe;
    property MessageWinPA: THandle read fMessageWinPA write fMessageWinPA;
    property Barcode: TBarcode read fBarcode write fBarcode;
  end;

  TEvalDataList = class(TBasisList<TEvalData>)
    type
      TSortPI = class(TComparer<TEvalData>)
        function Compare(const aEvalData1, aEvalData2: TEvalData): Integer; override;
      end;

    function FindPI(const aPI: string; aFindList: TEvalDataList; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortPI;
  end;

  TLadisPruefSatz = class(TObject)
  private
    fAktion: TAktion;
    fAnwender: string;
    fLadisPruefsatz: PruefType;
  public
    property Aktion: TAktion read fAktion write fAktion;
    property Anwender: string read fAnwender write fAnwender;
    property LadisPruefsatz: PruefType read fLadisPruefsatz write fLadisPruefsatz;
  end;

  TLadisProbenPruefauftrag = class(TObject)
  private
    fAnalysNr: Integer;
    fGeaendert: Boolean;
    fULfd: Integer;
  public
    property AnalyseNr: Integer read fAnalysNr write fAnalysNr;
    property Geaendert: Boolean read fGeaendert write fGeaendert;
    property ULfd: Integer read fULfd write fULfd;
  end;


  {{
  MS
  Stand: 31.03.2020
  Diese Klasse dient der Synchronisation der DB-Aequivalente mit den entsprechenden Ladis-Strukturen.
  Die Daten von �ProbenType� werden in der DB in der Tabelle �proben� , von �PruefType� in der Tabelle �pruef� gespeichert.
  ProbenType hat hat in seiner Struktur das Array �PruefAuftrag�, dessen Daten in der DB in der Tabelle �probe_pruefauftrag� abgebildet werden.
  Die Ladis-Struktur �PruefType� hat in seiner Struktur das Array �Messwert� , dessen Daten in der DB in der Tabelle �messwert_pruef� abgebildet werden.
  }
  TEvalDB = class(TBasisThread)
  private
    fArbeitPruefSatz: PruefType;
    fArbeitsProbe: ProbenType;
    fBenutzer: string;
    fBenutzerNr: Integer;
    fDevMode: Boolean;
    fInfo: TStringListEx;
    fLock: TCriticalSection;
    fMessageType: LongWord;
    fMessageWin: THandle;
    fprcMesswert: TADOStoredProc;
    fprcD_Probe: TADOStoredProc;
    fprcD_Pruef: TADOStoredProc;
    fprcProbe: TADOStoredProc;
    fprcProbePruefauftrag: TADOStoredProc;
    fprcPruef: TADOStoredProc;
    fProbenPruefauftragsListeDB: TStringList;
    fPruefsatzliste: TStringList;
    fqLoescheProbenPruefauftrag: TADOQuery;
    fqLoeschePruefsatz: TADOQuery;
    fqMesswerte: TADOQuery;
    fqNU: TADOQuery;
    fqProbe: TADOQuery;
    fqProbePruefauftrag: TADOQuery;
    fqPruef: TADOQuery;
    fqWD: TADOQuery;
    fPbVersandDB: TPbVersandDB;
    fPbVersandManager: TPbVersandManager;
    //1 Enthaelt Object von Typ TPruefsatz
    fPruefsatzListeEx: TPruefsatzListe;
    fEvalDataList: TEvalDataList;
    fArbeitsEvalData: TEvalData;
    fPbVersandListe: TPbVersandListe;
    fConnection: TAdoConnection;
    fPerformanceInfoData: TPerformanceInfoData;
    fProbeManager: TProbeManager;
    fPA_CmpProbenAnalyseListe: TProbenAnalysePA_Liste;
    fPA_DelProbenAnalyseListe: TProbenAnalysePA_Liste;
    fPA_ProbenAnalyseListe: TProbenAnalysePA_Liste;
    {{
    Zur Aufnahme der Datensätze, die beim Prüfen der PA nicht abgearbeitet werden konnten, weil zum Beispiel ein Lock vorlag.
    }
    fPA_RueckstellListe: TProbenAnalysePA_Liste;
    fBarcode: TBarcode;
    procedure AddProbe(aEvalData: TEvalData);
    procedure AddProbeZuBearbeitungsListe(aEvalData: TEvalData);
    procedure AddPruefsatzZuBearbeitungsListe(aPruefsatz: PruefType; aAktion: TAktion; const aAnwender: string);
    procedure ClearListe(aPruefsatzListe: TStringList);
    procedure CopyDbMesswerte(var aPruefsatzDB: PruefType);
    procedure CopyDbProben(var aProbe: ProbenType);
    procedure CopyDbPruefsatz(var aPruefsatzDB: PruefType);
    procedure CopyProbenPruefauftraege(var aProbe: ProbenType);
    procedure DoErstellZeitpunktPBS;
    procedure DoLoescheProbenPruefauftrag(aRecID: Integer);
    {{
    Stand 31.05.2023
    In der Stored-Procedure sind folgende Befehle gelistet.
    delete from Probe_Pruefauftrag where PiNr = @PI and P_ulfd = @ulfd;
    delete from Pruef where PiNr = @PI and ulfd = @ulfd;
    delete from PruefEx where Pi = @PI and ulfd = @ulfd;
    delete from NMR_Messung_V where PI = @PI and AnalyseNr = @AnalyseNr;
    delete from PbVersand_V where PI = @PI and ulfd = @ulfd and AnalyseNr = @AnalyseNr;
    exec I_DeletedPerformanceInfo @PI, @AnalyseNr, @ulfd, @LoeschWer;
    delete from PerformanceInfo_V where PI = @PI and AnalyseNr = @AnalyseNr and ulfdNr = @ulfd;
    delete from proben_nachuntersuch where PiNr = @PI and NachUntNr = @NachUntNr;
    delete from proben_wenndann where PiNr = @PI and Art = @AnalyseNr and WdGrp = @WdGrp;
    delete from WirkstoffProbenAnalyse_V where Pi = @PI and ulfd = @ulfd and AnalyseNr = @AnalyseNr;
    delete from wpbverlauf where PiNr = @PI  and p_ulfd = @ulfd;
    delete from ZusatzText_V where Pi = @PI  and ulfd = @ulfd;
    delete from ImpMesswertInfo_V where Pi = @PI;
    delete from Heristo_V where Pi = @PI and AnalyseNr = @AnalyseNr and lfdNr = @ulfd;
    delete from MesswertEx_V where Pi = @PI and ulfd = @ulfd;
    }
    procedure DoLoeschePruefsatz(const aPiNr: string; aAnalyseNr, aLfdNr, aWdGrp, aNachUntNr: Integer; const aLoeschWer: string);
    function DoMesswerte(const aPiNr: string; aPruefsatz: PruefType): Boolean;
    {{
    Prueft, ob NU angelegt werden müssen.
    WICHTIG!
    Die Routine darf erst aufgerufen werden nachdem die
    Proben-Pruefauftraege abgehandelt sind!
    }
    procedure DoNachuntersuchung(aProbe: ProbenType);
    procedure DoppelteProbenEntfernen(const aSuchPI: string);
    procedure DoppeltePruefsaetzeEntfernen(const aSuchPara: string);
    function DoProbe(aProbe: ProbenType): Boolean;
    procedure DoPerformanceInfoGeloeschte(aEvalData: TEvalData);
    procedure DoProbenPruefauftragGeloeschte(aEvalData: TEvalData);
    procedure DoPruefGeloeschte(aLoeschListe: TPruefsatzListe);
    function DoProbePruefauftrag(aProbe: ProbenType): Boolean;
    function DoPruefsatz(aPruefsatz: PruefType): Boolean;
    {{
    Prueft, ob WD angelegt werden müssen.
    WICHTIG!
    Die Routine darf erst aufgerufen werden nachdem die
    Proben-Pruefauftraege abgehandelt sind!
    }
    procedure DoWennDann(aProbe: ProbenType);
    procedure EvalEinenDatensatz(aEvalEinenDatenDatensatzPrc: TEvalEinenDatenDatensatzPrc);
    procedure ExecuteProbe;
    procedure ExecutePruefsatz;
    class function GetPI(aProbe: ProbenType): string; overload;
    class function GetPI(aPruefsatz: PruefType): string; overload;
    function IstMesswertGeaendert(aPruefsatz, aPruefsatzDB: PruefType): Boolean;
    function IstPruefsatzGeaendert(aPruefsatz, aPruefsatzDB: PruefType): Boolean;
    function LadeMesswerte(const aPiNr: string; aULfdNr: Integer): Boolean;
    function LadeNU(const aPiNr: string): Boolean;
    function LadeProbe(const aPiNr: string): Boolean;
    function LadeProbePruefauftraege(const aPiNr: string): Boolean;
    function LadePruefSatz(const aPiNr: string; aPruefsatz: PruefType): Boolean;
    function LadeWD(const aPiNr: string): Boolean;
    function MakeMesswertIndex(const aPiNr: string; aPruefsatz: PruefType): string;
    function MakeProbenPruefauftragIndex(aProbe: ProbenType; aIndex: Integer): string;
    procedure NeueNU(const aPI: string; aNuNr: Integer; aNachAm, aTermin, aTerminZeit: TDateTime; aNachWer, aNachPer: Integer);
    procedure NeueWD(const aPI: string; aWdGrp: Integer; aAnalyseNr: Integer; aWdDatum, aTermin, aTerminZeit: TDateTime; aWdWer: Integer);
    function ProbeGeaendert(aProbe, aProbeDB: ProbenType): Boolean;
    function ProbenPruefauftraegeGeandert(aProbe, aProbeDB: ProbenType): Boolean;
    procedure ProbenPruefauftraegeInListe(aProbe: ProbenType);
    {{
    Prueft, ob es noch Pruefauftraege mit der entsprechenden NU-Nr gibt.
    fqNU muss geoeffnet sein.
    }
    procedure PruefeLoeschenNU(const aPI : string);
    {{
    Legt, wenn erforderlich, für Tabelle "proben_nachuntersuch" Datensaetze an.
    fqNU muss geoeffnet sein.
    }
    procedure PruefeNeueNU(aProbe: ProbenType);
    {{
    Legt, wenn erforderlich, für Tabelle "proben_nachuntersuch" Datensaetze an.
    fqNU muss geoeffnet sein.
    }
    procedure PruefeNeueWD(aProbe: ProbenType);
    function WertGeaendert(const aWert1, aWert2: variant): Boolean;
    procedure FuellePruefsatzlisteEx(aPruefSatzListe: TPruefsatzListe);
    procedure DoBarcode;
    procedure FuelleVersandListe(aVersandList: TPbVersandListe);
  protected
    procedure ExecutePrim; override;
  public
    constructor CreateEvalDB(aMessageType: LongWord; aMessageWin: THandle; aDevMode: Boolean; const aBenutzer: string; aBenutzerNr: integer; const aOutOrdner: string);
    destructor Destroy; override;
    procedure DoProbenAnalysenPA;
    procedure DoVersand;
    class procedure AddPruefsatz(aPruefsatz: PruefType; aPruefsatzListe: TStringList; aAktion: TAktion; const aAnwender: string); static;
    class procedure AddPruefsatzEx(aPruefsatz: TPruefsatz); static;
    procedure FuellePruefsatzliste(aQuellListe: TStringList);
    class function MakePruefsatzIndex(aPruefsatz: PruefType): string; static;
    procedure PruefeProbe;
    procedure SyncDB(aEvalData: TEvalData);
    {{
    Stand 31.05.2023
    In der Stored-Procedure sind folgende Befehle gelistet.
    delete from Proben where PiNr = @PI;
    delete from Probe_Pruefauftrag where PiNr = @PI;
    delete from Pruef where PiNr = @PI;
    delete from PruefEx where Pi = @PI;
    delete from NMR_Messung_V where PI = @PI;
    delete from PbVersand_V where PI = @PI;
    exec I_DeletedPerformanceInfo @PI, null, null, @LoeschWer ;
    delete from PerformanceInfo_V where PI = @PI;
    delete from proben_extrafields where PiNr = @PI;
    delete from proben_nachuntersuch where PiNr = @PI;
    delete from proben_wenndann where PiNr = @PI;
    delete from WirkstoffProbenAnalyse_V where Pi = @PI;
    delete from wpbverlauf where PiNr = @PI;
    delete from wpruef_inout where PiNr = @PI;
    delete from ZusatzText_V where Pi = @PI;
    delete from ImpMesswertInfo_V where Pi = @PI;
    delete from Heristo_V where Pi = @PI;
    delete from MesswertEx_V where Pi = @PI;
    }
    procedure DelProbe(const aPiNr, aLoeschWer: string);
    procedure DoEvalProbe;
    procedure DoEvalPruefSatz;
    procedure FuelleBarcode(aBarCode: TBarcode);
    procedure FuellePA_ProbenAnalyseListe(aQuelle, aZiel: TProbenAnalysePA_Liste);
    property EvalDataList: TEvalDataList read fEvalDataList;
    property PbVersandListe: TPbVersandListe read fPbVersandListe write fPbVersandListe;
    property PbVersandManager: TPbVersandManager read fPbVersandManager;
    property ArbeitPruefSatz: PruefType read fArbeitPruefSatz write fArbeitPruefSatz;
    property ArbeitsProbe: ProbenType read fArbeitsProbe write fArbeitsProbe;
    property ProbeManager: TProbeManager read fProbeManager;
    property Barcode: TBarcode read fBarcode;
  end;

implementation

uses
  uConvertDatum, Calls, uZusatzInfo, uProbeConst, dSyncDB, dDB, JclStrings, Math, dKonfig;

{ TEvalDB }

{
**************************************************************************************************************************************************************************************************************************************************** TEvalData *****************************************************************************************************************************************************************************************************************************************************
}
constructor TEvalData.Create;
begin
  inherited Create;
  PruefListe := TStringlist.Create;
  fProbe := TProbe.Create;
  fPruefsatz := TPruefsatzListe.Create();
  fPbVersandListe := TPbVersandListe.Create();
  fLoeschPruefsatzListe := TPruefsatzListe.Create();
  fPA_ProbenAnalyseListe := TProbenAnalysePA_Liste.Create();
  fPA_DelProbenAnalyseListe := TProbenAnalysePA_Liste.Create();
end;

destructor TEvalData.Destroy;
var
  I: Integer;
begin
  if Assigned(fBarCode)
  then FreeAndNil(fBarcode);

  FreeAndNil(fPA_DelProbenAnalyseListe);
  FreeAndNil(fPA_ProbenAnalyseListe);
  FreeAndNil(fLoeschPruefsatzListe);
  FreeAndNil(fPbVersandListe);
  FreeAndNil(fPruefsatz);
  for I := 0 to PruefListe.Count-1 do
  begin
    if Assigned(PruefListe.Objects[i])
    then PruefListe.Objects[i].Free;
  end;

  PruefListe.Free;
  fProbe.Free;
  inherited Destroy;
end;

function TEvalData.Copy: TEvalData;
var
  i : integer;
begin
  result := TEvalData.Create;
  result.fProbe := self.fProbe.Copy;
  result.Anwender := self.Anwender;
  result.MessageType:= self.MessageType;
  result.MessageWin:= self.MessageWin;
  result.MessageWinPA:= self.MessageWinPA;
  result.fPruefListe.Assign(self.fPruefListe);

  if Assigned(fBarcode)
  then result.fBarcode := fBarcode.Copy;

  for I := 0 to self.PruefsatzListe.Count - 1
  do result.PruefsatzListe.add(self.PruefsatzListe[i]);

  for I := 0 to self.fLoeschPruefsatzListe.Count - 1
  do result.fLoeschPruefsatzListe.add(self.fLoeschPruefsatzListe[i]);
end;

{
************************************************************************************************************************************************************************************************************************************************** TEvalDataList ***************************************************************************************************************************************************************************************************************************************************
}
function TEvalDataList.FindPI(const aPI: string; aFindList: TEvalDataList; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mTmp: TEvalData;
  mTmpLadisProbe: ProbenType;
begin
  if not aSorted
  then SortPI;

  mTmp := TEvalData.Create;
  try
    FillChar(mTmpLadisProbe,SizeOf(mTmpLadisProbe),0);
    mTmpLadisProbe.PiDat := TProbe.StaticExtractPiDat(aPI);
    mTmpLadisProbe.PiLfd := TProbe.StaticExtractPiLfd(aPI);
    mTmp.Probe.LadisProbe := mTmpLadisProbe;
    result := Find(mTmp, aFindList, TSortPI.Create, false, aStartIndex);
  finally
    mTmp.Free;
  end;
end;

procedure TEvalDataList.SortPI;
begin
  Sort((TComparer<TEvalData>(TEvalDataList.TSortPI.Create)));
end;

{
********************************************************************************************************************************************************************************************************************************************** TEvalDataList.TSortPI ***********************************************************************************************************************************************************************************************************************************************
}
function TEvalDataList.TSortPI.Compare(const aEvalData1, aEvalData2: TEvalData): Integer;
begin
  result := CompareStr(aEvalData1.Probe.GetPI,aEvalData2.Probe.GetPI);
end;

{
***************************************************************************************************************************************************************************************************************************************************** TEvalDB ******************************************************************************************************************************************************************************************************************************************************
}
constructor TEvalDB.CreateEvalDB(aMessageType: LongWord; aMessageWin: THandle; aDevMode: Boolean; const aBenutzer: string; aBenutzerNr: integer; const aOutOrdner: string);
begin
  inherited Create;
  fConnection := TAdoConnection.Create(Application);
  fConnection.LoginPrompt := false;
  fConnection.ConnectionString := DataDB.MainCon.ConnectionString;
  try
    fConnection.Open;
  except
    on E: Exception
    do raise EEvalDB.Create('TEvalDB.CreateEvalDB'+#13#10+E.Message);
  end;

  fPerformanceInfoData := TPerformanceInfoData.Create(fConnection);

  fBenutzer := aBenutzer;
  fBenutzerNr := aBenutzerNr;
  fDevMode := aDevMode;
//  fProbenliste := TStringlist.Create;
  fPruefsatzliste := TStringlist.Create;
  fProbenPruefauftragsListeDB := TStringlist.Create;
  fLock:= TCriticalSection.Create;
  FreeOnTerminate := false;

  fPbVersandDB := TPbVersandDB.Create(fConnection);

  fprcD_Probe := TADOStoredProc.Create(nil);
  fprcD_Probe.Connection := fConnection;
  fprcD_Probe.ProcedureName := 'D_Probe';
  fprcD_Probe.Parameters.Refresh;

  fprcD_Pruef := TADOStoredProc.Create(nil);
  fprcD_Pruef.Connection := fConnection;
  fprcD_Pruef.ProcedureName := 'D_Pruef';
  fprcD_Pruef.Parameters.Refresh;

  // Lädt eine eine Probe
  fqProbe := TAdoQuery.Create(nil);
  fqProbe.Connection := fConnection;
  fqProbe.SQL.Clear;
  fqProbe.SQL.Add('select');
  fqProbe.SQL.Add(' PiDat');
  fqProbe.SQL.Add(',PiLfd');
  fqProbe.SQL.Add(',KundenNummer0');
  fqProbe.SQL.Add(',KundenNummer1');
  fqProbe.SQL.Add(',KundenNummer2');
  fqProbe.SQL.Add(',KopieNr');
  fqProbe.SQL.Add(',StrukturKey');
  fqProbe.SQL.Add(',Abgeschlossen');
  fqProbe.SQL.Add(',Gesamtergebnis');
  fqProbe.SQL.Add(',VorlaeufigKz');
  fqProbe.SQL.Add(',PVDat');
  fqProbe.SQL.Add(',PVLfd');
  fqProbe.SQL.Add(',Reserve1');
  fqProbe.SQL.Add(',ErfassKz');
  fqProbe.SQL.Add(',ProbenEingang');
  fqProbe.SQL.Add(',VerfallDat');
  fqProbe.SQL.Add(',EingangPer');
  fqProbe.SQL.Add(',Verpackung');
  fqProbe.SQL.Add(',Anzahl');
  fqProbe.SQL.Add(',Temperatur');
  fqProbe.SQL.Add(',Sicherung');
  fqProbe.SQL.Add(',Sichtpruefung');
  fqProbe.SQL.Add(',Infos');
  fqProbe.SQL.Add(',Produkt');
  fqProbe.SQL.Add(',Charge1');
  fqProbe.SQL.Add(',Charge2');
  fqProbe.SQL.Add(',Probenentnahme');
  fqProbe.SQL.Add(',TerminDat');
  fqProbe.SQL.Add(',TerminZeit');
  fqProbe.SQL.Add(',IntFirma');
  fqProbe.SQL.Add(',IntLandKz');
  fqProbe.SQL.Add(',LagerraumKz');
  fqProbe.SQL.Add(',HerkunftslandKz');
  fqProbe.SQL.Add(',IntKopierGrund');
  fqProbe.SQL.Add(',PaBemerkung');
  fqProbe.SQL.Add(',Siegelnummer');
  fqProbe.SQL.Add(',Probenlagerzeit');
  fqProbe.SQL.Add(',Historie');
  fqProbe.SQL.Add(',VersenderLand');
  fqProbe.SQL.Add('from Proben');
  fqProbe.SQL.Add('where PiNr = :PiNr');
  fqProbe.Parameters.ParamByName('PiNr').Direction := TParameterDirection.pdInput;
  fqProbe.Parameters.ParamByName('PiNr').DataType := ftString;
  fqProbe.Prepared := true;

  // L�dt einen Messwert
  fqMesswerte := TAdoQuery.Create(nil);
  fqMesswerte.Connection := fConnection;
  fqMesswerte.SQL.Clear;
  fqMesswerte.SQL.Add('select');
  fqMesswerte.SQL.Add(' PiNr');
  fqMesswerte.SQL.Add(',Ulfd');
  fqMesswerte.SQL.Add(',ParaNr');
  fqMesswerte.SQL.Add(',PANr');
  fqMesswerte.SQL.Add(',Eingetragen');
  fqMesswerte.SQL.Add(',Ergebnis');
  fqMesswerte.SQL.Add(',FixListItem');
  fqMesswerte.SQL.Add(',VarListItem');
  fqMesswerte.SQL.Add(',WerListItem');
  fqMesswerte.SQL.Add(',Wert');
  fqMesswerte.SQL.Add(',MinWertGruen');
  fqMesswerte.SQL.Add(',MaxWertGruen');
  fqMesswerte.SQL.Add(',MinWertGelb');
  fqMesswerte.SQL.Add(',MaxWertGelb');
  fqMesswerte.SQL.Add(',MaxWertNn');
  fqMesswerte.SQL.Add(',MaxWertNb');
  fqMesswerte.SQL.Add(',Einheit');
  fqMesswerte.SQL.Add(',DP');
  fqMesswerte.SQL.Add(',EingetragenB');
  fqMesswerte.SQL.Add(',Altern_Methode');

  if fDevMode
  then fqMesswerte.SQL.Add('from messwert_pruef')
  else fqMesswerte.SQL.Add('from LadisMESSWERT.dbo.messwert_pruef');

  fqMesswerte.SQL.Add('WHERE PiNr = :PRMPINr');
  fqMesswerte.SQL.Add('AND ULfd = :PRMULfd');
  fqMesswerte.Parameters.ParamByName('PRMPINr').Direction := TParameterDirection.pdInput;
  fqMesswerte.Parameters.ParamByName('PRMPINr').DataType := ftString;
  fqMesswerte.Parameters.ParamByName('PRMULfd').Direction := TParameterDirection.pdInput;
  fqMesswerte.Parameters.ParamByName('PRMULfd').DataType := ftInteger;
  fqMesswerte.Prepared := true;

  // L�dt einen Pr�fauftrag
  fqPruef := TADOQuery.Create(nil);
  fqPruef.Connection := fConnection;
  fqPruef.Sql.Add('select');
  fqPruef.Sql.Add('PINr');
  fqPruef.Sql.Add(',PiDat');
  fqPruef.Sql.Add(',PiLfd');
  fqPruef.Sql.Add(',ULfd');
  fqPruef.Sql.Add(',PbDat');
  fqPruef.Sql.Add(',PbLfd');
  fqPruef.Sql.Add(',PbKorrNr');
  fqPruef.Sql.Add(',PaNr');
  fqPruef.Sql.Add(',Analyseart');
  fqPruef.Sql.Add(',UnterschriftNr');
  fqPruef.Sql.Add(',Status');
  fqPruef.Sql.Add(',GesamtErgebnis');
  fqPruef.Sql.Add(',Akkreditiert');
  fqPruef.Sql.Add(',Unterauftrag');
  fqPruef.Sql.Add(',UnterauftragWer');
  fqPruef.Sql.Add(',ErfassKz');
  fqPruef.Sql.Add(',KundenAuftrag');
  fqPruef.Sql.Add(',ErgebnisTextNrArr1');
  fqPruef.Sql.Add(',ErgebnisTextNrArr2');
  fqPruef.Sql.Add(',ErgebnisTextNrArr3');
  fqPruef.Sql.Add(',ErgebnisTextNrArr4');
  fqPruef.Sql.Add(',ErgebnisTextNrArr5');
  fqPruef.Sql.Add(',PBNr');
  fqPruef.Sql.Add(',Monat');
  fqPruef.Sql.Add(',Satz_Nr');
  fqPruef.Sql.Add('from Pruef');
  fqPruef.Sql.Add('where');
  fqPruef.Sql.Add('PiNr = :PiNr');
  fqPruef.Sql.Add('and Analyseart = :Analyseart');
  fqPruef.Sql.Add('and ULfd = :ULfd');
  fqPruef.Parameters.ParamByName('PINr').Direction := TParameterDirection.pdInput;
  fqPruef.Parameters.ParamByName('PINr').DataType := ftString;
  fqPruef.Parameters.ParamByName('Analyseart').Direction := TParameterDirection.pdInput;
  fqPruef.Parameters.ParamByName('Analyseart').DataType := ftInteger;
  fqPruef.Parameters.ParamByName('ULfd').Direction := TParameterDirection.pdInput;
  fqPruef.Parameters.ParamByName('ULfd').DataType := ftInteger;
  fqPruef.Prepared := true;

  // L�dt alle Probe-Pr�fauftraege einer Probe
  fqProbePruefauftrag := TADOQuery.Create(nil);
  fqProbePruefauftrag.Connection := fConnection;
  fqProbePruefauftrag.Sql.Add('select');
  fqProbePruefauftrag.Sql.Add(' Rec_ID');
  fqProbePruefauftrag.Sql.Add(',PINr');
  fqProbePruefauftrag.Sql.Add(',P_ULfd');
  fqProbePruefauftrag.Sql.Add(',Art');
  fqProbePruefauftrag.Sql.Add(',PaNr');
  fqProbePruefauftrag.Sql.Add(',PBDat');
  fqProbePruefauftrag.Sql.Add(',PBLfd');
  fqProbePruefauftrag.Sql.Add(',ULfd');
  fqProbePruefauftrag.Sql.Add(',Status');
  fqProbePruefauftrag.Sql.Add(',PruefErgebnis');
  fqProbePruefauftrag.Sql.Add(',Abgesendet');
  fqProbePruefauftrag.Sql.Add(',FibuAusgegeben_');
  fqProbePruefauftrag.Sql.Add(',FuerKunde');
  fqProbePruefauftrag.Sql.Add(',NachuntersuchNr');
  fqProbePruefauftrag.Sql.Add(',WennDannTabNr');
  fqProbePruefauftrag.Sql.Add(',TerminDat');
  fqProbePruefauftrag.Sql.Add(',TerminZeit');
  fqProbePruefauftrag.Sql.Add(',TempSnr');
  fqProbePruefauftrag.Sql.Add(',ABSent');
  fqProbePruefauftrag.Sql.Add(',StatusLabor');
  fqProbePruefauftrag.Sql.Add(',FuerKundeZ1');
  fqProbePruefauftrag.Sql.Add(',FuerKundeZ2');
  fqProbePruefauftrag.Sql.Add(',Genehmigt');
  fqProbePruefauftrag.Sql.Add(',ZusatzPB4KundNr');
  fqProbePruefauftrag.Sql.Add('from probe_pruefauftrag');
  fqProbePruefauftrag.Sql.Add('where PiNr = :PINr');
  fqProbePruefauftrag.Parameters.ParamByName('PINr').Direction := TParameterDirection.pdInput;
  fqProbePruefauftrag.Parameters.ParamByName('PINr').DataType := ftString;
  fqProbePruefauftrag.Prepared := true;

  // Löscht einen ProbenPruefauftrag aus der DB
  fqLoescheProbenPruefauftrag := TAdoQuery.Create(nil);
  fqLoescheProbenPruefauftrag.Connection := fConnection;
  fqLoescheProbenPruefauftrag.SQL.Clear;
  fqLoescheProbenPruefauftrag.Sql.Add('delete from probe_pruefauftrag');
  fqLoescheProbenPruefauftrag.Sql.Add('where Rec_ID = :Rec_ID');
  fqLoescheProbenPruefauftrag.Parameters.ParamByName('Rec_ID').Direction := TParameterDirection.pdInput;
  fqLoescheProbenPruefauftrag.Parameters.ParamByName('Rec_ID').DataType := ftInteger;
  fqLoescheProbenPruefauftrag.Prepared := true;

  // Löscht einen Pruefsatz aus der DB
  fqLoeschePruefsatz := TAdoQuery.Create(nil);
  fqLoeschePruefsatz.Connection := fConnection;
  fqLoeschePruefsatz.SQL.Clear;
  fqLoeschePruefsatz.Sql.Add('delete from pruef');
  fqLoeschePruefsatz.Sql.Add('where PiNr = :PiNr');
  fqLoeschePruefsatz.Sql.Add('and ULfd = :ULfd');
  fqLoeschePruefsatz.Sql.Add('and Analyseart = :Analyseart');
  fqLoeschePruefsatz.Parameters.ParamByName('PiNr').Direction := TParameterDirection.pdInput;
  fqLoeschePruefsatz.Parameters.ParamByName('PiNr').DataType := ftString;
  fqLoeschePruefsatz.Parameters.ParamByName('ULfd').Direction := TParameterDirection.pdInput;
  fqLoeschePruefsatz.Parameters.ParamByName('ULfd').DataType := ftInteger;
  fqLoeschePruefsatz.Parameters.ParamByName('Analyseart').Direction := TParameterDirection.pdInput;
  fqLoeschePruefsatz.Parameters.ParamByName('Analyseart').DataType := ftInteger;
  fqLoeschePruefsatz.Prepared := true;

  // Update eines Probe-Pr�faufrages
  fprcProbePruefauftrag := TADOStoredProc.Create(nil);
  fprcProbePruefauftrag.Connection := fConnection;
  fprcProbePruefauftrag.ProcedureName := 'prcImportLABPruefAuftrag';
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMPULfd',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMArt',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMPANr',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMPBDat',ftDate,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMPBLfd',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMULfd',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMStatus',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMPruefErgebnis',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMAbgesendet',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMFibuAusgegeben_',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMFuerKunde',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMNachuntersuchNr',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMWennDannTabNr',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMTerminDat',ftDate,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMTerminZeit',ftTime,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMTempSnr',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMABSent',ftString,pdInput, 10, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMStatusLabor',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMFuerKundeZ1',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMFuerKundeZ2',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMGenehmigt',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Parameters.CreateParameter('@PRMZusatzPB4KundNr',ftInteger,pdInput, 0, null);
  fprcProbePruefauftrag.Prepared := true;

  // Update einer Probe
  fprcProbe:= TADOStoredProc.Create(nil);
  fprcProbe.Connection := fConnection;
  fprcProbe.ProcedureName := 'prcImportLABProben';
  fprcProbe.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, null);
  fprcProbe.Parameters.CreateParameter('@PRMPIDat',ftDate,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMPILfd',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMKundenNummer0',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMKundenNummer1',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMKundenNummer2',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMKopieNr',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMStrukturKey',ftString,pdInput, 11, null);
  fprcProbe.Parameters.CreateParameter('@PRMAbgeschlossen',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMGesamtergebnis',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMVorlaeufigKz',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMPVDat',ftDate,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMPVLfd',ftInteger,pdInput, 0, null);
  { TODO : Druckstufe in Reserve1 ? }
  fprcProbe.Parameters.CreateParameter('@PRMReserve1',ftInteger,pdInput, 0, null);
  // mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMReserve1',ftInteger,pdInput, 0, PSatz.W WDDruckStufe);
  fprcProbe.Parameters.CreateParameter('@PRMErfassKz',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMProbenEingang',ftDateTime,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMVerfallDat',ftDateTime,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMEingangPer',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMVerpackung',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMAnzahl',ftString,pdInput, 30, null);
  fprcProbe.Parameters.CreateParameter('@PRMTemperatur',ftString,pdInput, 5, null);
  fprcProbe.Parameters.CreateParameter('@PRMSicherung',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMSichtpruefung',ftString,pdInput, 30, null);
  fprcProbe.Parameters.CreateParameter('@PRMInfos',ftString,pdInput, 30, null);
  fprcProbe.Parameters.CreateParameter('@PRMProdukt',ftString,pdInput, 40, null);
  fprcProbe.Parameters.CreateParameter('@PRMCharge1',ftString,pdInput, 75, null);
  fprcProbe.Parameters.CreateParameter('@PRMCharge2',ftString,pdInput, 75, null);
  fprcProbe.Parameters.CreateParameter('@PRMProbenentnahme',ftString,pdInput, 30, null);
  fprcProbe.Parameters.CreateParameter('@PRMTerminDat',ftDate,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMTerminZeit',ftTime,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMIntFirma',ftString,pdInput, 20, null);
  fprcProbe.Parameters.CreateParameter('@PRMIntLandKz',ftString,pdInput, 3, null);
  fprcProbe.Parameters.CreateParameter('@PRMLagerraumKz',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMHerkunftslandKz',ftString,pdInput, 3, null);
  fprcProbe.Parameters.CreateParameter('@PRMIntKopierGrund',ftString,pdInput, 100, null);
  fprcProbe.Parameters.CreateParameter('@PRMPaBemerkung',ftString,pdInput, 160, null);
  fprcProbe.Parameters.CreateParameter('@PRMSiegelnummer',ftString,pdInput, 20, null);
  fprcProbe.Parameters.CreateParameter('@PRMProbenlagerzeit',ftInteger,pdInput, 0, null);
  fprcProbe.Parameters.CreateParameter('@PRMHistorie',ftString,pdInput, 500, null);
  fprcProbe.Parameters.CreateParameter('@PRMVersenderLand',ftString,pdInput, 3, null);
  fprcProbe.Prepared := true;

  // Update eines Pr�fsatzes
  fprcPruef := TADOStoredProc.Create(nil);
  fprcPruef.Connection := fConnection;
  fprcPruef.ProcedureName := 'prcImportLABPruef';
  fprcPruef.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, null);
  fprcPruef.Parameters.CreateParameter('@PRMPIDat', ftDate, pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMPILfd',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMULfd',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMPBDat', ftDate, pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMPBLfd',ftInteger,pdInput, 0,null);
  fprcPruef.Parameters.CreateParameter('@PRMPBKorrNr',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMPANr',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMAnalyseart',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMUnterschriftNr',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMStatus',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMGesamtErgebnis',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMAkkreditiert',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMUnterauftrag',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMUnterauftragWer',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMErfassKz',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMKundenAuftrag',ftString,pdInput, 40, null);
  fprcPruef.Parameters.CreateParameter('@PRMErgebnisTextNrArr1',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMErgebnisTextNrArr2',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMErgebnisTextNrArr3',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMErgebnisTextNrArr4',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMErgebnisTextNrArr5',ftInteger,pdInput, 0, null);
  fprcPruef.Parameters.CreateParameter('@PRMPBNr',ftString,pdInput, 12, null);
  fprcPruef.Parameters.CreateParameter('@PRMMonat',ftString,pdInput, 10, null);
  fprcPruef.Parameters.CreateParameter('@PRMSatz_Nr',ftInteger,pdInput, 0, null);
  fprcPruef.Prepared := true;

  // Update eines Messwertes
  fprcMesswert := TADOStoredProc.Create(nil);
  fprcMesswert.ProcedureName  := 'prcImportLABMesswert';
  fprcMesswert.Connection := fConnection;
  fprcMesswert.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, null);
  fprcMesswert.Parameters.CreateParameter('@PRMULfd',ftInteger,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMParaNr',ftInteger,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMPANr',ftInteger,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMEingetragen',ftString,pdInput, 1, null);
  fprcMesswert.Parameters.CreateParameter('@PRMErgebnis',ftString,pdInput, 1, null);
  fprcMesswert.Parameters.CreateParameter('@PRMFixListItem',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMVarListItem',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMWerListItem',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMWert',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMMinWertGruen',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMMaxWertGruen',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMMinWertGelb',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMMaxWertGelb',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMMaxWertNn',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMMaxWertNb',ftFloat,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMEinheit',ftString,pdInput, 45, null);
  fprcMesswert.Parameters.CreateParameter('@PRMDP',ftInteger,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMEingetragenB',ftInteger,pdInput, 0, null);
  fprcMesswert.Parameters.CreateParameter('@PRMAltern_Methode',ftInteger,pdInput, 0, null);
  fprcMesswert.Prepared := true;

  // MS 30.04.2020
  // NU
  fqNU := TAdoQuery.Create(nil);
  fqNU.Connection := fConnection;
  fqNU.SQL.Clear;
  fqNU.Sql.Add('select');
  fqNU.Sql.Add('REC_ID');
  fqNU.Sql.Add(',PINr');
  fqNU.Sql.Add(',NachUntNr');
  fqNU.Sql.Add(',NachAm');
  fqNU.Sql.Add(',TerminDat');
  fqNU.Sql.Add(',TerminZeit');
  fqNU.Sql.Add(',NachWer');
  fqNU.Sql.Add(',NachPer');
  fqNU.Sql.Add('from proben_nachuntersuch');
  fqNU.Sql.Add('where 1=1');
  // PINr
  fqNU.Sql.Add('and PiNr = :PiNr');
  fqNU.Parameters.ParamByName('PiNr').Direction := TParameterDirection.pdInput;
  fqNU.Parameters.ParamByName('PiNr').DataType := ftString;
  fqNU.Prepared := true;

  // MS 30.04.2020
  // WD
  fqWD := TAdoQuery.Create(nil);
  fqWD.Connection := fConnection;
  fqWD.SQL.Clear;
  fqWD.Sql.Add('select');
  fqWD.Sql.Add('REC_ID');
  fqWD.Sql.Add(',PINr');
  fqWD.Sql.Add(',Art');
  fqWD.Sql.Add(',WdWer');
  fqWD.Sql.Add(',WdGrp');
  fqWD.Sql.Add(',WdDat');
  fqWD.Sql.Add(',TerminDat');
  fqWD.Sql.Add(',TerminZeit');
  fqWD.Sql.Add('from proben_wenndann');
  fqWD.Sql.Add('where 1=1');
  // PINr
  fqWD.Sql.Add('and PiNr = :PiNr');
  fqWD.Parameters.ParamByName('PiNr').Direction := TParameterDirection.pdInput;
  fqWD.Parameters.ParamByName('PiNr').DataType := ftString;

  fqWD.Prepared := true;

  fInfo := TStringlistEx.Create;
  fMessageType := aMessageType;
  fMessageWin := aMessageWin;

  if (Trim(aOutOrdner) <> '')
  and DirectoryExists(aOutOrdner)
  then fPbVersandManager := TPbVersandManager.Create(fConnection,aOutOrdner);

  fPruefsatzListeEx := TPruefsatzListe.Create();
  fEvalDataList := TEvalDataList.Create();
  fPbVersandListe := TPbVersandListe.Create();
  fProbeManager := TProbeManager.Create();
  fPA_ProbenAnalyseListe := TProbenAnalysePA_Liste.Create();
  fPA_CmpProbenAnalyseListe := TProbenAnalysePA_Liste.Create();
  fPA_RueckstellListe := TProbenAnalysePA_Liste.Create();
  fPA_DelProbenAnalyseListe := TProbenAnalysePA_Liste.Create();
end;

destructor TEvalDB.Destroy;
begin
  FreeAndNil(fPA_DelProbenAnalyseListe);
  FreeAndNil(fPA_RueckstellListe);
  FreeAndNil(fPA_CmpProbenAnalyseListe);
  FreeAndNil(fPA_ProbenAnalyseListe);
  FreeAndNil(fProbeManager);
  fPerformanceInfoData.Free;
  FreeAndNil(fprcD_Pruef);
  FreeAndNil(fprcD_Probe);
  FreeAndNil(fPbVersandListe);
  FreeAndNil(fPruefsatzListeEx);
  if Assigned(fPbVersandManager)then
    fPbVersandManager.Free;

  fPbVersandDB.Free;
//  ClearListe(fProbenliste);
//  fProbenliste.Free;
  FreeAndNil(fEvalDataList);
  ClearListe(fPruefsatzliste);
  fPruefsatzliste.Free;
  ClearListe(fProbenPruefauftragsListeDB);
  fProbenPruefauftragsListeDB.Free;
  fLock.Free;
  fInfo.Free;
  fqMesswerte.Free;
  fqProbe.Free;
  fqPruef.Free;
  fqProbePruefauftrag.Free;
  fprcMesswert.Free;
  fprcPruef.Free;
end;

procedure TEvalDB.AddProbe(aEvalData: TEvalData);
begin
//  fProbenliste.AddObject(GetPI(aEvalData.Probe.LadisProbe), aEvalData.Probe.Copy);
  EvalDataList.Add(aEvalData.Copy);
end;

procedure TEvalDB.AddProbeZuBearbeitungsListe(aEvalData: TEvalData);
var
  mPI: int64;
begin
  if not Assigned(aEvalData.Probe)
  then exit;

  TryStrToInt64(TProbe.Static_GetPI(aEvalData.Probe.LadisProbe), mPI);

  if(mPI <= 0)
  then exit;

  DoppelteProbenEntfernen(GetPI(aEvalData.Probe.LadisProbe));
  AddProbe(aEvalData);
end;

class procedure TEvalDB.AddPruefsatz(aPruefsatz: PruefType; aPruefsatzListe: TStringList; aAktion: TAktion; const aAnwender: string);
var
  mPruefsatzObj:TLadisPruefSatz;
begin
  mPruefsatzObj := TLadisPruefSatz.Create;
  mPruefsatzObj.LadisPruefsatz := aPruefsatz;
  mPruefsatzObj.Aktion := aAktion;
  mPruefsatzObj.Anwender := aAnwender;
  aPruefsatzListe.AddObject(MakePruefsatzIndex(aPruefsatz),mPruefsatzObj);
end;

class procedure TEvalDB.AddPruefsatzEx(aPruefsatz: TPruefsatz);
var
  mPruefsatzObj:TLadisPruefSatz;
begin
//  mPruefsatzObj := TLadisPruefSatz.Create;
//  mPruefsatzObj.LadisPruefsatz := aPruefsatz;
//  mPruefsatzObj.Aktion := aAktion;
//  mPruefsatzObj.Anwender := aAnwender;
//  aPruefsatzListe.AddObject(MakePruefsatzIndex(aPruefsatz),mPruefsatzObj);
end;

procedure TEvalDB.AddPruefsatzZuBearbeitungsListe(aPruefsatz: PruefType; aAktion: TAktion; const aAnwender: string);
begin
  DoppeltePruefsaetzeEntfernen(MakePruefsatzIndex(aPruefSatz));
  AddPruefsatz(aPruefsatz, fPruefsatzliste, aAktion, aAnwender);
end;

procedure TEvalDB.ClearListe(aPruefsatzListe: TStringList);
var
  I: Integer;
begin
  for I := 0 to aPruefsatzListe.Count-1 do
  begin
    if Assigned(aPruefsatzListe.Objects[i]) then
      aPruefsatzListe.Objects[i].Free;
  end;
  aPruefsatzListe.Clear;
end;

procedure TEvalDB.CopyDbMesswerte(var aPruefsatzDB: PruefType);
var
  i: integer;
begin
  fqMesswerte.First;
  while not fqMesswerte.Eof do
  begin
    i := fqMesswerte.FieldByName('ParaNr').AsInteger;
    aPruefsatzDB.Messwert[i].Wert := fqMesswerte.FieldByName('Wert').AsFloat;
    aPruefsatzDB.Messwert[i].Eingetragen := fqMesswerte.FieldByName('Eingetragen').AsInteger;
    aPruefsatzDB.Messwert[i].Ergebnis := fqMesswerte.FieldByName('Ergebnis').AsInteger;
    aPruefsatzDB.Messwert[i].FixListItem := fqMesswerte.FieldByName('FixListItem').AsInteger;
    aPruefsatzDB.Messwert[i].VarListItem := fqMesswerte.FieldByName('VarListItem').AsInteger;
    aPruefsatzDB.Messwert[i].WerListItem := fqMesswerte.FieldByName('WerListItem').AsInteger;
    aPruefsatzDB.Messwert[i].EnAltMeth := fqMesswerte.FieldByName('Altern_Methode').AsInteger;
    aPruefsatzDB.BestGrenzen[i].MinWertGruen := fqMesswerte.FieldByName('MinWertGruen').AsFloat;
    aPruefsatzDB.BestGrenzen[i].MaxWertGruen := fqMesswerte.FieldByName('MaxWertGruen').AsFloat;
    aPruefsatzDB.BestGrenzen[i].MinWertGelb := fqMesswerte.FieldByName('MinWertGelb').AsFloat;
    aPruefsatzDB.BestGrenzen[i].MaxWertGelb := fqMesswerte.FieldByName('MaxWertGelb').AsFloat;
    aPruefsatzDB.BestGrenzen[i].MaxWertNn := fqMesswerte.FieldByName('MaxWertNn').AsFloat;
    aPruefsatzDB.BestGrenzen[i].MaxWertNb := fqMesswerte.FieldByName('MaxWertNb').AsFloat;
    aPruefsatzDB.BestGrenzen[i].dp := fqMesswerte.FieldByName('DP').AsInteger;
    aPruefsatzDB.BestGrenzen[i].Eingetragen := fqMesswerte.FieldByName('EingetragenB').AsInteger;

    SetStr(fqMesswerte.FieldByName('Einheit').AsString,
           aPruefsatzDB.BestGrenzen[i].Einheit,
           Sizeof(aPruefsatzDB.BestGrenzen[i].Einheit));

    fqMesswerte.Next;
  end; // while not fqMesswerte.Eof do
end;

procedure TEvalDB.CopyDbProben(var aProbe: ProbenType);
begin
  aProbe.PIDat := TConvertDatum.Static_DbDateStrToInt(fqProbe.FieldByName('PiDat').AsString);
  aProbe.PILfd := fqProbe.FieldByName('PiLfd').AsInteger;
  aProbe.KundenNummer0 := fqProbe.FieldByName('KundenNummer0').AsInteger;
  aProbe.KundenNummer1 := fqProbe.FieldByName('KundenNummer1').AsInteger;
  aProbe.KundenNummer2 := fqProbe.FieldByName('KundenNummer2').AsInteger;
  aProbe.KopieNr := fqProbe.FieldByName('KopieNr').AsInteger;
  aProbe.Abgeschlossen := fqProbe.FieldByName('Abgeschlossen').AsInteger;
  aProbe.Gesamtergebnis := fqProbe.FieldByName('Gesamtergebnis').AsInteger;
  aProbe.VorlaeufigKz := fqProbe.FieldByName('VorlaeufigKz').AsInteger;
  aProbe.PVDat := TConvertDatum.Static_DbDateStrToInt(fqProbe.FieldByName('PVDat').AsString);
  aProbe.PVLfd := fqProbe.FieldByName('PVLfd').AsInteger;
  aProbe.ErfassKz := fqProbe.FieldByName('ErfassKz').AsInteger;
  aProbe.ProbenEingang := TConvertDatum.Static_DbDateStrToInt(fqProbe.FieldByName('ProbenEingang').AsString);
  aProbe.VerfallDat := TConvertDatum.Static_DbDateStrToInt(fqProbe.FieldByName('VerfallDat').AsString);
  aProbe.EingangPer := fqProbe.FieldByName('EingangPer').AsInteger;
  aProbe.Verpackung := fqProbe.FieldByName('Verpackung').AsInteger;
  aProbe.Sicherung := fqProbe.FieldByName('Sicherung').AsInteger;
  aProbe.TerminDat := TConvertDatum.Static_DbDateStrToInt(fqProbe.FieldByName('TerminDat').AsString);
  aProbe.TerminZeit := TConvertDatum.Static_DbTimeStrToInt(fqProbe.FieldByName('TerminZeit').AsString);
  aProbe.LagerraumKz := fqProbe.FieldByName('LagerraumKz').AsInteger;
  aProbe.ProbLagerZeit := fqProbe.FieldByName('Probenlagerzeit').AsInteger;

  SetStr(fqProbe.FieldByName('StrukturKey').AsString,
         aProbe.StrukturKey,
         SizeOf(aProbe.StrukturKey));

  SetStr(fqProbe.FieldByName('Anzahl').AsString,
         aProbe.Anzahl,
         SizeOf(aProbe.Anzahl));

  SetStr(fqProbe.FieldByName('Temperatur').AsString,
         aProbe.Temperatur,
         SizeOf(aProbe.Temperatur));

  SetStr(fqProbe.FieldByName('Sichtpruefung').AsString,
         aProbe.Sichtpruefung,
         SizeOf(aProbe.Sichtpruefung));

  SetStr(fqProbe.FieldByName('Infos').AsString,
         aProbe.Infos,
         SizeOf(aProbe.Infos));

  SetStr(fqProbe.FieldByName('Produkt').AsString,
         aProbe.Produkt,
         SizeOf(aProbe.Produkt));

  SetStr(fqProbe.FieldByName('Charge1').AsString,
         aProbe.Charge1,
         SizeOf(aProbe.Charge1));

  SetStr(fqProbe.FieldByName('Charge2').AsString,
         aProbe.Charge2,
         SizeOf(aProbe.Charge2));

  SetStr(fqProbe.FieldByName('IntFirma').AsString,
         aProbe.IntFirma,
         SizeOf(aProbe.IntFirma));

  SetStr(fqProbe.FieldByName('PaBemerkung').AsString,
         aProbe.PaBemerkung,
         SizeOf(aProbe.PaBemerkung));

  SetStr(fqProbe.FieldByName('IntLandKz').AsString,
         aProbe.IntLandKz,
         SizeOf(aProbe.IntLandKz));

  SetStr(fqProbe.FieldByName('HerkunftslandKz').AsString,
         aProbe.HerkunftslandKz,
         SizeOf(aProbe.HerkunftslandKz));

  SetStr(fqProbe.FieldByName('IntKopierGrund').AsString,
         aProbe.IntKopierGrund,
         SizeOf(aProbe.IntKopierGrund));

  SetStr(fqProbe.FieldByName('Siegelnummer').AsString,
         aProbe.Siegelnummer,
         SizeOf(aProbe.Siegelnummer));

  SetStr(fqProbe.FieldByName('Historie').AsString,
         aProbe.Historie,
         SizeOf(aProbe.Historie));

  SetStr(fqProbe.FieldByName('VersenderLand').AsString,
         aProbe.VersenderLandKz,
         SizeOf(aProbe.VersenderLandKz));
end;

procedure TEvalDB.CopyDbPruefsatz(var aPruefsatzDB: PruefType);
begin
  aPruefsatzDB.PiDat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PiDat').AsString);
  aPruefsatzDB.ULfd := fqPruef.FieldByName('ULfd').AsInteger;
  aPruefsatzDB.PbDat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PbDat').AsString);
  aPruefsatzDB.PbLfd := fqPruef.FieldByName('PbLfd').AsInteger;
  aPruefsatzDB.PbKorrNr := fqPruef.FieldByName('PbKorrNr').AsInteger;
  aPruefsatzDB.PaNr := fqPruef.FieldByName('PaNr').AsInteger;
  aPruefsatzDB.Analyseart := fqPruef.FieldByName('Analyseart').AsInteger;
  aPruefsatzDB.UnterschriftNr := fqPruef.FieldByName('UnterschriftNr').AsInteger;
  aPruefsatzDB.Status := fqPruef.FieldByName('Status').AsInteger;
  aPruefsatzDB.GesamtErgebnis := fqPruef.FieldByName('GesamtErgebnis').AsInteger;
  aPruefsatzDB.Akkreditiert := fqPruef.FieldByName('Akkreditiert').AsInteger;
  aPruefsatzDB.Unterauftrag := fqPruef.FieldByName('Unterauftrag').AsInteger;
  aPruefsatzDB.UnterauftragWer := fqPruef.FieldByName('UnterauftragWer').AsInteger;
  aPruefsatzDB.ErfassKz := fqPruef.FieldByName('ErfassKz').AsInteger;
  aPruefsatzDB.ErgebnisTextNrArr[1] := fqPruef.FieldByName('ErgebnisTextNrArr1').AsInteger;
  aPruefsatzDB.ErgebnisTextNrArr[2] := fqPruef.FieldByName('ErgebnisTextNrArr2').AsInteger;
  aPruefsatzDB.ErgebnisTextNrArr[3] := fqPruef.FieldByName('ErgebnisTextNrArr3').AsInteger;
  aPruefsatzDB.ErgebnisTextNrArr[4] := fqPruef.FieldByName('ErgebnisTextNrArr4').AsInteger;
  aPruefsatzDB.ErgebnisTextNrArr[5] := fqPruef.FieldByName('ErgebnisTextNrArr5').AsInteger;

  SetStr(fqPruef.FieldByName('KundenAuftrag').AsString,
         aPruefsatzDB.KundenAuftrag,
         SizeOf(aPruefsatzDB.KundenAuftrag));
end;

procedure TEvalDB.CopyProbenPruefauftraege(var aProbe: ProbenType);
var
  mIndex : integer;
begin
  fqProbePruefauftrag.First;
  while not fqProbePruefauftrag.Eof do
  begin
    mIndex := fqProbePruefauftrag.FieldByName('P_Ulfd').AsInteger;
    if ((mIndex < 1)or(mIndex > Length(aProbe.PruefAuftrag))) then
    begin
      fInfo.Add('Fehler in "TEvalDB.CopyProbenPruefauftraege"');

      fInfo.Add(Format('PI: "%s" probe_pruefauftrag -> REC_ID(%d): Feld "P_Ulfd" ist ausserhalb des zulässigen Bereiches!',
                [GetPI(aProbe),fqProbePruefauftrag.FieldByName('REC_ID').AsInteger,mIndex]));

      raise EEvalDB.Create(fInfo.Text);
    end;
    aProbe.PruefAuftrag[mIndex].ULfd := mIndex;
    aProbe.PruefAuftrag[mIndex].Art := fqProbePruefauftrag.FieldByName('Art').AsInteger;
    aProbe.PruefAuftrag[mIndex].PaNr := fqProbePruefauftrag.FieldByName('PaNr').AsInteger;
    aProbe.PruefAuftrag[mIndex].PBLfd := fqProbePruefauftrag.FieldByName('PBlfd').AsInteger;
    aProbe.PruefAuftrag[mIndex].PBDat := TConvertDatum.Static_DbDateStrToInt(fqProbePruefauftrag.FieldByName('PBDat').AsString);
    aProbe.PruefAuftrag[mIndex].Status := fqProbePruefauftrag.FieldByName('Status').AsInteger;
    aProbe.PruefAuftrag[mIndex].PruefErgebnis := fqProbePruefauftrag.FieldByName('PruefErgebnis').AsInteger;
    aProbe.PruefAuftrag[mIndex].Abgesendet := fqProbePruefauftrag.FieldByName('Abgesendet').AsInteger;
    aProbe.PruefAuftrag[mIndex].FibuAusgegeben_ := fqProbePruefauftrag.FieldByName('FibuAusgegeben_').AsInteger;
    aProbe.PruefAuftrag[mIndex].FuerKunde := fqProbePruefauftrag.FieldByName('FuerKunde').AsInteger;
    aProbe.PruefAuftrag[mIndex].NachuntersuchNr := fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger;
    aProbe.PruefAuftrag[mIndex].WennDannTabNr := fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger;
    aProbe.PruefAuftrag[mIndex].TerminDat := TConvertDatum.Static_DbDateStrToInt(fqProbePruefauftrag.FieldByName('TerminDat').AsString);
    aProbe.PruefAuftrag[mIndex].TerminZeit := TConvertDatum.Static_DbTimeStrToInt(fqProbePruefauftrag.FieldByName('TerminZeit').AsString);
    aProbe.PruefAuftrag[mIndex].TempSnr := fqProbePruefauftrag.FieldByName('TempSnr').AsInteger;
    aProbe.PruefAuftrag[mIndex].ABSent := fqProbePruefauftrag.FieldByName('ABSent').AsInteger;
    aProbe.PruefAuftrag[mIndex].StatusLabor := fqProbePruefauftrag.FieldByName('StatusLabor').AsInteger;
    aProbe.PruefAuftrag[mIndex].Genehmigt := fqProbePruefauftrag.FieldByName('Genehmigt').AsInteger;
    aProbe.PruefAuftrag[mIndex].ZusatzPB4KundNr := fqProbePruefauftrag.FieldByName('ZusatzPB4KundNr').AsInteger;
    fqProbePruefauftrag.Next;
  end; // while not fqProbePruefauftrag.Eof do
end;

{{
Stand 31.05.2023
In der Stored-Procedure sind folgende Befehle gelistet.
delete from Proben where PiNr = @PI;
delete from Probe_Pruefauftrag where PiNr = @PI;
delete from Pruef where PiNr = @PI;
delete from PruefEx where Pi = @PI;
delete from NMR_Messung_V where PI = @PI;
delete from PbVersand_V where PI = @PI;
exec I_DeletedPerformanceInfo @PI, null, null, @LoeschWer ;
delete from PerformanceInfo_V where PI = @PI;
delete from proben_extrafields where PiNr = @PI;
delete from proben_nachuntersuch where PiNr = @PI;
delete from proben_wenndann where PiNr = @PI;
delete from WirkstoffProbenAnalyse_V where Pi = @PI;
delete from wpbverlauf where PiNr = @PI;
delete from wpruef_inout where PiNr = @PI;
delete from ZusatzText_V where Pi = @PI;
delete from ImpMesswertInfo_V where Pi = @PI;
delete from Heristo_V where Pi = @PI;
delete from MesswertEx_V where Pi = @PI;
}
procedure TEvalDB.DelProbe(const aPiNr, aLoeschWer: string);
begin
  try
    fprcD_Probe.Parameters.ParamByName('@PI').Value := aPiNr;
    fprcD_Probe.Parameters.ParamByName('@LoeschWer').Value := aLoeschWer;
    fprcD_Probe.ExecProc;
  except
    on E: Exception
    do begin
      fInfo.Add('Fehler in "TEvalDB.DelProbe"');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

procedure TEvalDB.DoBarcode;
begin
  fLock.Acquire;
  try
    if Assigned(BarCode)
    then TKonfigData.StaticSaveBarcode( BarCode.Name,
                                        BarCode.PcName,
                                        BarCode.DruckTyp,
                                        BarCode.ID);
  finally
    if Assigned(BarCode)
    then FreeAndNil(fBarCode);

    fLock.Release;
  end;
end;

procedure TEvalDB.DoErstellZeitpunktPBS;
begin
  TPerformanceInfoData.StaticDruckZeitpunktPBS(ValI(TEvalDB.GetPI(fArbeitPruefSatz)),
                                               fArbeitPruefSatz.Analyseart,
                                               fArbeitPruefSatz.ULfd,
                                               fConnection);
end;

procedure TEvalDB.DoEvalProbe;
begin
end;

procedure TEvalDB.DoEvalPruefSatz;
begin
  EvalEinenDatensatz(ExecutePruefsatz);
end;

procedure TEvalDB.DoLoescheProbenPruefauftrag(aRecID: Integer);
begin
  try
    fqLoescheProbenPruefauftrag.Parameters.ParamByName('Rec_ID').Value := aRecID;
    fqLoescheProbenPruefauftrag.ExecSQL;
  except
    on E: Exception do
    begin
      fInfo.Add('Fehler in "TEvalDB.DoLoescheProbenPruefauftrag"');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

{{
Stand 31.05.2023
In der Stored-Procedure sind folgende Befehle gelistet.
delete from Probe_Pruefauftrag where PiNr = @PI and P_ulfd = @ulfd;
delete from Pruef where PiNr = @PI and ulfd = @ulfd;
delete from PruefEx where Pi = @PI and ulfd = @ulfd;
delete from NMR_Messung_V where PI = @PI and AnalyseNr = @AnalyseNr;
delete from PbVersand_V where PI = @PI and ulfd = @ulfd and AnalyseNr = @AnalyseNr;
exec I_DeletedPerformanceInfo @PI, @AnalyseNr, @ulfd, @LoeschWer;
delete from PerformanceInfo_V where PI = @PI and AnalyseNr = @AnalyseNr and ulfdNr = @ulfd;
delete from proben_nachuntersuch where PiNr = @PI and NachUntNr = @NachUntNr;
delete from proben_wenndann where PiNr = @PI and Art = @AnalyseNr and WdGrp = @WdGrp;
delete from WirkstoffProbenAnalyse_V where Pi = @PI and ulfd = @ulfd and AnalyseNr = @AnalyseNr;
delete from wpbverlauf where PiNr = @PI  and p_ulfd = @ulfd;
delete from ZusatzText_V where Pi = @PI  and ulfd = @ulfd;
delete from ImpMesswertInfo_V where Pi = @PI;
delete from Heristo_V where Pi = @PI and AnalyseNr = @AnalyseNr and lfdNr = @ulfd;
delete from MesswertEx_V where Pi = @PI and ulfd = @ulfd;
}
procedure TEvalDB.DoLoeschePruefsatz(const aPiNr: string; aAnalyseNr, aLfdNr, aWdGrp, aNachUntNr: Integer; const aLoeschWer: string);
begin
  try
    fprcD_Pruef.Parameters.ParamByName('@PI').Value := aPiNr;
    fprcD_Pruef.Parameters.ParamByName('@ULfd').Value := aLfdNr;
    fprcD_Pruef.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    fprcD_Pruef.Parameters.ParamByName('@NachUntNr').Value := aNachUntNr;
    fprcD_Pruef.Parameters.ParamByName('@WdGrp').Value := aWdGrp;
    fprcD_Pruef.Parameters.ParamByName('@LoeschWer').Value := aLoeschWer;
    fprcD_Pruef.ExecProc;
  except
    on E: Exception do
    begin
      fInfo.Add('TEvalDB.DoLoeschePruefsatz');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

function TEvalDB.DoMesswerte(const aPiNr: string; aPruefsatz: PruefType): Boolean;
var
  I: Integer;
begin
  try
    for I := 1 to Length(aPruefsatz.Messwert )do
    begin
      if ((aPruefsatz.Messwert[i].FixListItem > 0) or
          (aPruefsatz.Messwert[i].VarListItem > 0) or
          (aPruefsatz.BestGrenzen[i].Eingetragen = 27) or
          (aPruefsatz.Messwert[i].Eingetragen > 0) or
          (aPruefsatz.Messwert[i].Wert > 0) or
          (Length(Strip(aPruefsatz.BestGrenzen[i].Einheit)) > 0)) then
      begin
        fprcMesswert.Parameters.ParamByName('@PRMPINr').Value := aPiNr;
        fprcMesswert.Parameters.ParamByName('@PRMULfd').Value := aPruefsatz.ULfd;
        fprcMesswert.Parameters.ParamByName('@PRMParaNr').Value := i;
        fprcMesswert.Parameters.ParamByName('@PRMPANr').Value := aPruefsatz.PaNr;
        fprcMesswert.Parameters.ParamByName('@PRMEingetragen').Value := aPruefsatz.Messwert[i].Eingetragen;
        fprcMesswert.Parameters.ParamByName('@PRMErgebnis').Value := aPruefsatz.Messwert[i].Ergebnis;;
        fprcMesswert.Parameters.ParamByName('@PRMFixListItem').Value := aPruefsatz.Messwert[i].FixListItem;
        fprcMesswert.Parameters.ParamByName('@PRMVarListItem').Value := aPruefsatz.Messwert[i].VarListItem;
        fprcMesswert.Parameters.ParamByName('@PRMWerListItem').Value := aPruefsatz.Messwert[i].WerListItem;
        fprcMesswert.Parameters.ParamByName('@PRMWert').Value := aPruefsatz.Messwert[i].Wert;
        fprcMesswert.Parameters.ParamByName('@PRMMinWertGruen').Value := aPruefsatz.BestGrenzen[i].MinWertGruen;
        fprcMesswert.Parameters.ParamByName('@PRMMaxWertGruen').Value := aPruefsatz.BestGrenzen[i].MaxWertGruen;
        fprcMesswert.Parameters.ParamByName('@PRMMinWertGelb').Value := aPruefsatz.BestGrenzen[i].MinWertGelb;
        fprcMesswert.Parameters.ParamByName('@PRMMaxWertGelb').Value :=  aPruefsatz.BestGrenzen[i].MaxWertGelb;
        fprcMesswert.Parameters.ParamByName('@PRMMaxWertNn').Value :=  aPruefsatz.BestGrenzen[i].MaxWertNn;
        fprcMesswert.Parameters.ParamByName('@PRMMaxWertNb').Value :=  aPruefsatz.BestGrenzen[i].MaxWertNb;
        fprcMesswert.Parameters.ParamByName('@PRMEinheit').Value :=  Strip(aPruefsatz.BestGrenzen[i].Einheit);
        fprcMesswert.Parameters.ParamByName('@PRMDP').Value :=  aPruefsatz.BestGrenzen[i].dp;
        fprcMesswert.Parameters.ParamByName('@PRMEingetragenB').Value :=  aPruefsatz.BestGrenzen[i].Eingetragen;
        fprcMesswert.Parameters.ParamByName('@PRMAltern_Methode').Value :=  aPruefsatz.Messwert[i].EnAltMeth;
        fprcMesswert.ExecProc;
      end;// if
    end; //for
    result := true;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add('Fehler in "TEvalDB.DoMesswerte"');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

{{
Prueft, ob NU angelegt werden müssen.
WICHTIG!
Die Routine darf erst aufgerufen werden nachdem die
Proben-Pruefauftraege abgehandelt sind!
}
procedure TEvalDB.DoNachuntersuchung(aProbe: ProbenType);
var
  i : integer;
  mPI : string;
begin
  mPI := GetPI(aProbe);
  try
    // Lade alle Datensätze aus "proben_nachuntersuch" mit der aktuellen PI (mPI)
    LadeNU(mPI);
    // Pruefen, ob es noch Pruefauftraege mit der entsprechenden WD-Nr gibt.
    // Jetzt umgekehrt pruefen, ob NU-Datensaetze in "proben_nachuntersuch" angelegt werden muessen.
    PruefeNeueNU(aProbe);
  except
   on E: Exception do
   begin
     fInfo.Add('Fehler in "TEvalDB.DoNachuntersuchung"');
     fInfo.Add(E.Message);
     raise EEvalDB.Create(fInfo.Text);  ;
   end;
  end;
end;

procedure TEvalDB.DoPerformanceInfoGeloeschte(aEvalData: TEvalData);
var
  I: Integer;
  mPruefSatzPtr: TPruefSatz;
begin
  for I := 0 to aEvalData.LoeschPruefsatzListe.Count-1
  do begin
    try
      mPruefSatzPtr := aEvalData.LoeschPruefsatzListe[i];
      fPerformanceInfoData.InsertIntoDeletedPerformanceInfo(mPruefSatzPtr.GetPI,
                                                            mPruefSatzPtr.LadisPruefsatz.Analyseart,
                                                            mPruefSatzPtr.LadisPruefsatz.Ulfd,
                                                            fBenutzer);
    except
      on E : Exception
      do Trace('TEvalDB.DoPerformanceInfoGeloeschte' + CRLF + E.Message);
    end;
  end;//for
end;

procedure TEvalDB.DoppelteProbenEntfernen(const aSuchPI: string);
var
  i : integer;
  mFindList: TEvalDataList;
begin
  mFindList := TEvalDataList.Create;
  try
    if EvalDataList.FindPI(aSuchPI, mFindList)
    then begin
      for I := 0 to mFindList.Count - 1
      do EvalDataList.Remove(mFindList[i]);
    end;
  finally
    mFindList.Free;
  end;
end;

procedure TEvalDB.DoppeltePruefsaetzeEntfernen(const aSuchPara: string);
var
  i : integer;
begin
  repeat
    i := fPruefsatzliste.IndexOf(aSuchPara);
    if i = -1 then
      break;
    fPruefsatzliste.Delete(i);
  until false;
end;

function TEvalDB.DoProbe(aProbe: ProbenType): Boolean;
var
  wlPidat, wlPvdat, wlEingang, wlVerfall, wlTermin : astring;
  strStrukturKey, strAnzahl, strTemperatur, strSichtpruefung: astring;
  strInfos, strProdukt, strCharge1, strCharge2: astring;
  strIntFirma, strIntLandKz, strHerkunftslandKz : astring;
  strIntKopierGrund, strSiegelnummer, strHistorie : astring;
  strPaBemerkung, strProbenentnahme, strVersenderLandKz : astring;
  keepSending : bool;
  i : integer;
begin
  try
    wlPidat := DatumStri(aProbe.PIDat);
    wlPvdat := DatumStri(aProbe.PVDat);
    wlEingang := DatumStri(aProbe.ProbenEingang);
    wlVerfall := DatumStri(aProbe.VerfallDat);
    wlTermin := DatumStri(aProbe.TerminDat);
    strStrukturKey := DecodeStruktur(aProbe.StrukturKey, False);
    strAnzahl := Strip(aProbe.Anzahl);
    strTemperatur := Strip(aProbe.Temperatur);
    strSichtpruefung := Strip(aProbe.Sichtpruefung);
    SetString(strInfos, PAnsiChar(@aProbe.Infos), 200);
    strInfos := strip(strInfos);
    strProdukt := Strip(aProbe.Produkt);
    strCharge1 := Strip(aProbe.Charge1);
    strCharge2 := Strip(aProbe.Charge2);
    strProbenentnahme := Strip(aProbe.Probenentnahme);
    strIntFirma := Strip(aProbe.IntFirma);
    strIntLandKz := Strip(aProbe.IntLandKz);
    strHerkunftslandKz := Strip(aProbe.HerkunftslandKz);
    strIntKopierGrund := Strip(aProbe.IntKopierGrund);
    SetString(strPaBemerkung, PAnsiChar(@aProbe.PaBemerkung), 160);
    strSiegelnummer := Strip(aProbe.Siegelnummer);
    SetString(strHistorie, PAnsiChar(@aProbe.Historie), 499);
    strVersenderLandKz := Strip(aProbe.VersenderLandKz);

    fprcProbe.Parameters.ParamByName('@PRMPINr').value := GetPI(aProbe);
    fprcProbe.Parameters.ParamByName('@PRMPIDat').value := Copy(wlPidat,7,4)+'/'+Copy(wlPidat,4,2)+'/'+Copy(wlPidat,1,2);
    fprcProbe.Parameters.ParamByName('@PRMPILfd').value := aProbe.PILfd;
    fprcProbe.Parameters.ParamByName('@PRMKundenNummer0').value := aProbe.KundenNummer0;
    fprcProbe.Parameters.ParamByName('@PRMKundenNummer1').value := aProbe.KundenNummer1;
    fprcProbe.Parameters.ParamByName('@PRMKundenNummer2').value := aProbe.KundenNummer2;
    fprcProbe.Parameters.ParamByName('@PRMKopieNr').value := aProbe.KopieNr;
    fprcProbe.Parameters.ParamByName('@PRMStrukturKey').value := strStrukturKey;
    fprcProbe.Parameters.ParamByName('@PRMAbgeschlossen').value := aProbe.Abgeschlossen;
    fprcProbe.Parameters.ParamByName('@PRMGesamtergebnis').value := aProbe.Gesamtergebnis;
    fprcProbe.Parameters.ParamByName('@PRMVorlaeufigKz').value := aProbe.VorlaeufigKz;

    if (Copy(wlPvdat,7,4)<>'0000')  then
      fprcProbe.Parameters.ParamByName('@PRMPVDat').value := Copy(wlPvdat,7,4)+'/'+Copy(wlPvdat,4,2)+'/'+Copy(wlPvdat,1,2)
    else
      fprcProbe.Parameters.ParamByName('@PRMPVDat').value  := null;

    fprcProbe.Parameters.ParamByName('@PRMPVLfd').value := aProbe.PVLfd;
    fprcProbe.Parameters.ParamByName('@PRMReserve1').value := aProbe.WDDruckStufe;
    fprcProbe.Parameters.ParamByName('@PRMErfassKz').value := aProbe.ErfassKz;
    fprcProbe.Parameters.ParamByName('@PRMProbenEingang').value := Copy(wlEingang,7,4)+'/'+Copy(wlEingang,4,2)+'/'+Copy(wlEingang,1,2);

    if (Copy(wlVerfall,7,4)<>'0000')  then
      fprcProbe.Parameters.ParamByName('@PRMVerfallDat').value := Copy(wlVerfall,7,4)+'/'+Copy(wlVerfall,4,2)+'/'+Copy(wlVerfall,1,2)
    else
      fprcProbe.Parameters.ParamByName('@PRMVerfallDat').value := null;

    fprcProbe.Parameters.ParamByName('@PRMEingangPer').value := aProbe.EingangPer;
    fprcProbe.Parameters.ParamByName('@PRMVerpackung').value := aProbe.Verpackung;
    fprcProbe.Parameters.ParamByName('@PRMAnzahl').value := strAnzahl;
    fprcProbe.Parameters.ParamByName('@PRMTemperatur').value := strTemperatur;
    fprcProbe.Parameters.ParamByName('@PRMSicherung').value := aProbe.Sicherung;
    fprcProbe.Parameters.ParamByName('@PRMSichtpruefung').value := strSichtpruefung;
    fprcProbe.Parameters.ParamByName('@PRMInfos').value := strInfos;
    fprcProbe.Parameters.ParamByName('@PRMProdukt').value := strProdukt;
    fprcProbe.Parameters.ParamByName('@PRMCharge1').value := strCharge1;
    fprcProbe.Parameters.ParamByName('@PRMCharge2').value := strCharge2;
    fprcProbe.Parameters.ParamByName('@PRMProbenentnahme').value := strProbenentnahme;
    if (Copy(wlTermin,7,4)<>'0000')  then
      fprcProbe.Parameters.ParamByName('@PRMTerminDat').value := Copy(wlTermin,7,4)+'/'+Copy(wlTermin,4,2)+'/'+Copy(wlTermin,1,2)
    else
      fprcProbe.Parameters.ParamByName('@PRMTerminDat').value := null;
    fprcProbe.Parameters.ParamByName('@PRMTerminZeit').value := aProbe.TerminZeit;
    fprcProbe.Parameters.ParamByName('@PRMIntFirma').value := strIntFirma;
    fprcProbe.Parameters.ParamByName('@PRMIntLandKz').value := strIntLandKz;
    fprcProbe.Parameters.ParamByName('@PRMLagerraumKz').value := aProbe.LagerraumKz;
    fprcProbe.Parameters.ParamByName('@PRMHerkunftslandKz').value := strHerkunftslandKz;
    fprcProbe.Parameters.ParamByName('@PRMIntKopierGrund').value := strIntKopierGrund;
    fprcProbe.Parameters.ParamByName('@PRMPaBemerkung').value := strPaBemerkung;
    fprcProbe.Parameters.ParamByName('@PRMSiegelnummer').value := strSiegelnummer;
    fprcProbe.Parameters.ParamByName('@PRMProbenlagerzeit').value := aProbe.ProbLagerZeit;
    fprcProbe.Parameters.ParamByName('@PRMHistorie').value := strHistorie;
    fprcProbe.Parameters.ParamByName('@PRMVersenderLand').value := strVersenderLandKz;

    fprcProbe.ExecProc;
    result := true;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add('TEvalDB.DoProbe') ;
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

procedure TEvalDB.DoProbenAnalysenPA;
var
  mPA_ProbenanalyseListe,
  mPA_DelProbenanalysenListe: TProbenAnalysePA_Liste;
begin
{ TODO : DoProbenAnalysenPA
  Funktioniert noch nicht
}
//exit;

  mPA_ProbenanalyseListe:= TProbenAnalysePA_Liste.Create;
  mPA_DelProbenanalysenListe:= TProbenAnalysePA_Liste.Create;
  try
    fLock.Acquire;
    try
      mPA_ProbenAnalyseListe.AddRange(fPA_ProbenanalyseListe.toArray);
      mPA_ProbenAnalyseListe.AddRange(fPA_RueckstellListe.toArray);
      mPA_DelProbenanalysenListe.AddRange(fPA_DelProbenAnalyseListe.toArray);
      fPA_RueckstellListe.Clear;
      fPA_ProbenAnalyseListe.Clear;
      fPA_DelProbenanalyseListe.Clear;
    finally
      fLock.Release;
    end;

    ProbeManager.DoProbenAnalysenPA(mPA_ProbenAnalyseListe,
                                    mPA_DelProbenanalysenListe,
                                    // fPA_RueckstellListe wird in der Routine evtl. neu gefüllt
                                    fPA_RueckstellListe,
                                    fBenutzernr);
{ TODO : SendMessage(fArbeitsEvalData.MessageWinPA, }
//    SendMessage(fArbeitsEvalData.MessageWinPA,
//                cPA_ProbenAnalysen,
//                Integer(mPA_ProbenAnalyseListe),
//                0);
  finally
    mPA_DelProbenanalysenListe.Clear;
    mPA_ProbenanalyseListe.Free;
  end;
end;

procedure TEvalDB.DoProbenPruefauftragGeloeschte(aEvalData: TEvalData);
var
  I: Integer;
begin
  for I := 1 to Length(aEvalData.Probe.LadisProbe.Pruefauftrag)
  do begin
    try
      // Wenn es keine Analyse-Nummer gibt, ist die Probenzeile ungültig.
      if(aEvalData.Probe.LadisProbe.Pruefauftrag[i].Art <= 0)
      // Wenn es einen entsprechenden Eintrag in der Query gibt, wird gelöscht.
      and fqProbePruefauftrag.Locate('PINr;P_Ulfd',
                                     VarArrayOf([aEvalData.Probe.GetPI,i]),
                                     [])
      then begin
        fPerformanceInfoData.InsertIntoDeletedPerformanceInfo(aEvalData.Probe.GetPI,
                                                              fqProbePruefauftrag.FieldByName('Art').AsInteger,
                                                              fqProbePruefauftrag.FieldByName('P_ULfd').AsInteger,
                                                              fBenutzer);

        DoLoeschePruefsatz(aEvalData.Probe.GetPI,
                           fqProbePruefauftrag.FieldByName('Art').AsInteger,
                           fqProbePruefauftrag.FieldByName('P_ULfd').AsInteger,
                           fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger,
                           fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger,
                           fBenutzer);
      end;//if
    except
      on E : Exception
      do Trace('TEvalDB.DoProbenPruefauftragGeloeschte' + CRLF + E.Message);
    end;
  end;//for
end;

function TEvalDB.DoProbePruefauftrag(aProbe: ProbenType): Boolean;
var
  wlPidat, wlPvdat, wlEingang, wlVerfall, wlTermin : astring;
  strStrukturKey, strAnzahl, strTemperatur, strSichtpruefung: astring;
  strInfos, strProdukt, strCharge1, strCharge2: astring;
  strIntFirma, strIntLandKz, strHerkunftslandKz : astring;
  strIntKopierGrund, strSiegelnummer, strHistorie : astring;
  strPaBemerkung, strProbenentnahme, strVersenderLandKz : astring;
  keepSending : bool;
  i : integer;
begin
  wlPidat := DatumStri(aProbe.PIDat);
  wlPvdat := DatumStri(aProbe.PVDat);
  wlEingang := DatumStri(aProbe.ProbenEingang);
  wlVerfall := DatumStri(aProbe.VerfallDat);
  wlTermin := DatumStri(aProbe.TerminDat);
  strStrukturKey := DecodeStruktur(aProbe.StrukturKey, False);
  strAnzahl := Strip(aProbe.Anzahl);
  strTemperatur := Strip(aProbe.Temperatur);
  strSichtpruefung := Strip(aProbe.Sichtpruefung);
  SetString(strInfos, PAnsiChar(@aProbe.Infos), 200);
  strInfos := strip(strInfos);
  strProdukt := Strip(aProbe.Produkt);
  strCharge1 := Strip(aProbe.Charge1);
  strCharge2 := Strip(aProbe.Charge2);
  strProbenentnahme := Strip(aProbe.Probenentnahme);
  strIntFirma := Strip(aProbe.IntFirma);
  strIntLandKz := Strip(aProbe.IntLandKz);
  strHerkunftslandKz := Strip(aProbe.HerkunftslandKz);
  strIntKopierGrund := Strip(aProbe.IntKopierGrund);
  SetString(strPaBemerkung, PAnsiChar(@aProbe.PaBemerkung), 160);
  strSiegelnummer := Strip(aProbe.Siegelnummer);
  SetString(strHistorie, PAnsiChar(@aProbe.Historie), 499);
  strVersenderLandKz := Strip(aProbe.VersenderLandKz);

  for i := 1 to Length(aProbe.PruefAuftrag) do
  begin
    if(aProbe.PruefAuftrag[i].Art <= 0)then
      continue;

    fprcProbePruefauftrag.Parameters.ParamByName('@PRMPINr').Value := GetPI(aProbe);
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMPULfd').Value := i;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMArt').Value := aProbe.Pruefauftrag[i].Art;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMPANr').Value := aProbe.Pruefauftrag[i].PaNr;

    wlPvdat := DatumStri(aProbe.Pruefauftrag[i].PBDat);
    if (Copy(wlPvdat,7,4)<>'0000') then
      fprcProbePruefauftrag.Parameters.ParamByName('@PRMPBDat').Value := Copy(wlPvdat,7,4)+'/'+Copy(wlPvdat,4,2)+'/'+Copy(wlPvdat,1,2)
    else
      fprcProbePruefauftrag.Parameters.ParamByName('@PRMPBDat').Value := null;

    fprcProbePruefauftrag.Parameters.ParamByName('@PRMPBLfd').Value := aProbe.Pruefauftrag[i].PBLfd;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMULfd').Value := aProbe.Pruefauftrag[i].ULfd;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMStatus').Value := aProbe.Pruefauftrag[i].Status;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMPruefErgebnis').Value := aProbe.Pruefauftrag[i].PruefErgebnis;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMAbgesendet').Value := aProbe.Pruefauftrag[i].Abgesendet;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMFibuAusgegeben_').Value := aProbe.Pruefauftrag[i].FibuAusgegeben_;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMFuerKunde').Value := aProbe.Pruefauftrag[i].FuerKunde;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMNachuntersuchNr').Value := aProbe.Pruefauftrag[i].NachuntersuchNr;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMWennDannTabNr').Value := aProbe.Pruefauftrag[i].WennDannTabNr;

    wlTermin := DatumStri(aProbe.Pruefauftrag[i].TerminDat);
    if (Copy(wlTermin,7,4)<>'0000') then
      fprcProbePruefauftrag.Parameters.ParamByName('@PRMTerminDat').Value := Copy(wlTermin,7,4)+'/'+Copy(wlTermin,4,2)+'/'+Copy(wlTermin,1,2)
    else
      fprcProbePruefauftrag.Parameters.ParamByName('@PRMTerminDat').Value := null;

    fprcProbePruefauftrag.Parameters.ParamByName('@PRMTerminZeit').Value := aProbe.Pruefauftrag[i].TerminZeit;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMTempSnr').Value := aProbe.Pruefauftrag[i].TempSnr;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMABSent').Value := aProbe.Pruefauftrag[i].ABSent;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMStatusLabor').Value := aProbe.Pruefauftrag[i].StatusLabor;
    { TODO : @PRMFuerKundeZ1 }
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMFuerKundeZ1').Value := 0;
    { TODO : @PRMFuerKundeZ2 }
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMFuerKundeZ2').Value := 0;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMGenehmigt').Value := aProbe.Pruefauftrag[i].Genehmigt;
    fprcProbePruefauftrag.Parameters.ParamByName('@PRMZusatzPB4KundNr').Value := aProbe.Pruefauftrag[i].ZusatzPB4KundNr;

    try
      fprcProbePruefauftrag.ExecProc;
      result := true;
    except
      on E : Exception do
      begin
        result := false;
        fInfo.Add('Fehler in "TEvalDB.DoProbePruefauftrag"');
        fInfo.Add(E.Message);
        raise EEvalDB.Create(fInfo.Text);
      end;
    end;
  end; //for
end;

procedure TEvalDB.DoPruefGeloeschte(aLoeschListe: TPruefsatzListe);
var
  I: Integer;
  mPruefSatzPtr: TPruefSatz;
begin
  for I := 0 to aLoeschListe.Count-1
  do begin
    try
      mPruefSatzPtr := aLoeschListe[i];
      DoLoeschePruefsatz(mPruefSatzPtr.GetPI,
                         mPruefSatzPtr.LadisPruefsatz.Analyseart,
                         mPruefSatzPtr.LadisPruefsatz.Ulfd,
                         mPruefSatzPtr.WennDannNr,
                         mPruefSatzPtr.NachuntersuchNr,
                         fBenutzer);
    except
      on E : Exception
      do Trace('TEvalDB.DoPruefGeloeschte' + CRLF + E.Message);
    end;
  end;//for
  aLoeschListe.Clear;
end;

function TEvalDB.DoPruefsatz(aPruefsatz: PruefType): Boolean;
var
  strPINr, wlPidat, wlPBdat : astring;
  strKundenAuftrag, strPBNr, strMonat : astring;
  strEinheit : astring;
  Anzahlwerte, snpi : integer;
begin
  strPINr := GetPiKey(aPruefsatz.PiDat,aPruefsatz.PiLfd);
  wlPidat := DatumStri(aPruefsatz.PIDat);
  wlPBdat := DatumStri(aPruefsatz.PBDat);
  strKundenAuftrag := Strip(aPruefsatz.KundenAuftrag);
  strPBNr := 'PB0000000000';
  strMonat := '0/0000';
  fprcPruef.Parameters.ParamByName('@PRMPINr').Value := strPINr;
  fprcPruef.Parameters.ParamByName('@PRMPIDat').Value := Copy(wlPidat,7,4)+'/'+Copy(wlPidat,4,2)+'/'+Copy(wlPidat,1,2);
  fprcPruef.Parameters.ParamByName('@PRMPILfd').Value := aPruefsatz.PILfd;
  fprcPruef.Parameters.ParamByName('@PRMULfd').Value := aPruefsatz.ULfd;

  if (Copy(wlPBdat,7,4)<>'0000') then
  begin
    fprcPruef.Parameters.ParamByName('@PRMPBDat').Value := Copy(wlPBdat,7,4)+'/'+Copy(wlPBdat,4,2)+'/'+Copy(wlPBdat,1,2);
    fprcPruef.Parameters.ParamByName('@PRMPBLfd').Value := aPruefsatz.PBLfd;
    strPBNr := 'PB'+GetPiKey(aPruefsatz.PBDat,aPruefsatz.PBLfd);
  end
  else
  begin
    fprcPruef.Parameters.ParamByName('@PRMPBDat').Value := null;
    fprcPruef.Parameters.ParamByName('@PRMPBLfd').Value := 0;
  end;

  fprcPruef.Parameters.ParamByName('@PRMPBKorrNr').Value := aPruefsatz.PbKorrNr;
  fprcPruef.Parameters.ParamByName('@PRMPANr').Value := aPruefsatz.PaNr;
  fprcPruef.Parameters.ParamByName('@PRMAnalyseart').Value := aPruefsatz.Analyseart;
  fprcPruef.Parameters.ParamByName('@PRMUnterschriftNr').Value := aPruefsatz.UnterschriftNr;
  fprcPruef.Parameters.ParamByName('@PRMStatus').Value := aPruefsatz.Status;
  fprcPruef.Parameters.ParamByName('@PRMGesamtErgebnis').Value := aPruefsatz.GesamtErgebnis;
  fprcPruef.Parameters.ParamByName('@PRMAkkreditiert').Value := aPruefsatz.Akkreditiert;
  fprcPruef.Parameters.ParamByName('@PRMUnterauftrag').Value := aPruefsatz.Unterauftrag;
  fprcPruef.Parameters.ParamByName('@PRMUnterauftragWer').Value := aPruefsatz.UnterauftragWer;
  fprcPruef.Parameters.ParamByName('@PRMErfassKz').Value := aPruefsatz.ErfassKz;
  fprcPruef.Parameters.ParamByName('@PRMKundenAuftrag').Value := strKundenAuftrag;
  fprcPruef.Parameters.ParamByName('@PRMErgebnisTextNrArr1').Value := aPruefsatz.ErgebnisTextNrArr[1];
  fprcPruef.Parameters.ParamByName('@PRMErgebnisTextNrArr2').Value := aPruefsatz.ErgebnisTextNrArr[2];
  fprcPruef.Parameters.ParamByName('@PRMErgebnisTextNrArr3').Value := aPruefsatz.ErgebnisTextNrArr[3];
  fprcPruef.Parameters.ParamByName('@PRMErgebnisTextNrArr4').Value := aPruefsatz.ErgebnisTextNrArr[4];
  fprcPruef.Parameters.ParamByName('@PRMErgebnisTextNrArr5').Value := aPruefsatz.ErgebnisTextNrArr[5];
  fprcPruef.Parameters.ParamByName('@PRMPBNr').Value := strPBNr;
  fprcPruef.Parameters.ParamByName('@PRMMonat').Value := strMonat;
  fprcPruef.Parameters.ParamByName('@PRMSatz_Nr').Value := 0;
  try
    fprcPruef.ExecProc;
    result := true;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add('Fehler in "TEvalDB.DoPruefsatz"');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

procedure TEvalDB.DoVersand;
var
  mKunde : TKunde;
  mKundeNr: integer;
  mPB : string;
  mPruefSatzIndex : integer;
  mPruefsatz: TPruefsatz;
  i, mDbID: Integer;
  mPI64: int64;
  mPtrVersand: TPbVersand;
begin
  if not Assigned(fPbVersandManager)
  then exit;

  fLock.Acquire;
  try
    for I := 0 to fPbVersandListe.Count - 1
    do begin
      mPtrVersand := TPbVersand(PbVersandListe[i]);
      fPbVersandDB.LadeVersandDaten(mPtrVersand.PbMitVersion,
                                    [pbvsNeu,
                                     pbvsNeuOhneDatei,
                                     pbvsFertigFuerVersand],
                                    [fBenutzerNr] // Eigene Mitarbeiter-Nr
                                    );

      if(fPbVersandDB.SelectQuery.Locate('FormularTyp',Integer(mPtrVersand.FormularTyp), []))
      then mDbID := fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger
      else mDbID := 0;

      fPbVersandDB.IU_Versand(mPtrVersand.PbMitVersion,
                              mPtrVersand.PI,
                              mPtrVersand.KundeNr,
                              mPtrVersand.Status,
                              mPtrVersand.AnalyseAsInt,
                              fBenutzerNr,
                              mPtrVersand.Datei,
                              mPtrVersand.UnformatedFileTimeStamp,
                              mPtrVersand.Ulfd,
                              mPtrVersand.FormularTyp,
                              mDbID
                              );
    end;//for
    fPbVersandListe.Clear;

    for I := 0 to fPruefsatzListeEx.Count-1
    do begin
      mPruefsatz := fPruefsatzListeEx[i];
      // Pruefsaetze ohne PB-Datum nicht berücksichtigen
      if (mPruefsatz.LadisPruefsatz.PbDat <= 0)
      then continue;

      mPB := TPruefsatz.StaticGetPB(mPruefsatz.LadisPruefsatz);

      if not Assigned(mPruefsatz.Analyse)
      then EEvalDB.CreateFmt('TEvalDB.DoVersand'+#13#10+'PI "%s" ULfd "%d" -> Analyse ist nicht vorhanden!', [mPruefsatz.GetPI,mPruefsatz.LadisPruefsatz.ULfd]);

      mKunde := mPruefsatz.Kunde;
      if not Assigned(mKunde)
      then EEvalDB.CreateFmt('TEvalDB.DoVersand'+#13#10+'PI "%s" Konnte Kunde für ULfd "%d" nicht finden!', [mPruefsatz.GetPI,mPruefsatz.LadisPruefsatz.ULfd]);

      TryStrToInt64(mPruefsatz.GetPI,mPI64);
      // Alle Datensätze des Prüfberichts laden, die den Status "neu", "neu ohne Datei" oder "fertig für Versand" haben.
      fPbVersandDB.LadeVersandDaten(mPB,
                                    [pbvsNeu,
                                     pbvsNeuOhneDatei,
                                     pbvsFertigFuerVersand],
                                    [] // Alle Mitarbeiter-Nr
                                    );
      // Jetzt prüfen, ob es Datensätze mit der Prüfberichts-Nummer aber anderer Mitarbeiter-Nummer als die eigene gibt.
      // Wenn es einen oder mehrerer solcher Datensätze gibt, braucht für die eigene Mitarbeiternummer nichts mehr angelegt oder geändert werden.
      // Den Filter so setzen, dass alle Datensätze ungleich der eigenen Mitarbeiter Nummer übrig bleiben.
      fPbVersandDB.SelectQuery.Filtered := false;
      fPbVersandDB.SelectQuery.Filter := 'MitarbeiterNr <> ' + IntToStr(fBenutzerNr);
      fPbVersandDB.SelectQuery.Filtered := true;
      if not fPbVersandDB.SelectQuery.IsEmpty
      // Wenn das Dataset jetzt nicht leer ist, gibt es schon mind einen Datensatz von anderen Mitarbeitern und der PB-Nummer.
      // Mit nächstem Datensatz weitermachen.
      then continue;
      // Das DataSet ist nicht leer. Jetzt den Filter auf die eigene Mitarbeiter-Nr. setzen.
      fPbVersandDB.SelectQuery.Filtered := false;
      fPbVersandDB.SelectQuery.Filter := 'MitarbeiterNr = ' + IntToStr(fBenutzerNr);
      fPbVersandDB.SelectQuery.Filtered := true;
      // Prüfen, ob es für die eigene Mitarbeiter-Nummer mit der Prüfberichts-Nummer bereits einen Datensatz gibt.
      // Fuer den PB gibt es schon mindestens einen Eintrag.
      fPbVersandDB.SelectQuery.First;
      while not fPbVersandDB.SelectQuery.Eof do
      begin
        // Ist die Analysen-Nr. im Ladis-Satz > 0 und ist sie ungleich der Analysen-Nr. in der DB?
        if((fPbVersandDB.SelectQuery.FieldByName('AnalyseNr').AsInteger <> mPruefsatz.Analyse.LadisAnalyse.Nummer)and(mPruefsatz.Analyse.LadisAnalyse.Nummer > 0))
        // Ist Ulfd im Ladis-Satz > 0 und ist sie ungleich der Ulfd in der DB?
        or((fPbVersandDB.SelectQuery.FieldByName('Ulfd').AsInteger <> mPruefsatz.LadisPruefsatz.ULfd)and(mPruefsatz.LadisPruefsatz.ULfd > 0))
        then begin
          fPbVersandDB.IU_Versand(fPbVersandDB.SelectQuery.FieldByName('PB').AsString,
                                  fPbVersandDB.SelectQuery.FieldByName('PI').AsLargeInt,
                                  fPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger,
                                  TPbVersandStatus(fPbVersandDB.SelectQuery.FieldByName('Status').AsInteger),
                                  mPruefsatz.Analyse.LadisAnalyse.Nummer,
                                  fBenutzerNr,
                                  fPbVersandDB.SelectQuery.FieldByName('KomplettDatei').AsString,
                                  fPbVersandDB.SelectQuery.FieldByName('FileTimeStamp').AsString,
                                  mPruefsatz.LadisPruefsatz.ULfd, // Ulfd -> Bei 0 wird das Feld in der DB-Tabelle nicht geaendert!
                                  TFormularTyp(fPbVersandDB.SelectQuery.FieldByName('FormularTyp').AsInteger),
                                  fPbVersandDB.SelectQuery.FieldByName('ID').AsInteger
                                  );
        end;//if
        fPbVersandDB.SelectQuery.Next;
      end;//while
    end;//for
    fPruefsatzListeEx.Clear;
  finally
    fLock.Release
  end;
end;

{{
Prueft, ob WD angelegt werden müssen.
WICHTIG!
Die Routine darf erst aufgerufen werden nachdem die
Proben-Pruefauftraege abgehandelt sind!
}
procedure TEvalDB.DoWennDann(aProbe: ProbenType);
var
  i : integer;
  mPI : string;
begin
  mPI := GetPI(aProbe);
  try
    // Lade alle Datensätze aus "proben_wenndann" mit der aktuellen PI (mPI)
    LadeWD(mPI);
    // Jetzt umgekehrt pruefen, ob NU-Datensaetze in "proben_wenndann" angelegt werden muessen.
    PruefeNeueWD(aProbe);
  except
   on E: Exception do
   begin
     fInfo.Add('Fehler in "TEvalDB.DoWennDann"');
     fInfo.Add(E.Message);
     raise EEvalDB.Create(fInfo.Text);  ;
   end;
  end;
end;

procedure TEvalDB.EvalEinenDatensatz(aEvalEinenDatenDatensatzPrc: TEvalEinenDatenDatensatzPrc);
begin
  try
    aEvalEinenDatenDatensatzPrc();
  except
    on E : Exception do
    begin
      if(StrFind('Die Verbindung ist mit Ergebnissen eines anderen Befehls beschäftigt',E.Message) < 0)
      then begin
        fInfo.Add('TEvalDB.EvalEinenDatensatz');
        fInfo.Add(E.Message);
        SendMessage(fMessageWin, fMessageType, Integer(fInfo), 0);
      end;
    end;
  end; // try except
end;

procedure TEvalDB.ExecutePrim;
var
  mProbeGefunden: Boolean;
  mPruefsatzGefunden: Boolean;
  // MS 04.05.2020
  // Zum evt. Erfassen des DruckZeitpunktes des PBS
  mAktion: TAktion;
  mProbe : TProbe;
  mAnzahl: integer;
begin
  mProbe := nil;
  mAktion := TAktion.akKeine;
  try
    try
      // Den Thread laufen lassen, bis keine neuen Daten mehr reinkommen.
      while ((fEvalDataList.Count > 0)
      or (fPruefsatzliste.Count > 0))
//      and not Terminated
      do begin
        fInfo.Clear;
        mProbeGefunden := false;
        mPruefsatzGefunden := false;

        if Terminated
        then begin
          mAnzahl := Math.Max(fEvalDataList.Count,fPruefsatzliste.Count);

          if(mAnzahl = 0)
          then SendMessage(Application.MainFormHandle,
                           cWaitForThreadEnd,
                           Integer(PChar(cHintergrundProzess +' -> Eine Analyse muss noch geprüft werden!')),
                           0)
          else SendMessage(Application.MainFormHandle,
                           cWaitForThreadEnd,
                           Integer(PChar(Format(cHintergrundProzess +' -> %d Analysen müssen noch geprüft werden!',[mAnzahl]))),
                           0);
        end;//if

        try
          // Damit keine Probleme auftreten, unbedingt sperren!
          // Siehe Methode "SyncDB"
          // Sperre anfordern
          fLock.Acquire;
          try
            // Sind noch Proben in "fEvalDataList"
            if (fEvalDataList.Count > 0)
            then begin
              // Es sind noch Proben in "fEvalDataList"
              mProbeGefunden := true;
              // Ersten Probensatz aus "fEvalDataList" in Arbeitssatz kopieren
              fArbeitsEvalData := EvalDataList[0].Copy;
              fArbeitsProbe := fArbeitsEvalData.Probe.LadisProbe;
              // Ersten ArbeitsEvalData aus "fEvalDataList" löschen.
              EvalDataList.Delete(0);
            end; // if
          finally
            // Sperre freigeben
            fLock.Release;
          end;

          // Lade alle ProbePruefauftraege, die bereits für die aktuelle PI in der DB sind.
          LadeProbePruefauftraege(GetPI(fArbeitsProbe));
          DoPruefGeloeschte(fArbeitsEvalData.LoeschPruefsatzListe);

          if mProbeGefunden
          then begin
            PruefeProbe;
            // Die Methode "EvalEinenDatensatz" bekommt "ExecuteProbe" als Delegate übergeben.
            // ExecuteProbe arbeitet mit dem Feld "fArbeitsProbe", das weiter oben gesetzt wurde.
            EvalEinenDatensatz(ExecuteProbe);

//             if (fArbeitsEvalData.Probe.PA_Pruefen = true)
//            then ProbeManager.DoProbePA(fArbeitsEvalData.Probe);
          end;

          // Damit keine Probleme auftreten, unbedingt sperren!
          // Siehe Methode "SyncDB"
          // Sperre anfordern
          fLock.Acquire;
          try
            // Ist die Pruefsatz-Liste leer?
            if (fPruefsatzliste.Count > 0)
            then begin
              // Die Liste ist nicht leer.
              mPruefsatzGefunden := true;
              // Den ersten Datensatz (fPruefsatzliste.Objects[0]) in Arbeitsprobe kopieren.
              fArbeitPruefSatz := TLadisPruefSatz(fPruefsatzliste.Objects[0]).LadisPruefsatz;
              mAktion := TLadisPruefSatz(fPruefsatzliste.Objects[0]).Aktion;
              // Ab hier wird jetzt mit fArbeitPruefSatz fortgefahren,
              // weshalb der Pruefsatz aus der Liste entfernt werden kann.
              // Speicher fuer ersten Pruefsatz freigeben
              fPruefsatzliste.Objects[0].Free;
              // Ersten Pruefsatz aus "fPruefsatzliste" löschen.
              fPruefsatzliste.Delete(0);
            end; // if
          finally
            fLock.Release;
          end;

          if mPruefsatzGefunden
          then begin
            // Die Methode "EvalEinenDatensatz" bekommt "ExecutePruefsatz" als Delegate �bergeben.
            // ExecuteProbe arbeitet mit dem Feld "fArbeitPruefSatz", das weiter oben gesetzt wurde.
            EvalEinenDatensatz(ExecutePruefsatz);
            // MS 04.05.2020
            // Den Log-Punkt für den Druck des PBS setzen.
            if (mAktion = TAktion.akPBSgedruckt)
            then DoErstellZeitpunktPBS;
          end; //if
        finally
          if Assigned(mProbe)
          then FreeAndNil(mProbe);
        end;
      end; // while (fEvalDataList.Count > 0) or (fPruefsatzliste.Count > 0) do
      // fEvalDataList und fPruefsatzliste sind leer.
      DoVersand();

      if not Terminated
      then DoProbenAnalysenPA();

      if not Terminated
      then DoBarcode();
    finally
      // Thread anhalten.
      SuspendWork;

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
    do SendMessage(Application.MainFormHandle,cOnErrorFromEvalDB,Integer(PChar('Fehler in Thread - TEvalDB -> '+E.Message)),0);
  end;
end;

procedure TEvalDB.ExecuteProbe;
var
  mProbeDB: ProbenType;
  mPI64: Int64;
begin
  if (fArbeitsEvalData.Probe.Status = TProbeConst.TStatus.Geloescht)
  then begin
    DelProbe(GetPI(fArbeitsProbe),fBenutzer);
    // Ladis über die Beendigung des Löschvorgangs informieren.
    if(fArbeitsEvalData.MessageType = cOnGanzePI_Geloescht)
    then PostMessage(fArbeitsEvalData.MessageWin,
                     fArbeitsEvalData.MessageType,
                     fArbeitsEvalData.Probe.SatzNr,
                     0);
  end
  else begin
    // Daten-Struktur intialisieren.
    Clear(mProbeDB,SizeOf(mProbeDB));
    ProbenPruefauftraegeInListe(fArbeitsProbe);
    // Probe aus DB laden.
    if LadeProbe(GetPI(fArbeitsProbe))
    // Probe aus DB in "fProbeDB" kopieren.
    then CopyDbProben(mProbeDB);

    // Sind Aenderungen in den Proben-Daten vorhanden?
    if ProbeGeaendert(fArbeitsProbe, mProbeDB)
    // Es sind Änderungen in den Proben-Daten vorhanden.
    // Proben-Daten in die DB schreiben
    // "DoProbe" wirft bei einem Fehler eine Exception.
    then DoProbe(fArbeitsProbe);

    TSyncData.StaticSetExtraFields(
       fConnection,
       GetPI(fArbeitsProbe),
       fArbeitsProbe.DruckKz,
       fArbeitsProbe.OnHold,
       fArbeitsProbe.NachMuster,
       fArbeitsProbe.SPBVers,
       Strip(fArbeitsProbe.SPB_PAs),
       TConvertDatum.StaticIntDateToDateTime(fArbeitsProbe.SPB_Dat),
       GetStrEx(fArbeitsProbe.SPB_Beurteilung, SizeOf(fArbeitsProbe.SPB_Beurteilung))
       );

    // Kopiere alle in der DB gefunden ProbePruefauftraege in Ladis-ProbePruefauftrag-Array.
    CopyProbenPruefauftraege(mProbeDB);

    // Gibt es Aenderungen in den ProbenPruefauftrags-Daten.
    if ProbenPruefauftraegeGeandert(fArbeitsProbe, mProbeDB)
    // Es gibt Änderungen in den ProbenPruefauftrags-Daten.
    // Proben-Pruefauftrags-Daten in die DB schreiben
    // "DoProbePruefauftrag" wirft bei einem Fehler eine Exception.
    then DoProbePruefauftrag(fArbeitsProbe);
    // Loesche die ProbenPruefauftrags-Saetze aus der DB, die in Ladis nicht mehr vorhanden sind.
    // (Die vielleicht auch von einem Anwender geloescht wurden.)
    // "DoProbenPruefauftragGeloeschte" wirft bei einem Fehler eine Exception.
    DoProbenPruefauftragGeloeschte(fArbeitsEvalData);
    // Nachuntersuchungen
    DoNachuntersuchung(fArbeitsProbe);
    // WennDann
    DoWennDann(fArbeitsProbe);
  end;//if
end;

procedure TEvalDB.ExecutePruefsatz;
var
  mPruefsatzDB : PruefType;
begin
  // Daten-Struktur intialisieren.
  Clear(mPruefsatzDB, SizeOf(mPruefsatzDB));
  // Lade alle Pruefsaetze, die bereits f�r die aktuelle fPI in der DB sind.
  // "LadePruefSatz" wirft bei einem Fehler eine Exception.
  if LadePruefSatz(GetPI(fArbeitPruefSatz), fArbeitPruefSatz)
  then begin
    // Pruefsatz aus DB in Ladis-Struktur übertragen.
    CopyDbPruefsatz(mPruefsatzDB);
    // Laden der Messwerte eines Pruesatzes aus DB
    // "LadeMesswerte" wirft bei einem Fehler eine Exception.
    if LadeMesswerte(GetPI(fArbeitPruefSatz), fArbeitPruefSatz.ULfd)
    // Alle Messwerte aus DB in Ladis-Struktur �bertragen.
    then CopyDbMesswerte(mPruefsatzDB);
  end;

  // Sind Änderungen in den PruefSatz-Daten (ohne Messwerte) vorhanden?
  if IstPruefsatzGeaendert(fArbeitPruefSatz, mPruefsatzDB)
  // Es sind Aenderungen in den PruefSatz-Daten (ohne Messwerte) vorhanden.
  // "DoPruefsatz" wirft bei einem Fehler eine Exception.
  then DoPruefsatz(fArbeitPruefSatz);

  // Sind �nderungen in den Messwerten vorhanden?
  if IstMesswertGeaendert(fArbeitPruefSatz, mPruefsatzDB)
  // Es sind �nderungen in den Messwerten vorhanden.
  // "DoMesswerte" wirft bei einem Fehler eine Exception.
  then DoMesswerte(GetPI(fArbeitPruefSatz), fArbeitPruefSatz);
end;

procedure TEvalDB.FuelleBarcode(aBarCode: TBarcode);
begin
  if not Assigned(aBarCode)
  then exit;

  fBarCode := aBarCode.Copy;
end;

procedure TEvalDB.FuellePA_ProbenAnalyseListe(aQuelle, aZiel: TProbenAnalysePA_Liste);
var
  i : Integer;
begin
  if not Assigned(aQuelle)
  or not Assigned(aZiel)
  then exit;

  aZiel.AddRange(aQuelle.ToArray);
//  for I := 0 to aProbenAnalysenListePA.count-1
//  do aProbenAnalysenListePA.Add(aProbenAnalysenListePA[i].Copy);
end;

procedure TEvalDB.FuellePruefsatzliste(aQuellListe: TStringList);
var
  i : Integer;
begin
  if not Assigned(aQuellListe)
  then exit;

  for I := 0 to aQuellListe.count-1 do
  begin
    // Den Pr�fsatz aPruefsatzArray[i] aus dem Array an die Bearbeitungliste h�ngen.
    // Die Liste wird vom Thread dann abgearbeitet.
    AddPruefsatzZuBearbeitungsListe(TLadisPruefSatz(aQuellListe.Objects[i]).LadisPruefsatz,
                                    TLadisPruefSatz(aQuellListe.Objects[i]).Aktion,
                                    TLadisPruefSatz(aQuellListe.Objects[i]).Anwender);
  end;//for
end;

procedure TEvalDB.FuellePruefsatzlisteEx(aPruefSatzListe: TPruefsatzListe);
//var
//  i : integer;
begin
  if not Assigned(aPruefSatzListe)
  then exit;

  fLock.Acquire;
  try
    fPruefsatzListeEx.AddRange(aPruefSatzListe.ToArray);
//    for i := 0 to aPruefSatzListe.Count-1
//    do fPruefsatzListeEx.Add(aPruefSatzListe[i].Copy);
  finally
    fLock.Release;
  end;
end;

procedure TEvalDB.FuelleVersandListe(aVersandList: TPbVersandListe);
//var
//  i: integer;
begin
  if not Assigned(aVersandList)
  then exit;

  PbVersandListe.AddRange(aVersandList.toArray);

//  for I := 0 to aVersandList.Count - 1
//  do PbVersandListe.Add(aVersandList[i].Copy);
end;

class function TEvalDB.GetPI(aProbe: ProbenType): string;
begin
  result := GetPiKey(aProbe.PIDat,aProbe.PiLfd);
end;

class function TEvalDB.GetPI(aPruefsatz: PruefType): string;
begin
  result := GetPiKey(aPruefsatz.PIDat,aPruefsatz.PiLfd);
end;

function TEvalDB.IstMesswertGeaendert(aPruefsatz, aPruefsatzDB: PruefType): Boolean;
var
  i : Integer;
begin
  // Zun�chst von keiner �nderung ausgehen.
  result := false;
  // Ist der Messwert bereits in der DB vorhanden?
  if not fqMesswerte.IsEmpty then
  begin
    // Der Messwert ist bereits in der DB vorhanden.
    // Ladis-Messwert-Daten mit DB-Messwert-Daten vergleichen.
    for i := 1 to Length(aPruefsatzDB.Messwert) do
    begin
      // Prueb es Aederungen gibt.
      if(   WertGeaendert(aPruefsatz.Messwert[i].Eingetragen,aPruefsatzDB.Messwert[i].Eingetragen)
         or WertGeaendert(aPruefsatz.Messwert[i].Ergebnis,aPruefsatzDB.Messwert[i].Ergebnis)
         or WertGeaendert(aPruefsatz.Messwert[i].FixListItem,aPruefsatzDB.Messwert[i].FixListItem)
         or WertGeaendert(aPruefsatz.Messwert[i].VarListItem,aPruefsatzDB.Messwert[i].VarListItem)
         or WertGeaendert(aPruefsatz.Messwert[i].WerListItem,aPruefsatzDB.Messwert[i].WerListItem)
         or WertGeaendert(aPruefsatz.Messwert[i].Wert,aPruefsatzDB.Messwert[i].Wert)
         or WertGeaendert(aPruefsatz.Messwert[i].EnAltMeth,aPruefsatzDB.Messwert[i].EnAltMeth)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].MinWertGruen,aPruefsatzDB.BestGrenzen[i].MinWertGruen)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].MaxWertGruen,aPruefsatzDB.BestGrenzen[i].MaxWertGruen)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].MinWertGelb,aPruefsatzDB.BestGrenzen[i].MinWertGelb)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].MaxWertGelb,aPruefsatzDB.BestGrenzen[i].MaxWertGelb)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].MaxWertNn,aPruefsatzDB.BestGrenzen[i].MaxWertNn)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].MaxWertNb,aPruefsatzDB.BestGrenzen[i].MaxWertNb)
         or WertGeaendert(aPruefsatz.BestGrenzen[i].Eingetragen,aPruefsatzDB.BestGrenzen[i].Eingetragen)
         or WertGeaendert(Strip(aPruefsatz.BestGrenzen[i].Einheit),Strip(aPruefsatzDB.BestGrenzen[i].Einheit))
         or WertGeaendert(aPruefsatz.BestGrenzen[i].dp,aPruefsatzDB.BestGrenzen[i].dp)
         or WertGeaendert(aPruefsatz.ULfd,aPruefsatzDB.ULfd)
        ) then
      begin
        result := true;
        exit;
      end;
    end; //for
  end
  else
    // Der Messwert-Datensatz ist noch nicht in der DB vorhanden.
    // Er muss also angelegt werden.
    // Daher auf "true" zur�ckbegen.
    result := true;
end;

function TEvalDB.IstPruefsatzGeaendert(aPruefsatz, aPruefsatzDB: PruefType): Boolean;
var
  i : Integer;
begin
  // Ist der Pruefsatz bereits in der DB vorhanden?
  if not fqPruef.IsEmpty then
  begin
    // Der Pruefsatz ist bereits in der DB vorhanden.
    // Pr�fe, ob es �nderungen gibt.
    // Zun�chst von keiner ausgehen.
    result := false;
    // Ladis-Pruefsatz-Daten mit DB-Pruefsatz-Daten vergleichen.
    for i := 1 to Length(aPruefsatzDB.Messwert) do
    begin
      if(   WertGeaendert(aPruefsatz.PaNr,aPruefsatzDB.PaNr)
         or WertGeaendert(aPruefsatz.ULfd,aPruefsatzDB.ULfd)
         or WertGeaendert(aPruefsatz.Analyseart,aPruefsatzDB.Analyseart)
         or WertGeaendert(aPruefsatz.PiDat,aPruefsatzDB.PiDat)
         or WertGeaendert(aPruefsatz.PbLfd,aPruefsatzDB.PbLfd)
         or WertGeaendert(aPruefsatz.PbKorrNr,aPruefsatzDB.PbKorrNr)
         or WertGeaendert(aPruefsatz.UnterschriftNr,aPruefsatzDB.UnterschriftNr)
         or WertGeaendert(aPruefsatz.Status,aPruefsatzDB.Status)
         or WertGeaendert(aPruefsatz.GesamtErgebnis,aPruefsatzDB.GesamtErgebnis)
         or WertGeaendert(aPruefsatz.Akkreditiert,aPruefsatzDB.Akkreditiert)
         or WertGeaendert(aPruefsatz.Unterauftrag,aPruefsatzDB.Unterauftrag)
         or WertGeaendert(aPruefsatz.UnterauftragWer,aPruefsatzDB.UnterauftragWer)
         or WertGeaendert(aPruefsatz.ErgebnisTextNrArr[1],aPruefsatzDB.ErgebnisTextNrArr[1])
         or WertGeaendert(aPruefsatz.ErgebnisTextNrArr[2],aPruefsatzDB.ErgebnisTextNrArr[2])
         or WertGeaendert(aPruefsatz.ErgebnisTextNrArr[3],aPruefsatzDB.ErgebnisTextNrArr[3])
         or WertGeaendert(aPruefsatz.ErgebnisTextNrArr[4],aPruefsatzDB.ErgebnisTextNrArr[4])
         or WertGeaendert(aPruefsatz.ErgebnisTextNrArr[5],aPruefsatzDB.ErgebnisTextNrArr[5])
        ) then
      begin
        // Es gibt mind. eine �nderung.
        result := true;
        // Routine abbrechen.
        exit;
      end;
    end; //for
  end
  else
    // Der Pruefsatz ist noch nicht in der DB vorhanden.
    // Er muss also angelegt werden.
    // Daher auf "true" zur�ckbegen.
    result := true;
end;

function TEvalDB.LadeMesswerte(const aPiNr: string; aULfdNr: Integer): Boolean;
begin
  result := true;
  fqMesswerte.Close;
  try
    fqMesswerte.Parameters.ParamByName('PRMPINr').Value := aPiNr;
    fqMesswerte.Parameters.ParamByName('PRMULfd').Value := aULfdNr;
    fqMesswerte.Open;
    result := not fqMesswerte.IsEmpty;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add(E.Message);
    end;
  end;
end;

function TEvalDB.LadeNU(const aPiNr: string): Boolean;
begin
  try
    fqNU.Close;
    fqNU.Parameters.ParamByName('PiNr').Value := aPiNr;
    fqNU.Open;
    result := not fqNU.isEmpty;
  except
    on E: Exception do
    begin
     fInfo.Add('Fehler in "TEvalDB.LadeNU"');
     fInfo.Add(E.Message);
     raise EEvalDB.Create(fInfo.Text);  ;
    end;
  end;
end;

function TEvalDB.LadeProbe(const aPiNr: string): Boolean;
begin
  try
    fqProbe.Close;
    fqProbe.Parameters.ParamByName('PiNr').Value := aPiNr;
    fqProbe.Open;
    result := not fqProbe.IsEmpty;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add(E.Message);
    end;
  end;
end;

function TEvalDB.LadeProbePruefauftraege(const aPiNr: string): Boolean;
begin
  result := true;
  fqProbePruefauftrag.Close;
  try
    fqProbePruefauftrag.Parameters.ParamByName('PINr').Value := aPiNr;
    fqProbePruefauftrag.Open;
    result := not fqProbePruefauftrag.IsEmpty;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add(E.Message);
    end;
  end;
end;

function TEvalDB.LadePruefSatz(const aPiNr: string; aPruefsatz: PruefType): Boolean;
begin
  result := true;
  fqPruef.Close;
  try
    fqPruef.Parameters.ParamByName('PINr').Value := aPiNr;
    fqPruef.Parameters.ParamByName('Analyseart').Value := aPruefsatz.Analyseart;
    fqPruef.Parameters.ParamByName('ULfd').Value := aPruefsatz.ULfd;
    fqPruef.Open;
    result := not fqPruef.IsEmpty;
  except
    on E : Exception do
    begin
      result := false;
      fInfo.Add(E.Message);
    end;
  end;
end;

function TEvalDB.LadeWD(const aPiNr: string): Boolean;
begin
  try
    fqWD.Close;
    fqWD.Parameters.ParamByName('PiNr').Value := aPiNr;
    fqWD.Open;
    result := not fqWD.isEmpty;
  except
    on E: Exception do
    begin
     fInfo.Add('Fehler in "TEvalDB.LadeWD"');
     fInfo.Add(E.Message);
     raise EEvalDB.Create(fInfo.Text);  ;
    end;
  end;
end;

function TEvalDB.MakeMesswertIndex(const aPiNr: string; aPruefsatz: PruefType): string;
begin
  result := aPiNr + '-' + IntToStr(aPruefSatz.Ulfd);
end;

function TEvalDB.MakeProbenPruefauftragIndex(aProbe: ProbenType; aIndex: Integer): string;
begin
  result := GetPI(aProbe) + '-' + IntToStr(aProbe.PruefAuftrag[aIndex].Art) + '-' + IntToStr(aIndex);
end;

class function TEvalDB.MakePruefsatzIndex(aPruefsatz: PruefType): string;
begin
  result := GetPI(aPruefsatz) + '-' + IntToStr(aPruefSatz.Analyseart) + '-' + IntToStr(aPruefSatz.Ulfd);
end;

procedure TEvalDB.NeueNU(const aPI: string; aNuNr: Integer; aNachAm, aTermin, aTerminZeit: TDateTime; aNachWer, aNachPer: Integer);
begin
  try
    fqNU.Insert();
    fqNU['PINr'] := aPI;
    fqNU['NachUntNr'] := aNuNr;
    fqNU['NachAm'] := TConvertDatum.Static_DbDateToStr(aNachAm);
    fqNU['TerminDat'] := TConvertDatum.Static_DbDateToStr(aTermin);
    fqNU['TerminZeit'] := TConvertDatum.Static_DbTimeToStr(aTerminZeit);
    fqNU['NachWer'] := aNachWer;
    fqNU['NachPer'] := aNachPer;
    fqNU.Post;
  except
    on E: Exception do
    begin
      fInfo.Add('Fehler in "TEvalDB.NeueNU"');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

procedure TEvalDB.NeueWD(const aPI: string; aWdGrp: Integer; aAnalyseNr: Integer; aWdDatum, aTermin, aTerminZeit: TDateTime; aWdWer: Integer);
begin
  try
    fqWD.Insert();
    fqWD['PINr'] := aPI;
    fqWD['Art'] := aAnalyseNr;
    fqWD['WdWer'] := aWdWer;
    fqWD['WdGrp'] := aWdGrp;
    fqWD['WdDat'] := TConvertDatum.Static_DbDateToStr(aWdDatum);
    fqWD['TerminDat'] := TConvertDatum.Static_DbDateToStr(aTermin);
    fqWD['TerminZeit'] := TConvertDatum.Static_DbTimeToStr(aTerminZeit);
    fqWD.Post;
  except
    on E: Exception do
    begin
      fInfo.Add('Fehler in "TEvalDB.NeueWD"');
      fInfo.Add(E.Message);
      raise EEvalDB.Create(fInfo.Text);
    end;
  end;
end;

function TEvalDB.ProbeGeaendert(aProbe, aProbeDB: ProbenType): Boolean;
begin
  result :=
       (WertGeaendert(aProbe.PIDat,aProbeDB.PIDat)
     or WertGeaendert(aProbe.PILfd,aProbeDB.PILfd)
     or WertGeaendert(aProbe.KundenNummer0,aProbeDB.KundenNummer0)
     or WertGeaendert(aProbe.KundenNummer1,aProbeDB.KundenNummer1)
     or WertGeaendert(aProbe.KundenNummer2,aProbeDB.KundenNummer2)
     or WertGeaendert(aProbe.KopieNr,aProbeDB.KopieNr)
     or WertGeaendert(Strip(aProbe.StrukturKey),Strip(aProbeDB.StrukturKey))
     or WertGeaendert(aProbe.Abgeschlossen,aProbeDB.Abgeschlossen)
     or WertGeaendert(aProbe.Gesamtergebnis,aProbeDB.Gesamtergebnis)
     or WertGeaendert(aProbe.VorlaeufigKz,aProbeDB.VorlaeufigKz)
     or WertGeaendert(aProbe.PVDat,aProbeDB.PVDat)
     or WertGeaendert(aProbe.PVLfd,aProbeDB.PVLfd)
     or WertGeaendert(aProbe.ErfassKz,aProbeDB.ErfassKz)
     or WertGeaendert(aProbe.ProbenEingang,aProbeDB.ProbenEingang)
     or WertGeaendert(aProbe.VerfallDat,aProbeDB.VerfallDat)
     or WertGeaendert(aProbe.EingangPer,aProbeDB.EingangPer)
     or WertGeaendert(aProbe.Verpackung,aProbeDB.Verpackung)
     or WertGeaendert(Strip(aProbe.Anzahl),Strip(aProbeDB.Anzahl))
     or WertGeaendert(Strip(aProbe.Temperatur),Strip(aProbeDB.Temperatur))
     or WertGeaendert(aProbe.Sicherung,aProbeDB.Sicherung)
     or WertGeaendert(Strip(aProbe.Sichtpruefung),Strip(aProbeDB.Sichtpruefung))
     or WertGeaendert(Strip(aProbe.Produkt),Strip(aProbeDB.Produkt))
     or WertGeaendert(Strip(aProbe.Charge1),Strip(aProbeDB.Charge1))
     or WertGeaendert(Strip(aProbe.Charge2),Strip(aProbeDB.Charge2))
     or WertGeaendert(Strip(aProbe.Charge3),Strip(aProbeDB.Charge3))
     or WertGeaendert(Strip(aProbe.Probenentnahme),Strip(aProbeDB.Probenentnahme))
     or WertGeaendert(aProbe.TerminDat,aProbeDB.TerminDat)
     or WertGeaendert(aProbe.TerminZeit,aProbeDB.TerminZeit)
     or WertGeaendert(Strip(aProbe.IntFirma),Strip(aProbeDB.IntFirma))
     or WertGeaendert(Strip(aProbe.IntLandKz),Strip(aProbeDB.IntLandKz))
     or WertGeaendert(aProbe.LagerraumKz,aProbeDB.LagerraumKz)
     or WertGeaendert(Strip(aProbe.HerkunftslandKz),Strip(aProbeDB.HerkunftslandKz))
     or WertGeaendert(Strip(aProbe.Siegelnummer),Strip(aProbeDB.Siegelnummer))
     or WertGeaendert(aProbe.ProbLagerZeit,aProbeDB.ProbLagerZeit)
     or WertGeaendert(Strip(aProbe.VersenderLandKz),Strip(aProbeDB.VersenderLandKz))
     or WertGeaendert(Strip(aProbe.IntKopierGrund),Strip(aProbeDB.IntKopierGrund))
     or WertGeaendert(Trim(GetStrEx(aProbe.Historie, SizeOf(aProbe.Historie))) ,Trim(GetStrEx(aProbeDB.Historie, SizeOf(aProbeDB.Historie))))
     or WertGeaendert(Trim(GetStrEx(aProbe.Infos, SizeOf(aProbe.Infos))) ,Trim(GetStrEx(aProbeDB.Infos, SizeOf(aProbeDB.Infos))))
     or WertGeaendert(Trim(GetStrEx(aProbe.PaBemerkung, SizeOf(aProbe.PaBemerkung))) ,Trim(GetStrEx(aProbeDB.PaBemerkung, SizeOf(aProbeDB.PaBemerkung)))));
end;

function TEvalDB.ProbenPruefauftraegeGeandert(aProbe, aProbeDB: ProbenType): Boolean;
var
  i, mIndex: Integer;
  mLadisProbenPruefauftrag: TLadisProbenPruefauftrag;
begin
  result := false;
  for i := 1 to Length(aProbe.PruefAuftrag) do
  begin
    // Ist in fProbe.PruefAuftrag[mIndex] etwas geaendert worden?
    if (   ((aProbe.PruefAuftrag[i].Art > 0) and fqProbePruefauftrag.IsEmpty)
         or WertGeaendert(aProbe.PruefAuftrag[i].Art,aProbeDB.PruefAuftrag[i].Art)
         or WertGeaendert(aProbe.PruefAuftrag[i].PaNr,aProbeDB.PruefAuftrag[i].PaNr)
         or WertGeaendert(aProbe.PruefAuftrag[i].PBLfd,aProbeDB.PruefAuftrag[i].PBLfd)
         or WertGeaendert(aProbe.PruefAuftrag[i].PBDat,aProbeDB.PruefAuftrag[i].PBDat)
         or WertGeaendert(aProbe.PruefAuftrag[i].Status,aProbeDB.PruefAuftrag[i].Status)
         or WertGeaendert(aProbe.PruefAuftrag[i].PruefErgebnis,aProbeDB.PruefAuftrag[i].PruefErgebnis)
         or WertGeaendert(aProbe.PruefAuftrag[i].Abgesendet,aProbeDB.PruefAuftrag[i].Abgesendet)
         or WertGeaendert(aProbe.PruefAuftrag[i].FibuAusgegeben_,aProbeDB.PruefAuftrag[i].FibuAusgegeben_)
         or WertGeaendert(aProbe.PruefAuftrag[i].FuerKunde,aProbeDB.PruefAuftrag[i].FuerKunde)
         or WertGeaendert(aProbe.PruefAuftrag[i].NachuntersuchNr,aProbeDB.PruefAuftrag[i].NachuntersuchNr)
         or WertGeaendert(aProbe.PruefAuftrag[i].WennDannTabNr,aProbeDB.PruefAuftrag[i].WennDannTabNr)
         or WertGeaendert(aProbe.PruefAuftrag[i].TerminDat,aProbeDB.PruefAuftrag[i].TerminDat)
         or WertGeaendert(aProbe.PruefAuftrag[i].TerminZeit,aProbeDB.PruefAuftrag[i].TerminZeit)
         or WertGeaendert(aProbe.PruefAuftrag[i].TempSnr,aProbeDB.PruefAuftrag[i].TempSnr)
         or WertGeaendert(aProbe.PruefAuftrag[i].ABSent,aProbeDB.PruefAuftrag[i].ABSent)
         or WertGeaendert(aProbe.PruefAuftrag[i].StatusLabor,aProbeDB.PruefAuftrag[i].StatusLabor)
         or WertGeaendert(aProbe.PruefAuftrag[i].Genehmigt,aProbeDB.PruefAuftrag[i].Genehmigt)
         or WertGeaendert(aProbe.PruefAuftrag[i].ZusatzPB4KundNr,aProbeDB.PruefAuftrag[i].ZusatzPB4KundNr)
      ) then
    begin
      // Es gibt Aenderungen in fProbe.PruefAuftrag[mIndex].
      mIndex := fProbenPruefauftragsListeDB.IndexOf(MakeProbenPruefauftragIndex(aProbe,i));
      mLadisProbenPruefauftrag := TLadisProbenPruefauftrag(fProbenPruefauftragsListeDB.Objects[mIndex]);
      mLadisProbenPruefauftrag.Geaendert := true;
      result := true;
    end;
  end;
end;

procedure TEvalDB.ProbenPruefauftraegeInListe(aProbe: ProbenType);
var
  I: Integer;
  mLadisProbenPruefauftrag: TLadisProbenPruefauftrag;
begin
  ClearListe(fProbenPruefauftragsListeDB);
  for I := 1 to Length(aProbe.PruefAuftrag) do
  begin
    mLadisProbenPruefauftrag := TLadisProbenPruefauftrag.Create;
    // Ob etwas ge�ndert wurde, ist hier noch nicht klar.
    mLadisProbenPruefauftrag.fGeaendert := false;
    mLadisProbenPruefauftrag.fULfd := i;
    mLadisProbenPruefauftrag.AnalyseNr := aProbe.PruefAuftrag[i].Art;
    fProbenPruefauftragsListeDB.AddObject(MakeProbenPruefauftragIndex(aProbe,i),mLadisProbenPruefauftrag);
  end;
end;

{{
Prueft, ob es noch Pruefauftraege mit der entsprechenden NU-Nr gibt.
fqNU muss geoeffnet sein.
}
procedure TEvalDB.PruefeLoeschenNU(const aPI : string);
begin
  if not fqNU.Active then
  begin
    fInfo.Add('Fehler in "TEvalDB.PruefeNU"');
    fInfo.Add('"fqNU" is nicht geoeffnet!');
    raise EEvalDB.Create(fInfo.Text);
  end;
  // Lade alle Datensätze aus "proben_nachuntersuch" mit der aktuellen PI (mPI)
  fqNU.First;
  while not fqNU.eof do
  begin
    // Der aktuelle Datensatz in der Tabelle "proben_nachuntersuch" hat die aktuelle PI (mPI)
    // Gibt es mindestens einen Datensatz in "probe_pruefauftrag" mit der PI und der NU-Nr?
    if not (fqProbePruefauftrag.Locate('PiNr;NachuntersuchNr', VarArrayOf([aPI,fqNU.FieldByName('NachUntNr').AsInteger]), [])) then
    begin
      // Es gibt keinen Datensatz in "probe_pruefauftrag" mit der PI und der NU-Nr.
      // Dann wird der Datensatz in "proben_nachuntersuch" geloescht.
      fqNU.Delete;
    end
    else
      fqNU.Next;
  end;// while
end;

{{
Legt, wenn erforderlich, für Tabelle "proben_nachuntersuch" Datensaetze an.
fqNU muss geoeffnet sein.
}
procedure TEvalDB.PruefeNeueNU(aProbe: ProbenType);
var
  I: Integer;
  mNachAm : TDateTime;
  mTermin: TDateTime;
  mTerminZeit: TDateTime;
begin
  if not fqNU.Active then
  begin
    fInfo.Add('Fehler in "TEvalDB.PruefeNeueNU"');
    fInfo.Add('"fqNU" is nicht geoeffnet!');
    raise EEvalDB.Create(fInfo.Text);
  end;

  fqProbePruefauftrag.First;
  while not fqProbePruefauftrag.Eof do
  begin
    if (fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger > 0)then
    begin
      // Gibt es einen Datensatz in "proben_nachuntersuch" mit der PI und der NU-Nr?
      if not (fqNU.Locate('PiNr;NachUntNr',
                          VarArrayOf([fqProbePruefauftrag.FieldByName('PINr').AsString,
                                      fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger]), [])) then
      begin
        // Es gibt keinen Datensatz in "proben_nachuntersuch" mit der PI und der NU-Nr.
        // Dann wird der Datensatz in "proben_nachuntersuch" jetzt angelegt.
        TryStrToDateTime(DatumStri(aProbe.NachuntersuchTab[fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger].NachAm), mNachAm);
        TryStrToDateTime(DatumStri(aProbe.NachuntersuchTab[fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger].TerminDat), mTermin);
        TryStrToDateTime(DatumStri(aProbe.NachuntersuchTab[fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger].TerminZeit), mTerminZeit);

        NeueNU(
          fqProbePruefauftrag.FieldByName('PINr').AsString,
          fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger,
          mNachAm,
          mTermin,
          mTerminZeit,
          aProbe.NachuntersuchTab[fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger].NachWer,
          aProbe.NachuntersuchTab[fqProbePruefauftrag.FieldByName('NachuntersuchNr').AsInteger].NachPer
        );
      end;
    end;
    fqProbePruefauftrag.Next;
  end;// while
end;

{{
Legt, wenn erforderlich, für Tabelle "proben_nachuntersuch" Datensaetze an.
fqNU muss geoeffnet sein.
}
procedure TEvalDB.PruefeNeueWD(aProbe: ProbenType);
var
  I: Integer;
  mWDAm : TDateTime;
  mTermin: TDateTime;
  mTerminZeit: TDateTime;
begin
  if not fqWD.Active then
  begin
    fInfo.Add('Fehler in "TEvalDB.PruefeNeueWD"');
    fInfo.Add('"fqWD" is nicht geoeffnet!');
    raise EEvalDB.Create(fInfo.Text);
  end;

  fqProbePruefauftrag.First;
  while not fqProbePruefauftrag.Eof do
  begin
    if (fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger > 0)then
    begin
      // Gibt es einen Datensatz in "proben_wenndann" mit der PI, WD-Tab-Nr und Analyse-Nr?
      if not (fqWD.Locate('PiNr;WdGrp;Art',
                          VarArrayOf([fqProbePruefauftrag.FieldByName('PINr').AsString,
                                      fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger,
                                      fqProbePruefauftrag.FieldByName('Art').AsInteger]), [])) then
      begin
        // Es gibt keinen Datensatz in "proben_wenndann" mit der PI und der WD-Tab-Nr und Analyse-Nr.
        // Dann wird der Datensatz in "proben_wenndann" jetzt angelegt.
        TryStrToDateTime(DatumStri(aProbe.WennDannTab[fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger].WdDat), mWdAm);
        TryStrToDateTime(DatumStri(aProbe.WennDannTab[fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger].TerminDat), mTermin);
        TryStrToDateTime(DatumStri(aProbe.WennDannTab[fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger].TerminZeit), mTerminZeit);

        NeueWD(
          fqProbePruefauftrag.FieldByName('PINr').AsString,
          fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger,
          fqProbePruefauftrag.FieldByName('Art').AsInteger,
          mWdAm,
          mTermin,
          mTerminZeit,
          aProbe.NachuntersuchTab[fqProbePruefauftrag.FieldByName('WennDannTabNr').AsInteger].NachWer
        );
      end;
    end;
    fqProbePruefauftrag.Next;
  end;// while
end;

procedure TEvalDB.PruefeProbe;
begin
  fPerformanceInfoData.PruefeProbe(fArbeitsProbe);
  //TPerformanceInfoData.StaticPruefeProbe(fArbeitsProbe,fConnection);
end;

procedure TEvalDB.SyncDB(aEvalData: TEvalData);
var
  mPruefsatz : PruefType;
begin
  // Die Proben-Daten und die Pruefsaetze an den Thread uebergeben
  // Damit keine Probleme auftreten, unbedingt sperren!
  // Siehe Methode "ExecutePrim"
  fLock.Acquire;
  try
    // Die Proben-Daten "aEvalData" an Bearbeitungsliste haengen.
    AddProbeZuBearbeitungsListe(aEvalData);
    // Die Pruefsaetze aus dem Uebergabe-Parameter in die Pruefsatz-Liste des Threads kopieren.
    FuellePruefsatzliste(aEvalData.PruefListe);
    FuellePruefsatzlisteEx(aEvalData.PruefsatzListe);
    FuelleVersandListe(aEvalData.PbVersandListe);
    FuellePA_ProbenAnalyseListe(aEvalData.PA_ProbenAnalyseListe, fPA_ProbenAnalyseListe);
    FuellePA_ProbenAnalyseListe(aEvalData.PA_DelProbenAnalyseListe, fPA_DelProbenAnalyseListe);
    FuelleBarcode(aEvalData.Barcode);
  finally
    fLock.Release;
  end;

  if (Status = TThreadStatus.thrAngehalten)
  then ContinueWork;
end;

function TEvalDB.WertGeaendert(const aWert1, aWert2: variant): Boolean;
begin
  result := (aWert1 <> aWert2);
end;


end.
