unit uVisioManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, dVisio,CsvReader,
  dAnalyse, uProtokoll, IniFiles;

type
  TVisioManager = class(TObject)
  private
    type
      TFeldKategorie = (Normal,
                          Pseudo,
                          AndereWerte,
                          Staerke,
                          AnzahlAllePollen,
                          AnzahlNektarlose,
                          Unbekannt
                          );
  private
    fVisioDB: TVisioDB;
    fVisioOrdner: string;
    fFehlerListe: TStringList;
    fVisioDateiDaten: TCsvReader;
    fProt: TProtokoll;
    fVisoIni: TIniFile;
    fAnalyseDaten: TAnalyseDaten;
    function FeldZulassen(const aFeldName: string; var aKategorie_01: TFeldKategorie): Boolean;
    function FindFeldname(const aFeldName, aSection: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure ImportVisio;
    class procedure StaticImportVisio; static;
  end;


implementation


uses dKonfig, Sonstig, JclFileUtils, uException, JclStrings, uProbe, uPollenanalyse,
      uDatei, uEmail, Math, uAnalyse, Typen, uAnalyseDB, dDB,dPerformanceInfo;
{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TVisioManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TVisioManager.Create;
var
  s: string;
begin
  inherited Create;
  fAnalyseDaten := TAnalyseDaten.StaticCreateAnalyseDaten(nil, DataDB.MainCon );
  fVisioDB := TVisioDB.Create(Application);
  fFehlerListe := TStringList.Create();
  fVisioDateiDaten := TCsvReader.Create(nil);
  fVisioOrdner := TKonfigData.StaticLadeVisioOrdner;

  // Prüfen ob, der Visio-Ordner exisitiert
  if not DirectoryExists(fVisioOrdner)
  then begin
    // Visio-Ordner exisitiert NICHT
    if (Trim(fVisioOrdner) = '')
    then TEmail.StaticSendeEmailSMTP(ClassName +#13#10+'Visio-Ordner ist nicht gesetzt',
                                     'Visio-Import',
                                     TEmail.TEmailTyp.VisioImport)
    else TEmail.StaticSendeEmailSMTP(Format(ClassName +#13#10+ 'Visio-Ordner (%s) für Importdaten nicht gefunden',[fVisioOrdner]),
                                     'Visio-Import',
                                     TEmail.TEmailTyp.VisioImport);
    exit;
  end;//if

  fVisioOrdner := IncludeTrailingPathDelimiter(fVisioOrdner);
  ForceDirectories(fVisioOrdner + 'Fehler\');
  s := fVisioOrdner + 'Protokoll\';
  ForceDirectories(s);

  fProt := TProtokoll.Create( s
                             ,'Visio-Import'
                             ,'.prot' // Prot-Datei-Extension
                             ,30 // TageZurueck
                             , 100000 // MaxProtZeilen
                             ,uqfTag
                             ,'Import - Start' // HeaderSuffix
                             ,'Import - Ende' // FooterSuffix
                             ,TEmail.TEmailTyp.VisioImport
                             ,'Fehler --- Visio-Import' );

  fVisoIni := TIniFile.Create(IncludeTrailingPathDelimiter(NormDirVz) + 'Visio.ini');
end;

destructor TVisioManager.Destroy;
begin
  FreeAndNil(fAnalyseDaten);
  FreeAndNil(fVisoIni);
  FreeAndNil(fProt);
  FreeAndNil(fVisioDateiDaten);
  FreeAndNil(fFehlerListe);
  inherited Destroy;
end;

function TVisioManager.FeldZulassen(const aFeldName: string; var aKategorie_01: TFeldKategorie): Boolean;
begin
  aKategorie_01 := TFeldKategorie.Normal;
  result := true;
  if not FindFeldname(aFeldName,'Relevante-Felder')
  then begin
    // Das Feld ist nicht der Liste der relevanten Felder
    if not FindFeldname(aFeldName,'Nicht-Relevante-Felder')
    // Das Feld ist auch nicht in der Liste der unrelevanten Felder
    // Das bedeutet, das Feld ist unbekannt und wahrscheinlich neu in die Importdatei aufgenommen worden.
    then aKategorie_01 := TFeldKategorie.Unbekannt;

    result := false;
    exit;
  end;//if

  if FindFeldname(aFeldName,'Struktur')
    // Wenn es ein Struktur-Feld ist, wird das Feld nicht zugelassen
    // und die Kategorie kann TPollenKategorie.Normal bleiben, da sie jetzt keine weitere Rolle spielt
  then result := false
  else if FindFeldname(aFeldName,'Andere-Werte')
    // Wenn es ein AndereWerte-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.AndereWerte gesetzt.
  then aKategorie_01 := TFeldKategorie.AndereWerte
  else if FindFeldname(aFeldName,'Staerke')
    // Wenn es ein Staerke-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.Staerke gesetzt.
  then aKategorie_01 := TFeldKategorie.Staerke
  else if FindFeldname(aFeldName,'Anzahl-Alle-Pollen')
    // Wenn es ein Anzahl-Alle-Pollen-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.AnzahlAllePollen gesetzt.
  then aKategorie_01 := TFeldKategorie.AnzahlAllePollen
  else if FindFeldname(aFeldName,'Anzahl-Nektarlose')
    // Wenn es ein Anzahl-Nektarlose-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.AnzahlNektarlose gesetzt.
  then aKategorie_01 := TFeldKategorie.AnzahlNektarlose;
end;

function TVisioManager.FindFeldname(const aFeldName, aSection: string): Boolean;
var
  mFeldListe: TStringList;
  i : integer;
begin
  result := False;
  mFeldListe:= TStringList.Create;
  try
    fVisoIni.ReadSection(aSection,mFeldListe);
    for I := 0 to mFeldListe.Count - 1
    do begin
      // 05.12.2023
      // Prüfen, ob es reicht, wenn der Feldname aus der Liste nur teilweise in dem zu prüfenden Text (aFeldname) vorhanden ist.
      // Momentan ist das z.B. bei Feldnamen, die mit „Count of“ beginnen so.
      // Deshalb gibt es einen Eintrag „Count of=1“ in der Visio.ini.
      // Die „1“ bestimmt die Teil-Suche.

      // Prüfe, ob aFeldName überhaupt im aktuellen Feld vorkommt.
      if (Pos(UpperCase(mFeldListe[i]), UpperCase(aFeldName)) > 0)
      then begin
        // aFeldName kommt im aktuellen Feld vor.

        // Prüfe, ob der Feldname in mHelpSectionList[i] mit aFeldName vollständig übereinstimmt.
        if (SameText(mFeldListe[i],aFeldName))
        // oder, ob es reicht, wenn der Feldname in mHelpSectionList[i] nur zum Teil in aFeldName enthalten ist.
        or ((fVisoIni.ReadInteger(aSection,mFeldListe[i],0) = 1))
        then begin
          result := true;
          exit;
        end;//if
      end;//if
    end;//for
  finally
    mFeldListe.Free;
  end;
end;

procedure TVisioManager.ImportVisio;
var
  mSearchRec :TSearchRec;
  s,mPiStr, mPiZeileStr,mNurDateiname : string;
  mDateiHandle : THandle;
  mVisioZeile: TStringList;
  mTmp: TStringList;
  mPI: Int64;
  mKategorie: TFeldKategorie;
  mDateiZaehler,
  mID,mAnalyseNr,mPiZeile: Integer;
  mAnzahl: Double;
  mPollenauftragPiID,j: Integer;
  mProbe: TProbe;
  mPollenanalyseData:TPollenanalyseData;
  mPerformanceInfoData: TPerformanceInfoData;
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
  mZaehlung: Boolean;
  mAnalyseName: string;
  mUnbekannteFelder: TStringList;
  //  --------
  function LocalStrToInt(const aValue:string):integer;
  begin
    TryStrToInt(aValue,result);
  end;
  //  --------
  procedure DoFehler(const aDateiname,aText:string);
  var
    mTextLines: TStringlist;
  begin
    if(mDateiZaehler > 0)
    then fProt.AddProtokollEintrag('');

    fProt.AddFehlerEintrag(Format('Fehler beim Import von %s!',[aDateiname]));
    mTextLines:= TStringlist.Create;
    try
      mTextLines.Text := aText;
      fProt.AddFehlerEintraege(mTextLines);
    finally
      mTextLines.Free;
    end;

    FileMove(fVisioOrdner + mSearchRec.Name,
             fVisioOrdner + 'Fehler\' + aDateiname,
             true// Datei wird überschrieben
             );
  end;
  //  --------
begin
  mDateiZaehler := 0;
  fProt.ProtokollStart();
  mVisioZeile := TStringList.Create();
  mTmp:= TStringList.Create;
  mProbe:= TProbe.Create;
  FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  mPollenanalyseData:=TPollenanalyseData.Create(nil, fVisioDB.Conn);
  mPerformanceInfoData:= TPerformanceInfoData.Create(fVisioDB.Conn);
  mUnbekannteFelder:= TStringList.Create;
  try
    // Prüfen ob, der Visio-Ordner exisitiert
    if not DirectoryExists(fVisioOrdner)
    then begin
      // Visio-Ordner exisitiert NICHT
      if (Trim(fVisioOrdner) = '')
      then s := ClassName +#13#10+'Visio-Ordner ist nicht gesetzt'
      else s := Format(ClassName +#13#10+ 'Visio-Ordner (%s) für Importdaten nicht gefunden',[fVisioOrdner]);

      fProt.AddProtokollEintrag(s);
      fProt.AddFehlerEintrag(s);
      exit;
    end;//if

    fVisioDB.Conn.Connected := true;

    FillChar(mSearchRec,SizeOf(mSearchRec),0);
    mDateiHandle := FindFirst(fVisioOrdner + '*.tsv',faAnyFile, mSearchRec);
    while (mDateiHandle = 0)
    do begin
      try
        try
          if (mSearchRec.Attr = faDirectory)
          then continue;

          mAnalyseName := '';
          mAnalyseNr := 0;
          // Datei aus Visio-Ordner gefunden
          fVisioDateiDaten.CommaSeparator := #9;
          fVisioDateiDaten.QuoteDelimiter := ' ';
          fVisioDateiDaten.LoadFromFilename(fVisioOrdner + mSearchRec.Name);
          s := PathExtractFileNameNoExt(mSearchRec.Name);
          mPiStr := StrLeft(s, 10);

          // Identifikation der PI
          if not TryStrToInt64(mPiStr,mPI)
          then raise ELadisException.CreateFmt('Ungültige PI! -> %s',[mPiStr]);

          mPiZeileStr := StrMid(s,11, 2);
          // Identifikation der Analyse
          if not TryStrToInt(mPiZeileStr,mPiZeile)
          then raise ELadisException.CreateFmt('Ungültige Analyse-Zeile! -> %s',[mPiZeileStr]);

          // AnalyseNr in Auftragszeile prüfen
          if not Math.InRange(mPiZeile,1,30)
          then raise ELadisException.CreateFmt('Analyse-Zeile muss zwischen 1 und 30 liegen!  -> %d',[mPiZeile]);

          // Zunächst versuchen die Analysen-Nr in der PerformanceInfo-Tabelle suchen
          if mPerformanceInfoData.LadeperPI_UlfdNr(mPI,mPiZeile)
          // falls das geklappt hat, den Ananlysen-Name in der Analysen-Tabelle suchen
          and fAnalyseDaten.LadeAnalyseNr(mPerformanceInfoData.qrInfoSatz.FieldByName('AnalyseNr').AsInteger)
          then begin
            // Falls das auch geklappt hat, die Werte zuweisen
            mAnalyseNr := mPerformanceInfoData.qrInfoSatz.FieldByName('AnalyseNr').AsInteger;
            mAnalyseName := fAnalyseDaten.qrAnalyse.FieldByName('Oberbegriff').AsString;
          end;//if

          // Falls in der DB nichts gefunden werden konnte, die Analysen-Nr und den Analysen-Namen in den Ladis-Dateien suchen
          if((mAnalyseNr = 0)
          or(Trim(mAnalyseName) = ''))
          then begin
            // Probe per PI laden
            if not mProbe.LoadProbe(mPiStr)
            then raise ELadisException.CreateFmt('Konnte Probe mit PI %s nicht finden!',[mPiStr]);

            mAnalyseNr :=  mProbe.ProbePruefauftraege[mPiZeile].Art;

            // AnalyseName suchen.
            // Er wird nur in das Protokoll geschrieben.
            // Falls er nicht gefunden werden konnte, steht er eben nicht im Protokollist.
            // Das ist auch ok.
            if mAnalyse.LoadAnalyse(mProbe.ProbePruefauftraege[mPiZeile].Art, false) // false => Die ganze Analysen-Nr wird zum Laden verwendet
            then mAnalyseName := Strip(mAnalyse.LadisAnalyse.Oberbegriff)
            else mAnalyseName := '"Analysen-Name konnte nicht gefunden werden!"';
          end;//if

          if(fVisioDateiDaten.Linescount > 1)
          then begin
            fVisioDB.Conn.BeginTrans;
            try
              // Nur die erste Zeile berücksichtigen
              mID := fVisioDB.IU_VisioImport( now,
                                              mSearchRec.Name,
                                              fVisioDateiDaten.GetValue('Study level 1',1),
                                              fVisioDateiDaten.GetValue('Study level 2',1),
                                              fVisioDateiDaten.GetValue('Study level 3',1),
                                              fVisioDateiDaten.GetValue('Name',1),
                                              fVisioDateiDaten.GetValue('Image',1),
                                              fVisioDateiDaten.GetValue('LayerData',1),
                                              Valr(fVisioDateiDaten.GetValue('starch %',1)),
                                              mPiStr
                                              );

              mUnbekannteFelder.Clear;
              // Alle Felder/Spalten der Import-Datei prüfen
              for j := 0 to fVisioDateiDaten.Fieldnames.Count - 1
              do begin
                s := Trim(fVisioDateiDaten.GetValue(fVisioDateiDaten.Fieldnames[j],1));
                mAnzahl := 0;
                TryStrToFloat(s, mAnzahl);

                if(mAnzahl > 0)
                and FeldZulassen(fVisioDateiDaten.Fieldnames[j], mKategorie)
                then fVisioDB.IU_VisioImportPolle(mID,
                                                  fVisioDateiDaten.Fieldnames[j],
                                                  mAnzahl,
                                                  Integer(mKategorie));

                if(mKategorie = TFeldKategorie.Unbekannt)
                then mUnbekannteFelder.Add(Format('Unbekanntes Feld "%s"',[fVisioDateiDaten.Fieldnames[j]]));
              end;//for

              if(mUnbekannteFelder.Count > 0)
              then raise ELadisException.Create(mUnbekannteFelder.Text);

              mPollenauftragPiID := mPollenanalyseData.LadePerPIundAnalyse( mPiStr, mAnalyseNr);

              fVisioDB.DoPollenAuftrag( mPiStr
                                       ,mPollenauftragPiID
                                       ,mAnalyseNr
                                       ,'Server' //aBenutzer
                                       ,mID // VisioID
                                       );

              fVisioDB.Conn.CommitTrans;
              // Visio-Import-Datei löschen
              FileDelete(fVisioOrdner + mSearchRec.Name);

              if(mDateiZaehler > 0)
              then fProt.AddProtokollEintrag('');

              fProt.AddProtokollEintrag(Format('PI%s',[mPiStr]));
              // Laut Herrn Klingenberg immer zählen
//              if(mZaehlung)
//              then fProt.AddProtokollEintrag(Format('Analyse %s -> Zählung = "Ja"',[Strip(mAnalyse.LadisAnalyse.Oberbegriff)]))
//              else fProt.AddProtokollEintrag(Format('Analyse %s -> Zählung = "Nein"',[Strip(mAnalyse.LadisAnalyse.Oberbegriff)]));
              fProt.AddProtokollEintrag(Format('Analyse "%s"',[mAnalyseName]));
              fProt.AddProtokollEintrag(Format('%s importiert',[mSearchRec.Name]));
            except
              on E: Exception
              do begin
                fVisioDB.Conn.RollbackTrans;
                DoFehler(mSearchRec.Name,E.Message);
              end;
            end;
          end;//for
        except
          on E: Exception
          do DoFehler(mSearchRec.Name,E.Message);
        end;//except
      finally
        Inc(mDateiZaehler);
        // Prüfen, ob es noch weitere Visio-Dateien gibt
        mDateiHandle  := FindNext(mSearchRec);
      end;
    end; //while
  finally
    mUnbekannteFelder.Free;
    mAnalyse.Free;
    mPerformanceInfoData.Free;
    mPollenanalyseData.Free;
    mProbe.Free;
    mTmp.Free;
    mVisioZeile.Free;
    fProt.ProtokollEnde();
  end;
end;

class procedure TVisioManager.StaticImportVisio;
var
  mVisioManager: TVisioManager;
begin
  mVisioManager := TVisioManager.Create();
  try
    mVisioManager.ImportVisio;
  finally
    mVisioManager.Free;
  end;
end;

initialization
  RegisterClasses([TAnalyseDaten]);

finalization
  UnregisterClasses([TAnalyseDaten]);

end.
