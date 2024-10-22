unit uHoneytraceManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse,uExportParameter, uExport;


type
  TExportHoneytrace = class(TExportPB)
  private
    fJsonData: TStringList;
  protected
    function MakeFile: string; override;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; aMsgWin: THandle; const aDateiname: string = ''); override;
  end;

  THoneytraceManager = class(TInterfacedObject)
  public
    class procedure StaticDoHoneytraceExport(aHoneytraceExportParameterList: TExportParameterList; aPI: Int64; aUlfd: Integer; aKundePI: TStringList; aProbenAnalysenListe: TProbenAnalysenListe; aMsgWin: THandle); static;
    class procedure StaticHoneytraceJsonAusOrdner(aKundeNr: Integer; aPI: int64; const aPB_Nr: string; out aJson: string; const aOrdner: string = ''); static;
    class procedure StaticHoneytraceModusToStringlist(aList, aValues: TStrings); static;
    procedure SendToTilkal;
  end;


implementation

uses
  Sonstig,uException, JclStrings,  uConvertDatum, Typen, uPB_XML, dProbe, uHoneytrace;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TExportHoneytrace ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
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
  mHoneytraceMessage: THoneytraceMessage;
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
//        s := StringReplace(s,'###DOCUMENT_ID###',ExtractFileName(fDateiname),[rfReplaceAll]);
        s := StringReplace(s,'###LADIS_PINUMBER###',IntToStr(mExportParameterPtr.PI),[rfReplaceAll]);
        s := StringReplace(s,'###PBNUMMER###',IntToStr(mExportParameterPtr.PB),[rfReplaceAll]);
        s := StringReplace(s,'###PBDATE###',mExportParameterPtr.PbDatum,[rfReplaceAll]);
        s := StringReplace(s,'###PRODUKT###',mExportParameterPtr.Produkt,[rfReplaceAll]);
        s := StringReplace(s,'###LOTNUMBER###',mExportParameterPtr.LotNumber,[rfReplaceAll]);
        s := StringReplace(s,'###ANZAHL###',mExportParameterPtr.Anzahl,[rfReplaceAll]);
        s := StringReplace(s,'###EINHEIT###',mExportParameterPtr.Einheit,[rfReplaceAll]);
        fJsonData.Text := s;
        fJsonData.SaveToFile(fDateiname);

        if(MsgWin > 0)
        then begin
          // Freigabe erfolgt in Probe2 (MsgWin)
          mHoneytraceMessage:= THoneytraceMessage.CreateSimple;
          mHoneytraceMessage.PI := mExportParameterPtr.PI;
          mHoneytraceMessage.Ulfd := mExportParameterPtr.ULfd;
          mHoneytraceMessage.KundeNr := mExportParameterPtr.KundeNr;
          mHoneytraceMessage.JsonData := fJsonData.Text;
          mHoneytraceMessage.JsonDateiname := fDateiname;
          PostMessage(MsgWin,
                      cSammelHoneytrace,
                      Integer(mHoneytraceMessage),
                      0);
        end;//if
      end;//if
    end;//for
  finally
    mPbListe.Free;
    mSuchListe.Free;
  end;
end;

class procedure TExportHoneytrace.StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; aMsgWin: THandle; const aDateiname: string = '');
var
  mExportHoneytrace: TExportHoneytrace;
begin
  mExportHoneytrace := TExportHoneytrace.Create();
  try
    mExportHoneytrace.MsgWin := aMsgWin;
    mExportHoneytrace.ExportKategorie := aExportKategorie;
    mExportHoneytrace.DoExport(aExportParameterList,aDateiname);
  finally
    mExportHoneytrace.Free;
  end;
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** THoneytraceManager **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure THoneytraceManager.SendToTilkal;
begin
   //ProbeData.LadeHoneytraceForTilkal;

//   ProbeData.qrHoneytrace.First;
//   while not ProbeData.qrHoneytrace.Eof
//   do begin
//     TilkatData.SendPDF;
//     ProbeData.qrHoneytrace.Next;
//   end;//while
end;

