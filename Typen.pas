{ i. i. }
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 16.03.2011
  Stand  : 16.03.2011
  alle Typ-Definitionen f�r gemeinsame Nutzung in LaDIS und LaFaktu und LaBest
  wird in jeder anderen Unit in uses aufgenommen }

// Historie:
// MD 13.10.2011 Profroma-Rechnung f�r Netto etc.
// MD 18.10.2011 Unterauftragnehmer
// ES 22.11.2011 abschlie�en von PA-Nr.
// MD 01.12.2011 Verl�ngerte Probenlagerzeit
// MD 04.01.2012 Flagge, die anzeigt, ob ein Parameter auf dem Pr�fbericht gedruckt werden soll
// MD 20.03.2012 PruefType um Bestimmungsgrenzen erweitert
// MD 03.08.2012 AuftragsPosten_Type um Bestimmungsgrenzen erweitert
// MD 15.08.2012 AnalyseType um Feld BGnichtaufAB (Soll die Bestimmungsgrenz NICHT auf die Termin-AB) erweitert
// MD 28.08.2012 Rabatt negativ und als Kommazahl
// MD 27.09.2012 Konstante "crlf"
// MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
// MD 17.10.2012 Erweiterung der "Variablen Parameter" von 40 auf 800 Zeichen
// MD 06.11.2012 Auswahlm�glichkeit einer alternativen Methode auf dem Pr�fbericht
// MD 07.06.2013 Fettdruck in Auftragsbest�tigungsposten erm�glichen
// MD 13.06.2013 Kennzeichnen f�r gedruckt Begleitpapiere
// MD 11.09.2013 FTP- verzeichnis f�r Kundenauswertungem
// MD 27.09.2013 Kenzeichen "OnHold" und "Nachmuster" im Probendatensatz eingef�hrt
// MD 03.12.2013 Feld Land aus Kundenstamm entfallen
// MD 04.12.2013 Feld "KundeInformiert" im Kundenstamm als Infofeld ohne Steuerungsfunktion
// MD 08.04.2014 Einf�hrung des VersenderLandKz f�r Liste Veterin�ramt
// KAF 27.05.2015 Added fields (CreateUser, CreateDate, UpdateUser, UpdateDate) to KundenType: who and when created or updated.
// KAF 11.06.2015 Record for FIXPRM_MIBI.TXT
// XF 07.12.2015 Neues Feld �ProbenscheinGanzeZeile� bei Analysen Typen
// XF 25.09.2017 Neues Feld �IsBerechnet� bei �Analysen --> Teil�
// XF 27.09.2017 Neues Feld �ZusatzPB4KundNr� bei �Proben --> Pruefauftrag�
// MS 10.03.2020 Neues Massge-Konstante "cOnExportForNevisExcel"
// MS 03.04.2020
// ProbenType erweitert.
// Das Feld PruefauftragKategorie vom Typ TPruefauftragKategorie ist hinzugekommen.
// Reserve +500 da  des sneu Feld nicht mehr passte.
// Das Feld PruefauftragKategorie wurd auch im PruefType eingebaut.
// Hier war kein Struktur-Erweiterung nötig.

unit Typen;

interface

uses
  Windows, Graphics, Messages, Classes, Sysutils, Vcl.Grids,
  System.Generics.Collections;

const
  MaxPruefAuftrag = 30;
  MaxPruefItems = 60;
  crlf = #13#10; // MD 27.09.2012

  cMsgInfo = WM_USER + 1000; // MS 20.11.2017
  cOnAfterShow = cMsgInfo + 1; // MS 13.12.2017
  cDataSend = cOnAfterShow + 1; // MS 22.12.2017
  cUniLabRefresh = cDataSend + 1; // MS 04.01.2018
  cUniLabSetData = cUniLabRefresh + 1; // MS 11.01.2018
  cOnAfterExit = cUniLabSetData + 1; // MS 19.03.2018
  cOnPB_DataSent = cOnAfterExit + 1; // MS 21.02.2019
  cOnPB_Fehler = cOnPB_DataSent + 1; // MS 06.03.2019
  cOnHeristo_DataSent = cOnPB_Fehler + 1; // MS 13.06.2019
  cOnHeristoKonfigClosed = cOnHeristo_DataSent + 1; // MS 21.06.2019
  cOnParameterClosed = cOnHeristoKonfigClosed + 1; // MS 21.06.2019
  cExecutedVersand = cOnParameterClosed + 1; // MS 05.08.2019
  cRefreshFilter = cExecutedVersand + 1; // MS 12.09.2019
  cOnParentFormClosed = cRefreshFilter + 1; // MS 13.09.2019
  // MS 10.03.2020
  // Für den Export zur Software mit Name "Nevis"
  // Die Daten werden im Excel-Format gesendet ( *.xls und NICHT als *.csv)!
  // MS 20.04.2020
  // Siehe unten "TExportExcelCheckContext".
  cOnExportForNevisExcel = cOnParentFormClosed + 1; // MS 10.03.2020
  cOnEvalDB_Info = cOnExportForNevisExcel + 1; // MS 25.03.2020
  cOnEvalDB_Call = cOnEvalDB_Info + 1; // MS 31.03.2020
  cOnKundeSelected = cOnEvalDB_Call + 1; // MS 15.04.2020
  cOnExcelParaPruefen = cOnKundeSelected + 1; // MS 16.04.2020
  cOnParaNichtGefunden = cOnExcelParaPruefen + 1; // MS 16.04.2020
  cOnParaSenden = cOnParaNichtGefunden + 1; // MS 25.06.2020
  cOnParaEintragen = cOnParaSenden + 1; // MS 25.06.2020
  cOnPrognoseToDB = cOnParaEintragen + 1; // MS 24.07.2020
  cOnImportAusGLIMS = cOnPrognoseToDB + 1; // MS 03.08.2020
  cOnErrorFromEvalDB = cOnImportAusGLIMS + 1; // MS 04.09.2020
  cOnDatenCheckInfo = cOnErrorFromEvalDB + 1; // MS 21.09.2020
  cOnRefreshMesswertInfo = cOnDatenCheckInfo + 1; // MS 07.10.2020
  cOnExportToGLIMS = cOnRefreshMesswertInfo + 1; // MS 15.10.2020
  cOnShowAnalyse = cOnExportToGLIMS + 1; // MS 09.11.2020
  cOnRefeshAnalyse = cOnShowAnalyse + 1; // MS 10.11.2020
  cOnRefeshPaket = cOnRefeshAnalyse + 1; // MS 11.11.2020
  cOnShowPaket = cOnRefeshPaket + 1; // MS 11.11.2020
  cOnRefeshFixPara = cOnShowPaket + 1; // MS 13.11.2020
  cOnShowFixPara = cOnRefeshFixPara + 1; // MS 13.11.2020
  cOnProgressbar = cOnShowFixPara + 1; // MS 18.12.2020
  cOnPbPdfErzeugt = cOnProgressbar + 1; // MS 21.01.2021
  cOnAfterWirkstoffPosted = cOnPbPdfErzeugt + 1; // MS 04.02.2021
  cOnOrdnerNotExists = cOnAfterWirkstoffPosted + 1; // MS 27.04.2021
  cOnPbOrdnerDone = cOnOrdnerNotExists + 1; // MS 27.04.2021
  cOnSyncOutOrdner = cOnPbOrdnerDone + 1; // MS 29.04.2021
  cOnCheckVersandFormData = cOnSyncOutOrdner + 1; // MS 30.06.2021
  cOnPbVersandInfo = cOnCheckVersandFormData + 1; // MS 21.07.2021
  cOnShowPbVersandFehler = cOnPbVersandInfo + 1; // MS 12.08.2021
  cOnShowProbe = cOnShowPbVersandFehler + 1; // MS 27.08.2021
  cOnPbVersandEmailDoSend = cOnShowProbe + 1; // MS 05.10.2021
  cOnPbVersandEmailIsSent = cOnPbVersandEmailDoSend + 1; // MS 05.10.2021
  cOnPbVersandEmailDontWrite = cOnPbVersandEmailIsSent + 1; // MS 05.10.2021
  cOnPbVersandEmailError = cOnPbVersandEmailDontWrite + 1; // MS 05.10.2021
  cOnCloseLadis = cOnPbVersandEmailError + 1; // MS 12.10.2021

  cErlaubteLager: array [0 .. 2] of string[20] = ('gekühlt', 'gefroren',
    'Raum-Temperatur');
  cStandardTerminTage = 5;
  cMeldenBeiIT = 'Bitte melden Sie dieses der IT!';
  cGlimsImportProtokolle = 'GLIMS-Import-Protokolle';
  // MS 24.02.2021
  // Maximal-Index, des Wertes im Array fuer die Preise. Siehe uPrognose
  cMaxPreisKategorie = 4;
  cWirkstoffDateinameTeilEN = 'List of analytes';
  cWirkstoffDateinameTeilDE = 'Untersuchungsspektrum';
  cExelExtension = 'XLSX';
  cZusatzEmails = 'Zusatz-Emails';

