unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource, uPruefsatz, uKunde, uAnalyse, Classes,dProbe, dSyncDB,Typen, uProtokoll,uAnalyseDB,
     uFehlerForm, uFehler, JvDBUltimGrid, Vcl.DBGrids, uException, uLadisProgressForm, uProbenAnalysePA, uProbenAnalyse, uKundeEx ;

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
    procedure SetAbbruch(Value: Boolean);
    procedure PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
    procedure LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
    procedure DupProbeInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    procedure DupPruefsatzInfo(aPruefsatz: TPruefsatz; aLadisActionContext: TLadisActionContext);
    function GetProtokollOrdner: string;
    procedure AddProtokoll(const aText: string; aAllowDups: Boolean = false);
    procedure DoLadisPruefsatzDuplikatePrim(aPruefsatzListe: TPruefsatzListe; aDoLadisPruefsatzDuplikateFn: TLadisPruefsatzDuplikateFn; aTraceAction: Boolean; aSuchListeMin: Integer);
  public
    type
      TPaPruefStatus = TPaPruefStatusPrim;
    constructor Create;
    destructor Destroy; override;
    procedure LoeschePA_PAPI_AnalyseID(aSafePAPIAnalyse_ID: Integer);
    function SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aStatus: TProbenAnalyseStatusPA; aSafePAPIAnalyse_ID: Integer = 0): Integer;
    procedure LoeschePA_ID(aID: Integer);
    procedure LoeschePA_Nr(aPA_Nr: Integer);
    function SpeicherPA(aPA_Nr, aPA_Version, aKundennummer: Integer; aCreatedOn: TDateTime; aIsActive, aRechnungsnummer, aCreatedByID: Integer; const aPA_Bemerkung: string; aSafePA_ID: Integer = 0): Integer;
    procedure DoRepair(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
    class procedure StaticDoRepair(aAbDatum: TDateTime = 0); static;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    procedure LadeProbenAnalysen(aPI: int64);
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
    procedure DoProbenAnalysenPA(aPA_ProbenanalysenListe, aPA_DelProbenanalysenListe, aPA_RueckstellListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer);
    procedure DoProbenAnalysenPA_Alt(aPA_ProbenanalysenListe, aPA_DelProbenanalysenListe, aPA_RueckstellListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer);
    procedure DoKundePA(aSafePA_ID, aKundeNr, aPaNr: Integer; aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer; aSorted: Boolean = true);
    procedure CopyPA_DB_ID(aQuellPA_ProbenanalysenListe, aZielPA_ProbenanalysenListe: TProbenAnalysePA_Liste);
    procedure SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste); overload;
    procedure SetPA_DB_ID(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPI: int64; aSorted: Boolean = true); overload;
    function IstGenehmigt(aPI: int64; aUlfd: Integer; const aPB: string): Boolean;
    //1 PA-Liste aus DB füllen
    function FuellePA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPANr: integer): Boolean;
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
    procedure InitHoneytrace(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64); overload;
    procedure InitHoneytraceFromDB(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
    procedure InitHoneytraceFromListe(aProbenAnalyseListe, aQuellProbenAnalyseListe: TProbenAnalysenListe; aPI: int64);
    function isHoneytrace(aPI: int64; aUlfd, aKundeNr, aAnalyseNr: Integer; out aNeuerSatz: Boolean): Boolean;
    function CheckHoneytrace(aPI: int64; aUlfd, aKundeNr, aAnalyseNr: Integer): Boolean;
    procedure SpeicherHoneytrace(aProbenAnalyseListe: TProbenAnalysenListe);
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
  end;

implementation

uses Forms, Windows, SysUtils, JclStrings, uNummernliste, Sonstig, Calls,Inifiles,uEmail,
  uConvertDatum, DateUtils, uInfoTextManager, Math, Menus, System.IOUtils, NetzIO ,uEvalDB,
  Variants, uFehlerMemData, Dialogs, Data.Win.ADODB, uDatei, uPA_Nachtragen, uLafaktuTyp, Funktion;

{
  ************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
{
************************************************************************************************************************************************************************************************************************************************ TProbeManagerInfo *************************************************************************************************************************************************************************************************************************************************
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
************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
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
end;

destructor TProbeManager.Destroy;
begin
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

function TProbeManager.CheckHoneytrace(aPI: int64; aUlfd, aKundeNr, aAnalyseNr: Integer): Boolean;
var
  mNeuerSatzDummy: Boolean;
begin
  result := isHoneytrace(aPI,
                         aUlfd,
                         aKundeNr,
                         aAnalyseNr,
                         mNeuerSatzDummy
                         );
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

procedure TProbeManager.DoKundePA(aSafePA_ID, aKundeNr, aPaNr: Integer; aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer; aSorted: Boolean = true);
var
  i,mSafePA_ID,
  mSafePAPIAnalyse_ID, mAnalyseNr : integer;
  mPaKundeListe: TProbenAnalysePA_Liste;
  mProbenAnalysePtr : IProbenAnalysePA;
  //----
  procedure SetDB_ID(aProbenAnalyse: IProbenAnalysePA; aDB_ID: integer);
  var
    mSuchIndex: integer;
  begin
    mSuchIndex := aPA_ProbenanalysenListe.IndexOf(mPaKundeListe[i]);
    if(mSuchIndex > -1)
    then aPA_ProbenanalysenListe[mSuchIndex].ID := aDB_ID;
  end;
  //----
begin
  mPaKundeListe:= TProbenAnalysePA_Liste.Create;
  try
    if not aSorted
    then aPA_ProbenanalysenListe.Sort_PA_KundeNr;

    aPA_ProbenanalysenListe.FindPK(aPaNr,
                                   aKundeNr,
                                   mPaKundeListe,
                                   true // ist schon sortiert
                                   );

    // Lade Daten mit der PA-Nr und der Kunden-Nr
    if ((mPaKundeListe.Count > 0)
    and fProbeData.LadePA_PK(TProbenAnalysePA(mPaKundeListe.First).AltPA,aKundeNr))
    then begin
      // Es gibt schon einen Eintrag mit der PaNr und der KundenNr
      if((mPaKundeListe.Count > 0)
      and(aPaNr <> IProbenAnalysePA(mPaKundeListe.First).AltPA))
      then begin
        if(aPaNr <= 0)
        then begin
          fProbeData.LoeschePA_ID(fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger);
          exit;
        end
        else
          // PA-Versions-Nr im Master setzen
          fProbeData.SetVersionsNrPA(fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger,
                                     fProbeData.qrPA_Master.FieldByName('PAVersion').AsInteger + 1,
                                     aPaNr);
      end;//if

      // Jetzt die Details laden
      fProbeData.LadePA_Detail_SafePA_ID(fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger);
      //Prüfen, ob die Elemente aus aPA_ProbenanalysenListe in den Detail-Daten aus der DB vorhanden sind
      for I := 0 to mPaKundeListe.Count - 1
      do begin
        mProbenAnalysePtr := IProbenAnalysePA(mPaKundeListe[i]);
        TryStrToInt(mProbenAnalysePtr.Analyse, mAnalyseNr);
        // Prüfen, ob es einen DB-Eintrag mit der PI, der Ulfd und der Analysen-Nr gibt.
        if (not fProbeData.qrPA_Detail.Locate('PINr;Ulfd;Analyseart',
                                              VarArrayOf([IntToStr(mProbenAnalysePtr.PI),
                                                          mProbenAnalysePtr.ULfd,
                                                          mAnalyseNr]), []))
        then begin
          // Es gibt keinen DB-Eintrag mit der PI, der Ulfd und der Analysen-Nr.
          mSafePAPIAnalyse_ID := fProbeData.SpeicherPA_PI_Analyse( fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger,
                                                                   IntToStr(mProbenAnalysePtr.PI),
                                                                   mProbenAnalysePtr.PA_Bemerkung,
                                                                   mProbenAnalysePtr.ULfd,
                                                                   mAnalyseNr,
                                                                   TProbenAnalyseStatusPA.papExists);
          SetDB_ID(IProbenAnalysePA(mPaKundeListe[i]),
                   mSafePAPIAnalyse_ID);
        end
        else SetDB_ID(IProbenAnalysePA(mPaKundeListe[i]),
                      fProbeData.qrPA_Detail.FieldByName('SafePAPIAnalyse_ID').AsInteger);
      end;//for
    end else if(aPaNr > 0)
    then begin
      // Es gibt keinen Eintrag mit der PaNr
      mProbenAnalysePtr := IProbenAnalysePA(mPaKundeListe.First);
      mSafePA_ID := fProbeData.SpeicherPA(aPaNr,
                                          0, //aPA_Version,
                                          aKundeNr,
                                          Now, // aCreatedOn
                                          1, // aIsActive
                                          0, // aRechnungsnummer
                                          aAnwenderNr, // aCreatedByID: Integer;
                                          mProbenAnalysePtr.PA_Bemerkung);
      for I := 0 to mPaKundeListe.Count - 1
      do begin
        mProbenAnalysePtr := IProbenAnalysePA(mPaKundeListe[i]);
        TryStrToInt(mProbenAnalysePtr.Analyse, mAnalyseNr);
        mSafePAPIAnalyse_ID := fProbeData.SpeicherPA_PI_Analyse(mSafePA_ID,
                                                                IntToStr(mProbenAnalysePtr.PI),
                                                                mProbenAnalysePtr.PA_Bemerkung,
                                                                mProbenAnalysePtr.ULfd,
                                                                mAnalyseNr,
                                                                TProbenAnalyseStatusPA.papExists);
        SetDB_ID(IProbenAnalysePA(mPaKundeListe[i]), mSafePAPIAnalyse_ID);
      end;//for
    end;//if
  finally
    mPaKundeListe.Free;
  end;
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

procedure TProbeManager.DoProbenAnalysenPA(aPA_ProbenanalysenListe, aPA_DelProbenanalysenListe, aPA_RueckstellListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer);
const
  cNichtAktiv = 0;
  cAktiv = 1;
var
  mMasterID,I: Integer;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  mPaNr,mAnalyseNr: integer;
  mPiNr: string;
  mPA_FindList: TProbenAnalysenListe;
  mPA_Liste: TStringList;
  mPA_Version: integer;
  j: Integer;
begin
  if(aPA_ProbenanalysenListe.Count <= 0)
  then exit;

  mPA_Version := 0;
  mPA_Liste:= TStringList.Create;
  mPA_FindList := TProbenAnalysenListe.Create();
  try
    mPA_Liste.Sorted := true;
    mPA_Liste.Duplicates := TDuplicates.dupIgnore;
    // Alle PA-Nummern sammeln einmla in die Liste aufnehmen.
    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do mPA_Liste.Add(IntToStr(aPA_ProbenanalysenListe[i].PA));

    aPA_ProbenanalysenListe.Sort_PA_KundeNr;
    // Liste mit den PA-Nummern abarbeiten
    for I := 0 to mPA_Liste.Count - 1
    do begin
      mPaNr := StrToInt(mPA_Liste[i]);
      mPA_Version := 0;
      mPA_FindList.Clear;
      if aPA_ProbenanalysenListe.FindPA(mPaNr,
                                        mPA_FindList,
                                        true // aSorted
                                        )
      then begin
        for j := 0 to mPA_FindList.Count - 1
        do begin
          mProbenAnalysePA_Ptr := TProbenAnalysePA(mPA_FindList[j]);

          // Erster?
          if(j = 0)
          then begin
            // Alle aktiven Datensätze des PAs laden
            if fProbeData.LadePA_PaNr_isActive(mProbenAnalysePA_Ptr.PA,cAktiv)
            then begin
              fProbeData.qrPA_Master.First;
              while not fProbeData.qrPA_Master.Eof
              do begin
                // Höhere PA merken
                mPA_Version := Math.Max(fProbeData.qrPA_Master.FieldByName('PAVersion').AsInteger,mPA_Version);
                // Datensatz auf "nicht aktiv" setzen
                fProbeData.SetPA_Active(cNichtAktiv,fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger);
                fProbeData.qrPA_Master.Next;
              end;//while
            end;//if

            // Neuen Master-Datensatz für den PA anlegen
            mMasterID := fProbeData.SpeicherPA( mProbenAnalysePA_Ptr.PA,
                                                mPA_Version + 1,
                                                mProbenAnalysePA_Ptr.KundeNr,
                                                Now, // aCreatedOn
                                                1, // aIsActive
                                                mProbenAnalysePA_Ptr.RechnungNr,
                                                aAnwenderNr, // aCreatedByID: Integer;
                                                mProbenAnalysePA_Ptr.PA_Bemerkung);
          end;//if

          TryStrToInt(mProbenAnalysePA_Ptr.Analyse, mAnalyseNr);
          // Detail anlegen
          fProbeData.SpeicherPA_PI_Analyse(mMasterID,
                                           IntToStr(mProbenAnalysePA_Ptr.PI),
                                           mProbenAnalysePA_Ptr.PIPABemerkung,
                                           mProbenAnalysePA_Ptr.ULfd,
                                           mAnalyseNr,
                                           TProbenAnalyseStatusPA.papExists);
        end;//for
      end;//if
    end;//for
  finally
    mPA_Liste.Free;
    mPA_FindList.Free;
  end;
end;

procedure TProbeManager.DoProbenAnalysenPA_Alt(aPA_ProbenanalysenListe, aPA_DelProbenanalysenListe, aPA_RueckstellListe: TProbenAnalysePA_Liste; aAnwenderNr: Integer);
const
  cNichtAktiv = 0;
  cAktiv = 1;
var
  I: Integer;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  mPaNr,mAnalyseNr: integer;
  mPiNr: string;
  mMasterID: Integer;
  mPA_FindList: TProbenAnalysenListe;
  mIncMasterList: TStringlist;
  mAltPA_Liste: TStringList;
  mSafePA_ID_Liste: TStringList;
begin
  mSafePA_ID_Liste := TStringList.Create();
  mAltPA_Liste := TStringList.Create();
  mIncMasterList := TStringlist.Create();
  mPA_FindList := TProbenAnalysenListe.Create();
  try
    mIncMasterList.Sorted := true;
    mIncMasterList.Duplicates := TDuplicates.dupIgnore;
    mAltPA_Liste.Sorted := true;
    mAltPA_Liste.Duplicates := TDuplicates.dupIgnore;
    mSafePA_ID_Liste.Sorted := true;
    mSafePA_ID_Liste.Duplicates := TDuplicates.dupIgnore;
    // Alle Datensätze aus aPA_DelProbenanalysenListe aus aPA_ProbenanalysenListe entfernen
    aPA_ProbenanalysenListe.Sort_PA_KundeNr;
    for i := 0 to aPA_DelProbenanalysenListe.Count-1
    do begin
      mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_DelProbenanalysenListe[i]);

      if(mProbenAnalysePA_Ptr.SafePA_ID <= 0)
      then Continue;

      // Den Datensatz, aus aPA_ProbenanalysenListe löschen.
      aPA_ProbenanalysenListe.Remove(IProbenAnalyse(mProbenAnalysePA_Ptr));
    end;//for

    // Datensätze aus aPA_DelProbenanalysenListe, die nicht in aPA_DelProbenanalysenListe vorhanden sind,
    // in der DB auf "inaktiv" setzen.
    for i := 0 to aPA_DelProbenanalysenListe.Count-1
    do begin
      mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_DelProbenanalysenListe[i]);

      if(mProbenAnalysePA_Ptr.SafePA_ID <= 0)
      then Continue;

      if ProbeData.LadePA_Detail_SafePA_ID(mProbenAnalysePA_Ptr.SafePA_ID)
      then begin
        if(fProbeData.qrPA_Detail.RecordCount = 1)
        then begin
          fProbeData.SetPA_Active(cNichtAktiv,
                                  fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger);
        end;//if

        if(mProbenAnalysePA_Ptr.SafePAPIAnalyse_ID > 0)
        then fProbeData.SetPA_PI_Status(TProbenAnalyseStatusPA.papDeleted,
                                        mProbenAnalysePA_Ptr.SafePAPIAnalyse_ID);
      end;//if
    end;//for

    if(aPA_ProbenanalysenListe.Count > 0)
    then mPiNr := IntToStr(aPA_ProbenanalysenListe.First.PI);

    // Alle (übriggebliebenen) Einträge aus aPA_ProbenanalysenListe abarbeiten.
    // Daten der Master-Tabelle vorprüfen
    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do begin
      mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_ProbenanalysenListe[i]);

      if(not mProbenAnalysePA_Ptr.PruefeDaten)
      then continue;

      if fProbeData.LadePA_PK(mProbenAnalysePA_Ptr.PA,
                              mProbenAnalysePA_Ptr.KundeNr)
      then mProbenAnalysePA_Ptr.SafePA_ID := fProbeData.qrPA_Master.FieldByName('SafePA_ID').AsInteger
      else mProbenAnalysePA_Ptr.SafePA_ID := 0;

      // Gibt es schon einen Eintrag in der Master-Tabelle?
      if (mProbenAnalysePA_Ptr.SafePA_ID <= 0)
      then begin
        // Es gibt noch keinen Eintrag in der Master-Tabelle
        // Neuen Eintrag in der Master-Tabelle erzeugen
        mProbenAnalysePA_Ptr.SafePA_ID := fProbeData.SpeicherPA( mProbenAnalysePA_Ptr.PA,
                                                                 0, //aPA_Version,
                                                                 mProbenAnalysePA_Ptr.KundeNr,
                                                                 Now, // aCreatedOn
                                                                 1, // aIsActive
                                                                 mProbenAnalysePA_Ptr.RechnungNr,
                                                                 aAnwenderNr, // aCreatedByID: Integer;
                                                                 mProbenAnalysePA_Ptr.PA_Bemerkung);
      end
      else begin
        // Es gibt schon einen Datenbankeintrag für den PA
        mIncMasterList.Add(IntToStr(mProbenAnalysePA_Ptr.SafePA_ID));
        // Den Datensatz auf den Status "aktiv" setzen
        fProbeData.SetPA_Active(cAktiv,
                                mProbenAnalysePA_Ptr.SafePA_ID);
        fProbeData.SetPA_Bemerkung(mProbenAnalysePA_Ptr.PA_Bemerkung,
                                   mProbenAnalysePA_Ptr.SafePA_ID);
      end;//if

      // Ist die Kunden-Nr in Ladis geändert worden?
      if(mProbenAnalysePA_Ptr.KundeNr <> mProbenAnalysePA_Ptr.AltKundeNr)
      // Trage alte Kunde-Nr in Liste ein
      then fProbeData.SetPA_KundenNr(mProbenAnalysePA_Ptr.KundeNr,
                                     mProbenAnalysePA_Ptr.SafePA_ID);
    end;//for

    mSafePA_ID_Liste.Clear;
    aPA_ProbenanalysenListe.Sort_PA_KundeNr;
     // Geänderte PA-Nummern
    for I := 0 to aPA_ProbenanalysenListe.Count-1
    do begin
      mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_ProbenanalysenListe[i]);
      // Ist im aktuellen Listeneintrag die PA geändert?
      if(mProbenAnalysePA_Ptr.PA = mProbenAnalysePA_Ptr.AltPA)
      then Continue;

      mAltPA_Liste.Add(IntToStr(mProbenAnalysePA_Ptr.AltPA));
      mPA_FindList.Clear;
      // Lade Datensätze mit der PA-Nr
      if ProbeData.LadePA_MD_PaNr(mProbenAnalysePA_Ptr.AltPA)
      then begin
        // Ist die PA-Nr des Datensatzes in der PA-Liste?
        if not aPA_ProbenanalysenListe.FindPA(mProbenAnalysePA_Ptr.AltPA,
                                              mPA_FindList,
                                              true // aSorted
                                              )
        then begin
          // Die PA-Nr des Datensatzes ist NICHT in der PA-Liste
          fProbeData.qrPA_MD.First;
          while not fProbeData.qrPA_MD.Eof
          do begin
            if(mSafePA_ID_Liste.IndexOf(fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsString) < 0)
            then begin
              fProbeData.SetPA_Active(cNichtAktiv,
                                      fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsInteger);
              mSafePA_ID_Liste.Add(fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsString)
            end;
            fProbeData.qrPA_MD.Next;
          end; //while
        end;//if

        //Setze DB-Satz in Detail-Tabelle auf "nicht aktiv"
        if(mProbenAnalysePA_Ptr.SafePAPIAnalyse_ID > 0)
        then fProbeData.SetPA_PI_Status(TProbenAnalyseStatusPA.papNotActive,
                                        mProbenAnalysePA_Ptr.SafePAPIAnalyse_ID);
      end; //if
    end; //for

    // PA-Details
    for I := 0 to aPA_ProbenanalysenListe.Count - 1
    do begin
      mProbenAnalysePA_Ptr := TProbenAnalysePA(aPA_ProbenanalysenListe[i]);

      if(not mProbenAnalysePA_Ptr.PruefeDaten)
      then continue;

      TryStrToInt(mProbenAnalysePA_Ptr.Analyse, mAnalyseNr);
      fProbeData.LadePA_MD_PI_PaNr_Status_Ulfd(IntToStr(mProbenAnalysePA_Ptr.PI),
                                               mProbenAnalysePA_Ptr.PA,
                                               mProbenAnalysePA_Ptr.ULfd,
                                               [TProbenAnalyseStatusPA.papExists,
                                                TProbenAnalyseStatusPA.papNotActive,
                                                TProbenAnalyseStatusPA.papDeleted]);

      if(fProbeData.qrPA_MD.IsEmpty)
      then begin
        // Detail neu anlegen
        mProbenAnalysePA_Ptr.SafePAPIAnalyse_ID := fProbeData.SpeicherPA_PI_Analyse(mProbenAnalysePA_Ptr.SafePA_ID,
                                                                                    IntToStr(mProbenAnalysePA_Ptr.PI),
                                                                                    mProbenAnalysePA_Ptr.PIPABemerkung,
                                                                                    mProbenAnalysePA_Ptr.ULfd,
                                                                                    mAnalyseNr,
                                                                                    TProbenAnalyseStatusPA.papExists);
      end else
      begin
        fProbeData.qrPA_MD.First;
        while not fProbeData.qrPA_MD.Eof
        do begin
          fProbeData.SetPA_PI_Status(TProbenAnalyseStatusPA.papExists,
                                     fProbeData.qrPA_MD.FieldByName('SafePAPIAnalyse_ID').AsInteger);

          // Hat sich die PIPA_Bemerkung geändert?
          if(fProbeData.qrPA_MD.FieldByName('PIPABemerkung').AsString <> mProbenAnalysePA_Ptr.PIPABemerkung)
          then fProbeData.SetPA_PIPABemerkung(mProbenAnalysePA_Ptr.PIPABemerkung,
                                              fProbeData.qrPA_MD.FieldByName('SafePAPIAnalyse_ID').AsInteger);

          // Hat sich die Analysen geändert?
          if(fProbeData.qrPA_MD.FieldByName('AnalyseArt').AsInteger <> mAnalyseNr)
          then fProbeData.SetPA_AnalyseArt(mAnalyseNr,
                                           fProbeData.qrPA_MD.FieldByName('SafePAPIAnalyse_ID').AsInteger);
          fProbeData.qrPA_MD.Next;
        end;//while
      end;//if
    end;//for

    for I := 0 to mIncMasterList.Count - 1
    do fProbeData.IncVersionsNr(StrToInt(mIncMasterList[i]));

    if (MsgWin > 0)
    then PostMessage(MsgWin,cPA_ProbenAnalysen,0,0);
  finally
    mSafePA_ID_Liste.Free;
    mPA_FindList.Free;
    mIncMasterList.Free;
    mAltPA_Liste.Free;
  end;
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

