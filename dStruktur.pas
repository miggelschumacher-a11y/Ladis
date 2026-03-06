unit dStruktur;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, uFixParaManager;

type
  TStrukturData = class(TDataModule)
    Conn: TADOConnection;
    qrStrukturEx: TADOQuery;
    prcIU_StrukturEx: TADOStoredProc;
    prcDeleteStruktur: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure qrStrukturExNewRecord(DataSet: TDataSet);
    procedure ConnBeforeConnect(Sender: TObject);
  private
    fStrukturWhere: TStringlist;
    procedure PrepStrukturNr;
    procedure PrepStrukturKennung;
    function LadeStruktur(aNummer: Integer; const aKennung: string): Boolean;
    procedure LoescheStruktur(aNummer: integer);
  public
    class procedure StaticLoescheStruktur(aNummer: integer); static;
    function LadeStrukturNr(aNummer: Integer): Boolean;
    function MakeSqlStruktur: string;
    function SpeicherStruktur(aStrukturNr: Integer; const aKennung: string; aKontoInland, aKontoEgAusland, aKontoSoAusland: Integer; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
  end;


implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses Funktion, uException, Calls;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TStrukturData *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TStrukturData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TStrukturData.DataModuleCreate(Sender: TObject);
begin
  fStrukturWhere := TStringlist.Create;
end;

procedure TStrukturData.DataModuleDestroy(Sender: TObject);
begin
  fStrukturWhere.Free;
end;

{{
Löscht die Daten mit der Nummer = aNummer aus den Tabellen Struktur und StrukturEx
}
procedure TStrukturData.LoescheStruktur(aNummer: integer);
begin
  try
    prcDeleteStruktur.Parameters.Refresh;
    prcDeleteStruktur.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcDeleteStruktur.ExecProc;
  except
    on E : Exception
    do raise Exception.CreateFmt('TStrukturData.LoescheStruktur'+#13#10+'%s',[E.Message]);
  end;
end;

function TStrukturData.LadeStruktur(aNummer: Integer; const aKennung: string): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    qrStrukturEx.Close;
    qrStrukturEx.Sql.Clear;
    qrStrukturEx.Sql.Text := MakeSqlStruktur;
    qrStrukturEx.Sql.AddStrings(fStrukturWhere);
    qrStrukturEx.Prepared := true;

    mPara := qrStrukturEx.Parameters.FindParam('Nummer');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aNummer;
    end;

    mPara := qrStrukturEx.Parameters.FindParam('Kennung');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aKennung;
    end;

  //  LadisSaveToFile(qrStrukturEx.SQL);

    qrStrukturEx.Open;
    result := not qrStrukturEx.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TStrukturData.LadeStruktur'+#13#10+'%s',[E.Message]);
  end;
end;

function TStrukturData.LadeStrukturNr(aNummer: Integer): Boolean;
begin
  fStrukturWhere.Clear;
  PrepStrukturNr;
  result := LadeStruktur( aNummer
                         ,'' // Kennung
                         );
end;

{{
Löscht die Daten mit der Nummer = aNummer aus den Tabellen Struktur und StrukturEx
}
class procedure TStrukturData.StaticLoescheStruktur(aNummer: integer);
var
  mStrukturData: TStrukturData;
begin
  mStrukturData := TStrukturData.Create();
  try
    mStrukturData.LoescheStruktur(aNummer);
  finally
    mStrukturData.Free;
  end;
end;

function TStrukturData.MakeSqlStruktur: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' REC_ID');
    mSql.Add(',Punkt');
    mSql.Add(',IP5');
    mSql.Add(',IP4');
    mSql.Add(',IP3');
    mSql.Add(',IP2');
    mSql.Add(',IP1');
    mSql.Add(',AutoAuswert');
    mSql.Add(',KontoSoAusland');
    mSql.Add(',KontoEgAusland');
    mSql.Add(',KontoInland');
    mSql.Add(',Kuerzel');
    mSql.Add(',Kennung');
    mSql.Add(',Stufe');
    mSql.Add(',Nummer');
    mSql.Add(',IncoID');
    mSql.Add(',IncoAngelegtAm');
    mSql.Add(',IncoKontoSoAusland');
    mSql.Add(',IncoKontoEgAusland');
    mSql.Add(',IncoKontoInLand');
    mSql.Add('from Struktur_V');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TStrukturData.PrepStrukturKennung;
begin
  fStrukturWhere.Add('and Kennung = :Kennung');
end;

procedure TStrukturData.PrepStrukturNr;
begin
  fStrukturWhere.Add('and Nummer = :Nummer');
end;

procedure TStrukturData.qrStrukturExNewRecord(DataSet: TDataSet);
begin
  Dataset['IncoAngelegtAm'] := now;
end;

function TStrukturData.SpeicherStruktur(aStrukturNr: Integer; const aKennung: string; aKontoInland, aKontoEgAusland, aKontoSoAusland: Integer; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
begin
  try
    prcIU_StrukturEx.Parameters.Refresh;
    prcIU_StrukturEx.Parameters.ParamByName('@ID').Value := aID;
    prcIU_StrukturEx.Parameters.ParamByName('@StrukturNr').Value := aStrukturNr;
    prcIU_StrukturEx.Parameters.ParamByName('@KontoInland').Value := aKontoInland;
    prcIU_StrukturEx.Parameters.ParamByName('@KontoEgAusland').Value := aKontoEgAusland;
    prcIU_StrukturEx.Parameters.ParamByName('@KontoSoAusland').Value := aKontoSoAusland;
    prcIU_StrukturEx.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
    prcIU_StrukturEx.ExecProc;
    result := prcIU_StrukturEx.Parameters.ParamByName('@ReturnID').Value;
  except on E: Exception
    do raise ELadisException.CreateFmt('TStrukturData.SpeicherStruktur'+#13#10+'%s',[E.Message]);
  end;
end;

end.
