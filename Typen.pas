{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 16.03.2011
  Stand  : 16.03.2011
  alle Typ-Definitionen f�r gemeinsame Nutzung in LaDIS und LaFaktu und LaBest
  wird in jeder anderen Unit in uses aufgenommen}

//Historie:
//MD 13.10.2011 Profroma-Rechnung f�r Netto etc.
//MD 18.10.2011 Unterauftragnehmer
//ES 22.11.2011 abschlie�en von PA-Nr.
//MD 01.12.2011 Verl�ngerte Probenlagerzeit
//MD 04.01.2012 Flagge, die anzeigt, ob ein Parameter auf dem Pr�fbericht gedruckt werden soll
//MD 20.03.2012 PruefType um Bestimmungsgrenzen erweitert
//MD 03.08.2012 AuftragsPosten_Type um Bestimmungsgrenzen erweitert
//MD 15.08.2012 AnalyseType um Feld BGnichtaufAB (Soll die Bestimmungsgrenz NICHT auf die Termin-AB) erweitert
//MD 28.08.2012 Rabatt negativ und als Kommazahl
//MD 27.09.2012 Konstante "crlf"
//MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
//MD 17.10.2012 Erweiterung der "Variablen Parameter" von 40 auf 800 Zeichen
//MD 06.11.2012 Auswahlm�glichkeit einer alternativen Methode auf dem Pr�fbericht
//MD 07.06.2013 Fettdruck in Auftragsbest�tigungsposten erm�glichen
//MD 13.06.2013 Kennzeichnen f�r gedruckt Begleitpapiere
//MD 11.09.2013 FTP- verzeichnis f�r Kundenauswertungem
//MD 27.09.2013 Kenzeichen "OnHold" und "Nachmuster" im Probendatensatz eingef�hrt
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//MD 04.12.2013 Feld "KundeInformiert" im Kundenstamm als Infofeld ohne Steuerungsfunktion
//MD 08.04.2014 Einf�hrung des VersenderLandKz f�r Liste Veterin�ramt
//KAF 27.05.2015 Added fields (CreateUser, CreateDate, UpdateUser, UpdateDate) to KundenType: who and when created or updated.
//KAF 11.06.2015 Record for FIXPRM_MIBI.TXT
//XF 07.12.2015 Neues Feld �ProbenscheinGanzeZeile� bei Analysen Typen
//XF 25.09.2017 Neues Feld �IsBerechnet� bei �Analysen --> Teil�
//XF 27.09.2017 Neues Feld �ZusatzPB4KundNr� bei �Proben --> Pruefauftrag�
//MS 10.03.2020 Neues Massge-Konstante "cOnExportForNevisExcel"
//MS 03.04.2020
//ProbenType erweitert.
//Das Feld PruefauftragKategorie vom Typ TPruefauftragKategorie ist hinzugekommen.
//Reserve +500 da  des sneu Feld nicht mehr passte.
//Das Feld PruefauftragKategorie wurd auch im PruefType eingebaut.
//Hier war kein Struktur-Erweiterung nötig.

unit Typen;

interface

uses
  Windows, Graphics, Messages,Classes, Sysutils, Vcl.Grids,
  System.Generics.Collections;

const MaxPruefAuftrag = 30;
      MaxPruefItems   = 60;
      crlf = #13#10;                                                            //MD 27.09.2012

      cMsgInfo                        = WM_USER                       + 1000;                         // MS 20.11.2017
      cOnAfterShow                    = cMsgInfo                      + 1;                            // MS 13.12.2017
      cDataSend                       = cOnAfterShow                  + 1;                            // MS 22.12.2017
      cUniLabRefresh                  = cDataSend                     + 1;                            // MS 04.01.2018
      cUniLabSetData                  = cUniLabRefresh                + 1;                            // MS 11.01.2018
      cOnAfterExit                    = cUniLabSetData                + 1;                            // MS 19.03.2018
      cOnPB_DataSent                  = cOnAfterExit                  + 1;                            // MS 21.02.2019
      cOnPB_Fehler                    = cOnPB_DataSent                + 1;                            // MS 06.03.2019
      cOnHeristo_DataSent             = cOnPB_Fehler                  + 1;                            // MS 13.06.2019
      cOnHeristoKonfigClosed          = cOnHeristo_DataSent           + 1;                            // MS 21.06.2019
      cOnParameterClosed              = cOnHeristoKonfigClosed        + 1;                            // MS 21.06.2019
      cEmailVersandPB                 = cOnParameterClosed            + 1;                            // MS 17.09.2019
      cExecutedVersand                = cEmailVersandPB               + 1;                            // MS 05.08.2019
      cRefreshFilter                  = cExecutedVersand              + 1;                            // MS 12.09.2019
      cOnParentFormClosed             = cRefreshFilter                + 1;                            // MS 13.09.2019
      // MS 10.03.2020
      // Für den Export zur Software mit Name "Nevis"
      // Die Daten werden im Excel-Format gesendet ( *.xls und NICHT als *.csv)!
      // MS 20.04.2020
      // Siehe unten "TExportExcelCheckContext".
      cOnExportForNevisExcel          = cOnParentFormClosed           + 1;                            // MS 10.03.2020
      cOnEvalDB_Info                  = cOnExportForNevisExcel        + 1;                            // MS 25.03.2020
      cOnEvalDB_Call                  = cOnEvalDB_Info                + 1;                            // MS 31.03.2020
      cOnKundeSelected                = cOnEvalDB_Call                + 1;                            // MS 15.04.2020
      cOnExcelParaPruefen             = cOnKundeSelected              + 1;                            // MS 16.04.2020
      cOnParaNichtGefunden            = cOnExcelParaPruefen           + 1;                            // MS 16.04.2020
      cOnParaSenden                   = cOnParaNichtGefunden          + 1;                            // MS 25.06.2020
      cOnParaEintragen                = cOnParaSenden                 + 1;                            // MS 25.06.2020
      cOnImportAusGLIMS               = cOnParaEintragen              + 1;                            // MS 03.08.2020
      cOnErrorFromEvalDB              = cOnImportAusGLIMS             + 1;                            // MS 04.09.2020
      cOnDatenCheckInfo               = cOnErrorFromEvalDB            + 1;                            // MS 21.09.2020
      cOnRefreshMesswertInfo          = cOnDatenCheckInfo             + 1;                            // MS 07.10.2020
      cOnExportToGLIMS                = cOnRefreshMesswertInfo        + 1;                            // MS 15.10.2020
      cOnShowAnalyse                  = cOnExportToGLIMS              + 1;                            // MS 09.11.2020
      cOnRefeshAnalyse                = cOnShowAnalyse                + 1;                            // MS 10.11.2020
      cOnRefeshPaket                  = cOnRefeshAnalyse              + 1;                            // MS 11.11.2020
      cOnShowPaket                    = cOnRefeshPaket                + 1;                            // MS 11.11.2020
      cOnRefeshFixPara                = cOnShowPaket                  + 1;                            // MS 13.11.2020
      cOnShowFixPara                  = cOnRefeshFixPara              + 1;                            // MS 13.11.2020
      cOnProgressbar                  = cOnShowFixPara                + 1;                            // MS 18.12.2020
      cOnPbPdfErzeugt                 = cOnProgressbar                + 1;                            // MS 21.01.2021
      cOnAfterWirkstoffPosted         = cOnPbPdfErzeugt               + 1;                            // MS 04.02.2021
      cOnOrdnerNotExists              = cOnAfterWirkstoffPosted       + 1;                            // MS 27.04.2021
      cOnPbOrdnerDone                 = cOnOrdnerNotExists            + 1;                            // MS 27.04.2021
      cOnSyncOutOrdner                = cOnPbOrdnerDone               + 1;                            // MS 29.04.2021
      cOnCheckVersandFormData         = cOnSyncOutOrdner              + 1;                            // MS 30.06.2021
      cOnPbVersandInfo                = cOnCheckVersandFormData       + 1;                            // MS 21.07.2021
      cOnShowPbVersandFehler          = cOnPbVersandInfo              + 1;                            // MS 12.08.2021
      cOnShowProbe                    = cOnShowPbVersandFehler        + 1;                            // MS 27.08.2021
      cOnPbVersandEmailDoSend         = cOnShowProbe                  + 1;                            // MS 05.10.2021
      cOnPbVersandEmailIsSent         = cOnPbVersandEmailDoSend       + 1;                            // MS 05.10.2021
      cOnPbVersandEmailDontWrite      = cOnPbVersandEmailIsSent       + 1;                            // MS 05.10.2021
      cOnPbVersandEmailError          = cOnPbVersandEmailDontWrite    + 1;                            // MS 05.10.2021
      cOnCloseLadis                   = cOnPbVersandEmailError        + 1;                            // MS 12.10.2021
      cOnLafaktuLoading               = cOnCloseLadis                 + 1;                            // MS 04.11.2021
      cOnLafaktuExportStart           = cOnLafaktuLoading             + 1;                            // MS 08.02.2022
      cOnLafaktuExportInfo            = cOnLafaktuExportStart         + 1;                            // MS 08.02.2022
      cOnLafaktuExportEnd             = cOnLafaktuExportInfo              + 1;                            // MS 08.02.2022
      cOnLafaktuBelegExportStart      = cOnLafaktuExportEnd               + 1;                            // MS 08.02.2022
      cOnLafaktuExportError           = cOnLafaktuBelegExportStart        + 1;                            // MS 08.02.2022
      cOnLafaktuStartBelegPruefung    = cOnLafaktuExportError             + 1;                            // MS 08.02.2022
      cOnLafaktuEndBelegPruefung      = cOnLafaktuStartBelegPruefung      + 1;                            // MS 08.02.2022
      cOnGanzePI_Geloescht            = cOnLafaktuEndBelegPruefung        + 1;                            // MS 30.03.2022
      cOnAnalyseAusPI_Geloescht       = cOnGanzePI_Geloescht              + 1;                            // MS 30.03.2022
      cOnPruefsatzInMemTable          = cOnAnalyseAusPI_Geloescht         + 1;                            // MS 04.04.2022
      cOnShowKunde                    = cOnPruefsatzInMemTable            + 1;                            // MS 06.04.2022
      cOnProbeNichtGefunden           = cOnShowKunde                      + 1;                            // MS 11.04.2022
      cOnPruefauftragNichtGefunden    = cOnProbeNichtGefunden             + 1;                            // MS 11.04.2022
      cOnPruefauftragGeloescht        = cOnPruefauftragNichtGefunden      + 1;                            // MS 13.04.2022
      cOnPruefePB                     = cOnPruefauftragGeloescht          + 1;                            // MS 22.06.2022
      cOnAutoAction                   = cOnPruefePB                       + 1;                            // MS 03.03.2023
      cOnErrorAutoActionThread        = cOnAutoAction                     + 1;                            // MS 06.03.2023
      cOnVorblaetterAuffrischen       = cOnErrorAutoActionThread          + 1;                            // MS 17.03.2023
      cOnVorblattAnalysenAuffrischen  = cOnVorblaetterAuffrischen         + 1;                            // MS 21.03.2023
      cRefreshWerPara                 = cOnVorblattAnalysenAuffrischen    + 1;                            // MS 15.12.2023
      cRefreshFixPara                 = cRefreshWerPara                   + 1;                            // MS 15.12.2023
      cRefreshVarPara                 = cRefreshFixPara                   + 1;                            // MS 18.12.2023
      cCsvExport                      = cRefreshVarPara                   + 1;                            // MS 24.01.2024
      cWaitForThreadEnd               = cCsvExport                        + 1;                            // MS 31.01.2024
      cPA_ProbenAnalysen              = cWaitForThreadEnd                 + 1;                            // MS 13.03.2024
      cPBfuerEineAnalyseDrucken       = cPA_ProbenAnalysen                + 1;                            // MS 12.04.2024
      cProbenAnalyseAbschluss         = cPBfuerEineAnalyseDrucken         + 1;                            // MS 31.05.2024
      cHoneytraceExport               = cProbenAnalyseAbschluss           + 1;                            // MS 05.06.2024
      cPolleCsvExport                 = cHoneytraceExport                 + 1;                            // MS 07.06.2024
      cHoneytraceActiveAll            = cPolleCsvExport                   + 1;                            // MS 21.06.2024
      cHoneytraceActiveOne            = cHoneytraceActiveAll              + 1;                            // MS 21.06.2024
      cProbeGridRefresh               = cHoneytraceActiveOne              + 1;                            // MS 21.06.2024
      cCheckHoneytrace                = cProbeGridRefresh                 + 1;                            // MS 29.08.2024
      cSammelHoneytrace               = cCheckHoneytrace                  + 1;                            // MS 06.09.2024
      cProbenAnalysePA                = cSammelHoneytrace                 + 1;                            // MS 23.12.2024
      cDelProbenAnalysePA             = cProbenAnalysePA                  + 1;                            // MS 30.12.2024
      cRefreshVersandFormNotizen      = cDelProbenAnalysePA               + 1;                            // MS 08.01.2025
      cDelPI                          = cRefreshVersandFormNotizen        + 1;                            // MS 13.01.2025
      cProbenAnalyseSetPB             = cDelPI                            + 1;                            // MS 15.05.2025
      cCheckProbe                     = cProbenAnalyseSetPB               + 1;                            // MS 25.07.2025
      cNoInfoForm                     = cCheckProbe                       + 1;                            // MS 25.07.2025
      cPruefeDBgegenCVS               = cNoInfoForm                       + 1;                            // MS 16.03.2026
      cA_SelectVersionText            = cPruefeDBgegenCVS                 + 1;                            // MS 18.05.2026
      cA_VersionAfterPost             = cA_SelectVersionText              + 1;                            // MS 18.05.2026
      cA_VersionAfterCancel           = cA_VersionAfterPost               + 1;                            // MS 29.06.2026
      cA_VersionTextAfterInsert       = cA_VersionAfterCancel             + 1;                            // MS 30.06.2026

      cErlaubteLager : array[0..2] of string[20] = ('gekühlt','gefroren','Raum-Temperatur');
      cStandardTerminTage     = 5;
      cMeldenBeiIT = 'Bitte melden Sie dieses der IT!';
      cHintergrundProzess = 'Hintergrund-Prozess läuft noch';
      cGlimsImportProtokolle = 'GLIMS-Import-Protokolle';
      // MS 24.02.2021
      // Maximal-Index, des Wertes im Array fuer die Preise. Siehe uPrognose
      cMaxPreisKategorie = 4;
      cWirkstoffDateinameTeilEN = 'List of analytes';
      cWirkstoffDateinameTeilDE = 'Untersuchungsspektrum';
      cExelExtension = 'XLSX';
      cZusatzEmails = 'Zusatz-Emails';
