unit uExportCSV;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uExport, uExportParameter;

type
  TExportCSV = class(TExportPB)
  protected
    fCsvData: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
  end;

  TExportPbCSV = class(TExportCSV)
  protected
    function MakeFile: string; override;
  public
    type
      TSpaltenTitel = ( SampleID,
                        ReportID,
                        ReportDate,
                        ReportNo,
                        PaNo,
                        ClientOrderNo,
                        AnalysisNo,
                        AnalysisDescripton,
                        AnalysisStart,
                        AnalysisEnd,
                        ParameterNo,
                        ParameterName,
                        ParameterDescripton,
                        ParameterValue,
                        ParameterUnits,
                        Method,
                        ClientID,
                        ClientName
                        );
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; aMsgWin: THandle; const aDateiname: string = ''); override;
  end;


implementation

uses
  TypInfo, JclStrings;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TExportCSV **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TExportCSV.Create;
begin
  inherited Create;
  fCsvData := TStringList.Create();
  fFileExtension := 'csv';
end;

destructor TExportCSV.Destroy;
begin
  FreeAndNil(fCsvData);
  inherited Destroy;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TExportPbCSV *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TExportPbCSV.MakeFile: string;
const cDelimiter = ';';
var
  I: Integer;
  mExportParameterPtr: IExportParameter;
  s: string;
  //---------------
  function RemoveDelimiter(const aText: string):string;
  begin
    result := aText;
    StrReplace(result,cDelimiter,'',[rfReplaceAll]);
  end;
  //---------------
begin
  if (fExportParameterList.Count <= 0)
  then exit;

  fCsvData.Clear;
  // Kopfzeile
  s := GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.SampleID));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.PaNo));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ReportID));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ReportDate));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ClientOrderNo));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.AnalysisNo));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.AnalysisDescripton));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.AnalysisStart));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.AnalysisEnd));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ParameterNo));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ParameterName));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ParameterValue));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ParameterUnits));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.Method));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ClientID));
  s := s + cDelimiter + GetEnumName(TypeInfo(TSpaltenTitel),Ord(TSpaltenTitel.ClientName));
  fCsvData.Add(s);

  // Datenzeilen
  for I := 0 to fExportParameterList.Count - 1
  do begin
    mExportParameterPtr := TExportParameter(fExportParameterList[i]);
    s := IntToStr(mExportParameterPtr.PI);
    s := s + cDelimiter + IntToStr(mExportParameterPtr.PA);
    s := s + cDelimiter + IntToStr(mExportParameterPtr.PB);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.PbDatum);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.ClientOrder);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Analyse);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisDescripton);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisStart);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisEnd);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.ParameterNo);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.ParameterName);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Wert);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Einheit);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Methode);
    s := s + cDelimiter + RemoveDelimiter(IntToStr(mExportParameterPtr.KundeNr));
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.KundeName);
    if(fCsvData.IndexOf(s) = -1)
    then fCsvData.Add(s);
  end;//for

  fCsvData.SaveToFile(fDateiname);
end;

class procedure TExportPbCSV.StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; aMsgWin: THandle; const aDateiname: string = '');
var
  mExportPbCSV: TExportPbCSV;
begin
  mExportPbCSV := TExportPbCSV.Create();
  try
    mExportPbCSV.ExportKategorie := aExportKategorie;
    mExportPbCSV.DoExport(aExportParameterList,aDateiname);
  finally
    mExportPbCSV.Free;
  end;
end;



end.
