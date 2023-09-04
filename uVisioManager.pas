unit uVisioManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, dVisio,CsvReader;

type
  TVisioManager = class(TObject)
  private
    fVisioDB: TVisioDB;
    fVisioOrdner: string;
    fFehlerListe: TStringList;
    fVisioDateiDaten: TCsvReader;
  public
    constructor Create;
    destructor Destroy; override;
    procedure ImportVisio;
    class procedure StaticImportVisio; static;
    procedure DoFehler(const aFehler: string);
    function ErzeugePollenAuftrag(const aPI: string; aAnalyseNr: integer): Integer;
    {{
    Erzeugen eines Pollen-Sub-Auftrages mit der Analyse-Nr, falls
    für diese noch kein Sub-Auftrag besteht.
    aPollenAuftragID ist der Schlüssel zum Haupt-Datensatz.
    }
    procedure ErzeugePollenAuftragVersion(aPollenAuftragID, aAnalyseNr: Integer; var aVersionsNr: integer);
    function LadePollenAuftrag(const aPI: string; aAnalyseNr: integer; var aVersionsNr: Integer): Integer;
    procedure PruefePollenAuftrag(const aPI: string; aAnalyseNr: Integer);
  end;


implementation


uses dKonfig, Sonstig, JclFileUtils, uException, JclStrings, uProbe, uPollenanalyse;
{
************************************************************************************************************************************************************************************************************************************************** TVisioManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TVisioManager.Create;
begin
  inherited Create;
  fVisioDB := TVisioDB.Create(Application);
  fFehlerListe := TStringList.Create();
  fVisioDateiDaten := TCsvReader.Create(nil);
end;

destructor TVisioManager.Destroy;
begin
  FreeAndNil(fVisioDateiDaten);
  FreeAndNil(fFehlerListe);
  inherited Destroy;
end;

procedure TVisioManager.DoFehler(const aFehler: string);
begin
  fFehlerListe.Add(aFehler);
end;

function TVisioManager.ErzeugePollenAuftrag(const aPI: string; aAnalyseNr: integer): Integer;
begin
  { TODO : TVisioManager.ErzeugePollenAuftrag }
end;

{{
Erzeugen eines Pollen-Sub-Auftrages mit der Analyse-Nr, falls
für diese noch kein Sub-Auftrag besteht.
aPollenAuftragID ist der Schlüssel zum Haupt-Datensatz.
}
procedure TVisioManager.ErzeugePollenAuftragVersion(aPollenAuftragID, aAnalyseNr: Integer; var aVersionsNr: integer);
begin
  { TODO : TVisioManager.ErzeugePollenAuftragVersion }
end;

procedure TVisioManager.ImportVisio;
var
  mSearchRec :TSearchRec;
  s,mPiStr, mPiZeileStr,mNurDateiname : string;
  mDateiHandle : THandle;
  mVisioZeile: TStringList;
  mTmp: TStringList;
  mPI: Int64;
  mID,I,mAnalyseNr,mPiZeile: Integer;
  mAnzahl: Double;
  mPollenauftragPiID,j: Integer;
  mProbe: TProbe;
  mPollenanalyseData:TPollenanalyseData;
  //  --------
  function LocalStrToInt(const aValue:string):integer;
  begin
    TryStrToInt(aValue,result);
  end;
  //  --------
begin
  mVisioZeile := TStringList.Create();
  mTmp:= TStringList.Create;
  mProbe:= TProbe.Create;
  mPollenanalyseData:=TPollenanalyseData.Create(nil, fVisioDB.Conn);
  try
    fVisioOrdner := TKonfigData.StaticLadeVisioOrdner;
    // Prüfen ob, der Visio-Ordner exisitiert
    if not DirectoryExists(fVisioOrdner)
    then begin
      // Visio-Ordner exisitiert NICHT
      if (Trim(fVisioOrdner) = '')
      then DoFehler(ClassName +#13#10+'Visio-Ordner ist nicht gesetzt')
      else DoFehler(Format(ClassName +#13#10+ 'Visio-Ordner (%s) für Importdaten nicht gefunden',[fVisioOrdner]));
      exit;
    end;//if

    fVisioDB.Conn.Connected := true;
    fVisioOrdner := IncludeTrailingPathDelimiter(fVisioOrdner);
    ForceDirectories(fVisioOrdner + 'Fehler\');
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
          StrSplit('-',s, mPiStr,mPiZeileStr);

          // Identifikation der PI
          if not TryStrToInt64(mPiStr,mPI)
          then raise ELadisException.CreateFmt('Ungültige PI -> %s',[mPiStr]);

          // Probe laden per PI laden
          if not mProbe.LoadProbe(mPiStr)
          then raise ELadisException.CreateFmt('Konnte Probe mit PI %s nicht finden! -> %s',[mPiStr]);

          // Identifikation der Analyse
          if not TryStrToInt(mPiZeileStr,mPiZeile)
          then raise ELadisException.CreateFmt('Ungültige Analyse-Zeile -> %s',[mPiZeileStr]);

          // AnalyseNr in Auftragszeile prüfen
          if (mProbe.ProbePruefauftraege[mPiZeile].Art <= 0)
          then raise ELadisException.CreateFmt('PI -> Analyse-Nr. in Zeile %d ist nicht gesetzt!  -> %s',[mPiZeile]);

          for I := 1 to fVisioDateiDaten.Linescount-1
          do begin
            fVisioDB.Conn.BeginTrans;
            try
              mID := fVisioDB.IU_VisioImport( now,
                                              mSearchRec.Name,
                                              fVisioDateiDaten.GetValue('Study level 1',i),
                                              fVisioDateiDaten.GetValue('Study level 2',i),
                                              fVisioDateiDaten.GetValue('Name',i),
                                              fVisioDateiDaten.GetValue('Image',i),
                                              fVisioDateiDaten.GetValue('LayerData',i),
                                              LocalStrToInt(fVisioDateiDaten.GetValue('SUM nectariferous plant and starch',i)),
                                              LocalStrToInt(fVisioDateiDaten.GetValue('SUM Pollen of nectariferous plants',i)),
                                              LocalStrToInt(fVisioDateiDaten.GetValue('SUM Pollen of nectarless plants',i)),
                                              LocalStrToInt(fVisioDateiDaten.GetValue('TOTAL Pollen (incl. nectarless)',i)),
                                              //LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Starch, non-Pollen)',i)),
                                              Valr(fVisioDateiDaten.GetValue('starch %',i)),
                                              mPiStr
                                              );

              for j := 0 to fVisioDateiDaten.Fieldnames.Count - 1
              do begin
                s := fVisioDateiDaten.GetValue(fVisioDateiDaten.Fieldnames[j],i);
                mAnzahl := 0;
                TryStrToFloat(s, mAnzahl);

                if(  (mAnzahl > 0)
  //                   // Die folgenden Felder auch mit 0-Werten importieren
  //                   or SameText(fVisioDateiDaten.Fieldnames[j],'starch %')
  //                   or SameText(fVisioDateiDaten.Fieldnames[j],'SUM nectariferous plant and starch')
  //                   or SameText(fVisioDateiDaten.Fieldnames[j],'SUM Pollen of nectariferous plants')
  //                   or SameText(fVisioDateiDaten.Fieldnames[j],'SUM Pollen of nectarless plants')
  //                   or SameText(fVisioDateiDaten.Fieldnames[j],'TOTAL Pollen (incl. nectarless)')
                )
                then fVisioDB.IU_VisioImportPolle(mID,
                                                  fVisioDateiDaten.Fieldnames[j],
                                                  mAnzahl);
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
              FileDelete(fVisioOrdner + mSearchRec.Name);
            except
              on E: Exception
              do begin
                fVisioDB.Conn.RollbackTrans;

                FileMove(fVisioOrdner + mSearchRec.Name,
                         fVisioOrdner + 'Fehler\' + mSearchRec.Name,
                         true// Datei wird überschrieben
                         );

  //              ELadisException.Create('TVisioManager.ImportVisio'+#13#10+E.Message);
              end;
            end;
            // Pollen-Auftrag prüfen
  //          PruefePollenAuftrag(mPI,mAnalyseNr);
          end;//for
        except
          on E: Exception
          do DoFehler(E.Message);
        end;//except
      finally
        // Prüfen, ob es noch weitere Visio-Dateien gibt
        mDateiHandle  := FindNext(mSearchRec);
      end;
    end; //while
  finally
    mPollenanalyseData.Free;
    mProbe.Free;
    mTmp.Free;
    mVisioZeile.Free;
  end;
end;

function TVisioManager.LadePollenAuftrag(const aPI: string; aAnalyseNr: integer; var aVersionsNr: Integer): Integer;
begin
  { TODO : TVisioManager.LadePollenAuftrag }
end;

procedure TVisioManager.PruefePollenAuftrag(const aPI: string; aAnalyseNr: Integer);
var
  mVersionsNr: Integer;
  mPollenAuftragID: integer;
begin
  mVersionsNr := 0;
  { TODO : Transaktion einbauen? }
  mPollenAuftragID := LadePollenAuftrag(aPI,aAnalyseNr,mVersionsNr);

  //Gibt es schon einen Pollen-Auftrag mit der PI und der AnalyseNr?
  if (mPollenAuftragID = 0)
  then mPollenAuftragID:= ErzeugePollenAuftrag(aPI,aAnalyseNr)
  else Inc(mVersionsNr);

  ErzeugePollenAuftragVersion(mPollenAuftragID,aAnalyseNr,mVersionsNr)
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
