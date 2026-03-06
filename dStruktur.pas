unit dStruktur;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, uFixParaManager;

type
  TStrukturData = class(TDataModule)
    Conn: TADOConnection;
    qrStrukturEx: TADOQuery;
    prcIU_StrukturEx: TADOStoredProc;
    prcIU_Struktur: TADOStoredProc;
    qrStrukturV: TADOQuery;
    prcDeleteStrukur: TADOStoredProc;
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
    class function StaticMakeKennung(aIP: array of byte): string; static;
    function LadeStrukturNr(aNummer: Integer): Boolean;
    function MakeSqlStruktur: string;
    function SpeicherLadisStruktur(aNummer, aStufe: Integer; const aKuerzel: string; aKontoInland, aKontoEgAusland, aKontoSoAusland, aAutoAuswert, aIP1, aIP2, aIP3, aIP4, aIP5, aPunkt: Integer; aREC_ID: Integer = 0): Integer;
    function SpeicherStruktur(aNummer, aStufe: Integer; const aKuerzel: string; aKontoInland, aIncoKontoInland, aKontoEgAusland, aIncoKontoEgAusland, aKontoSoAusland, aIncoKontoSoAusland: Integer; aAngelegtAm: TDateTime; aIP1, aIP2, aIP3, aIP4, aIP5, aPunkt, aAutoAuswert, aIncoID: Integer; aREC_ID: Integer = 0): Integer;
    function SpeicherStrukturEx(aStrukturNr, aKontoInland, aKontoEgAusland, aKontoSoAusland: Integer; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
    {{
    Löscht die Daten mit der Nummer = aNummer aus den Tabellen Struktur und StrukturEx
    }
    procedure LoescheStruktur(aNummer: integer);
    {{
    Löscht die Daten mit der Nummer = aNummer aus den Tabellen Struktur und StrukturEx
    }
    class procedure StaticLoescheStruktur(aNummer: integer); static;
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

//    Calls.LadisSaveToFile(qrStrukturEx.sql);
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
                         ,''// aKennung
                         );
end;

{{
Löscht die Daten mit der Nummer = aNummer aus den Tabellen Struktur und StrukturEx
}
procedure TStrukturData.LoescheStruktur(aNummer: integer);
begin
  try
    prcDeleteStrukur.Parameters.Refresh;
    prcDeleteStrukur.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcDeleteStrukur.ExecProc;
  except
    on E : Exception
    do raise Exception.CreateFmt('TStrukturData.LoescheStruktur'+#13#10+'%s',[E.Message]);
  end;
end;

function TStrukturData.MakeSqlStruktur: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add('REC_ID');
    mSql.Add(',IncoID');
    mSql.Add(',Nummer');
    mSql.Add(',Kennung');
    mSql.Add(',IncoAngelegtAm');
    mSql.Add(',KontoInland');
    mSql.Add(',KontoEgAusland');
    mSql.Add(',KontoSoAusland');
    mSql.Add(',IncoKontoInland');
    mSql.Add(',IncoKontoEgAusland');
    mSql.Add(',IncoKontoSoAusland');
    mSql.Add(',Stufe');
    mSql.Add(',AutoAuswert');
    mSql.Add(',Kuerzel');
    mSql.Add(',Punkt');
    mSql.Add(',IP1');
    mSql.Add(',IP2');
    mSql.Add(',IP3');
    mSql.Add(',IP4');
    mSql.Add(',IP5');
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

function TStrukturData.SpeicherLadisStruktur(aNummer, aStufe: Integer; const aKuerzel: string; aKontoInland, aKontoEgAusland, aKontoSoAusland, aAutoAuswert, aIP1, aIP2, aIP3, aIP4, aIP5, aPunkt: Integer; aREC_ID: Integer = 0): Integer;
begin
  try
    prcIU_Struktur.Parameters.Refresh;
    prcIU_Struktur.Parameters.ParamByName('@REC_ID').Value := aREC_ID;
    prcIU_Struktur.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcIU_Struktur.Parameters.ParamByName('@Stufe').Value := aStufe;
    prcIU_Struktur.Parameters.ParamByName('@Kennung').Value := StaticMakeKennung([aIP1, aIP2, aIP3, aIP4, aIP5]);
    prcIU_Struktur.Parameters.ParamByName('@Kuerzel').Value := aKuerzel;
    prcIU_Struktur.Parameters.ParamByName('@KontoInland').Value := aKontoInland;
    prcIU_Struktur.Parameters.ParamByName('@KontoEgAusland').Value := aKontoEgAusland;
    prcIU_Struktur.Parameters.ParamByName('@KontoSoAusland').Value := aKontoSoAusland;
    prcIU_Struktur.Parameters.ParamByName('@AutoAuswert').Value := aAutoAuswert;
    prcIU_Struktur.Parameters.ParamByName('@IP1').Value := aIP1;
    prcIU_Struktur.Parameters.ParamByName('@IP2').Value := aIP2;
    prcIU_Struktur.Parameters.ParamByName('@IP3').Value := aIP3;
    prcIU_Struktur.Parameters.ParamByName('@IP4').Value := aIP4;
    prcIU_Struktur.Parameters.ParamByName('@IP5').Value := aIP5;
    prcIU_Struktur.Parameters.ParamByName('@Punkt').Value := aPunkt;
    prcIU_Struktur.ExecProc;
    result := prcIU_Struktur.Parameters.ParamByName('@ReturnID').Value;
  except on E: Exception
    do raise ELadisException.CreateFmt('TStrukturData.SpeicherLadisStruktur'+#13#10+'%s',[E.Message]);
  end;
end;

function TStrukturData.SpeicherStruktur(aNummer, aStufe: Integer; const aKuerzel: string; aKontoInland, aIncoKontoInland, aKontoEgAusland, aIncoKontoEgAusland, aKontoSoAusland, aIncoKontoSoAusland: Integer; aAngelegtAm: TDateTime; aIP1, aIP2, aIP3, aIP4, aIP5, aPunkt, aAutoAuswert, aIncoID: Integer; aREC_ID: Integer = 0): Integer;
begin
  result := SpeicherLadisStruktur(aNummer,
                                  aStufe,
                                  aKuerzel,
                                  aKontoInland,
                                  aKontoEgAusland,
                                  aKontoSoAusland,
                                  aAutoAuswert,
                                  aIP1,
                                  aIP2,
                                  aIP3,
                                  aIP4,
                                  aIP5,
                                  aPunkt,
                                  aREC_ID);
  SpeicherStrukturEx(aNummer,
                     aIncoKontoInland,
                     aIncoKontoEgAusland,
                     aIncoKontoSoAusland,
                     aAngelegtAm,
                     aIncoID);
end;

function TStrukturData.SpeicherStrukturEx(aStrukturNr, aKontoInland, aKontoEgAusland, aKontoSoAusland: Integer; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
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
    do raise ELadisException.CreateFmt('TStrukturData.SpeicherStrukturEx'+#13#10+'%s',[E.Message]);
  end;
end;

{{
Löscht die Daten mit der Nummer = aNummer aus den Tabellen Struktur und StrukturEx
}
class procedure TStrukturData.StaticLoescheStruktur(aNummer: integer);
var
  mStrukturData: TStrukturData;
begin
  mStrukturData := TStrukturData.Create(nil);
  try
    mStrukturData.LoescheStruktur(aNummer);
  finally
    mStrukturData.Free;
  end;
end;

class function TStrukturData.StaticMakeKennung(aIP: array of byte): string;
var
  I: Integer;
begin
  result := '';

  for I := 0 to Length(aIP)-1 do
  begin
    if(aIP[i] <= 0)
    then exit;

    if(result <> '')
    then result := result + '.' +IntToStr(aIP[i])
    else result := result + IntToStr(aIP[i]);
  end;
end;

end.