type
  // MS 18.11.2022
  TDeleteFilePrc = reference to procedure(const aFilename: string);
  // MS 05.01.2022
  //Normalerweise werden die Meldungen auf dem Bildschirm ausgegeben.
  //Wenn Ladis allerdings in einem Servertask läuft, darf dies nicht geschehen.
  //Für verschiedene Betriebsmodi werden daher unterschiedliche Routinen verwendet.
  //Siehe Probe4.pas
  TMeldungFn = reference to procedure(aMeldung: TStringlist);
  // MS 24.02.2021
  // Bestimmt, ob ein SQL-Where-Parameter partial ("like"), oder die ersten X-Zeichen ,oder genau ("=") passen muss.
  TSqlWhereTyp = ( swtGenau, // "= 'abc'"
                   swtPartialStart, // "like = 'abc%'"
                   swtPartialStartEx, // "= Left('abc', 2)"  -> die ersten beiden Zeichen muessen "ab" sein.
                   swtLikeAnyWhere, // "like = '%abc%'";
                   swtGroesserGleich,
                   swtKleinerGleich,
                   swtGroesser,
                   swtKleiner,
                   swtIN // in (1,2,3...)
                   );
  // MS: 26.05.2026
  TLockFailFn = reference to function(const aInfo : string):Boolean;

  TFormularTyp = (
               ftUnbestimmt,
               ftPruefberichtPDF,
               ftPruefberichtXML,
               ftPruefberichtExcel,
               ftWirkstoff,
               ftBruker,
               ftArfd,
               ftZusatzInfo,
               ftPruefberichtCSV,
               ftPruefberichtPolleCSV,
               ftHoneytraceJson
               );

  TDateiTyp = ( PDF, XML);
  TInfoTyp = (Ok, Fehler);
  TBelegTyp = ( Pruefbericht );
  TPruefauftragKategorie = ( akgStandard, akgExpress1, akgExpress2, akgProjekt);
  TAktion = ( akKeine, akPBSgedruckt);
  TAutoCloseQuery = ( acqAutoCloseQuery, acqDoNotAutoCloseQuery );
  TSaveAction = ( svaNone, svaNeu, svaUeberschrieben );
  TEqualResult = ( eqNotEqual, eqEqual, eqNotExists );
const
  cActiveRowBk = clInfoBk;
  cAlternateRowColor = clInactiveBorder;
  cNoSelection : TGridRect = (Left:0; Top:0; Right:0; Bottom:0 );
  cPruefauftragKategorie: array[TPruefauftragKategorie] of string[10] = ('Standard', 'Express1', 'Express2', 'Projekt');
  cMaxPaketKunden = 40;
  cMaxLadisAnsprechPartner = 10;
  // MS 17.12.2020
  cMaxPreisAnzahl = 10;
  // MS 19.11.2020
  // Parameter fuer Find-Methoden in Listen
  cIsSorted = true;
  // MS 20.11.2020
  // Parameter fuer Analysen-Lade-Methoden
  cPartial = true;
  // MS 26.11.2020
  // Parameter fuer Kunden-Browser
  cMultiSelect = true;
  // MS 22.01.2022
  cPI_StringSize = 10;
type
  // Reihenfolge nicht �ndern!!
  TSprache = (Deutsch, Englisch, Keine);
const
  // Werte m�ssen eine Zweier-Potenz sein.
  cSprachenBitMasks : array[Low(TSprache)..High(TSprache)] of Byte = (1,2,4);
// MS 14.03.2018 Ende
// MS 10.09.2019
  cSpracheKurzText : array[Low(TSprache)..High(TSprache)] of string = ('DE', 'EN', '');
  cKeineBerechtigung = 'Sie haben keine Berechtigung';
  cZiffern : array[0..9] of char = ('0','1','2','3','4','5','6','7','8','9');

  cTextStart = '>>>';
  cTextende = '<<<';
  cKundeNrStart = 'Kunde-Nr' + cTextStart;
  cKundeNrEnde =  cTextende + 'Kunde-Nr';
  cAnalyseNrStart = 'Analyse-Nr' + cTextStart;
  cAnalyseNrEnd = cTextende + 'Analyse-Nr';
  cPI_Start = 'PI' + cTextStart;
  cPI_End = cTextende + 'PI';
  cPB_Start = 'PB' + cTextStart;
  cPB_End = cTextende + 'PB';
  cUlfdStart = 'ULfd' + cTextStart;
  cUlfdEnd = cTextende + 'Ulfd';
  cDateiTypStart = 'DateiTyp' + cTextStart;
  cDateiTypEnde = cTextende + 'DateiTyp';
  cID_String_Start = 'ID_Start' + cTextStart;
  cID_String_Ende = cTextende + 'ID_Ende';
  cStrTimeStamp = 'ddmmyyyyhhnnss';
  cPA_DruckSlot = 7;
  cArchivierung = $10;
type
  TRecordIdentifikation = record
    lfd,snr : integer;
  end;

type
  TZielTyp = ( ztPDF, ztDrucker);
  PBoolean = ^Boolean;
  PInteger = ^Integer;
  PByte    = ^Byte;
  astring  = ansistring;
  ustring  = unicodestring;
  PString  = ^String;
  TBitmapw = Graphics.TBitmap;
  achar = AnsiChar;
  char2 = array [1..2] of AnsiChar;
  char3 = array [1..3] of AnsiChar;
  char4 = array [1..4] of AnsiChar;
  char5 = array [1..5] of AnsiChar;
  char6 = array [1..6] of AnsiChar;
  char7 = array [1..7] of AnsiChar;
  char8 = array [1..8] of AnsiChar;
  char9 = array [1..9] of AnsiChar;
  char10 = array [1..10] of AnsiChar;
  char11 = array [1..11] of AnsiChar;
  char12 = array [1..12] of AnsiChar;
  char15 = array [1..15] of AnsiChar;
  char16 = array [1..16] of AnsiChar;
  char19 = array [1..19] of AnsiChar;
  char20 = array [1..20] of AnsiChar;
  char25 = array [1..25] of AnsiChar;
  char27 = array [1..27] of AnsiChar;
  char30 = array [1..30] of AnsiChar;
  char32 = array [1..32] of AnsiChar;
  char35 = array [1..35] of AnsiChar;
  char40 = array [1..40] of AnsiChar;
  char48 = array [1..48] of AnsiChar;
  char50 = array [1..50] of AnsiChar;
  char60 = array [1..60] of AnsiChar;
  char75 = array [1..75] of AnsiChar;
  char80 = array [1..80] of AnsiChar;
  char100= array [1..100] of AnsiChar;
  char200= array [1..200] of AnsiChar;                                          //MD 16.08.2012
  char255= array [1..255] of AnsiChar;
  TTag       = word;
  TTime      = word;
  TMonatJahr = word;
  TKoordinaten = record x,y : smallint; end;
  TMethod = procedure of object;
  SprachenArrayType = array [0..10000] of string;
  TNotizenArray = array [1..200] of AnsiChar;
  TPruefberichtNotizenArray = array [1..400] of AnsiChar;
  TProbeneingangNotizenArray = array [1..800] of AnsiChar;
  TBerichtPdfEmailArray = array [1..400] of AnsiChar;
  TFaktuNotizenArray = array [1..400] of AnsiChar;
  TFaktuNotizen2Array = array [1..400] of AnsiChar;
  TPaNotizenArray = array [1..400] of AnsiChar;  // 03.02.2011
  TKundeSonstiges = array [1..100] of byte;

  TAnaUnterAuftr = record
    ANummer: Integer;    //Analyse Nummer
    LNummer: Integer;    //Lieferanten Nummer
  end;
  TAnaUnterAuftrArray = array [1..10] of TAnaUnterAuftr;

  MyRec = record //KAF 11.06.2015
    ParamNummer : integer;
    ItemNummer : integer;
    Day : integer;
    Text : string;
    end;

  TFirmaAdresse = record
    Firma      : char40;
    Zusatz     : char30;
    Strasse    : char30;
    LandKz     : char3;
    Plz        : char10;
    Ort        : char30;
  end;

  TLadisAnsprechPartner = record
     Anrede  : char4;
     Titel   : char30;
     Vorname : char30;
     Name    : char30;
     Telefon : char20;
     Telefax : char20;
     Handy   : char20;
     eMail   : char40;
     Briefanrede : char40;
     Notiz : array [1..266] of AnsiChar;
  end;

  KundenType = record
                  Nummer     : integer;
                  Kategorie_ : integer;  // unbenutzt
                  LKuerzel   : char16;   // nur noch bei Lieferanten ab 04.11.06
                  Firma      : char40;
                  Zusatz1    : char30;
                  LStrasse   : char30;   // nur noch bei Lieferanten ab 04.11.06
                  LandKz     : char3;
                  Plz        : char10;
                  Ort        : char30;
                  Postfach   : char10;
                  PostfachPlz: char10;
                  Telefon    : char20;
                  Telefax    : char20;
                  eMail      : char40;
                  Lieferadresse : TFirmaAdresse;
                  Rechnungadresse : TFirmaAdresse;
                  Berichtadresse : TFirmaAdresse;
                  FTPVerz : Char40;                                             //MD 11.09.2013
//MD 24.09.2012 Beginn
                  Felder_geaendert : array[1..170] of AnsiChar;                 //MD 11.09.2013 War 1..210

