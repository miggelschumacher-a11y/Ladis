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
  public
    class procedure StaticSetStringProcPara(aPara: TParameter; const aText: string); static;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
***************************************************************************************************************************************************************************************************************************************************** TDataDB ******************************************************************************************************************************************************************************************************************************************************
}
procedure TDataDB.DBBeforeConnect(Sender: TObject);
begin
//  DB.ConnectionString := Main.prpConnectionString02;
  DB.ConnectionString := Main.CurrentConString;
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

class procedure TDataDB.StaticSetStringProcPara(aPara: TParameter; const aText: string);
begin
  aPara.value := Copy(aText,1,aPara.Size);
end;

end.

