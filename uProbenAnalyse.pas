unit uProbenAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uHoneytrace,
  System.Generics.Collections, System.Generics.Defaults, uBasisList, Typen;


type
  IProbenAnalyse = interface;
  TSetzeWertProbenAnalyse = reference to procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant);
  TProbenAnalyseFields = (pafPB_PDF, pafJson);

  IBasisProbenAnalyse = interface(IInterface)
    function GetAnalyse: string; stdcall;
    function GetAnalyseName: string; stdcall;
    function GetKundeName: string; stdcall;
    function GetKundeNr: Integer; stdcall;
    function GetPB: Int64; stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetPI: Int64; stdcall;
    procedure SetAnalyse(const Value: string); stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetAnalyseName(Value: string); stdcall;
    function GetAltPA: Integer; stdcall;
    procedure SetKundeName(Value: string); stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    procedure SetKundeNr(Value: Integer); stdcall;
    procedure SetPB(Value: Int64); stdcall;
    procedure SetPI(Value: Int64); stdcall;
    function GetULfd: Integer; stdcall;
    procedure SetULfd(Value: Integer); stdcall;
    function GetID: Integer; stdcall;
    procedure SetID(Value: Integer); stdcall;
    function GetPA: Integer; stdcall;
    procedure SetPA(Value: Integer); stdcall;
    function GetPA_Bemerkung: string; stdcall;
    procedure SetPA_Bemerkung(Value: string); stdcall;
    function GetPA_Version: Integer; stdcall;
    procedure SetPA_Version(Value: Integer); stdcall;
    function GetHoneytraceModus: THoneytraceModus; stdcall;
    procedure SetHoneytraceModus(Value: THoneytraceModus); stdcall;
    function GetAngelegtVon: string; stdcall;
    function GetHoneytraceID: string; stdcall;
    function GetHoneytraceJsonName: string; stdcall;
    function GetPB_PDF: TStream; stdcall;
    function GetPB_PDF_Name: string; stdcall;
    procedure SetAngelegtVon(const Value: string); stdcall;
    procedure SetHoneytraceID(const Value: string); stdcall;
    procedure SetHoneytraceJsonName(const Value: string); stdcall;
    procedure SetPB_PDF(Value: TStream); stdcall;
    procedure SetPB_PDF_Name(const Value: string); stdcall;
    function GetHontraceJsonData: string; stdcall;
    function GetJsonPfad: string; stdcall;
    procedure SetHontraceJsonData(const Value: string); stdcall;
    procedure SetJsonPfad(const Value: string); stdcall;
    function GetHoneytraceBatch: string; stdcall;
    function GetPDF_DB_ID: Integer; stdcall;
    procedure SetHoneytraceBatch(const Value: string); stdcall;
    procedure SetPDF_DB_ID(Value: Integer); stdcall;
    function GetAltKundeNr: Integer; stdcall;
    procedure SetAltKundeNr(Value: Integer); stdcall;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property AltPA: Integer read GetAltPA write SetAltPA;
    property Analyse: string read GetAnalyse write SetAnalyse;
    property PB: Int64 read GetPB write SetPB;
    property PI: Int64 read GetPI write SetPI;
    property AnalyseName: string read GetAnalyseName write SetAnalyseName;
    property KundeName: string read GetKundeName write SetKundeName;
    property KundeNr: Integer read GetKundeNr write SetKundeNr;
    property ULfd: Integer read GetULfd write SetULfd;
    property ID: Integer read GetID write SetID;
    property PA: Integer read GetPA write SetPA;
    property PA_Bemerkung: string read GetPA_Bemerkung write SetPA_Bemerkung;
    property PA_Version: Integer read GetPA_Version write SetPA_Version;
    property HoneytraceModus: THoneytraceModus read GetHoneytraceModus write SetHoneytraceModus;
    property AngelegtVon: string read GetAngelegtVon write SetAngelegtVon;
    property HoneytraceID: string read GetHoneytraceID write SetHoneytraceID;
    property HoneytraceJsonName: string read GetHoneytraceJsonName write SetHoneytraceJsonName;
    property PB_PDF: TStream read GetPB_PDF write SetPB_PDF;
    property PB_PDF_Name: string read GetPB_PDF_Name write SetPB_PDF_Name;
    property HontraceJsonData: string read GetHontraceJsonData write SetHontraceJsonData;
    property JsonPfad: string read GetJsonPfad write SetJsonPfad;
    property HoneytraceBatch: string read GetHoneytraceBatch write SetHoneytraceBatch;
    property PDF_DB_ID: Integer read GetPDF_DB_ID write SetPDF_DB_ID;
    property AltKundeNr: Integer read GetAltKundeNr write SetAltKundeNr;
  end;

  IProbenAnalyse = interface(IBasisProbenAnalyse)
    function GetPbMitVersion: string;
    function GetPbVersion: string; stdcall;
    function Copy: IProbenAnalyse;
    procedure SetPbVersion(Value: string); stdcall;
    function GetDataRowID: Integer; stdcall;
    procedure SetDataRowID(Value: Integer); stdcall;
    function GetFehlerInfo: string; stdcall;
    procedure SetFehlerInfo(const Value: string); stdcall;
    //1 Die ID eines Clientdatasets
    property DataRowID: Integer read GetDataRowID write SetDataRowID;
    property PbMitVersion: string read GetPbMitVersion;
    property PbVersion: string read GetPbVersion write SetPbVersion;
    property FehlerInfo: string read GetFehlerInfo write SetFehlerInfo;
  end;

  TProbenAnalyse = class(TInterfacedObject, IProbenAnalyse)
  private
    fAnalyse: string;
    fPB: Int64;
    fPI: Int64;
    fAnalyseName: string;
    fAltPA: Integer;
    fDataRowID: Integer;
    fKundeName: string;
    fAltKundeNr: Integer;
    fKundeNr: Integer;
    fID: Integer;
    fPbVersion: string;
    fULfd: Integer;
    fFehlerInfo: string;
    fGenehmigt: Boolean;
    fPA: Integer;
    fPortalNotizen: string;
    fPA_Bemerkung: string;
    fPA_Version: Integer;
    fHoneytraceModus: THoneytraceModus;
    fPIPABemerkung: string;
    fAngelegtVon: string;
    fHoneytraceID: string;
    fHoneytraceJsonName: string;
    fPB_PDF: TStream;
    fPB_PDF_Name: string;
    fHontraceJsonData: string;
    fJsonPfad: string;
    fHoneytraceBatch: string;
    fPDF_DB_ID: Integer;
    fPA_Datum: TDateTime;
    function GetAltPA: Integer; stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    function GetPbMitVersion: string;
    function GetAnalyse: string; stdcall;
    function GetAnalyseName: string; stdcall;
    function GetKundeName: string; stdcall;
    function GetAltKundeNr: Integer; stdcall;
    function GetKundeNr: Integer; stdcall;
    function GetPB: Int64; stdcall;
    function GetPbVersion: string; stdcall;
    function GetPI: Int64; stdcall;
    procedure SetAnalyse(const Value: string); stdcall;
    procedure SetAnalyseName(Value: string); stdcall;
    procedure SetKundeName(Value: string); stdcall;
    procedure SetAltKundeNr(Value: Integer); stdcall;
    procedure SetKundeNr(Value: Integer); stdcall;
    procedure SetPB(Value: Int64); stdcall;
    procedure SetPI(Value: Int64); stdcall;
    function GetDataRowID: Integer; stdcall;
    procedure SetDataRowID(Value: Integer); stdcall;
    procedure SetPbVersion(Value: string); stdcall;
    function GetULfd: Integer; stdcall;
    function GetFehlerInfo: string; stdcall;
    procedure SetFehlerInfo(const Value: string); stdcall;
    function GetID: Integer; stdcall;
    procedure SetID(Value: Integer); stdcall;
    function GetAnalyseAsInt: Integer;
    function GetPA: Integer; stdcall;
    procedure SetPA(Value: Integer); stdcall;
    function GetPA_Bemerkung: string; stdcall;
    procedure SetPA_Bemerkung(Value: string); stdcall;
    procedure SetULfd(Value: Integer); stdcall;
    function GetPA_Version: Integer; stdcall;
    procedure SetPA_Version(Value: Integer); stdcall;
    function GetHoneytraceModus: THoneytraceModus; stdcall;
    procedure SetHoneytraceModus(Value: THoneytraceModus); stdcall;
    function GetPIPABemerkung: string; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    function GetAngelegtVon: string; stdcall;
    function GetHoneytraceID: string; stdcall;
    function GetHoneytraceJsonName: string; stdcall;
    function GetPB_PDF: TStream; stdcall;
    function GetPB_PDF_Name: string; stdcall;
    procedure SetAngelegtVon(const Value: string); stdcall;
    procedure SetHoneytraceID(const Value: string); stdcall;
    procedure SetHoneytraceJsonName(const Value: string); stdcall;
    procedure SetPB_PDF(Value: TStream); stdcall;
    procedure SetPB_PDF_Name(const Value: string); stdcall;
    function GetHontraceJsonData: string; stdcall;
    function GetJsonPfad: string; stdcall;
    procedure SetHontraceJsonData(const Value: string); stdcall;
    procedure SetJsonPfad(const Value: string); stdcall;
    function GetHoneytraceBatch: string; stdcall;
    function GetPDF_DB_ID: Integer; stdcall;
    procedure SetHoneytraceBatch(const Value: string); stdcall;
    procedure SetPDF_DB_ID(Value: Integer); stdcall;
  public
    constructor Create(const aPB: int64; const aPbVersion: string; aPI: int64; const aAnalyse, aAnalyseName: string; aKundeNr: Integer; const aKundeName: string; ADataRowID, aULfd, aPA: Integer; aGenehmigt: Boolean; aPortalNotizen: string); reintroduce; overload;
    constructor Create; reintroduce; overload;
    destructor Destroy; override;
    function Copy: IProbenAnalyse;
    class function StaticGetPB(const aPB: string): Int64; static;
    class function StaticGetVersion(const aPB: string): string; static;
    class function StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; aExtension: string): string; overload; static;
    class function StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; const aPB_Nr: string; aExtension: string): string; overload; static;
    property AltPA: Integer read GetAltPA write SetAltPA;
    //1 Die ID eines Clientdatasets
    property DataRowID: Integer read GetDataRowID write SetDataRowID;
    property Analyse: string read GetAnalyse write SetAnalyse;
    property PB: Int64 read GetPB write SetPB;
    property PI: Int64 read GetPI write SetPI;
    property AnalyseName: string read GetAnalyseName write SetAnalyseName;
    property Genehmigt: Boolean read fGenehmigt write fGenehmigt;
    property KundeName: string read GetKundeName write SetKundeName;
    property AltKundeNr: Integer read GetAltKundeNr write SetAltKundeNr;
    property KundeNr: Integer read GetKundeNr write SetKundeNr;
    property PbMitVersion: string read GetPbMitVersion;
    property PbVersion: string read GetPbVersion write SetPbVersion;
    property ULfd: Integer read GetULfd write SetULfd;
    property FehlerInfo: string read GetFehlerInfo write SetFehlerInfo;
    property ID: Integer read GetID write SetID;
    property AnalyseAsInt: Integer read GetAnalyseAsInt;
    property PA: Integer read GetPA write SetPA;
    property PortalNotizen: string read fPortalNotizen write fPortalNotizen;
    property PA_Bemerkung: string read GetPA_Bemerkung write SetPA_Bemerkung;
    property PA_Version: Integer read GetPA_Version write SetPA_Version;
    property HoneytraceModus: THoneytraceModus read GetHoneytraceModus write SetHoneytraceModus;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property AngelegtVon: string read GetAngelegtVon write SetAngelegtVon;
    property HoneytraceID: string read GetHoneytraceID write SetHoneytraceID;
    property HoneytraceJsonName: string read GetHoneytraceJsonName write SetHoneytraceJsonName;
    property PB_PDF: TStream read GetPB_PDF write SetPB_PDF;
    property PB_PDF_Name: string read GetPB_PDF_Name write SetPB_PDF_Name;
    property HontraceJsonData: string read GetHontraceJsonData write SetHontraceJsonData;
    property JsonPfad: string read GetJsonPfad write SetJsonPfad;
    property HoneytraceBatch: string read GetHoneytraceBatch write SetHoneytraceBatch;
    property PDF_DB_ID: Integer read GetPDF_DB_ID write SetPDF_DB_ID;
    property PA_Datum: TDateTime read fPA_Datum write fPA_Datum;
  end;

  TProbenAnalysenListe = class(TBasisList<IProbenAnalyse>)
  private
    procedure SetzeProbenAnalyseWert(aPI: int64; aUlfd: Integer; aWert: Variant; aSetzeWertPrim: TSetzeWertProbenAnalyse; aIsSorted: Boolean);
  public
    type
      TSortPB_MitVersion = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPB_OhneVersion = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortKundeNr = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPI = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPA = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortAltPA = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSort_PA_KundeNr = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSort_PA_PI_KundeNr_AnalyseNr_Ulfd = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSort_PI_PA = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSort_PI_PA_Kunde = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPiAnalyse = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPIundULfd = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

    procedure SyncAltKundeNrZuKundeNr;
    procedure SyncAltPAzuPA;
    function FindAnalyseInPI(aPI: LongWord; aAnalyse: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindAnalysePI_Ulfd(aPI: LongWord; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPB(const aPB: string; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindKundeNr(aKundeNr: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPI_PA(aPI: int64; aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPI_PA_Kunde(aPI: int64; aPA: LongWord; aKundeNr: integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindAltPA(aAltPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPA(aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPA_Kunde(aPA: LongWord; aKundeNr: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function Find_PPKAU(const aPI: int64; aPA: LongWord; aKundeNr, aAnalyseart, aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPI(aPI: int64; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function ExistPI_Ulfd(aPI: int64; aUlfd: Integer; aSorted: Boolean = false): TProbenAnalyse;
    function FindPI_Ulfd(aPI: int64; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortPB_MitVersion;
    procedure SortPI_Ulfd;
    procedure Sort_PA_KundeNr;
    procedure Sort_PA;
    procedure Sort_AltPA;
    procedure Sort_PI_PA;
    procedure Sort_PI_PA_Kunde;
    procedure Sort_PA_PI_KundeNr_AnalyseNr_Ulfd;
    procedure SortPB_OhneVersion;
    procedure SortPI;
    procedure Loesche(aPI: int64; aUlfd: Integer);
    procedure SetzeAltKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
    procedure SetzeAltPA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
    procedure SetzeHoneytrace(aPI: int64; aUlfd: Integer; aHoneytraceModus: THoneytraceModus; aForce: Boolean; aIsSorted: Boolean = false);
    procedure SetzeKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
    procedure SetzePA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
    procedure SetzePIPA_Bemerkung(aPI: int64; aUlfd: Integer; const aBemerkung: string; aIsSorted: Boolean = false);
    function AddProbenAnalyse(const aPI: string; aULfd, aKundeNr: integer; aProbePruefauftrag: TPruefAuftrag): Integer;
    function CheckAllHoneytrace(aPI: int64; aStatus: THoneytraceModus): Boolean;
    {{
    Prüft, ob in den List-Items der gesamten Liste
    mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    }
    function CheckHoneytraceErzeugen: Boolean; overload;
    {{
    Prüft, ob in den List-Items der gesamten Liste
    oder den List-Items, die der "ULfd" im Parameter "aUlfdList" enthalten sind,
    mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    }
    function CheckHoneytraceErzeugen(aPI: int64; aUlfd: Integer): Boolean; overload;
    {{
    Prüft, ob in den List-Items, die der Paramter "aPI" und "ULfd" im Parameter "aUlfdList" enthalten sind,
    mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
    }
    function CheckHoneytraceErzeugen(aPI: int64; aUlfdList: TStrings): Boolean; overload;
  end;


implementation

uses
  JclStrings, uAnalyse, uProbe, uPruefSatz, Calls, Sonstig, uException;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbenAnalyse ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalyse.Create;
begin
  Create(0,  //aPB
         '', //aPbVersion,
         0, //aPI,
         '', //aAnalyse,
         '',//, //aAnalyseName,
         0, //aKundeNr,
         '', //aKundeName,
         0, //ADataRowID,
         0, //aULfd,
         0, //aPA,
         false, //aGenehmigt,
         '' //aPortalNotizen
         );
end;

constructor TProbenAnalyse.Create(const aPB: int64; const aPbVersion: string; aPI: int64; const aAnalyse, aAnalyseName: string; aKundeNr: Integer; const aKundeName: string; ADataRowID, aULfd, aPA: Integer; aGenehmigt: Boolean; aPortalNotizen: string);
begin
  inherited Create;
  fPB := aPB;
  fPI := aPI;
  fPA := aPA;
  fAltPA := PA;
  fAnalyse := aAnalyse;
  fAnalyseName := aAnalyseName;
  fKundeNr := aKundeNr;
  fAltKundeNr := aKundeNr;
  fKundeName := aKundeName;
  fPbVersion := aPbVersion;
  fDataRowID := ADataRowID;
  fULfd := aULfd;
  fGenehmigt := aGenehmigt;
  fPB_PDF := TStream.Create();
end;

destructor TProbenAnalyse.Destroy;
begin
  FreeAndNil(fPB_PDF);
  inherited Destroy;
end;

function TProbenAnalyse.Copy: IProbenAnalyse;
begin
  result := TProbenAnalyse.Create(PB, PbVersion, PI, Analyse, AnalyseName, KundeNr, KundeName, DataRowID, ULfd, PA, Genehmigt, PortalNotizen);
end;

function TProbenAnalyse.GetAltKundeNr: Integer;
begin
  result := fAltKundeNr;
end;

function TProbenAnalyse.GetAltPA: Integer;
begin
  result := fAltPA;
end;

function TProbenAnalyse.GetAnalyse: string;
begin
  result := fAnalyse;
end;

function TProbenAnalyse.GetAnalyseAsInt: Integer;
var
  mAnalyseNr: Integer;
begin
  TryStrToInt(Analyse,mAnalyseNr);
  result := mAnalyseNr;
end;

function TProbenAnalyse.GetAnalyseName: string;
begin
  result := fAnalyseName;
end;

function TProbenAnalyse.GetAngelegtVon: string;
begin
  result := fAngelegtVon;
end;

function TProbenAnalyse.GetDataRowID: Integer;
begin
  result := fDataRowID;
end;

function TProbenAnalyse.GetFehlerInfo: string;
begin
  result := fFehlerInfo;
end;

function TProbenAnalyse.GetHoneytraceBatch: string;
begin
  result := fHoneytraceBatch;
end;

function TProbenAnalyse.GetHoneytraceID: string;
begin
  result := fHoneytraceID;
end;

function TProbenAnalyse.GetHoneytraceJsonName: string;
begin
  result := fHoneytraceJsonName;
end;

function TProbenAnalyse.GetHoneytraceModus: THoneytraceModus;
begin
  result := fHoneytraceModus;
end;

function TProbenAnalyse.GetHontraceJsonData: string;
begin
  result := fHontraceJsonData;
end;

function TProbenAnalyse.GetID: Integer;
begin
  result := fID;
end;

function TProbenAnalyse.GetJsonPfad: string;
begin
  result := fJsonPfad;
end;

function TProbenAnalyse.GetKundeName: string;
begin
  result := fKundeName;
end;

function TProbenAnalyse.GetKundeNr: Integer;
begin
  result := fKundeNr;
end;

function TProbenAnalyse.GetPA: Integer;
begin
  result := fPA
end;

function TProbenAnalyse.GetPA_Bemerkung: string;
begin
  result := fPA_Bemerkung;
end;

function TProbenAnalyse.GetPA_Version: Integer;
begin
  result := fPA_Version;
end;

function TProbenAnalyse.GetPB: Int64;
begin
  result := fPB;
end;

function TProbenAnalyse.GetPbMitVersion: string;
begin
  result := IntToStr(PB) + Trim(PbVersion);
end;

function TProbenAnalyse.GetPbVersion: string;
begin
   result := fPbVersion;
end;

function TProbenAnalyse.GetPB_PDF: TStream;
begin
  result := fPB_PDF;
end;

function TProbenAnalyse.GetPB_PDF_Name: string;
begin
  result := fPB_PDF_Name;
end;

function TProbenAnalyse.GetPDF_DB_ID: Integer;
begin
  result := fPDF_DB_ID;
end;

function TProbenAnalyse.GetPI: Int64;
begin
  result := fPI;
end;

function TProbenAnalyse.GetPIPABemerkung: string;
begin
  result := fPIPABemerkung;
end;

function TProbenAnalyse.GetULfd: Integer;
begin
  result := fUlfd;
end;

procedure TProbenAnalyse.SetAltKundeNr(Value: Integer);
begin
  fAltKundeNr := Value;
end;

procedure TProbenAnalyse.SetAltPA(Value: Integer);
begin
  fAltPA := Value;
end;

procedure TProbenAnalyse.SetAnalyse(const Value: string);
begin
  fAnalyse := Value;
end;

procedure TProbenAnalyse.SetAnalyseName(Value: string);
begin
  fAnalyseName := Value;
end;

procedure TProbenAnalyse.SetAngelegtVon(const Value: string);
begin
  fAngelegtVon := Value;
end;

procedure TProbenAnalyse.SetDataRowID(Value: Integer);
begin
  fDataRowID := Value;
end;

procedure TProbenAnalyse.SetFehlerInfo(const Value: string);
begin
  fFehlerInfo := Value;
end;

procedure TProbenAnalyse.SetHoneytraceBatch(const Value: string);
begin
  fHoneytraceBatch := Value;
end;

procedure TProbenAnalyse.SetHoneytraceID(const Value: string);
begin
  fHoneytraceID := Value;
end;

procedure TProbenAnalyse.SetHoneytraceJsonName(const Value: string);
begin
  fHoneytraceJsonName := Value;
end;

procedure TProbenAnalyse.SetHoneytraceModus(Value: THoneytraceModus);
begin
  fHoneytraceModus := Value;
end;

procedure TProbenAnalyse.SetHontraceJsonData(const Value: string);
begin
  fHontraceJsonData:= Value;
end;

procedure TProbenAnalyse.SetID(Value: Integer);
begin
  fID := Value;
end;

procedure TProbenAnalyse.SetJsonPfad(const Value: string);
begin
  fJsonPfad := Value;
end;

procedure TProbenAnalyse.SetKundeName(Value: string);
begin
  fKundeName := Value;
end;

procedure TProbenAnalyse.SetKundeNr(Value: Integer);
begin
  fKundeNr := Value;
end;

procedure TProbenAnalyse.SetPA(Value: Integer);
begin
  fPA := Value;
end;

procedure TProbenAnalyse.SetPA_Bemerkung(Value: string);
begin
  fPA_Bemerkung := Value;
end;

procedure TProbenAnalyse.SetPA_Version(Value: Integer);
begin
  fPA_Version := Value;
end;

procedure TProbenAnalyse.SetPB(Value: Int64);
begin
  fPB := Value;
end;

procedure TProbenAnalyse.SetPbVersion(Value: string);
begin
  fPbVersion := Value;
end;

procedure TProbenAnalyse.SetPB_PDF(Value: TStream);
begin
  fPB_PDF := Value;
end;

procedure TProbenAnalyse.SetPB_PDF_Name(const Value: string);
begin
  fPB_PDF_Name := Value;
end;

procedure TProbenAnalyse.SetPDF_DB_ID(Value: Integer);
begin
  fPDF_DB_ID := Value;
end;

procedure TProbenAnalyse.SetPI(Value: Int64);
begin
  fPI := Value;
end;

procedure TProbenAnalyse.SetPIPABemerkung(const Value: string);
begin
  fPIPABemerkung := Value;
end;

procedure TProbenAnalyse.SetULfd(Value: Integer);
begin
  fUlfd := Value;
end;

class function TProbenAnalyse.StaticGetPB(const aPB: string): Int64;
var
  mPB : int64;
  s, mPbVersion : string;
begin
  s := StrLeft(aPB,10);
  TryStrToInt64(s,mPB);
  result := mPB;
end;

class function TProbenAnalyse.StaticGetVersion(const aPB: string): string;
begin
  result := StrAfter(StrLeft(aPB,10),aPB);
end;

class function TProbenAnalyse.StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; aExtension: string): string;
var
  s: string;
begin
  result := Format('K%d_PI%s', [aKundeNr,IntToStr(aPI)]);

  s := Trim(aExtension);
  if(s <> '')
  then result := result + s;
end;

class function TProbenAnalyse.StaticMakeFilenamePB(aKundeNr: Integer; aPI: int64; const aPB_Nr: string; aExtension: string): string;
var
  s: string;
begin
  result := Format('K%d_PI%s_PB%s', [aKundeNr,IntToStr(aPI),Trim(aPB_Nr)]);

  s := Trim(aExtension);
  if(s <> '')
  then result := result + '.' + s;
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.AddProbenAnalyse(const aPI: string; aULfd, aKundeNr: integer; aProbePruefauftrag: TPruefAuftrag): Integer;
var
  mPB64: Int64;
  mPI64: Int64;
  mAnalyse: AnalyseType;
  mProbenAnalyse: TProbenAnalyse;
begin
  TryStrToInt64(aPI, mPI64);
  TryStrToInt64(TPruefsatz.StaticGetPB(aProbePruefauftrag.PBDat,
                                       aProbePruefauftrag.PBLfd),
                                       mPB64);
  GetAnalyseart(aProbePruefauftrag.Art,mAnalyse);

  mProbenAnalyse := TProbenAnalyse.create( mPB64,
                                           '', // aPbVersion
                                           mPI64,
                                           IntToStr(aProbePruefauftrag.Art),
                                           Strip(mAnalyse.Oberbegriff),
                                           aKundeNr,
                                           '', // aKundeName
                                           0, // ADataRowID,
                                           aULfd,
                                           aProbePruefauftrag.PaNr,
                                           boolean(aProbePruefauftrag.Genehmigt),
                                           ''  // Portal-Notizen
                                         );

  result := Add(mProbenAnalyse);
end;

function TProbenAnalysenListe.CheckAllHoneytrace(aPI: int64; aStatus: THoneytraceModus): Boolean;
var
  mFindList: TProbenAnalysenListe;
  mIndex: integer;
  I: Integer;
begin
  result := true;
  mFindList:= TProbenAnalysenListe.Create;
  try
    SortPI_Ulfd;
    if FindPI(aPI,
              mFindList,
              true (* Sorted *)
              )
   then begin
     for I := 0 to mFindList.Count - 1
     do begin
       if (mFindList[i].HoneytraceModus <> aStatus)
       then begin
         result := false;
         break;
       end;//if
     end;//for
   end;//if
  finally
    mFindList.Free;
  end;
end;

{{
Prüft, ob in den List-Items der gesamten Liste
mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
}
function TProbenAnalysenListe.CheckHoneytraceErzeugen: Boolean;
var
  I: Integer;
begin
  result := false;
  for I := 0 to Count - 1
  do begin
    SortPI_Ulfd;
    if (Items[i].HoneytraceModus in [htmCreateProduction, htmCreateTest])
    then begin
      result := true;
      break;
    end;//if
  end;//for
end;

{{
Prüft, ob in den List-Items der gesamten Liste
oder den List-Items, die der "ULfd" im Parameter "aUlfdList" enthalten sind,
mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
}
function TProbenAnalysenListe.CheckHoneytraceErzeugen(aPI: int64; aUlfd: Integer): Boolean;
var
  mSuchListe: TProbenAnalysenListe;
begin
  result := false;
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    SortPI_Ulfd;
    if (FindPI_Ulfd(aPI,aUlfd,mSuchListe)
    and (mSuchListe.First.HoneytraceModus in [htmCreateProduction, htmCreateTest]))
    then begin
      result := true;
      exit;
    end;//if
  finally
    mSuchListe.Free;
  end;
end;

{{
Prüft, ob in den List-Items, die der Paramter "aPI" und "ULfd" im Parameter "aUlfdList" enthalten sind,
mindestens einmal das Honeytrace-Flag auf "htmCreateProduction" oder "htmCreateTest" gesetzt ist.
}
function TProbenAnalysenListe.CheckHoneytraceErzeugen(aPI: int64; aUlfdList: TStrings): Boolean;
var
  I: Integer;
  mUlfd: integer;
  mSuchListe: TProbenAnalysenListe;
begin
  result := false;
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    SortPI_Ulfd;
    for I := 0 to aUlfdList.Count - 1
    do begin
      mSuchListe.Clear;
      TryStrToInt(aUlfdList[i],mUlfd);
      if CheckHoneytraceErzeugen(aPI,mUlfd)
      then begin
        result := true;
        break;
      end;//if
    end;//for
  finally
    mSuchListe.Free;
  end;
end;

function TProbenAnalysenListe.ExistPI_Ulfd(aPI: int64; aUlfd: Integer; aSorted: Boolean = false): TProbenAnalyse;
var
  mFindList: TProbenAnalysenListe;
begin
  mFindList:= TProbenAnalysenListe.Create();
  try
    if Find(TProbenAnalyse.Create( 0, // aPB
                                   '', // aPbVersion
                                   aPI, // aPI,
                                   '',// aAnalyseArt,
                                   '', // aAnalyseName
                                   0, // aKundeNr,
                                   '', // aKundeName
                                   0, //ADataRowID
                                   aUlfd, // aUlfd
                                   0, // aPA,
                                   false,// Genehmigt
                                   '' // aPortalNotizen
                                   ),
                                   mFindList,
                                   TSortPIundULfd.Create,
                                   aSorted,
                                   0)
    then result := TProbenAnalyse(Items[IndexOf(mFindList.First)])
    else result := nil;
  finally
    mFindList.Free;
  end;
end;

function TProbenAnalysenListe.FindAltPA(aAltPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSuch : TProbenAnalyse;
begin
  mSuch := TProbenAnalyse.Create(0, // aPB
                                 '', // aPbVersion
                                 0, // aPI,
                                 '',// aAnalyseArt,
                                 '', // aAnalyseName
                                 0, // aKundeNr,
                                 '', // aKundeName
                                 0, //ADataRowID
                                 0, // aUlfd,
                                 0, //  aPA,
                                 false,// Genehmigt
                                 '' // aPortalNotizen
                                 );
  mSuch.AltPA := aAltPA;
  result := Find(mSuch,
                 aFindList,
                 TSortAltPA.Create,
                 aSorted,
                 aStartIndex);
end;

function TProbenAnalysenListe.FindAnalyseInPI(aPI: LongWord; aAnalyse: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0,'',aPI,IntToStr(aAnalyse),'', 0, '', 0, 0, 0, false,''), aFindList, TSortPiAnalyse.Create, false, aStartIndex);
end;

function TProbenAnalysenListe.FindAnalysePI_Ulfd(aPI: LongWord; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0, // aPB
                                       '', // aPbVersion
                                       aPI, // aPI,
                                       '',// aAnalyseArt,
                                       '', // aAnalyseName
                                       0, // aKundeNr,
                                       '', // aKundeName
                                       0, //ADataRowID
                                       aUlfd,
                                       0, //  aPA,
                                       false,// Genehmigt
                                       '' // aPortalNotizen
                                       ),
                                       aFindList,
                                       TSortPIundULfd.Create,
                                       aSorted,
                                       aStartIndex);
end;

function TProbenAnalysenListe.FindKundeNr(aKundeNr: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0,'',0,'','',aKundeNr,'', 0, 0, 0, false,''), aFindList, TSortKundeNr.Create, aSorted, aStartIndex);
end;

function TProbenAnalysenListe.FindPA(aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0,'',0,'','',0,'',0, 0, aPA, false,''), aFindList, TSortPA.Create, aSorted, aStartIndex);
end;

function TProbenAnalysenListe.FindPA_Kunde(aPA: LongWord; aKundeNr: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0, // aPB
                                       '', // aPbVersion
                                       0, // aPI,
                                       '',// aAnalyseArt,
                                       '', // aAnalyseName
                                       aKundeNr,
                                       '', // aKundeName
                                       0, //ADataRowID
                                       0, // aUlfd
                                       aPA,
                                       false,// Genehmigt
                                       '' // aPortalNotizen
                                       ),
                                       aFindList,
                                       TSort_PA_KundeNr.Create,
                                       aSorted,
                                       aStartIndex);
end;

function TProbenAnalysenListe.FindPB(const aPB: string; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(TProbenAnalyse.StaticGetPB(aPB),
                                       TProbenAnalyse.StaticGetVersion(aPB),
                                       0,'','',0,'',0,0, 0, false,''),
                                       aFindList, TSortPB_MitVersion.Create, false, aStartIndex);
end;

function TProbenAnalysenListe.FindPI(aPI: int64; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0,'',aPI,'','',0,'',0, 0, 0, false,''), aFindList, TSortPI.Create, aSorted, aStartIndex);
end;

function TProbenAnalysenListe.FindPI_PA(aPI: int64; aPA: LongWord; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0, // aPB
                                       '', // aPbVersion
                                       aPI, // aPI,
                                       '',// aAnalyseArt,
                                       '', // aAnalyseName
                                       0, // aKundeNr,
                                       '', // aKundeName
                                       0, //ADataRowID
                                       0, // aUlfd
                                       aPA, // aPA,
                                       false,// Genehmigt
                                       '' // aPortalNotizen
                                       ),
                                       aFindList,
                                       TSort_PI_PA.Create,
                                       aSorted,
                                       aStartIndex);
end;

function TProbenAnalysenListe.FindPI_PA_Kunde(aPI: int64; aPA: LongWord; aKundeNr: integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSort_PI_PA_Kunde: TSort_PI_PA_Kunde;
begin
  mSort_PI_PA_Kunde := TSort_PI_PA_Kunde.Create();
  try
    result := Find(TProbenAnalyse.Create(0, // aPB
                                         '', // aPbVersion
                                         aPI, // aPI,
                                         '',// aAnalyseArt,
                                         '', // aAnalyseName
                                         aKundeNr, // aKundeNr,
                                         '', // aKundeName
                                         0, //ADataRowID
                                         0, // aUlfd
                                         aPA, // aPA,
                                         false,// Genehmigt
                                         '' // aPortalNotizen
                                         ),
                                         aFindList,
                                         mSort_PI_PA_Kunde,
                                         aSorted,
                                         aStartIndex);
  finally
    mSort_PI_PA_Kunde.Free;
  end;
end;

function TProbenAnalysenListe.FindPI_Ulfd(aPI: int64; aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0, // aPB
                                       '', // aPbVersion
                                       aPI, // aPI,
                                       '',// aAnalyseArt,
                                       '', // aAnalyseName
                                       0, // aKundeNr,
                                       '', // aKundeName
                                       0, //ADataRowID
                                       aUlfd, // aUlfd
                                       0, // aPA,
                                       false,// Genehmigt
                                       '' // aPortalNotizen
                                       ),
                                       aFindList,
                                       TSortPIundULfd.Create,
                                       aSorted,
                                       aStartIndex);
end;

function TProbenAnalysenListe.Find_PPKAU(const aPI: int64; aPA: LongWord; aKundeNr, aAnalyseart, aUlfd: Integer; aFindList: TProbenAnalysenListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
begin
  result := Find(TProbenAnalyse.Create(0, // aPB
                                       '', // aPbVersion
                                       aPI,
                                       IntToStr(aAnalyseArt),
                                       '', // aAnalyseName
                                       aKundeNr,
                                       '', // aKundeName
                                       0, //ADataRowID
                                       aUlfd,
                                       aPA,
                                       false,// Genehmigt
                                       '' // aPortalNotizen
                                       ),
                                       aFindList,
                                       TSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Create,
                                       aSorted,
                                       aStartIndex);
end;

procedure TProbenAnalysenListe.Loesche(aPI: int64; aUlfd: Integer);
var
  mSuchListe: TProbenAnalysenListe;
  I: Integer;
begin
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    if FindAnalysePI_Ulfd(aPI,aUlfd,mSuchliste)
    then begin
      for I := 0 to mSuchliste.Count - 1
      do Remove(mSuchliste[i]);
    end;//if
  finally
    mSuchListe.Free;
  end;
end;

procedure TProbenAnalysenListe.SetzeAltKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aKundeNr,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.AltKundeNr := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeAltPA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aPA,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.AltPA := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeHoneytrace(aPI: int64; aUlfd: Integer; aHoneytraceModus: THoneytraceModus; aForce: Boolean; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aHoneytraceModus,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           if  (((aHoneytraceModus in [htmCreateProduction, htmCreateTest])and aForce )
                           or (aHoneytraceModus = htmNoCreate))
                           then aProbenAnalyse.HoneytraceModus:= aWert
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeKundeNr(aPI: int64; aUlfd, aKundeNr: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aKundeNr,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.KundeNr := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzePA(aPI: int64; aUlfd, aPA: Integer; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aPA,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.PA := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzePIPA_Bemerkung(aPI: int64; aUlfd: Integer; const aBemerkung: string; aIsSorted: Boolean = false);
begin
  SetzeProbenAnalyseWert(aPI,
                         aUlfd,
                         aBemerkung,
                         procedure(aProbenAnalyse: IProbenAnalyse; aWert: Variant)
                         begin
                           aProbenAnalyse.PIPABemerkung := aWert;
                         end,
                         aIsSorted);
end;

procedure TProbenAnalysenListe.SetzeProbenAnalyseWert(aPI: int64; aUlfd: Integer; aWert: Variant; aSetzeWertPrim: TSetzeWertProbenAnalyse; aIsSorted: Boolean);
var
  mFindList: TProbenAnalysenListe;
  mIndex: integer;
begin
  mFindList:= TProbenAnalysenListe.Create;
  try
    if FindPI_Ulfd(aPI,
                   aUlfd,
                   mFindList,
                   aIsSorted)
   then begin
     mIndex := IndexOf(mFindList[0]);

     if (mIndex > -1)
     then aSetzeWertPrim(Items[mIndex], aWert);
   end;//if
  finally
    mFindList.Free;
  end;
end;

procedure TProbenAnalysenListe.SortPB_MitVersion;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSortPB_MitVersion.Create)));
end;

procedure TProbenAnalysenListe.SortPB_OhneVersion;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSortPB_OhneVersion.Create)));
end;

procedure TProbenAnalysenListe.SortPI;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSortPI.Create)));
end;

procedure TProbenAnalysenListe.SortPI_Ulfd;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSortPIundULfd.Create)));
end;

procedure TProbenAnalysenListe.Sort_AltPA;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSortAltPA.Create)));
end;

