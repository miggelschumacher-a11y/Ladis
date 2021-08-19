unit ImpExp;

interface

uses
  System.SysUtils, System.Classes, Xml.xmldom, Xml.XMLIntf, Xml.Win.msxmldom,
  System.TypInfo, ActiveX, MSXML, comobj, Sonstig, Typen, Forms;

type
  EImpExp = class(Exception)
  end;

  EInvalidStatus = class(EImpExp)
  end;

  EInvalidNoHeaderLine = class(EImpExp)
  end;

  EInvalidHeaderLine = class(EImpExp)
  end;

  EKeineDaten = class(EImpExp)
  end;

  EInvalidData = class(EImpExp)
  end;

  EInvalidCsmParamter = class(EImpExp)
  end;

    // Delegate für Protokoll-Eintrag
  TAddProtFn = procedure(const aMsg : String; aStatus : TInfoTyp) of object;
    // Delegate für Job-Eintrag z.B in TUniLabImport-Formular
  TAddJobFn = procedure(const aJob : String) of object;
    // Delegate für Job-Eintrag z.B in TUniLabImport-Formular
  TRemoveJobFn = procedure(const aJob : String) of object;

  TImpExpPara = class;
  IImpExp = interface
    procedure addFile (const aFileName: String);
    procedure addProt(const aMsg : String; aStatus : TInfoTyp);
    procedure execute(const aFileName: String);
    function getAbbruch:Boolean;
    procedure setAbbruch(aStatus : Boolean);
    property prpAbbruch : Boolean read getAbbruch write setAbbruch;
//    property onAddProt : TAddProtFn read getOnAddProt write setOnAddProt;
  end;

  TImportdata = class abstract(TInterfacedObject, IImpExp)
  private
  private
    FprpAbbruch : Boolean;
    procedure setAbbruch(aStatus : Boolean);
    function getAbbruch():Boolean;
  protected
    FprpFileList: TStringlist;
    FAktuelleDateiName: String;
    FprpKundenNr: Integer;
    FKundenSatzNr : Integer;
    FprpKundenData: KundenType;
    FErrorList: TStringlist;
    FOkList: TStringlist;
    FonAddProt : TAddProtFn;
    FonAddJob : TAddJobFn;
    FonRemoveJob : TRemoveJobFn;
    procedure doImport; virtual; abstract;
    procedure addProt(const aMsg : String; aStatus : TInfoTyp);overload;
    procedure addProt(const aMsg, aFeld : String; aStatus : TInfoTyp);overload;
    function ladeKunde():Boolean;
    function pruefeDatei(const aDatei: String): Boolean; virtual; abstract;
    procedure doFehler; virtual; abstract;
  public
    constructor Create(aPara: TImpExpPara); reintroduce;
    destructor Destroy;override;
    procedure addFile(const aFileName: String);
    procedure execute(const aFileName: String);virtual;
    property prpFileList: TStringlist read FprpFileList;
    property prpKundenNr: Integer read FprpKundenNr;
    property prpAbbruch : Boolean read getAbbruch write setAbbruch;
    property onAddProt : TAddProtFn read FonAddProt write FonAddProt;
    property onAddJob : TAddJobFn read FonAddJob write FonAddJob;
    property onRemoveJob : TRemoveJobFn read FonRemoveJob write FonRemoveJob;
    property prpErrorList : TStringlist read FErrorList write FErrorList;
  end;

  TImpExpPara = class
  public
    FonAddProt : TAddProtFn;
    FonAddJob : TAddJobFn;
    FonRemoveJob : TRemoveJobFn;
  end;

var
  XMLdata: TImportdata;

implementation

uses
  Calls;

constructor TImportdata.Create(aPara: TImpExpPara);
begin
  inherited Create();
  FprpFileList := TStringList.Create;
  FErrorList := TStringList.Create;
  FOkList := TStringList.Create;
  onAddProt := aPara.FonAddProt;
  onAddJob := aPara.FonAddJob;
  onRemoveJob := aPara.FonRemoveJob;
end;

procedure TImportdata.setAbbruch(aStatus : Boolean);
begin
  FprpAbbruch := aStatus;
end;

function TImportdata.getAbbruch():Boolean;
begin
  result := FprpAbbruch;
end;

procedure TImportdata.execute(const aFileName: String);
var
  I: Integer;
  mAllesOk : Boolean;
begin
  mAllesOk := false;
  FErrorList.Clear;
  FOkList.Clear;
  try
    FAktuelleDateiName := aFileName;
    doImport();
  except
    on E : Exception do
    begin
      // Dateifehler in Protokoll schreiben
      AddProt(E.Message,TInfoTyp.Fehler);
    end;
  end;
end;

function TImportdata.ladeKunde: Boolean;
begin
  FKundenSatzNr := KundenNrVz.ReadInt(FprpKundenNr);
  LoadKunde(FKundenSatzNr,FprpKundenData);
  result := FprpKundenData.Nummer > 0;
end;

procedure TImportdata.AddFile(const aFileName: String);
begin
  FprpFileList.Add(aFileName);
end;

procedure TImportdata.addProt(const aMsg: String; aStatus: TInfoTyp);
var
  s,mStatus : String;
begin
  mStatus := GetEnumName(TypeInfo(TInfoTyp),Ord(aStatus));
  s := Format('%s -- %-'+IntToStr((10-Length(mStatus)))+'s -- Datei: %s -- %s',[DateTimeToStr(now),mStatus,ExtractFileName(FAktuelleDateiName),aMsg]);
  if Assigned(onAddProt) then
    onAddProt(s,aStatus);
  case aStatus of
    TInfoTyp.Ok: FOkList.Add(s);
    TInfoTyp.Fehler: FErrorList.Add(s);
    else raise EInvalidStatus.CreateFmt('Status: "%s" wird nicht ausgwertet!',[mStatus]);
  end;//case
end;

procedure TImportdata.addProt(const aMsg, aFeld : String; aStatus : TInfoTyp);
var
  mStatus, s : String;
begin
  mStatus := GetEnumName(TypeInfo(TInfoTyp),Ord(aStatus));
  s := Format('%s -- %-'+IntToStr((10-Length(mStatus)))+'s -- Datei: "%s" -> %-'+
             IntToStr((25-Length(aFeld)))+'s -> %s',[DateTimeToStr(now),mStatus,ExtractFileName(FAktuelleDateiName),aFeld,aMsg]);
  if Assigned(onAddProt) then
    onAddProt(s,aStatus);

  case aStatus of
    TInfoTyp.Ok: FOkList.Add(s);
    TInfoTyp.Fehler: FErrorList.Add(s);
    else raise EInvalidStatus.CreateFmt('Status: "%s" wird nicht ausgwertet!',[mStatus]);
  end;
end;

destructor TImportdata.Destroy;
begin
  FprpFileList.Free;
  FErrorList.Free;
  FOkList.Free;
  inherited;
end;

end.
