unit dStruktur;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, uFixParaManager;

type
  TStrukturData = class(TDataModule)
    Conn: TADOConnection;
    qrStrukturEx: TADOQuery;
    prcIU_StrukturEx: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure qrStrukturExNewRecord(DataSet: TDataSet);
    procedure ConnBeforeConnect(Sender: TObject);
  private
    fStrukturWhere: TStringlist;
    procedure PrepStrukturNr;
    procedure PrepStrukturKennung;
    function LadeStruktur(aNummer: Integer; const aKennung: string): Boolean;
  public
    function LadeStruktur_Nr_Kennung(aNummer: Integer; const aKennung: string): Boolean;
    function MakeSqlStruktur: string;
    function SpeicherStruktur(aStrukturNr: Integer; const aKennung: string; aKontoInland, aKontoEgAusland, aKontoSoAusland: Integer; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
  end;


implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses Funktion, uException;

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

    mPara := qrStrukturEx.Parameters.FindParam('StrukturNr');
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

    qrStrukturEx.Open;
    result := not qrStrukturEx.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TStrukturData.LadeStruktur'+#13#10+'%s',[E.Message]);
  end;
end;

function TStrukturData.LadeStruktur_Nr_Kennung(aNummer: Integer; const aKennung: string): Boolean;
begin
  PrepStrukturNr;
  PrepStrukturKennung;
  result := LadeStruktur(aNummer, aKennung);
end;

function TStrukturData.MakeSqlStruktur: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('ID');
    mSql.Add(',StrukturNr');
    mSql.Add(',Kennung');
    mSql.Add(',AngelegtAm');
    mSql.Add(',KontoInland');
    mSql.Add(',KontoEgAusland');
    mSql.Add(',KontoSoAusland');
    mSql.Add('from StrukturEx');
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
  fStrukturWhere.Add('and StrukturNr = :StrukturNr');
end;

procedure TStrukturData.qrStrukturExNewRecord(DataSet: TDataSet);
begin
  Dataset['AngelegtAm'] := now;
end;

function TStrukturData.SpeicherStruktur(aStrukturNr: Integer; const aKennung: string; aKontoInland, aKontoEgAusland, aKontoSoAusland: Integer; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
begin
  try
    prcIU_StrukturEx.Parameters.Refresh;
    prcIU_StrukturEx.Parameters.ParamByName('@ID').Value := aID;
    prcIU_StrukturEx.Parameters.ParamByName('@StrukturNr').Value := aStrukturNr;
    prcIU_StrukturEx.Parameters.ParamByName('@Kennung').Value := aKennung;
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