type

  // MS 24.02.2021
  // Bestimmt, ob ein SQL-Where-Parameter partial ("like"), oder die ersten X-Zeichen ,oder genau ("=") passen muss.
  TSqlWhereTyp = (swtGenau, // "= 'abc'"
    swtPartialStart, // "like = 'abc%'"
    swtPartialStartEx,
    // "= Left('abc', 2)"  -> die ersten beiden Zeichen muessen "ab" sein.
    swtLikeAnyWhere); // // "like = '%abc%'";

  TFormularTyp = (ftUnbestimmt,
               ftPruefberichtPDF,
               ftPruefberichtXML,
               ftPruefberichtExcel,
               ftWirkstoff,
               ftBruker,
               ftArfd,
               ftZusatzInfo);

  TInfoTyp = (Ok, Fehler);
  TBelegTyp = (Pruefbericht);

  TOrderPriority = (opyStandard, opyExpress1, opyExpress2, opyProjekt);

const
  cOrderPriority: array [TOrderPriority] of string[10] = ('Standard',
    'Express1', 'Express2', 'Projekt');

type
  TAktion = (akKeine, akPBSgedruckt);
  TAutoCloseQuery = (acqAutoCloseQuery, acqDoNotAutoCloseQuery);
  TSaveAction = (svaNone, svaNeu, svaUeberschrieben);
  TEqualResult = (eqNotEqual, eqEqual, eqNotExists);

const
  cActiveRowBk = clInfoBk;
  cAlternateRowColor = clInactiveBorder;
  cNoSelection: TGridRect = (Left: 0; Top: 0; Right: 0; Bottom: 0);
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

type
  // Reihenfolge nicht �ndern!!
  TSprache = (Deutsch, Englisch, Keine);

const
  // Werte m�ssen eine Zweier-Potenz sein.
  cSprachenBitMasks: array [Low(TSprache) .. High(TSprache)
    ] of Byte = (1, 2, 4);
  // MS 14.03.2018 Ende
  // MS 10.09.2019
  cSpracheKurzText: array [Low(TSprache) .. High(TSprache)
    ] of string = ('DE', 'EN', '');
  cKeineBerechtigung = 'Sie haben keine Berechtigung';
  cZiffern = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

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
type
  TRecordIdentifikation = record
    lfd: Integer;
    snr: Integer;
  end;

