unit uHoneytraceManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uExportParameter, uExport;


type
  TExportHoneytrace = class(TExportPB)
  private
    fJsonData: TStringList;
  protected
    function MakeFile: string; override;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; const aDateiname: string = ''); override;
  end;

  THoneytraceManager = class(TInterfacedObject)
  end;


implementation

uses
  Sonstig,uException, JclStrings,  uConvertDatum;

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
  mSuchListe: TExportParameterList;
  mPbListe: TStringList;
  s: string;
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
  mSuchListe:= TExportParameterList.Create;
  mPbListe:= TStringList.Create;
  try
    mPbListe.Sorted := true;
    mPbListe.Duplicates := TDuplicates.dupIgnore;
    //Liste mit den PB-Nummern füllen.
    //Jede Nummer kommt nur einmal vor
    for I := 0 to fExportParameterList.Count - 1
    do mPbListe.Add(fExportParameterList[i].PbMitVersion);

    // Alle PB-Nummer der Liste abarbeiten
    for I := 0 to mPbListe.Count - 1
    do begin
      mSuchListe.Clear;
      // Suche die Einträge mit der PB-Nummr
      if fExportParameterList.FindPB(mPbListe[i],mSuchListe)
      then begin
        // Da nur ein Eintrag gebraucht wird, nur den ersten nehmen.
        mExportParameterPtr := TExportParameter(mSuchListe.First);
        // Lade JSON-Template
        fJsonData.LoadFromFile(s);
        //   TReplaceFlags = set of (rfReplaceAll, rfIgnoreCase);
        s := fJsonData.Text;
        s := StringReplace(s,'###ANALYSIS_EVALUATION###',AnalyseErgebnisOk(mExportParameterPtr.GesamtErgebnis),[rfReplaceAll]);
        s := StringReplace(s,'###DOCUMENT_HASH###',IntToStr(mExportParameterPtr.PI)+IntToStr(mExportParameterPtr.PB),[rfReplaceAll]);
        s := StringReplace(s,'###DOCUMENT_ID###',ExtractFileName(fDateiname),[rfReplaceAll]);
        s := StringReplace(s,'###LADIS_PINUMBER###',IntToStr(mExportParameterPtr.PI),[rfReplaceAll]);
        s := StringReplace(s,'###PBNUMMER###',IntToStr(mExportParameterPtr.PB),[rfReplaceAll]);
        s := StringReplace(s,'###PBDATE###',mExportParameterPtr.PbDatum,[rfReplaceAll]);
        s := StringReplace(s,'###PRODUKT###',mExportParameterPtr.Produkt,[rfReplaceAll]);
        s := StringReplace(s,'###LOTNUMBER###',mExportParameterPtr.LotNumber,[rfReplaceAll]);
        s := StringReplace(s,'###ANZAHL###',mExportParameterPtr.Anzahl,[rfReplaceAll]);
        s := StringReplace(s,'###EINHEIT###',mExportParameterPtr.Einheit,[rfReplaceAll]);
        fJsonData.Text := s;
        fJsonData.SaveToFile(fDateiname);
      end;//if
    end;//for
  finally
    mPbListe.Free;
    mSuchListe.Free;
  end;
end;



class procedure TExportHoneytrace.StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; const aDateiname: string);
var
  mExportHoneytrace: TExportHoneytrace;
begin
  mExportHoneytrace := TExportHoneytrace.Create();
  try
    mExportHoneytrace.ExportKategorie := aExportKategorie;
    mExportHoneytrace.DoExport(aExportParameterList,aDateiname);
  finally
    mExportHoneytrace.Free;
  end;
end;

end.