//1 PA-Liste aus DB füllen
function TProbeManager.FuellePA(aPA_ProbenanalysenListe: TProbenAnalysePA_Liste; aPANr: integer): Boolean;
var
  mPI64: int64;
  i: Integer;
begin
  aPA_ProbenanalysenListe.Clear;
// TODO:
//fProbeData.LadePA_MD_PI_IsActive(aPI,
//                                 1 // isActive
//                                 );


  fProbeData.LadePA_MD_PaNr_Status(aPANr,[TProbenAnalyseStatusPA.papExists]);

  fProbeData.qrPA_MD.First;
  while not fProbeData.qrPA_MD.Eof
  do begin
    if(TProbenAnalyseStatusPA(fProbeData.qrPA_MD.FieldByName('Status').AsInteger) = papExists)
    then begin
      i := aPA_ProbenanalysenListe.Add(TProbenAnalysePA.Create(fProbeData.qrPA_MD.FieldByName('PaNr').AsInteger,
                                                               fProbeData.qrPA_MD.FieldByName('PINr').AsLargeInt,
                                                               fProbeData.qrPA_MD.FieldByName('Ulfd').AsInteger,
                                                               fProbeData.qrPA_MD.FieldByName('Analyseart').AsInteger,
                                                               fProbeData.qrPA_MD.FieldByName('Kundennummer').AsInteger));

      TProbenAnalysePA(aPA_ProbenanalysenListe[i]).SafePA_ID := fProbeData.qrPA_MD.FieldByName('SafePA_ID').AsInteger;
      TProbenAnalysePA(aPA_ProbenanalysenListe[i]).SafePAPIAnalyse_ID := fProbeData.qrPA_MD.FieldByName('SafePAPIAnalyse_ID').AsInteger;
      TProbenAnalysePA(aPA_ProbenanalysenListe[i]).PIPABemerkung := fProbeData.qrPA_MD.FieldByName('PIPABemerkung').AsString;
      TProbenAnalysePA(aPA_ProbenanalysenListe[i]).ProbenAnalyseStatusPA := TProbenAnalyseStatusPA(fProbeData.qrPA_MD.FieldByName('Status').AsInteger);
      aPA_ProbenanalysenListe[i].PA_Bemerkung := fProbeData.qrPA_MD.FieldByName('PABemerkung').AsString;
    end;//if
    fProbeData.qrPA_MD.Next;
  end;//while

  result := (aPA_ProbenanalysenListe.Count > 0);
