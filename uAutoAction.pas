unit uAutoAction;

interface

uses uBasisList;

type
  TAutoActionKategorie = (aatPrintPB);
  TAutoActionStatus= (aasToDo, aasDone);

  TAutoAction = class(TInterfacedObject)
  private
    fAnalyseNr: Integer;
    fAutoActionTyp: TAutoActionKategorie;
    fID: Integer;
    fPA: Integer;
    fPB: string;
    fPI: Int64;
    fStatus: TAutoActionStatus;
    fULfd: Integer;
  public
    destructor Destroy; override;
    property AnalyseNr: Integer read fAnalyseNr write fAnalyseNr;
    property AutoActionTyp: TAutoActionKategorie read fAutoActionTyp write fAutoActionTyp;
    property ID: Integer read fID write fID;
    property PA: Integer read fPA write fPA;
    property PB: string read fPB write fPB;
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


end.
