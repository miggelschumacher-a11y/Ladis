unit dExport;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient;

type
  TExportData = class(TDataModule)
    cdsExport: TClientDataSet;
    cdsExportID: TAutoIncField;
    cdsExportKategorie01: TSmallintField;
    cdsExportKategorie02: TSmallintField;
  public
    procedure Init;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TExportData ****************************************************************************************************************************************************************************************************************************************************
}
procedure TExportData.Init;
begin
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.

