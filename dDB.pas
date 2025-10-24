unit dDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB,variants, IdSimpleServer, IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient;

type
  TAfterLoad = reference to procedure(aDataset: TDataset);
  TAddSqlToWhereCondFn = reference to procedure(const aPara : string);
//  TMakeSql = function(sender: TObject):string of object;
  TMakeSql = reference to function:string;

  TDataDB = class(TDataModule)
    MainCon: TADOConnection;
    WirkstoffCon: TADOConnection;
    MitarbeiterCon: TADOConnection;
    VersandCon: TADOConnection;
    AnalyseCon: TADOConnection;
    EmailCon: TADOConnection;
    IdTCPClient1: TIdTCPClient;
    IdSimpleServer1: TIdSimpleServer;
    procedure MainConBeforeConnect(Sender: TObject);
  public
    class procedure StaticSetStringProcPara(aPara: TParameter; const aText: string); static;
  end;

var
  DataDB : TDataDB;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses Math, Funktion;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TDataDB ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TDataDB.MainConBeforeConnect(Sender: TObject);
begin
  (Sender as TADOConnection).ConnectionString := Main.CurrentConString;
  (Sender as TADOConnection).KeepConnection := true;
  TMain.LogEvent(Format('TDataDB.DBBeforeConnect -> Conn-Name: "%s" Conn-String: "%s"',
                        [(Sender as TADOConnection).Name,
                         (Sender as TADOConnection).ConnectionString]));
end;

class procedure TDataDB.StaticSetStringProcPara(aPara: TParameter; const aText: string);
begin
  if(Trim(aText) = '')
  then aPara.value := ''
  else aPara.value := Copy(aText,1,Math.Min(Length(aText),aPara.Size));
end;


end.








