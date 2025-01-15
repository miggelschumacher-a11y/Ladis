unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource, uPruefsatz, uKunde, uAnalyse, Classes,dProbe, dSyncDB,Typen, uProtokoll,uAnalyseDB, uHoneytrace,
     uFehlerForm, uFehler, JvDBUltimGrid, Vcl.DBGrids, uException, uLadisProgressForm, uProbenAnalysePA, uProbenAnalyse, uKundeEx,
     dKonfig, uWorkInProgress;

type
  TLadisActionContext = (lacOhne,
                         lacDuplikat,
                         lacNullPI);

  TLadisProbeDuplikateFn = reference to procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
  TLadisProbeNullPiFn = reference to procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
  TLadisPruefsatzDuplikateFn = reference to procedure(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
  TLadisPruefsatzNullPiFn = reference to procedure(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);

  TProbeManagerInfo = class(TFehler)
  public
    procedure Init(aGrid: TJvDBUltimGrid); override; stdcall;
  end;

  TProbeManager = class(TInterfacedObject)
  private
    type
      TPaPruefStatusPrim = ( ExistiertNicht,
                             Existiert
                             );
  private
    const
      cProtokollDatei = 'Repair-Protokoll';
      cProtokollDateiExt = 'txt';
    var
      fLadisDB: TLadisDB;
      fLaufendeProbenListe: TProbenListe;
      fProbenListe: TProbenListe;
      fPruefsatzListe: TPruefsatzListe;
      fKundenListe: TKundenListe;
      fAnalysenListe: TAnalysenListe;
      fMsgWin: THandle;
      fAbbruch: Boolean;
      fInfoForm: TFehlerForm;
      fProbeManagerInfo: IFehler;
      fProbeData: TProbeData;
      fCmpProtokoll: TStringList;
      fProtokoll: TStringList;
      {{
      Wird aus Datei gefüllt, in der sich die PI-Nummern befinden,
      die in Ladis gelöscht wurden.
      }
      fGeloeschteProben: TStringList;
      {{
      Wird aus Datei gefüllt, in der sich die PI-Nummern und die Lfd-Nr des Prüfsatzes  befinden,
      der in Ladis gelöscht wurden.
      }
      fGeloeschtePruefsaetze: TStringList;
      fSyncData: TSyncData;
      fFaktuProtokoll: TProtokoll;
      fKundeEx: TKundeEx;
      fAnalyseDB: TAnalyseDB;
      fKonfigData: TKonfigData;
    procedure SetAbbruch(Value: Boolean);
    procedure PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
    procedure LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
    procedure DupProbeInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    procedure DupPruefsatzInfo(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
    function GetProtokollOrdner: string;
    procedure AddProtokoll(const aText: string; aAllowDups: Boolean = false);
    procedure DoLadisPruefsatzDuplikatePrim(aPruefsatzListe: TPruefsatzListe; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aTraceAction: Boolean; aSuchListeMin: Integer);
    procedure FuellleProbenAnalysePrim(aPI: int64; aULfd, aPA: integer; aHoneytraceModus: THoneytraceModus; const aPI_PA_Bemerkung: string; const aPB_Nr: int64; const aPB_Version, aAngelegtVon, aHoneytraceID, aPB_PDF_Name: string; aPDF_DB_Ref: Integer; aProbenAnalyse: TProbenAnalyse);
  public
    type
      TPaPruefStatus = TPaPruefStatusPrim;
    constructor Create;
    destructor Destroy; override;
    procedure LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
    function SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aSafePAPIAnalyse_ID: Integer = 0): Integer;
    procedure LoeschePA_ID(aID: Integer);
    procedure LoeschePA_Nr(aPA_Nr: Integer);
    function SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
    procedure DoRepair(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
    class procedure StaticDoRepair(aAbDatum: TDateTime = 0); static;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    procedure FuelleProbenAnalyseByDB(aPI: int64; aULfd: integer; aProbenAnalyse: TProbenAnalyse; aProbenAnalyseFields: array of TProbenAnalyseFields);
    function HoleProbenAnalysePA_BemerkungDB(aPI: int64; aULfd: integer): string;
    procedure LadeProbenAnalysen(aPI: int64; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive);
    procedure LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
    procedure SortPruefDataset(const aIndexFieldName: string);
    procedure DoAbbruch(aObject: TObject);
    procedure PBtoPortal;
    {{
    Löscht die selektierten Daten aus mtPruef.
    Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
    Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
    }
    procedure AuswahlLoeschen;
    procedure LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
    procedure LadeEineProbe(const aPI: string);
    procedure ShowInfo(aOwner: TComponent; const aCaption: string = 'Info');
    procedure onDestroyFehlerForm(aSender: TObject);
    class procedure StaticEvalProbenAbschluss; static;
    procedure StaticPruefeMehrfachPI;
    procedure DoLadisProbenDuplikate(aAbDatum: TDateTime; aDoLadisProbenDuplikateFn: TLadisProbeDuplikateFn; aDoLadisProbenNullPiFn: TLadisProbeNullPiFn; aTraceAction, aNurInfo: Boolean);
    procedure DoLadisPruefsatzDuplikate(aAbDatum: TDateTime; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aDoLadisPruefsatzNullPiFn: TLadisPruefsatzNullPiFn; aTraceAction, aNurInfo: Boolean);
    procedure DelProbe(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    procedure DelPruefsatz(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
    procedure SaveProtokoll;
    procedure RepairProben(aNurPruefen: Boolean);
    procedure DelProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
    procedure DoProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer; const aPruefAuftragDruckPI: string; aMessageWin: THandle);
    procedure CopyPA_DB_ID(aQuellPA_ProbenanalysenListe, aZielPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
    procedure SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste); overload;
    procedure SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPI: int64; aSorted: Boolean = true); overload;
    function IstGenehmigt(aPI: int64; aUlfd: Integer; const aPB: string): Boolean;
    procedure DoPA_Nachtragen;
    class procedure StaticDoPA_Nachtragen; static;
    {{
    Es wird in der Datenbank die Routine „U_SafePA_RgNr“  aufgerufen,
    in der nach der Rechnungsnummer gesucht wird, die dann gegebenenfalls eingetragen wird.
    }
    procedure SetPA_RechnungsNr(aPA_Nr: Integer); overload;
    {{
    Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
    }
    procedure LadeEinePIausLadis(aPI: int64; aVonPA, aBisPA: integer; aUpdateMode, aMitProtokoll: Boolean);
    {{
    Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
    }
    procedure LadePIausLadis(aVonPI, aBisPI: int64; aVonPA, aBisPA: integer; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean);
    procedure PaInfo(aVonPA, aBisPA: integer; aEmptyDataset: Boolean = true);
    {{
    Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
    }
    class procedure StaticLadePIausLadis(aVonPI, aBisPI: int64; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean); static;
    function PAaendern(aNeuPA: Integer; aInfo: TStringList; aPI: int64; aULfd: TStringList): Boolean;
    procedure InitProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64); overload;
    procedure InitFromDB(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
    procedure InitFromListe(aProbenAnalyseListe, aQuellProbenAnalyseListe: TProbenAnalysenListe; aPI: int64);
    function HoneytraceModus(aPI: int64; aUlfd, aKundeNr, aAnalyseNr, aPA: Integer; const aPA_Bemerkung, aPB_Nr: string; aPDF_DB_Ref: Integer; out aNeuerSatz: Boolean): THoneytraceModus;
    procedure SpeicherProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe);
    {{
    Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
    }
    function GetPIPA_Bemerkung(const aPI: string; aPA: Integer): string;
    {{
    Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
    }
    class function StaticGetPIPA_Bemerkung(const aPI: string; aPA: Integer): string; static;
    {{
    Abgrenzung offener Prüfberichte
    }
    procedure DoWorkInProgress(aWorkInProgressList: TWorkInProgressList; aDatum: TDateTime; aClearList: Boolean = true);
    {{
    Abgrenzung offener Prüfberichte
    }
    class procedure StaticDoWorkInProgress(aWorkInProgressList: TWorkInProgressList; aDatum: TDateTime; aClearList: Boolean = true); static;
    property LadisDB: TLadisDB read fLadisDB;
    property ProbenListe: TProbenListe read fProbenListe;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property KundenListe: TKundenListe read fKundenListe;
    property AnalysenListe: TAnalysenListe read fAnalysenListe;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property Abbruch: Boolean read fAbbruch write SetAbbruch;
    property FehlerForm: TFehlerForm read fInfoForm;
    property ProbeManagerFehler: IFehler read fProbeManagerInfo;
    property ProtokollOrdner: string read GetProtokollOrdner;
    property SyncData: TSyncData read fSyncData write fSyncData;
    property ProbeData: TProbeData read fProbeData;
    property KundeEx: TKundeEx read fKundeEx write fKundeEx;
    property AnalyseDB: TAnalyseDB read fAnalyseDB write fAnalyseDB;
    property KonfigData: TKonfigData read fKonfigData;
  end;

implementation

uses Forms, Windows, SysUtils, JclStrings, uNummernliste, Sonstig, Calls,Inifiles,uEmail,
  uConvertDatum, DateUtils, uInfoTextManager, Math, Menus, System.IOUtils, NetzIO ,uEvalDB,
  Variants, uFehlerMemData, Dialogs, Data.Win.ADODB, uDatei, uPA_Nachtragen, uLafaktuTyp, Funktion,
  uKostenstelle, Data.FmtBcd, uPaket;

{
  ************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbeManagerInfo ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeManagerInfo.Init(aGrid: TJvDBUltimGrid);
var
  I: Integer;
begin
  aGrid.Options := aGrid.Options + [dgRowSelect] - [dgEditing];
  for I := 0 to aGrid.Columns.Count - 1
  do begin
    if((SameText(aGrid.Columns[i].FieldName,'ID'))
    or (SameText(aGrid.Columns[i].FieldName,'DB_ID'))
    or (SameText(aGrid.Columns[i].FieldName,'DateinameLangePB_PDF')))
    then begin
      aGrid.Columns[i].Visible := false;
      Continue;
    end;

    if(SameText(aGrid.Columns[i].FieldName,'NurDateinamePB_PDF'))
    then begin
      aGrid.Columns[i].Title.Caption := 'Datei';
      Continue;
    end;

    if(SameText(aGrid.Columns[i].FieldName,'Ok'))
    then aGrid.Columns[i].Title.Caption := 'Status';
  end;//for
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbeManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeManager.Create;
var
  s: string;
begin
  inherited Create;
  fLadisDB := TLadisDB.Create(nil);
  fSyncData := TSyncData.Create(nil);

  fProbenListe := TProbenListe.Create();
  fPruefsatzListe := TPruefsatzListe.Create();
  fKundenListe := TKundenListe.Create();
  fAnalysenListe := TAnalysenListe.Create();
  fProbeManagerInfo := TProbeManagerInfo.Create();
  fLaufendeProbenListe := TProbenListe.Create();
  fProbeData := TProbeData.Create(nil);
  fProtokoll := TStringList.Create();
  fCmpProtokoll := TStringList.Create();

  fGeloeschteProben := TStringList.Create();
  fGeloeschteProben.Sorted := true;
  fGeloeschteProben.Duplicates := TDuplicates.dupIgnore;

  fGeloeschtePruefsaetze := TStringList.Create();
  fGeloeschtePruefsaetze.Sorted := true;
  fGeloeschtePruefsaetze.Duplicates := TDuplicates.dupIgnore;

  s := ExtractFilePath(ParamStr(0)) +'Faktu-PA-Check';
  ForceDirectories(s);

  fFaktuProtokoll := TProtokoll.Create( s
                                       ,'Faktu-PA-Check'
                                       ,'.prot' // Prot-Datei-Extension
                                       ,360 // TageZurueck
                                       , 100000 // MaxProtZeilen
                                       ,uqfTag
                                       ,' --- Start-Faktu-PA-Check' // HeaderSuffix,
                                       ,' --- End-Faktu-PA-Check' // FooterSuffix
                                       ,TEmail.TEmailTyp.FaktuPaCheck
                                       ,'Fehler bei Faktu-PA-Check');
  fKundeEx := TKundeEx.Create(Main.CurrentConString);
  fAnalyseDB := TAnalyseDB.Create();
  fKonfigData := TKonfigData.Create(nil);
  fKonfigData.LadeKonfig();
end;

destructor TProbeManager.Destroy;
begin
  FreeAndNil(fKonfigData);
  FreeAndNil(fAnalyseDB);
  FreeAndNil(fKundeEx);
  FreeAndNil(fFaktuProtokoll);
  FreeAndNil(fSyncData);
  FreeAndNil(fGeloeschtePruefsaetze);
  FreeAndNil(fGeloeschteProben);
  FreeAndNil(fCmpProtokoll);
  FreeAndNil(fProtokoll);
  FreeAndNil(fProbeData);
  FreeAndNil(fLaufendeProbenListe);
  fProbeManagerInfo := nil;
  if Assigned(fInfoForm)
  then fInfoForm.Free;
  FreeAndNil(fAnalysenListe);
  FreeAndNil(fKundenListe);
  FreeAndNil(fPruefsatzListe);
  FreeAndNil(fProbenListe);
  FreeAndNil(fLadisDB);
  inherited Destroy;
end;

procedure TProbeManager.AddProtokoll(const aText: string; aAllowDups: Boolean = false);
begin
  if(Trim(aText) <> '')
  and(aAllowDups or(fCmpProtokoll.IndexOf(aText) = -1))
  then begin
    fProtokoll.Add(aText);
    fCmpProtokoll.Add(aText);
  end;
end;

{{
Löscht die selektierten Daten aus mtPruef.
Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
}
procedure TProbeManager.AuswahlLoeschen;
var
  mProcLevelID,
  mLoopLevelID : integer;
  mPrtSuchSatz: TPruefSatz;
  mPiListe: TStringList;
  mPbListe: TStringList;
  mKundeNrListe: TStringList;
  mKundeNameListe: TStringList;
  mPaNrListe: TStringList;
  mPBDatumListe: TStringList;
  mAnalyseNrListe: TStringList;
  mAnalyseNameListe: TStringList;
  mLoeschListe: TStringList;
  mPiText: string;
  mPI: Int64;
  mPB: Int64;
  mPA: integer;
  mKundeNr: Integer;
  mKundeName: string;
  mPB_Datum: TDateTime;
  mPB_DatumText: string;
  mAnalyseNr: integer;
  mAnalyseName: string;
  mUlfd: integer;
  mIndex: Integer;
begin
  if LadisDB.mtPruef.IsEmpty
  then exit;

  mLoeschListe:= TStringList.Create;

  mPiListe:= TStringList.Create;
  mPiListe.Duplicates := TDuplicates.dupIgnore;
  mPiListe.Sorted := true;
  mLoeschListe.AddObject('PI', mPiListe);

  mPbListe:= TStringList.Create;
  mPbListe.Duplicates := TDuplicates.dupIgnore;
  mPbListe.Sorted := true;
  mLoeschListe.AddObject('PB', mPbListe);

  mPBDatumListe:= TStringList.Create;
  mPBDatumListe.Duplicates := TDuplicates.dupIgnore;
  mPBDatumListe.Sorted := true;
  mLoeschListe.AddObject('PB-Datum', mPBDatumListe);

  mKundeNrListe:= TStringList.Create;
  mKundeNrListe.Duplicates := TDuplicates.dupIgnore;
  mKundeNrListe.Sorted := true;
  mLoeschListe.AddObject('Kunde-Nr', mKundeNrListe);

  mKundeNameListe:= TStringList.Create;
  mKundeNameListe.Duplicates := TDuplicates.dupIgnore;
  mKundeNameListe.Sorted := true;
  mLoeschListe.AddObject('Kunde-Name', mKundeNameListe);

  mPaNrListe:= TStringList.Create;
  mPaNrListe.Duplicates := TDuplicates.dupIgnore;
  mPaNrListe.Sorted := true;
  mLoeschListe.AddObject('PA', mPaNrListe);

  mAnalyseNrListe:= TStringList.Create;
  mAnalyseNrListe.Duplicates := TDuplicates.dupIgnore;
  mAnalyseNrListe.Sorted := true;
  mLoeschListe.AddObject('Analyse-Nr', mAnalyseNrListe);

  mAnalyseNameListe:= TStringList.Create;
  mAnalyseNameListe.Duplicates := TDuplicates.dupIgnore;
  mAnalyseNameListe.Sorted := true;
  mLoeschListe.AddObject('Analyse-Name', mAnalyseNameListe);

  PruefsatzListe.SortPI_ULfd;
  mProcLevelID := LadisDB.mtPruef.FieldByName('ID').AsInteger;
  LadisDB.mtPruef.DisableControls;
  try
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      if (LadisDB.mtPruef.FieldByName('Ok').AsInteger = 1)
      then begin
        mPrtSuchSatz := PruefsatzListe.FindPI_Ulfd( LadisDB.mtPruefPI.AsString,
                                                    LadisDB.mtPruefUlfd.AsInteger,
                                                    true // Ist sortiert
                                                    );
        mPI:= LadisDB.mtPruefPI.AsLargeInt;
        mPiText:= IntToStr(LadisDB.mtPruefPI.AsLargeInt);
        mUlfd:=LadisDB.mtPruefUlfd.AsInteger;
        mPB:= LadisDB.mtPruefPbNr.AsLargeInt;
        mPA:= LadisDB.mtPruefPaNr.AsInteger;
        mKundeNr:= LadisDB.mtPruefKundeNummer.AsInteger;
        mKundeName:= LadisDB.mtPruefKundeName1.AsString;
        mPB_Datum:= LadisDB.mtPruefPB_Datum.AsDateTime;
        mPB_DatumText:= LadisDB.mtPruefPB_Datum.AsString;
        mAnalyseNr:= LadisDB.mtPruefAnalyseart.AsInteger;
        mAnalyseName:= LadisDB.mtPruefAnalyseName.AsString;

        LadisDB.mtPruef.Delete;
        // Der Datensatz mit "PI;Ulfd" ist aus mtPruef gelöscht worden
        // Dataset-Cursor merken
        mLoopLevelID := LadisDB.mtPruef.FieldByName('ID').AsInteger;

//        // Prüfen, ob es noch weitere Datensätze mit der PI gibt.
//        if not LadisDB.mtPruef.Locate('PI',mPI,[])
//        then mPiListe.Add(IntToStr(mPI));
//
//        // Prüfen, ob es noch weitere Datensätze mit dem PB gibt.
//        if not LadisDB.mtPruef.Locate('PBNr',mPB,[])
//        then mPbListe.Add(IntToStr(mPB));
//
//        // Prüfen, ob es noch weitere Datensätze mit der PA gibt.
//        if not LadisDB.mtPruef.Locate('PaNr',mPA,[])
//        then mPaNrListe.Add(IntToStr(mPA));
//
//        // Prüfen, ob es noch weitere Datensätze mit der Kunden-Nr gibt.
//        if not LadisDB.mtPruef.Locate('KundeNummer',mKundeNr,[])
//        then begin
//          mKundeNrListe.Add(IntToStr(mKundeNr));
//          mKundeNameListe.Add(mKundeName);
//        end;
//
//        // Prüfen, ob es noch weitere Datensätze mit der Analysen-Nr gibt.
//        if not LadisDB.mtPruef.Locate('Analyseart',mAnalyseNr,[])
//        then begin
//          mAnalyseNrListe.Add(IntToStr(mAnalyseNr));
//          mAnalyseNameListe.Add(mAnalyseName);
//        end;
//
//        // Prüfen, ob es noch weitere Datensätze mit dem PB-Datum gibt.
//        if not LadisDB.mtPruef.Locate('PB_Datum',mPB_Datum,[])
//        then mPBDatumListe.Add(mPB_DatumText);

        LadisDB.mtPruef.Locate('ID',mLoopLevelID,[]);
      end
      else LadisDB.mtPruef.Next;
    end;//while
    LadisDB.mtPruef.Locate('ID',mProcLevelID,[]);
    PostMessage(MsgWin, cOnPruefauftragGeloescht, Integer(mLoeschListe),0);
    Application.ProcessMessages;
  finally
    mPiListe.Free;
    mPbListe.Free;
    mKundeNrListe.Free;
    mKundeNameListe.Free;
    mPaNrListe.Free;
    mPBDatumListe.Free;
    mAnalyseNrListe.Free;
    mAnalyseNameListe.Free;
    mLoeschListe.Free;
    LadisDB.mtPruef.EnableControls;
  end;
end;

procedure TProbeManager.CopyPA_DB_ID(aQuellPA_ProbenanalysenListe, aZielPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
var
  mPaKundeUniqueListe: TStringlist;
  i, mPaNr, mKundeNr: integer;
  mProbenAnalysePA_Ptr : IProbenAnalysePA;
  mSuchListe: TProbenAnalysePA_Liste;
  j: Integer;
  mID: integer;
  mSuchIndex: Integer;
  //----
  procedure ExtractKundeNr(const aPaKundeNrStr: string ; var aPaNr, aKundeNr: integer);
  var
    mSplit: TStringlist;
  begin
    mSplit:= TStringlist.Create;
    try
      mSplit.Delimiter := ';';
      mSplit.DelimitedText := aPaKundeNrStr;
      aPaNr := StrToInt(mSplit[0]);
      aKundeNr := StrToInt(mSplit[1]);
    finally
      mSplit.Free;
    end;
  end;
  //----
begin
  for I := 0 to aQuellPA_ProbenanalysenListe.Count - 1
  do begin
//    mProbenAnalysePA_Ptr := TProbenAnalysePA(aQuellPA_ProbenanalysenListe,[i]);

  end;//for
//  mSuchListe:= TProbenAnalysePA_Liste.Create;
//  mPaKundeUniqueListe:= TStringlist.Create;
//  try
//    mPaKundeUniqueListe.Sorted := true;
//    mPaKundeUniqueListe.Duplicates := TDuplicates.dupIgnore;
//    // Alle Kunden und PA in die Stringliste mPaKundeUniqueListe kopieren.
//    // Doppelte Einträge werden nicht zugelassen.
//    for I := 0 to aQuellPA_ProbenanalysenListe.Count - 1
//    do mPaKundeUniqueListe.Add(Format('%d;%d',[aQuellPA_ProbenanalysenListe[i].PA,
//                                               aQuellPA_ProbenanalysenListe[i].KundeNr]));
//
//    aQuellPA_ProbenanalysenListe.Sort_PA_KundeNr;
//    aZielPA_ProbenanalysenListe.Sort_PA_KundeNr;
//    for I := 0 to mPaKundeUniqueListe.Count - 1
//    do begin
//      ExtractKundeNr(mPaKundeUniqueListe[i],mPaNr, mKundeNr);
//      mSuchListe.Clear;
//      if aQuellPA_ProbenanalysenListe.FindPK(mPaNr,
//                                             mKundeNr,
//                                             mSuchListe,
//                                             true // ist sortiert
//                                            )
//      then begin
//        mID := mSuchListe.First.ID;
//        mSuchListe.Clear;
//        if aZielPA_ProbenanalysenListe.FindPK(mPaNr,
//                                              mKundeNr,
//                                              mSuchListe,
//                                              true // ist sortiert
//                                             )
//        then begin
//          for j := 0 to mSuchListe.Count - 1
//          do begin
//            mSuchIndex := aZielPA_ProbenanalysenListe.IndexOf(mSuchListe[j]);
//
//            if(mSuchIndex > -1)
//            then aZielPA_ProbenanalysenListe[mSuchIndex].ID := mID;
//          end;//for
//        end;//if
//      end;//if
//    end;//for
//  finally
//    mSuchListe.Free;
//    mPaKundeUniqueListe.Free;
//  end;
end;

procedure TProbeManager.DelProbe(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
var
  mProbensatz : ProbenType;
  mPrArr: PruefArraySatznrType;
  mPi64: Int64;
  i: integer;
  s: string;
begin
  mProbensatz := aProbe.LadisProbe;
  s := aProbe.GetPI;
  Clear(mPrArr, Sizeof(mPrArr));

  for i := 1 to MaxPruefAuftrag
  do begin
    if (mProbensatz.PruefAuftrag[i].Art > 0)
    then mPrArr[i] := PruefVz.ReadStr(GetPruefKey(mProbensatz.PiDat, mProbensatz.PiLfd, i));
  end; //for

  if (aProbe.MonatJahr > 0)
  then begin
    OpenArchiv(aProbe.MonatJahr);
    try
      DelArchiv(aProbe.SatzNr, mProbensatz, mPrArr);
    finally
      CloseArchiv();
    end;
  end
  else DelOffen(aProbe.SatzNr, mProbensatz, mPrArr);

  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then AddProtokoll( Format('Datei: "%s" -> Probe gelöscht - Null-PI - Satz-Nr: %d',[aProbe.Datei,aProbe.SatzNr])
                    ,true // Doppelten Eintrag zulassen
                    )
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then AddProtokoll( Format('Datei: "%s" -> Probe gelöscht - PI %s ist mehrfach vorhanden! Satz-Nr: %d',[aProbe.Datei,aProbe.GetPI,aProbe.SatzNr])
                    ,true // Doppelten Eintrag zulassen
                    );
end;

procedure TProbeManager.DelProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
const
  cNichtAktiv = 0;
var
  i: Integer;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
begin
  if(aPA_ProbenanalysenListe.Count <= 0)
  then exit;

  for I := 0 to aPA_ProbenanalysenListe.Count - 1
  do begin
    mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_ProbenanalysenListe[i]);
    fProbeData.LoescheSafePAPIAnalyse_PI_Ulfd(IntToStr(mProbenAnalysePA_Ptr.PI),
                                              mProbenAnalysePA_Ptr.ULfd)
  end;//for

 fProbeData.qrPA_MD.Close;
end;

procedure TProbeManager.DelPruefsatz(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
var
  mProbensatz : ProbenType;
  mPrArr: PruefArraySatznrType;
  mPi64: Int64;
  i: integer;
  s : string;
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then s := Format('Datei: "%s" -> Prüfsatz war ungültig und wurde gelöscht -> PI %s und Ulfd %d - Satz-Nr: %d',
                             [aPruefsatz.Datei,
                              aPruefsatz.GetPI,
                              aPruefsatz.LadisPruefsatz.Ulfd,
                              aPruefsatz.SatzNr
                             ])
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then s := Format('Datei: "%s" -> Prüfsatz gelöscht -> Datensatz mit PI %s und Ulfd %d war mehrfach vorhanden! - Satz-Nr: %d',
                             [aPruefsatz.Datei,
                              aPruefsatz.GetPI,
                              aPruefsatz.LadisPruefsatz.Ulfd,
                              aPruefsatz.SatzNr
                             ]);

  aPruefSatz.LoeschePruefsatz();
  AddProtokoll(s,
               true // Doppelten Eintrag zulassen
               );
end;

procedure TProbeManager.DoAbbruch(aObject: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then Abbruch := true;
end;

procedure TProbeManager.DoLadisProbenDuplikate(aAbDatum: TDateTime; aDoLadisProbenDuplikateFn: TLadisProbeDuplikateFn; aDoLadisProbenNullPiFn: TLadisProbeNullPiFn; aTraceAction, aNurInfo: Boolean);
var
  i: Integer;
  mSuchListe: TProbenListe;
  mPiListe: TStringlist;
  mPi64: Int64;
  mSuchListeMin: integer;
begin
  fProbenListe.NurLaufende := false;
  fProbenListe.MitInfo := false;
  fProbenListe.Clear;
  fProbenListe.FuelleAusLadis(aAbDatum, now);

  if(fProbenListe.Count < 2)
  then exit;

  if(aNurInfo)
  // Wenn der Modus "nur Info" ist, müssen Datensätze in der Suchliste sein.
  then mSuchListeMin := 0
  // Wenn der Modus nicht „nur Info“ ist, werden die Datensätze in der Suchliste miteinander auf Duplikate geprüft.
  // Daher muss mehr als ein Datensatz vorhanden sein.
  else mSuchListeMin := 1;

  mPiListe:= TStringlist.Create;
  mSuchListe := TProbenListe.Create();
  try
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    mPiListe.Sorted := true;

    fProbenListe.Sort(TProbenListe.TSortPi.Create);
    for I := 0 to fProbenListe.Count - 1
    do begin
      TryStrToInt64(fProbenListe[i].GetPI, mPI64);
      if(mPi64 <= 0)
      then begin
        if aTraceAction
        then aDoLadisProbenNullPiFn(fProbenListe[i], TLadisActionContext.lacNullPI)
        else aDoLadisProbenNullPiFn(fProbenListe[i], TLadisActionContext.lacOhne);

        Continue;
      end;//if

      mPiListe.Add(fProbenListe[i].GetPI);
    end;//for

    for I := 0 to mPiListe.Count - 1
    do begin
      mSuchListe.Clear;
      fProbenListe.FindPI(mPiListe[i], mSuchListe, true);

      if(mSuchListe.Count < 2)
      then continue;

      while(mSuchListe.Count > mSuchListeMin)
      do begin
        if aTraceAction
        then aDoLadisProbenDuplikateFn(mSuchListe[0], TLadisActionContext.lacDuplikat)
        else aDoLadisProbenDuplikateFn(mSuchListe[0], TLadisActionContext.lacOhne);

        fProbenListe.Remove(mSuchListe[0]);
        mSuchListe.Delete(0);
      end;//if
    end;//for
  finally
    mPiListe.Free;
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.DoLadisPruefsatzDuplikate(aAbDatum: TDateTime; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aDoLadisPruefsatzNullPiFn: TLadisPruefsatzNullPiFn; aTraceAction, aNurInfo: Boolean);
var
  i: Integer;
  mSuchListe: TPruefsatzListe;
  mTmpListePtr: TPruefsatzListe;
  mPruefsatzListe: TStringlist;
  mPruefsatzLaufendListe: TPruefsatzListe;
  mPruefsatzArchivListe: TPruefsatzListe;
  mPruefsatzZeile: TStringlist;
  mPi64: Int64;
  mSuchListeMin: integer;
  mFound: Boolean;
  mPruefSatzPtr: TPruefsatz;
  mPruefKey: AnsiString;
  mSatzNr: Integer;
begin
  fPruefsatzListe.NurLaufende := false;
  fPruefsatzListe.MitInfo := false;
  fPruefsatzListe.Clear;
  fPruefsatzListe.FuelleAusLadis(aAbDatum, now);

  if(fPruefsatzListe.Count < 2)
  then exit;

  if(aNurInfo)
  // Wenn der Modus "nur Info" ist, müssen Datensätze in der Suchliste sein.
  then mSuchListeMin := 0
  // Wenn der Modus nicht „nur Info“ ist, werden die Datensätze in der Suchliste miteinander auf Duplikate geprüft.
  // Daher muss mehr als ein Datensatz vorhanden sein.
  else mSuchListeMin := 1;

  mPruefsatzListe:= TStringlist.Create;
  mPruefsatzZeile:= TStringlist.Create;
  mPruefsatzLaufendListe:= TPruefsatzListe.Create;
  mPruefsatzArchivListe:= TPruefsatzListe.Create;
  mSuchListe := TPruefsatzListe.Create();
  try
    mPruefsatzListe.Duplicates := TDuplicates.dupIgnore;
    mPruefsatzListe.Sorted := true;
    mPruefsatzZeile.Delimiter := ';';

    // Ungültige löschen
    for I := 0 to fPruefsatzListe.Count - 1
    do begin
      TryStrToInt64(fPruefsatzListe[i].GetPI, mPI64);
      if((mPi64 <= 0)
      or (fPruefsatzListe[i].LadisPruefsatz.ULfd <= 0))
      then begin
        if aTraceAction
        then aDoLadisPruefsatzNullPiFn(fPruefsatzListe[i], TLadisActionContext.lacNullPI)
        else aDoLadisPruefsatzNullPiFn(fPruefsatzListe[i], TLadisActionContext.lacOhne);

        Continue;
      end;//if

      mPruefsatzListe.Add(fPruefsatzListe[i].GetPI+';'+IntToStr(fPruefsatzListe[i].LadisPruefsatz.ULfd));
    end;//for

    fPruefsatzListe.Sort(TPruefsatzListe.TSortUlfd.Create);
    while (mPruefsatzListe.Count > 0)
    do begin
      try
        mSuchListe.Clear;
        mPruefsatzZeile.DelimitedText := mPruefsatzListe[0];
        fPruefsatzListe.FindPI_Ulfd(mPruefsatzZeile[0], // PI
                                    StrToInt(mPruefsatzZeile[1]), // Ulfd
                                    mSuchListe,
                                    true // ist sortiert
                                    );

        if(mSuchListe.Count < 2)
        then continue;

        mPruefsatzLaufendListe.Clear;
        mSuchListe.ExtractLaufend(mPruefsatzLaufendListe);

        mPruefsatzArchivListe.Clear;
        mSuchListe.ExtractArchiv(mPruefsatzArchivListe);

        if((mPruefsatzArchivListe.Count > 0)
        and(mPruefsatzLaufendListe.count > 0))
        then begin
          // Alle aus der Archiv-Liste
          DoLadisPruefsatzDuplikatePrim(mPruefsatzArchivListe,
                                        aDoLadisPruefsatzDuplikateFn,
                                        aTraceAction,
                                        0 // mSuchListeMin
                                        );
          // Alle bis mSuchListeMin aus der Laufend-Liste
          DoLadisPruefsatzDuplikatePrim(mPruefsatzLaufendListe,
                                        aDoLadisPruefsatzDuplikateFn,
                                        aTraceAction,
                                        mSuchListeMin
                                        );
        end
        else if((mPruefsatzArchivListe.Count > 0)
        and     (mPruefsatzLaufendListe.Count <= 0))
        then begin
          // Alle bis mSuchListeMin aus der Archiv-Liste
          DoLadisPruefsatzDuplikatePrim(mPruefsatzArchivListe,
                                        aDoLadisPruefsatzDuplikateFn,
                                        aTraceAction,
                                        mSuchListeMin
                                        );

        end
        // Alle bis mSuchListeMin aus der Laufend-Liste
        else DoLadisPruefsatzDuplikatePrim( mPruefsatzLaufendListe,
                                            aDoLadisPruefsatzDuplikateFn,
                                            aTraceAction,
                                            mSuchListeMin
                                            );
      finally
        mPruefsatzListe.Delete(0);
      end;

      if(mPruefsatzLaufendListe.Count > 0)
      then mTmpListePtr := mPruefsatzLaufendListe
      else mTmpListePtr := mPruefsatzArchivListe;

      for I := 0 to mTmpListePtr.Count - 1
      do begin
        mPruefSatzPtr := mTmpListePtr[i];
        mPruefKey := mPruefSatzPtr.PruefKey;
        mSatzNr := mPruefSatzPtr.SatzNr;

        if mPruefSatzPtr.Laufend
        then begin
          PruefVz.FirstStr(mPruefKey,
                           mSatzNr,
                           mFound);
          if not mFound
          then PruefVz.InsertStr(mPruefKey,
                                 mSatzNr);
        end else
        begin
          OpenArchiv(mPruefSatzPtr.MonatJahr);
          try
            ArPruefVz.FirstStr(mPruefKey,
                               mSatzNr,
                               mFound);
            if not mFound
            then ArPruefVz.InsertStr(mPruefKey,
                                      mSatzNr);
          finally
            CloseArchiv;
          end;
        end;//if
      end;//for
    end;//while

  finally
    mPruefsatzLaufendListe.Free;
    mPruefsatzArchivListe.Free;
    mPruefsatzZeile.Free;
    mPruefsatzListe.Free;
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.DoLadisPruefsatzDuplikatePrim(aPruefsatzListe: TPruefsatzListe; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aTraceAction: Boolean; aSuchListeMin: Integer);
begin
  while (aPruefsatzListe.Count > aSuchListeMin)
  do begin
    if aTraceAction
    then aDoLadisPruefsatzDuplikateFn(aPruefsatzListe[0], TLadisActionContext.lacDuplikat)
    else aDoLadisPruefsatzDuplikateFn(aPruefsatzListe[0], TLadisActionContext.lacOhne);

    aPruefsatzListe.Delete(0);
  end;//while
end;

procedure TProbeManager.DoPA_Nachtragen;
var
  mPA_NachtragenForm: TPA_NachtragenForm;
begin
  mPA_NachtragenForm := TPA_NachtragenForm.Create(Application);
  mPA_NachtragenForm.ProbeManager := self;
  mPA_NachtragenForm.ShowModal;
end;

procedure TProbeManager.DoProbenAnalysenPA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer; const aPruefAuftragDruckPI: string; aMessageWin: THandle);
const
  cNichtAktiv = 0;
  cAktiv = 1;
var
  mMasterID,I: Integer;
  mCmpPI: int64;
  mDruckPI: int64;
  mProbenAnalysePA: TProbenAnalysePA;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  mPaNr,mAnalyseNr: integer;
  mPA_Bemerkung,mPiNr: string;
  mPA_FindList: TProbenAnalysenListe;
  mExtraPA_List: TProbenAnalysenListe;
  mPA_Liste: TStringList;
  mMasterID_Liste: TStringList;
  mPA_Version: integer;
  j: Integer;
  mNeu: Boolean;
begin
  if(aPA_ProbenanalysenListe.Count <= 0)
  then begin
    PostMessage(MsgWin,cPA_ProbenAnalysen,0,0);
    exit;
  end;

  TryStrToInt64(aPruefAuftragDruckPI, mDruckPI);
  mNeu := false;
  mCmpPI := -1;
  mMasterID_Liste:= TStringList.Create;
  mPA_Liste:= TStringList.Create;
  mPA_FindList := TProbenAnalysenListe.Create();
  mExtraPA_List := TProbenAnalysenListe.Create();
  try
    // PA-Nummern einmal in die Liste aufnehmen.
    mPA_Liste.Sorted := true;
    mPA_Liste.Duplicates := TDuplicates.dupIgnore;
    aPA_ProbenanalysenListe.Sort_PI_PA;
    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do begin
      if(aPA_ProbenanalysenListe[i].AltPA <> aPA_ProbenanalysenListe[i].PA)
      then begin
        mPaNr := aPA_ProbenanalysenListe[i].AltPA;
        // Gibt es den PA mit der Druck-PI nochmal in der Liste?
        if not aPA_ProbenanalysenListe.FindPI_PA(mDruckPI,
                                                 mPaNr,
                                                 mPA_FindList,
                                                 true // sorted
                                                 )
        then begin
          // Es gibt den PA mit der Druck-PI NICHT nochmal in der Liste.
          // Prüfen, ob es den PA in einer anderen PI gibt.
          fProbeData.LadePA_MD_PA_Status(mPaNr, cAktiv);
          fProbeData.qrPA_MD.First;
          while not fProbeData.qrPA_MD.Eof
          do begin
            if (fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt <> mDruckPI)
            and (not aPA_ProbenanalysenListe.FindPI_Ulfd(fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt,
                                                         fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                                         mPA_FindList))
            and (not mExtraPA_List.FindPI_Ulfd(fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt,
                                               fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                               mPA_FindList))
            then begin
              // Es gibt den PA noch in einer anderen PI
              mProbenAnalysePA:= TProbenAnalysePA.Create(mPaNr,
                                                         fProbeData.qrPA_MD.FieldByName('PiNr').AsLargeInt,
                                                         fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                                         fProbeData.qrPA_MD.FieldByName('Analyseart').AsInteger,
                                                         fProbeData.qrPA_MD.FieldByName('Kundennummer').AsInteger
                                                        );
              mProbenAnalysePA.PIPABemerkung := fProbeData.qrPA_MD.FieldByName('PIPABemerkung').AsString;
              mExtraPA_List.Add(mProbenAnalysePA);
              mPA_Liste.Add(IntToStr(mPaNr));
            end;//if
            fProbeData.qrPA_MD.Next;
          end;//while
          fProbeData.qrPA_MD.Close;
          mPA_Liste.Add(IntToStr(mPaNr));
        end
        else mPA_Liste.Add(IntToStr(aPA_ProbenanalysenListe[i].PA));
      end;
      mPA_Liste.Add(IntToStr(aPA_ProbenanalysenListe[i].PA));
    end;//for

    aPA_ProbenanalysenListe.AddRange(mExtraPA_List);

    for I := 0 to mPA_Liste.Count - 1
    do begin
      mPaNr := StrToInt(mPA_Liste[i]);
      mMasterID_Liste.Clear;
      fProbeData.LadePA_MD_PA_Status(mPaNr, cAktiv);
      fProbeData.qrPA_MD.First;
      while not fProbeData.qrPA_MD.Eof
      do begin
        if (mMasterID_Liste.IndexOf(fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsString) < 0)
        then begin
          mMasterID_Liste.Add(fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsString);
          fProbeData.SetPA_Active(cNichtAktiv,
                                  fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsInteger);
        end;//if

        fProbeData.qrPA_MD.Next;
      end;//while
    end;//for

    aPA_ProbenanalysenListe.Sort_PA_KundeNr;
    // Liste mit den PA-Nummern abarbeiten
    for I := 0 to mPA_Liste.Count - 1
    do begin
      mPaNr := StrToInt(mPA_Liste[i]);
      mPA_FindList.Clear;
      if aPA_ProbenanalysenListe.FindPA(mPaNr,
                                        mPA_FindList,
                                        true // aSorted
                                        )
      then begin
        for j := 0 to mPA_FindList.Count - 1
        do begin
          mProbenAnalysePA_Ptr := TProbenAnalysePA(mPA_FindList[j]);
          if(mCmpPI <> mProbenAnalysePA_Ptr.PI)
          then begin
            // Lade alle Daten aus der Tabelle ProbenAnalyse mit der PI -> mProbenAnalysePA_Ptr.PI
            fProbeData.LadeProbenAnalysePI(mProbenAnalysePA_Ptr.PI,
                                          [], // Keine PDF- oder Json-Daten laden
                                          [THoneytraceActive.htaAktiv]
                                          );
            fProbeData.LadePA_MD_PI(IntToStr(mProbenAnalysePA_Ptr.PI));
            mCmpPI  := mProbenAnalysePA_Ptr.PI
          end;//if

          if fProbeData.qrProbenAnalyse.Locate('PI;PA',
                                               VarArrayOf([mProbenAnalysePA_Ptr.PI,
                                                           mProbenAnalysePA_Ptr.PA
                                                          ]),[])
          then mPA_Bemerkung := fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString
          else mPA_Bemerkung := mProbenAnalysePA_Ptr.PIPABemerkung;

          // Erster?
          if(j = 0)
          then begin
            mPA_Version := ProbeData.GetMaxVersion(mPaNr) + 1;
            // Alle aktiven Datensätze des PAs laden
            mMasterID := 0;

            if fProbeData.LadePA_PaNr_isActive(mProbenAnalysePA_Ptr.PA,cAktiv)
            then mMasterID := fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger;

            mNeu := (mMasterID = 0);
          end;//if

          // Master-Daten für den PA speichern
          if(mMasterID = 0)
          or(    (fProbeData.qrPA_Master.FieldByName('PAVersion').AsInteger > 0)
             and (mPA_Version > fProbeData.qrPA_Master.FieldByName('PAVersion').AsInteger))
          then mMasterID := fProbeData.SpeicherPA(mProbenAnalysePA_Ptr.PA,
                                                  mPA_Version,
                                                  mProbenAnalysePA_Ptr.KundeNr,
                                                  Now, // aCreatedOn
                                                  1, // aIsActive
                                                  mProbenAnalysePA_Ptr.RechnungNr,
                                                  aAnwenderNr, // aCreatedByID: Integer;
                                                  mProbenAnalysePA_Ptr.PA_Bemerkung,
                                                  mMasterID);

          if mNeu
          then begin
            TryStrToInt(mProbenAnalysePA_Ptr.Analyse, mAnalyseNr);
            // Detail anlegen
            fProbeData.SpeicherPA_PI_Analyse(mMasterID,
                                             IntToStr(mProbenAnalysePA_Ptr.PI),
                                             mPA_Bemerkung,
                                             mProbenAnalysePA_Ptr.ULfd,
                                             mAnalyseNr);
          end;//if
        end;//for
      end;//if
    end;//for
    fProbeData.qrProbenAnalyse.Close;
    fProbeData.qrPA_Master.Close;
    fProbeData.qrPA_MD.Close;
  finally
    mExtraPA_List.Free;
    mMasterID_Liste.Free;
    mPA_Liste.Free;
    mPA_FindList.Free;
  end;

  PostMessage(aMessageWin,cPA_ProbenAnalysen,0,0);
end;

procedure TProbeManager.DoRepair(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
var
  i: integer;
  s : string;
begin
//  fProtokoll.Clear;
//  ForceDirectories(ProtokollOrdner);
//  s := TDatei.StaticUniqueFileName(ProtokollOrdner,cProtokollDatei, cProtokollDateiExt,uqfTag);
//
//  if(FileExist(s))
//  then fCmpProtokoll.LoadFromFile(s);
//
//  fProbeData.LadeProbenDupAllRows(aAbDatum);
//  fProbeData.LadeProbenPruefauftrgaDupAllRows(aAbDatum);
//  fProbeData.LadePruefDupAllRows(aAbDatum);
//
//  if(aNurInfo)
//  then begin
//    fProbeData.qrProbeDup.First;
//    while not fProbeData.qrProbeDup.Eof
//    do begin
//      try
//        AddProtokoll(Format('Probe -> PI %s --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
//                              [fProbeData.qrProbeDup.FieldByName('PiNr').AsString,
//                               fProbeData.qrProbeDup.FieldByName('REC_ID').AsInteger]));
//      finally
//        fProbeData.qrProbeDup.Next;
//      end;
//    end;//while
//
//    fProbeData.qrProbepruefAuftragDup.First;
//    while not fProbeData.qrProbepruefAuftragDup.Eof
//    do begin
//      try
//        AddProtokoll(Format('Probe-Prüfauftrag -> PI %s P_Ulfd %d --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
//                              [fProbeData.qrProbepruefAuftragDup.FieldByName('PiNr').AsString,
//                               fProbeData.qrProbepruefAuftragDup.FieldByName('P_Ulfd').AsInteger,
//                               fProbeData.qrProbepruefAuftragDup.FieldByName('REC_ID').AsInteger]));
//
//      finally
//        fProbeData.qrProbepruefAuftragDup.Next;
//      end;
//    end;//while
//
//    fProbeData.qrPruefDup.First;
//    while not fProbeData.qrPruefDup.Eof
//    do begin
//      try
//        AddProtokoll(Format('Prüf -> PI %s Ulfd %d --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
//                              [fProbeData.qrPruefDup.FieldByName('PiNr').AsString,
//                               fProbeData.qrPruefDup.FieldByName('Ulfd').AsInteger,
//                               fProbeData.qrPruefDup.FieldByName('REC_ID').AsInteger]));
//
//      finally
//        fProbeData.qrPruefDup.Next;
//      end;
//    end;//while
//
//    DoLadisProbenDuplikate(aAbDatum,
//                           //TLadisProbenDuplikateFn
//                           DupProbeInfo,
//                           //TLadisProbenNullPiFn
//                           DupProbeInfo,
//                           aTraceAction,
//                           aNurInfo
//                           );
//
//    DoLadisPruefsatzDuplikate( aAbDatum,
//                               //TLadisPruefsatzDuplikateFn
//                               DupPruefsatzInfo,
//                               //TTLadisPruefsatzNullPiFn
//                               DupPruefsatzInfo,
//                               aTraceAction,
//                               aNurInfo
//                               );
//    RepairProben(true {Änderungen nicht speichern} );
//  end else
//  begin
//    // Loesche DB-Duplikate
//    fProbeData.LoescheProbenDuplikate(aAbDatum,
//                                      // TAfterDelDup
//                                      procedure(aDelProc: TADOStoredProc)
//                                      begin
//                                        fProbeData.qrProbeDup.First;
//                                        while not fProbeData.qrProbeDup.Eof
//                                        do begin
//                                          try
//                                            if(aDelProc.Locate('Rec_ID',fProbeData.qrProbeDup.FieldByName('Rec_ID').AsInteger,[]))
//                                            then continue;
//
//                                            AddProtokoll(Format('Probe -> DB-Datensatz wurde gelöscht! PI %s war mehrfach vorhanden. - Rec_ID %d',
//                                                               [fProbeData.qrProbeDup.FieldByName('PiNr').AsString,
//                                                                fProbeData.qrProbeDup.FieldByName('REC_ID').AsInteger]));
//                                          finally
//                                            fProbeData.qrProbeDup.Next;
//                                          end;
//                                        end;//while
//                                      end
//                                      );
//
//    fProbeData.LoescheProbePruefauftragDuplikate( aAbDatum,
//                                                  // TAfterDelDup
//                                                  procedure(aDelProc: TADOStoredProc)
//                                                  begin
//                                                    fProbeData.qrProbepruefAuftragDup.First;
//                                                    while not fProbeData.qrProbepruefAuftragDup.Eof
//                                                    do begin
//                                                      try
//                                                        if(aDelProc.Locate('Rec_ID',fProbeData.qrProbepruefAuftragDup.FieldByName('Rec_ID').AsInteger,[]))
//                                                        then continue;
//
//                                                        AddProtokoll(Format('Probe-Prüfauftrag -> DB-Datensatz wurde gelöscht! PI %s und P_Ulfd %d waren mehrfach vorhanden. - Rec_ID %d',
//                                                                            [fProbeData.qrProbepruefAuftragDup.FieldByName('PiNr').AsString,
//                                                                             fProbeData.qrProbepruefAuftragDup.FieldByName('P_Ulfd').AsInteger,
//                                                                             fProbeData.qrProbepruefAuftragDup.FieldByName('REC_ID').AsInteger]));
//                                                      finally
//                                                        fProbeData.qrProbepruefAuftragDup.Next;
//                                                      end;
//                                                    end;//while
//                                                  end
//                                                  );
//
//    fProbeData.LoeschePruefDuplikate( aAbDatum,
//                                      // TAfterDelDup
//                                      procedure(aDelProc: TADOStoredProc)
//                                      begin
//                                        fProbeData.qrPruefDup.First;
//                                        while not fProbeData.qrPruefDup.Eof
//                                        do begin
//                                          try
//                                            if(aDelProc.Locate('Rec_ID',fProbeData.qrPruefDup.FieldByName('Rec_ID').AsInteger,[]))
//                                            then continue;
//
//                                            AddProtokoll(Format('Prüf -> DB-Datensatz wurde gelöscht! PI %s und Ulfd %d waren mehrfach vorhanden. - Rec_ID %d',
//                                                               [fProbeData.qrPruefDup.FieldByName('PiNr').AsString,
//                                                                fProbeData.qrPruefDup.FieldByName('Ulfd').AsInteger,
//                                                                fProbeData.qrPruefDup.FieldByName('REC_ID').AsInteger]));
//                                          finally
//                                            fProbeData.qrPruefDup.Next;
//                                          end;
//                                        end;//while
//                                      end
//                                      );
//    // Loesche Ladis-Proben-Duplikate
//    DoLadisProbenDuplikate(aAbDatum,
//                           //TLadisProbenDuplikateFn
//                           DelProbe,
//                           //TLadisProbenNullPiFn
//                           DelProbe,
//                           aTraceAction,
//                           aNurInfo
//                           );
//
//    // Loesche Ladis-Pruefsatz-Duplikate
//    DoLadisPruefsatzDuplikate( aAbDatum,
//                               //TLadisPruefsatzDuplikateFn
//                               DelPruefsatz,
//                               //TTLadisPruefsatzNullPiFn
//                               DelPruefsatz,
//                               aTraceAction,
//                               aNurInfo
//                               );
//// TODO -cReparatur: Probeprüfauftrag  mit Prüfsatz vergleichen
////    RepairProben(false {Änderungen speichern} );
//  end;//if
//
////  for I := 0 to fInfoListe.Count - 1
////  do Trace(fInfoListe[i]);
//  SaveProtokoll;
//  TDatei.StaticCheckProtokollOrdner(ProtokollOrdner, cProtokollDateiExt);
end;

{{
Abgrenzung offener Prüfberichte
}
procedure TProbeManager.DoWorkInProgress(aWorkInProgressList: TWorkInProgressList; aDatum: TDateTime; aClearList: Boolean = true);
var i,sn,VonJahr,BisJahr : integer;
    Dat : TTag;
    found,Testflag : boolean;
    mj : TMonatJahr;
    PreisFix,GSum : int64;
    ProbenSatz : ProbenType;
    PruefSatz : PruefType;
    FaktuSatz : FaktuType;
    AnSatz : AnalyseType;
    ParaFix : ParaFixType;
    KuSatz : KundenType;
    StrukturSatz : StrukturType;
    st,Excelname : string;
    sa : astring;
    ky : astring;
    fs: TFilestream;
    PaketStl : TStringlist;
    mErgebnisListe: TStringList;
    mKostenstelle: TKostenstelle;
    mWorkInProgress: TWorkInProgress;
    mInt64: int64;
    mBCD,
    mPreisFixBCD: TBCD;
    mWIP_Paket : TWIP_Paket;

    procedure Durchsuche(mj:TMonatJahr; var ProbenSatz:ProbenType);
    var i,j,k,pp,Konto,AnzKs : integer;
        b,MitRabatt : boolean;
        Rabatt,rb,MaxRab : real;
        AnteilSum,KostSum : int64;
        st : string;
        KostArr : array [1..5] of record Kostenstelle,Anteil,Betrag : integer; end;
        PreisArr : array [1..MaxPruefAuftrag] of record Preis:int64; PaketNr:integer; Belegt:boolean; end;
        PaketSatz : PaketType;
        PaketArr : array [1..MaxPruefAuftrag] of record PaketNr,lfdNr:integer; pbnr:char20; end;
        FaktuArr : array [1..MaxPruefAuftrag] of FaktuType;
        procedure PaketDurchsuchen;
        var i,j,k,l,ze,AnzMoeglich : integer;
            b : boolean;
            st : string;
            harr : array [1..15] of integer;
            harn : array [1..15] of integer;
            Stl : TStringlist;
        begin
          Clear(PaketArr,Sizeof(PaketArr));
          if DatumVali(Datum)<DatumGeti(1,4,2010) then exit;
          Stl:=TStringlist.Create;
          Stl.AddStrings(PaketStl);  // 30.10.2017 das vorher einmal aufgebaute Feld hier nur noch übernehmen
          AnzMoeglich:=0;
          for ze:=1 to MaxPruefAuftrag do
            if PaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
              then
                if ProbenSatz.PruefAuftrag[ze].Art>0
                  then
                    if PreisArr[ze].Belegt   // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                      then AnzMoeglich:=AnzMoeglich+1;

          for k:=Stl.Count-1 downto 0 do // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket)
           if ValNr(Copy(Stl[k],1,2))<=AnzMoeglich
           then  // brauche nicht 5er Paket bei 3 vorhandenen Analysen prüfen. Nach 5er-Paket einbuchen nur noch auf Rest prüfen.
            begin   // prüfe ein Paket, ob es vorhanden ist
              GetPaket(ValNr(Copy(Stl[k],3,8)),PaketSatz);
              Clear(harr,Sizeof(harr));
              Clear(harn,Sizeof(harn));
              b:=false; // keine Einschränkung vorhanden
              for i:=1 to 40 do if PaketSatz.NurKunde[i]>0 then b:=true;  // einschränkung vorhanden
              if b // Einschränkung vorhanden, jetzt auf KuNr prüfen
                then
                  for i:=1 to 40 do if PaketSatz.NurKunde[i]=KuSatz.Nummer then b:=false;  // false= Kunde darf Paket bekommen
              if PaketSatz.Aktiv=false   // 08.03.2024 nur aktive Paketpreise zulassen
                then b:=true; // nicht nehmen

              if b=false
              then // 30.10.2017 Einschränkung-prüfen hierher geholt, statt oben, false=ohne Einschränkung
              begin
               for j:=1 to 15 do
                begin
                  harr[j]:=-1; // muss nicht vorhanden sein, nicht definiert
                  if PaketSatz.AnalyseArr15[j].e[1]>0
                    then
                      begin
                        harr[j]:=0;  // nicht vorhanden, ist zu suchen
                        for ze:=1 to MaxPruefAuftrag do
                          if PaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
                            then
                              if ProbenSatz.PruefAuftrag[ze].Art>0
                                then
                                  if PreisArr[ze].Belegt   // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                                   then
                                   {if (PrSatz.PruefAuftrag[ze].Status in [1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                                       or
                                       ((PrSatz.PruefAuftrag[ze].Status=0) and NurAuftrag) // zusätzlich ab 2.9.06
                                        then
                                         if ProbenSatz.PruefAuftrag[ze].PaNr=PaNr
                                          then
                                           if (ProbenSatz.PruefAuftrag[ze].PBDat=0) and (NurAuftrag=false)
                                            then NichtOk:=true
                                            else }
                                              for l:=1 to 10 do  // 10 oder-Verknüpfungen möglich
                                                if (ProbenSatz.PruefAuftrag[ze].Art div 10)=(PaketSatz.AnalyseArr15[j].e[l] div 10)
                                                  then
                                                    begin
                                                      harr[j]:=PaketSatz.Nummer;
                                                      harn[j]:=ze;
                                                    end;
                      end;
                end;
               b:=true;
               for i:=1 to 15 do if harr[i]=0 then b:=false; // eine Analyse aus diesem Paket wurde nicht im Auftrag gefunden
               if b
                then   // alle geforderten Analysen wurden im Auftrag gefunden, jetzt Paketnr vermerken
                  begin
                    j:=0;
                    for i:=1 to 15 do
                     if harr[i]>0
                     then
                      begin
                        ze:=harn[i];
                        PaketArr[ze].PaketNr:=PaketSatz.Nummer;
                        if PreisArr[ze].Preis=0
                          then PaketArr[ze].PaketNr:=0 // vorher kein Preis, jetzt auch nicht übernehmen, z.B. Zusammenfassung
                          else
                            begin
                              j:=j+1;
                              PaketArr[ze].lfdNr:=j;  // zur Kennung, nur bei 1 wirklich anzeigen
                            end;
                        st:=GetPiKey(ProbenSatz.PruefAuftrag[ze].PBDat,ProbenSatz.PruefAuftrag[ze].PBLfd);
                        SetStr(st,PaketArr[ze].pbnr,Sizeof(PaketArr[ze].pbnr));
                        AnzMoeglich:=AnzMoeglich-1;  // für weiteres Paketsuchen schränkt das weiter ein
                      end;
                  end;
              end;
            end;
          Stl.Free;
        end;
        procedure PaketeSuchen;
        var j,ze : integer;
            r : real;
        begin
          PaketDurchsuchen;  // baut das PaketArray auf
          for ze:=1 to MaxPruefAuftrag do  // alle gefundenen Pakete müssen jetzt den Analysenpreis verändern
            if PaketArr[ze].PaketNr<>0
              then  // Paket verwenden
                begin
                  if PaketArr[ze].lfdNr=1
                    then
                      begin
                        FaktuSatz:=FaktuArr[ze];
                        {j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[ze].PaNr);  Optimierung: einfach aus Speicher lesen
                        if j>0
                          then
                            begin
                              fSeek(fFaktu,j);
                              fRead(fFaktu,FaktuSatz);
                            end
                          else FaktuSatz.KuNr:=0;}
                        GetKunde(FaktuSatz.KuNr,KuSatz);  //globaler!!  falsch!!! 02.04.2024 hier nochmals korrekt lesen
                        GetPaket(PaketArr[ze].PaketNr,PaketSatz);
                        j:=1;
                        if (KuSatz.PreisKategorie in [1..4]) and (KuSatz.PreisKategorie>j)  // 08.03.2024  4 statt 3 ab 2021
                          then j:=KuSatz.PreisKategorie;
                        r:=PaketSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen  oder 4 (2024)
                        if KuSatz.RabattProzent_Neu>0
                          then
                            if PaketSatz.MaxRabatt<255
                              then
                                ;
                      end  // Paketpreis verwendet
                    else r:=0;  // den Paketpreis nur beim 1.Auftreten komplett einrechnen, bei allen anderen auf Null setzen
                  PreisArr[ze].Preis:=Val64(Rdms(r));  // Paketpreis überschreibt den bisher ermittelten Analysenpreis
                end;
        end;
        function PaStatus(PaNr:integer) : TPA_Status;
        var i,sn : integer;
            b1,b2,b3,found : boolean;
            hmj : TMonatJahr;
            st : astring;
            PaSatz : FaktuType;
            PruefSatz : PruefType;
        begin
          Result:=TPA_Status.pasNochOffenNichtFertig; // noch unerledigte
          if PaNr<=0 then exit;
          i:=FaktuVz.ReadInt(PaNr);
          fSeek(fFaktu,i);
          fRead(fFaktu,PaSatz);

          if PaSatz.FaktuDat>0
          then begin
            Result:= pasAbgerechnet;
            exit;
          end; // fertig berechnet

          b1:=false; b2:=false; b3:=false;
          st:=AnsiString(DatumStri(PaSatz.PiDat));
          hmj:=GetMJ(Vali(Copy(st,4,2)),Vali(Copy(st,7,4)));
          st:=GetPruefKey(PaSatz.PiDat,0,0);
          PruefVz.SearchStr(st,sn,found);
          //PruefVz.FirstStr(st,sn,found);
          while found do
            begin
              fSeek(fPruef,sn);
              fRead(fPruef,PruefSatz);
              if PruefSatz.PaNr=PaNr
                then
                  case PruefSatz.Status of
                    1 : b1:=true;   // fertig+offen
                    2 : b2:=true;   // fertig+zu
                    0 : b3:=true;   // noch offen, nicht fertig
                  end;
              if PruefSatz.PiDat>PaSatz.PiDat
                then found:=false  // fertig, mehr gibt es nicht
                else PruefVz.NextStr(st,sn,found); // weitersuchen
            end;
          if mj<>hmj
            then OpenArchiv(hmj);
          st:=GetPruefKey(PaSatz.PiDat,0,0);
          ArPruefVz.SearchStr(st,sn,found);
          while found do
            begin
              fSeek(fArPruef,sn);
              fRead(fArPruef,PruefSatz);
              if PruefSatz.PaNr=PaNr
                then
                  case PruefSatz.Status of
                    1 : b1:=true;   // fertig+offen
                    2 : b2:=true;   // fertig+zu
                    0 : b3:=true;   // noch offen, nicht fertig
                  end;
              if PruefSatz.PiDat>PaSatz.PiDat
                then found:=false  // fertig, mehr gibt es nicht
                else ArPruefVz.NextStr(st,sn,found); // weitersuchen
            end;

          if (mj<>hmj) and (mj>0)
          then OpenArchiv(mj);  // wieder das alte Archiv öffnen

          if b3
          then Result:= pasOffen // noch offen und nicht fertig
          else if b1
          then Result:= pasFertigOffen // noch offenes dabei
          else if b2
          then Result:= pasFertigZu; // nur fertig+zu
        end;
    begin
        Clear(PreisArr,Sizeof(PreisArr));
        Clear(FaktuArr,Sizeof(FaktuArr));
        //GetKunde(FaktuSatz.KuNr,KuSatz);
        GetKunde(ProbenSatz.KundenNummer0,KuSatz);
        for k:=1 to MaxPruefAuftrag do
          if (ProbenSatz.PruefAuftrag[k].Art>0) and
             (ProbenSatz.PruefAuftrag[k].PaNr>0) and    // PA-Nr schon erzeugt (ist immer so)
             (ProbenSatz.PruefAuftrag[k].PBDat>0) and   // PB schon erzeugt,
             (ProbenSatz.PruefAuftrag[k].PBDat<=Dat)    // aber PB nur bis zum Suchdatum
            then
              begin
                b:=false;
                j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[k].PaNr);
                if j>0
                  then
                    begin
                      fSeek(fFaktu,j);
                      fRead(fFaktu,FaktuSatz);
                      FaktuArr[k]:=FaktuSatz;     // Optimierung: parallel zu den Prüfaufträgen den Faktusatz merken
                      GetKunde(FaktuSatz.KuNr,KuSatz);
                      if (FaktuSatz.RechNr=0) or  // noch keine Rechnung geschrieben oder
                         (FaktuSatz.FaktuDat>Dat) // die Rechnung erst später geschrieben
                        then b:=true;             // dann: mit einrechnen
                      if b
                        then
                          if (FaktuSatz.KuNr<10000) or (FaktuSatz.KuNr=29900)
                            then b:=false;
                    end;
                if b
                  then
                    begin
                      if mj=0
                        then j:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k))
                        else j:=ArPruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                    end
                  else j:=0;
                if j>0
                  then
                    begin
                      if mj=0
                        then
                          begin
                            fSeek(fPruef,j);
                            fRead(fPruef,PruefSatz);
                          end
                        else
                          begin
                            fSeek(fArPruef,j);
                            fRead(fArPruef,PruefSatz);
                          end;
                      GetAnalyseart(ProbenSatz.PruefAuftrag[k].Art,AnSatz);
                      PreisFix:=0;
                      for j:=1 to MaxPruefItems do
                        if (AnSatz.Teil[j].FixListeNr>0) and
                           (PruefSatz.Messwert[j].FixListItem>0)
                          then
                                begin
                                  calls.OpenParaFix(AnSatz.Teil[j].FixListeNr,fs);
                                  calls.LoadParaFix(PruefSatz.Messwert[j].FixListItem,ParaFix,fs);
                                  fs.Free;
                                  if ParaFix.Preis>0
                                    then PreisFix:=PreisFix+ParaFix.Preis;
                                end;
                      pp:=1;  // 20.03.2024 Preiskategorie auswerten
                      if KuSatz.PreisKategorie in [1..4] then pp:=KuSatz.PreisKategorie;
                      if AnSatz.VkPreis[pp]=0 then pp:=1;
                      PreisFix:=PreisFix+Val64(Rdms(AnSatz.VkPreis[pp]));
                      PreisArr[k].Preis:=PreisFix;
                      PreisArr[k].PaketNr:=0;
                      {if PreisFix<>0
                        then} PreisArr[k].Belegt:=true; // nur Preisbelegte Datensätze nehmen?
                      if TestFlag  // 01.02.2022 offene PAs suchen
                        then
                          begin
                            st:='PI'+calls.GetPiKey(ProbenSatz.PIDat,ProbenSatz.PILfd)+';'+
                                Stri(ProbenSatz.PruefAuftrag[k].Art)+';'+
                                'PA'+Stri(ProbenSatz.PruefAuftrag[k].PaNr)+';'+
                                'PB'+calls.GetPiKey(ProbenSatz.PruefAuftrag[k].PBDat,ProbenSatz.PruefAuftrag[k].PBDat)+';'+
                                'FA'+Stri(FaktuSatz.PaNr)+';'+
                                'PADat'+DatumStri(FaktuSatz.PaDat)+';'+
                                'Rg'+Stri(FaktuSatz.RechNr)+';'+
                                'RgDat'+DatumStri(FaktuSatz.FaktuDat)+';'+
                                'RgArt'+Stri(FaktuSatz.RechArt)+';'+
                                'Preis'+Rdm64k(PreisFix)+';'+
                                'belegt '+Stri(Ord(PreisArr[k].Belegt));
                            trace(st);
                          end;
                    end;
              end;
        // 25.10.2017 bisher alles aufgebaut und Preise ausgerechnet, jetzt Pakete suchen
        PaketeSuchen; // bei erkennbaren Paketen überschreibt der Paketpreis den Analysenpreis im Array

        // 25.10.2017 jetzt denselben Postenteil durchgehen und die Auswertung schreiben
        for k:=1 to MaxPruefAuftrag do
          if PreisArr[k].Belegt=true
            then  // dieser Posten muss eingerechnet werden
              begin
                FaktuSatz:=FaktuArr[k];  // wurde oben gemerkt, Optimierung
                //j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[k].PaNr);
                //if j>0
                if FaktuSatz.PaNr>0
                  then
                    begin
                      //fSeek(fFaktu,j);
                      //fRead(fFaktu,FaktuSatz);  wurde eben schon aus dem Speicher belegt
                      PreisFix:=PreisArr[k].Preis;
                      if mj=0
                        then
                          begin
                            j:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                            fSeek(fPruef,j);
                            fRead(fPruef,PruefSatz);
                          end
                        else
                          begin
                            j:=ArPruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                            fSeek(fArPruef,j);
                            fRead(fArPruef,PruefSatz);
                          end;
                      GetAnalyseart(ProbenSatz.PruefAuftrag[k].Art,AnSatz);

                      if (PreisFix>0) or (PaketArr[k].PaketNr>0) // PreisArr[k].Belegt   //ist oben schon geprüft worden
                        then
                          begin
                            j:=StrukturVz.ReadStr(ProbenSatz.StrukturKey);
                            ReadDatenSatz(fStruktur,j,StrukturSatz);
                            GetKunde(FaktuSatz.KuNr,KuSatz);
                            if KuSatz.Mwstkz>0
                              then
                                begin
                                  Konto:=StrukturSatz.KontoInland;
                                  if Length(Strip(KuSatz.LandKz))>0
                                    then
                                      if Ups(Copy(Strip(KuSatz.LandKz),1,3))<>'DEU'
                                        then Konto:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                                end
                              else
                                if Length(Strip(KuSatz.UmstId))>0
                                  then Konto:=StrukturSatz.KontoEgAusland
                                  else Konto:=StrukturSatz.KontoSoAusland;
                            Clear(KostArr,Sizeof(KostArr));
                            Anzks:=0;
                            AnteilSum:=0;
                            for i:=1 to 5 do
                            if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
                            then
                              begin
                                AnzKs:=AnzKs+1;
                                KostArr[AnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
                                KostArr[AnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
                                AnteilSum:=AnteilSum+KostArr[AnzKs].Anteil;
                              end;
                            if Anzks=0 then Anzks:=1; // Kst=Null übergeben
                            if AnteilSum=0 then begin AnteilSum:=1; KostArr[AnzKs].Anteil:=1; end; // Faktor 1 vorgeben

                            Rabatt:=0; MitRabatt:=true;
                            if PaketArr[k].PaketNr>0
                              then
                                begin
                                  if PaketSatz.MaxRabatt=255 then MitRabatt:=false; // kein Rabatt
                                  MaxRab:=PaketSatz.MaxRabatt;
                                end
                              else
                                begin
                                  if AnSatz.MaxRabatt=255 then MitRabatt:=false; // kein Rabatt
                                  MaxRab:=AnSatz.MaxRabatt;
                                end;
                            if MitRabatt
                              then
                                begin
                                  rb:=KuSatz.RabattProzent_Neu;
                                  if MaxRab>0
                                    then if rb>MaxRab then rb:=MaxRab;
                                  if rb>0
                                    then Rabatt:=(PreisFix*rb/100)/100;
                                end;
                            Rabatt:=Round(Rabatt);
                            KostSum:=Val64(Rdms(Round(PreisFix/100-Rabatt)));

                            for i:=1 to Anzks do
                            begin
                              KostArr[i].Betrag:=Val64(Rdms(Round(KostSum/100*KostArr[i].Anteil/AnteilSum)));
                              AnteilSum:=AnteilSum-KostArr[i].Anteil;
                              KostSum:=KostSum-KostArr[i].Betrag;
                            end;

                            mWorkInProgress:= TWorkInProgress.Create;
                            aWorkInProgressList.Add(mWorkInProgress);
                            // PI setzen
                            TryStrToInt64(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),mInt64);
                            mWorkInProgress.PI := mInt64;
                            // PB setzen
                            TryStrToInt64(GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd),mInt64);
                            mWorkInProgress.PB := mInt64;
                            mWorkInProgress.PA := FaktuSatz.PaNr;
                            mWorkInProgress.PA_Datum := TConvertDatum.StaticIntDateToDateTime(FaktuSatz.PaDat);
                            mWorkInProgress.FaktuDatum := TConvertDatum.StaticIntDateToDateTime(FaktuSatz.FaktuDat);
                            mWorkInProgress.KundeNr := FaktuSatz.KuNr;
                            mWorkInProgress.KundeName := Strip(KuSatz.KKuerzel);
                            mWorkInProgress.Analyse := IntToStr(AnSatz.Nummer);
                            mWorkInProgress.AnalyseName := Strip(AnSatz.Oberbegriff);
                            TryStrToBcd(Rdm64k(PreisFix), mBCD);
                            mWorkInProgress.VK_Preis := mBCD;
                            DoubleToBcd(Rabatt, mBCD);
                            mWorkInProgress.Rabatt := mBCD;
                            BcdDivide(mWorkInProgress.VK_Preis, 100,mBCD);
                            BcdSubtract(mBCD,mWorkInProgress.Rabatt,mBCD);
                            mWorkInProgress.Endpreis := mBCD;
                            mWorkInProgress.Konto := Stri(Konto);

                            // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
                            case PruefSatz.Status of
                              1 : mWorkInProgress.PB_Status := TPruefStatus.psFertig; //st:=st+'erfasst';  // 1=fertig + offen
                              2 : mWorkInProgress.PB_Status := TPruefStatus.psZu; // st:=st+'fertig';  // 2=fertig + zu
                            end;

                            case PaStatus(FaktuSatz.PaNr) of
                              pasNochOffenNichtFertig : mWorkInProgress.PA_Status := TPA_Status.pasNochOffenNichtFertig; // st:=st+'--';
                              pasFertigOffen : mWorkInProgress.PA_Status := TPA_Status.pasFertigOffen; // st:=st+'erfasst';
                              pasFertigZu : mWorkInProgress.PA_Status := TPA_Status.pasFertigZu; // st:=st+'fertig';
                              pasAbgerechnet : mWorkInProgress.PA_Status := TPA_Status.pasAbgerechnet; // st:=st+'abgerechnet';
                              pasOffen : mWorkInProgress.PA_Status := TPA_Status.pasOffen; // st:=st+'offen';
                            end;//case

                            // Kostenstellen
                            for i:=1 to 5 // 03.03.2016 auf 5 erweitert
                            do begin
                              mKostenstelle := TKostenstelle.Create;
                              mWorkInProgress.KostenstellenList.Add(mKostenstelle);
                              mKostenstelle.Name := Stri(KostArr[i].Kostenstelle);
                              mKostenstelle.Betrag := IntegerToBcd(KostArr[i].Betrag);
                            end;

                            if PaketArr[k].PaketNr>0
                            then begin
                              mWIP_Paket:= TWIP_Paket.Create();
                              mWorkInProgress.WIP_PaketListe.Add(mWIP_Paket);
                              mWIP_Paket.Nummer:= PaketArr[k].PaketNr;
                            end;//if


//    st:='PI-Nr;PB-Nr;PaNr;Pa Dat;FaktuDat;KuNr;Kunde;Analyse;Analysenart;VK-Preis;Rabatt;Endpreis;'+
//        'Konto;KoSt1;Betrag1;KoSt2;Betrag2;KoSt3;Betrag3;KoSt4;Betrag4;KoSt5;Betrag5;'+ // 03.03.2016 auf 5 KoSt erweitert
//        'Paket;'+   // 25.10.2017 erweitert
//        'PB-Status;PA-Status;'+ // 22.11.2018 erweitert


                            st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';'+
                                GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd)+';'+
                                Stri(FaktuSatz.PaNr)+';'+DatumStri(FaktuSatz.PaDat)+';'+
                                DatumStri(FaktuSatz.FaktuDat)+';'+ // 17.12.2013 zum Test
                                Stri(FaktuSatz.KuNr)+';'+Strip(KuSatz.KKuerzel)+';'+
                                Stri(AnSatz.Nummer)+';'+Strip(AnSatz.Oberbegriff)+';'+
                                Rdm64k(PreisFix)+';'+
                                Rdm64k(Val64(Rdms(Rabatt)))+';'+
                                Rdm64k(Val64(Rdms(Round(PreisFix/100-Rabatt))))+';'+
                                Stri(Konto)+';';  // 02.12.2013 Konto und Kostenstellen hinzu
                            for i:=1 to 5 // 03.03.2016 auf 5 erweitert
                            do st:=st+Stri(KostArr[i].Kostenstelle)+';'+Rdm64k(KostArr[i].Betrag)+';';

                            if PaketArr[k].PaketNr>0
                            then st:=st+'P'+Stri(PaketArr[k].PaketNr);

                            // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
                            st:=st+';';  // ein weiteres Feld in dieser Excel-Liste
                            case PruefSatz.Status of
                             1 : st:=st+'erfasst';  // 1=fertig + offen
                             2 : st:=st+'fertig';  // 2=fertig + zu
                            end;

                            st:=st+';';  // 22.11.2018 ein weiteres Feld in dieser Excel-Liste

                            case PaStatus(FaktuSatz.PaNr) of
                              pasNochOffenNichtFertig : st:=st+'--';
                              pasFertigOffen : st:=st+'erfasst';
                              pasFertigZu : st:=st+'fertig';
                              pasAbgerechnet : st:=st+'abgerechnet';
                              pasOffen : st:=st+'offen';
                            end;//case

                            st:=st+';';  // 22.11.2018 ein weiteres Feld in dieser Excel-Liste

//                            mErgebnisListe.Clear;
//                            mErgebnisListe.DelimitedText := st;

                            st:=st+#13#10;
                            sa:=ansistring(st);
                            PreisFix:=Val64(Rdms(Round(PreisFix/100-Rabatt)));

  //                          PrintXY(1,-1,GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
  //                          PrintXY(16,-1,GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd));
  //                          PrintXY(31,-1,Stri(FaktuSatz.PaNr));
  //                          PrintXY(40,-1,Stri(FaktuSatz.KuNr));
  //                          PrintXY(48,-1,Lefts(Strip(KuSatz.KKuerzel),12));
  //                          PrintXY(61,-1,Strip(AnSatz.Kurztext));
  //                          PrintXYR(80,-1,Rdm64k(PreisFix));

  //                          if PaketArr[k].PaketNr>0 then PrintXY(82,-1,'P');
                            GSum:=GSum+PreisFix;
                          end;
                    end;
              end;
    end;
    procedure PaketStlAufbauen;
    var i,j,pn,sn : integer;
        found : boolean;
        PaketSatz : PaketType;
    begin
      PaketVz.FirstInt(pn,sn,found);
      while found do
            begin
              LoadPaket(sn,PaketSatz);
              j:=0;
              for i:=1 to 15 do if PaketSatz.AnalyseArr15[i].e[1]>0 then j:=j+1;
              PaketStl.Add(Rights('0'+Stri(j),2)+Rights('00000000'+Stri(pn),8));
              PaketVz.NextInt(pn,sn,found);
            end;
      PaketStl.Sort;  // das Laden und Aufbauen des Strings einmal vorgezogen
    end;
begin
  if aClearList
  then aWorkInProgressList.Clear;

  mErgebnisListe := TStringList.Create;
  try
    mErgebnisListe.Delimiter := ';';
//    Dat:=DatumVali(FormDatum(InputBox('Abgrenzung offener Prüfberichte','Zu welchem Datum die Abgrenzung berechnen?',Datum)));
//    if Dat=0 then exit;
    Dat := DatumVali(FormatDateTime('dd.mm.yyyy',aDatum));

    TestFlag:=false;
    for i:=1 to ParamCount do if Ups(ParamStr(i))='/PTEST' then TestFlag:=true;
    st:='PI-Nr;PB-Nr;PaNr;Pa Dat;FaktuDat;KuNr;Kunde;Analyse;Analysenart;VK-Preis;Rabatt;Endpreis;'+
        'Konto;KoSt1;Betrag1;KoSt2;Betrag2;KoSt3;Betrag3;KoSt4;Betrag4;KoSt5;Betrag5;'+ // 03.03.2016 auf 5 KoSt erweitert
        'Paket;'+   // 25.10.2017 erweitert
        'PB-Status;PA-Status;'+ // 22.11.2018 erweitert
                                    #13#10;
    sa:=ansistring(st);
    //Application.CreateForm(TInfotextAnzeige,Info);
  //  Info.SetMax(100,'Die Excel-Liste wird aufbereitet...');
    PaketStl:=TStringlist.Create;
    PaketStlAufbauen;  // das Laden und Aufbauen des Strings einmal vorgezogen

    st:=DatumStri(Dat);
    BisJahr:=Vali(Copy(st,7,4));
    VonJahr:=BisJahr-1;
    GSum:=0;
    for mj:=GetMJ(1,VonJahr) to GetMJ(12,BisJahr)
    do begin
      OpenArchiv(mj);
      ArProbPiVz.FirstStr(ky,sn,found);
      while found
      do begin
        LoadArProbe(sn,ProbenSatz);
        Durchsuche(mj,ProbenSatz);
        ArProbPiVz.NextStr(ky,sn,found);
        end;   //while4
    end; // for
    ProbPiVz.FirstStr(ky,sn,found);
    while found
    do begin
      LoadProbe(sn,ProbenSatz);
      Durchsuche(0,ProbenSatz);
      ProbPiVz.NextStr(ky,sn,found);
    end; //while
  finally
    mErgebnisListe.Free;
  end;
end;

procedure TProbeManager.DupProbeInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then AddProtokoll(Format('Datei: "%s" -> Probe -> Null-PI - Satz-Nr: %d',[aProbe.Datei,aProbe.SatzNr]))
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then AddProtokoll(Format('Datei: "%s" -> Probe -> PI %s ist mehrfach vorhanden!- Satz-Nr: %d',[aProbe.Datei,aProbe.GetPI,aProbe.SatzNr]));
end;

procedure TProbeManager.DupPruefsatzInfo(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then AddProtokoll(Format('Datei: "%s" -> Prüfsatz PI oder/und Ulfd ist/sind ungültig! -> PI %s und Ulfd %d - Satz-Nr: %d',
                           [aPruefsatz.Datei,
                            aPruefsatz.GetPI,
                            aPruefsatz.LadisPruefsatz.Ulfd,
                            aPruefsatz.SatzNr
                            ]))
  else if(aLadisActionContext = TLadisActionContext.lacDuplikat)
  then AddProtokoll(Format('Datei: "%s" -> Prüfsatz -> Datensatz mit PI %s und Ulfd %d ist mehrfach vorhanden! - Satz-Nr: %d',
                           [aPruefsatz.Datei,
                            aPruefsatz.GetPI,
                            aPruefsatz.LadisPruefsatz.Ulfd,
                            aPruefsatz.SatzNr
                           ]));
end;

procedure TProbeManager.FuelleProbenAnalyseByDB(aPI: int64; aULfd: integer; aProbenAnalyse: TProbenAnalyse; aProbenAnalyseFields: array of TProbenAnalyseFields);
begin
  if (fProbeData.LadeProbenAnalysePI_Ulfd(aPI,
                                          aUlfd,
                                          aProbenAnalyseFields,
                                          [THoneytraceActive.htaAktiv]
                                          ))
  then begin
    FuellleProbenAnalysePrim(aPI,
                             aULfd,
                             fProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
                             THoneytraceModus(fProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger),
                             fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString,
                             TProbenAnalyse.StaticGetPB(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString),
                             TProbenAnalyse.StaticGetVersion(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString),
                             fProbeData.qrProbenAnalyse.FieldByName('AngelegtVon').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('PB_PDF_Name').AsString,
                             fProbeData.qrProbenAnalyse.FieldByName('RefPDF').AsInteger,
                             aProbenAnalyse);
  end;//if
end;

procedure TProbeManager.FuellleProbenAnalysePrim(aPI: int64; aULfd, aPA: integer; aHoneytraceModus: THoneytraceModus; const aPI_PA_Bemerkung: string; const aPB_Nr: int64; const aPB_Version, aAngelegtVon, aHoneytraceID, aPB_PDF_Name: string; aPDF_DB_Ref: Integer; aProbenAnalyse: TProbenAnalyse);
begin
  aProbenAnalyse.PI := aPI;
  aProbenAnalyse.ULfd := aUlfd;
  aProbenAnalyse.PA := aPA;
  aProbenAnalyse.HoneytraceModus := aHoneytraceModus;
  aProbenAnalyse.PIPABemerkung := aPI_PA_Bemerkung;
  aProbenAnalyse.PB := aPB_Nr;
  aProbenAnalyse.PbVersion := aPB_Version;
  aProbenAnalyse.AngelegtVon := aAngelegtVon;
  aProbenAnalyse.HoneytraceID := aHoneytraceID;
  aProbenAnalyse.PB_PDF_Name := aPB_PDF_Name;
  aProbenAnalyse.PDF_DB_ID := aPDF_DB_Ref;
end;

{{
Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
}
function TProbeManager.GetPIPA_Bemerkung(const aPI: string; aPA: Integer): string;
var
  mUniqueCheck: TStringlist;
  s: string;
  mText: TStringlist;
  mPI64: Int64;
begin
  mUniqueCheck:= TStringlist.Create;
  mText:= TStringlist.Create;
  try
    TryStrToInt64(aPI,mPI64);
    ProbeData.LadeProbenAnalysePA(aPA,
                                  [], // Keine PDF- oder Json-Daten laden
                                  [THoneytraceActive.htaAktiv]
                                  );
    ProbeData.qrProbenAnalyse.First;
    while not ProbeData.qrProbenAnalyse.Eof
    do begin
      if (ProbeData.qrProbenAnalyse.FieldByName('PI').AsLargeInt = mPI64)
      then begin
        s := ProbeData.qrProbenAnalyse.FieldByName('PI').AsString + ProbeData.qrProbenAnalyse.FieldByName('PA').AsString;
        if (mUniqueCheck.IndexOf(s) < 0)
        then begin
          mUniqueCheck.Add(s);
          mText.Add(ProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString);
        end;//if
      end;//if

      ProbeData.qrProbenAnalyse.Next;
    end;//while
    result := mText.Text;
  finally
    mUniqueCheck.Free;
    mText.Free;
  end;
end;

function TProbeManager.GetProtokollOrdner: string;
begin
  result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(NormDirVz) + 'Repair-Protokolle');
end;

function TProbeManager.HoleProbenAnalysePA_BemerkungDB(aPI: int64; aULfd: integer): string;
begin
  if (fProbeData.LadeProbenAnalysePI_Ulfd(aPI,
                                          aUlfd,
                                          [], // Keine PDF- oder Json-Daten laden
                                          [THoneytraceActive.htaAktiv]
                                          ))
  then result := fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString
  else result := '';
end;

function TProbeManager.HoneytraceModus(aPI: int64; aUlfd, aKundeNr, aAnalyseNr, aPA: Integer; const aPA_Bemerkung, aPB_Nr: string; aPDF_DB_Ref: Integer; out aNeuerSatz: Boolean): THoneytraceModus;
var
  mHoneytraceModus: THoneytraceModus;
begin
   aNeuerSatz := false;
  // Prüfen, ob für den Kunden „Honeytrace“ vorgesehen ist.
  mHoneytraceModus := KundeEx.isHoneytrace(aKundeNr);
  // Jetzt prüfen, ob es einen Eintrag in der Datenmenge aus der DB gibt.
  if not ProbeData.qrProbenAnalyse.Locate('Ulfd',aULfd,[])
  // Es gibt noch keinen Eintrag.
  // Daher jetzt einen mit dem Ergebnis der zuvor gemachten Prüfung, ob „Honeytrace“ vorgesehen ist oder nicht, erzeugen.
  then begin
    { TODO : Honeytrace }
//    if (result = THoneytraceActive.htaAktiv)
//    then mHoneytraceModus := THoneytraceModus(fKonfigData.qrKonfig.FieldByName('Honeytrace').AsInteger)
//    else mHoneytraceModus := THoneytraceModus.htmNoCreate;

    ProbeData.I_ProbenAnalyse(aPI,
                              aULfd,
                              aPA,
                              mHoneytraceModus,
                              aPA_Bemerkung,
                              Calls.ZugriffKomplettName,
                              aPB_Nr,
                              aPDF_DB_Ref
                              );

    aNeuerSatz := true;
  end;
  // Es gibt schon einen Eintrag.
  // Jetzt wird die Entscheidung, ob die Proben-Analyse für „Honeytrace“-Daten erzeugt, aus dem gefundenen Datensatz entnommen
  result := THoneytraceModus(ProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger);
end;

procedure TProbeManager.InitFromDB(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
var
  i: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mRefresh,
  mNeuerSatz: Boolean;
  mPI64:int64;
begin
  mRefresh := false;
  LadeProbenAnalysen(aPI,
                     [], (* Keine PDF- oder Json-Daten laden *)
                     [THoneytraceActive.htaAktiv]
                    );

  //ProbeData.LadeProbenAnalysePA();
  try
    for I := 0 to aProbenAnalyseListe.Count - 1
    do begin
      mProbenAnalysPtr := TProbenAnalyse(aProbenAnalyseListe[i]);
      mProbenAnalysPtr.HoneytraceModus := HoneytraceModus(  aPI,
                                                            mProbenAnalysPtr.ULfd,
                                                            aKundeNr,
                                                            mProbenAnalysPtr.AnalyseAsInt,
                                                            mProbenAnalysPtr.PA,
                                                            mProbenAnalysPtr.PIPABemerkung,
                                                            mProbenAnalysPtr.PbMitVersion,
                                                            mProbenAnalysPtr.PDF_DB_ID,
                                                            mNeuerSatz
                                                          );
      TryStrToInt64(ProbeData.qrProbenAnalyse.FieldByName('PI').AsString, mPI64);
//      if(ProbeData.qrProbenAnalyse.Locate('PI;PA;Ulfd',
//                                          VarArrayOf([mPI64,
//                                                      ProbeData.qrProbenAnalyse.FieldByName('PA').AsInteger,
//                                                      ProbeData.qrProbenAnalyse.FieldByName('Ulfd').AsInteger
//                                                     ]), []))
      if(ProbeData.qrProbenAnalyse.Locate('PI;PA;Ulfd',
                                          VarArrayOf([mPI64,
                                                      mProbenAnalysPtr.PA,
                                                      mProbenAnalysPtr.ULfd]), []))

      then begin
        FuellleProbenAnalysePrim(aPI,
                                 mProbenAnalysPtr.ULfd,
                                 mProbenAnalysPtr.PA,
                                 THoneytraceModus(fProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger),
                                 fProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString,
                                 TProbenAnalyse.StaticGetPB(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString),
                                 TProbenAnalyse.StaticGetVersion(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString),
                                 fProbeData.qrProbenAnalyse.FieldByName('AngelegtVon').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('TilkalID').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('PB_PDF_Name').AsString,
                                 fProbeData.qrProbenAnalyse.FieldByName('RefPDF').AsInteger,
                                 mProbenAnalysPtr);

      end else
      begin
        FuellleProbenAnalysePrim(aPI,
                                 mProbenAnalysPtr.ULfd,
                                 mProbenAnalysPtr.PA,
                                 mProbenAnalysPtr.HoneytraceModus,
                                 '', // PI_PA_Bemerkung
                                 mProbenAnalysPtr.PB,
                                 mProbenAnalysPtr.PbVersion,
                                 mProbenAnalysPtr.AngelegtVon,
                                 mProbenAnalysPtr.HoneytraceID,
                                 mProbenAnalysPtr.PB_PDF_Name,
                                 mProbenAnalysPtr.PDF_DB_ID,
                                 mProbenAnalysPtr);
      end;

//      then mProbenAnalysPtr.PIPABemerkung := ProbeData.qrProbenAnalyse.FieldByName('PI_PA_Bemerkung').AsString
//      else mProbenAnalysPtr.PIPABemerkung := '';


//    aProbenAnalyse.PbVersion := TProbenAnalyse.StaticGetVersion(fProbeData.qrProbenAnalyse.FieldByName('PB_NR').AsString);
//    aProbenAnalyse.AngelegtVon := fProbeData.qrProbenAnalyse.FieldByName('AngelegtVon').AsString;
//    aProbenAnalyse.HoneytraceID := fProbeData.qrProbenAnalyse.FieldByName('HoneytraceID').AsString;
//    aProbenAnalyse.HoneytraceJsonName := fProbeData.qrProbenAnalyse.FieldByName('HoneytraceJsonName').AsString;
//    aProbenAnalyse.PB_PDF_Name := fProbeData.qrProbenAnalyse.FieldByName('PB_PDF_Name').AsString;

      mRefresh := mRefresh or mNeuerSatz;
    end;//for
  except
    on E: Exception
    do raise ELadisException.Create('TProbeManager.InitFromDB'+#10#13+E.Message);
  end;

  if mRefresh
  then LadeProbenAnalysen(aPI,
                          [], (* Keine PDF- oder Json-Datne laden *)
                          [THoneytraceActive.htaAktiv]
                           );
end;

procedure TProbeManager.InitFromListe(aProbenAnalyseListe, aQuellProbenAnalyseListe: TProbenAnalysenListe; aPI: int64);
var
  i,mIndex: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mSuchListe: TProbenAnalysenListe;
begin
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    for I := 0 to aQuellProbenAnalyseListe.Count - 1
    do begin
      mProbenAnalysPtr := TProbenAnalyse(aQuellProbenAnalyseListe[i]);

      mSuchListe.Clear;
      if aProbenAnalyseListe.FindAnalysePI_Ulfd(aPI,
                                                mProbenAnalysPtr.ULfd,
                                                mSuchListe)
      then begin
        mIndex := aProbenAnalyseListe.IndexOf(TProbenAnalyse(mSuchListe.First));

        if(mIndex > -1)
        then begin
          aProbenAnalyseListe[mIndex].HoneytraceModus := mProbenAnalysPtr.HoneytraceModus;
          { TODO -cmProbenAnalysPtr.PA_BemerkungAktiv : aProbenAnalyseListe[mIndex].PA_BemerkungAktiv }
          //aProbenAnalyseListe[mIndex].PA_BemerkungAktiv := mProbenAnalysPtr.PA_BemerkungAktiv;
        end;//if
      end;//if
    end;//for
  finally
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.InitProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
var
  i: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mRefresh,
  mNeuerSatz: Boolean;
begin
  mRefresh := false;
  LadeProbenAnalysen(aPI,
                     [] (* Keine PDF- oder Json-Datne laden*),
                     [THoneytraceActive.htaAktiv] );
  for I := 0 to aProbenAnalyseListe.Count - 1
  do begin
    mProbenAnalysPtr := TProbenAnalyse(aProbenAnalyseListe[i]);

    mProbenAnalysPtr.HoneytraceModus := HoneytraceModus(aPI,
                                                        mProbenAnalysPtr.ULfd,
                                                        aKundeNr,
                                                        mProbenAnalysPtr.AnalyseAsInt,
                                                        mProbenAnalysPtr.PA,
                                                        mProbenAnalysPtr.PIPABemerkung,
                                                        mProbenAnalysPtr.PbMitVersion,
                                                        mProbenAnalysPtr.PDF_DB_ID,
                                                        mNeuerSatz
                                                        );
    mRefresh := mRefresh or mNeuerSatz;
// TODO:
//  if fKundeEx.isHoneytrace(KuSatz.Nummer)
//  and fAnalysDB.isHoneytrace(mProbenAnalysPtr.AnalyseAsInt)
//  then begin
//    if not fProbeManager.ProbeData.qrProbenAnalyse.Locate('Ulfd',mProbenAnalysPtr.ULfd,[])
//    then begin
//      fProbeManager.ProbeData.IU_ProbenAnalyse(fPI64,
//                                               mProbenAnalysPtr.ULfd,
//                                               true //Honeytrace
//                                               );
//      mProbenAnalysPtr.Honeytrace := true;
//      mRefresh := true;
//    end
//    else mProbenAnalysPtr.Honeytrace := (fProbeManager.ProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger = 1);
//  end; //if
  end;//for

  if mRefresh
  then LadeProbenAnalysen(aPI,
                          [] (* Keine PDF- oder Json-Datne laden *),
                          [THoneytraceActive.htaAktiv]
                          );
end;

function TProbeManager.IstGenehmigt(aPI: int64; aUlfd: Integer; const aPB: string): Boolean;
var
  mVersion: TVersion;
  mCmpPB: Int64;
  mGefunden: Boolean;
  mFehler: TStringlist;
begin
  result := false;
  mGefunden := false;
  mFehler:= TStringlist.Create;
  mVersion:= TVersion.Create;
  try
    mVersion.PbVersion := TProbenAnalyse.StaticGetVersion(aPB);
    if SyncData.LadePerPruefberichtNr(TProbenAnalyse.StaticGetPB(aPB),mVersion.PbVersionInt)
    then begin
      mGefunden := true;
      if(SyncData.qrAuftraege.FieldByName('PiNr').AsLargeInt = aPI)
      and(SyncData.qrAuftraege.FieldByName('P_ULfd').AsInteger = aUlfd)
      then begin
        result := (SyncData.qrAuftraege.FieldByname('Status').AsInteger = 1);
      //  exit;
      end;//if
      mFehler.Add('');
      mFehler.Add(Format('Beim Laden mit PB-Nr "%s" wurde PI%s mit Ulfd %d in der DB gefunden.',
                         [aPB,
                          SyncData.qrAuftraege.FieldByName('PiNr').AsString,
                          SyncData.qrAuftraege.FieldByName('P_ULfd').AsInteger
                         ]));
      mFehler.Add(Format('PI%s und Ulfd %d wären korrekt.', [IntToStr(aPI), aUlfd]));
      mFehler.Add('');
    end;//if

    if SyncData.LadePerUlfd(aPI,aUlfd)
    then begin
      mGefunden := true;
      mCmpPB := TProbenAnalyse.StaticGetPB(aPB);
      if(   (mCmpPB = SyncData.qrAuftraege.FieldByname('PbNr').AsLargeInt)
         and(mVersion.PbVersionInt = SyncData.qrAuftraege.FieldByname('PbKorrNr').AsInteger))
      then begin
        result := (SyncData.qrAuftraege.FieldByname('Status').AsInteger = 1);
        exit;
      end;//if
      mFehler.Add(Format('Beim Laden mit PI "%s" und Ulfd %d wurde PB "%s" in der DB gefunden',
                        [IntToStr(aPI),
                         aUlfd,
                         SyncData.qrAuftraege.FieldByName('PbNr').AsString]));
      mFehler.Add(Format('PB "%S" wäre korrekt.', [aPB]));
      mFehler.Add('');
    end;


    if not mGefunden
    then begin
      mFehler.Add('');
      mFehler.Add('Der Datensatz zum Prüfen der Genehmigung existiert nicht in der DB-View "wpbverlauf_v"');
      mFehler.Add(Format('Weder mit den Parametern PI = %s Ulfd = %d noch mit dem Parameter PB = %s konnte ein Datensatz gefunden werden!',[IntToStr(aPI),aUlfd,aPB]));
      mFehler.Add('');
    end;//if

    mFehler.Insert(0,'Fehler beim Prüfen der Genehmigung!');
    mFehler.Add(cMeldenBeiIT);
    mFehler.Add('TProbeManager.IstGenehmigt');
    raise EGenehmigung.Create(mFehler.Text);
  finally
    mFehler.Free;
    mVersion.Free;
  end;
end;

procedure TProbeManager.LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
var
  mIndex: integer;
  mPruefSatz: TPruefsatz;
  mPtrProbe: TProbe;
  I: Integer;
begin
  KundenListe.Clear;
  KundenListe.FuelleAusLadis;
  KundenListe.Sort(TKundenListe.TSortKundeNr.Create);
  AnalysenListe.Clear;
  AnalysenListe.FuelleAusLadis;
  AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);

  if not ProbenListe.FindFirst(aPI, mPtrProbe)
  then begin
    if not ProbenListe.AddEineProbe(aPI)
    then begin
      SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
      exit;
    end;
    mPtrProbe := ProbenListe.Last;
  end;


  if(aUlfd <= 0)
  then begin
    for I := 1 to MaxPruefAuftrag
    do LadeEinenPruefauftragPrim(aPI,i);
  end
  else LadeEinenPruefauftragPrim(aPI,aULfd);
end;

procedure TProbeManager.LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
var
  mIndex: integer;
  mPruefSatz: TPruefsatz;
  I: Integer;
begin
  mPruefSatz := PruefsatzListe.FindPI_Ulfd(aPI, aULfd);
  if(not Assigned(mPruefSatz))
  then begin
    //  Speicher wird für mPrüfAufsatz in AddEinenPrüfauftrag angefordert.
    if not PruefsatzListe.AddEinenPruefauftrag(aPI, aUlfd, mPruefSatz)
    then begin
      SendMessage(MsgWin, cOnPruefauftragNichtGefunden, Integer(PChar(aPI)), 0);
      exit;
    end;
    PruefsatzToMemTable(mPruefSatz);
  end
  else PruefsatzToMemTable(mPruefSatz);
end;

{{
Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
}
procedure TProbeManager.LadeEinePIausLadis(aPI: int64; aVonPA, aBisPA: integer; aUpdateMode, aMitProtokoll: Boolean);
var
  mPb64 : int64;
  mProbe: TProbe;
  mLadisProbe: ProbenType;
  mPiStr,mPbStr,mPruefKey: string;
  mPruefsatz: TPruefsatz;
  mLadisPruefSatz: PruefType;
  mPaSatzNr,I:Integer;
  mVersion: TVersion;
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
  mPiDat: integer;
  mPiDatum: TDateTime;
  mFaktuSatz : TFaktuTyp;
begin
  mVersion:= TVersion.Create;
  FillChar(mLadisAnalyse,SizeOf(mLadisAnalyse),0);
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  mProbe:= TProbe.Create;
  mFaktuSatz := TFaktuTyp.Create;
  try
    mPiStr := IntToStr(aPI);
    mPiDat := TProbe.StaticExtractPiDat(mPiStr);
    mPiDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);

    if not mProbe.LoadProbe(mPiStr)
    then exit;

    mLadisProbe := mProbe.LadisProbe;
    for I := 1 to Length(mLadisProbe.PruefAuftrag)
    do begin
      if((mLadisProbe.PruefAuftrag[i].Art > 0)
      and(mLadisProbe.PruefAuftrag[i].PaNr > 0))
      then begin
        mPruefsatz:= TPruefsatz.CreateSimple;
        try
          mPruefKey := GetPruefKey(mLadisProbe.PIDat,
                                   mLadisProbe.PILfd,
                                   i);

          if not mPruefsatz.LoadPruefsatz(mPruefKey)
          then Continue;

          if not mAnalyse.LoadAnalyse(mLadisProbe.PruefAuftrag[i].Art,
                                      false // Ganze Analysen-Nr zum laden verwenden
                                     )
          then Continue;

          if(        (aVonPA > 0)and(aBisPA > 0)
             and not (InRange(mLadisProbe.PruefAuftrag[i].PaNr,aVonPA,aBisPA))
             )
          then Continue;

          mLadisPruefSatz := mPruefsatz.LadisPruefsatz;
          mLadisAnalyse := mAnalyse.LadisAnalyse;

          // mtProbenAnalyse
          if (not ProbeData.mtProbenAnalyse.Locate('PI;Ulfd',VarArrayOf([aPI,i]),[]))
          and not aUpdateMode
          then ProbeData.mtProbenAnalyse.Append()
          else ProbeData.mtProbenAnalyse.Edit();

          ProbeData.mtProbenAnalyse['PI'] := aPI;
          ProbeData.mtProbenAnalyse['AnalyseNr'] := mLadisProbe.PruefAuftrag[i].Art;
          ProbeData.mtProbenAnalyse['Ulfd'] := i;
          ProbeData.mtProbenAnalyse['Analysename'] := Strip(mLadisAnalyse.Oberbegriff);
          ProbeData.mtProbenAnalyse['PA'] := mLadisProbe.PruefAuftrag[i].PaNr;
          ProbeData.mtProbenAnalyse['NeuePA'] := mLadisProbe.PruefAuftrag[i].PaNr;
          ProbeData.mtProbenAnalyse['PAausPruef'] := mLadisPruefSatz.PaNr;
          ProbeData.mtProbenAnalyse['VersionNr'] := mLadisPruefSatz.PbKorrNr;
          ProbeData.mtProbenAnalyse['PruefPIdatum'] := TConvertDatum.StaticIntDateToDateTime(mLadisPruefSatz.PiDat);
          ProbeData.mtProbenAnalyse['PruefPBdatum'] := TConvertDatum.StaticIntDateToDateTime(mLadisPruefSatz.PbDat);
          ProbeData.mtProbenAnalyse['ProbePIdatum'] := TConvertDatum.StaticIntDateToDateTime(mLadisProbe.PIDat);

          if mFaktuSatz.LadeFaktuSatzPA(mLadisProbe.PruefAuftrag[i].PaNr)
          then begin
            ProbeData.mtProbenAnalyse['FaktuPiDatum'] := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.LadisLafaktuSatz.PiDat);
            ProbeData.mtProbenAnalyse['FaktuPaDatum'] := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.LadisLafaktuSatz.PaDat);
            ProbeData.mtProbenAnalyse['FaktuDatum'] := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.LadisLafaktuSatz.FaktuDat);
          end;//if

          if(not aUpdateMode)
          then ProbeData.mtProbenAnalyse['Select'] := 0;

          mPbStr := TPruefsatz.StaticGetPB(mLadisProbe.PruefAuftrag[i].PBDat,
                                           mLadisProbe.PruefAuftrag[i].PBLfd,
                                           0 // Versions-Nr
                                          );
          TryStrToInt64(mPbStr,mPb64);
          ProbeData.mtProbenAnalyse['PB'] := mPb64;
          ProbeData.mtProbenAnalyse['PBmitVersionsNr']:= TPruefsatz.StaticGetPB(mLadisPruefSatz);

          mPaSatzNr := FaktuVz.ReadInt(mLadisProbe.PruefAuftrag[i].PaNr);
          if (mPaSatzNr = 0)
          then begin
            ProbeData.mtProbenAnalyse['Exists'] := Integer(TPaPruefStatus.ExistiertNicht);

            if aMitProtokoll
            then fFaktuProtokoll.AddFehlerEintrag(Format('PI%s Analyse-Name %s Analyse-Nr. %d Ulfd %d -> PA %d existiert nicht ',
                                                          [mPiStr,
                                                           ProbeData.mtProbenAnalyse.FieldByName('Analysename').AsString,
                                                           ProbeData.mtProbenAnalyse.FieldByName('AnalyseNr').AsInteger,
                                                           ProbeData.mtProbenAnalyse.FieldByName('Ulfd').AsInteger,
                                                           mLadisProbe.PruefAuftrag[i].PaNr]));
          end
          else ProbeData.mtProbenAnalyse['Exists'] := Integer(TPaPruefStatus.Existiert);

          ProbeData.mtProbenAnalyse.Post;
        finally
          mPruefsatz.Free;
        end;
      end;//if
    end;//for
  finally
    mFaktuSatz.Free;
    mAnalyse.Free;
    mVersion.Free;
    mProbe.Free;
  end;
end;

procedure TProbeManager.LadeEineProbe(const aPI: string);
begin
  if ProbenListe.AddEineProbe(aPI)
  then begin

  end
  else SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
end;

{{
Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
}
procedure TProbeManager.LadePIausLadis(aVonPI, aBisPI: int64; aVonPA, aBisPA: integer; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean);
const
  cMaxProben = 1000;
var
  mAktuellePI,
  mPb64, mBisPI: int64;
  mAnzahlTage: Double;
  mPiDat: integer;
  mHeute,
  mPiDatum,
  mPiVonDatum,
  mPiBisDatum: TDateTime;
  mLetzteLfd,
  mBisPI_LetzteLfd,mAnzahl : integer;
  mPiStr,mVonPiStr,mBisPiStr:string;
begin
  ProbeData.mtProbenAnalyse.DisableControls;

  if (aEmptyDatasets)
  then begin
    ProbeData.mtProbenAnalyse.Close;
    ProbeData.mtProbenAnalyse.CreateDataSet;
  end; //if

  mHeute := now();
  // Von PI
  mPiStr := IntToStr(aVonPI);
  mVonPiStr := mPiStr;
  mPiDat := TProbe.StaticExtractPiDat(mPiStr);
  mPiVonDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);
  // Bis PI
  mPiStr := IntToStr(aBisPI);
  mBisPiStr := mPiStr;
  mPiDat := TProbe.StaticExtractPiDat(mPiStr);
  mPiBisDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);
  // Im Moment ist die maximale pro Mann Zahl, die täglich anfällt, weit unter 1000.
  mLetzteLfd := 1000; // TProbe.StaticExtractPiLfd(mPiStr);
  mBisPI_LetzteLfd := Min(TProbe.StaticExtractPiLfd(mPiStr),1000);
  TryStrToInt64(mPiStr,mBisPI);

  mAnzahlTage := DaySpan(mPiVonDatum,mPiBisDatum) + 1;
  mAnzahl := cMaxProben;

  if aMitProtokoll
  then begin
    fFaktuProtokoll.ProtokollStart;
    fFaktuProtokoll.AddProtokollEintrag(Format('PA von PI%s bis PI%s werden geprüft',[mVonPiStr,mBisPiStr]));
  end;//if

  try
    mAktuellePI := aVonPI;
    while(mAktuellePI <= mBisPI)
    do begin
      try
        LadeEinePIausLadis(mAktuellePI,
                           aVonPA,
                           aBisPA,
                           aUpdateMode,
                           aMitProtokoll);
      finally
        mPiStr := IntToStr(mAktuellePI);
        if(TProbe.StaticExtractPiLfd(mPiStr) >= mLetzteLfd)
        then begin
          mPiDat := TProbe.StaticExtractPiDat(mPiStr);
          mPiDatum := TConvertDatum.StaticIntDateToDateTime(mPiDat);
          mPiDatum := IncDay(mPiDatum);
          mPiDat := DatumVali(FormatDateTime('dd.mm.yyyy', mPiDatum));
          mPiStr := GetPiKey(mPiDat, 1);
          TryStrToInt64(mPiStr,mAktuellePi);
        end
        else Inc(mAktuellePI);
      end;
    end;//while
  finally
    ProbeData.mtProbenAnalyse.Filtered := false;
    ProbeData.mtProbenAnalyse.EnableControls;

    if aMitProtokoll
    then begin
      if (fFaktuProtokoll.FehlerListe.Count <= 1)
      then fFaktuProtokoll.AddProtokollEintrag('Alle PA sind vorhanden!');

      fFaktuProtokoll.ProtokollEnde;
    end;//if
  end;
end;

procedure TProbeManager.LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
var
  mPIStr: string;
  I: Integer;
  mLadisProbe: ProbenType;
  mMonatJahrListe: TNummernListe;
begin
  ProbenListe.Clear;
  mMonatJahrListe := TNummernListe.Create;
  LadisDB.mtProbe.DisableControls;
  LadisDB.mtProbe.ReadOnly := False;
  try
    for I := 1 to 12
    do begin
      mPIStr := Copy(IntToStr(aJahr), 3, 2);
      mPIStr := mPIStr + JclStrings.StrPadLeft(IntToStr(I), 2, '0');
      mPIStr := mPIStr + '010001';
      FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
      mLadisProbe.PIDat := TProbe.StaticExtractPiDat(mPIStr);
      mMonatJahrListe.Add(GetMJausDat(mLadisProbe.PIDat));
    end; // for

    if (mMonatJahrListe.Count > 0)
    then begin
      ProbenListe.FuelleAusArchiv(mMonatJahrListe);

      for I := 0 to ProbenListe.Count - 1
      do LadisDB.IU_Probe(ProbenListe[I]);
    end;

    aDatasource.Dataset := LadisDB.mtProbe;
    LadisDB.mtProbe.ReadOnly := true;
    LadisDB.mtProbe.EnableControls;
  finally
    mMonatJahrListe.Free;
  end;
end;

procedure TProbeManager.LadeProbenAnalysen(aPI: int64; aProbenAnalyseFields: array of TProbenAnalyseFields; aHoneytraceStatus: array of THoneytraceActive);
begin
  fProbeData.LadeProbenAnalysePI(aPI,
                                 aProbenAnalyseFields,
                                 aHoneytraceStatus
                                 );
end;

procedure TProbeManager.LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
var
  i : integer;
  mCmpJahr: Integer;
  mProgressbarData: TProgressbarHelper;
  mModuloWert : integer;
  mOrgFilterStatus : Boolean;
begin
  Abbruch := false;
  mOrgFilterStatus := LadisDB.mtPruef.Filtered;
  PruefsatzListe.Abbruch := false;
  PruefsatzListe.onAbbruch := aAbbruchFn;
  PruefsatzListe.NurLaufende := aNurLaufende;
  ProbenListe.Abbruch := false;
  ProbenListe.onAbbruch := aAbbruchFn;
  ProbenListe.NurLaufende := aNurLaufende;

  ProbenListe.Clear;
  ProbenListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(ProbenListe.Count = 0)
  then begin
    LadisMessage('Keine Proben gefunden');
    exit;
  end;

  PruefsatzListe.Clear;
  PruefsatzListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(PruefsatzListe.Count = 0)
  then begin
    LadisMessage('Keine Prüfaufträge gefunden');
    exit;
  end;

  KundenListe.Clear;
  KundenListe.FuelleAusLadis;
  AnalysenListe.Clear;
  AnalysenListe.FuelleAusLadis;

  mProgressbarData:= TProgressbarHelper.Create(Integer(self), aAbbruchFn);
  try
    mProgressbarData.Info := 'Lade Prüf-Aufträge';
    mProgressbarData.UntenText := '';
    mProgressbarData.Max := PruefsatzListe.count;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarData));

    LadisDB.mtPruef.LogChanges := false;
    LadisDB.mtPruef.DisableControls;
    LadisDB.mtPruef.Filtered := False;

    AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);
    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    KundenListe.Sort(TKundenListe.TSortKundeNr.Create);
    mModuloWert := Max(1, (PruefsatzListe.count-1) div 100);
    mProgressbarData.StepCount := mModuloWert;

    for I := 0 to PruefsatzListe.count-1
    do begin
      if Abbruch
      then exit;

      mProgressbarData.UntenText := Format('%d/%d',[i+1,PruefsatzListe.count]);
      PruefsatzToMemTable(PruefsatzListe[i]);

      if(i mod mModuloWert = 0)
      then begin
        PostMessage(MsgWin,cOnPruefsatzInMemTable,0,0);
        Application.ProcessMessages;
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));
      end; //if
    end; //for
    LadisDB.mtPruef.LogChanges := true;
    LadisDB.mtPruef.Filtered := mOrgFilterStatus;
    LadisDB.mtPruef.First;
    LadisDB.mtPruef.EnableControls;
  finally
    mProgressbarData.Info := '';
    mProgressbarData.UntenText := '';
    PostMessage(MsgWin,cOnPruefsatzInMemTable,Integer(TProgressbarAction.pbaEnd),0);
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
    Application.ProcessMessages;
    mProgressbarData.Free;
  end;
end;

procedure TProbeManager.LoeschePA_ID(aID: Integer);
begin
  fProbeData.LoeschePA_ID(aID);
end;

procedure TProbeManager.LoeschePA_Nr(aPA_Nr: Integer);
begin
  fProbeData.LoeschePA_Nr(aPA_Nr);
end;

procedure TProbeManager.LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
begin
  fProbeData.LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID);
end;

procedure TProbeManager.onDestroyFehlerForm(aSender: TObject);
begin
  fInfoForm := nil;
end;

function TProbeManager.PAaendern(aNeuPA: Integer; aInfo: TStringList; aPI: int64; aULfd: TStringList): Boolean;
var
  i,k,mKundeNr,mUlfd:integer;
  mNr, mSatzNrFaktuVz: integer;
  mFaktuSatz : FaktuType;
  mEvalData: TEvalData;
  mPruefSatz: PruefType;
  mProbe: TProbe;
  mPiStr: string;
  mLadisProbe: ProbenType;
begin
  result := false;
  if(aULfd.Count <= 0)
  then begin
    aInfo.Add('Keine Proben-Analysen zum Setzen einer PA vorhanden!');
    exit;
  end;//if

  mProbe:= TProbe.Create;
  try
    try
      mPiStr := IntToStr(aPI);
      if not mProbe.LoadProbe(mPiStr)
      then begin
        aInfo.Add(Format('Konnte PI%s nicht finden!',[mPiStr]));
        exit;
      end;//if

      mLadisProbe := mProbe.LadisProbe;
      mNr := aNeuPA;
      mKundeNr:=0;

      for I := 0 to aUlfd.Count-1
      do begin
        TryStrToInt(aUlfd[i],mUlfd);
        if not Math.InRange(mUlfd, 1, Length(mLadisProbe.PruefAuftrag))
        then Continue;

        if(mLadisProbe.PruefAuftrag[mUlfd].Art>0)
        then begin
          k := GetKuNrFuerAuftrag(mUlfd,mLadisProbe);
          if mKundeNr = 0
          then mKundeNr := k;     // 1. Kundeneintrag suchen

          if(mKundeNr <> k)
          then begin
            aInfo.Add('Fehler bei mehrfachen Kunden');
            aInfo.Add('Das Setzen einer PA-Nummer funktioniert bei gesplitteten Aufträgen');
            aInfo.Add('nur innerhalb eines Kunden. Einen Bereich für einen Kunden auswählen');
            aInfo.Add('und dann diese Funktion erneut anwählen!');
            exit;
          end;//if
        end;//if
      end;//for

      if (mNr=0)
      then mSatzNrFaktuVz:=0
      else mSatzNrFaktuVz:=FaktuVz.ReadInt(mNr);

      if (mSatzNrFaktuVz>0)
      then begin
        fSeek(fFaktu,mSatzNrFaktuVz);
        fRead(fFaktu,mFaktuSatz);

        if (mFaktuSatz.KuNr <> mKundeNr)
        then begin
          aInfo.Add(Format('Die PA-Nr. %s ist dem Kunden mit der Nr. %s zugeordnet.', [Stri(mNr),Stri(mFaktuSatz.KuNr)]));
          exit;
        end;

        if (mFaktuSatz.PiDat <> mLadisProbe.PIDat)
        then aInfo.Add(Format('Achtung! Das Datum zur PA-Nr. %s ist %s nicht %s !',[Stri(mNr),DatumStri(mFaktuSatz.PiDat),DatumStri(mLadisProbe.PiDat)]));
      end
      else if (mNr>0)
      then FaktuAnlegen(mNr,mKundeNr,mLadisProbe.PiDat);

      mEvalData := TEvalData.Create;
      try
        for i:=0 to aULfd.Count-1
        do begin
          TryStrToInt(aUlfd[i],mUlfd);
          if not Math.InRange(mUlfd, 1, Length(mLadisProbe.PruefAuftrag))
          then Continue;

          if (mLadisProbe.PruefAuftrag[mUlfd].Art>0)
          then begin
            //sn:=PruefVZ.ReadStr(GetPruefKey(aLadisProbe.PiDat,aLadisProbe.PiLfd,i));
            if (mLadisProbe.Abgeschlossen=1)
            then mSatzNrFaktuVz:=ArPruefVZ.ReadStr(GetPruefKey(mLadisProbe.PiDat,mLadisProbe.PiLfd,mUlfd))
            else mSatzNrFaktuVz:=PruefVZ.ReadStr(GetPruefKey(mLadisProbe.PiDat,mLadisProbe.PiLfd,mUlfd));

            if mSatzNrFaktuVz>0
            then begin
              if (mLadisProbe.Abgeschlossen=1)
              then begin
                fSeek(fArPruef,mSatzNrFaktuVz);
                fRead(fArPruef,mPruefSatz);
                mPruefSatz.PaNr:=mNr;
                fSeek(fArPruef,mSatzNrFaktuVz);
                fWrite(fArPruef,mPruefSatz);
                mLadisProbe.PruefAuftrag[mUlfd].PaNr:=mNr;
    //            if Assigned(FUniLabSql) then
    //            begin
    //              mPiKey := GetPiKey(PSatz.PIDat,PSatz.PiLfd);
    //              FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey,PSatz.ULfd) ,PSatz.PaNr);
    //            end;
              end
              else begin
                fSeek(fPruef,mSatzNrFaktuVz);
                fRead(fPruef,mPruefSatz);
                mPruefSatz.PaNr:=mNr;
                fSeek(fPruef,mSatzNrFaktuVz);
                fWrite(fPruef,mPruefSatz);
                mLadisProbe.PruefAuftrag[mUlfd].PaNr:=mNr;
    //            if Assigned(FUniLabSql) then
    //            begin
    //              mPiKey := GetPiKey(PSatz.PIDat,PSatz.PiLfd);
    //              FUniLabSql.UpdatePA(FUniLabSql.sucheAuftrag(mPiKey,PSatz.ULfd) ,PSatz.PaNr);
    //            end;
              end;//if
              TEvalDB.AddPruefsatz(mPruefSatz, mEvalData.PruefListe, TAktion.akKeine, Trim(Strip(Zugriff.Vorname)+' '+Strip(Zugriff.Nachname)));
            end;//if
          end;//if
        end;//for

        if (mEvalData.PruefListe.Count > 0)
        then begin
          mEvalData.Probe.LadisProbe := mLadisProbe;
          // SendMessage sendet die Daten "mEvalaLadisProbe" für die Synchronisation der DB
          // und wartet auf die vollständige Abarbeitung der Nachricht.
          // Wichtig, da der Speicher für die Daten sonst evt. zu früh freigegeben wird.
          // Sie unten (mEvalaLadisProbe.Free)
          SendMessage(Application.MainFormHandle, cOnEvalDB_Call, Integer(mEvalData), 0);
        end;//if
      finally
        mEvalData.Free;
      end;

      if (mLadisProbe.Abgeschlossen=1)
      then SaveArProbe(mProbe.SatzNr,mLadisProbe)
      else SaveProbe(mProbe.SatzNr,mLadisProbe);

      result := true;
    except
      on E:Exception
      do raise ELadisException.Create('TProbeManager.PAaendern'+#13#10+E.Message);
    end;
  finally
    mProbe.Free;
  end;
end;

procedure TProbeManager.PaInfo(aVonPA, aBisPA: integer; aEmptyDataset: Boolean = true);
var
  mFaktuSatz: TFaktuTyp;
  s: string;
  mVonPI, mBisPI: Int64;
  mPiListe: TStringList;
  I: Integer;
  mProbe: TProbe;
begin
  if(aVonPA < 1)or(aBisPA < 1)
  then exit;

  mPiListe:= TStringList.Create;
  mFaktuSatz := TFaktuTyp.Create();
  mProbe:= TProbe.Create;
  try
    mPiListe.Sorted := true;
    mPiListe.Duplicates := TDuplicates.dupIgnore;

    if(aBisPA < aVonPA)
    then raise Exception.Create('Bis PA ist größer als Von PA');

    for I := aVonPA to aBisPA
    do begin
      if not mFaktuSatz.LadeFaktuSatzPA(i)
      then Continue;

      mPiListe.Add(GetPiKey(mFaktuSatz.LadisLafaktuSatz.PiDat,1));
    end;//for

    if(mPiListe.Count < 0)
    then exit;

    // In mPiListe sind über das Feld mFaktuSatz.LadisLafaktuSatz.PiDat die in Frage kommenden PI sortiert eingetragen.
    // In mPiListe[0] ist also die kleinste und in mPiListe[mPiListe.Count-1] die größte PI.
    // VonPI
    TryStrToInt64(mPiListe[0],mVonPI);
    // BisPI
    s := GetPiKey(TProbe.StaticExtractPiDat(mPiListe[mPiListe.Count-1]),9999);
    TryStrToInt64(s,mBisPI);

    LadePIausLadis(mVonPI,
                   mBisPI,
                   aVonPA,
                   aBisPA,
                   aEmptyDataset,
                   false, // Kein UpdateMode
                   false // Mit Protokoll
                   );

  finally
    mProbe.Free;
    mPiListe.Free;
    mFaktuSatz.Free;
  end;
end;

procedure TProbeManager.PBtoPortal;
var
  mAltIndex: integer;
  mPtrProbe: TProbe;
  mInfo: TStringlist;
  mPtrAnalyse: TAnalyse;
  mDateiname: string;
  mOk: Boolean;
  mPtrPruefSatz: TPruefsatz;
  mFehlerID: Integer;
begin
  LadisDB.mtPruef.DisableControls;
  mInfo:= TStringlist.Create;
  try
    PruefsatzListe.Sort(TPruefsatzListe.TSortUlfd.Create);
    AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);
    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    mAltIndex := LadisDB.mtPruefID.AsInteger;
    fProbeManagerInfo.FehlerMemData.mtFehler.DisableControls;
    fProbeManagerInfo.FehlerMemData.mtFehler.EmptyDataSet;
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      try
        if(LadisDB.mtPruefOk.AsInteger = 1)
        then begin
          mInfo.Clear;
          mOk := true;
          mDateiname := '';
          //
          if (not ProbenListe.FindFirst(LadisDB.mtPruefPI.AsString,mPtrProbe, true))
          then mInfo.Add(Format('Probe nicht gefunden',[LadisDB.mtPruefPI.AsString]));

          if(mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art <= 0)
          then mInfo.Add(Format('Probe %s --- Analyse mit Lfd-Nr. %d --- Analyse-Nr. nicht vorhanden',
                                  [LadisDB.mtPruefPI.AsString,
                                   LadisDB.mtPruefULfd.AsInteger]));

          mPtrAnalyse := AnalysenListe.FindByAnalyseNr(mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art, true);
          if not Assigned(mPtrAnalyse)
          then mInfo.Add(Format('Analyse %d nicht in Arbeitsliste vorhanden!',[mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art]));

          if(not mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].PruefErgebnis in [1..3])
          then mInfo.Add(Format('Probe %s --- Analyse %d mit Lfd-Nr. %d --- Prüf-Ergebnis für PB unzulässig!',
                                  [LadisDB.mtPruefPI.AsString,
                                   mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,
                                   LadisDB.mtPruefULfd.AsInteger]));

          if(LadisDB.mtPruefPbNr.AsLargeInt <= 0)
          then mInfo.Add(Format('Probe %s --- Analyse %d mit Lfd-Nr. %d --- Keine PB-Nummer vorhanden!',
                                  [LadisDB.mtPruefPI.AsString,
                                   mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,
                                   LadisDB.mtPruefULfd.AsInteger]));


          // Wenn nichts in mInfo steht, ist alles ok.
          if(mInfo.Count = 0)
          then begin
            mPtrPruefSatz := PruefsatzListe.FindPI_Ulfd(LadisDB.mtPruefPI.AsString,
                                                     LadisDB.mtPruefULfd.AsInteger,
                                                     true // Ist sortiert
                                                     );
            if(Assigned(mPtrPruefSatz))
            then begin
              mDateiname := LogExportPB2Web(mPtrPruefSatz.LadisPruefsatz,
                                            LadisDB.mtPruefKundeNummer.AsInteger);
              mInfo.Add(Format('Daten in Datei "..\%s" geschrieben',[mDateiname]));
            end else
            begin
              mOk := false;
              mInfo.Add('Prüfsatz nicht in Arbeitsliste vorhanden!');
            end;//if
          end else mOk := false;

          if fProbeManagerInfo.FehlerMemData.mtFehler.Locate('PB',LadisDB.mtPruefPbNr.Text,[])
          then mFehlerID := fProbeManagerInfo.FehlerMemData.mtFehler.FieldByName('ID').AsInteger
          else mFehlerID := 0;

          fProbeManagerInfo.AddFehler(LadisDB.mtPruefPI.AsLargeInt,
                                      LadisDB.mtPruefPbNr.Text,
                                      LadisDB.mtPruefAnalyseart.AsInteger,
                                      LadisDB.mtPruefAnalyseName.AsString,
                                      LadisDB.mtPruefKundeNummer.AsInteger,
                                      LadisDB.mtPruefKundeName1.AsString,
                                      mInfo.Text,
                                      TPath.GetFileName(mDateiname),
                                      mOk,
                                      0, // ProbeRef wird hier nicht gebraucht
                                      LadisDB.mtPruefULfd.AsInteger,
                                      mFehlerID,
                                      fhlProbeManager
                                      );

        end;
      finally
        LadisDB.mtPruef.Next;
      end;
    end;//while

    LadisDB.mtPruef.Locate('ID',mAltIndex,[]);
    fProbeManagerInfo.FehlerMemData.mtFehler.First;
    fProbeManagerInfo.FehlerMemData.mtFehler.EnableControls;

    ShowInfo(nil,'Info --- "PB in Portal"');
  finally
    mInfo.Free;
    LadisDB.mtPruef.EnableControls;
  end;
end;

procedure TProbeManager.PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
var
  mKundeNr: Integer;
  mFirma: string;
  mAnalysenName: string;
  mPtrAnalyse: TAnalyse;
  mLadisProbe: ProbenType;
  mPtrProbe: TProbe;
  mPrtKunde: TKunde;
begin
  mKundeNr := 0;
  mFirma := '';
  mAnalysenName := '';

  mPtrAnalyse := AnalysenListe.FindByAnalyseNr(aPruefsatz.LadisPruefsatz.Analyseart, true);
  if Assigned(mPtrAnalyse)
  then mAnalysenName := Strip(mPtrAnalyse.LadisAnalyse.Oberbegriff);
  //
  if(ProbenListe.FindFirst(aPruefsatz.GetPI,mPtrProbe, true))
  then begin
    mLadisProbe := mPtrProbe.LadisProbe;
    mPrtKunde := KundenListe.FindByKundeNr(GetKuNrFuerAuftrag(aPruefsatz.LadisPruefsatz.ULfd, mLadisProbe), true);
    if Assigned(mPrtKunde)
    then begin
      mFirma := Strip(mPrtKunde.LadisKunde.Firma);
      mKundeNr := mPrtKunde.LadisKunde.Nummer;
    end;
  end;

  LadisDB.IU_Pruef(aPruefsatz,
                   aRefToProbe,
                   mKundeNr,
                   mFirma,
                   mAnalysenName);
end;

procedure TProbeManager.RepairProben(aNurPruefen: Boolean);
var
  I: Integer;
  mProbePtr : TProbe;
  mProbenPruefsatzListe: TPruefsatzListe;
  mSorter : TPruefsatzListe.TSortPI;
begin
exit;
// TODO -cReparatur: RepairProben
//
  mProbenPruefsatzListe:= TPruefsatzListe.Create;
  mSorter := TPruefsatzListe.TSortPI.Create;
  try
    fPruefsatzListe.Sort(mSorter);
    for I := 0 to fProbenListe.Count - 1
    do begin
      mProbePtr := fProbenListe[i];
      mProbenPruefsatzListe.Clear;
      fPruefsatzListe.ExtractPI(mProbePtr.GetPI,
                                mProbenPruefsatzListe,
                                true //ist sortiert
                                );
      mProbePtr.Repair(mProbenPruefsatzListe,
                       aNurPruefen,
                       fProtokoll);
    end;//for
  finally
    mSorter.Free;
    mProbenPruefsatzListe.Free;
  end;
end;

procedure TProbeManager.SaveProtokoll;
begin
  ForceDirectories(ProtokollOrdner);

  if (Trim(fProtokoll.Text) = '')

  then exit;

  fProtokoll.Insert(0,FormatDateTime('dd.mm.yyyy hh:nn:ss', now));
  fProtokoll.Add('');

  TFile.AppendAllText(TDatei.StaticUniqueFileName(ProtokollOrdner,cProtokollDatei, cProtokollDateiExt,uqfTag),fProtokoll.Text);
end;

procedure TProbeManager.SetAbbruch(Value: Boolean);
begin
  fAbbruch := Value;
  ProbenListe.Abbruch := Value;
  PruefsatzListe.Abbruch := Value;
end;

procedure TProbeManager.SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
var
  i: integer;
  mSuchListe: TProbenAnalysePA_Liste;
  j, mSuchIndex: Integer;
begin
  mSuchListe:= TProbenAnalysePA_Liste.Create;
  try
    aPA_ProbenanalysenListe.SortPI;

    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do SetPA_DB_ID(aPA_ProbenanalysenListe, aPA_ProbenanalysenListe[i].PI);

    fProbeData.qrPA_Master.Close;
  finally
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPI: int64; aSorted: Boolean = true);
var
  i,mSuchIndex : integer;
  mSuchListe: TProbenAnalysePA_Liste;
begin
  mSuchListe:= TProbenAnalysePA_Liste.Create;
  try
    if not aSorted
    then aPA_ProbenanalysenListe.SortPI;

    if (fProbeData.LadePA_Detail_PI(IntToStr(aPI)))
    then begin
      mSuchListe.Clear;
      if aPA_ProbenanalysenListe.FindPI(aPI,
                                        mSuchListe,
                                        true // ist sortiert
                                        )
      then begin
        for i := 0 to mSuchListe.Count - 1
        do begin
          mSuchIndex := aPA_ProbenanalysenListe.IndexOf(mSuchListe[i]);

          if(mSuchIndex > -1)
          and (fProbeData.qrPA_Detail.Locate('Ulfd',aPA_ProbenanalysenListe[mSuchIndex].ULfd,[]))
          then begin
            TProbenAnalysePA(aPA_ProbenanalysenListe[mSuchIndex]).SafePA_ID := fProbeData.qrPA_Detail.FieldByName('SafePA_ID').AsInteger;
            TProbenAnalysePA(aPA_ProbenanalysenListe[mSuchIndex]).SafePAPIAnalyse_ID := fProbeData.qrPA_Detail.FieldByName('SafePAPIAnalyse_ID').AsInteger;
          end;//if
        end;//for
      end;//if
    end;//if

    fProbeData.qrPA_Detail.Close;
  finally
    mSuchListe.Free;
  end;
end;

{{
Es wird in der Datenbank die Routine „U_SafePA_RgNr“  aufgerufen,
in der nach der Rechnungsnummer gesucht wird, die dann gegebenenfalls eingetragen wird.
}
procedure TProbeManager.SetPA_RechnungsNr(aPA_Nr: Integer);
begin
  fProbeData.SetPA_RechnungsNr(aPA_Nr);
end;

procedure TProbeManager.ShowInfo(aOwner: TComponent; const aCaption: string = 'Info');
var
  mMenuItem : TMenuItem;
  I: Integer;
begin
  if not Assigned(fInfoForm)
  then begin
    fInfoForm := TFehlerForm.Create(aOwner,self.ProbeManagerFehler);
    fInfoForm.Caption := aCaption;
    fInfoForm.OnDestroy := onDestroyFehlerForm;
    fInfoForm.mnOeffnePB_PDF.Visible := false;
    fInfoForm.mnAllePbOk.Visible := False;
    fInfoForm.mnAlleNichtOk.Visible := false;
    fInfoForm.mnAlleNochmalPruefen.Visible := false;
    fInfoForm.mnExtra01.Visible := False;
  end;//if

  fInfoForm.Show;
  Application.ProcessMessages;
end;

procedure TProbeManager.SortPruefDataset(const aIndexFieldName: string);
begin
  LadisDB.mtPruef.IndexFieldNames := aIndexFieldName;
end;

function TProbeManager.SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
begin
  result := fProbeData.SpeicherPA(aPA_Nr,
                                  aPA_Version,
                                  aKundennummer,
                                  aCreatedOn,
                                  aIsActive,
                                  aRechnungsnummer,
                                  aCreatedByID,
                                  aPA_Bemerkung,
                                  aSafePA_ID);
end;

function TProbeManager.SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aSafePAPIAnalyse_ID: Integer = 0): Integer;
begin
  result := fProbeData.SpeicherPA_PI_Analyse(aSafePA_ID,
                                             aPI,
                                             aPI_PA_Bemerkung,
                                             aUlfd,
                                             aAnalyseart,
                                             aSafePAPIAnalyse_ID
                                             );
end;

procedure TProbeManager.SpeicherProbenAnalyse(aProbenAnalyseListe: TProbenAnalysenListe);
var
  I: Integer;
  mProbenAnalysePtr: TProbenAnalyse;
  mPI_Liste: TStringlist;
  mBemerkung_Liste: TProbenAnalysenListe;
  mSuchListe: TProbenAnalysenListe;
  mPI64: Int64;
  j,mIndex: Integer;
begin
  if (aProbenAnalyseListe.Count <= 0)
  then exit;

  mSuchListe:= TProbenAnalysenListe.Create;
  mPI_Liste:= TStringlist.Create;
  mBemerkung_Liste := TProbenAnalysenListe.Create;
  try
    mPI_Liste.Sorted := true;
    mPI_Liste.Duplicates := TDuplicates.dupIgnore;

    aProbenAnalyseListe.Sort_PA();
    for I := 0 to aProbenAnalyseListe.Count - 1
    do begin
      mProbenAnalysePtr := TProbenAnalyse(aProbenAnalyseListe[i]);

      if (Trim(mProbenAnalysePtr.PIPABemerkung) <> '')
      then begin
        mBemerkung_Liste.Sort_PI_PA;
        if not mBemerkung_Liste.FindPI_PA(mProbenAnalysePtr.PI,
                                          mProbenAnalysePtr.PA,
                                          mSuchListe,
                                          true (* sorted*) )
        then mBemerkung_Liste.Add(mProbenAnalysePtr);
      end;//if

      mPI_Liste.Add(IntToStr(mProbenAnalysePtr.PI));
    end;//for

    aProbenAnalyseListe.Sort_PI_PA();
    for I := 0 to mBemerkung_Liste.Count - 1
    do begin
      mProbenAnalysePtr := TProbenAnalyse(mBemerkung_Liste[i]);
      mSuchListe.Clear;
      if aProbenAnalyseListe.FindPI_PA(mProbenAnalysePtr.PI,
                                       mProbenAnalysePtr.PA,
                                       mSuchListe,
                                       true (* sorted*) )
      then begin
        for j := 0 to mSuchListe.Count - 1
        do begin
          mIndex := aProbenAnalyseListe.IndexOf(mSuchListe[j]);

          if (mIndex > -1)
          then aProbenAnalyseListe[mIndex].PIPABemerkung := mProbenAnalysePtr.PIPABemerkung;
        end;//for
      end;//if
    end;//for

    aProbenAnalyseListe.SortPI_Ulfd();
    for I := 0 to mPI_Liste.Count - 1
    do begin
      TryStrToInt64(mPI_Liste[i],mPI64);
      mSuchListe.Clear;
      if aProbenAnalyseListe.FindPI(mPI64,
                                    mSuchListe,
                                    true //sorted
                                    )
      then begin
        LadeProbenAnalysen(mPI64,
                           [] (* Keine PDF- oder Json-Daten laden *),
                           [THoneytraceActive.htaAktiv] );

        for j := 0 to mSuchListe.Count - 1
        do begin
          mProbenAnalysePtr := TProbenAnalyse(mSuchListe[j]);
          { TODO : Honeytrace }
          if not ProbeData.qrProbenAnalyse.Locate('Ulfd',mProbenAnalysePtr.ULfd,[])
          then ProbeData.I_ProbenAnalyse( mProbenAnalysePtr.PI,
                                          mProbenAnalysePtr.ULfd,
                                          mProbenAnalysePtr.PA,
                                          mProbenAnalysePtr.HoneytraceModus,
                                          mProbenAnalysePtr.PIPABemerkung,
                                          Calls.ZugriffKomplettName,
                                          mProbenAnalysePtr.PbMitVersion,
                                          mProbenAnalysePtr.PDF_DB_ID
                                          )
          else ProbeData.U_ProbenAnalyse( mProbenAnalysePtr.PI,
                                          mProbenAnalysePtr.ULfd,
                                          mProbenAnalysePtr.PA,
                                          mProbenAnalysePtr.HoneytraceModus,
                                          mProbenAnalysePtr.PIPABemerkung,
                                          mProbenAnalysePtr.PbMitVersion,
                                          ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger,
                                          mProbenAnalysePtr.PDF_DB_ID
                                         );
        end;//for
      end;//if
    end;//for
  finally
    mBemerkung_Liste.Free;
    mPI_Liste.Free;
    mSuchListe.Free;
   end;
end;

class procedure TProbeManager.StaticDoPA_Nachtragen;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.DoPA_Nachtragen;
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticDoRepair(aAbDatum: TDateTime = 0);
var
  mProbeManager: TProbeManager;
  mInifile: TInifile;
  mNurInfo,
  mTraceAction,
  mTageZurueck: integer;
  s: string;
  mAbDatum: TDateTime;
begin
  mAbDatum := aAbDatum;
  mTraceAction := 0;

  if(aAbDatum = 0)
  then begin
    mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
    try
      s := mInifile.ReadString('Duplikate','TageZurueckDuplikatKontrolle','180');

      if not TryStrToInt(s,mTageZurueck)
      then mTageZurueck := 180;

      s := mInifile.ReadString('Duplikate','TraceDuplicateAction','0');
      TryStrToInt(s,mTraceAction);

      s := mInifile.ReadString('Duplikate','NurInfo','1');
      TryStrToInt(s,mNurInfo);

      mAbDatum := now - mTageZurueck;
    finally
      mInifile.Free;
    end;
  end;//if

  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.DoRepair(mAbDatum, Boolean(mTraceAction), Boolean(mNurInfo));
  finally
    mProbeManager.Free;
  end;
end;

{{
Abgrenzung offener Prüfberichte
}
class procedure TProbeManager.StaticDoWorkInProgress(aWorkInProgressList: TWorkInProgressList; aDatum: TDateTime; aClearList: Boolean = true);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.DoWorkInProgress(aWorkInProgressList, aDatum, aClearList);
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticEvalProbenAbschluss;
var
  mFileSize : Integer;
  mAbbruch: Boolean;
  mVorlauf: Boolean;
begin
  mAbbruch := false;
  // mFileSize setzen (Laufende Proben)
  mFileSize := fFilesize(fProben);
  mVorlauf := true;
  // Suche nach abzuschliessenden Proben starten
  TLadisProgressForm.StaticShowProgressSingle('Proben abschliessen',
                                              mFileSize,
                                              'Suche abzuschliessende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI nicht aus Listen-Eintrag "%s" erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                i,j,mAnzahlAbgeschlossen : Integer;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                s : string;
                                                mPrArr: PruefArraySatznrType;
                                              begin
                                                aLadisProgressForm.Caption := 'Proben abschliessen';
                                                aLadisProgressForm.ProgressBar1.Max := aLadisProgressForm.Listbox.Count;
                                                aLadisProgressForm.btnAktion.Enabled := true;

                                                if not mVorlauf
                                                and(aLadisProgressForm.Listbox.Count > 0)
                                                then begin
                                                  aLadisProgressForm.SetAktionButtonCaption('Abbruch');
                                                  // Den Anwender fragen, ob er die Proben in  der Liste abschließen möchte.
                                                  if not LadisJaNein(Format('%d Proben abschliessen?',[aLadisProgressForm.Listbox.Count]))
                                                  then begin
                                                    // Der Anwender möchte die Proben NICHT abschließen
                                                    mAbbruch := true;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                    aLadisProgressForm.SetAktionButtonCaption('Fenster schliessen');
                                                    aLadisProgressForm.ListboxItemRightClick := nil;
                                                    aLadisProgressForm.Listbox.Hint := '';
                                                    aLadisProgressForm.Listbox.ShowHint := false;
                                                    exit;
                                                  end;//if
                                                  // Der Anwender möchte die Proben abschließen
                                                  mAnzahlAbgeschlossen := 0;
                                                  aLadisProgressForm.Abbruch := false;
                                                  mProbe:= TProbe.Create;
                                                  try
                                                    aLadisProgressForm.InProgress := true;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;

                                                    for i := 0 to aLadisProgressForm.Listbox.Count-1
                                                    do begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        aLadisProgressForm.InProgress := false;
                                                        aLadisProgressForm.ProgressBar1.Position := 0;
                                                        aLadisProgressForm.btnAktion.Enabled := true;
                                                        break;
                                                      end;//if

                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;

                                                      s := JclStrings.StrKeepChars(aLadisProgressForm.Listbox.Items[i], Typen.cZiffern);
                                                      // Die abzuschließende Probe laden
                                                      if not mProbe.LoadProbe(s)
                                                      // Probe konnte nicht geladen werden
                                                      then Continue;

                                                      aLadisProgressForm.ProgressBar1.StepBy(1);
                                                      Application.ProcessMessages;
                                                      mProbensatz := mProbe.LadisProbe;
                                                      // Abschluß-Daten setzen
                                                      mProbensatz.Abgeschlossen := 1;
                                                      Clear(mPrArr, Sizeof(mPrArr));
                                                      for j := 1 to MaxPruefAuftrag
                                                      do begin
                                                        if (mProbensatz.PruefAuftrag[j].Art > 0)
                                                        then mPrArr[j] := PruefVz.ReadStr(GetPruefKey(mProbensatz.PiDat, mProbensatz.PiLfd, j));
                                                      end; //for
                                                      // Proben-Archiv öffnen
                                                      try
                                                        OpenArchiv(GetMjAusDat(mProbensatz.PiDat));
                                                        // Probe in Archiv speichern
                                                        AddArchiv(mProbensatz, mPrArr);
                                                      finally
                                                        CloseArchiv();
                                                      end;
                                                      // Probe aus offenen Daten löschen
                                                      mProbe.LadisProbe := mProbensatz;
                                                      DelOffen(mProbe.SatzNr, mProbensatz, mPrArr);
                                                      aLadisProgressForm.Listbox.Items[i] := Format('PI %s abgeschlossen',[mProbe.GetPI]);
                                                      Inc(mAnzahlAbgeschlossen);
                                                    end;//for

                                                    aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben abgeschlossen - Fenster schliessen',[mAnzahlAbgeschlossen]));
                                                  finally
                                                    mProbe.Free;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                  end;
                                                end;//if
                                              end,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                pn, sn, i : Integer;
                                                found: Boolean;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                              begin
                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                mProbe:= TProbe.Create;
                                                try
                                                  for sn := 1 to mFileSize-1
                                                  do begin
                                                    FillChar(mProbensatz,SizeOf(mProbensatz),0);
                                                    // Die zu prüfende Probe laden
                                                    LoadProbe(sn, mProbensatz);
                                                    if (mProbensatz.PIDat <= 0)
                                                    // Probe konnte nicht geladen werden
                                                    then continue;

                                                    mProbe.LadisProbe := mProbensatz;
                                                    aLadisProgressForm.ProgressBar1.StepBy(1);
                                                    Application.ProcessMessages;
                                                    // Prüfe, ob die aktuelle Probe nicht abgeschlossen ist, aber jede ihre Analysen
                                                    if mProbe.EvalAbschluss(false, // aAbschlussWennKeineAnalysenVorhanden
                                                                            aLadisProgressForm)
                                                    then begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        break;
                                                      end;//if

                                                      i := aLadisProgressForm.Listbox.Items.Add(Format('PI %s sollte abgeschlossen werden.',[mProbe.GetPI]));
                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;
                                                    end;//if
                                                  end;//for

                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;

                                                  if(aLadisProgressForm.Listbox.Count > 0)
                                                  then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                  else begin
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                    LadisMessage('Keine abzuschliessenden Proben gefunden');
                                                  end;
                                                finally
                                                  mProbe.Free;
                                                  mVorlauf := false;
                                                end;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe / Rechtsklick löscht Zeile', // aListboxHint
                                              //TListboxItemRightClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              begin
                                                if(aListItemIndex < 0)
                                                then exit;

                                                aLadisProgressForm.Listbox.UnselectAll;
                                                aLadisProgressForm.Listbox.Selected[aListItemIndex] := true;

                                                if LadisJaNein('Zeile löschen?')
                                                then aLadisProgressForm.Listbox.Items.Delete(aListItemIndex);

                                                if(aLadisProgressForm.Listbox.Count > 0)
                                                then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                else begin
                                                  aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                  aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                end;//if
                                              end
                                              );
end;

{{
Hole PI_PA_Bemerkung aus Tabelle ProbenAnalyse
}
class function TProbeManager.StaticGetPIPA_Bemerkung(const aPI: string; aPA: Integer): string;
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create();
  try
    result := mProbeManager.GetPIPA_Bemerkung(aPI,aPA);
  finally
    mProbeManager.Free;
  end;
end;

{{
Lädt alle PI aus den Ladestrukturen, die im Bereich der Parameter aVonPI bis aBisPi liegen.
}
class procedure TProbeManager.StaticLadePIausLadis(aVonPI, aBisPI: int64; aEmptyDatasets, aUpdateMode, aMitProtokoll: Boolean);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create;
  try
    mProbeManager.LadePIausLadis(aVonPI,
                                 aBisPI,
                                 0, // VonPA
                                 0, // BisPA
                                 aEmptyDatasets,
                                 aUpdateMode,
                                 aMitProtokoll
                                 );
  finally
    mProbeManager.Free;
  end;
end;

procedure TProbeManager.StaticPruefeMehrfachPI;
var
  mFileSize : Integer;
  mAbbruch: Boolean;
  mVorlauf: Boolean;
begin
exit;
  mAbbruch := false;
  // mFileSize setzen (Laufende Proben)
  mFileSize := fFilesize(fProben);
  mVorlauf := true;
  // Suche nach abzuschliessenden Proben starten
  TLadisProgressForm.StaticShowProgressSingle('Proben abschliessen',
                                              mFileSize,
                                              'Suche abzuschliessende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI nicht aus Listen-Eintrag "%s" erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                i,mAnzahlAbgeschlossen : Integer;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                s : string;
                                              begin
                                                aLadisProgressForm.Caption := 'Proben abschliessen';
                                                aLadisProgressForm.ProgressBar1.Max := aLadisProgressForm.Listbox.Count;
                                                aLadisProgressForm.btnAktion.Enabled := true;

                                                if not mVorlauf
                                                and(aLadisProgressForm.Listbox.Count > 0)
                                                then begin
                                                  aLadisProgressForm.SetAktionButtonCaption('Abbruch');

                                                  if not LadisJaNein(Format('%d Proben abschliessen?',[aLadisProgressForm.Listbox.Count]))
                                                  then begin
                                                    mAbbruch := true;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                    aLadisProgressForm.SetAktionButtonCaption('Fenster schliessen');
                                                    aLadisProgressForm.ListboxItemRightClick := nil;
                                                    aLadisProgressForm.Listbox.Hint := '';
                                                    aLadisProgressForm.Listbox.ShowHint := false;
                                                    exit;
                                                  end;//if

                                                  mAnzahlAbgeschlossen := 0;
                                                  aLadisProgressForm.Abbruch := false;
                                                  mProbe:= TProbe.Create;
                                                  try
                                                    aLadisProgressForm.InProgress := true;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;

                                                    for i := 0 to aLadisProgressForm.Listbox.Count-1
                                                    do begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        aLadisProgressForm.InProgress := false;
                                                        aLadisProgressForm.ProgressBar1.Position := 0;
                                                        aLadisProgressForm.btnAktion.Enabled := true;
                                                        break;
                                                      end;//if

                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;

                                                      s := JclStrings.StrKeepChars(aLadisProgressForm.Listbox.Items[i], Typen.cZiffern);
                                                      if not mProbe.LoadProbe(s)
                                                      then Continue;

                                                      aLadisProgressForm.ProgressBar1.StepBy(1);
                                                      Application.ProcessMessages;
                                                      mProbensatz := mProbe.LadisProbe;
                                                      mProbensatz.Abgeschlossen := 1;
                                                      mProbe.LadisProbe := mProbensatz;
                                                      mProbe.SaveProbe;
                                                      aLadisProgressForm.Listbox.Items[i] := Format('PI %s abgeschlossen',[mProbe.GetPI]);
                                                      Inc(mAnzahlAbgeschlossen);
                                                    end;//for

                                                    aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben abgeschlossen - Fenster schliessen',[mAnzahlAbgeschlossen]));
                                                  finally
                                                    mProbe.Free;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                  end;
                                                end;//if
                                              end,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                pn, sn, i : Integer;
                                                found: Boolean;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                              begin
                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                mProbe:= TProbe.Create;
                                                try
                                                  for sn := 1 to mFileSize-1
                                                  do begin
                                                    LoadProbe(sn, mProbensatz);
                                                    mProbe.LadisProbe := mProbensatz;
                                                    aLadisProgressForm.ProgressBar1.StepBy(1);
                                                    Application.ProcessMessages;
                                                    // Prüfe, ob die aktuelle Probe nicht abgeschlossen ist, aber jede ihre Analysen
                                                    if mProbe.EvalAbschluss(false, //aAbschlussWennKeineAnalysenVorhanden
                                                                            aLadisProgressForm)
                                                    then begin

                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        break;
                                                      end;//if

                                                      i := aLadisProgressForm.Listbox.Items.Add(Format('PI %s sollte abgeschlossen werden.',[mProbe.GetPI]));
                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;
                                                    end;//if
                                                  end;//for

                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;

                                                  if(aLadisProgressForm.Listbox.Count > 0)
                                                  then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                  else begin
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                    LadisMessage('Keine abzuschliessenden Proben gefunden');
                                                  end;
                                                finally
                                                  mProbe.Free;
                                                  mVorlauf := false;
                                                end;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe / Rechtsklick löscht Zeile', // aListboxHint
                                              //TListboxItemRightClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              begin
                                                if(aListItemIndex < 0)
                                                then exit;

                                                aLadisProgressForm.Listbox.UnselectAll;
                                                aLadisProgressForm.Listbox.Selected[aListItemIndex] := true;

                                                if LadisJaNein('Zeile löschen?')
                                                then aLadisProgressForm.Listbox.Items.Delete(aListItemIndex);

                                                if(aLadisProgressForm.Listbox.Count > 0)
                                                then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                else begin
                                                  aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                  aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                end;//if
                                              end
                                              );
end;


end.