end;

function TProbeManager.GetProtokollOrdner: string;
begin
  result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(NormDirVz) + 'Repair-Protokolle');
end;

procedure TProbeManager.InitHoneytrace(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
var
  i: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mRefresh,
  mNeuerSatz: Boolean;
begin
  mRefresh := false;
  LadeProbenAnalysen(aPI);
  for I := 0 to aProbenAnalyseListe.Count - 1
  do begin
    mProbenAnalysPtr := TProbenAnalyse(aProbenAnalyseListe[i]);
    mProbenAnalysPtr.Honeytrace := isHoneytrace(aPI,
                                                mProbenAnalysPtr.ULfd,
                                                aKundeNr,
                                                mProbenAnalysPtr.AnalyseAsInt,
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
  then LadeProbenAnalysen(aPI);
end;

procedure TProbeManager.InitHoneytraceFromDB(aProbenAnalyseListe: TProbenAnalysenListe; aKundeNr: Integer; aPI: int64);
var
  i: integer;
  mProbenAnalysPtr: TProbenAnalyse;
  mRefresh,
  mNeuerSatz: Boolean;
begin
  mRefresh := false;
  LadeProbenAnalysen(aPI);
  for I := 0 to aProbenAnalyseListe.Count - 1
  do begin
    mProbenAnalysPtr := TProbenAnalyse(aProbenAnalyseListe[i]);
    mProbenAnalysPtr.Honeytrace := isHoneytrace(aPI,
                                                mProbenAnalysPtr.ULfd,
                                                aKundeNr,
                                                mProbenAnalysPtr.AnalyseAsInt,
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
  then LadeProbenAnalysen(aPI);
end;

procedure TProbeManager.InitHoneytraceFromListe(aProbenAnalyseListe, aQuellProbenAnalyseListe: TProbenAnalysenListe; aPI: int64);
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
        then aProbenAnalyseListe[mIndex].Honeytrace := mProbenAnalysPtr.Honeytrace;
      end;//if
    end;//for
  finally
    mSuchListe.Free;
  end;
end;

function TProbeManager.isHoneytrace(aPI: int64; aUlfd, aKundeNr, aAnalyseNr: Integer; out aNeuerSatz: Boolean): Boolean;
begin
  aNeuerSatz := false;
  // Prüfen, ob für den Kunden und der Analyse „Honeytrace“ vorgesehen ist.
  result := KundeEx.isHoneytrace(aKundeNr) and AnalyseDB.isHoneytrace(aAnalyseNr);
  // Jetzt prüfen, ob es einen Eintrag in der Datenmenge aus der DB gibt.
  if not ProbeData.qrProbenAnalyse.Locate('Ulfd',aULfd,[])
  // Es gibt noch keinen Eintrag.
  // Daher jetzt einen mit dem Ergebnis der zuvor gemachten Prüfung, ob „Honeytrace“ vorgesehen ist oder nicht, erzeugen.
  then begin
    ProbeData.IU_ProbenAnalyse(aPI,
                               aULfd,
                               result //Honeytrace laut der vorherigen Prüfung
                               );
    aNeuerSatz := true;
  end
  // Es gibt schon einen Eintrag.
  // Jetzt wird die Entscheidung, ob die Proben-Analyse für „Honeytrace“-Daten erzeugt, aus dem gefundenen Datensatz entnommen
  // Ob die Analyse oder der Kunde für die Entscheidung vorgesehen waren, spielt hier keine Rolle mehr.
  else result := (ProbeData.qrProbenAnalyse.FieldByName('Honeytrace').AsInteger = 1);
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
begin
  mVersion:= TVersion.Create;
  FillChar(mLadisAnalyse,SizeOf(mLadisAnalyse),0);
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  mProbe:= TProbe.Create;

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

procedure TProbeManager.LadeProbenAnalysen(aPI: int64);
begin
  fProbeData.LadeProbenAnalysePI(aPI);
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

procedure TProbeManager.SpeicherHoneytrace(aProbenAnalyseListe: TProbenAnalysenListe);
var
  I: Integer;
  mProbenAnalysePtr: TProbenAnalyse;
  mPI_Liste: TStringlist;
  mSuchListe: TProbenAnalysenListe;
  mPI64: Int64;
  j: Integer;
begin
  if (aProbenAnalyseListe.Count <= 0)
  then exit;

  mSuchListe:= TProbenAnalysenListe.Create;
  mPI_Liste:= TStringlist.Create;
  try
    mPI_Liste.Sorted := true;
    mPI_Liste.Duplicates := TDuplicates.dupIgnore;

    for I := 0 to aProbenAnalyseListe.Count - 1
    do mPI_Liste.Add(IntToStr(aProbenAnalyseListe[i].PI));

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
        LadeProbenAnalysen(mPI64);

        for j := 0 to mSuchListe.Count - 1
        do begin
          mProbenAnalysePtr := TProbenAnalyse(mSuchListe[j]);

          if not ProbeData.qrProbenAnalyse.Locate('Ulfd',mProbenAnalysePtr.ULfd,[])
          then ProbeData.IU_ProbenAnalyse(mProbenAnalysePtr.PI,
                                          mProbenAnalysePtr.ULfd,
                                          mProbenAnalysePtr.Honeytrace
                                          )
          else ProbeData.IU_ProbenAnalyse(mProbenAnalysePtr.PI,
                                          mProbenAnalysePtr.ULfd,
                                          mProbenAnalysePtr.Honeytrace,
                                          ProbeData.qrProbenAnalyse.FieldByName('ID').AsInteger
                                         );
        end;//for
      end;//if
    end;//for
  finally
    mPI_Liste.Free;
    mSuchListe.Free;
   end;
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

function TProbeManager.SpeicherPA_PI_Analyse(aSafePA_ID: integer; const aPI, aPI_PA_Bemerkung: string; aUlfd, aAnalyseart: Integer; aStatus: TProbenAnalyseStatusPA; aSafePAPIAnalyse_ID: Integer = 0): Integer;
begin
  result := fProbeData.SpeicherPA_PI_Analyse(aSafePA_ID,
                                             aPI,
                                             aPI_PA_Bemerkung,
                                             aUlfd,
                                             aAnalyseart,
                                             aStatus,
                                             aSafePAPIAnalyse_ID
                                             );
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
