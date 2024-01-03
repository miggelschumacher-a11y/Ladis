unit dLabor;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TLaborDaten = class(TDataModule)
    qrPruefInOut: TADOQuery;
    Connection: TADOConnection;
  private
    fConnectionString: string;
  public
    property ConnectionString: string read fConnectionString write fConnectionString;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.

