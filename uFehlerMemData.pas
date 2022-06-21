unit uFehlerMemData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient;

type
  TFehlerType = ( fhlGenehmigung,
                  fhlPIperPBladen,
                  fhlProbeManager );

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

procedure TFehlerMemData.mtFehlerCalcFields(DataSet: TDataSet);
begin
  Dataset['NurDateinamePB_PDF'] := TPath.GetFileName(mtFehlerDateinameLangePB_PDF.AsString);
end;

procedure TFehlerMemData.mtFehlerOkGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

end.
