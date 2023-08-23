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


uses dKonfig, Sonstig, JclFileUtils, uException, JclStrings;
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
  s,mLeft, mRight,mPI,mNurDateiname : string;
  mDateiHandle : THandle;
  mVisioZeile: TStringList;
  mTmp: TStringList;
  mID,I,mAnalyseNr: Integer;
  mAnzahl: Double;
  j: Integer;
  //  --------
  function LocalStrToInt(const aValue:string):integer;
  begin
    TryStrToInt(aValue,result);
  end;
  //  --------
begin
  mVisioZeile := TStringList.Create();
  mTmp:= TStringList.Create;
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
    ForceDirectories(fVisioOrdner + 'Archiv\');
    FillChar(mSearchRec,SizeOf(mSearchRec),0);
    mDateiHandle := FindFirst(fVisioOrdner + '*.tsv',faAnyFile, mSearchRec);
    while (mDateiHandle = 0)
    do begin
      try
        if (mSearchRec.Attr = faDirectory)
        then continue;
        // Datei aus Visio-Ordner gefunden
        fVisioDateiDaten.CommaSeparator := #9;
        fVisioDateiDaten.QuoteDelimiter := ' ';
        fVisioDateiDaten.LoadFromFilename(fVisioOrdner + mSearchRec.Name);
        mPI := PathExtractFileNameNoExt(mSearchRec.Name);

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
                                            mPI
                                            );

            for j := 0 to fVisioDateiDaten.Fieldnames.Count - 1
            do begin
//              if(SameText(fVisioDateiDaten.Fieldnames[j],'starch %'))
//              then begin
//                StrSplit('.',
//                         fVisioDateiDaten.GetValue(fVisioDateiDaten.Fieldnames[j],i),
//                         mLeft,
//                         mRight);
//
//                mRight := StrRight(mRight, 5);
//
//                if(mRight <> '')
//                then s := mLeft + '.' + mRight
//                else s := mLeft;
//              end
//              else
              s := fVisioDateiDaten.GetValue(fVisioDateiDaten.Fieldnames[j],i);
              mAnzahl := 0;
              TryStrToFloat(s, mAnzahl);

              if(  (mAnzahl > 0)
                   // Die folgenden Felder auch mit 0-Werten importieren
                   or SameText(fVisioDateiDaten.Fieldnames[j],'starch %')
                   or SameText(fVisioDateiDaten.Fieldnames[j],'SUM nectariferous plant and starch')
                   or SameText(fVisioDateiDaten.Fieldnames[j],'SUM Pollen of nectariferous plants')
                   or SameText(fVisioDateiDaten.Fieldnames[j],'SUM Pollen of nectarless plants')
                   or SameText(fVisioDateiDaten.Fieldnames[j],'TOTAL Pollen (incl. nectarless)')
              )
              then fVisioDB.IU_VisioImportPolle(mID,
                                                fVisioDateiDaten.Fieldnames[j],
                                                mAnzahl);
            end;//for

            fVisioDB.Conn.CommitTrans;
          except
            on E: Exception
            do begin
              fVisioDB.Conn.RollbackTrans;
              ELadisException.Create('TVisioManager.ImportVisio'+#13#10+E.Message);
            end;
          end;

//          fVisioDB.IU_VisioImport(now,
//                                  mSearchRec.Name,
//                                  fVisioDateiDaten.GetValue('Study level 1',i),
//                                  fVisioDateiDaten.GetValue('Study level 2',i),
//                                  fVisioDateiDaten.GetValue('Name',i),
//                                  fVisioDateiDaten.GetValue('Image',i),
//                                  fVisioDateiDaten.GetValue('LayerData',i),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Acacia, Mimosaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Acanthaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ailanthus, Simarubaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Apiaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Arecaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Asphodelus, Asphodelaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Bombacaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Bombax, Bombacaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Brassicaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Citrus, Rutaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Coriandrum, Apiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Echinops, Asteraceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Eucalyptus, Myrtaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Euphorbiaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Hyphaene, Arecaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Lannea, Anacardiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Leucaena, Mimosaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Litchi, Sapindaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Nigella, Ranunculaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Prosopis, Fabaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Starch, non-Pollen)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Syzigium, Myrtaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Tinospora, Menispermaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Trifolium, Fabaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Undifferentiated Pollen)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Asteraceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Carthamus, Asteraceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Citrullus, Cucurbitaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Euphorbia, Euphorbiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Phoenix, Arecaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ricinus, Euphorbiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Taraxacum, Asteraceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Trachyspermum, Apiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Vicia, Fabaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Abutilon, Malvaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Alliaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Alternanthera, Amaranthaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Anacardiaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Artemisia, Asteraceae*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Barringtonia, Lecythidaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Calystegia, Convolvulaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Cannabaceae, undiff.*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Caryophyllaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Chenopodiaceae, undiff.*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Clerodendrum, Verbenaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Combretaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Commelinaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Convolvulus. Convolvulaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Croton, Euphorbiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Cucumis, Cucurbitaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Cyperaceae, undiff.*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Fagopyrum, Polygonaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Hygrophila, Acanthaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Justicia, Acanthaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Lagerstroemia, Lecythidaceae*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Lamiaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Macaranga, Euphorbiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Malvaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Mimosa pudica, Mimosaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Mimosaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Moraceae, undiff.*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Myrtaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ocimum, Lamiaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Onagraceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Pinaceae, undiff.*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Poaceae, undiff.*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Rhamnaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Rubiaceae, undiff.)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Rumex, Polygonaceae*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Schleichera, Sapindaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Serratula, Asteraceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Sesamum, Pedaliaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Theacaeae, Camellia)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Tribulus, Zygophyllaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Trifolium pratense, Fabaceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ulmus, Ulmaceae*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Vernonia, Asteraceae)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Xanthium, Asteraceae*)',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Zea, Poaceae*)',i)),
//                                  Valr(fVisioDateiDaten.GetValue('starch %',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('SUM nectariferous plant and starch',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('SUM Pollen of nectariferous plants',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('SUM Pollen of nectarless plants',i)),
//                                  LocalStrToInt(fVisioDateiDaten.GetValue('TOTAL Pollen (incl. nectarless)',i)),
//                                  mPI
//                                  );
          // Import-Datei in Archiv verschieben
          FileMove(fVisioOrdner + mSearchRec.Name,
                   fVisioOrdner + 'Archiv\' + mSearchRec.Name,
                   true// Datei wird überschrieben
                   );
          // Pollen-Auftrag prüfen
//          PruefePollenAuftrag(mPI,mAnalyseNr);
        end;//for
      finally
        // Prüfen, ob es noch weitere Visio-Dateien gibt
        mDateiHandle  := FindNext(mSearchRec);
      end;
    end; //while

  finally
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
