unit dKonfig;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TKonfigData = class(TDataModule)
    DB: TADOConnection;
    qrCEO: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    function LadeCEO_Ex:string;
    class function LadeCEO:string;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Funktion;

procedure TKonfigData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;

// Lädt den aktuellen Geschäftsführer
class function TKonfigData.LadeCEO: string;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    mKonfigData.LadeCEO_Ex;
  finally
    mKonfigData.Free;
  end;
end;

// Lädt den aktuellen Geschäftsführer
function TKonfigData.LadeCEO_Ex: string;
begin
  qrCEO.Close;
  qrCEO.Open;
  result := Trim(qrCEO.FieldByName('BezDE').AsString);
  qrCEO.Close;
end;

end.
