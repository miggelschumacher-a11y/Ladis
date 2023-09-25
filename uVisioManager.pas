unit uVisioManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, dVisio,CsvReader,
  dAnalyse, uRegisterClasses,uProtokoll, IniFiles;

type
  TVisioManager = class(TObject)
  private
    type
      TPollenKategorie = (Normal,
                          Pseudo,
                          AndereWerte,
                          Staerke,
                          AnzahlAllePollen,
                          AnzahlNektarlose
                           );
  private
    fVisioDB: TVisioDB;
    fVisioOrdner: string;
    fFehlerListe: TStringList;
    fVisioDateiDaten: TCsvReader;
    fProt: TProtokoll;
    fVisoIni: TIniFile;
    fAnalyseDaten: TAnalyseDaten;
    function FeldZulassen(const aFeldName: string; var aKategorie_01: TPollenKategorie): Boolean;
    function FindFeldname(const aFeldName, aSection: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure ImportVisio;
    class procedure StaticImportVisio; static;
  end;


implementation


uses dKonfig, Sonstig, JclFileUtils, uException, JclStrings, uProbe, uPollenanalyse, uDatei, uEmail, Math, uAnalyse, Typen, uAnalyseDB, dDB;
{
************************************************************************************************************************************************************************************************************************************************** TVisioManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TVisioManager.Create;
var
  s: string;
begin
  inherited Create;
  fAnalyseDaten := TInstanceMaker.StaticCreateAnalyseDaten(nil, DataDB.MainCon );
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

function TVisioManager.FeldZulassen(const aFeldName: string; var aKategorie_01: TPollenKategorie): Boolean;
begin
  aKategorie_01 := TPollenKategorie.Normal;
  result := true;

  if FindFeldname(aFeldName,'Struktur')
    // Wenn es ein Struktur- ist, wird das Feld nicht zugelassen
    // und die Kategorie kann TPollenKategorie.Normal bleiben, da sie jetzt keine weitere Rolle spielt
  then result := false
  else if FindFeldname(aFeldName,'Andere-Werte')
    // Wenn es ein AndereWerte-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.AndereWerte gesetzt.
  then aKategorie_01 := TPollenKategorie.AndereWerte
  else if FindFeldname(aFeldName,'Staerke')
    // Wenn es ein Staerke-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.Staerke gesetzt.
  then aKategorie_01 := TPollenKategorie.Staerke
  else if FindFeldname(aFeldName,'Anzahl-Alle-Pollen')
    // Wenn es ein Anzahl-Alle-Pollen-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.AnzahlAllePollen gesetzt.
  then aKategorie_01 := TPollenKategorie.AnzahlAllePollen
  else if FindFeldname(aFeldName,'Anzahl-Nektarlose')
    // Wenn es ein Anzahl-Nektarlose-Feld ist, wird das Feld zugelassen und die Kategorie wird auf TPollenKategorie.AnzahlNektarlose gesetzt.
  then aKategorie_01 := TPollenKategorie.AnzahlNektarlose;
end;

function TVisioManager.FindFeldname(const aFeldName, aSection: string): Boolean;
var
  mIndex,
  mHelpSectionList: TStringList;
begin
  mHelpSectionList:= TStringList.Create;
  try
    fVisoIni.ReadSection(aSection,mHelpSectionList);
    result := (mHelpSectionList.IndexOf(aFeldName) >= 0);
  finally
    mHelpSectionList.Free;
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
  mKategorie: TPollenKategorie;
  mDateiZaehler,
  mID,I,mAnalyseNr,mPiZeile: Integer;
  mAnzahl: Double;
  mPollenauftragPiID,j: Integer;
  mProbe: TProbe;
  mPollenanalyseData:TPollenanalyseData;
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
  mZaehlung: Boolean;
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
          // Datei aus Visio-Ordner gefunden
          fVisioDateiDaten.CommaSeparator := #9;
          fVisioDateiDaten.QuoteDelimiter := ' ';
          fVisioDateiDaten.LoadFromFilename(fVisioOrdner + mSearchRec.Name);
          s := PathExtractFileNameNoExt(mSearchRec.Name);
          mPiStr := StrLeft(s, 10);

          // Identifikation der PI
          if not TryStrToInt64(mPiStr,mPI)
          then raise ELadisException.CreateFmt('Ungültige PI! -> %s',[mPiStr]);

          // Probe per PI laden
          if not mProbe.LoadProbe(mPiStr)
          then raise ELadisException.CreateFmt('Konnte Probe mit PI %s nicht finden!',[mPiStr]);

          mPiZeileStr := StrMid(s,11, 2);
          // Identifikation der Analyse
          if not TryStrToInt(mPiZeileStr,mPiZeile)
          then raise ELadisException.CreateFmt('Ungültige Analyse-Zeile! -> %s',[mPiZeileStr]);

          // AnalyseNr in Auftragszeile prüfen
          if not Math.InRange(mPiZeile,1,30)
          then raise ELadisException.CreateFmt('Analyse-Zeile muss zwischen 1 und 30 liegen!  -> %d',[mPiZeile]);

          // AnalyseNr in Ladis suchen
          if not mAnalyse.LoadAnalyse(mProbe.ProbePruefauftraege[mPiZeile].Art, false) // false => Die ganze Analysen-Nr wird zum Laden verwendet
          then raise ELadisException.CreateFmt('Analyse %d nicht in Ladis gefunden!',[mProbe.ProbePruefauftraege[mPiZeile].Art]);

          // Zaehlung für AnalyseNr prüfen
          if not TAnalyseDB.StaticHolePollenZaehlung(mProbe.ProbePruefauftraege[mPiZeile].Art, mZaehlung)
          then raise ELadisException.CreateFmt('Analyse %d nicht in DB gefunden!',[mProbe.ProbePruefauftraege[mPiZeile].Art]);

   //       fAnalyseDaten.LadeAnalyseNr(mProbe.ProbePruefauftraege[mPiZeile].Art);

          for I := 1 to fVisioDateiDaten.Linescount-1
          do begin
            fVisioDB.Conn.BeginTrans;
            try
              mID := fVisioDB.IU_VisioImport( now,
                                              mSearchRec.Name,
                                              fVisioDateiDaten.GetValue('Study level 1',i),
                                              fVisioDateiDaten.GetValue('Study level 2',i),
                                              fVisioDateiDaten.GetValue('Study level 3',i),
                                              fVisioDateiDaten.GetValue('Name',i),
                                              fVisioDateiDaten.GetValue('Image',i),
                                              fVisioDateiDaten.GetValue('LayerData',i),
                                              Valr(fVisioDateiDaten.GetValue('starch %',i)),
                                              mPiStr
                                              );

              for j := 0 to fVisioDateiDaten.Fieldnames.Count - 1
              do begin
                s := Trim(fVisioDateiDaten.GetValue(fVisioDateiDaten.Fieldnames[j],i));
                mAnzahl := 0;
                TryStrToFloat(s, mAnzahl);

                if(mAnzahl > 0)
                and FeldZulassen(fVisioDateiDaten.Fieldnames[j], mKategorie)
                then fVisioDB.IU_VisioImportPolle(mID,
                                                  fVisioDateiDaten.Fieldnames[j],
                                                  mAnzahl,
                                                  Integer(mKategorie));
              end;//for

              mPollenauftragPiID := mPollenanalyseData.LadePerPIundAnalyse( mPiStr,
                                                                            mProbe.ProbePruefauftraege[mPiZeile].Art);

              fVisioDB.DoPollenAuftrag( mPiStr
                                       ,mPollenauftragPiID
                                       ,mProbe.ProbePruefauftraege[mPiZeile].Art //aAnalyseNr;
                                       ,'Server' //aBenutzer:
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
              fProt.AddProtokollEintrag(Format('Analyse "%s"',[Strip(mAnalyse.LadisAnalyse.Oberbegriff)]));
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
    mAnalyse.Free;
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



end.