{                  IsdnZugriff : array[1..10] of record
                                                  IsdnNummer : char20;
                                                  AnsprechZ  : byte; // 0=Haupt,1..10
                                              end;
}
//MD 24.09.2012 Ende
                  Ansprechpartner : array [1..cMaxLadisAnsprechPartner] of TLadisAnsprechPartner;
                  Aenderungsdat : TDateTime;
                  Konto      : char10;
                  BLZ        : char8;
                  Bankname   : char40;
                  Formular   : byte;
                  Katalog    : integer;
                  Brief      : integer;
                  Valoo      : integer;
                  Version    : char10;
                  BinKuLiNralt : integer;
                  PharmaFlag : integer;
                  Mailing1   : integer;
                  Mailing2   : integer;
                  MailDat1   : TTag;
                  MailDat2   : TTag;
                  Aktion     : TTag;
                  Sonstiges  : TKundeSonstiges;
                  Notizen    : TNotizenArray; //array [1..200] of AnsiChar;
                  Sonderkz1  : integer;  // 1:k.B. statt n.n.
                  Sonderkz2  : integer;  // 1:keine Ergebnis-Darstellung
                  Sprache    : byte;     // 0=deutsch, 1=englisch
                  Internet   : char60;
                  PreisKategorie : byte;  // 1-10
                  Sperrflag  : byte;  // 0=offen, 1=gesperrt, 2=noch kein Kunde
                  Mwstkz     : byte;  // 0=ohne, 1=mit MWSt
// MS 13.03.2018
// Email von Herr Suhling vom 12.03.2018
(*                  Hallo Herr Schumacher,

wir ben�tigen ein neues Datenfeld im Kundensatz. Es muss nur ein Schalter als Ankreuzfeld sein, das im Normalfall nicht gesetzt ist und in besonderen F�llen manuell gesetzt werden kann.

Ich schlage im folgenden Ausschnitt aus dem Typen "KundenType" folgende �nderung vor:
                  Notizen    : array [1..200] of AnsiChar;
                  Sonderkz1  : integer;  // 1:k.B. statt n.n.
                  Sonderkz2  : integer;  // 1:keine Ergebnis-Darstellung
                  Sprache    : byte;     // 0=deutsch, 1=englisch
                  Internet   : char60;
                  PreisKategorie : byte;  // 1-10
                  Sperrflag  : byte;  // 0=offen, 1=gesperrt, 2=noch kein Kunde
                  Mwstkz     : byte;  // 0=ohne, 1=mit MWSt
                  RabattProzent_alt : byte;  // ab 12.03.2018 1=Rechnung in US$      <*****
                  SkontoTage : word;
                  SkontoProzent : word;
                  NettoTage  : word;
                  Reserve1   : char20;
                  RgLand     : char20;
                  BeLand     : char20;
                  LiLand     : char20;
                  UmstId     : char20;
                  FaktuNotizen : array [1..400] of AnsiChar;

Das Feld RabattProzent_alt sollte umbenannt werden auf RechnungUSD : byte;
und darf bei der Interpretation nur mit 1=ja, USD und alles andere als "nein,kein-USD" umgesetzt werden.
Da das Feld schon seit langem nicht mehr benutzt wird, d�rfte es in vielen F�llen auf 0 stehen. Bei �lteren Kunden steht das Feld vielleicht auf 3 oder 10 oder 25 als Prozentzahl. Da es zu grob war, musste es nach unten verschoben und erweitert werden.

Oder w�ssten Sie ein anderes Datenfeld als 1-byte - Speicher, das wir nehmen k�nnten?
Die Fakturierung und LaDIS m�ssen ja beide denselben Datenstand verwenden, da LaFaktu ja direkt in die Kundendatei von LaDIS hineinschaut.

In der Kundenverwaltung sollte auf dem Reiter "Rechnungsdaten" unter dem Ankreuzfeld "MWSt" ein weiteres Ankreuzfeld "Rechnung in USD" eingef�gt werden. Wie gesagt, nur bei dem Inhalt 1 wird das gesetzt, bei allen anderen Werten nicht gesetzt.
*)
//                  RabattProzent_alt : byte;
                  RechnungUSD : byte;
                  SkontoTage : word;
                  SkontoProzent : word;
                  NettoTage  : word;
//                  Reserve1   : char20;
                  // MS 14.03.2018
                  // Bitweise organisiert. F�r jedes Bit eine Sprache
                  PBSprache  : byte;
                  // MS 22.02.2019
                  // F�r Kunden, die alle PB einer PI in ein XML m�chten.
                  EinXML : Boolean;
                  // MS 22.02.2019
                  PB_PerFTP : Boolean;
                  // MS 15.03.2019
                  AutoXML : Boolean;
                  // MS 06.06.2019
                  Heristo : Boolean;
                  Probenbezeichnung1_In_PB_PDF : Boolean;
                  // MS 12.03.2020
                  ExportToExcel : Boolean;
                  // MS 29.04.2020
                  // Wird gebraucht, wenn Daten exportiert werden,
                  // die der Kunde in sein System einlesen will.
                  EigeneParameter : Boolean;
                  // MS 17.12.2020
                  FixParaPreisNr: byte;
                  // MS 14.01.2021
                  KeineGedruckteRg: Boolean;
                  // Reserve neu berechnen
                  // MS 21.01.2021
//                  AutoUnterschriftAufGedrucktePB: Boolean;

                  // MS 13.06.2020
                  // Wird gebraucht, wenn Daten exportiert werden,
                  // die der Kunde in sein System einlesen will.
                  EigeneParameterName : Boolean;
                  // Reserve neu berechnen
                  Reserve1   : array[1..20
                                        - SizeOf(byte) // PBSprache
                                        - SizeOf(Boolean) // EinXML
                                        - SizeOf(Boolean) // PB_PerFTP
                                        - SizeOf(Boolean) // AutoXML
                                        - SizeOf(Boolean) // Heristo
                                        - SizeOf(Boolean) // Probenbezeichnung1_In_PB_PDF
                                        - SizeOf(Boolean) // ExportToExcel
                                        - SizeOf(Boolean) // EigeneParameter
                                        - SizeOf(byte)    // ParaFixPreisNr
                                        - SizeOf(Boolean) // KeineGedruckteRg
                                        - SizeOf(Boolean) // EigeneParameterName
//                                        - SizeOf(Boolean) // AutoUnterschriftAufGedrucktePB
                                        ] of AnsiChar;
//                  Reserve1   : char20;
                  RgLand     : char20;
                  BeLand     : char20;
                  LiLand     : char20;
                  UmstId     : char20;
                  FaktuNotizen :  TFaktuNotizenArray;
                  PruefberichtNotizen : TPruefberichtNotizenArray;
                  ProbeneingangNotizen : TProbeneingangNotizenArray;
                  BinKuLiNr  : char16;
                  Zusatz2    : char40;
                  Deaktiviert: byte;    // ab 14.11.2005 Wunsch von Antje
                  PollenInfoDatum : TTag; // ab 11.07.2006
                  PBstempeln   : byte;      // ab 19.07.2006 Fr. Richards
                  KKuerzel     : char30;   // ab 04.11.06 bei Kunden
                  KStrasse     : char40;
                  BerichtPdfEmail : TBerichtPdfEmailArray;
                  PbPdfStattPi : byte;    // ab 12.03.08
                  UmstIdAltern : char40; // ab 02.09.08
                  LetztesAusgabeDatum : TTag;
                  Vermittler   : integer;  // ab 12.04.2010
                  KeinAi       : byte;     // ab 11.04.2011
                  FaktuNotizen2: TFaktuNotizen2Array;
                  PaNotizen    : TPaNotizenArray;
                  PIistPAKz    : Byte; //MD 13.10.2011 F�r jede PI eine PA erzeugen
//MD 18.10.2011 Beginn
                  AnaUnterAuftr: TAnaUnterAuftrArray;
//MD 18.10.2011 Ende
                  Partner      : Byte; //MD 01.11.2011 Merker nur f�r Lieferanten, Ist es ein Partnerlabor
                  ProbLagerZeit: word; //MD 01.12.2011 vereinbarte Probenlagerzeit
                  ABeMail      : char200;  //MD 16.08.2012
                  RGeMail      : char200;  //MD 16.08.2012
                  RabattProzent_Neu : Real; //MD 29.08.2012
                  KundeInformiert: Char20;  //MD 04.12.2013
                  InterCompanyKz : byte;    // 13.12.2013
                  //Reserve      : array [9988..10000] of byte;   //MD 13.10.2010 //MD 18.10.2011 //MD 01.11.2011 //MD 01.12.2011 //MD 16.08.2012 // 04.12.2013 // 13.12.2013
                  CreateUser   :word; //KAF 27.05.2015
                  CreateDate   :TTag; //KAF 27.05.2015
                  UpdateUser   :word; //KAF 27.05.2015
                  UpdateDate   :TTag; //KAF 27.05.2015
                  FibuKuNr     : integer; //ES 20.06.2016
                  //XF 23.01.2017 --> Keine Reserve mehr :(
                  //Reserve      : array [10000..10000] of byte;   //MD 13.10.2010 //MD 18.10.2011 //MD 01.11.2011 //MD 01.12.2011 //MD 16.08.2012 // 04.12.2013 // 13.12.2013 //KAF 27.05.2015 //ES 20.06.2016
                  RechZeit_u_koPBn : byte; //XF 23.01.2017 // Dieses Feld hat 2 Bedeutungen
                  {
                    - �RechnungsZeit� und �kein original PB n�tig�
                    - �RechnungsZeit� : 0,5 = T�glich;
                                        1,6 = Mitte des Monats;
                                        2,7 = Ende des Monats;
                    - �kein original PB n�tig� 0..4 = PB original drucken n�tig;
                                               5..9 = PB original nicht n�tig. Es gilt als PDF;
                  }
                end;

