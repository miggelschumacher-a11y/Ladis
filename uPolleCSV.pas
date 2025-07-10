unit uPolleCSV;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uExportCSV,
  uExportParameter,uPollenAnalyse;

type
  TPolleCSV = class(TExportCSV)
  private
    fPollenanalyseData: TPollenanalyseData;
  protected
    function MakeFile: string; override;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; const aDateiname: string = '');
  end;


implementation

uses TypInfo,JclStrings, dDB, dSyncDB, Typen, IOUtils, uPruefsatz;

{
**************************************************************************************************************************************************************************************************************************************************** TPolleCSV *****************************************************************************************************************************************************************************************************************************************************
}
constructor TPolleCSV.Create;
begin
  inherited Create;
  fPollenanalyseData := TPollenanalyseData.Create(nil, //Owner
                                                  );
//  fPollenanalyseData := TPollenanalyseData.Create(nil, //Owner
//                                                  DataDB.MainCon);
end;

destructor TPolleCSV.Destroy;
begin
  FreeAndNil(fPollenanalyseData);
  inherited Destroy;
end;

function TPolleCSV.MakeFile: string;
const cDelimiter = ';';
var
  I,j: Integer;
  mExportParameterPtr: IExportParameter;
  s, mPBmitVersion: string;
  mPI_List: TStringList;
  mPI: int64;
  mVersion: TVersion;
  mOk: Boolean;
  //---------------
  function RemoveDelimiter(const aText: string):string;
  begin
    result := Trim(aText);
    StrReplace(result,cDelimiter,'',[rfReplaceAll]);
  end;
  //---------------
begin
  if (fExportParameterList.Count <= 0)
  then exit;

  fCsvData.Clear;
  mOk := false;
  mPI_List:= TStringList.Create;
  mVersion:= TVersion.Create;
  try
    mPI_List.Sorted := true;
    mPI_List.Duplicates := TDuplicates.dupIgnore;

    // Jede PI einmal in Liste eintragen
    for I := 0 to fExportParameterList.Count - 1
    do mPI_List.Add(IntToStr(fExportParameterList[i].PI));

    for j := 0 to mPI_List.Count - 1
    do begin
      TryStrToInt64(mPI_List[j], mPI);
      fPollenanalyseData.LadePolleCSV(mPI);
      mOk := mOk or not fPollenanalyseData.qrPolleCSV.IsEmpty;
      // Datenzeilen
      fPollenanalyseData.qrPolleCSV.First;
      while not fPollenanalyseData.qrPolleCSV.Eof
      do begin
        try
          mVersion.PbVersionInt := fPollenanalyseData.qrPolleCSV.FieldByName('PbKorrNr').AsInteger;
          mPBmitVersion := Trim(fPollenanalyseData.qrPolleCSV.FieldByName('PbNr').AsString) + mVersion.PbVersion;

          s := Trim(fPollenanalyseData.qrPolleCSV.FieldByName('PI').AsString);
          s := s + cDelimiter + RemoveDelimiter(mPBmitVersion);
          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('AnalyseNr').AsString);
          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('Oberbegriff').AsString);
          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('Familie').AsString);

          if(TSprache(fPollenanalyseData.qrPolleCSV.FieldByName('Sprache').AsInteger) = TSprache.Deutsch)
          then begin
            s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('GenusSpeciesDE').AsString);
            s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('PollenartDE').AsString);
          end else
          begin
            s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('GenusSpeciesEN').AsString);
            s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('PollenartEN').AsString);
          end;//if

          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('Nectar').AsString);
          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('Anzahl').AsString);
          s := s + cDelimiter + RemoveDelimiter(FormatFloat('##0.00',fPollenanalyseData.qrPolleCSV.FieldByName('Prozent').AsFloat));
          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('KundenNummer').AsString);
          s := s + cDelimiter + RemoveDelimiter(fPollenanalyseData.qrPolleCSV.FieldByName('Firma').AsString);

          if(fCsvData.IndexOf(s) = -1)
          then fCsvData.Add(s);
        finally
          fPollenanalyseData.qrPolleCSV.Next;
        end;
      end;//while
    end;//for

    if mOk
    then begin
      // Kopfzeile
      s := 'PI';
      s := s + cDelimiter + 'Report #';
      s := s + cDelimiter + 'Analysis #';
      s := s + cDelimiter + 'Analysis name';
      s := s + cDelimiter + 'Family';
      s := s + cDelimiter + 'GenusSpecies';
      s := s + cDelimiter + 'Pollen name';
      s := s + cDelimiter + 'Nectar';
      s := s + cDelimiter + 'Count';
      s := s + cDelimiter + '%';
      s := s + cDelimiter + 'Client #';
      s := s + cDelimiter + 'Client name';
      fCsvData.Insert(0,s);

      s := ExtractFilePath(fDateiname);
      fDateiname := TPath.GetFileNameWithoutExtension(fDateiname);
      fDateiname := fDateiname + '-Pollen.' + FileExtension;
      fCsvData.SaveToFile(s + fDateiname);
    end;

    fPollenanalyseData.qrPolleCSV.Close
  finally
    mVersion.Free;
    mPI_List.Free;
  end;
end;

class procedure TPolleCSV.StaticDoExport(aExportParameterList: TExportParameterList; const aDateiname: string = '');
var
  mPolleCSV: TPolleCSV;
begin
  mPolleCSV:= TPolleCSV.Create();
  try
    mPolleCSV.DoExport(aExportParameterList,aDateiname);
  finally
    mPolleCSV.Free;
  end;
end;



end.
