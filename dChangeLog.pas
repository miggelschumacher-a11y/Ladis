unit dChangeLog;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, Datasnap.DBClient;

type
  TChangeLogKategorie01 = (chkKunde);
  TChangeLogStruktur = (lstLadis, lstDB);

  TChangeLogData = class(TDataModule)
    Conn: TADOConnection;
    qrLog: TADOQuery;
    prcIU_Log: TADOStoredProc;
    cdsCmp: TClientDataSet;
    procedure ConnBeforeConnect(Sender: TObject);
  public
    function IU_Hist(aAngelegtAm: TDateTime; aKategorie01: TChangeLogKategorie01; aKategorie02: Variant; const aInfo, aGeaendertVon: string; const aOldValue, aNewValue: Variant; const aFeld: string; aStrukturTyp: TChangeLogStruktur; aID: Integer = 0): Integer;
    procedure InitCmpData(aOrgDataset: TDataset);
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  uException, Funktion;


{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TChangeLogData ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TChangeLogData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TChangeLogData.InitCmpData(aOrgDataset: TDataset);
var
  I,j: Integer;
begin
  for I := 0 to aOrgDataset.FieldDefList.Count - 1
  do begin
    cdsCmp.FieldDefs.Add(aOrgDataset.FieldDefList.FieldDefs[i].Name,
                          aOrgDataset.FieldDefList.FieldDefs[i].DataType,
                          aOrgDataset.FieldDefList.FieldDefs[i].Size,
                          false);
  end;//for
  cdsCmp.CreateDataSet;
  aOrgDataset.First;
  while not aOrgDataset.eof
  do begin
    cdsCmp.Insert;
    for j := 0 to aOrgDataset.FieldCount- 1
    do cdsCmp[aOrgDataset.Fields[j].FieldName] := aOrgDataset.Fields[j].Value;
    cdsCmp.Post;
    aOrgDataset.Next;
  end;//while
end;

function TChangeLogData.IU_Hist(aAngelegtAm: TDateTime; aKategorie01: TChangeLogKategorie01; aKategorie02: Variant; const aInfo, aGeaendertVon: string; const aOldValue, aNewValue: Variant; const aFeld: string; aStrukturTyp: TChangeLogStruktur; aID: Integer = 0): Integer;
begin
  try
    prcIU_Log.Parameters.Refresh;
    prcIU_Log.Parameters.ParamByName('@GeaendertAm').Value := aAngelegtAm;
    prcIU_Log.Parameters.ParamByName('@Kategorie_01').Value := Integer(aKategorie01);
    prcIU_Log.Parameters.ParamByName('@Kategorie_02').Value := aKategorie02;
    prcIU_Log.Parameters.ParamByName('@Info').Value := aInfo;
    prcIU_Log.Parameters.ParamByName('@GeaendertVon').Value := aGeaendertVon;
    prcIU_Log.Parameters.ParamByName('@OldValue').Value := aOldValue;
    prcIU_Log.Parameters.ParamByName('@NewValue').Value := aNewValue;
    prcIU_Log.Parameters.ParamByName('@Feld').Value := aFeld;
    prcIU_Log.Parameters.ParamByName('@StrukturTyp').Value := Integer(aStrukturTyp);
    prcIU_Log.Parameters.ParamByName('@ID').Value := aID;
    prcIU_Log.ExecProc;
    result := prcIU_Log.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TChangeLogData.IU_Hist'+#13#10+E.Message);
  end;
end;


end.