//MD 20.03.2012 begin
  TLadisMesswerte = record
     Eingetragen  : byte; // 1=ja 2=n.a.
     Ergebnis     : byte; // 0=offen,1-3 ggr
     FixListItem  : word;
     VarListItem  : word;
     WerListItem  : word;
     Wert         : real;   // auch 0 m�glich
     EnAltMeth    : byte;         //MD 06.11.2012
     Reserve : array [2..4] of byte; //MD 06.11.2012 war 1..4
  end;       // je 20 Bytes

  TLadisBestGrenzen = record
    MinWertGruen : real;  // neu ab 10.09.04
    MaxWertGruen : real;  // ehemals Sollwert
    MinWertGelb  : real;
    MaxWertGelb  : real;
    MaxWertNn    : real;  // von 0 - xx wird n.n. ausgegeben
    MaxWertNb    : real;  // von 0 - xx wird n.b. ausgegeben
    Einheit      : char20;
    dp           : byte;
    Eingetragen  : byte;  //MD 20.03.2012
  end;    //70 Byte


  PruefType  = record             // ein Pr�fauftrag in Datei mit Nr = Art
                  PiDat          : TTag;
                  PiLfd          : word;     // bis zu 3 Stellen
                  ULfd           : byte;     // Zeiger in Pruefauftragtabelle in der Probe
                  PbDat          : TTag;
                  PbLfd          : word;     // bis zu 3 Stellen
                  PbKorrNr       : byte;     // 0=Original, 1=1.Korrektur
                  PaNr           : integer;  // 0=offen, -1=ohne Berechnung, >0=g�ltige Nr.

                  Analyseart     : integer;  // als Kopie der Art aus der Probe
                  UnterschriftNr : word;     // Mitarbeiternummer
                  Status         : byte;     // 0=offen, 1=fertig+offen, 2=zu, 3=korr-alt
                  GesamtErgebnis : byte;     // 0=offen, 1=gr�n,2=gelb,3=rot
                  Akkreditiert   : byte;     // 1=(acc) andrucken, Ergebnis aus Methode+Analysenart
                  Unterauftrag   : byte;     // 0=nein, 1=ja
                  UnterauftragWer: integer;  // 0=nein, Lieferantennummer
                  Beginn : record
                               Wer   : word;
                               Dat   : TTag;
                               Zeit  : TTime;   // Std:Min = Zahl der Minuten
                           end;
                  Ende   : record
                               Wer   : word;
                               Dat   : TTag;
                               Zeit  : TTime;   // Std:Min = Zahl der Minuten
                           end;
                  Beurteilung   : array [1..600] of AnsiChar;  // erweitern auf 600 Zeichen!
                  AbschlussDat  : TTag;        // neues Datum, wann Abschluss/Druckdatum
                  ErfassKz      : word;        // neu ab 30.03.05: Name des Erfassenden
                  KundenAuftrag : char30;
									VersDatum     : TTag;        //MD 25.10.2011 Versanddatum des Probenmaterials bei Unterauftr�gen
                  ErgebnisTextNrArr: array [1..5] of Integer;                   //MD 26.03.2012 Neuordnung des Ergebnistextarrays
                  Historie      : array [1..800] of byte;                       //MD 11.09.2012 Protokollierung, wenn Probe abgeschlossen
                  //XF 16.06.2014 Beginn
                  PBGenehmigung   : record
                               Genehmigt   : byte; // 0=nein, 1=ja
                               Wer   : word;
                               Dat   : TTag;
                               Zeit  : TTime;   // Std:Min = Zahl der Minuten
                           end;
                  PiInLabor   : record
                               Status  : byte;   // 0=Niemals, 1=Ist in Labor, 2=Au�ern Labor
                               WerIn   : word;   // Wer (Benutzer) in Labor tr�gt
                               DatIn   : TTag;   // Wann ist in Labor eingetragen
                               ZeitIn  : TTime;  // Std:Min = Zahl der Minuten
                               WerAus  : word;
                               DatAus  : TTag;
                               ZeitAus : TTime;  // Std:Min = Zahl der Minuten
                           end;
                  //Reserve     : array [801..1604] of byte; //MD 26.03.2012 Reserve und Kommentar zusammengefasst, da "Kommentar" im Programm nicht verwendet wird //MD 10.09.2012

                  StandardTextVerwenden : byte; // MS 21.03.2018
                  POA : Cardinal ; // MS: 31.07.2018 -> Referenz-Pollenanalyse in SQL-DB -> Tabelle "PollenanalyseMst"
                  Reserve     : array [821..1604
                                            - SizeOf(byte)// MS 21.03.2018 -> StandardTextVerwenden
                                            - SizeOf(Cardinal)// MS: 31.07.2018 -> POA
                                      ] of byte; //XF 16.06.2014
                  //XF 16.06.2014 Ende
                  Messwert : array [1..MaxPruefItems] of TLadisMesswerte;
                  BestGrenzen : array [1..MaxPruefItems] of TLadisBestGrenzen;
                  PruefauftragKategorie: TPruefauftragKategorie; // MS 03.04.2020
                  Reserve1     : array [7701..8000
                                        - SizeOf(TPruefauftragKategorie) // MS 03.04.2020
                                       ] of byte; //MD 20.03.2012
                end;                       // 8000 Bytes

  PruefType_Alt  = record             // ein Pr�fauftrag in Datei mit Nr = Art
                  PiDat          : TTag;
                  PiLfd          : word;     // bis zu 3 Stellen
                  ULfd           : byte;     // Zeiger in Pruefauftragtabelle in der Probe
                  PbDat          : TTag;
                  PbLfd          : word;     // bis zu 3 Stellen
                  PbKorrNr       : byte;     // 0=Original, 1=1.Korrektur
                  PaNr           : integer;  // 0=offen, -1=ohne Berechnung, >0=g�ltige Nr.

                  Analyseart     : integer;  // als Kopie der Art aus der Probe
                  UnterschriftNr : word;     // Mitarbeiternummer
                  Status         : byte;     // 0=offen, 1=fertig+offen, 2=zu, 3=korr-alt
                  GesamtErgebnis : byte;     // 0=offen, 1=gr�n,2=gelb,3=rot
                  Akkreditiert   : byte;     // 1=(acc) andrucken, Ergebnis aus Methode+Analysenart
                  Unterauftrag   : byte;     // 0=nein, 1=ja
                  UnterauftragWer: integer;  // 0=nein, Lieferantennummer
                  Beginn : record
                               Wer   : word;
                               Dat   : TTag;
                               Zeit  : TTime;   // Std:Min = Zahl der Minuten
                           end;
                  Ende   : record
                               Wer   : word;
                               Dat   : TTag;
                               Zeit  : TTime;   // Std:Min = Zahl der Minuten
                           end;
                  Beurteilung   : array [1..600] of AnsiChar;  // erweitern auf 600 Zeichen!
                  AbschlussDat  : TTag;        // neues Datum, wann Abschluss/Druckdatum
                  ErfassKz      : word;        // neu ab 30.03.05: Name des Erfassenden
                  KundenAuftrag : char30;
                  ErgebnisTextNr: integer;
                  VersDatum     : TTag;        //MD 25.10.2011 Versanddatum des Probenmaterials bei Unterauftr�gen
                  ErgebnisTextNrArr: array [2..5] of Integer;                   //MD 10.11.2011 Erweiterung max. m�glicher Erg.-Texte
                  Reserve     : array [1..1404] of byte; //MD 25.10.2011 - war [1..1422] //MD 10.11.2011 - war [1..1420]
                  Kommentar   : array [1..200] of AnsiChar;
                  Messwert : array [1..MaxPruefItems] of record
                                                   Eingetragen  : byte; // 1=ja 2=n.a.
                                                   Ergebnis     : byte; // 0=offen,1-3 ggr
                                                   FixListItem  : word;
                                                   VarListItem  : word;
                                                   WerListItem  : word;
                                                   Wert         : real;   // auch 0 m�glich
                                                   Reserve : array [1..4] of byte;
                                               end;       // je 20 Bytes
                end;                       // 3500 Bytes
//MD 20.03.2012 Ende

// MS: 04.06.2020
// Wird derzeit nicht verwendet.
  ProbenTypeAb02042020 = record
//  ProbenType = record
                  PIDat         : TTag;     // Erfassungsdatum des Auftrags
                  PILfd         : word;     // bis zu 4 Stellen
                  KundenNummer0 : integer;  // evtl. als Array [0..2] umfunktionieren
                  KundenNummer1 : integer;
                  KundenNummer2 : integer;
                  KopieNr       : integer;  // beim Archiv-lesen erh�hen
                  StrukturKey   : char11;   // als Suchschl�ssel f�r Struktur
                  Abgeschlossen : byte;     // 0=nein, 1=steckt in Abschlussdatei<PIdat als mj>, 2=deaktiviert
                  Gesamtergebnis: byte;     // 1-3, 0=offen
                  VorlaeufigKz  : byte;     // 02.05.2010 PV statt PI, ohne Pruefauftr�ge
                  PVDat         : TTag;     // merke die ehemaligen PV-Angaben
                  PVLfd         : word;     // bis zu 4 Stellen
                  WDDruckStufe  : Byte;     // Stufe f�r die ein Druck ausgel�st wurde  //MD 17.04.2012
                  PBSprache     : byte;     // war: ARRAY[1..2] of Byte         //MD 17.04.2012      //MD 27.02.2013
                  PruefAuftrag  : array [1..MaxPruefAuftrag] of record  // 30x  statt 24x
                                     Art            : integer;  // Nr der Analyseart, 0=Leersatz
                                     PaNr           : integer;  // wird beim Anlegen vergeben
                                     PBDat          : TTag;
                                     PBLfd          : word;
                                     ULfd           : byte; // eindeutige Nr hochz�hlen, bleibt auch beim Verschieben bestehen
                                     Status         : byte; // 0=offen, 1=fertig+offen 2=zu 3=ung�ltig
                                     PruefErgebnis  : byte; // 0=offen, 1=gr�n,2=gelb,3=rot
                                     Abgesendet     : byte; // 1=Drucker, 2=Fax, 4=eMail
                                     FibuAusgegeben_: byte; // an 1=Fibu 2=Faktu ausgegeben
                                     FuerKunde      : byte; // 0,1,2 s.o.
                                     NachuntersuchNr: byte; // 0=Original, Zeiger in NU-Tabelle
                                     WennDannTabNr  : byte; // 0=Original, Zeiger in WD-Tabelle
                                     TerminDat      : TTag; // 17.07.06
                                     TerminZeit     : TTime;
                                     TempSnr        : integer; // f�r schnelle Zugriffe w�hrend der Arbeit
                                     ABSent         : byte; //MD 30.08.2012 ist f�r diese Anylyseart schon eine AB geschickt worden
                                     StatusLabor    : byte; // 0=nein, 1=Im Labor 2=Aus //XF 16.06.2014
                                     Genehmigt      : byte; // 0=nein, 1=Ja(freigegeben) //XF 27.06.2017
                                     ZusatzPB4KundNr: integer; // KundeNummer der auch PB bekommen darf  //XF 26.09.2017
                                     POA            : Cardinal; // Referenz-Pollenanalyse in SQL-DB -> Tabelle "PollenanalyseMst"
                                     PruefauftragKategorie : TPruefauftragKategorie;
                                     Reserve : array [8..12
                                                         + 500 // MS 03.04.2020
                                                         - SizeOf(Cardinal)// MS: 31.07.2018 POA
                                                         - SizeOf(TPruefauftragKategorie) // MS 03.04.2020
                                                     ] of byte; //XF 27.09.2017 (war 4..12) //XF 27.06.2017(war 3..12)  //XF 16.06.2014 //MD 30.08.2012
                                  end;   // 40 Bytes
                  ErfassKz      : word;     // Personalnummer
                  ProbenEingang : TTag;     // Eingang der "Ware"
                  VerfallDat    : TTag;
                  EingangPer    : word;
                  Verpackung    : word;
                  Anzahl        : char30;
                  Temperatur    : char5;   // Gradzahl
                  Sicherung     : word;
                  Sichtpruefung : char30;
                  Infos         : array [1..200] of byte;
                  Produkt       : char40;
                  Charge1       : char75;
                  Charge2       : char75;
                  Probenentnahme: char30;

                  TerminDat     : TTag;
                  TerminZeit    : TTime;
                  IntFirma      : char20;
                  IntLandKz     : char3;
                  LagerraumKz   : word;  // neu lt. Tabelle f�r Lagertemp + Lagerraum 03.11.2005
                  HerkunftslandKz  : char3;
                  IntKopierGrund   : char100; // freier Text unter Bemerkung
                  NachuntersuchTab : array [1..10] of record  // 10 statt 5
                                         NachAm    : TTag;
                                         TerminDat : TTag;  // Zi.1=eilt, 2=dringend, 3=heutenoch
                                         TerminZeit: TTime;
                                         NachWer   : word;  // Mitarbeiternummer
                                         NachPer   : byte;
                                         Reserve   : array [1..3] of byte;
                                     end;  // 10x 12 = 120
                  WennDannTab : array [1..20] of record
                                         Art : integer;   // Analyseart
                                         //Bemerkung_ : char40;   // Text dazu
                                         WdWer : word;  // sollte der Ausl�sende sein
                                         WdGrp : byte;
                                         WdDat : TTag;
                                         TerminDat : TTag;
                                         TerminZeit : TTime;
                                         Reserve : array [1..7] of byte;
                                end;       // 20x 20 = 400
                  PaBemerkung : array [1..160] of byte;
                  Siegelnummer : char20;
                  ProbLagerZeit: Word;                                          //MD 01.12.2011
                  Historie : array[1..499] of byte;                             //MD 10.09.2012 //MD 13.06.2013 war 1..500
                  DruckKz  : byte;                                              //MD 13.06.2013
                  SPBVers : Byte; //Version f�r Sammelpr�fbericht               //MD 15.04.2013
                  SPB_PAs : array[1..120] of AnsiChar;                          //MD 15.04.2013
                  SPB_Dat: TTag;                                                //MD 15.04.2013
                  SPB_Beurteilung : array [1..2000] of Byte;                    //MD 15.04.2013 //MD 15.07.2013
                  OnHold : byte;                                                //MD 27.09.2013
                  Nachmuster : byte;                                            //MD 27.09.2013
                  VersenderLandKz  : char3;                                     //MD 08.04.2014
                  // MS 15.01.2018 Beginn
                  // Bitweise organisiert. F�r jedes Bit eine Sprache
                  PBSpracheEx : byte;
                  Charge3       : char75;
                  // Reserve neu berechnen
                  Reserve   : array [829..929
                                         + 500 // MS 03.04.2020
                                         - SizeOf(byte) // PBSpracheEx
                                         - SizeOf(char75) // Charge3
                                         ] of AnsiChar;
                  //Reserve : array [829..929] of byte;                           //MD 01.12.2011 //MD 10.09.2012 //MD 15.04.2013 //MD 27.09.2013  //MD 08.04.2014
                  // MS 15.01.2018 Ende
                end;                                  // 5300 Byte
