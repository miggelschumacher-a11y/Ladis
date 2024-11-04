unit dKonfig;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uBarcode, uHoneytrace;

type
  TKonfigData = class(TDataModule)
      DB: TADOConnection;
      qrKonfig: TADOQuery;
      qrBarCode: TADOQuery;
      IU_Barcode: TADOStoredProc;
    procedure DBBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
      fBarCodeWhere: TStringList;
    procedure MakeBarCodeSql(aQuery: TADOQuery);
    procedure MakeKonfigSql(aQuery: TADOQuery);
    procedure MakeSql(aQuery: TADOQuery; aLadeAktuellenCEO: Boolean);
    procedure PrepBarCodePC;
    procedure PrepDruckTyp;
  public
    type
      TKlassifikation01 = (Keine, CEO);
  public
    const
      cKlassifikation01: Array[TKlassifikation01] of string[20] = ('Keine','CEO');
    function LadeCEO(aBisDatum: TDateTime = 0): string;
    function LadeBarCodeDaten(const aPcName: string; aDruckTyp: TBarcodeDruckTyp; aQuery: TADOQuery = nil): Boolean;
    function LadeKonfig(aQuery: TADOQuery = nil): Boolean;
    function LadeBarCodePC(const aPcName: string; aDruckTyp: TBarcodeDruckTyp): Boolean;
    class function StaticLadeBarCodePC(const aPcName: string; aDruckTyp: TBarcodeDruckTyp; var aBarcodeName: string; var aID: Integer): Boolean; static;
    function LadeDaten(aBisDatum: TDateTime; aKlassifikation01: TKlassifikation01; aLadeAktuellenCEO: Boolean; aQuery: TADOQuery = nil): Boolean;
    class function StaticLadeCEO(aBisDatum: TDateTime = 0): string;
    function LadeHoneytrace: THoneytraceModus;
    class function StaticLadeHoneytrace: THoneytraceModus;
    class function StaticLadeVisioOrdner: string;
    function LadeVisioOrdner: string;
    function SaveBarcode(const aBarcodeName, aPcName: string; aDruckTyp: TBarcodeDruckTyp; aID: Integer = 0): Integer;
    class function StaticSaveBarcode(const aBarcodeName, aPcName: string; aDruckTyp: TBarcodeDruckTyp; aID: Integer = 0): Integer; static;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  dDB, Calls, uException;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TKonfigData **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TKonfigData.DataModuleCreate(Sender: TObject);
begin
  fBarCodeWhere := TStringList.Create;
end;

procedure TKonfigData.DataModuleDestroy(Sender: TObject);
begin
  fBarCodeWhere.Free;
end;

procedure TKonfigData.DBBeforeConnect(Sender: TObject);
begin
  DB.ConnectionString := DataDB.MainCon.ConnectionString;
end;

