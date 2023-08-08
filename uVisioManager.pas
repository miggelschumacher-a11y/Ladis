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


uses dKonfig, Sonstig, JclFileUtils;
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
  mPI,mNurDateiname : string;
  mDateiHandle : THandle;
  mVisioZeile: TStringList;
  mTmp: TStringList;
  I,mAnalyseNr: Integer;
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

        for I := 1 to fVisioDateiDaten.Linescount-1
        do begin
          fVisioDB.IU_VisioImport(now,
                                  mSearchRec.Name,
                                  fVisioDateiDaten.GetValue('Study level 1',i),
                                  fVisioDateiDaten.GetValue('Study level 2',i),
                                  fVisioDateiDaten.GetValue('Study level 3',i),
                                  fVisioDateiDaten.GetValue('Study level 4',i),
                                  fVisioDateiDaten.GetValue('Name',i),
                                  fVisioDateiDaten.GetValue('Image',i),
                                  fVisioDateiDaten.GetValue('LayerData',i),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Acacia, Mimosaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Acanthaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ailanthus, Simarubaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Apiaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Arecaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Asphodelus, Asphodelaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Bombacaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Bombax, Bombacaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Brassicaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Citrus, Rutaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Coriandrum, Apiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Echinops, Asteraceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Eucalyptus, Myrtaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Euphorbiaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Hyphaene, Arecaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Lannea, Anacardiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Leucaena, Mimosaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Litchi, Sapindaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Nigella, Ranunculaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Prosopis, Fabaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Starch, non-Pollen)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Syzigium, Myrtaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Tinospora, Menispermaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Trifolium, Fabaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Undifferentiated Pollen)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Asteraceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Carthamus, Asteraceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Citrullus, Cucurbitaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Euphorbia, Euphorbiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Phoenix, Arecaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ricinus, Euphorbiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Taraxacum, Asteraceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Trachyspermum, Apiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Vicia, Fabaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Abutilon, Malvaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Alliaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Alternanthera, Amaranthaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Anacardiaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Artemisia, Asteraceae*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Barringtonia, Lecythidaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Calystegia, Convolvulaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Cannabaceae, undiff.*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Caryophyllaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Chenopodiaceae, undiff.*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Clerodendrum, Verbenaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Combretaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Commelinaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Convolvulus. Convolvulaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Croton, Euphorbiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Cucumis, Cucurbitaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Cyperaceae, undiff.*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Fagopyrum, Polygonaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Hygrophila, Acanthaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Justicia, Acanthaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 081)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 082)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 083)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 084)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 085)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 086)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 087)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 088)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 089)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 090)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 091)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 092)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 093)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 094)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 095)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 096)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 097)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 098)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 099)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 100)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 101)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 102)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 103)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 104)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 105)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 106)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 107)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 108)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 109)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 110)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 111)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 112)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 113)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 114)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 115)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 116)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 117)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 118)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 119)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 120)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 121)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 122)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 123)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 124)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 125)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 126)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 127)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 128)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 129)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 130)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 131)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 132)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 133)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 134)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 135)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 136)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 137)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 138)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 139)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 140)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 141)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 142)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 143)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 144)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 145)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 146)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 147)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 148)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 149)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 150)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 151)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 152)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 153)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 154)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 155)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 156)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 157)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 158)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 159)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 160)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 161)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 162)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 163)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 164)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 165)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 166)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 167)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 168)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 169)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 170)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 171)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 172)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 173)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 174)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 175)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 176)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 177)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 178)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 179)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 180)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 181)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 182)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 183)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 184)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 185)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 186)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 187)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 188)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 189)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 190)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 191)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 192)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 193)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 194)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 195)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 196)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 197)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 198)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 199)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 200)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 201)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 202)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 203)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 204)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 205)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 206)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 207)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 208)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 209)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 210)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 211)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 212)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 213)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 214)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 215)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 216)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 217)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 218)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 219)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 220)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 221)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 222)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 223)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 224)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 225)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 226)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 227)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 228)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 229)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 230)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 231)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 232)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 233)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 234)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 235)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 236)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 237)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 238)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 239)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 240)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 241)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 242)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 243)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 244)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 245)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 246)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 247)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 248)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 249)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 250)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 251)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 252)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 253)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Label 254)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Lagerstroemia, Lecythidaceae*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Lamiaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Macaranga, Euphorbiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Malvaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Mimosa pudica, Mimosaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Mimosaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Moraceae, undiff.*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Myrtaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ocimum, Lamiaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Onagraceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Pinaceae, undiff.*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Poaceae, undiff.*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Rhamnaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Rubiaceae, undiff.)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Rumex, Polygonaceae*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Schleichera, Sapindaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Serratula, Asteraceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Sesamum, Pedaliaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Theacaeae, Camellia)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Tribulus, Zygophyllaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Trifolium pratense, Fabaceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Ulmus, Ulmaceae*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Vernonia, Asteraceae)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Xanthium, Asteraceae*)',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('Count of (Zea, Poaceae*)',i)),
                                  Valr(fVisioDateiDaten.GetValue('starch %',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('SUM nectariferous plant and starch',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('SUM Pollen of nectariferous plants',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('SUM Pollen of nectarless plants',i)),
                                  LocalStrToInt(fVisioDateiDaten.GetValue('TOTAL Pollen (incl. nectarless)',i))
                                  );
          // Import-Datei in Archiv verschieben
          FileMove(fVisioOrdner + mSearchRec.Name,
                   fVisioOrdner + 'Archiv\' + mSearchRec.Name,
                   true// Datei wird überschrieben
                   );
          // Pollen-Auftrag prüfen
          PruefePollenAuftrag(mPI,mAnalyseNr);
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