//ProbenTypeAb02042020 = ProbenType;


  TPruefAuftrag = record
     Art            : integer;  // Nr der Analyseart, 0=Leersatz
     PaNr           : integer;  // wird beim Anlegen vergeben
     PBDat          : TTag;
     PBLfd          : word;
     ULfd           : byte; // eindeutige Nr hochz�hlen, bleibt auch beim Verschieben bestehen
     Status         : byte; // 0=offen, 1=fertig+offen 2=zu 3=ung�ltig
     PruefErgebnis  : byte; // 0=offen, 1=gr�n,2=gelb,3=rot
     Abgesendet     : byte; // 1=Drucker, 2=Fax, 4=eMail
     FibuAusgegeben_: byte; // an 1=Fibu 2=Faktu ausgegeben
     FuerKunde      : byte; // 0,1,2 s.o.
     NachuntersuchNr: byte; // 0=Original, Zeiger in NU-Tabelle
     WennDannTabNr  : byte; // 0=Original, Zeiger in WD-Tabelle
     TerminDat      : TTag; // 17.07.06
     TerminZeit     : TTime;
     TempSnr        : integer; // f�r schnelle Zugriffe w�hrend der Arbeit
     ABSent         : byte; //MD 30.08.2012 ist f�r diese Anylyseart schon eine AB geschickt worden
     StatusLabor    : byte; // 0=nein, 1=Im Labor 2=Aus //XF 16.06.2014
     Genehmigt      : byte; // 0=nein, 1=Ja(freigegeben) //XF 27.06.2017
     ZusatzPB4KundNr: integer; // KundeNummer der auch PB bekommen darf  //XF 26.09.2017
     POA            : Cardinal; // Referenz-Pollenanalyse in SQL-DB -> Tabelle "PollenanalyseMst"
     Reserve : array [8..12
                       - SizeOf(Cardinal)// MS: 31.07.2018 POA
                     ] of byte; //XF 27.09.2017 (war 4..12) //XF 27.06.2017(war 3..12)  //XF 16.06.2014 //MD 30.08.2012
  end;
//MD 15.07.2013 Beginn
  PPruefAuftrag = ^TPruefAuftrag;

  ProbenType = record
                  PIDat         : TTag;     // Erfassungsdatum des Auftrags
                  PILfd         : word;     // bis zu 4 Stellen
                  KundenNummer0 : integer;  // evtl. als Array [0..2] umfunktionieren
                  KundenNummer1 : integer;
                  KundenNummer2 : integer;
                  KopieNr       : integer;  // beim Archiv-lesen erh�hen
                  StrukturKey   : char11;   // als Suchschl�ssel f�r Struktur
                  Abgeschlossen : byte;     // 0=nein, 1=steckt in Abschlussdatei<PIdat als mj>, 2=deaktiviert
                  Gesamtergebnis: byte;     // 1-3, 0=offen
                  VorlaeufigKz  : byte;     // 02.05.2010 PV statt PI, ohne Pruefauftr�ge
                  PVDat         : TTag;     // merke die ehemaligen PV-Angaben
                  PVLfd         : word;     // bis zu 4 Stellen
                  WDDruckStufe  : Byte;     // Stufe f�r die ein Druck ausgel�st wurde  //MD 17.04.2012
                  PBSprache     : byte;     // war: ARRAY[1..2] of Byte         //MD 17.04.2012      //MD 27.02.2013
                  PruefAuftrag  : array [1..MaxPruefAuftrag] of TPruefAuftrag;
                  ErfassKz      : word;     // Personalnummer
                  ProbenEingang : TTag;     // Eingang der "Ware"
                  VerfallDat    : TTag;
                  EingangPer    : word;
                  Verpackung    : word;
                  Anzahl        : char30;
                  Temperatur    : char5;   // Gradzahl
                  Sicherung     : word;
                  Sichtpruefung : char30;
                  Infos         : array [1..200] of byte;
                  Produkt       : char40;
                  Charge1       : char75;
                  Charge2       : char75;
                  Probenentnahme: char30;

                  TerminDat     : TTag;
                  TerminZeit    : TTime;
                  IntFirma      : char20;
                  IntLandKz     : char3;
                  LagerraumKz   : word;  // neu lt. Tabelle f�r Lagertemp + Lagerraum 03.11.2005
                  HerkunftslandKz  : char3;
                  IntKopierGrund   : char100; // freier Text unter Bemerkung
                  NachuntersuchTab : array [1..10] of record  // 10 statt 5
                                         NachAm    : TTag;
                                         TerminDat : TTag;  // Zi.1=eilt, 2=dringend, 3=heutenoch
                                         TerminZeit: TTime;
                                         NachWer   : word;  // Mitarbeiternummer
                                         NachPer   : byte;
                                         Reserve   : array [1..3] of byte;
                                     end;  // 10x 12 = 120
                  WennDannTab : array [1..20] of record
                                         Art : integer;   // Analyseart
                                         //Bemerkung_ : char40;   // Text dazu
                                         WdWer : word;  // sollte der Ausl�sende sein
                                         WdGrp : byte;
                                         WdDat : TTag;
                                         TerminDat : TTag;
                                         TerminZeit : TTime;
                                         Reserve : array [1..7] of byte;
                                end;       // 20x 20 = 400
                  PaBemerkung : array [1..160] of byte;
                  Siegelnummer : char20;
                  ProbLagerZeit: Word;                                          //MD 01.12.2011
                  Historie : array[1..499] of byte;                             //MD 10.09.2012 //MD 13.06.2013 war 1..500
                  DruckKz  : byte;                                              //MD 13.06.2013
                  SPBVers : Byte; //Version f�r Sammelpr�fbericht               //MD 15.04.2013
                  SPB_PAs : array[1..120] of AnsiChar;                          //MD 15.04.2013
                  SPB_Dat: TTag;                                                //MD 15.04.2013
                  SPB_Beurteilung : array [1..2000] of Byte;                    //MD 15.04.2013 //MD 15.07.2013
                  OnHold : byte;                                                //MD 27.09.2013
                  Nachmuster : byte;                                            //MD 27.09.2013
                  VersenderLandKz  : char3;                                     //MD 08.04.2014
                  // MS 15.01.2018 Beginn
                  // Bitweise organisiert. F�r jedes Bit eine Sprache
                  PBSpracheEx : byte;
                  Charge3       : char75;
                  // Reserve neu berechnen
                  Reserve   : array [829..929
                                         - SizeOf(byte) // PBSpracheEx
                                         - SizeOf(char75) // Charge3
                                         ] of AnsiChar;
                  //Reserve : array [829..929] of byte;                           //MD 01.12.2011 //MD 10.09.2012 //MD 15.04.2013 //MD 27.09.2013  //MD 08.04.2014
                  // MS 15.01.2018 Ende
                end;                                  // 5300 Byte
	PProbenType = ^ProbenType;

  ProbenType_Alt  = record
                  PIDat         : TTag;     // Erfassungsdatum des Auftrags
                  PILfd         : word;     // bis zu 4 Stellen
                  KundenNummer0 : integer;  // evtl. als Array [0..2] umfunktionieren
                  KundenNummer1 : integer;
                  KundenNummer2 : integer;
                  KopieNr       : integer;  // beim Archiv-lesen erh�hen
                  StrukturKey   : char11;   // als Suchschl�ssel f�r Struktur
                  Abgeschlossen : byte;     // 0=nein, 1=steckt in Abschlussdatei<PIdat als mj>, 2=deaktiviert
                  Gesamtergebnis: byte;     // 1-3, 0=offen
                  VorlaeufigKz  : byte;     // 02.05.2010 PV statt PI, ohne Pruefauftr�ge
                  PVDat         : TTag;     // merke die ehemaligen PV-Angaben
                  PVLfd         : word;     // bis zu 4 Stellen
                  WDDruckStufe  : Byte;     // Stufe f�r die ein Druck ausgel�st wurde  //MD 17.04.2012
                  PBSprache     : byte;     // war: ARRAY[1..2] of Byte         //MD 17.04.2012      //MD 27.02.2013
                  PruefAuftrag  : array [1..MaxPruefAuftrag] of record  // 30x  statt 24x
                                     Art            : integer;  // Nr der Analyseart, 0=Leersatz
                                     PaNr           : integer;  // wird beim Anlegen vergeben
                                     PBDat          : TTag;
                                     PBLfd          : word;
                                     ULfd           : byte; // eindeutige Nr hochz�hlen, bleibt auch beim Verschieben bestehen
                                     Status         : byte; // 0=offen, 1=fertig+offen 2=zu 3=ung�ltig
                                     PruefErgebnis  : byte; // 0=offen, 1=gr�n,2=gelb,3=rot
                                     Abgesendet     : byte; // 1=Drucker, 2=Fax, 4=eMail
                                     FibuAusgegeben_: byte; // an 1=Fibu 2=Faktu ausgegeben
                                     FuerKunde      : byte; // 0,1,2 s.o.
                                     NachuntersuchNr: byte; // 0=Original, Zeiger in NU-Tabelle
                                     WennDannTabNr  : byte; // 0=Original, Zeiger in WD-Tabelle
                                     TerminDat      : TTag; // 17.07.06
                                     TerminZeit     : TTime;
                                     TempSnr        : integer; // f�r schnelle Zugriffe w�hrend der Arbeit
                                     ABSent         : byte; //MD 30.08.2012 ist f�r diese Anylyseart schon eine AB geschickt worden
                                     Reserve : array [2..12] of byte;           //MD 30.08.2012 //XF 26.09.2017 (war 2..12)
                                  end;   // 40 Bytes
                  ErfassKz      : word;     // Personalnummer
                  ProbenEingang : TTag;     // Eingang der "Ware"
                  VerfallDat    : TTag;
                  EingangPer    : word;
                  Verpackung    : word;
                  Anzahl        : char30;
                  Temperatur    : char5;   // Gradzahl
                  Sicherung     : word;
                  Sichtpruefung : char30;
                  Infos         : array [1..200] of byte;
                  Produkt       : char40;
                  Charge1       : char75;
                  Charge2       : char75;
                  Probenentnahme: char30;

                  TerminDat     : TTag;
                  TerminZeit    : TTime;
                  IntFirma      : char20;
                  IntLandKz     : char3;
                  LagerraumKz   : word;  // neu lt. Tabelle f�r Lagertemp + Lagerraum 03.11.2005
                  HerkunftslandKz  : char3;
                  IntKopierGrund   : char100; // freier Text unter Bemerkung
                  NachuntersuchTab : array [1..10] of record  // 10 statt 5
                                         NachAm    : TTag;
                                         TerminDat : TTag;  // Zi.1=eilt, 2=dringend, 3=heutenoch
                                         TerminZeit: TTime;
                                         NachWer   : word;  // Mitarbeiternummer
                                         NachPer   : byte;
                                         Reserve   : array [1..3] of byte;
                                     end;  // 10x 12 = 120
                  WennDannTab : array [1..20] of record
                                         Art : integer;   // Analyseart
                                         //Bemerkung_ : char40;   // Text dazu
                                         WdWer : word;  // sollte der Ausl�sende sein
                                         WdGrp : byte;
                                         WdDat : TTag;
                                         TerminDat : TTag;
                                         TerminZeit : TTime;
                                         Reserve : array [1..7] of byte;
                                end;       // 20x 20 = 400
                  PaBemerkung : array [1..160] of byte;
                  Siegelnummer : char20;
                  ProbLagerZeit: Word;                                          //MD 01.12.2011
                  Historie : array[1..499] of byte;                             //MD 10.09.2012 //MD 13.06.2013 war 1..500
                  DruckKz  : byte;                                              //MD 13.06.2013
                  SPBVers : Byte; //Version f�r Sammelpr�fbericht               //MD 15.04.2013
                  SPB_PAs : array[1..120] of AnsiChar;                          //MD 15.04.2013
                  SPB_Dat: TTag;                                                //MD 15.04.2013
                  SPB_Beurteilung : array [1..200] of Byte;                     //MD 15.04.2013
                  Reserve : array [824..929] of byte;                           //MD 01.12.2011 //MD 10.09.2012 //MD 15.04.2013
                end;                                  // 3500 Byte
