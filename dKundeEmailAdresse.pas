// Erstellt am 09.04.2019 von Michael Schumacher

unit dKundeEmailAdresse;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TKundeEmailAdresseData = class(TDataModule)
      DB: TADOConnection;
      qrEmail: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
    procedure qrEmailNewRecord(DataSet: TDataSet);
    procedure qrEmailBeforePost(DataSet: TDataSet);
    procedure qrEmailAfterPost(DataSet: TDataSet);
    procedure qrEmailAfterOpen(DataSet: TDataSet);
  public
    type
      TEmailTyp = (Allgemein, PB_Versand);
  public
    const
      cEmailTyp: array[TEmailTyp] of string = ('Allgemein','PB-Versand');
    procedure Lade(aKunde : Integer);
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion;

{$R *.dfm}

{
********************************************************************************************************************************************************************************************************************************************** TKundeEmailAdresseData **********************************************************************************************************************************************************************************************************************************************
}
procedure TKundeEmailAdresseData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;

procedure TKundeEmailAdresseData.Lade(aKunde : Integer);
begin
  qrEmail.Close;
  qrEmail.Parameters.ParamByName('KundeNr').Value := aKunde;
  qrEmail.Open;
end;

procedure TKundeEmailAdresseData.qrEmailAfterOpen(DataSet: TDataSet);
begin
  TDateTimeField(Dataset.FieldByName('AngelegtAm')).DisplayFormat := 'dd.mm.yyyy hh:nn';
  TDateTimeField(Dataset.FieldByName('GeaendertAm')).DisplayFormat := 'dd.mm.yyyy hh:nn';
end;

procedure TKundeEmailAdresseData.qrEmailAfterPost(DataSet: TDataSet);
begin
  DataSet.Refresh;
end;

procedure TKundeEmailAdresseData.qrEmailBeforePost(DataSet: TDataSet);
begin
  if DataSet.State = dsEdit then
  begin
    Dataset['GeaendertVon'] := Main.GetAnwender;
    Dataset['GeaendertAm'] := now;
  end;
end;

procedure TKundeEmailAdresseData.qrEmailNewRecord(DataSet: TDataSet);
begin
  Dataset['AngelegtVon'] := Main.GetAnwender;
  Dataset['AngelegtAm'] := now;
end;

end.
