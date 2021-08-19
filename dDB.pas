unit dDB;

interface

uses
  System.SysUtils, System.Classes, Funktion, Data.DB, Data.Win.ADODB;

type
  TDataDB = class(TDataModule)
    DB: TADOConnection;
    qrPI: TADOQuery;
    qrTmp: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
    procedure qrPIAfterOpen(DataSet: TDataSet);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }

  end;

var
  DataDB: TDataDB;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

procedure TDataDB.DBBeforeConnect(Sender: TObject);
begin
//  DB.ConnectionString := Main.prpConnectionString02;
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
  TMain.LogEvent('procedure TDataDB.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

procedure TDataDB.qrPIAfterOpen(DataSet: TDataSet);
begin
  if qrPI.IsEmpty then
  begin
    qrPI.Insert;
    qrPI['Datum'] := qrPI.Parameters.ParamByName('Datum').Value;
    qrPI.Post;
  end;
end;

end.