class procedure THoneytraceManager.StaticDoHoneytraceExport(aHoneytraceExportParameterList: TExportParameterList; aPI: Int64; aUlfd: Integer; aKundePI: TStringList; aProbenAnalysenListe: TProbenAnalysenListe; aMsgWin: THandle);
 var
    i: Integer;
    mSuchListe: TProbenAnalysenListe;
begin
  mSuchListe:= TProbenAnalysenListe.Create;
  try
    aProbenAnalysenListe.SortPI_Ulfd;

    if not aProbenAnalysenListe.FindAnalysePI_Ulfd(aPI,aULfd,mSuchListe)
    then exit;

    if (TExportKategorie(mSuchListe.First.Honeytrace) in [TExportKategorie.EineDateiProPB,TExportKategorie.AllePBinEineDatei])
    and (aHoneytraceExportParameterList.Count > 0) then
    begin
      if (TExportKategorie(mSuchListe.First.Honeytrace) = TExportKategorie.EineDateiProPB)
      then TExportHoneytrace.StaticDoExport(aHoneytraceExportParameterList,
                                            TExportKategorie.EineDateiProPB,
                                            aMsgWin)
      else begin
        for i := 0 to Screen.FormCount - 1
        do begin
          // Es muss gewartet werden, bis die Nachricht verarbeitet worden ist.
          // Daher SendMessage verwenden!
          // MS 05.06.2024
          // Das Ziel von SendMessage ist "probe2.pas", denn dort läuft die Schleife,
          // die die Routine, in der wir uns hier befinden, aufruft.
          // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.

          // MS: 18.10.2024
          // Wird momentan nicht verwendet
//          SendMessage(Screen.Forms[i].Handle,
//                      cHoneytraceExport,
//                      Integer(aHoneytraceExportParameterList),
//                      Integer(aKundePI));
        end;
      end; // if
    end; // if
  finally
    mSuchListe.Free;
  end;
end;

class procedure THoneytraceManager.StaticHoneytraceJsonAusOrdner(aKundeNr: Integer; aPI: int64; const aPB_Nr: string; out aJson: string; const aOrdner: string = '');
var
  s, mHoneytraceVerzeichnis: string;
  mJsonData: TStringlist;
begin
  aJson := '';
  mHoneytraceVerzeichnis := IncludeTrailingPathDelimiter(TPI_XML_Data.StaticKundeXmlOrdner(aKundeNr)) + 'Honeytrace\';

  if not DirectoryExists(mHoneytraceVerzeichnis)
  then raise ELadisException.CreateFmt('Fehler in THoneytraceManager.StaticHoneytraceJsonAusOrdner'+#13#10+'"%s" existiert nicht!',[mHoneytraceVerzeichnis]);

  s := TProbenAnalyse.StaticMakeFilenamePB(aKundeNr,
                                           aPI,
                                           aPB_Nr,
                                           'json');

  s := mHoneytraceVerzeichnis + s;
  if(not FileExists(s))
  then raise ELadisException.CreateFmt('Fehler in THoneytraceManager.StaticHoneytraceJsonAusOrdner'+#13#10+'"%s" existiert nicht!',[s]);

  try
    mJsonData:= TStringlist.Create;
    try
      mJsonData.LoadFromfile(s);
      aJson := mJsonData.Text;
    finally
      mJsonData.Free;
    end;
  except
    on E:Exception
    do raise ELadisException.Create('Fehler in THoneytraceManager.StaticHoneytraceJsonAusOrdner'+#13#10+E.Message);
  end;
end;

class procedure THoneytraceManager.StaticHoneytraceModusToStringlist(aList, aValues: TStrings);
var
  I: THoneytraceModus;
begin
  aList.Clear;
  aValues.Clear;

  for I := Low(THoneytraceModus) to High(THoneytraceModus)
  do begin
    aList.Add(cHoneytraceModus[i]);
    aValues.Add(IntToStr(Integer(i)));
  end;//for
end;



end.
