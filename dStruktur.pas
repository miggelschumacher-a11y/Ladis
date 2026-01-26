unit dStruktur;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB;

type
  TStrukturData = class(TDataModule)
    Conn: TADOConnection;
    qrStruktur: TADOQuery;
    IU_Struktur: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;


implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses Funktion;

{$R *.dfm}

procedure TStrukturData.DataModuleCreate(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

end.