//MD 15.07.2013 Ende
  FaktuType   = record
                    PaNr : integer;
                    KuNr : integer;       // nur dieser Kunde
                    PiDat : TTag;         // nur PIs mit diesem Datum
                    FaktuDat : TTag;      // wurde fakturiert oder nicht
                    AnzahlPBs : word;     // beim durchrechnen mitz�hlen f�r Statistik/Liste
                    Endpreis : real;      // Summe der Einzelpreise
                    RechNr  : integer;    // ab 18.04.2004: ReNr aus Fakturierung
                    PaDat : TTag;         // ab 28.11.2005: Datum fuer PA-Ausdruck = Tagesdatum
                    RechArt : Byte;        // MD 13.10.2011: 0= normale Rechnung 1=Proformarechnung
                    Erweiterbar : byte;   // 0=normal, 1=nicht erweiterbar (keine zusaetzlichen Posten mehr moeglich) //ES 22.11.2011
                    Reserve : array [31..50] of byte; // MD 13.10.2011   //ES 22.11.2011
                end;

  TKostenstellen =  array [1..5] of record
     Kostenstelle:integer;
    Anteil : word;
  end;

  TAnalysePreis = array [1..cMaxPreisAnzahl] of real;
  AnalyseType = record
                    Nummer        : integer;  // FF - LLLL - VV : Fil, Lfd, Version FF=0=global
                    AnzahlWerte   : integer;  // bestimmt die Satzl�nge der Datei
                    Oberbegriff   : char30;
                    Kurztext      : char8;
                    Aenderungsdat : TDateTime;
                    LangtextD     : char80;
                    LangtextE     : char80;
                    VkPreis       : TAnalysePreis; // array [1..10] of real;  // f�r sp�ter
                    WerteDarstellung : integer;       // Pr�fbericht Werteblock
                    ErgebnisDarstellung : integer;    // Pr�fbericht Endergebnis

                    Deaktiviert   : byte;               // 0=nein, 1=deakt-D, 2=deakt-Engl.
                    NurEingetrageneWerte : byte;      // 0=ohne, 1=nur eingetragene Werte im PB zeigen
                    AutoSortWert  : byte;              // immer automatisch sortieren, gro�=oben
                    ProbenscheinMitSollwert : byte;   // 0=nein, 1=ja: Min/Max/Soll
                    UntersuchungsDauer : TTime;       // voraussichtliche Dauer
                    Unterauftrag  : byte;              // ab 17.01.04 f�r automatische Vorbelegung
                    Akkreditiert  : byte;              // dto
                    ProbenMenge   : word;              // in Gramm, f�r Preisliste+Angebote
                    WerteDatei    : byte;              // ab 18.02.08 bei 13: 0=Schwermetalle, 1=Pestizide usw
                    AdditionalInfo: byte;            // ab 16.02.08 f�r zus�tzlichen AI mit Reportgrenzen            <
                    LaborGruppe   : word;              // ab 14.02.05 wg. geteilten Probenbegleitschein
                    GueltigAb     : TTag;              // ab 15.02.05 wg. �nderung ab Tag
                    PreislisteSel : char4;             // ab 15.11.07 Buchstaben ABCD, auf welcher Preisl
                    MaxRabatt     : byte;              // ab 25.07.06 z.B. 15% f�r autom.Faktu //MD 28.08.2012
                    Kostenstellen_alt : array [1..3] of record  // ab 24.11.06
                                                      Kostenstelle:integer;
                                                      Anteil : word;
                                                    end;
                    Unterauftragnehmer : char100;   // ab 27.04.07 f�r Probenbegleitschein
                    Einwaage      : array [1..200] of AnsiChar; // ab 04.04.05 f�r Probenbegleitschein
                    Notizen       : array [1..200] of AnsiChar;  // ab 24.09.07 Antje nur zur Info
                    StrukturKey   : array [1..5] of Char11;  // max. 5 Strukturen m�glich
                    AlteNummer    : integer;
                    DauerTage     : byte;       // 09.05.2011
                    StdUAuftrNehmer : integer;  //MD 18.10.2011 Standardunterauftragnehmer f�r div. Auswertungen
                    NeuDat        : TDateTime;         // NeuanlageDatum (8 Byte)
                    NeuWer        : Char4;       //MD 04.04.2012 K�rzel des Neuanlegenden
                    AenderungWer  : Char4;       //MD 04.04.2012 K�rzel des Aendernden
                    BGnichtaufAB  : Byte;        //MD 15.08.2012 Soll die Bestimmungsgrenz NICHT auf die Termin-AB
                    MaxRabatt_    : Real;        //MD 28.08.2012
                    DauerTageMin  : byte;       // XF 16.06.2014
                    ProbenscheinGanzeZeile : byte;   // 0=nein, 1=ja  //XF 07.12.2015
//                    Kostenstellen5 : array [1..5] of record  //ES ab 03.03.2016 an dieser Stelle mit 5 Eintr�gen
//                                                      Kostenstelle:integer;
//                                                      Anteil : word;
//                                                    end;
                    Kostenstellen5 : TKostenstellen;
                    POA_Erlaubt : Boolean; // MS 20.08.2018 Darf oder darf nicht f�r Pollenanalyse verwendet werden.
                    // MS 01.03.2021
                    // Wenn die Analyse in einer Probe verwendet wird, muss ihr ein Wirkstoff zugwiesen werden.
                    WS_Pflicht: Boolean;
                    Reserve : array [963..1000 - Sizeof(Boolean) // POA_Erlaubt
                                               - Sizeof(Boolean) // WS_Pflicht
                                          ] of byte; //MD 18.10.2011 War: 902..1000 //MD 04.04.2012 War: 906..1000 //MD 15.08.2012 War 922..1000 //XF 16.06.2014 War 931..1000 //XF 07.12.2015 War 932..1000 //ES 03.03.2016 War 933..
                    //Reserve : array [933..1000] of byte; //MD 18.10.2011 War: 902..1000 //MD 04.04.2012 War: 906..1000 //MD 15.08.2012 War 922..1000 //XF 16.06.2014 War 931..1000 //XF 07.12.2015 War 932..1000
                    Teil : array [1..MaxPruefItems] of record
                                        BezeichnungD : char40; // auf 40 Stellen erweitern!
                                        BezeichnungE : char40;      // dto
                                        MinWertGruenV : real;  // neu ab 10.09.04
                                        MaxWertGruenV : real;  // ehemals Sollwert
                                        MinWertGelbV : real;
                                        MaxWertGelbV : real;
                                        MaxWertNnV : real;  // von 0 - xx wird n.n. ausgegeben
                                        MaxWertNbV : real;  // von 0 - xx wird n.b. ausgegeben

                                        EinheitV   : char20;
                                                //Methode   : char40;  // soll weg
                                        MethodeNr : integer;
                                                //Verfahren : integer;
                                        FixListeNr : word;
                                        VarListeNr : word;
                                        WerListeNr : word;
                                        Formel    : char6; // f�r Formelauswertung 1+2
                                        NdTextD   : char16; // nd=<2mg/kg  ??
                                        dpV        : byte;   // decimal point, Anzahl Nachkommastellen
                                        AltMethodeNr : integer;                 //MD 05.11.2012
                                        IsBerechnet : byte;   // XF 25.09.2017 // If berechnet then Kein (a) oder (na) Texte in PBs
                                        Reserve   : array [6..19] of byte;      //MD 05.11.2012 war 1..19 // XF 25.09.2017 war 5..19
                                      end;  // je 200 Bytes, 60x200=12000
                end;    // 13000 Bytes
  StrukturType= record
                    Nummer  : integer;
                    Stufe   : byte;   // bis wohin ist IP belegt, 0=oberste Stufe
                    Kennung : char11; // 1+2+2+2+3=10, 5-stufige Hierarchie
                    Kuerzel : char40;
                    KontoInland    : integer;    // neu ab 12.05.2004
                    KontoEgAusland : integer;
                    KontoSoAusland : integer;
                    AutoAuswert    : byte;
                    IP : array [1..5] of byte;  // Baumstruktur Produktzuordnung
                    Punkt   : integer;     // 100 = 1.00, 1.1 = 101, 1.10 = 110
                    Reserve : array [1..22] of byte;
                end;   // 100 Bytes
  ErgebnisType= record
                    Nummer         : integer;
                    Kuerzel        : char40;
                    TextDE         : array [1..3800] of byte;  // 2200 Bytes gr��er
                    Alternativen   : array [1..10] of integer;
                    Reserve        : array [1..116] of byte;
                end;    // 4000 Bytes, verdoppelt am 01.05.04
  ErgTextType= record
                    Nummer         : integer;
                    Kuerzel        : char40;
                    Kennzeichen    : array [1..6] of byte;
                    Textblock      : array [1..3950] of byte;
                end;                                           // 4000 Bytes
  InfoDefType = record
                    EingabeArt  : integer; // 0=Std,1=Min
                    Reserve : array [5..100] of byte;             // Infodef
                end;                                              // 100 Bytes
  InfoBlockType = record
                    KuNr       : integer;
                    dat       : TTag;
                    LfdNr     : byte;   // Blocknummer
                    reserve   : array [1..993] of byte;
                    e : array [1..4000] of byte;
                end;                                              // 5000 Bytes

  TEineAnalyseKombination = array [1..10] of integer;
  TAnalyseKombinationen = array [1..15] of record
                      // Array mit einer Kapazität von 10 für eine Kombination von Analysen
                      e : TEineAnalyseKombination;
                      Reserve : array [1..10] of integer;
                  end;  // 1200 alt800

  // MS 29.09.2020
  TNurKundenArray = array [1..cMaxPaketKunden] of integer;

  PaketType= record
                    Nummer        : integer;
                    Kuerzel       : char40;
                    Aenderungsdat : TDateTime;
                    LangtextD     : array [1..2000] of AnsiChar;
                    LangtextE     : array [1..2000] of AnsiChar;
                    VkPreis       : array [1..10] of real;  // f�r sp�ter
                    Kostenstellen_alt : array [1..3] of record  // ab 24.11.06
                                                      Kostenstelle:integer;
                                                      Anteil : word;
                                                    end;
                    BiodataKoSt   : integer;             // ab 04.08.2009 anders buchen, falls Biodata
                    BiodataKonto  : array [1..3] of integer; // ab 04.08.2009 dto
                    MaxRabatt     : byte;              // ab 25.07.06 z.B. 15% f�r autom.Faktu
//                    NurKunde      : array [1..10] of integer; // 15.02,2011 0=egal, sonst KuNr
//                    Reserve1      : array [1..193] of byte;
                    NurKunde      : TNurKundenArray;
                    Reserve1      : array [1..193
                                           // MS 29.09.2020
                                           // Die bisherigen 10 Integer-Werte der Reserver "zurueckgeben"
                                           + (SizeOf(Integer) * 10)
                                           - SizeOf(TNurKundenArray) // MS 29.09.2020
                                              ] of byte;

                    // Jedes Paket hat ein Array mit einer Kapazität von 15 für die Kombinationen von Analysen,
                    // von denen jedes Element ebenfalls ein Array mit einer Kapazität von 10 für eine Kombination von Analysen hat.
                    // Array mit einer Kapazität von 15 für die Kombinationen von Analysen
                    AnalyseArr15 : TAnalyseKombinationen;
//                    AnalyseArr15  : array [1..15] of record   // von 10 auf 15 erweitert am 10.08.2016 ES
//                                        e : array [1..10] of integer;
//                                        Reserve : array [1..10] of integer;
//                                    end;  // 1200 alt800
                    Kostenstellen : TKostenstellen;
