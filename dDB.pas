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

var
  DataDB : TDataDB;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses Math;

{
***************************************************************************************************************************************************************************************************************************************************** TDataDB ******************************************************************************************************************************************************************************************************************************************************
}
procedure TDataDB.DBBeforeConnect(Sender: TObject);
begin
//  DB.ConnectionString := Main.prpConnectionString02;
  DB.ConnectionString := Main.CurrentConString;
  DB.KeepConnection := true;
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
  if(Trim(aText) = '')
  then aPara.value := ''
  else aPara.value := Copy(aText,1,Math.Min(Length(aText),aPara.Size));
end;

end.

