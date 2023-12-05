unit dVisio;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB,uPollenanalyse;

type
  TVisioDB = class(TDataModule)
    Conn: TADOConnection;
    qrVisioImport: TADOQuery;
    prcDoVisioImport: TADOStoredProc;
    prcU_VisioImport: TADOStoredProc;
    prcIU_VisioImportPolle: TADOStoredProc;
    prcDoVisioPolle: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
  private
    fPollenanalyseData: TPollenanalyseData;
  public
    function IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aStudylevel3, aName, aImagePath, aLayerDataPath: string; aStarchPrz: Double; const aPI: string; aID: integer = 0): Integer;
    function IU_VisioImportPolle(aVisioImportID: Integer; const aVisioName: string; aAnzahl: Double; aKategorie_01: Integer; aID: integer = 0): Integer;
    procedure DoPollenAuftrag(const aPI: string; aPollenauftragPiID, aAnalyseNr: Integer; const aBenutzer: string; aVisioImportID: Integer);
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException, dDB;

{$R *.dfm}


{
***************************************************************************************************************************************************************************************************************************************************** TVisioDB *****************************************************************************************************************************************************************************************************************************************************
}
procedure TVisioDB.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TVisioDB.DataModuleCreate(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
  fPollenanalyseData := TPollenanalyseData.Create(self, Conn);
  prcDoVisioImport.Parameters.Refresh;
  prcU_VisioImport.Parameters.Refresh;
  prcIU_VisioImportPolle.Parameters.Refresh;
  prcDoVisioPolle.Parameters.Refresh;
end;

procedure TVisioDB.DoPollenAuftrag(const aPI: string; aPollenauftragPiID, aAnalyseNr: Integer; const aBenutzer: string; aVisioImportID: Integer);
begin
  try
    prcDoVisioPolle.Parameters.ParamByName('@PI').Value := aPI;
    prcDoVisioPolle.Parameters.ParamByName('@VisioID').Value := aVisioImportID;
    prcDoVisioPolle.Parameters.ParamByName('@PollenauftragPiID').Value := aPollenauftragPiID;
    prcDoVisioPolle.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    TDataDB.StaticSetStringProcPara(prcDoVisioPolle.Parameters.ParamByName('@Benutzer'),aBenutzer);
    prcDoVisioPolle.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.DoPollenAuftrag'+#13#10+E.Message);
  end;
end;

function TVisioDB.IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aStudylevel3, aName, aImagePath, aLayerDataPath: string; aStarchPrz: Double; const aPI: string; aID: integer = 0): Integer;
begin
  try
    if(aStarchPrz > 100)
    then raise ELadisException.Create('Starch % darf nicht größer 100 sein!');

    prcDoVisioImport.Parameters.ParamByName('@ImportiertWann').Value := aImportiertWann;
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImportiertAus'),aImportiertAus);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel1'),aStudylevel1);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel2'),aStudylevel2);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel3'),aStudylevel3);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Name'),aName);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImagePath'),aImagePath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@LayerDataPath'),aLayerDataPath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@PI'),aPI);
    prcDoVisioImport.Parameters.ParamByName('@StarchPrz').Value := aStarchPrz;

    prcDoVisioImport.ExecProc;
    result := prcDoVisioImport.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.IU_VisioImport'+#13#10+E.Message);
  end;
end;

function TVisioDB.IU_VisioImportPolle(aVisioImportID: Integer; const aVisioName: string; aAnzahl: Double; aKategorie_01: Integer; aID: integer = 0): Integer;
begin
  try
    prcIU_VisioImportPolle.Parameters.ParamByName('@ID').Value := aID;
    prcIU_VisioImportPolle.Parameters.ParamByName('@FK_VisioImport').Value := aVisioImportID;
    TDataDB.StaticSetStringProcPara(prcIU_VisioImportPolle.Parameters.ParamByName('@VisioName'),aVisioName);
    prcIU_VisioImportPolle.Parameters.ParamByName('@Anzahl').Value := aAnzahl;
    prcIU_VisioImportPolle.Parameters.ParamByName('@Kategorie_01').Value := aKategorie_01;

    prcIU_VisioImportPolle.ExecProc;
    result := prcIU_VisioImportPolle.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.IU_VisioImportPolle'+#13#10+E.Message);
  end;
end;


end.























