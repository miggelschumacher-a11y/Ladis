unit uFehlerMemData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient;

type
  TFehlerType = ( fhlGenehmigung,
                  fhlPIperPBladen,
                  fhlProbeManager,
                  fhlKomplettAuftragsKunde );

  TFehlerMemData = class(TDataModule)
    mtFehler: TClientDataSet;
    mtFehlerID: TAutoIncField;
    mtFehlerPI: TLargeintField;
    mtFehlerPB: TStringField;
    mtFehlerAnalyseNr: TIntegerField;
    mtFehlerAnalyseBez: TStringField;
    mtFehlerKundeNr: TIntegerField;
    mtFehlerKundeName: TStringField;
    mtFehlerFehlerText: TMemoField;
    mtFehlerDateinameLangePB_PDF: TStringField;
    mtFehlerNurDateinamePB_PDF: TStringField;
    mtFehlerOk: TSmallintField;
    mtFehlerDB_ID: TIntegerField;
    mtFehlerUlfd: TSmallintField;
    mtFehlerFehlerTyp: TSmallintField;
    procedure DataModuleCreate(Sender: TObject);
    procedure mtFehlerCalcFields(DataSet: TDataSet);
    procedure mtFehlerOkGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  public
    function LocateDB_ID(aDB_ID: Integer): Integer;
    function LocatePB(const aPB: string): Integer;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  System.IOUtils;

{
************************************************************************************************************************************************************************************************************************************************** TFehlerMemData **************************************************************************************************************************************************************************************************************************************************
}
procedure TFehlerMemData.DataModuleCreate(Sender: TObject);
begin
  if not mtFehler.Active
  then mtFehler.CreateDataSet;
end;

function TFehlerMemData.LocateDB_ID(aDB_ID: Integer): Integer;
begin
  if(mtFehler.Locate('DB_ID',aDB_ID,[]))
  then result := mtFehler.FieldByName('ID').AsInteger
  else result := 0;
end;

function TFehlerMemData.LocatePB(const aPB: string): Integer;
begin
  if(mtFehler.Locate('PB',aPB,[]))
  then result := mtFehler.FieldByName('ID').AsInteger
  else result := 0;
end;

procedure TFehlerMemData.mtFehlerCalcFields(DataSet: TDataSet);
begin
  Dataset['NurDateinamePB_PDF'] := TPath.GetFileName(mtFehlerDateinameLangePB_PDF.AsString);
end;

procedure TFehlerMemData.mtFehlerOkGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

end.



