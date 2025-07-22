unit dPDF;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, Calls;

type
  TPDF_Data = class(TDataModule)
    Conn: TADOConnection;
    qrPDF: TADOQuery;
    prcIU_PDF: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    procedure PrepPDF_NameWehreSql;
    function LadeDaten(aID: Integer; const aSuchName: string): Boolean;
    function MakeSql: string;
  public
    function LadePerSuchname(const aSuchName: string): Boolean;
    function IU_PDF(const aPDF_Name: string; aPDF_Data: TStream; aID: Integer = 0): Integer;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses dDB, uException, JclStrings;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPDF_Data ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPDF_Data.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TPDF_Data.DataModuleCreate(Sender: TObject);
begin
  fWhereSql := TStringList.Create;
end;

procedure TPDF_Data.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TPDF_Data.IU_PDF(const aPDF_Name: string; aPDF_Data: TStream; aID: Integer = 0): Integer;
begin
  try
    prcIU_PDF.Parameters.Refresh;
    prcIU_PDF.Parameters.ParamByName('@ID').Value := aID;
    prcIU_PDF.Parameters.ParamByName('@Data').LoadFromStream(aPDF_Data, ftBlob);
    prcIU_PDF.Parameters.ParamByName('@Name').Value := aPDF_Name;
    prcIU_PDF.ExecProc;
    result :=  prcIU_PDF.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TPDF_Data.IU_PDF'+#13#10+E.Message);
  end;

end;

function TPDF_Data.LadeDaten(aID: Integer; const aSuchName: string): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    qrPDF.Close;
    qrPDF.Sql.Clear;
    qrPDF.Sql.Text := MakeSql();
    qrPDF.Sql.AddStrings(fWhereSql);
    qrPDF.Prepared := true;

    mPara := qrPDF.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrPDF.Parameters.FindParam('SuchName');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.Size := 30;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := JclStrings.StrLeft(aSuchName,mPara.Size);
    end;

 //   LadisSaveToFile(qrPDF.SQL);
    qrPDF.Open;
    result := not qrPDF.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TPDF_Data.LadeDaten'+#13#10+'%s',[E.Message]);
  end;
end;

function TPDF_Data.LadePerSuchname(const aSuchName: string): Boolean;
begin
  fWhereSql.clear;
  PrepPDF_NameWehreSql;
  result := LadeDaten(0, // ID
                      aSuchname);
end;

function TPDF_Data.MakeSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' ID');
    mSql.Add(',Data');
    mSql.Add(',Name');
    mSql.Add(',SuchName');
    mSql.Add('FROM PDF_V');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TPDF_Data.PrepPDF_NameWehreSql;
begin
  fWhereSql.Add(' and SuchName = :SuchName');
end;


end.