//                    array [1..5] of record  // ab 03.03.2016
//                                                      Kostenstelle:integer;
//                                                      Anteil : word;
//                                                    end;
                    // MS 11.08.2020
                    Aktiv         : Boolean;
                    Reserve       : array [431..800
                                           - SizeOf(Boolean) // MS 11.08.2020 -> Aktiv
                                           ] of byte;
                    //Reserve       : array [1..800] of byte;
                end;                                           // 6000 Bytes
  // aus LaFaktu �bernommen
  ArtikelType = record
                  Nummer         : integer;           // 1 bis 5-stellig
                  Kuerzel        : char20;
                  Bezeichnung    : array [1..300] of AnsiChar;
                  Warengruppe    : word;
                  Lieferant      : integer;
                  VkPreis        : array [1..9] of int64;
                  Einheit        : char10;

                  MwstKz         : byte;
                  GueltigVon     : TTag;
                  GueltigBis     : TTag;
                  Uebersicht     : byte;         // 0=ja, 1=nein in �bersicht zeigen
                  EanCode        : array [1..3] of Char16;
                  Aenderungsdat  : TDateTime;
                  KontoInland    : integer;           // ab 06.05.04 f�r Faktu
                  KontoEgAusland : integer;
                  KontoSoAusland : integer;
                  Kostenstelle   : integer;
                  Reserve    : array [491..500] of byte;
                end;

  AuftragType_Ladis = record
                  Nummer         : integer;
                  RechGut        : char;    // Rech, Gut, Aufbest
                  Kuerzel        : char40;
                  Aenderungsdat  : TDateTime;
                  KuNummer       : integer;
                  KuName1        : char40;
                  KuName2        : char40;
                  KuStrasse      : char40;
                  KuOrt          : char40;
                  KuTelefon      : char20;
                  LiNummer       : integer;
                  LiName1        : char40;
                  LiName2        : char40;
                  LiStrasse      : char40;
                  LiOrt          : char40;
                  LiBemerk       : array [1..80] of AnsiChar;
                  KuLand         : char20;
                  PreisTabelle   : integer;
                  BestellDat     : TTag;
                  BestellName    : char40;
                  BestellZeichen : char20;
                  UnserZeichen   : char20;
                  Termin         : char20;
                  Fusstext       : array [1..500] of AnsiChar;
                  RechnungFlag   : integer;
                  RechDat        : TTag;
                  RechnungNummer : char20;  // aufbereitet aus AuftragNr = identisch
                  RechnungNetto  : array [0..3] of int64;
                  RechnungMwst   : array [1..3] of int64;
                  RechnungBrutto : array [1..3] of int64;
                  RechnungMwstSatz: array [1..3] of real;  // wird bei Erstellung belegt
                  Endbetrag      : int64;
                  SkontoTage     : word;
                  SkontoProzent  : real;
                  NettoTage      : word;
                  SkontoZiel     : TTag;
                  SkontoAbzug    : int64;
                  NettoZiel      : TTag;
                  Erledigt       : byte;
                  FibuFertig     : byte;    // 0=nein, 1=fertig, 2=erledigt
                  KuName3        : char40;  // ge�. f�r 2.Zusatz 06.09.06
                  Sprache        : byte;    // 0=deutsch, 1=englisch
                  MwstKz         : byte;    // 0=ohne, 1=mit
                  PaList         : array [1..20] of integer; // Liste der PA-Nr.
                  UmstId         : char20;
                  AltRgKopf      : byte;  // 0=normal, 1=2.Kopf
                  KuTelefax      : char20;
                  Reserve    : array [1435..1500] of byte;
                end;
  AuftragPostenType_Ladis=record
                  LaNummer       : integer;
                  Bezeichnung    : char80;
                  Menge          : real;
                  Einzelpreis    : real;
                  RabattPreis    : int64;
                  GesamtNetto    : int64;
                  MwstKz         : byte;
                  GesamtBrutto   : int64;
                  Einheit        : char10;
                  BemerkungKennz : integer;  // z.B. wird nachgeliefert
                  RabattProzent  : byte;     // zwischen 0 und 100
                  LOQ_Unit       : char20;   //MD 03.08.2012
                  Bold           : byte;     //MD 07.06.2013
                  Reserve    : array [142..200] of byte; //MD 03.08.2012 //MD 07.06.2013
                end;


  AuftragType= record
                  Nummer         : integer;
                  RechGut        : achar;    // Rech, Gut, Aufbest, P=Proforma
                  Kuerzel        : char40;
                  Aenderungsdat  : TDateTime;
                  KuNummer       : integer;
                  KuName1        : char40;
                  KuName2        : char40;
                  KuStrasse      : char40;
                  KuOrt          : char40;
                  KuTelefon      : char20;
                  LiNummer       : integer;
                  LiName1        : char40;
                  LiName2        : char40;
                  LiStrasse      : char40;
                  LiOrt          : char40;
                  LiBemerk       : array [1..80] of achar;
                  KuLand         : char20;
                  PreisTabelle   : integer;
                  BestellDat     : TTag;
                  BestellName    : char40;
                  BestellZeichen : char20;
                  UnserZeichen   : char20;
                  Termin         : char20;
                  Fusstext       : array [1..500] of achar;
                  RechnungFlag   : integer;
                  RechDat        : TTag;
                  RechnungNummer : char20;  // aufbereitet aus AuftragNr = identisch
                  RechnungNetto  : array [0..3] of int64;
                  RechnungMwst   : array [1..3] of int64;
                  RechnungBrutto : array [1..3] of int64;
                  RechnungMwstSatz: array [1..3] of real;  // wird bei Erstellung belegt
                  Endbetrag      : int64;
                  SkontoTage     : word;
                  SkontoProzent  : real;
                  NettoTage      : word;
                  SkontoZiel     : TTag;
                  SkontoAbzug    : int64;
                  NettoZiel      : TTag;
                  Erledigt       : byte;
                  FibuFertig     : byte;    // 0=nein, 1=fertig, 2=erledigt
                  KuName3        : char40;  // ge�. f�r 2.Zusatz 06.09.06
                  Sprache        : byte;    // 0=deutsch, 1=englisch
                  MwstKz         : byte;    // 0=ohne, 1=mit
                  PaList         : array [1..20] of integer; // Liste der PA-Nr.
                  UmstId         : char20;
                  AltRgKopf      : byte;  // 0=normal, 1=2.Kopf
                  LeistVonDat    : TTag;  // 27.02.2009 mit Leistungszeitraum
                  LeistBisDat    : TTag;
                  UsdEurKurs     : real;  // 24.08.2011 Kz f�r Rg in US-$
                  UsdEndbetrag   : int64;
                  SammelKz       : byte;  // 1=Sammelrechnung enth�lt Proforma-Rechnungen
                  SammelRgNr     : integer; // wird in Proforma-Rg belegt, wenn Sammelrechnung geschrieben ist

                  PaList2        : array [21..30] of integer; // Liste der PA-Nr. 2.Teil ab 16.03.2015
                  UsdArt         : byte;  // 0=USD, 1=CAD  27.08.2019 neu
                  KeinePapierRg  : byte;  // 0=ok, 1=nicht drucken
                  Reserve    : array [1490..1500] of byte;
                  LogIdErfassung : integer;  // 28.01.2016 Ersterfasser hier merken
                  LogIdDrucken   : integer;  // 28.01.2016 Ersten Druck hier merken
                end;

   LafaktuAuftragPostenType = record
    LaNummer: Integer;
    Bezeichnung: array [1 .. 60] of achar;
    Menge: real;
    Einzelpreis: real;
    RabattPreis: int64;
    GesamtNetto: int64;
    MwstKz: byte;
    GesamtBrutto: int64;
    Einheit: char10;
    BemerkungKennz: Integer; // z.B. wird nachgeliefert
    RabattProzentAlt: byte; // zwischen 0 und 100
    BiodataArbeit_: byte; // 04.08.2009 1=Biodata nicht mehr ab 2011
    PaketFlag: byte; // 26.03.2010 1=Paket statt Analyse
    StrukturKey: char11; // 07.01.2011 zur Kontobestimmung
    EinzelUsd: real; // 24.08.2011 für Rg in US-$
    GesamtUsd: int64;
    RabattProzentNeu: real; // 17.08.2012 MD einbauen, lazy-convert
    Bold           : byte;     //MD 07.06.2013
    StatusTest     : byte;     //XF 17.10.2014
    Reserve: array [158 .. 200
                    - SizeOf(byte) //Bold
                    - SizeOf(byte) // StatusTest
                   ] of byte;
  end;


   AuftragPostenType=record
                  LaNummer       : integer;
                  // MS 13.12.2018 Beginn
                  //Bezeichnung    : array [1..60] of achar;
                  Bezeichnung    : array [1..(60+12)] of achar;
                  // MS 13.12.2018 Ende
                  Menge          : real;
                  Einzelpreis    : real;
                  RabattPreis    : int64;
                  GesamtNetto    : int64;
                  MwstKz         : byte;
                  GesamtBrutto   : int64;
                  Einheit        : char10;
                  BemerkungKennz : integer;  // z.B. wird nachgeliefert
                  RabattProzentAlt: byte;     // zwischen 0 und 100
                  BiodataArbeit_ : byte;     // 04.08.2009 1=Biodata nicht mehr ab 2011
                  PaketFlag      : byte;     // 26.03.2010 1=Paket statt Analyse
                  StrukturKey    : char11;   // 07.01.2011 zur Kontobestimmung
                  EinzelUsd      : real;     // 24.08.2011 f�r Rg in US-$
                  GesamtUsd      : int64;
                  LOQ_Unit       : char20; //MD 03.08.2012
                  RabattProzentNeu: real; // 17.08.2012 MD einbauen, lazy-convert
                  Bold           : byte;     //MD 07.06.2013
                  StatusTest     : byte;     //XF 17.10.2014
                  Reserve    : array [180..200
                                      -12 // MS 13.12.2018 -> Bezeichnung
                                     ] of byte; //MD 07.06.2013
                end;

  // MS 21.09.2022
  // Wurde von Herr Suhling per Mail am 21.09.2022 gesendet
  AuftragType_LaFaktu= record
                  Nummer         : integer;
                  RechGut        : achar;    // Rech, Gut, Aufbest, P=Proforma
                  Kuerzel        : char40;
                  Aenderungsdat  : TDateTime;
                  KuNummer       : integer;
                  KuName1        : char40;
                  KuName2        : char40;
                  KuStrasse      : char40;
                  KuOrt          : char40;
                  KuTelefon      : char20;
                  LiNummer       : integer;
                  LiName1        : char40;
                  LiName2        : char40;
                  LiStrasse      : char40;
                  LiOrt          : char40;
                  LiBemerk       : array [1..80] of achar;
                  KuLand         : char20;
                  PreisTabelle   : integer;
                  BestellDat     : TTag;
                  BestellName    : char40;
                  BestellZeichen : char20;
                  UnserZeichen   : char20;
                  Termin         : char20;
                  Fusstext       : array [1..500] of achar;
                  RechnungFlag   : integer;
                  RechDat        : TTag;
                  RechnungNummer : char20;  // aufbereitet aus AuftragNr = identisch
                  RechnungNetto  : array [0..3] of int64;
                  RechnungMwst   : array [1..3] of int64;
                  RechnungBrutto : array [1..3] of int64;
                  RechnungMwstSatz: array [1..3] of real;  // wird bei Erstellung belegt
                  Endbetrag      : int64;
                  SkontoTage     : word;
                  SkontoProzent  : real;
                  NettoTage      : word;
                  SkontoZiel     : TTag;
                  SkontoAbzug    : int64;
                  NettoZiel      : TTag;
                  Erledigt       : byte;
                  FibuFertig     : byte;    // 0=nein, 1=fertig, 2=erledigt
                  KuName3        : char40;  // geä. für 2.Zusatz 06.09.06
                  Sprache        : byte;    // 0=deutsch, 1=englisch
                  MwstKz         : byte;    // 0=ohne, 1=mit
                  PaList1        : array [1..20] of integer; // Liste der PA-Nr.
                  UmstId         : char20;
                  AltRgKopf      : byte;  // 0=normal, 1=2.Kopf
                  LeistVonDat    : TTag;  // 27.02.2009 mit Leistungszeitraum
                  LeistBisDat    : TTag;
                  UsdEurKurs_     : real;  // 24.08.2011 Kz für Rg in US-$
                  UsdEndbetrag   : int64;
                  SammelKz       : byte;  // 1=Sammelrechnung enthält Proforma-Rechnungen
                  SammelRgNr     : integer; // wird in Proforma-Rg belegt, wenn Sammelrechnung geschrieben ist
                  PaList2        : array [21..30] of integer; // Liste der PA-Nr. 2.Teil ab 16.03.2015
                  UsdArt         : byte;  // 0=USD, 1=CAD  27.08.2019 neu
                  KeinePapierRg  : byte;  // 0=ok, 1=nicht drucken
                  Reserve    : array [1490..1500] of byte;
                  LogIdErfassung : integer;  // 28.01.2016 Ersterfasser hier merken
                  LogIdDrucken   : integer;  // 28.01.2016 Ersten Druck hier merken
                end;   // 1500 Bytes

  // MS 21.09.2022
  // Wurde von Herr Suhling per Mail am 21.09.2022 gesendet
  AuftragPostenType_LaFaktu=record
                  LaNummer       : integer;
                  Bezeichnung    : array [1..60] of achar;
                  Menge          : real;
                  Einzelpreis    : real;
                  RabattPreis    : int64;
                  GesamtNetto    : int64;
                  MwstKz         : byte;
                  GesamtBrutto   : int64;
                  Einheit        : char10;
                  BemerkungKennz : integer;  // z.B. wird nachgeliefert
                  RabattProzentAlt: byte;     // zwischen 0 und 100
                  BiodataArbeit_ : byte;     // 04.08.2009 1=Biodata nicht mehr ab 2011
                  PaketFlag      : byte;     // 26.03.2010 1=Paket statt Analyse
                  StrukturKey    : char11;   // 07.01.2011 zur Kontobestimmung
                  EinzelUsd      : real;     // 24.08.2011 für Rg in US-$
                  GesamtUsd      : int64;
                  RabattProzentNeu: real; // 17.08.2012 MD einbauen, lazy-convert
                  Reserve    : array [158..200] of byte;
                end;



   AuftragPostenOrgType=record
                  LaNummer       : integer;
                  // MS 13.12.2018 Beginn
                  Bezeichnung    : array [1..(60)] of achar;
                  Menge          : real;
                  Einzelpreis    : real;
                  RabattPreis    : int64;
                  GesamtNetto    : int64;
                  MwstKz         : byte;
                  GesamtBrutto   : int64;
                  Einheit        : char10;
                  BemerkungKennz : integer;  // z.B. wird nachgeliefert
                  RabattProzentAlt: byte;     // zwischen 0 und 100
                  BiodataArbeit_ : byte;     // 04.08.2009 1=Biodata nicht mehr ab 2011
                  PaketFlag      : byte;     // 26.03.2010 1=Paket statt Analyse
                  StrukturKey    : char11;   // 07.01.2011 zur Kontobestimmung
                  EinzelUsd      : real;     // 24.08.2011 f�r Rg in US-$
                  GesamtUsd      : int64;
                  LOQ_Unit       : char20; //MD 03.08.2012
                  RabattProzentNeu: real; // 17.08.2012 MD einbauen, lazy-convert
                  Bold           : byte;     //MD 07.06.2013
                  StatusTest     : byte;     //XF 17.10.2014
                  Reserve    : array [180..200] of byte; //MD 07.06.2013
                end;


 AngebotType = record
                  Nummer         : integer;
                  Kuerzel        : char40;
                  Aenderungsdat  : TDateTime;
                  KuNummer       : integer;
                  KuName1        : char40;
                  KuName2        : char40;
                  KuName3        : char40;  // ge�. f�r 2.Zusatz 06.09.06
                  KuStrasse      : char40;
                  KuOrt          : char40;
                  KuTelefon      : char20;
                  KuLand         : char20;
                  PreisTabelle   : integer;
                  BestellDat     : TTag;
                  Kopftext       : array [1..2000] of AChar;
                  Fusstext       : array [1..2000] of AChar;
                  ErfasstVon     : array [1..200] of AChar;
                  RechnungFlag   : integer;
                  RechDat        : TTag;
                  RechnungNummer : char20;  // aufbereitet aus AuftragNr = identisch
                  Sprache        : byte;    // 0=deutsch, 1=englisch
                  MwstKz         : byte;    // 0=ohne, 1=mit
                  AltRgKopf      : byte;  // 0=normal, 1=2.Kopf
                  ErfassKuerzel  : char2; // bei Angebotsnummer verwenden
                  ErfassNr       : integer; // 21.06.2011 f�r Angebotsunterschrift
                  Reserve    : array [1421..1500] of byte;
                end;

  AngebotPostenType=record
                  LaNummer       : integer;         // Analysenart
                  Bezeichnung    : array [1..60] of AChar;
                  Bestimmgrenze  : char20;
                  Menge          : real;  // ben�tigte Probenmenge in gramm
                  Einzelpreis    : integer;
                  Endpreis       : integer;
                  RabattProzent  : byte;     // zwischen 0 und 100
                  MwstKz         : byte;
                  KennzFett      : byte;
                  KennzNeu       : byte;
                  Listenpreis    : integer;
                  Anzahl         : integer; // Zahl der Proben ab 29.02.08
                  Reserve    : array [113..200] of byte;
                end;

