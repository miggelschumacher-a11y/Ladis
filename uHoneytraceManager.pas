unit uHoneytraceManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJSON, uExport;


type
  TExportHoneytrace = class(TExportPB)
  private
    fJsonData: TStringList;
  protected
    function MakeFile: string; override;
  public
    constructor Create;
    destructor Destroy; override;
  end;

  THoneytraceManager = class(TInterfacedObject)
  end;


implementation

uses
  Sonstig,uExportParameter,uException, JclStrings,  IdHash, uConvertDatum;

{
************************************************************************************************************************************************************************************************************************************************ TExportHoneytrace *************************************************************************************************************************************************************************************************************************************************
}
constructor TExportHoneytrace.Create;
begin
  inherited Create;
  fFileExtension := 'json';
  fJsonData := TStringList.Create();
end;

destructor TExportHoneytrace.Destroy;
begin
  FreeAndNil(fJsonData);
  inherited Destroy;
end;

function TExportHoneytrace.MakeFile: string;
var
  I: Integer;
  mExportParameterPtr: IExportParameter;
  s: string;
  mIdHash32: TIdHash32;
  //--------------
  function AnalyseErgebnisOk(aErgebnis: integer):string;
  begin
    if(aErgebnis in [1,2])
    then result := 'true'
    else result := 'false';
  end;
  //--------------
  function DoPbDatum(aPbDatum: string):string;
  var
    mDatum: TDateTime;
  begin
    if not TryStrToDateTime(aPbDatum,mDatum)
    then ELadisException.Create('TExportHoneytrace.MakeFile'+#13#10+Format('PB-Datum %s ist ungültig!',[aPBDatum])+#13#10+'Bitte der IT melden!');

    result := TConvertDatum.Static_DbDateToStr(mDatum);
  end;
  //--------------
begin
  if (fExportParameterList.Count <= 0)
  then exit;

  s := IncludeTrailingPathDelimiter(NormDirVz) + 'NorevoTilkal_EventTemplate.json';
  // Template vorhanden?
  if(not FileExists(s))
  then raise ELadisException.Create('TExportHoneytrace.MakeFile'+#13#10+Format('Datei %s existiert nicht!',[s])+#13#10+'Bitte der IT melden!');

  // Datenzeilen
  //   TReplaceFlags = set of (rfReplaceAll, rfIgnoreCase);
  mIdHash32:= TIdHash32.Create;
  try
    for I := 0 to fExportParameterList.Count - 1
    do begin
      mExportParameterPtr := TExportParameter(fExportParameterList[i]);

      // Lade JSON-Template
      fJsonData.LoadFromFile(s);
      s := fJsonData.Text;
      s := StringReplace(s,'###ANALYSIS_EVALUATION###',AnalyseErgebnisOk(mExportParameterPtr.GesamtErgebnis),[rfReplaceAll]);
      s := StringReplace(s,'###DOCUMENT_HASH###',IntToStr(mIdHash32.HashValue(IntToStr(mExportParameterPtr.PI)+IntToStr(mExportParameterPtr.PB))),[rfReplaceAll]);
      s := StringReplace(s,'###DOCUMENT_ID###',ExtractFileName(fDateiname),[rfReplaceAll]);
      s := StringReplace(s,'###LADIS_PINUMBER###',IntToStr(mExportParameterPtr.PI),[rfReplaceAll]);
      s := StringReplace(s,'###PBNUMMER###',IntToStr(mExportParameterPtr.PB),[rfReplaceAll]);
      s := StringReplace(s,'###PBDATE###',mExportParameterPtr.PbDatum,[rfReplaceAll]);
      s := StringReplace(s,'###PRODUKT###',mExportParameterPtr.Produkt,[rfReplaceAll]);
      s := StringReplace(s,'###LOTNUMBER###',mExportParameterPtr.LotNumber,[rfReplaceAll]);
      s := StringReplace(s,'###ANZAHL###','',[rfReplaceAll]);
      s := StringReplace(s,'###EINHEIT###','',[rfReplaceAll]);
      fJsonData.Text := s;
      fJsonData.SaveToFile(fDateiname);
    end;//for
  finally
    mIdHash32.Free;
  end;
end;



end.
