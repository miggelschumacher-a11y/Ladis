unit uExportCSV;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uExport, uExportParameter;

type
  TExportCSV = class(TExportDatei)
  private
    fCsvData: TStringList;
  protected
    function MakeFile: string; override;
    {{
    Erstellt aus der PI den Excel-Dateinamen.
    Falls es schon eine Datei mit dem Namen gibt,
    wird der Name mit "_" und einer laufenden Nummer
    beginnend mit 1 erweitert.
    }
    function MakeFilename(const aDateiname: string): string; override;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; const aDateiname: string); override;
  end;


implementation

uses
  TypInfo, JclStrings;

{
**************************************************************************************************************************************************************************************************************************************************** TExportCSV ****************************************************************************************************************************************************************************************************************************************************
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

function TExportCSV.MakeFile: string;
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
  fCsvData.Add(s);

  for I := 0 to fExportParameterList.Count - 1
  do begin
    mExportParameterPtr := fExportParameterList[i];
    s := mExportParameterPtr.PI;
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.PA);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.PB);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.PbDatum);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.ClientOrder);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisNo);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisDescripton);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisStart);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.AnalysisEnd);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.ParameterNo);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.ParameterName);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Wert);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Einheit);
    s := s + cDelimiter + RemoveDelimiter(mExportParameterPtr.Methode);

    if(fCsvData.IndexOf(s) = -1)
    then fCsvData.Add(s);
  end;//for

  fCsvData.SaveToFile(fDateiname);
end;

{{
Erstellt aus der PI den Excel-Dateinamen.
Falls es schon eine Datei mit dem Namen gibt,
wird der Name mit "_" und einer laufenden Nummer
beginnend mit 1 erweitert.
}
function TExportCSV.MakeFilename(const aDateiname: string): string;
var
  mExt: string;
  mFilename: string;
begin
  Result := inherited MakeFilename(aDateiname);
  mFilename := ExtractFileName(result);
  mExt := ExtractFileExt(result);
  StrReplace(mExt,'.','',[rfReplaceAll]);

  if(not SameText(mExt, FileExtension))
  then Result := mFilename + '.' + FileExtension;
end;

class procedure TExportCSV.StaticDoExport(aExportParameterList: TExportParameterList; const aDateiname: string);
var
  mExportCSV: TExportCSV;
begin
  mExportCSV := TExportCSV.Create();
  try
    mExportCSV.DoExport(aExportParameterList,aDateiname);
  finally
    mExportCSV.Free;
  end;
end;



end.
