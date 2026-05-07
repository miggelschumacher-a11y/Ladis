unit dTextbaustein;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Datasnap.Provider, Datasnap.DBClient, JvDataSource;

type
  TTextbausteinDB = class(TDataModule)
    Conn: TADOConnection;
    qrA_Version: TADOQuery;
    ADOQuery2: TADOQuery;
    ADOQuery3: TADOQuery;
    ADOQuery4: TADOQuery;
    ADOQuery5: TADOQuery;
    cdsA_Version: TClientDataSet;
    dpA_Version: TDataSetProvider;
    prcIU_A_Version: TADOStoredProc;
  end;


implementation

uses Funktion;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.