procedure TProbenAnalysenListe.Sort_PA;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSortPA.Create)));
end;

procedure TProbenAnalysenListe.Sort_PA_KundeNr;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSort_PA_KundeNr.Create)));
end;

procedure TProbenAnalysenListe.Sort_PA_PI_KundeNr_AnalyseNr_Ulfd;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Create)));
end;

procedure TProbenAnalysenListe.Sort_PI_PA;
begin
  Sort((TComparer<IProbenAnalyse>(TProbenAnalysenListe.TSort_PI_PA.Create)));
end;

procedure TProbenAnalysenListe.Sort_PI_PA_Kunde;
var
  mSort_PI_PA_Kunde: TSort_PI_PA_Kunde;
begin
  mSort_PI_PA_Kunde:= TSort_PI_PA_Kunde.Create;
  try
    Sort((TComparer<IProbenAnalyse>(mSort_PI_PA_Kunde)));
  finally
    mSort_PI_PA_Kunde.Free;
  end;
end;

procedure TProbenAnalysenListe.SyncAltKundeNrZuKundeNr;
var
  I: Integer;
begin
  for I := 0 to Count - 1
  do Items[i].AltKundeNr := Items[i].KundeNr;
end;

procedure TProbenAnalysenListe.SyncAltPAzuPA;
var
  I: Integer;
