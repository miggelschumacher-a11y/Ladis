unit uRepPruefbericht;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Bde.DBTables, JvBDEMemTable, frxClass, frxDBSet, Data.Win.ADODB, frxPreview;

type
  TRepPruefberichtForm = class(TForm)
    frxReport1: TfrxReport;
    dsPageHeader: TfrxDBDataset;
    qrPageHeader: TADOQuery;
    qrPageHeaderLogo: TBlobField;
    qrPageHeaderName: TStringField;
    qrPageHeaderDatum: TStringField;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    procedure Execute(aPI, aULfd: Integer);
    class procedure StaticExecute(const aConnectionString: string; aPI, aULfd: Integer);
  end;


implementation

{
*********************************************************************************************************************************************************************************************************************************************** TRepPruefberichtForm ***********************************************************************************************************************************************************************************************************************************************
}
constructor TRepPruefberichtForm.Create(const aConnectionString: string);
begin
  inherited Create(Application);
  qrPageHeader.ConnectionString := aConnectionString;
end;

procedure TRepPruefberichtForm.Execute(aPI, aULfd: Integer);
begin
  frxReport1.PrepareReport;
  frxReport1.ShowReport();
end;

class procedure TRepPruefberichtForm.StaticExecute(const aConnectionString: string; aPI, aULfd: Integer);
var
  mRepPruefberichtForm: TRepPruefberichtForm;
begin
  mRepPruefberichtForm := TRepPruefberichtForm.Create(aConnectionString);
  try
    mRepPruefberichtForm.Execute(aPI,aUlfd);
  finally
    mRepPruefberichtForm.Free;
  end;
end;

{$R *.dfm}

end.