// gemeinsam f�r alle Programme
  ZugriffType = record
                  Nummer          : integer;         // 8-stellig
                  AenderungsDat   : TDateTime;       // 8byte letzte �nderung
                  Kuerzel         : char4;           // f�r Listeneintr�ge
                  Kurzname        : char20;          // f�r �bersichten, z.B. Vorname
                  Vorname         : char30;
                  Nachname        : char30;
                  Strasse         : char30;
                  Plz             : char6;
                  Ort             : char30;
                  Telefon         : char20;
                  Telefax         : char20;
                  Handy           : char20;
                  Email           : char60;
                  Eintritt        : TTag;
                  Austritt        : TTag;
                  Selektion       : char8;
                  PersonalFoto    : char40;     // Dateiname
                  Kennwort        : char10;     // verschl�sselt gespeichert
                  UnterschriftDatei: char40;     // Dateiname
                  Laborleiter     : byte; // 0=nicht eingestellt, 1=Laborleiter, 2=Laborfachkraft, 3=hiwi
                  TaetigkeitKz    : byte; // 0=nicht eingestellt,
                  PersonalNummer  : integer;
                  Erlaubt         : array [1..100] of byte;  // bitmap f�r isset(programmteil,...)
                  Funktion        : char60;
                  Bemerkung       : array [1..200] of byte;
                  FunktionE       : char60;  // 21.06.2011
                  Laborant        : Byte;    //1=arbeitet im Labor              //MD 18.01.2012
                  Reserve : array [1..189] of byte; // 1000 Byte  war 190       //MD 18.01.2012
                end;
  MethodeType = record
                  Nummer     : integer;
                  Bezeichnung: char40;
                  Methode    : char20;
                  VerfahrenD : char80;
                  VerfahrenE : char80;
                  Aenderungsdat : TDateTime;
                  AccNac     : byte;   // 0=nac, 1=acc
                  fixiert    : byte;  // 1=ja, fixiert
                  Selektion  : char8;
                  Reserve    : array [243..400] of byte;
                end;

  ParaFixType = record
                  Nummer     : integer;
                  TextD      : char40;
                  TextE      : char40;
                  Preis      : integer;
                  Methode    : integer;  // �ber eigene Verwaltung
                  deaktiviert: byte;     // 1=nicht mehr anzeigen in �bersichten
                  rwFlag     : byte;     // 1=fest, nicht mehr �nderbar
                  Vorgaben   : record
                                 MinWertGruen : real;  // neu ab 10.09.04
                                 MaxWertGruen : real;  // ehemals Sollwert
                                 MinWertGelb  : real;
                                 MaxWertGelb  : real;
                                 MaxWertNn    : real;  // von 0 - xx wird n.n. ausgegeben
                                 MaxWertNb    : real;  // von 0 - xx wird n.b. ausgegeben
                                 Einheit      : char20;
                                 dp           : byte;
                                 Reserve      : byte;
                               end;  // 70
                  PBFlag     : Byte;                                            //MD 04.01.2012 wenn gesetzt wird der Parameter nicht auf PB gedruckt
                  AltMethodeNr: integer;                                        //MD 06.11.2012
                  // MS 17.12.2020
                  Preis2     : integer;
                  Reserve    : array [170..200
                                      // MS 17.12.2020
                                      // Preis2
                                      - SizeOf(integer)
                                     ] of byte;                        //MD 06.11.2012 war : array [166..200] of byte
                end;  // 200 Bytes
//MD 17.10.2012 Beginn
  ParaVarType = record
                  Nummer     : integer;
                  TextD      : array [1..800] of ansichar;
                  TextE      : array [1..800] of ansichar;
                  deaktiviert: byte;     // 1=nicht mehr anzeigen in �bersichten
                  rwFlag     : byte;     // 1=fest, nicht mehr �nderbar
                  Reserve    : array [1607..2000] of byte;
                end;  // 2000 Bytes
  ParaVarType_Alt = record
                  Nummer     : integer;
                  TextD      : char40;
                  TextE      : char40;
                  deaktiviert: byte;     // 1=nicht mehr anzeigen in �bersichten
                  rwFlag     : byte;     // 1=fest, nicht mehr �nderbar
                  Reserve    : array [87..100] of byte;
                end;  // 100 Bytes
//MD 17.10.2012 Ende
//MD 12.10.2012 Beginn
  ParaWerType_Alt = record
                  Nummer     : integer;
                  TextD      : char40;
                  TextE      : char40;
                  deaktiviert: byte;     // 1=nicht mehr anzeigen in �bersichten
                  rwFlag     : byte;     // 1=fest, nicht mehr �nderbar
                  ZusWert    : Byte;                                            //MD 30.11.2011
                  Reserve    : array [88..100] of byte;                         //MD 30.11.2011
                end;  // 100 Bytes
  ParaWerType = record
                  Nummer     : integer;
                  TextD      : array [1..800] of ansichar;
                  TextE      : array [1..800] of ansichar;
                  deaktiviert: byte;     // 1=nicht mehr anzeigen in �bersichten
                  rwFlag     : byte;     // 1=fest, nicht mehr �nderbar
                  ZusWert    : Byte;                                            //MD 30.11.2011
                  Reserve    : array [1608..2000] of byte;
                end;  // 2000 Bytes
//MD 12.10.2012 Ende
  ZusatzTextType = record
                  Nummer     : integer;
                  TextD      : char80;
                  TextE      : char80;
                  deaktiviert: byte;     // 1=nicht mehr anzeigen in �bersichten
                  rwFlag     : byte;     // 1=fest, nicht mehr �nderbar
                  Reserve    : array [167..200] of byte;
                end;  // 100 Bytes

  //
  PruefArrayType    = array [1..MaxPruefAuftrag] of PruefType;
  AnalyseArrayType  = array [1..MaxPruefAuftrag] of AnalyseType;
  PPruefArrayType   = ^PruefArrayType;
  PAnalyseArrayType = ^AnalyseArrayType;
  PruefArraySatznrType = array [1..MaxPruefAuftrag] of integer;
  //MD 30.07.2012 Beginn
  ParamFeldType     = array [1..MaxPruefItems] of record
                                                    ParameterD: Char40;
                                                    ParameterE: Char40;
                                                    LOQ:        real;
                                                    LOD:        real;
                                                    Einheit:    Char20;
                                                  end;
  //MD 30.07.2012 Ende

  TLoadProbeProc = procedure(Nr : integer; var Satz : ProbenType);
  TIntegerList = TList<Integer>;

const
  izuLagerraum     = 1;
  izuVermittler    = 2;
  izuLaborbereich  = 3;
  izuPruefleiter   = 4;
  izuHerkunftsland = 5;
  izuVerpackung    = 6;
  izuSicherung     = 7;
  izuTransporteur  = 8;
  izuNuAngefordert = 9;

implementation
{s. d. g.}

//constructor TLadisMessage.CreateLadisMessage(const aMsgTxt : string; aInfoListF : TInfoListF);
//begin
//  inherited Create;
//  prpMessageText := aMsgTxt;
//  FInfoList := aInfoListF;
//end;


end.