begin
  for I := 0 to Count - 1
  do Items[i].AltPA := Items[i].PA;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortAltPA ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortAltPA.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.AltPA - aProbenAnalyse2.AltPA;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortKundeNr ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortKundeNr.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPA *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPA.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPB_MitVersion ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPB_MitVersion.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := CompareStr(aProbenAnalyse1.PbMitVersion,aProbenAnalyse2.PbMitVersion);
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPB_OhneVersion ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPB_OhneVersion.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PB - aProbenAnalyse2.PB;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSortPI *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPI.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe.TSortPiAnalyse **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPiAnalyse.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mAnalyse1, mAnalyse2: Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;
  if(result = 0)
  then begin
    result := CompareStr(aProbenAnalyse1.Analyse,aProbenAnalyse2.Analyse);
    if(result <> 0)
    then begin
      TryStrToInt(aProbenAnalyse1.Analyse,mAnalyse1);
      TryStrToInt(aProbenAnalyse1.Analyse,mAnalyse2);
      result := TAnalyse.StaticNurAnalyseNr(mAnalyse1) - TAnalyse.StaticNurAnalyseNr(mAnalyse2);
    end;
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TProbenAnalysenListe.TSortPIundULfd **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSortPIundULfd.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if(result <> 0)
  then exit;

  result := aProbenAnalyse1.Ulfd - aProbenAnalyse2.Ulfd;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbenAnalysenListe.TSort_PA_KundeNr *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PA_KundeNr.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSort_PA_PI_KundeNr_AnalyseNr_Ulfd ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PA_PI_KundeNr_AnalyseNr_Ulfd.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mAnalyse1, mAnalyse2: Integer;
begin
  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.Ulfd - aProbenAnalyse2.Ulfd;

  if (result <> 0)
  then exit;


  TryStrToInt(aProbenAnalyse1.Analyse,mAnalyse1);
  TryStrToInt(aProbenAnalyse1.Analyse,mAnalyse2);
  result := TAnalyse.StaticNurAnalyseNr(mAnalyse1) - TAnalyse.StaticNurAnalyseNr(mAnalyse2);
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysenListe.TSort_PI_PA ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PI_PA.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbenAnalysenListe.TSort_PI_PA_Kunde ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TProbenAnalysenListe.TSort_PI_PA_Kunde.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
begin
  result := aProbenAnalyse1.PI - aProbenAnalyse2.PI;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.PA - aProbenAnalyse2.PA;

  if (result <> 0)
  then exit;

  result := aProbenAnalyse1.KundeNr - aProbenAnalyse2.KundeNr;
end;


{ TProbenAnalysenListe.TSort_PI_PA_Kunde }

end.