function TKonfigData.LadeBarCodeDaten(const aPcName: string; aDruckTyp: TBarcodeDruckTyp; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mQuery := aQuery
  else mQuery := qrBarCode;

  MakeBarcodeSql(mQuery);
  mQuery.SQL.AddStrings(fBarCodeWhere);

  mPara := mQuery.Parameters.FindParam('PcName');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftString;
    mPara.Value := aPcName;
  end;

  mPara := mQuery.Parameters.FindParam('DruckTyp');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aDruckTyp;
  end;


 // LadisSaveToFile(mQuery.Sql.Text);
  mQuery.Open;
  result := not mQuery.IsEmpty;
end;

function TKonfigData.LadeBarCodePC(const aPcName: string; aDruckTyp: TBarcodeDruckTyp): Boolean;
var
  mPara : TParameter;
  mQuery: TADOQuery;
begin
  fBarCodeWhere.Clear;
  PrepBarCodePC;
  PrepDruckTyp;
  result := LadeBarCodeDaten(aPcName,
                             aDruckTyp
                            );
end;

function TKonfigData.LadeCEO(aBisDatum: TDateTime = 0): string;
begin
  LadeDaten(aBisDatum,
            TKlassifikation01.CEO,
            aBisDatum <= 0 // Lade aktuellen CEO
            );
  result := Trim(qrKonfig.FieldByName('BezDE').AsString);
  qrKonfig.Close;
end;

function TKonfigData.LadeDaten(aBisDatum: TDateTime; aKlassifikation01: TKlassifikation01; aLadeAktuellenCEO: Boolean; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mQuery := aQuery
  else mQuery := qrKonfig;

  MakeSql(mQuery,aLadeAktuellenCEO);

  mPara := mQuery.Parameters.FindParam('Klassifikation01');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftString;
    mPara.Size := Length(cKlassifikation01[aKlassifikation01]);
    mPara.Value := cKlassifikation01[aKlassifikation01];
  end;

  mPara := mQuery.Parameters.FindParam('BisDatum');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftDateTime;

    if aLadeAktuellenCEO
    then mPara.Value := now
    else mPara.Value := aBisDatum;
  end;

//  LadisSaveToFile(mQuery.Sql.Text);
  mQuery.Open;
  result := not mQuery.IsEmpty;
end;

function TKonfigData.LadeHoneytrace: THoneytraceModus;
begin
  if LadeKonfig()
  then result := THoneytraceModus(qrKonfig.FieldByname('Honeytrace').AsInteger)
  else result := htmNoCreate;
  qrKonfig.Close;
end;

function TKonfigData.LadeKonfig(aQuery: TADOQuery = nil): Boolean;
var
  mQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mQuery := aQuery
  else mQuery := qrKonfig;
  MakeKonfigSql(mQuery);

 // LadisSaveToFile(mQuery.Sql.Text);
  mQuery.Open;
  result := not mQuery.IsEmpty;
end;

function TKonfigData.LadeVisioOrdner: string;
begin
  LadeKonfig(qrKonfig);
  result := qrKonfig.FieldByName('VisioOrdner').AsString;
end;

procedure TKonfigData.MakeBarCodeSql(aQuery: TADOQuery);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.Add('select');
  aQuery.Sql.Add('ID');
  aQuery.Sql.Add(',DruckTyp');
  aQuery.Sql.Add(',PcName');
  aQuery.Sql.Add(',BarcodeName');
  aQuery.Sql.Add('from BarCode');
  aQuery.Sql.Add('where 1=1');
end;

procedure TKonfigData.MakeKonfigSql(aQuery: TADOQuery);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.Add('select top 1');
  aQuery.Sql.Add('ID');
  aQuery.Sql.Add(',ArchivOrdner');
  aQuery.Sql.Add(',EmailTemplateFileDE');
  aQuery.Sql.Add(',EmailTemplateFileEN');
  aQuery.Sql.Add(',ArchivOrdnerIntervall');
  aQuery.Sql.Add(',BrukerOrdner');
  aQuery.Sql.Add(',VisioOrdner');
  aQuery.Sql.Add(',Honeytrace');
  aQuery.Sql.Add('from Konfig');
  aQuery.Sql.Add('where 1=1');
end;

procedure TKonfigData.MakeSql(aQuery: TADOQuery; aLadeAktuellenCEO: Boolean);
begin
  aQuery.Sql.Clear;
  if (aLadeAktuellenCEO = true)
  then aQuery.Sql.Add('select top 1')
  else aQuery.Sql.Add('select');

  aQuery.Sql.Add('ID');
  aQuery.Sql.Add(',BezDE');
  aQuery.Sql.Add(',BezEN');
  aQuery.Sql.Add(',Klassifikation01');
  aQuery.Sql.Add(',GueltigAb');
  aQuery.Sql.Add(',Klassifikation02');
  aQuery.Sql.Add('from  Label');
  aQuery.Sql.Add('where 1=1');

  if (aLadeAktuellenCEO = true)
  then begin
//    aQuery.Sql.Add('and id = (SELECT Max(id) ID');
//    aQuery.Sql.Add('            FROM Label');
//    aQuery.Sql.Add('           where Klassifikation01 = :Klassifikation01');
//    aQuery.Sql.Add('           and GueltigAb < :BisDatum)');
    aQuery.Sql.Add('and GueltigAb = (SELECT Max(GueltigAb)');
    aQuery.Sql.Add('                   FROM Label');
    aQuery.Sql.Add('                  where Klassifikation01 = :Klassifikation01');
    aQuery.Sql.Add('                    and GueltigAb < :BisDatum');
    aQuery.Sql.Add('                )');
    aQuery.Sql.Add('order by id desc');
  end;//if
end;

procedure TKonfigData.PrepBarCodePC;
begin
  fBarCodeWhere.Add(' and PcName = :PcName');
end;

procedure TKonfigData.PrepDruckTyp;
begin
  fBarCodeWhere.Add(' and DruckTyp = :DruckTyp');
end;

function TKonfigData.SaveBarcode(const aBarcodeName, aPcName: string; aDruckTyp: TBarcodeDruckTyp; aID: Integer = 0): Integer;
begin
  try
    IU_Barcode.Parameters.Refresh;
    IU_Barcode.Parameters.ParamByName('@PcName').Value := aPcName;
    IU_Barcode.Parameters.ParamByName('@BarCodeName').Value := aBarcodeName;
    IU_Barcode.Parameters.ParamByName('@DruckTyp').Value := Integer(aDruckTyp);
    IU_Barcode.Parameters.ParamByName('@ID').Value := aID;
    IU_Barcode.ExecProc;
    result := IU_Barcode.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TKonfigData.SaveBarcode'+#13#10+E.Message);
  end;
end;

class function TKonfigData.StaticLadeBarCodePC(const aPcName: string; aDruckTyp: TBarcodeDruckTyp; var aBarcodeName: string; var aID: Integer): Boolean;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    if(mKonfigData.LadeBarCodePC(aPcName,aDruckTyp))
    then begin
      result := true;
      aID :=  mKonfigData.qrBarCode.FieldByName('ID').AsInteger;
      aBarcodeName := mKonfigData.qrBarCode.FieldByName('BarCodeName').AsString;
    end
    else begin
      result := false;
      aID :=  0;
      aBarcodeName := '';
    end;//if
  finally
    mKonfigData.Free;
  end;
end;

class function TKonfigData.StaticLadeCEO(aBisDatum: TDateTime = 0): string;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    result := mKonfigData.LadeCEO;
  finally
    mKonfigData.Free;
  end;
end;

class function TKonfigData.StaticLadeHoneytrace: THoneytraceModus;
var
  mKonfigData : TKonfigData;
begin
  try
    mKonfigData := TKonfigData.Create(nil);
    result := mKonfigData.LadeHoneytrace;
  finally
    mKonfigData.Free;
  end;
end;

class function TKonfigData.StaticLadeVisioOrdner: string;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    result := mKonfigData.LadeVisioOrdner;
  finally
    mKonfigData.Free;
  end;
end;

class function TKonfigData.StaticSaveBarcode(const aBarcodeName, aPcName: string; aDruckTyp: TBarcodeDruckTyp; aID: Integer = 0): Integer;
var
  mKonfigData : TKonfigData;
begin
  mKonfigData := TKonfigData.Create(nil);
  try
    result := mKonfigData.SaveBarcode(aBarcodeName, aPcName, aDruckTyp, aID);
  finally
    mKonfigData.Free;
  end;
end;

end.