type
  TZielTyp = (ztPDF, ztDrucker);
  PBoolean = ^Boolean;
  PInteger = ^integer;
  PByte = ^Byte;
  astring = ansistring;
  ustring = unicodestring;
  PString = ^String;
  TBitmapw = Graphics.TBitmap;
  achar = AnsiChar;
  char2 = array [1 .. 2] of AnsiChar;
  char3 = array [1 .. 3] of AnsiChar;
  char4 = array [1 .. 4] of AnsiChar;
  char5 = array [1 .. 5] of AnsiChar;
  char6 = array [1 .. 6] of AnsiChar;
  char7 = array [1 .. 7] of AnsiChar;
  char8 = array [1 .. 8] of AnsiChar;
  char9 = array [1 .. 9] of AnsiChar;
  char10 = array [1 .. 10] of AnsiChar;
  char11 = array [1 .. 11] of AnsiChar;
  char12 = array [1 .. 12] of AnsiChar;
  char15 = array [1 .. 15] of AnsiChar;
  char16 = array [1 .. 16] of AnsiChar;
  char19 = array [1 .. 19] of AnsiChar;
  char20 = array [1 .. 20] of AnsiChar;
  char25 = array [1 .. 25] of AnsiChar;
  char27 = array [1 .. 27] of AnsiChar;
  char30 = array [1 .. 30] of AnsiChar;
  char32 = array [1 .. 32] of AnsiChar;
  char35 = array [1 .. 35] of AnsiChar;
  char40 = array [1 .. 40] of AnsiChar;
  char48 = array [1 .. 48] of AnsiChar;
  char50 = array [1 .. 50] of AnsiChar;
  char60 = array [1 .. 60] of AnsiChar;
  char75 = array [1 .. 75] of AnsiChar;
  char80 = array [1 .. 80] of AnsiChar;
  char100 = array [1 .. 100] of AnsiChar;
  char200 = array [1 .. 200] of AnsiChar; // MD 16.08.2012
  char255 = array [1 .. 255] of AnsiChar;
  TTag = word;
  TTime = word;
  TMonatJahr = word;

  TKoordinaten = record
    x: SmallInt;
    y: SmallInt;
  end;

  TMethod = procedure of object;
  SprachenArrayType = array [0 .. 10000] of string;

  MyRec = record
    ParamNummer: Integer;
    ItemNummer: Integer;
    Day: Integer;
    Text: string;
  end;

  TLadisAnsprechPartner = record
    Anrede: char4;
    Titel: char30;
    Vorname: char30;
    Name: char30;
    Telefon: char20;
    Telefax: char20;
    Handy: char20;
    eMail: char40;
    Briefanrede: char40;
    Notiz: array [1 .. 266] of AnsiChar;
  end;

  KundenType = record
    Nummer: Integer;
    Kategorie_: Integer;
    LKuerzel: char16;
    Firma: char40;
    Zusatz1: char30;
    LStrasse: char30;
    LandKz: char3;
    Plz: char10;
    Ort: char30;
    Postfach: char10;
    PostfachPlz: char10;
    Telefon: char20;
    Telefax: char20;
    eMail: char40;
    Lieferadresse: record Firma: char40; Zusatz: char30; Strasse: char30; LandKz: char3; Plz: char10; Ort: char30; end;
    Rechnungadresse: record Firma: char40; Zusatz: char30; Strasse: char30; LandKz: char3; Plz: char10; Ort: char30; end;
    Berichtadresse: record Firma: char40; Zusatz: char30; Strasse: char30; LandKz: char3; Plz: char10; Ort: char30; end;
    FTPVerz: char40;
    Felder_geaendert: array [1 .. 170] of AnsiChar;
    Ansprechpartner: array [1 .. cMaxLadisAnsprechPartner] of TLadisAnsprechPartner;
    Aenderungsdat: TDateTime;
    Konto: char10;
    BLZ: char8;
    Bankname: char40;
    Formular: Byte;
    Katalog: Integer;
    Brief: Integer;
    Valoo: Integer;
    Version: char10;
    BinKuLiNralt: Integer;
    PharmaFlag: Integer;
    Mailing1: Integer;
    Mailing2: Integer;
    MailDat1: TTag;
    MailDat2: TTag;
    Aktion: TTag;
    Sonstiges: array [1 .. 100] of Byte;
    Notizen: array [1 .. 200] of AnsiChar;
    Sonderkz1: Integer;
    Sonderkz2: Integer;
    Sprache: Byte;
    Internet: char60;
    PreisKategorie: Byte;
    Sperrflag: Byte;
    Mwstkz: Byte;
    RechnungUSD: Byte;
    SkontoTage: Word;
    SkontoProzent: Word;
    NettoTage: Word;
    PBSprache: Byte;
    EinXML: Boolean;
    PB_PerFTP: Boolean;
    AutoXML: Boolean;
    Heristo: Boolean;
    Probenbezeichnung1_In_PB_PDF: Boolean;
    ExportToExcel: Boolean;
    EigeneParameter: Boolean;
    FixParaPreisNr: Byte;
    KeineGedruckteRg: Boolean;
    Reserve1: array [1 .. 20 - SizeOf(Byte) // PBSprache - SizeOf(Boolean) // EinXML - SizeOf(Boolean) // PB_PerFTP - SizeOf(Boolean) // AutoXML - SizeOf(Boolean) // Heristo - SizeOf(Boolean) // Probenbezeichnung1_In_PB_PDF - SizeOf(Boolean) // ExportToExcel - SizeOf(Boolean) // EigeneParameter - SizeOf(Byte) // ParaFixPreisNr - SizeOf(Boolean) // KeineGedruckteRg // - SizeOf(Boolean) // AutoUnterschriftAufGedrucktePB ] of AnsiChar;
    RgLand: char20;
    BeLand: char20;
    LiLand: char20;
    UmstId: char20;
    FaktuNotizen: array [1 .. 400] of AnsiChar;
    PruefberichtNotizen: array [1 .. 400] of AnsiChar;
    ProbeneingangNotizen: array [1 .. 800] of AnsiChar;
    BinKuLiNr: char16;
    Zusatz2: char40;
    Deaktiviert: Byte;
    PollenInfoDatum: TTag;
    PBstempeln: Byte;
    KKuerzel: char30;
    KStrasse: char40;
    BerichtPdfEmail: array [1 .. 400] of AnsiChar;
    PbPdfStattPi: Byte;
    UmstIdAltern: char40;
    LetztesAusgabeDatum: TTag;
    Vermittler: Integer;
    KeinAi: Byte;
    FaktuNotizen2: array [1 .. 400] of AnsiChar;
    PaNotizen: array [1 .. 400] of AnsiChar;
    PIistPAKz: Byte;
    AnaUnterAuftr: array [1 .. 10] of record ANummer: integer; // Analyse Nummer LNummer: integer; // Lieferanten Nummer end;
    Partner: Byte;
    ProbLagerZeit: Word;
    ABeMail: char200;
    RGeMail: char200;
    RabattProzent_Neu: Real;
    KundeInformiert: char20;
    InterCompanyKz: Byte;
    CreateUser: Word;
    CreateDate: TTag;
    UpdateUser: Word;
    UpdateDate: TTag;
    FibuKuNr: Integer;
    RechZeit_u_koPBn: Byte;
  end;

// MD 20.03.2012 begin
  TLadisMesswerte = record
    Eingetragen: Byte;
    Ergebnis: Byte;
    FixListItem: Word;
    VarListItem: Word;
    WerListItem: Word;
    Wert: Real;
    EnAltMeth: Byte;
    Reserve: array [2 .. 4] of Byte;
  end;

  TLadisBestGrenzen = record
    MinWertGruen: Real;
    MaxWertGruen: Real;
    MinWertGelb: Real;
    MaxWertGelb: Real;
    MaxWertNn: Real;
    MaxWertNb: Real;
    Einheit: char20;
    dp: Byte;
    Eingetragen: Byte;
  end;

  PruefType = record
    PiDat: TTag;
    PiLfd: Word;
    ULfd: Byte;
    PbDat: TTag;
    PbLfd: Word;
    PbKorrNr: Byte;
    PaNr: Integer;
    Analyseart: Integer;
    UnterschriftNr: Word;
    Status: Byte;
    GesamtErgebnis: Byte;
    Akkreditiert: Byte;
    Unterauftrag: Byte;
    UnterauftragWer: Integer;
    Beginn: record Wer: word; Dat: TTag; Zeit: TTime; // Std:Min = Zahl der Minuten end;
    Ende: record Wer: word; Dat: TTag; Zeit: TTime; // Std:Min = Zahl der Minuten end;
    Beurteilung: array [1 .. 600] of AnsiChar;
    AbschlussDat: TTag;
    ErfassKz: Word;
    KundenAuftrag: char30;
    VersDatum: TTag;
    ErgebnisTextNrArr: array [1 .. 5] of integer;
    Historie: array [1 .. 800] of Byte;
    PBGenehmigung: record Genehmigt: Byte; // 0=nein, 1=ja Wer: word; Dat: TTag; Zeit: TTime; // Std:Min = Zahl der Minuten end;
    PiInLabor: record Status: Byte; // 0=Niemals, 1=Ist in Labor, 2=Au�ern Labor WerIn: word; // Wer (Benutzer) in Labor tr�gt DatIn: TTag; // Wann ist in Labor eingetragen ZeitIn: TTime; // Std:Min = Zahl der Minuten WerAus: word; DatAus: TTag; ZeitAus: TTime; // Std:Min = Zahl der Minuten end;
    StandardTextVerwenden: Byte;
    POA: Cardinal;
    Reserve: array [821 .. 1604 - SizeOf(Byte) // MS 21.03.2018 -> StandardTextVerwenden - SizeOf(Cardinal) // MS: 31.07.2018 -> POA ] of Byte;
    Messwert: array [1 .. MaxPruefItems] of TLadisMesswerte;
    BestGrenzen: array [1 .. MaxPruefItems] of TLadisBestGrenzen;
    PruefauftragKategorie: TOrderPriority;
    Reserve1: array [7701 .. 8000 - SizeOf(TOrderPriority) // MS 03.04.2020 ] of Byte;
  end;

  PruefType_Alt = record
    PiDat: TTag;
    PiLfd: Word;
    ULfd: Byte;
    PbDat: TTag;
    PbLfd: Word;
    PbKorrNr: Byte;
    PaNr: Integer;
    Analyseart: Integer;
    UnterschriftNr: Word;
    Status: Byte;
    GesamtErgebnis: Byte;
    Akkreditiert: Byte;
    Unterauftrag: Byte;
    UnterauftragWer: Integer;
    Beginn: record Wer: word; Dat: TTag; Zeit: TTime; // Std:Min = Zahl der Minuten end;
    Ende: record Wer: word; Dat: TTag; Zeit: TTime; // Std:Min = Zahl der Minuten end;
    Beurteilung: array [1 .. 600] of AnsiChar;
    AbschlussDat: TTag;
    ErfassKz: Word;
    KundenAuftrag: char30;
    ErgebnisTextNr: Integer;
    VersDatum: TTag;
    ErgebnisTextNrArr: array [2 .. 5] of integer;
    Reserve: array [1 .. 1404] of Byte;
    Kommentar: array [1 .. 200] of AnsiChar;
    Messwert: array [1 .. MaxPruefItems] of record Eingetragen: Byte; // 1=ja 2=n.a. Ergebnis: Byte; // 0=offen,1-3 ggr FixListItem: word; VarListItem: word; WerListItem: word; Wert: Real; // auch 0 m�glich Reserve: array [1 .. 4] of Byte; end;
  end;

// MD 20.03.2012 Ende

// MS: 04.06.2020
// Wird derzeit nicht verwendet.
  ProbenTypeAb02042020 = record
    PiDat: TTag;
    PiLfd: Word;
    KundenNummer0: Integer;
    KundenNummer1: Integer;
    KundenNummer2: Integer;
    KopieNr: Integer;
    StrukturKey: char11;
    Abgeschlossen: Byte;
    GesamtErgebnis: Byte;
    VorlaeufigKz: Byte;
    PVDat: TTag;
    PVLfd: Word;
    WDDruckStufe: Byte;
    PBSprache: Byte;
    PruefAuftrag: array [1 .. MaxPruefAuftrag] of record
        // 30x  statt 24x Art: integer; // Nr der Analyseart, 0=Leersatz PaNr: integer; // wird beim Anlegen vergeben PbDat: TTag; PbLfd: word; ULfd: Byte; // eindeutige Nr hochz�hlen, bleibt auch beim Verschieben bestehen Status: Byte; // 0=offen, 1=fertig+offen 2=zu 3=ung�ltig PruefErgebnis: Byte; // 0=offen, 1=gr�n,2=gelb,3=rot Abgesendet: Byte; // 1=Drucker, 2=Fax, 4=eMail FibuAusgegeben_: Byte; // an 1=Fibu 2=Faktu ausgegeben FuerKunde: Byte; // 0,1,2 s.o. NachuntersuchNr: Byte; // 0=Original, Zeiger in NU-Tabelle WennDannTabNr: Byte; // 0=Original, Zeiger in WD-Tabelle TerminDat: TTag; // 17.07.06 TerminZeit: TTime; TempSnr: integer; // f�r schnelle Zugriffe w�hrend der Arbeit ABSent: Byte; // MD 30.08.2012 ist f�r diese Anylyseart schon eine AB geschickt worden StatusLabor: Byte; // 0=nein, 1=Im Labor 2=Aus //XF 16.06.2014 Genehmigt: Byte; // 0=nein, 1=Ja(freigegeben) //XF 27.06.2017 ZusatzPB4KundNr: integer; // KundeNummer der auch PB bekommen darf  //XF 26.09.2017 POA: Cardinal; // Referenz-Pollenanalyse in SQL-DB -> Tabelle "PollenanalyseMst" PruefauftragKategorie: TOrderPriority; Reserve: array [8 .. 12 + 500 // MS 03.04.2020 - SizeOf(Cardinal) // MS: 31.07.2018 POA - SizeOf(TOrderPriority) // MS 03.04.2020 ] of Byte; // XF 27.09.2017 (war 4..12) //XF 27.06.2017(war 3..12)  //XF 16.06.2014 //MD 30.08.2012 end;
    ErfassKz: Word;
    ProbenEingang: TTag;
    VerfallDat: TTag;
    EingangPer: Word;
    Verpackung: Word;
    Anzahl: char30;
    Temperatur: char5;
    Sicherung: Word;
    Sichtpruefung: char30;
    Infos: array [1 .. 200] of Byte;
    Produkt: char40;
    Charge1: char75;
    Charge2: char75;
    Probenentnahme: char30;
    TerminDat: TTag;
    TerminZeit: TTime;
    IntFirma: char20;
    IntLandKz: char3;
    LagerraumKz: Word;
    HerkunftslandKz: char3;
    IntKopierGrund: char100;
    NachuntersuchTab: array [1 .. 10] of record // 10 statt 5 NachAm: TTag; TerminDat: TTag; // Zi.1=eilt, 2=dringend, 3=heutenoch TerminZeit: TTime; NachWer: word; // Mitarbeiternummer NachPer: Byte; Reserve: array [1 .. 3] of Byte; end;
    WennDannTab: array [1 .. 20] of record Art: integer; // Analyseart // Bemerkung_ : char40;   // Text dazu WdWer: word; // sollte der Ausl�sende sein WdGrp: Byte; WdDat: TTag; TerminDat: TTag; TerminZeit: TTime; Reserve: array [1 .. 7] of Byte; end;
    PaBemerkung: array [1 .. 160] of Byte;
    Siegelnummer: char20;
    ProbLagerZeit: Word;
    Historie: array [1 .. 499] of Byte;
    DruckKz: Byte;
    SPBVers: Byte;
    SPB_PAs: array [1 .. 120] of AnsiChar;
    SPB_Dat: TTag;
    SPB_Beurteilung: array [1 .. 2000] of Byte;
    OnHold: Byte;
    Nachmuster: Byte;
    VersenderLandKz: char3;
    PBSpracheEx: Byte;
    Charge3: char75;
    Reserve: array [829 .. 929 + 500 // MS 03.04.2020 - SizeOf(Byte) // PBSpracheEx - SizeOf(char75) // Charge3 ] of AnsiChar;
  end;

// ProbenTypeAb02042020 = ProbenType;

  TPruefAuftrag = record
    Art: Integer;
    PaNr: Integer;
    PbDat: TTag;
    PbLfd: Word;
    ULfd: Byte;
    Status: Byte;
    PruefErgebnis: Byte;
    Abgesendet: Byte;
    FibuAusgegeben_: Byte;
    FuerKunde: Byte;
    NachuntersuchNr: Byte;
    WennDannTabNr: Byte;
    TerminDat: TTag;
    TerminZeit: TTime;
    TempSnr: Integer;
    ABSent: Byte;
    StatusLabor: Byte;
    Genehmigt: Byte;
    ZusatzPB4KundNr: Integer;
    POA: Cardinal;
    Reserve: array [8 .. 12 - SizeOf(Cardinal) // MS: 31.07.2018 POA ] of Byte;
  end;

PPruefAuftrag = ^TPruefAuftrag;

// MD 15.07.2013 Beginn
  ProbenType = record
    PiDat: TTag;
    PiLfd: Word;
    KundenNummer0: Integer;
    KundenNummer1: Integer;
    KundenNummer2: Integer;
    KopieNr: Integer;
    StrukturKey: char11;
    Abgeschlossen: Byte;
    GesamtErgebnis: Byte;
    VorlaeufigKz: Byte;
    PVDat: TTag;
    PVLfd: Word;
    WDDruckStufe: Byte;
    PBSprache: Byte;
    PruefAuftrag: array [1 .. MaxPruefAuftrag] of TPruefAuftrag;
    ErfassKz: Word;
    ProbenEingang: TTag;
    VerfallDat: TTag;
    EingangPer: Word;
    Verpackung: Word;
    Anzahl: char30;
    Temperatur: char5;
    Sicherung: Word;
    Sichtpruefung: char30;
    Infos: array [1 .. 200] of Byte;
    Produkt: char40;
    Charge1: char75;
    Charge2: char75;
    Probenentnahme: char30;
    TerminDat: TTag;
    TerminZeit: TTime;
    IntFirma: char20;
    IntLandKz: char3;
    LagerraumKz: Word;
    HerkunftslandKz: char3;
    IntKopierGrund: char100;
    NachuntersuchTab: array [1 .. 10] of record // 10 statt 5 NachAm: TTag; TerminDat: TTag; // Zi.1=eilt, 2=dringend, 3=heutenoch TerminZeit: TTime; NachWer: word; // Mitarbeiternummer NachPer: Byte; Reserve: array [1 .. 3] of Byte; end;
    WennDannTab: array [1 .. 20] of record Art: integer; // Analyseart // Bemerkung_ : char40;   // Text dazu WdWer: word; // sollte der Ausl�sende sein WdGrp: Byte; WdDat: TTag; TerminDat: TTag; TerminZeit: TTime; Reserve: array [1 .. 7] of Byte; end;
    PaBemerkung: array [1 .. 160] of Byte;
    Siegelnummer: char20;
    ProbLagerZeit: Word;
    Historie: array [1 .. 499] of Byte;
    DruckKz: Byte;
    SPBVers: Byte;
    SPB_PAs: array [1 .. 120] of AnsiChar;
    SPB_Dat: TTag;
    SPB_Beurteilung: array [1 .. 2000] of Byte;
    OnHold: Byte;
    Nachmuster: Byte;
    VersenderLandKz: char3;
    PBSpracheEx: Byte;
    Charge3: char75;
    Reserve: array [829 .. 929 - SizeOf(Byte) // PBSpracheEx - SizeOf(char75) // Charge3 ] of AnsiChar;
  end;

PProbenType = ^ProbenType;

  ProbenType_Alt = record
    PiDat: TTag;
    PiLfd: Word;
    KundenNummer0: Integer;
    KundenNummer1: Integer;
    KundenNummer2: Integer;
    KopieNr: Integer;
    StrukturKey: char11;
    Abgeschlossen: Byte;
    GesamtErgebnis: Byte;
    VorlaeufigKz: Byte;
    PVDat: TTag;
    PVLfd: Word;
    WDDruckStufe: Byte;
    PBSprache: Byte;
    PruefAuftrag: array [1 .. MaxPruefAuftrag] of record
        // 30x  statt 24x Art: integer; // Nr der Analyseart, 0=Leersatz PaNr: integer; // wird beim Anlegen vergeben PbDat: TTag; PbLfd: word; ULfd: Byte; // eindeutige Nr hochz�hlen, bleibt auch beim Verschieben bestehen Status: Byte; // 0=offen, 1=fertig+offen 2=zu 3=ung�ltig PruefErgebnis: Byte; // 0=offen, 1=gr�n,2=gelb,3=rot Abgesendet: Byte; // 1=Drucker, 2=Fax, 4=eMail FibuAusgegeben_: Byte; // an 1=Fibu 2=Faktu ausgegeben FuerKunde: Byte; // 0,1,2 s.o. NachuntersuchNr: Byte; // 0=Original, Zeiger in NU-Tabelle WennDannTabNr: Byte; // 0=Original, Zeiger in WD-Tabelle TerminDat: TTag; // 17.07.06 TerminZeit: TTime; TempSnr: integer; // f�r schnelle Zugriffe w�hrend der Arbeit ABSent: Byte; // MD 30.08.2012 ist f�r diese Anylyseart schon eine AB geschickt worden Reserve: array [2 .. 12] of Byte; // MD 30.08.2012 //XF 26.09.2017 (war 2..12) end;
    ErfassKz: Word;
    ProbenEingang: TTag;
    VerfallDat: TTag;
    EingangPer: Word;
    Verpackung: Word;
    Anzahl: char30;
    Temperatur: char5;
    Sicherung: Word;
    Sichtpruefung: char30;
    Infos: array [1 .. 200] of Byte;
    Produkt: char40;
    Charge1: char75;
    Charge2: char75;
    Probenentnahme: char30;
    TerminDat: TTag;
    TerminZeit: TTime;
    IntFirma: char20;
    IntLandKz: char3;
    LagerraumKz: Word;
    HerkunftslandKz: char3;
    IntKopierGrund: char100;
    NachuntersuchTab: array [1 .. 10] of record // 10 statt 5 NachAm: TTag; TerminDat: TTag; // Zi.1=eilt, 2=dringend, 3=heutenoch TerminZeit: TTime; NachWer: word; // Mitarbeiternummer NachPer: Byte; Reserve: array [1 .. 3] of Byte; end;
    WennDannTab: array [1 .. 20] of record Art: integer; // Analyseart // Bemerkung_ : char40;   // Text dazu WdWer: word; // sollte der Ausl�sende sein WdGrp: Byte; WdDat: TTag; TerminDat: TTag; TerminZeit: TTime; Reserve: array [1 .. 7] of Byte; end;
    PaBemerkung: array [1 .. 160] of Byte;
    Siegelnummer: char20;
    ProbLagerZeit: Word;
    Historie: array [1 .. 499] of Byte;
    DruckKz: Byte;
    SPBVers: Byte;
    SPB_PAs: array [1 .. 120] of AnsiChar;
    SPB_Dat: TTag;
    SPB_Beurteilung: array [1 .. 200] of Byte;
    Reserve: array [824 .. 929] of Byte;
  end;

// MD 15.07.2013 Ende

  FaktuType = record
    PaNr: Integer;
    KuNr: Integer;
    PiDat: TTag;
    FaktuDat: TTag;
    AnzahlPBs: Word;
    Endpreis: Real;
    RechNr: Integer;
    PaDat: TTag;
    RechArt: Byte;
    Erweiterbar: Byte;
    Reserve: array [31 .. 50] of Byte;
  end;

TAnalysePreis = array [1 .. cMaxPreisAnzahl] of Real;
  AnalyseType = record
    Nummer: Integer;
    AnzahlWerte: Integer;
    Oberbegriff: char30;
    Kurztext: char8;
    Aenderungsdat: TDateTime;
    LangtextD: char80;
    LangtextE: char80;
    VkPreis: TAnalysePreis;
    WerteDarstellung: Integer;
    ErgebnisDarstellung: Integer;
    Deaktiviert: Byte;
    NurEingetrageneWerte: Byte;
    AutoSortWert: Byte;
    ProbenscheinMitSollwert: Byte;
    UntersuchungsDauer: TTime;
    Unterauftrag: Byte;
    Akkreditiert: Byte;
    ProbenMenge: Word;
    WerteDatei: Byte;
    AdditionalInfo: Byte;
    LaborGruppe: Word;
    GueltigAb: TTag;
    PreislisteSel: char4;
    MaxRabatt: Byte;
    Kostenstellen_alt: array [1 .. 3] of record // ab 24.11.06 Kostenstelle: integer; Anteil: word; end;
    Unterauftragnehmer: char100;
    Einwaage: array [1 .. 200] of AnsiChar;
    Notizen: array [1 .. 200] of AnsiChar;
    StrukturKey: array [1 .. 5] of char11;
    AlteNummer: Integer;
    DauerTage: Byte;
    StdUAuftrNehmer: Integer;
    NeuDat: TDateTime;
    NeuWer: char4;
    AenderungWer: char4;
    BGnichtaufAB: Byte;
    MaxRabatt_: Real;
    DauerTageMin: Byte;
    ProbenscheinGanzeZeile: Byte;
    Kostenstellen5: array [1 .. 5] of record // ES ab 03.03.2016 an dieser Stelle mit 5 Eintr�gen Kostenstelle: integer; Anteil: word; end;
    POA_Erlaubt: Boolean;
    WS_Pflicht: Boolean;
    Reserve: array [963 .. 1000 - SizeOf(Boolean) // POA_Erlaubt - SizeOf(Boolean) // WS_Pflicht ] of Byte;
    Teil: array [1 .. MaxPruefItems] of record BezeichnungD: char40;
        // auf 40 Stellen erweitern! BezeichnungE: char40; // dto MinWertGruenV: Real; // neu ab 10.09.04 MaxWertGruenV: Real; // ehemals Sollwert MinWertGelbV: Real; MaxWertGelbV: Real; MaxWertNnV: Real; // von 0 - xx wird n.n. ausgegeben MaxWertNbV: Real; // von 0 - xx wird n.b. ausgegeben EinheitV: char20; // Methode   : char40;  // soll weg MethodeNr: integer; // Verfahren : integer; FixListeNr: word; VarListeNr: word; WerListeNr: word; Formel: char6; // f�r Formelauswertung 1+2 NdTextD: char16; // nd=<2mg/kg  ?? dpV: Byte; // decimal point, Anzahl Nachkommastellen AltMethodeNr: integer; // MD 05.11.2012 IsBerechnet: Byte; // XF 25.09.2017 // If berechnet then Kein (a) oder (na) Texte in PBs Reserve: array [6 .. 19] of Byte; // MD 05.11.2012 war 1..19 // XF 25.09.2017 war 5..19 end;
  end;

  StrukturType = record
    Nummer: Integer;
    Stufe: Byte;
    Kennung: char11;
    Kuerzel: char40;
    KontoInland: Integer;
    KontoEgAusland: Integer;
    KontoSoAusland: Integer;
    AutoAuswert: Byte;
    IP: array [1 .. 5] of Byte;
    Punkt: Integer;
    Reserve: array [1 .. 22] of Byte;
  end;

  ErgebnisType = record
    Nummer: Integer;
    Kuerzel: char40;
    TextDE: array [1 .. 3800] of Byte;
    Alternativen: array [1 .. 10] of integer;
    Reserve: array [1 .. 116] of Byte;
  end;

  ErgTextType = record
    Nummer: Integer;
    Kuerzel: char40;
    Kennzeichen: array [1 .. 6] of Byte;
    Textblock: array [1 .. 3950] of Byte;
  end;

  InfoDefType = record
    EingabeArt: Integer;
    Reserve: array [5 .. 100] of Byte;
  end;

  InfoBlockType = record
    KuNr: Integer;
    Dat: TTag;
    LfdNr: Byte;
    Reserve: array [1 .. 993] of Byte;
    e: array [1 .. 4000] of Byte;
  end;

  TAnalyseZeilen = array [1 .. 10] of integer;
  TAnalyseSpalten = array [1 .. 15] of record e: TAnalyseZeilen;
  Reserve: array [1 .. 10] of integer;
end; // 1200 alt800

// MS 29.09.2020
TNurKundenArray = array [1 .. cMaxPaketKunden] of integer;

  PaketType = record
    Nummer: Integer;
    Kuerzel: char40;
    Aenderungsdat: TDateTime;
    LangtextD: array [1 .. 2000] of AnsiChar;
    LangtextE: array [1 .. 2000] of AnsiChar;
    VkPreis: array [1 .. 10] of Real;
    Kostenstellen_alt: array [1 .. 3] of record // ab 24.11.06 Kostenstelle: integer; Anteil: word; end;
    BiodataKoSt: Integer;
    BiodataKonto: array [1 .. 3] of integer;
    MaxRabatt: Byte;
    NurKunde: TNurKundenArray;
    Reserve1: array [1 .. 193 // MS 29.09.2020 // Die bisherigen 10 Integer-Werte der Reserver "zurueckgeben" + (SizeOf(integer) * 10) - SizeOf(TNurKundenArray) // MS 29.09.2020 ] of Byte;
    AnalyseArr15: TAnalyseSpalten;
    Kostenstellen: array [1 .. 5] of record // ab 03.03.2016 Kostenstelle: integer; Anteil: word; end;
    Aktiv: Boolean;
    Reserve: array [431 .. 800 - SizeOf(Boolean) // MS 11.08.2020 -> Aktiv ] of Byte;
  end;

// aus LaFaktu �bernommen
  ArtikelType = record
    Nummer: Integer;
    Kuerzel: char20;
    Bezeichnung: array [1 .. 300] of AnsiChar;
    Warengruppe: Word;
    Lieferant: Integer;
    VkPreis: array [1 .. 9] of int64;
    Einheit: char10;
    Mwstkz: Byte;
    GueltigVon: TTag;
    GueltigBis: TTag;
    Uebersicht: Byte;
    EanCode: array [1 .. 3] of char16;
    Aenderungsdat: TDateTime;
    KontoInland: Integer;
    KontoEgAusland: Integer;
    KontoSoAusland: Integer;
    Kostenstelle: Integer;
    Reserve: array [491 .. 500] of Byte;
  end;

  AuftragType_Ladis = record
    Nummer: Integer;
    RechGut: Char;
    Kuerzel: char40;
    Aenderungsdat: TDateTime;
    KuNummer: Integer;
    KuName1: char40;
    KuName2: char40;
    KuStrasse: char40;
    KuOrt: char40;
    KuTelefon: char20;
    LiNummer: Integer;
    LiName1: char40;
    LiName2: char40;
    LiStrasse: char40;
    LiOrt: char40;
    LiBemerk: array [1 .. 80] of AnsiChar;
    KuLand: char20;
    PreisTabelle: Integer;
    BestellDat: TTag;
    BestellName: char40;
    BestellZeichen: char20;
    UnserZeichen: char20;
    Termin: char20;
    Fusstext: array [1 .. 500] of AnsiChar;
    RechnungFlag: Integer;
    RechDat: TTag;
    RechnungNummer: char20;
    RechnungNetto: array [0 .. 3] of int64;
    RechnungMwst: array [1 .. 3] of int64;
    RechnungBrutto: array [1 .. 3] of int64;
    RechnungMwstSatz: array [1 .. 3] of Real;
    Endbetrag: Int64;
    SkontoTage: Word;
    SkontoProzent: Real;
    NettoTage: Word;
    SkontoZiel: TTag;
    SkontoAbzug: Int64;
    NettoZiel: TTag;
    Erledigt: Byte;
    FibuFertig: Byte;
    KuName3: char40;
    Sprache: Byte;
    Mwstkz: Byte;
    PaList: array [1 .. 20] of integer;
    UmstId: char20;
    AltRgKopf: Byte;
    KuTelefax: char20;
    Reserve: array [1435 .. 1500] of Byte;
  end;

  AuftragPostenType_Ladis = record
    LaNummer: Integer;
    Bezeichnung: char80;
    Menge: Real;
    Einzelpreis: Real;
    RabattPreis: Int64;
    GesamtNetto: Int64;
    Mwstkz: Byte;
    GesamtBrutto: Int64;
    Einheit: char10;
    BemerkungKennz: Integer;
    RabattProzent: Byte;
    LOQ_Unit: char20;
    Bold: Byte;
    Reserve: array [142 .. 200] of Byte;
  end;

  AuftragType = record
    Nummer: Integer;
    RechGut: achar;
    Kuerzel: char40;
    Aenderungsdat: TDateTime;
    KuNummer: Integer;
    KuName1: char40;
    KuName2: char40;
    KuStrasse: char40;
    KuOrt: char40;
    KuTelefon: char20;
    LiNummer: Integer;
    LiName1: char40;
    LiName2: char40;
    LiStrasse: char40;
    LiOrt: char40;
    LiBemerk: array [1 .. 80] of achar;
    KuLand: char20;
    PreisTabelle: Integer;
    BestellDat: TTag;
    BestellName: char40;
    BestellZeichen: char20;
    UnserZeichen: char20;
    Termin: char20;
    Fusstext: array [1 .. 500] of achar;
    RechnungFlag: Integer;
    RechDat: TTag;
    RechnungNummer: char20;
    RechnungNetto: array [0 .. 3] of int64;
    RechnungMwst: array [1 .. 3] of int64;
    RechnungBrutto: array [1 .. 3] of int64;
    RechnungMwstSatz: array [1 .. 3] of Real;
    Endbetrag: Int64;
    SkontoTage: Word;
    SkontoProzent: Real;
    NettoTage: Word;
    SkontoZiel: TTag;
    SkontoAbzug: Int64;
    NettoZiel: TTag;
    Erledigt: Byte;
    FibuFertig: Byte;
    KuName3: char40;
    Sprache: Byte;
    Mwstkz: Byte;
    PaList: array [1 .. 20] of integer;
    UmstId: char20;
    AltRgKopf: Byte;
    LeistVonDat: TTag;
    LeistBisDat: TTag;
    UsdEurKurs: Real;
    UsdEndbetrag: Int64;
    SammelKz: Byte;
    SammelRgNr: Integer;
    Reserve: array [1440 .. 1500] of Byte;
  end;

  LafaktuAuftragPostenType = record
    LaNummer: Integer;
    Bezeichnung: array [1 .. 60] of achar;
    Menge: Real;
    Einzelpreis: Real;
    RabattPreis: Int64;
    GesamtNetto: Int64;
    Mwstkz: Byte;
    GesamtBrutto: Int64;
    Einheit: char10;
    BemerkungKennz: Integer;
    RabattProzentAlt: Byte;
    BiodataArbeit_: Byte;
    PaketFlag: Byte;
    StrukturKey: char11;
    EinzelUsd: Real;
    GesamtUsd: Int64;
    RabattProzentNeu: Real;
    Bold: Byte;
    StatusTest: Byte;
    Reserve: array [158 .. 200 - SizeOf(Byte) // Bold - SizeOf(Byte) // StatusTest ] of Byte;
  end;

  AuftragPostenType = record
    LaNummer: Integer;
    Bezeichnung: array [1 .. (60 + 12)] of achar;
    Menge: Real;
    Einzelpreis: Real;
    RabattPreis: Int64;
    GesamtNetto: Int64;
    Mwstkz: Byte;
    GesamtBrutto: Int64;
    Einheit: char10;
    BemerkungKennz: Integer;
    RabattProzentAlt: Byte;
    BiodataArbeit_: Byte;
    PaketFlag: Byte;
    StrukturKey: char11;
    EinzelUsd: Real;
    GesamtUsd: Int64;
    LOQ_Unit: char20;
    RabattProzentNeu: Real;
    Bold: Byte;
    StatusTest: Byte;
    Reserve: array [180 .. 200 - 12 // MS 13.12.2018 -> Bezeichnung ] of Byte;
  end;

  AuftragPostenOrgType = record
    LaNummer: Integer;
    Bezeichnung: array [1 .. (60)] of achar;
    Menge: Real;
    Einzelpreis: Real;
    RabattPreis: Int64;
    GesamtNetto: Int64;
    Mwstkz: Byte;
    GesamtBrutto: Int64;
    Einheit: char10;
    BemerkungKennz: Integer;
    RabattProzentAlt: Byte;
    BiodataArbeit_: Byte;
    PaketFlag: Byte;
    StrukturKey: char11;
    EinzelUsd: Real;
    GesamtUsd: Int64;
    LOQ_Unit: char20;
    RabattProzentNeu: Real;
    Bold: Byte;
    StatusTest: Byte;
    Reserve: array [180 .. 200] of Byte;
  end;

  AngebotType = record
    Nummer: Integer;
    Kuerzel: char40;
    Aenderungsdat: TDateTime;
    KuNummer: Integer;
    KuName1: char40;
    KuName2: char40;
    KuName3: char40;
    KuStrasse: char40;
    KuOrt: char40;
    KuTelefon: char20;
    KuLand: char20;
    PreisTabelle: Integer;
    BestellDat: TTag;
    Kopftext: array [1 .. 2000] of achar;
    Fusstext: array [1 .. 2000] of achar;
    ErfasstVon: array [1 .. 200] of achar;
    RechnungFlag: Integer;
    RechDat: TTag;
    RechnungNummer: char20;
    Sprache: Byte;
    Mwstkz: Byte;
    AltRgKopf: Byte;
    ErfassKuerzel: char2;
    ErfassNr: Integer;
    Reserve: array [1421 .. 1500] of Byte;
  end;

  AngebotPostenType = record
    LaNummer: Integer;
    Bezeichnung: array [1 .. 60] of achar;
    Bestimmgrenze: char20;
    Menge: Real;
    Einzelpreis: Integer;
    Endpreis: Integer;
    RabattProzent: Byte;
    Mwstkz: Byte;
    KennzFett: Byte;
    KennzNeu: Byte;
    Listenpreis: Integer;
    Anzahl: Integer;
    Reserve: array [113 .. 200] of Byte;
  end;

// gemeinsam f�r alle Programme
  ZugriffType = record
    Nummer: Integer;
    Aenderungsdat: TDateTime;
    Kuerzel: char4;
    Kurzname: char20;
    Vorname: char30;
    Nachname: char30;
    Strasse: char30;
    Plz: char6;
    Ort: char30;
    Telefon: char20;
    Telefax: char20;
    Handy: char20;
    eMail: char60;
    Eintritt: TTag;
    Austritt: TTag;
    Selektion: char8;
    PersonalFoto: char40;
    Kennwort: char10;
    UnterschriftDatei: char40;
    Laborleiter: Byte;
    TaetigkeitKz: Byte;
    PersonalNummer: Integer;
    Erlaubt: array [1 .. 100] of Byte;
    Funktion: char60;
    Bemerkung: array [1 .. 200] of Byte;
    FunktionE: char60;
    Laborant: Byte;
    Reserve: array [1 .. 189] of Byte;
  end;

  MethodeType = record
    Nummer: Integer;
    Bezeichnung: char40;
    Methode: char20;
    VerfahrenD: char80;
    VerfahrenE: char80;
    Aenderungsdat: TDateTime;
    AccNac: Byte;
    fixiert: Byte;
    Selektion: char8;
    Reserve: array [243 .. 400] of Byte;
  end;

  ParaFixType = record
    Nummer: Integer;
    TextD: char40;
    TextE: char40;
    Preis: Integer;
    Methode: Integer;
    Deaktiviert: Byte;
    rwFlag: Byte;
    Vorgaben: record MinWertGruen: Real; // neu ab 10.09.04 MaxWertGruen: Real; // ehemals Sollwert MinWertGelb: Real; MaxWertGelb: Real; MaxWertNn: Real; // von 0 - xx wird n.n. ausgegeben MaxWertNb: Real; // von 0 - xx wird n.b. ausgegeben Einheit: char20; dp: Byte; Reserve: Byte; end;
    PBFlag: Byte;
    AltMethodeNr: Integer;
    Preis2: Integer;
    Reserve: array [170 .. 200 // MS 17.12.2020 // Preis2 - SizeOf(integer)] of Byte;
  end;

// MD 17.10.2012 Beginn
  ParaVarType = record
    Nummer: Integer;
    TextD: array [1 .. 800] of AnsiChar;
    TextE: array [1 .. 800] of AnsiChar;
    Deaktiviert: Byte;
    rwFlag: Byte;
    Reserve: array [1607 .. 2000] of Byte;
  end;

  ParaVarType_Alt = record
    Nummer: Integer;
    TextD: char40;
    TextE: char40;
    Deaktiviert: Byte;
    rwFlag: Byte;
    Reserve: array [87 .. 100] of Byte;
  end;

// MD 17.10.2012 Ende
// MD 12.10.2012 Beginn
  ParaWerType_Alt = record
    Nummer: Integer;
    TextD: char40;
    TextE: char40;
    Deaktiviert: Byte;
    rwFlag: Byte;
    ZusWert: Byte;
    Reserve: array [88 .. 100] of Byte;
  end;

  ParaWerType = record
    Nummer: Integer;
    TextD: array [1 .. 800] of AnsiChar;
    TextE: array [1 .. 800] of AnsiChar;
    Deaktiviert: Byte;
    rwFlag: Byte;
    ZusWert: Byte;
    Reserve: array [1608 .. 2000] of Byte;
  end;

// MD 12.10.2012 Ende
  ZusatzTextType = record
    Nummer: Integer;
    TextD: char80;
    TextE: char80;
    Deaktiviert: Byte;
    rwFlag: Byte;
    Reserve: array [167 .. 200] of Byte;
  end;

//
PruefArrayType = array [1 .. MaxPruefAuftrag] of PruefType;
AnalyseArrayType = array [1 .. MaxPruefAuftrag] of AnalyseType;
PPruefArrayType = ^PruefArrayType;
PAnalyseArrayType = ^AnalyseArrayType;
PruefArraySatznrType = array [1 .. MaxPruefAuftrag] of integer;
// MD 30.07.2012 Beginn
ParamFeldType = array [1 .. MaxPruefItems] of record ParameterD: char40;
ParameterE:
char40;
LOQ:
Real;
LOD:
Real;
Einheit:
char20;
end;
// MD 30.07.2012 Ende

TLoadProbeProc =
procedure(Nr: integer; var Satz: ProbenType);
TIntegerList = TList<integer>;

const
  izuLagerraum = 1;
  izuVermittler = 2;
  izuLaborbereich = 3;
  izuPruefleiter = 4;
  izuHerkunftsland = 5;
  izuVerpackung = 6;
  izuSicherung = 7;
  izuTransporteur = 8;
  izuNuAngefordert = 9;

implementation

{ s. d. g. }

// constructor TLadisMessage.CreateLadisMessage(const aMsgTxt : string; aInfoListF : TInfoListF);
// begin
// inherited Create;
// prpMessageText := aMsgTxt;
// FInfoList := aInfoListF;
// end;

end.
