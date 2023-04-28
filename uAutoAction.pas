unit uAutoAction;

interface

uses uBasisList;

type
  TAutoActionKategorie = (aatKeine, aatPrintPBS);
  TAutoActionStatus = (aasToDo, aasProcessing, aasDone);

  TAutoAction = class(TInterfacedObject)
  private
    fAnalyseNr: Integer;
    fAngelegtAm: TDateTime;
    fAngelegtVon: string;
    fID: Integer;
    fKategorie: TAutoActionKategorie;
    fKorrekturNr: Integer;
    fLadisMitarbeiterNr: Integer;
    fPA: Integer;
    fPB: string;
    fPbMitKorrekturNr: string;
    fPI: Int64;
    fStatus: TAutoActionStatus;
    fULfd: Integer;
  public
    destructor Destroy; override;
    procedure Clear;
    function Copy: TAutoAction;
    property AnalyseNr: Integer read fAnalyseNr write fAnalyseNr;
    property AngelegtAm: TDateTime read fAngelegtAm write fAngelegtAm;
    property AngelegtVon: string read fAngelegtVon write fAngelegtVon;
    property ID: Integer read fID write fID;
    property Kategorie: TAutoActionKategorie read fKategorie write fKategorie;
    property KorrekturNr: Integer read fKorrekturNr write fKorrekturNr;
    property LadisMitarbeiterNr: Integer read fLadisMitarbeiterNr write fLadisMitarbeiterNr;
    property PA: Integer read fPA write fPA;
    property PB: string read fPB write fPB;
    property PbMitKorrekturNr: string read fPbMitKorrekturNr write fPbMitKorrekturNr;
    property PI: Int64 read fPI write fPI;
    property Status: TAutoActionStatus read fStatus write fStatus;
    property ULfd: Integer read fULfd write fULfd;
  end;

  TAutoActionList = class(TBasisList<TAutoAction>)
  end;

implementation

{
*************************************************************************************************************************************************************************************************************************************************** TAutoAction ****************************************************************************************************************************************************************************************************************************************************
}
destructor TAutoAction.Destroy;
var
  i: integer;
begin
  i := 0;
  inherited Destroy;
end;

procedure TAutoAction.Clear;
begin
  ID := 0;
  AngelegtAm := 0;
  AngelegtVon := '';
  Kategorie := aatKeine;
  PI := 0;
  PB := '';
  KorrekturNr := 0;
  AnalyseNr := 0;
  Status := aasToDo;
  ulfd := 0;
  LadisMitArbeiterNr := 0;
  PA := 0;
end;

function TAutoAction.Copy: TAutoAction;
begin
  result := TAutoAction.Create;
  result.ID := ID;
  result.AngelegtAm := AngelegtAm;
  result.AngelegtVon := AngelegtVon;
  result.Kategorie := Kategorie;
  result.PI := PI;
  result.PB := PB;
  result.KorrekturNr := KorrekturNr;
  result.AnalyseNr := AnalyseNr;
  result.Status := Status;
  result.ulfd := ulfd;
  result.LadisMitArbeiterNr := LadisMitArbeiterNr;
  result.PA := PA;
end;


end.
